import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

bool isAuthCompactLayout(BuildContext context) {
  return MediaQuery.sizeOf(context).width < 390;
}

void showAuthSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: const Color(0xFF101816),
      content: Text(
        message,
        style: const TextStyle(color: Color(0xFFE4EFEA)),
      ),
    ),
  );
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    super.key,
    required this.compact,
    this.subtitle,
  });

  final bool compact;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;

    return Column(
      children: [
        Container(
          width: compact ? 56 : 60,
          height: compact ? 56 : 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF0B7D3A),
            border: Border.all(color: const Color(0xFF0B7D3A), width: 1.2),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/logo2.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.eco_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'AgroScan IA',
          style: TextStyle(
            color: Color(0xFFE9F3EE),
            fontSize: 34,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (hasSubtitle) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFB8CAC0),
              fontSize: 16,
            ),
          ),
        ],
      ],
    );
  }
}

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({
    super.key,
    required this.compact,
    required this.child,
  });

  final bool compact;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 20,
        compact ? 16 : 20,
        compact ? 16 : 20,
        compact ? 14 : 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF070E0C),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1A2722)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthDisclaimerText extends StatelessWidget {
  const AuthDisclaimerText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'AgroScan IA es una herramienta informativa. Consulta siempre con un especialista.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFFA5B9AF),
        fontSize: 13,
        height: 1.3,
      ),
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        color: Color(0xFFD9E8DF),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class AuthTextInput extends StatefulWidget {
  const AuthTextInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.inputFormatters,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthTextInput> createState() => _AuthTextInputState();
}

class _AuthTextInputState extends State<AuthTextInput> {
  bool _revealingPassword = false;

  void _setReveal(bool value) {
    if (_revealingPassword == value) return;
    setState(() => _revealingPassword = value);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText && !_revealingPassword,
      readOnly: widget.readOnly,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        hintText: widget.hintText,
        filled: true,
        fillColor: const Color(0xFF040A08),
        hintStyle: const TextStyle(color: Color(0xFF96A99F)),
        suffixIcon: widget.obscureText
            ? GestureDetector(
                onTapDown: (_) => _setReveal(true),
                onTapUp: (_) => _setReveal(false),
                onTapCancel: () => _setReveal(false),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Icon(
                    _revealingPassword
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: const Color(0xFF8BA097),
                  ),
                ),
              )
            : null,
        errorStyle: const TextStyle(color: Color(0xFFE88989)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1A2923)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1A2923)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF58D057), width: 1.4),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.text,
    required this.loading,
    required this.onPressed,
  });

  final String text;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF56C44A),
          foregroundColor: const Color(0xFF03120A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: onPressed,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF03120A),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
