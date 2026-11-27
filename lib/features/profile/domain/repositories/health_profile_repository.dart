import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';

abstract class HealthProfileRepository {
  HealthProfile? load(String userId);

  Future<void> save(String userId, HealthProfile profile);
}