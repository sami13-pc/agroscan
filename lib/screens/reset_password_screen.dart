import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/auth_error_mapper.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_shared.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.apiService,
  });

  final ApiService? apiService;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final ApiService _api;
  bool _loading = false;
  bool _resending = false;
  bool _validationRequested = false;
  bool _didLoadArgs = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadArgs) return;
    _didLoadArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final argEmail = args['email']?.toString().trim();
      if (argEmail != null && argEmail.isNotEmpty) {
        _emailCtrl.text = argEmail;
      }

      final argCooldown =
          int.tryParse(args['cooldown_seconds']?.toString() ?? '');
      if (argCooldown != null && argCooldown > 0) {
        _startCooldown(argCooldown);
      }
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
        return;
      }

      setState(() => _cooldownSeconds -= 1);
    });
  }

  String? _validateCode(String? value) {
    final required = validateRequired(
      value,
      message: 'Ingresa el codigo de recuperacion.',
    );
    if (required != null) return required;

    final code = value!.trim();
    if (code.length != 6 || int.tryParse(code) == null) {
      return 'El codigo debe tener 6 digitos.';
    }
    return null;
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();

    if (!_validationRequested) {
      setState(() => _validationRequested = true);
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmPasswordCtrl.text;

    setState(() => _loading = true);
    final res = await _api.resetPassword(
      email: email,
      code: code,
      password: password,
      passwordConfirmation: confirm,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['error'] == true) {
      if (AuthErrorMapper.isTimeoutError(res)) {
        return;
      }

      showAuthSnackBar(
        context,
        AuthErrorMapper.mapResetPasswordError(
          res,
          fallback: 'No se pudo cambiar la contrasena.',
        ),
      );
      return;
    }

    showAuthSnackBar(
        context, res['message']?.toString() ?? 'Solicitud procesada.');

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  Future<void> _resendCode() async {
    if (_cooldownSeconds > 0) return;

    final email = _emailCtrl.text.trim();
    final emailError = validateEmail(email);
    if (emailError != null) {
      showAuthSnackBar(context, emailError);
      return;
    }

    setState(() => _resending = true);
    final res = await _api.forgotPassword(email);
    if (!mounted) return;
    setState(() => _resending = false);

    final cooldown = int.tryParse(res['cooldown_seconds']?.toString() ?? '');
    if (cooldown != null && cooldown > 0) {
      _startCooldown(cooldown);
    }

    if (res['error'] == true) {
      if (AuthErrorMapper.isTimeoutError(res)) {
        return;
      }

      showAuthSnackBar(
        context,
        AuthErrorMapper.mapForgotPasswordError(
          res,
          fallback: 'No se pudo reenviar el codigo.',
        ),
      );
      return;
    }

    showAuthSnackBar(
        context, res['message']?.toString() ?? 'Solicitud procesada.');
  }

  @override
  Widget build(BuildContext context) {
    final resendLabel = _cooldownSeconds > 0
        ? 'Recuperar en ${_cooldownSeconds}s'
        : 'Recuperar codigo';
    final bool compact = isAuthCompactLayout(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF020706),
              Color(0xFF03110B),
              Color(0xFF020706),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 16 : 20,
                vertical: 16,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    AuthBrandHeader(compact: compact),
                    SizedBox(height: compact ? 20 : 24),
                    AuthFormCard(
                      compact: compact,
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _validationRequested
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Nueva contrasena',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF2F8F5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ingresa el codigo recibido y define tu nueva contrasena.',
                              style: TextStyle(
                                color: Color(0xFFB5C7BE),
                                fontSize: 15,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const AuthFieldLabel(text: 'Correo electronico'),
                            const SizedBox(height: 8),
                            AuthTextInput(
                              controller: _emailCtrl,
                              hintText: 'tu@email.com',
                              keyboardType: TextInputType.emailAddress,
                              readOnly: _emailCtrl.text.trim().isNotEmpty,
                              validator: validateEmail,
                            ),
                            const SizedBox(height: 12),
                            const AuthFieldLabel(text: 'Codigo'),
                            const SizedBox(height: 8),
                            AuthTextInput(
                              controller: _codeCtrl,
                              hintText: 'Codigo de 6 digitos',
                              keyboardType: TextInputType.number,
                              validator: _validateCode,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const AuthFieldLabel(text: 'Nueva contrasena'),
                            const SizedBox(height: 8),
                            AuthTextInput(
                              controller: _passwordCtrl,
                              hintText: 'Nueva contrasena',
                              obscureText: true,
                              validator: validatePasswordMin6,
                            ),
                            const SizedBox(height: 12),
                            const AuthFieldLabel(text: 'Confirmar contrasena'),
                            const SizedBox(height: 8),
                            AuthTextInput(
                              controller: _confirmPasswordCtrl,
                              hintText: 'Confirma la contrasena',
                              obscureText: true,
                              validator: (value) =>
                                  validatePasswordConfirmation(
                                _passwordCtrl.text,
                                value,
                              ),
                              onSubmitted: (_) {
                                if (!_loading) _resetPassword();
                              },
                            ),
                            const SizedBox(height: 18),
                            AuthPrimaryButton(
                              text: 'Guardar nueva contrasena',
                              loading: _loading,
                              onPressed: _loading ? null : _resetPassword,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: (_resending || _cooldownSeconds > 0)
                                  ? null
                                  : _resendCode,
                              child: _resending
                                  ? const Text(
                                      'Recuperando...',
                                      style:
                                          TextStyle(color: Color(0xFF63D863)),
                                    )
                                  : Text(
                                      resendLabel,
                                      style: const TextStyle(
                                        color: Color(0xFF63D863),
                                      ),
                                    ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.login,
                              ),
                              child: const Text(
                                'Volver a iniciar sesion',
                                style: TextStyle(color: Color(0xFF63D863)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const AuthDisclaimerText(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
