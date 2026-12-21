import 'package:dm/core/router/auth_redirect.dart';
import 'package:dm/core/router/route_paths.dart';
import 'package:dm/core/utils/validators.dart';
import 'package:dm/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:dm/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:dm/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dm/features/auth/domain/entities/auth_user.dart';
import 'package:dm/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemorySession implements AuthLocalDataSource {
  AuthUser? stored;

  @override
  Future<AuthUser?> load() async => stored;

  @override
  Future<void> save(AuthUser user) async => stored = user;

  @override
  Future<void> clear() async => stored = null;
}

void main() {
  late _MemorySession session;
  late AuthController auth;

  setUp(() {
    session = _MemorySession();
    auth = AuthController(
      AuthRepositoryImpl(AuthMockDataSource(delay: Duration.zero), session),
    );
  });

  test('phone sign-in rejects a wrong code, then accepts the right one',
      () async {
    expect(await auth.requestCode('+251 911 223 344'), isTrue);
    expect(auth.pendingPhone, '0911223344');

    expect(await auth.verifyCode('000000'), isFalse);
    expect(auth.error, isNotNull);
    expect(auth.isSignedIn, isFalse);

    expect(await auth.verifyCode(AuthMockDataSource.demoCode), isTrue);
    expect(auth.user?.phone, '0911223344');
    expect(session.stored, isNotNull);
  });

  test('email sign-up, sign-out and sign-in', () async {
    expect(
      await auth.signUpWithEmail(
        name: 'Sara Ali',
        email: 'Sara@Example.com',
        password: 'longenough',
      ),
      isTrue,
    );
    expect(auth.user?.firstName, 'Sara');

    await auth.signOut();
    expect(auth.isSignedIn, isFalse);
    expect(session.stored, isNull);

    expect(await auth.signInWithEmail('sara@example.com', 'wrong'), isFalse);
    expect(
      await auth.signInWithEmail('sara@example.com', 'longenough'),
      isTrue,
    );
  });

  test('restores a saved session', () async {
    session.stored = const AuthUser(id: '1', phone: '0911223344');
    await auth.restore();
    expect(auth.isSignedIn, isTrue);
  });

  test('redirects by login state', () {
    String? go(String location, {bool signedIn = false, bool code = false}) =>
        authRedirect(
          location: location,
          signedIn: signedIn,
          codeRequested: code,
        );

    expect(go(RoutePaths.cart), RoutePaths.login);
    expect(go(RoutePaths.login), isNull);
    expect(go(RoutePaths.verifyCode), RoutePaths.login);
    expect(go(RoutePaths.verifyCode, code: true), isNull);
    expect(go(RoutePaths.login, signedIn: true), RoutePaths.shop);
    expect(go(RoutePaths.cart, signedIn: true), isNull);
  });

  test('validates Ethiopian phone numbers', () {
    expect(Validators.phone('0911 223 344'), isNull);
    expect(Validators.phone('+251711223344'), isNull);
    expect(Validators.phone('0811223344'), isNotNull);
  });
}
