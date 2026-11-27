import 'package:nutriscan/features/auth/domain/entities/auth_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contract for authentication. Today it is implemented by a local, on-device
/// demo. A Laravel API implementation can replace it later without changing
/// any screen.
abstract class AuthRepository {
  AuthUser? currentUser();

  Future<AuthUser> register({required String email, required String password});

  Future<AuthUser> login({required String email, required String password});

  Future<void> logout();
}