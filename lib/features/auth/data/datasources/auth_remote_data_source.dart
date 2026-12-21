import '../../domain/entities/auth_user.dart';

/// Contract for the login API. Implement this with Dio when the backend is
/// ready, then swap the binding in `core/di/injection.dart`.
///
/// Implementations throw `ServerException` or `NetworkException`.
abstract interface class AuthRemoteDataSource {
  Future<void> requestCode(String phone);
  Future<AuthUser> verifyCode(String phone, String code);
  Future<AuthUser> signInWithEmail(String email, String password);
  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });
}
