import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._local);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<AuthUser?> restoreSession() async {
    try {
      return await _local.load();
    } catch (_) {
      return null; // Unreadable session: ask the user to sign in again.
    }
  }

  @override
  Future<Result<void>> requestCode(String phone) =>
      _guard<void>(() => _remote.requestCode(phone));

  @override
  Future<Result<AuthUser>> verifyCode(String phone, String code) =>
      _signIn(() => _remote.verifyCode(phone, code));

  @override
  Future<Result<AuthUser>> signInWithEmail(String email, String password) =>
      _signIn(() => _remote.signInWithEmail(email, password));

  @override
  Future<Result<AuthUser>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) => _signIn(
    () => _remote.signUpWithEmail(name: name, email: email, password: password),
  );

  @override
  Future<void> signOut() => _local.clear();

  Future<Result<AuthUser>> _signIn(Future<AuthUser> Function() request) =>
      _guard<AuthUser>(() async {
        final user = await request();
        await _local.save(user);
        return user;
      });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok<T>(await action());
    } on ServerException catch (e) {
      return Err<T>(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Err<T>(NetworkFailure(e.message));
    } catch (_) {
      return Err<T>(const UnexpectedFailure());
    }
  }
}
