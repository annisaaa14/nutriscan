class ApiConstants {
  ApiConstants._();

  /// 10.0.2.2 is how the Android emulator reaches your computer's localhost.
  /// This will point to the Laravel backend in a later stage.
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}