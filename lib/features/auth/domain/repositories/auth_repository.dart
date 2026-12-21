import '../../../../core/result/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  /// The signed-in user saved on this device, or `null`.
  Future<AuthUser?> restoreSession();

  /// Sends a one-time code to [phone].
  Future<Result<void>> requestCode(String phone);

  Future<Result<AuthUser>> verifyCode(String phone, String code);

  Future<Result<AuthUser>> signInWithEmail(String email, String password);

  Future<Result<AuthUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
