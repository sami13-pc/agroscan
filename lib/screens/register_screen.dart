import 'package:flutter/material.dart';

import 'auth_shell_screen.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthShellScreen(initialTab: AuthShellTab.register);
  }
}
