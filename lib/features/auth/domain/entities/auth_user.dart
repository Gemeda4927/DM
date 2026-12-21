class AuthUser {
  const AuthUser({required this.id, this.name, this.phone, this.email});

  final String id;
  final String? name;
  final String? phone;
  final String? email;

  /// First name, or `null` for phone accounts without a name.
  String? get firstName {
    final value = name?.trim() ?? '';
    return value.isEmpty ? null : value.split(' ').first;
  }

  /// Phone or email, whichever the account was created with.
  String get contact => phone ?? email ?? '';
}
