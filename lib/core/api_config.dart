class ApiConfig {
  /// Production backend on Render.
  ///
  /// For Android emulator local backend testing, run:
  /// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
  ///
  /// For real device local backend testing, use your PC LAN IP, for example:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000/api
  ///
  /// For production build, no dart-define is required unless your API URL changes.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://suryateja-api.onrender.com/api',
  );

  static const Duration timeout = Duration(seconds: 30);
}
