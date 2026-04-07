import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/auth_error_mapper.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_shared.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.apiService,
  });

  final ApiService? apiService;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final ApiService _api;
  bool _loading = false;
  bool _validationRequested = false;
  String? _requestStatus;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendRecoveryCode() async {
    FocusScope.of(context).unfocus();

    if (!_validationRequested) {
      setState(() => _validationRequested = true);
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailCtrl.text.trim();

    setState(() {
      _loading = true;
      _requestStatus = 'Estamos enviando el codigo de recuperacion...';
    });
    final res = await _api.forgotPassword(email);
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['error'] == true) {
      if (AuthErrorMapper.isTimeoutError(res)) {
        setState(() => _requestStatus = null);
        return;
      }

      final statusCode = int.tryParse(res['status_code']?.toString() ?? '');
      final feedback = AuthErrorMapper.mapForgotPasswordError(
        res,
        fallback: 'No se pudo procesar la solicitud.',
      );

      showAuthSnackBar(context, feedback);

      if (statusCode == 429) {
        setState(() {
          _requestStatus = 'Redirigiendo para ingresar el codigo...';
        });

        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          AppRoutes.resetPassword,
          arguments: {
            'email': email,
            'cooldown_seconds': res['cooldown_seconds'],
          },
        );
        return;
      }

      setState(() => _requestStatus = null);
      return;
    }

    final successMessage = res['message']?.toString().trim();
    final feedback = (successMessage != null && successMessage.isNotEmpty)
        ? successMessage
        : 'Codigo enviado correctamente.';
    showAuthSnackBar(context, feedback);

    setState(() {
      _requestStatus = 'Codigo enviado. Redirigiendo para continuar...';
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.resetPassword,
      arguments: {
        'email': email,
        'cooldown_seconds': res['cooldown_seconds'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                              'Recuperar contrasena',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF2F8F5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ingresa tu correo y enviaremos un codigo para restablecer acceso.',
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
                              validator: validateEmail,
                              onSubmitted: (_) {
                                if (!_loading) _sendRecoveryCode();
                              },
                            ),
                            const SizedBox(height: 18),
                            AuthPrimaryButton(
                              text: 'Continuar',
                              loading: _loading,
                              onPressed: _loading ? null : _sendRecoveryCode,
                            ),
                            if (_requestStatus != null) ...[
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_loading)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 2),
                                      child: SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFF63D863),
                                        ),
                                      ),
                                    ),
                                  if (_loading) const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _requestStatus!,
                                      style: const TextStyle(
                                        color: Color(0xFFBBD0C5),
                                        fontSize: 13.5,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),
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
