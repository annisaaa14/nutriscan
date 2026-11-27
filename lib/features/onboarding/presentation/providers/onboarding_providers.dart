import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/core/storage/preferences_service.dart';

class OnboardingController {
  OnboardingController(this._preferences);

  final PreferencesService _preferences;

  /// Remembers that the user has finished onboarding.
  Future<void> complete() => _preferences.setOnboardingCompleted(true);
}

final onboardingControllerProvider = Provider<OnboardingController>((ref) {
  return OnboardingController(ref.watch(preferencesServiceProvider));
});