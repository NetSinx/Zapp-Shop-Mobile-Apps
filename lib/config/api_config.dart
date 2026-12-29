class ApiConfig {
  ApiConfig();

  String rapidApiHost = 'real-time-amazon-data.p.rapidapi.com';
  String baseUrl = 'https://real-time-amazon-data.p.rapidapi.com';
  static const String _envApiKey = String.fromEnvironment('RAPIDAPI_KEY');
<<<<<<< HEAD
  String defaultApiKey = 'Isi pake default API Key dari RapidApi';
=======
  String defaultApiKey = '3e4a86b83amsh51c2d0e97817feap16e4b8jsnff024bc593f0';
>>>>>>> origin/master

  String get activeApiKey => _envApiKey.isNotEmpty ? _envApiKey : defaultApiKey;

  bool isConfigured(String? overrideKey) {
    final key = (overrideKey != null && overrideKey.trim().isNotEmpty)
        ? overrideKey.trim()
        : activeApiKey;
    return key.isNotEmpty && key != 'YOUR_RAPIDAPI_KEY_HERE';
  }
}
