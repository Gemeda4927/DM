import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../data/datasources/auth_mock_data_source.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/login_widgets.dart';

enum _Method { phone, email }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final AuthController _auth = sl<AuthController>();

  _Method _method = _Method.phone;

  @override
  void dispose() {
    for (final c in [_phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _setMethod(_Method method) {
    _auth.clearError();
    setState(() => _method = method);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    if (_method == _Method.email) {
      // The router opens the shop as soon as the session starts.
      final ok = await _auth.signInWithEmail(_email.text, _password.text);
      if (ok) TextInput.finishAutofillContext();
      return;
    }
    final sent = await _auth.requestCode(_phone.text);
    if (sent && mounted) context.go(RoutePaths.verifyCode);
  }

  @override
  Widget build(BuildContext context) {
    final byPhone = _method == _Method.phone;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _auth,
            builder: (context, _) => Form(
              key: _formKey,
              child: AutofillGroup(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                  children: [
                    _EntranceAnimation(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const LoginBrand(),
                          const SizedBox(height: 36),
                          Text(
                            'Welcome back',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            byPhone
                                ? "Enter your phone number and we'll text you a 6-digit code."
                                : 'Sign in with your email and password.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 32),
                          SlidingToggle(
                            labels: const ['Phone', 'Email'],
                            icons: const [
                              Icons.phone_iphone_rounded,
                              Icons.mail_outline_rounded,
                            ],
                            index: _method.index,
                            onChanged: _auth.isBusy
                                ? null
                                : (i) => _setMethod(_Method.values[i]),
                          ),
                          const SizedBox(height: 20),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: byPhone ? _phoneField() : _emailFields(),
                            ),
                          ),
                          const SizedBox(height: 22),
                          AuthErrorBox(_auth.error),
                          AuthSubmitButton(
                            label: byPhone ? 'Send code' : 'Sign in',
                            busy: _auth.isBusy,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 14),
                          if (byPhone)
                            const Text(
                              'New here? Your account is created when you '
                              'confirm your number.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            )
                          else
                            TextButton(
                              onPressed: _auth.isBusy
                                  ? null
                                  : () {
                                      _auth.clearError();
                                      context.go(RoutePaths.signUp);
                                    },
                              child: const Text('New here? Create an account'),
                            ),
                          if (!byPhone)
                            const DemoHint(
                              'Demo account: ${AuthMockDataSource.demoEmail} / '
                              '${AuthMockDataSource.demoPassword}',
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneField() {
    return TextFormField(
      key: const ValueKey('phone'),
      controller: _phone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
      onFieldSubmitted: (_) => _submit(),
      validator: Validators.phone,
      style: const TextStyle(fontSize: 16, letterSpacing: 0.6),
      decoration: const InputDecoration(
        hintText: '09XX XXX XXX',
        prefixIcon: Icon(Icons.phone_iphone_rounded),
      ),
    );
  }

  Widget _emailFields() {
    return Column(
      key: const ValueKey('email'),
      children: [
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          validator: Validators.email,
          decoration: const InputDecoration(
            hintText: 'Email address',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        const SizedBox(height: 12),
        PasswordField(
          controller: _password,
          hint: 'Password',
          validator: Validators.password,
          autofillHint: AutofillHints.password,
          onSubmitted: _submit,
        ),
      ],
    );
  }
}

/// Fades and lifts the form sheet into place when the page opens.
class _EntranceAnimation extends StatelessWidget {
  const _EntranceAnimation({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 40 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
