import 'package:flutter/material.dart';

import 'auth_shell_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthShellScreen(initialTab: AuthShellTab.login);
  }
}
