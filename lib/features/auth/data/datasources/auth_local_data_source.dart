import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/auth_user.dart';

/// Remembers who is signed in. Never stores passwords.
/// Keep real API tokens in secure storage, not here.
abstract interface class AuthLocalDataSource {
  Future<AuthUser?> load();
  Future<void> save(AuthUser user);
  Future<void> clear();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _key = 'auth_user';

  @override
  Future<AuthUser?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
    );
  }

  @override
  Future<void> save(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'id': user.id,
        'name': user.name,
        'phone': user.phone,
        'email': user.email,
      }),
    );
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
