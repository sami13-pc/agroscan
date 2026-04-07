import 'package:books_mobile/routes/app_routes.dart';
import 'package:books_mobile/screens/forgot_password_screen.dart';
import 'package:books_mobile/screens/reset_password_screen.dart';
import 'package:books_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('flujo recuperar contrasena navega a pantalla de reseteo',
      (WidgetTester tester) async {
    final fakeApi = _FakeRecoveryApiService(
      forgotResult: {
        'message': 'Revisa tu correo.',
        'cooldown_seconds': 45,
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(apiService: fakeApi),
        routes: {
          AppRoutes.resetPassword: (_) =>
              ResetPasswordScreen(apiService: fakeApi),
        },
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'demo@agro.ai');
    final continueButton = find.widgetWithText(ElevatedButton, 'Continuar');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(fakeApi.forgotCalls, 1);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    final emailField =
        tester.widget<TextFormField>(find.byType(TextFormField).first);
    final emailEditableText =
        tester.widget<EditableText>(find.byType(EditableText).first);
    expect(emailField.controller?.text, 'demo@agro.ai');
    expect(emailEditableText.readOnly, isTrue);
  });

  testWidgets('flujo recuperar contrasena navega si backend responde 429',
      (WidgetTester tester) async {
    final fakeApi = _FakeRecoveryApiService(
      forgotResult: {
        'error': true,
        'status_code': 429,
        'message': 'Demasiados intentos.',
        'cooldown_seconds': 45,
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(apiService: fakeApi),
        routes: {
          AppRoutes.resetPassword: (_) =>
              ResetPasswordScreen(apiService: fakeApi),
        },
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'demo@agro.ai');
    final continueButton = find.widgetWithText(ElevatedButton, 'Continuar');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(fakeApi.forgotCalls, 1);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(find.textContaining('Recuperar en 45s'), findsOneWidget);
  });

  testWidgets('reseteo exitoso redirige a login', (WidgetTester tester) async {
    final fakeApi = _FakeRecoveryApiService(
      resetResult: {'message': 'Contrasena actualizada correctamente.'},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ResetPasswordScreen(apiService: fakeApi),
        routes: {
          AppRoutes.login: (_) => const _RouteProbe(text: 'login-ok'),
        },
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'demo@agro.ai');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), 'demo123');
    await tester.enterText(find.byType(TextFormField).at(3), 'demo123');

    final saveButton =
        find.widgetWithText(ElevatedButton, 'Guardar nueva contrasena');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(fakeApi.resetCalls, 1);
    expect(find.text('login-ok'), findsOneWidget);
  });

  testWidgets('reseteo no envia si confirmacion de contrasena no coincide',
      (WidgetTester tester) async {
    final fakeApi = _FakeRecoveryApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: ResetPasswordScreen(apiService: fakeApi),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'demo@agro.ai');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), 'demo123');
    await tester.enterText(find.byType(TextFormField).at(3), 'demo321');

    final saveButton =
        find.widgetWithText(ElevatedButton, 'Guardar nueva contrasena');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(fakeApi.resetCalls, 0);
    expect(
      find.text('Debes confirmar correctamente la nueva contrasena.'),
      findsOneWidget,
    );
  });
}

class _FakeRecoveryApiService extends ApiService {
  _FakeRecoveryApiService({
    this.forgotResult = const {'error': true, 'message': 'error'},
    this.resetResult = const {'error': true, 'message': 'error'},
  });

  final Map<String, dynamic> forgotResult;
  final Map<String, dynamic> resetResult;

  int forgotCalls = 0;
  int resetCalls = 0;

  @override
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    forgotCalls += 1;
    return forgotResult;
  }

  @override
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    resetCalls += 1;
    return resetResult;
  }
}

class _RouteProbe extends StatelessWidget {
  const _RouteProbe({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(text)),
    );
  }
}
