import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isAuthError;
  final bool isNotFound;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isAuthError = false,
    this.isNotFound = false,
  });

  @override
  String toString() => message;
}

class AmazonApiService {
  final http.Client _client;
  final ApiConfig apiConfig = ApiConfig();

  AmazonApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String electronicsCategoryId = '172282';

  static const Set<String> _electronicsKeywords = {
    'laptop',
    'notebook',
    'ultrabook',
    'chromebook',
    'macbook',
    'komputer',
    'computer',
    'pc',
    'desktop',
    'imac',
    'tablet',
    'ipad',
    'hp',
    'handphone',
    'smartphone',
    'ponsel',
    'iphone',
    'android',
    'headphone',
    'headphones',
    'headset',
    'earphone',
    'earphones',
    'earbud',
    'earbuds',
    'tws',
    'airpods',
    'speaker',
    'soundbar',
    'subwoofer',
    'amplifier',
    'audio',
    'microphone',
    'mic',
    'monitor',
    'layar',
    'tv',
    'televisi',
    'television',
    'oled',
    'qled',
    'keyboard',
    'mechanical',
    'mouse',
    'webcam',
    'printer',
    'scanner',
    'proyektor',
    'projector',
    'router',
    'modem',
    'wifi',
    'repeater',
    'switch',
    'hub',
    'ssd',
    'hdd',
    'nvme',
    'harddisk',
    'hardisk',
    'flashdisk',
    'sd',
    'microsd',
    'ram',
    'gpu',
    'vga',
    'graphics',
    'cpu',
    'processor',
    'prosesor',
    'motherboard',
    'mainboard',
    'psu',
    'cooler',
    'charger',
    'adaptor',
    'adapter',
    'powerbank',
    'baterai',
    'battery',
    'kabel',
    'cable',
    'hdmi',
    'usb',
    'kamera',
    'camera',
    'dslr',
    'mirrorless',
    'lensa',
    'lens',
    'tripod',
    'gimbal',
    'gopro',
    'drone',
    'smartwatch',
    'smartband',
    'console',
    'konsol',
    'playstation',
    'ps4',
    'ps5',
    'xbox',
    'nintendo',
    'vr',
    'elektronik',
    'electronics',
    'electronic',
    'gadget',
    'kulkas',
    'ac',
    'microwave',
    'vacuum',
    'cctv',
    'stylus',
    'ups',
    'networking',
    'storage',
    'earpiece',
    'apple',
    'samsung',
    'sony',
    'lg',
    'asus',
    'rog',
    'acer',
    'lenovo',
    'thinkpad',
    'dell',
    'msi',
    'gigabyte',
    'asrock',
    'intel',
    'amd',
    'ryzen',
    'nvidia',
    'geforce',
    'rtx',
    'gtx',
    'radeon',
    'xiaomi',
    'redmi',
    'poco',
    'oppo',
    'vivo',
    'realme',
    'oneplus',
    'pixel',
    'huawei',
    'infinix',
    'tecno',
    'logitech',
    'razer',
    'steelseries',
    'corsair',
    'hyperx',
    'keychron',
    'anker',
    'ugreen',
    'baseus',
    'aukey',
    'jbl',
    'bose',
    'sennheiser',
    'marshall',
    'edifier',
    'canon',
    'nikon',
    'fujifilm',
    'lumix',
    'panasonic',
    'philips',
    'sharp',
    'toshiba',
    'polytron',
    'tcl',
    'hisense',
    'sandisk',
    'kingston',
    'crucial',
    'wd',
    'seagate',
    'tp-link',
    'mikrotik',
    'ubiquiti',
    'netgear',
    'epson',
    'brother',
    'garmin',
    'amazfit',
    'dji',
    'insta360',
    'elgato',
    'wacom',
    'huion',
    'bardi',
    'roku',
    'chromecast',
    'kindle',
    'surface',
    'alienware',
    'predator',
    'legion',
    'zenbook',
    'vivobook',
    'ideapad',
    'airtag',
    'mac',
    'galaxy',
  };

  static const List<String> _electronicsPhrases = [
    'smart tv',
    'smart watch',
    'smart home',
    'power bank',
    'power supply',
    'graphics card',
    'kartu grafis',
    'flash drive',
    'drawing tablet',
    'action cam',
    'fitness tracker',
    'mesin cuci',
    'rice cooker',
    'mechanical keyboard',
    'wireless earbuds',
  ];

  bool _isElectronicsQuery(String query) {
    final normalized = query.toLowerCase().trim();
    if (_electronicsPhrases.any(normalized.contains)) {
      return true;
    }
    final tokens = normalized.split(RegExp(r'[^a-z0-9\-]+'));
    return tokens.any(_electronicsKeywords.contains);
  }

  Future<SearchResponse> searchProducts({
    required String query,
    String country = 'US',
    int page = 1,
    String sortBy = 'RELEVANCE',
    String categoryId = electronicsCategoryId,
    String? apiKeyOverride,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      throw const ApiException('Kata kunci pencarian tidak boleh kosong.');
    }

    if (!_isElectronicsQuery(trimmedQuery)) {
      throw const ApiException('Produk tidak ditemukan.', isNotFound: true);
    }

    final apiKey = (apiKeyOverride != null && apiKeyOverride.trim().isNotEmpty)
        ? apiKeyOverride.trim()
        : apiConfig.activeApiKey;

    if (!apiConfig.isConfigured(apiKey)) {
      throw const ApiException(
        'RapidAPI Key belum diatur. Klik ikon kunci di kanan atas untuk memasukkan API Key Anda.',
        isAuthError: true,
      );
    }

    final uri = Uri.parse('${apiConfig.baseUrl}/search').replace(
      queryParameters: {
        'query': trimmedQuery,
        'country': country,
        'page': page.toString(),
        'sort_by': sortBy,
        'category_id': categoryId,
      },
    );

    try {
      final response = await _client
          .get(
            uri,
            headers: {
              'X-RapidAPI-Key': apiKey,
              'X-RapidAPI-Host': apiConfig.rapidApiHost,
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const ApiException('Format respons API tidak valid.');
        }
        if (decoded['status'] == 'ERROR') {
          final errorObj = decoded['error'];
          final msg = errorObj is Map<String, dynamic>
              ? (errorObj['message']?.toString() ?? 'Terjadi kesalahan API.')
              : 'Terjadi kesalahan API.';
          throw ApiException(msg, statusCode: response.statusCode);
        }
        return SearchResponse.fromJson(decoded);
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw ApiException(
          'API Key tidak valid atau belum subscribe ke Real-Time Amazon Data di RapidAPI (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
          isAuthError: true,
        );
      }

      if (response.statusCode == 429) {
        throw const ApiException(
          'Kuota request RapidAPI habis atau terlalu banyak permintaan (HTTP 429).',
          statusCode: 429,
        );
      }

      throw ApiException(
        'Gagal memuat data dari server (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda dan coba lagi.',
      );
    } on TimeoutException {
      throw const ApiException('Koneksi ke server timeout. Silakan coba lagi.');
    } on FormatException {
      throw const ApiException('Gagal membaca respons JSON dari server.');
    }
  }
}
