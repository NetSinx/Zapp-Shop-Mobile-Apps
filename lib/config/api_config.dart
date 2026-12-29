class ApiConfig {
  ApiConfig();

  String rapidApiHost = 'real-time-amazon-data.p.rapidapi.com';
  String baseUrl = 'https://real-time-amazon-data.p.rapidapi.com';
  static const String _envApiKey = String.fromEnvironment('RAPIDAPI_KEY');
  String defaultApiKey = 'Isi pake default API Key dari RapidApi';

  String get activeApiKey => _envApiKey.isNotEmpty ? _envApiKey : defaultApiKey;

  bool isConfigured(String? overrideKey) {
    final key = (overrideKey != null && overrideKey.trim().isNotEmpty)
        ? overrideKey.trim()
        : activeApiKey;
    return key.isNotEmpty && key != 'YOUR_RAPIDAPI_KEY_HERE';
  }
}
