import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/auth_error_mapper.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_shared.dart';

enum AuthShellTab {
  login,
  register,
}

class AuthShellScreen extends StatefulWidget {
  const AuthShellScreen({
    super.key,
    required this.initialTab,
    this.apiService,
  });

  final AuthShellTab initialTab;
  final ApiService? apiService;

  @override
  State<AuthShellScreen> createState() => _AuthShellScreenState();
}

class _AuthShellScreenState extends State<AuthShellScreen> {
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _registerFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmailCtrl = TextEditingController();
  final TextEditingController _loginPasswordCtrl = TextEditingController();
  final TextEditingController _registerNameCtrl = TextEditingController();
  final TextEditingController _registerEmailCtrl = TextEditingController();
  final TextEditingController _registerPasswordCtrl = TextEditingController();
  final TextEditingController _registerConfirmPasswordCtrl =
      TextEditingController();

  late final ApiService _api;
  late AuthShellTab _currentTab;
  late bool _showAndroidModules;
  bool _loadingLogin = false;
  bool _loadingRegister = false;
  bool _loginValidationRequested = false;
  bool _registerValidationRequested = false;

  bool get _isAndroidFlow {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    _currentTab = widget.initialTab;
    _showAndroidModules = !_isAndroidFlow;
  }

  @override
  void dispose() {
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _registerNameCtrl.dispose();
    _registerEmailCtrl.dispose();
    _registerPasswordCtrl.dispose();
    _registerConfirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_loginValidationRequested) {
      setState(() => _loginValidationRequested = true);
    }

    if (!(_loginFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _loginEmailCtrl.text.trim();
    final password = _loginPasswordCtrl.text;

    setState(() => _loadingLogin = true);
    final Map<String, dynamic> res = await _api.login(email, password);
    if (!mounted) return;
    setState(() => _loadingLogin = false);

    if (res.containsKey('token')) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.chat,
        (route) => false,
      );
      return;
    }

    if (AuthErrorMapper.isTimeoutError(res)) {
      return;
    }

    showAuthSnackBar(
      context,
      AuthErrorMapper.mapLoginError(
        res,
        fallback: 'Error al iniciar sesion.',
      ),
    );
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_registerValidationRequested) {
      setState(() => _registerValidationRequested = true);
    }

    if (!(_registerFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final name = _registerNameCtrl.text.trim();
    final email = _registerEmailCtrl.text.trim();
    final password = _registerPasswordCtrl.text;

    setState(() => _loadingRegister = true);
    final Map<String, dynamic> res = await _api.register(name, email, password);
    if (!mounted) return;
    setState(() => _loadingRegister = false);

    if (res['error'] != true && res.containsKey('user')) {
      _loginEmailCtrl.text = email;
      _loginPasswordCtrl.clear();
      _registerPasswordCtrl.clear();
      _registerConfirmPasswordCtrl.clear();
      setState(() {
        _currentTab = AuthShellTab.login;
        _loginValidationRequested = false;
      });
      showAuthSnackBar(
        context,
        res['message']?.toString() ??
            'Cuenta creada correctamente. Ahora inicia sesion.',
      );
      return;
    }

    if (AuthErrorMapper.isTimeoutError(res)) {
      return;
    }

    showAuthSnackBar(
      context,
      AuthErrorMapper.mapRegisterError(
        res,
        fallback: 'No se pudo completar el registro.',
      ),
    );
  }

  Widget _buildAndroidWelcome({required bool compact}) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF040A08),
              Color(0xFF04120C),
              Color(0xFF020706),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 20 : 28,
                  vertical: compact ? 20 : 30,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthBrandHeader(
                        compact: compact,
                        subtitle:
                            'Diagnostica enfermedades en tus plantas con inteligencia artificial',
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'Deteccion avanzada de enfermedades en plantas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFF2F8F5),
                          fontSize: 34,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Aprovecha el poder de la IA para identificar enfermedades, comprender sintomas y recibir recomendaciones expertas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9FB2A8),
                          fontSize: 16,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: compact ? 34 : 60),
                      AuthPrimaryButton(
                        text: 'Empecemos',
                        loading: false,
                        onPressed: () =>
                            setState(() => _showAndroidModules = true),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeroPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 42, 34, 38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF56C44A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/logo2.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.eco_rounded,
                      color: Color(0xFF08130D),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'AgroScan IA',
                style: TextStyle(
                  color: Color(0xFFE6F1EC),
                  fontSize: 40 / 1.9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 42),
          const Text(
            'Deteccion avanzada de enfermedades en plantas',
            style: TextStyle(
              color: Color(0xFFF2F8F5),
              fontSize: 52 / 1.35,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aprovecha el poder de la inteligencia artificial para identificar enfermedades en plantas, comprender sintomas y recibir recomendaciones de tratamiento expertas.',
            style: TextStyle(
              color: Color(0xFFA2B6AB),
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: const [
              Expanded(
                child: _HeroStatCard(
                  value: '90%',
                  label: 'Precision de deteccion',
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: _HeroStatCard(
                  value: '500+',
                  label: 'Enfermedades de plantas',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroPanelCompact({required bool compact}) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 4 : 8,
        compact ? 8 : 10,
        compact ? 4 : 8,
        compact ? 8 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF56C44A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/logo2.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.eco_rounded,
                      color: Color(0xFF08130D),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'AgroScan IA',
                style: TextStyle(
                  color: Color(0xFFE6F1EC),
                  fontSize: 34 / 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 20 : 24),
          Text(
            'Deteccion avanzada de enfermedades en plantas',
            style: TextStyle(
              color: const Color(0xFFF2F8F5),
              fontSize: compact ? 49 / 1.35 : 54 / 1.35,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aprovecha el poder de la inteligencia artificial para identificar enfermedades en plantas, comprender sintomas y recibir recomendaciones de tratamiento expertas.',
            style: TextStyle(
              color: Color(0xFFA2B6AB),
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool stackStats = constraints.maxWidth < 430;
              if (stackStats) {
                return Column(
                  children: const [
                    _HeroStatCard(
                      value: '99%',
                      label: 'Precision de deteccion',
                    ),
                    SizedBox(height: 12),
                    _HeroStatCard(
                      value: '500+',
                      label: 'Enfermedades de plantas',
                    ),
                  ],
                );
              }

              return Row(
                children: const [
                  Expanded(
                    child: _HeroStatCard(
                      value: '99%',
                      label: 'Precision de deteccion',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _HeroStatCard(
                      value: '500+',
                      label: 'Enfermedades de plantas',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAuthPanel({
    required bool compact,
    required bool showLogin,
    required bool includeBrandHeader,
  }) {
    return Column(
      children: [
        if (includeBrandHeader) ...[
          AuthBrandHeader(
            compact: compact,
            subtitle:
                'Diagnostica enfermedades en tus plantas con inteligencia artificial',
          ),
          SizedBox(height: compact ? 20 : 24),
        ],
        if (_isAndroidFlow && includeBrandHeader)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Comienza tu experiencia con AgroScan IA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFAEC0B7),
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        AuthFormCard(
          compact: compact,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                showLogin ? 'Bienvenido de Nuevo' : 'Crear Cuenta',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFF2F8F5),
                  fontSize: 34 / 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                showLogin
                    ? 'Inicia sesion para continuar en tu cuenta.'
                    : 'Comienza tu experiencia con AgroScan IA.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF95A89F),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 16),
              _AuthTabBar(
                selected: _currentTab,
                onChanged: (tab) => setState(() {
                  _currentTab = tab;
                  _loginValidationRequested = false;
                  _registerValidationRequested = false;
                }),
              ),
              const SizedBox(height: 20),
              if (showLogin)
                _LoginTabContent(
                  formKey: _loginFormKey,
                  emailController: _loginEmailCtrl,
                  passwordController: _loginPasswordCtrl,
                  autovalidateMode: _loginValidationRequested
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  loading: _loadingLogin,
                  onSubmit: _login,
                  onForgotPassword: () => Navigator.pushNamed(
                    context,
                    AppRoutes.forgotPassword,
                  ),
                )
              else
                _RegisterTabContent(
                  formKey: _registerFormKey,
                  nameController: _registerNameCtrl,
                  emailController: _registerEmailCtrl,
                  passwordController: _registerPasswordCtrl,
                  confirmPasswordController: _registerConfirmPasswordCtrl,
                  autovalidateMode: _registerValidationRequested
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  loading: _loadingRegister,
                  onSubmit: _register,
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const AuthDisclaimerText(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showLogin = _currentTab == AuthShellTab.login;
    final bool compact = isAuthCompactLayout(context);
    final bool isDesktop = MediaQuery.sizeOf(context).width >= 1100;

    if (_isAndroidFlow && !_showAndroidModules) {
      return _buildAndroidWelcome(compact: compact);
    }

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
          child: isDesktop
              ? Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildHeroPanel(),
                      ),
                    ),
                    Container(
                      width: 520,
                      padding: const EdgeInsets.fromLTRB(24, 28, 38, 28),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 8,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 420),
                                  child: _buildAuthPanel(
                                    compact: false,
                                    showLogin: showLogin,
                                    includeBrandHeader: false,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 16 : 20,
                      vertical: 16,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroPanelCompact(compact: compact),
                          const SizedBox(height: 22),
                          _buildAuthPanel(
                            compact: compact,
                            showLogin: showLogin,
                            includeBrandHeader: false,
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
}

class _AuthTabBar extends StatelessWidget {
  const _AuthTabBar({
    required this.selected,
    required this.onChanged,
  });

  final AuthShellTab selected;
  final ValueChanged<AuthShellTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1310),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1A2923)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AuthTabButton(
              text: 'Iniciar sesion',
              active: selected == AuthShellTab.login,
              onTap: () => onChanged(AuthShellTab.login),
            ),
          ),
          Expanded(
            child: _AuthTabButton(
              text: 'Registrarse',
              active: selected == AuthShellTab.register,
              onTap: () => onChanged(AuthShellTab.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthTabButton extends StatelessWidget {
  const _AuthTabButton({
    required this.text,
    required this.active,
    required this.onTap,
  });

  final String text;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF56C44A) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: active
            ? const [
                BoxShadow(
                  color: Color(0x24000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color:
                    active ? const Color(0xFF05120B) : const Color(0xFF97ACA1),
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginTabContent extends StatelessWidget {
  const _LoginTabContent({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.autovalidateMode,
    required this.loading,
    required this.onSubmit,
    required this.onForgotPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final AutovalidateMode autovalidateMode;
  final bool loading;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthFieldLabel(text: 'Correo electronico'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: emailController,
            hintText: 'tu@email.com',
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
          ),
          const SizedBox(height: 14),
          const AuthFieldLabel(text: 'Contrasena'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: passwordController,
            hintText: 'Tu contrasena',
            obscureText: true,
            validator: (value) =>
                validateRequired(value, message: 'Ingresa tu contrasena.'),
            onSubmitted: (_) {
              if (!loading) onSubmit();
            },
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: loading ? null : onForgotPassword,
              child: const Text(
                'Olvidaste tu contrasena?',
                style: TextStyle(color: Color(0xFF62D85E)),
              ),
            ),
          ),
          const SizedBox(height: 2),
          AuthPrimaryButton(
            text: 'Iniciar sesion',
            loading: loading,
            onPressed: loading ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

class _RegisterTabContent extends StatelessWidget {
  const _RegisterTabContent({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.autovalidateMode,
    required this.loading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final AutovalidateMode autovalidateMode;
  final bool loading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthFieldLabel(text: 'Nombre'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: nameController,
            hintText: 'Tu nombre',
            validator: (value) =>
                validateRequired(value, message: 'Ingresa tu nombre.'),
          ),
          const SizedBox(height: 14),
          const AuthFieldLabel(text: 'Correo electronico'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: emailController,
            hintText: 'tu@email.com',
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
          ),
          const SizedBox(height: 14),
          const AuthFieldLabel(text: 'Contrasena'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: passwordController,
            hintText: 'Crea tu contrasena',
            obscureText: true,
            validator: validatePasswordMin6,
          ),
          const SizedBox(height: 14),
          const AuthFieldLabel(text: 'Confirmar contrasena'),
          const SizedBox(height: 8),
          AuthTextInput(
            controller: confirmPasswordController,
            hintText: 'Confirma tu contrasena',
            obscureText: true,
            validator: (value) =>
                validatePasswordConfirmation(passwordController.text, value),
            onSubmitted: (_) {
              if (!loading) onSubmit();
            },
          ),
          const SizedBox(height: 18),
          AuthPrimaryButton(
            text: 'Crear cuenta',
            loading: loading,
            onPressed: loading ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

class _HeroStatCard extends StatelessWidget {
  const _HeroStatCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF05100C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF173028)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF5BD85B),
              fontSize: 40 / 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF91A69B),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
