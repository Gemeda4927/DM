import '../../../../core/error/exceptions.dart';
import '../../domain/entities/auth_user.dart';
import 'auth_remote_data_source.dart';

/// DEVELOPMENT ONLY. Accepts a fixed code and keeps accounts in memory.
/// Replace it with a real API before releasing the app.
class AuthMockDataSource implements AuthRemoteDataSource {
  AuthMockDataSource({this.delay = const Duration(milliseconds: 700)});

  static const demoCode = '123456';
  static const demoEmail = 'hana@example.com';
  static const demoPassword = 'demo1234';

  final Duration delay;

  final Map<String, ({AuthUser user, String password})> _emailAccounts = {
    demoEmail: (
      user: const AuthUser(id: 'demo', name: 'Hana Bekele', email: demoEmail),
      password: demoPassword,
    ),
  };
  final Set<String> _codeRequests = {};

  @override
  Future<void> requestCode(String phone) async {
    await Future<void>.delayed(delay);
    _codeRequests.add(phone);
  }

  @override
  Future<AuthUser> verifyCode(String phone, String code) async {
    await Future<void>.delayed(delay);
    if (!_codeRequests.contains(phone) || code != demoCode) {
      throw const ServerException(
        'That code is not correct. Please try again.',
        statusCode: 401,
      );
    }
    _codeRequests.remove(phone);
    return AuthUser(id: 'phone-$phone', phone: phone);
  }

  @override
  Future<AuthUser> signInWithEmail(String email, String password) async {
    await Future<void>.delayed(delay);
    final account = _emailAccounts[email];
    if (account == null || account.password != password) {
      throw const ServerException(
        'Email or password is not correct.',
        statusCode: 401,
      );
    }
    return account.user;
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (_emailAccounts.containsKey(email)) {
      throw const ServerException(
        'This email already has an account. Sign in instead.',
        statusCode: 409,
      );
    }
    final user = AuthUser(id: 'email-$email', name: name, email: email);
    _emailAccounts[email] = (user: user, password: password);
    return user;
  }
}
