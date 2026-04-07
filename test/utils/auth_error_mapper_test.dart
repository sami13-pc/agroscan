import 'package:books_mobile/utils/auth_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthErrorMapper.mapLoginError', () {
    test('mapea demasiados intentos por status 429 sin hablar de bloqueo', () {
      final message = AuthErrorMapper.mapLoginError({
        'status_code': 429,
        'message': 'Too many attempts.',
      });

      expect(
        message,
        'Demasiados intentos. Intenta nuevamente mas tarde.',
      );
    });

    test('mapea credenciales invalidas', () {
      final message = AuthErrorMapper.mapLoginError({
        'status_code': 422,
        'message': 'Credenciales invalidas.',
      });

      expect(message, 'Usuario o contrasena incorrectos.');
    });

    test('mapea correo no registrado cuando el backend lo informa', () {
      final message = AuthErrorMapper.mapLoginError({
        'status_code': 404,
        'message': 'No encontramos una cuenta con ese correo.',
      });

      expect(message, 'El correo electronico no esta registrado.');
    });
  });

  group('AuthErrorMapper.mapForgotPasswordError', () {
    test('mapea correo no registrado en recuperacion', () {
      final message = AuthErrorMapper.mapForgotPasswordError({
        'status_code': 404,
        'message': 'El correo no se encuentra registrado.',
      });

      expect(message, 'El correo electronico no esta registrado.');
    });
  });

  group('AuthErrorMapper.mapResetPasswordError', () {
    test('respeta mensaje backend cuando supera limite de intentos', () {
      final message = AuthErrorMapper.mapResetPasswordError({
        'status_code': 422,
        'message': 'Superaste el limite de intentos. Solicita un nuevo codigo.',
      });

      expect(message,
          'Superaste el limite de intentos. Solicita un nuevo codigo.');
    });

    test('mapea token/codigo invalido o expirado', () {
      final message = AuthErrorMapper.mapResetPasswordError({
        'status_code': 422,
        'message': 'El codigo expiro. Solicita uno nuevo.',
      });

      expect(
        message,
        'El enlace de recuperacion ha expirado o es invalido. Solicita uno nuevo.',
      );
    });

    test('mapea error de confirmacion', () {
      final message = AuthErrorMapper.mapResetPasswordError({
        'status_code': 422,
        'message': 'Las contrasenas no coinciden.',
      });

      expect(message, 'Debes confirmar correctamente la nueva contrasena.');
    });

    test('respeta mensaje backend cuando no aplica mapeo', () {
      final message = AuthErrorMapper.mapResetPasswordError({
        'status_code': 400,
        'message': 'Error personalizado del backend.',
      });

      expect(message, 'Error personalizado del backend.');
    });

    test('oculta mensajes tecnicos para el usuario', () {
      final message = AuthErrorMapper.mapLoginError(
        {'status_code': 500, 'message': 'SQLSTATE[HY000] stack trace...'},
        fallback: 'No se pudo iniciar sesion.',
      );

      expect(message, 'No se pudo iniciar sesion.');
    });
  });

  group('AuthErrorMapper.isTimeoutError', () {
    test('detecta timeout por status 408', () {
      final result = AuthErrorMapper.isTimeoutError({
        'status_code': 408,
        'message': 'Error temporal',
      });

      expect(result, isTrue);
    });

    test('detecta timeout por texto del mensaje', () {
      final result = AuthErrorMapper.isTimeoutError({
        'status_code': 500,
        'message': 'Request timeout while calling backend',
      });

      expect(result, isTrue);
    });

    test('no marca timeout para otros errores', () {
      final result = AuthErrorMapper.isTimeoutError({
        'status_code': 401,
        'message': 'Credenciales invalidas',
      });

      expect(result, isFalse);
    });
  });
}
