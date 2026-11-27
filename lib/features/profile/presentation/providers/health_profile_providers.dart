import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/core/storage/preferences_service.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/profile/data/repositories/local_health_profile_repository.dart';
import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/profile/domain/repositories/health_profile_repository.dart';

final healthProfileRepositoryProvider = Provider<HealthProfileRepository>((ref) {
  return LocalHealthProfileRepository(ref.watch(sharedPreferencesProvider));
});

/// State = the logged-in user's health profile, or null if not created yet
/// (or if nobody is logged in). It reloads automatically when the user changes.
class HealthProfileController extends Notifier<HealthProfile?> {
  @override
  HealthProfile? build() {
    final user = ref.watch(authControllerProvider);
    if (user == null) return null;
    return ref.watch(healthProfileRepositoryProvider).load(user.id);
  }

  Future<void> save(HealthProfile profile) async {
    final user = ref.read(authControllerProvider);
    if (user == null) return;
    await ref.read(healthProfileRepositoryProvider).save(user.id, profile);
    state = profile;
  }
}

final healthProfileControllerProvider =
    NotifierProvider<HealthProfileController, HealthProfile?>(
  HealthProfileController.new,
);