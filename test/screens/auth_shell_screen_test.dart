import 'package:books_mobile/routes/app_routes.dart';
import 'package:books_mobile/screens/auth_shell_screen.dart';
import 'package:books_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login exitoso navega al chat', (WidgetTester tester) async {
    final fakeApi = _FakeAuthApiService(
      loginResult: {'token': 'ok-token'},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthShellScreen(
          initialTab: AuthShellTab.login,
          apiService: fakeApi,
        ),
        routes: {
          AppRoutes.chat: (_) => const _RouteProbe(text: 'chat-ok'),
        },
      ),
    );

    await _openModulesIfWelcome(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'demo@agro.ai');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo123');

    final loginButton = find.widgetWithText(ElevatedButton, 'Iniciar sesion');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(fakeApi.loginCalls, 1);
    expect(find.text('chat-ok'), findsOneWidget);
  });

  testWidgets('registro exitoso muestra mensaje y cambia a login',
      (WidgetTester tester) async {
    final fakeApi = _FakeAuthApiService(
      registerResult: {
        'message': 'Cuenta creada correctamente.',
        'user': {'email': 'demo@agro.ai'}
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthShellScreen(
          initialTab: AuthShellTab.login,
          apiService: fakeApi,
        ),
      ),
    );

    await _openModulesIfWelcome(tester);

    final registerTab = find.text('Registrarse');
    await tester.ensureVisible(registerTab);
    await tester.tap(registerTab);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Demo User');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo@agro.ai');
    await tester.enterText(find.byType(TextFormField).at(2), 'demo123');
    await tester.enterText(find.byType(TextFormField).at(3), 'demo123');

    final createButton = find.widgetWithText(ElevatedButton, 'Crear cuenta');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(fakeApi.registerCalls, 1);
    expect(find.text('Cuenta creada correctamente.'), findsOneWidget);
    expect(find.text('Bienvenido de Nuevo'), findsOneWidget);
    expect(find.text('Crear Cuenta'), findsNothing);
    expect(find.byType(TextFormField).at(0), findsOneWidget);
    final loginEmailField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(0),
    );
    expect(loginEmailField.controller?.text, 'demo@agro.ai');
  });

  testWidgets('registro no envia si confirmar contrasena no coincide',
      (WidgetTester tester) async {
    final fakeApi = _FakeAuthApiService(
      registerResult: {'token': 'ok-token', 'message': 'Registro ok'},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthShellScreen(
          initialTab: AuthShellTab.login,
          apiService: fakeApi,
        ),
      ),
    );

    await _openModulesIfWelcome(tester);

    final registerTab = find.text('Registrarse');
    await tester.ensureVisible(registerTab);
    await tester.tap(registerTab);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Demo User');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo@agro.ai');
    await tester.enterText(find.byType(TextFormField).at(2), 'demo123');
    await tester.enterText(find.byType(TextFormField).at(3), 'demo321');

    final createButton = find.widgetWithText(ElevatedButton, 'Crear cuenta');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(fakeApi.registerCalls, 0);
    expect(
      find.text('Debes confirmar correctamente la nueva contrasena.'),
      findsOneWidget,
    );
  });

  testWidgets('no presenta overflow en desktop con altura reducida',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final fakeApi = _FakeAuthApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: AuthShellScreen(
          initialTab: AuthShellTab.login,
          apiService: fakeApi,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _openModulesIfWelcome(tester);
    await tester.pumpAndSettle();

    final exception = tester.takeException();
    expect(exception, isNull);
    expect(find.text('Bienvenido de Nuevo'), findsOneWidget);
  });

  testWidgets('en layout compacto muestra hero arriba de modulos auth',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final fakeApi = _FakeAuthApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: AuthShellScreen(
          initialTab: AuthShellTab.login,
          apiService: fakeApi,
        ),
      ),
    );

    await _openModulesIfWelcome(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('Deteccion avanzada de enfermedades en plantas'),
      findsOneWidget,
    );
    expect(find.text('Bienvenido de Nuevo'), findsOneWidget);
  });
}

Future<void> _openModulesIfWelcome(WidgetTester tester) async {
  final startButton = find.text('Empecemos');
  if (startButton.evaluate().isNotEmpty) {
    await tester.tap(startButton);
    await tester.pumpAndSettle();
  }
}

class _FakeAuthApiService extends ApiService {
  _FakeAuthApiService({
    this.loginResult = const {'error': true, 'message': 'error'},
    this.registerResult = const {'error': true, 'message': 'error'},
  });

  final Map<String, dynamic> loginResult;
  final Map<String, dynamic> registerResult;

  int loginCalls = 0;
  int registerCalls = 0;

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    loginCalls += 1;
    return loginResult;
  }

  @override
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    registerCalls += 1;
    return registerResult;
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
