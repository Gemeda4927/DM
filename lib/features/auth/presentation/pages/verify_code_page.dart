import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../data/datasources/auth_mock_data_source.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class VerifyCodePage extends StatefulWidget {
  const VerifyCodePage({super.key});

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  static const _codeLength = 6;
  static const _resendSeconds = 30;

  final _code = TextEditingController();
  final AuthController _auth = sl<AuthController>();

  /// Kept here because the controller clears it on success.
  late final String _phone = _auth.pendingPhone ?? '';

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _submit() async {
    if (_code.text.length != _codeLength) return;
    // The router opens the shop as soon as the session starts.
    final ok = await _auth.verifyCode(_code.text);
    if (!ok && mounted) _code.clear();
  }

  Future<void> _resend() async {
    final sent = await _auth.requestCode(_phone);
    if (!sent || !mounted) return;
    _code.clear();
    setState(_startCountdown);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('New code sent')));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (_, _) => _auth.clearError(),
      child: Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _auth,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                AuthEntrance(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthHeader(
                        icon: Icons.sms_outlined,
                        title: 'Enter the code',
                        subtitle:
                            'We sent a $_codeLength digit code to $_phone.',
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: _code,
                        autofocus: true,
                        readOnly: _auth.isBusy,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: _codeLength,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 12,
                        ),
                        decoration: const InputDecoration(
                          hintText: '······',
                          counterText: '',
                        ),
                        onChanged: (value) {
                          if (value.length == _codeLength) _submit();
                        },
                      ),
                      const SizedBox(height: 20),
                      AuthErrorBox(_auth.error),
                      AuthSubmitButton(
                        label: 'Confirm',
                        busy: _auth.isBusy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _secondsLeft > 0 || _auth.isBusy
                            ? null
                            : _resend,
                        child: Text(
                          _secondsLeft > 0
                              ? 'Resend code in ${_secondsLeft}s'
                              : 'Resend code',
                        ),
                      ),
                      const DemoHint(
                        'No SMS is sent yet. Demo code: '
                        '${AuthMockDataSource.demoCode}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
