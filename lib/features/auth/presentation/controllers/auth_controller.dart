import 'package:flutter/foundation.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Login state, shared app-wide.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;
  final ValueNotifier<AuthUser?> _session = ValueNotifier(null);

  /// Changes only on sign-in and sign-out. The router listens to this.
  ValueListenable<AuthUser?> get session => _session;
  AuthUser? get user => _session.value;
  bool get isSignedIn => user != null;

  /// Phone number waiting for its code.
  String? pendingPhone;
  bool isBusy = false;
  String? error;

  Future<void> restore() async {
    _session.value = await _repository.restoreSession();
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  /// Returns `true` once the code has been sent.
  Future<bool> requestCode(String phone) {
    final normalized = Validators.normalizePhone(phone);
    return _run<void>(
      () => _repository.requestCode(normalized),
      (_) => pendingPhone = normalized,
    );
  }

  Future<bool> verifyCode(String code) async {
    final phone = pendingPhone;
    if (phone == null) return false;
    return _run<AuthUser>(() => _repository.verifyCode(phone, code), _enter);
  }

  Future<bool> signInWithEmail(String email, String password) => _run<AuthUser>(
    () => _repository.signInWithEmail(_cleanEmail(email), password),
    _enter,
  );

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) => _run<AuthUser>(
    () => _repository.signUpWithEmail(
      name: name.trim(),
      email: _cleanEmail(email),
      password: password,
    ),
    _enter,
  );

  Future<void> signOut() async {
    await _repository.signOut();
    error = null;
    pendingPhone = null;
    _session.value = null;
  }

  String _cleanEmail(String email) => email.trim().toLowerCase();

  void _enter(AuthUser user) {
    pendingPhone = null;
    _session.value = user;
  }

  Future<bool> _run<T>(
    Future<Result<T>> Function() action,
    void Function(T data) onSuccess,
  ) async {
    if (isBusy) return false;
    isBusy = true;
    error = null;
    notifyListeners();

    final result = await action();
    isBusy = false;
    final succeeded = result.when<bool>(
      ok: (data) {
        onSuccess(data);
        return true;
      },
      err: (failure) {
        error = failure.message;
        return false;
      },
    );
    notifyListeners();
    return succeeded;
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }
}
