class AppConstants {
  AppConstants._();

  static const String appName = 'NutriScan';
  static const String appVersion = '1.0.0';
  static const String tagline = 'Pahami Apa yang Ada di Dalam Makanan Anda.';

  static const Duration splashDuration = Duration(milliseconds: 2600);

  // SharedPreferences keys
  static const String onboardingCompletedKey = 'onboarding_completed';

  static const String medicalDisclaimer =
      'NutriScan hanya menyediakan informasi gizi yang bersifat umum. '
      'Aplikasi ini tidak mendiagnosis, mengobati, atau mencegah kondisi '
      'medis apa pun, dan tidak menggantikan saran dokter atau ahli gizi. '
      'Selalu ikuti arahan tenaga kesehatan Anda.';
}