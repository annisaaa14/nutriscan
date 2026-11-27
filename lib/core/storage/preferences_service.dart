import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutriscan/core/constants/app_constants.dart';

/// Provided with a real value in main.dart through ProviderScope overrides.
/// Reading it before that override exists is a programming error.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main.dart',
  );
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService(ref.watch(sharedPreferencesProvider));
});

/// Small wrapper around SharedPreferences for lightweight local settings.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  bool get hasCompletedOnboarding =>
      _prefs.getBool(AppConstants.onboardingCompletedKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) {
    return _prefs.setBool(AppConstants.onboardingCompletedKey, value);
  }
}