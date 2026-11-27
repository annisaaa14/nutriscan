
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/profile/domain/repositories/health_profile_repository.dart';

class LocalHealthProfileRepository implements HealthProfileRepository {
  final SharedPreferences preferences;

  LocalHealthProfileRepository(this.preferences);

  String _key(String userId) => 'health_profile_$userId';

  @override
  HealthProfile? load(String userId) {
    final jsonString = preferences.getString(_key(userId));

    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return HealthProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(String userId, HealthProfile profile) async {
    final jsonString = jsonEncode(profile.toJson());

    await preferences.setString(_key(userId), jsonString);
  }
}
