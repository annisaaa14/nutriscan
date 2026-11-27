import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/core/storage/preferences_service.dart';
import 'package:nutriscan/features/auth/data/repositories/local_auth_repository.dart';
import 'package:nutriscan/features/auth/domain/entities/auth_user.dart';
import 'package:nutriscan/features/auth/domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return LocalAuthRepository(ref.watch(sharedPreferencesProvider));
});

/// State = the logged-in user, or null when logged out.
class AuthController extends Notifier<AuthUser?> {
  @override
  AuthUser? build() => ref.read(authRepositoryProvider).currentUser();

  Future<void> login({required String email, required String password}) async {
    state = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    state = await ref
        .read(authRepositoryProvider)
        .register(email: email, password: password);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = null;
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthUser?>(AuthController.new);