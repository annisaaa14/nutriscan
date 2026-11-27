import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutriscan/features/auth/domain/entities/auth_user.dart';
import 'package:nutriscan/features/auth/domain/repositories/auth_repository.dart';

/// Local authentication: accounts are stored on this device in
/// SharedPreferences. There is no server. Passwords are hashed with SHA-256,
/// which is NOT a production-grade scheme; real authentication arrives with
/// the backend API (implement AuthRepository again against the API).
///
/// The storage keys below are kept unchanged so existing accounts keep
/// working.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _accountsKey = 'demo_local_accounts';
  static const String _sessionKey = 'demo_session_user_id';

  @override
  AuthUser? currentUser() {
    final sessionId = _prefs.getString(_sessionKey);
    if (sessionId == null) return null;
    for (final account in _readAccounts()) {
      if (account.id == sessionId) return account.toUser();
    }
    return null;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final normalized = _normalize(email);
    final accounts = _readAccounts();

    if (accounts.any((a) => a.email == normalized)) {
      throw const AuthException(
        'Akun dengan email ini sudah terdaftar di perangkat ini.',
      );
    }

    final account = _StoredAccount(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      email: normalized,
      passwordHash: _hash(normalized, password),
    );

    await _writeAccounts([...accounts, account]);
    await _prefs.setString(_sessionKey, account.id);
    return account.toUser();
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final normalized = _normalize(email);
    final hash = _hash(normalized, password);

    for (final account in _readAccounts()) {
      if (account.email == normalized && account.passwordHash == hash) {
        await _prefs.setString(_sessionKey, account.id);
        return account.toUser();
      }
    }
    throw const AuthException('Email atau kata sandi salah.');
  }

  @override
  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
  }

  String _normalize(String email) => email.trim().toLowerCase();

  // The hash prefix must stay as is, or existing passwords stop matching.
  String _hash(String email, String password) {
    return sha256
        .convert(utf8.encode('nutriscan-demo|$email|$password'))
        .toString();
  }

  List<_StoredAccount> _readAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => _StoredAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeAccounts(List<_StoredAccount> accounts) {
    return _prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }
}

class _StoredAccount {
  const _StoredAccount({
    required this.id,
    required this.email,
    required this.passwordHash,
  });

  final String id;
  final String email;
  final String passwordHash;

  AuthUser toUser() => AuthUser(id: id, email: email);

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'passwordHash': passwordHash,
      };

  factory _StoredAccount.fromJson(Map<String, dynamic> json) {
    return _StoredAccount(
      id: json['id'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
    );
  }
}