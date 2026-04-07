import 'package:books_mobile/utils/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateRequired', () {
    test('retorna mensaje si esta vacio', () {
      expect(
        validateRequired('', message: 'Campo obligatorio'),
        'Campo obligatorio',
      );
    });

    test('retorna null si tiene valor', () {
      expect(
        validateRequired('ok', message: 'Campo obligatorio'),
        isNull,
      );
    });
  });

  group('validateEmail', () {
    test('retorna mensaje requerido cuando esta vacio', () {
      expect(
        validateEmail(''),
        'Ingresa tu correo electronico.',
      );
    });

    test('retorna mensaje de formato cuando no es valido', () {
      expect(
        validateEmail('correo-invalido'),
        'Ingresa un correo electronico valido.',
      );
    });

    test('retorna null con email valido', () {
      expect(
        validateEmail('usuario@example.com'),
        isNull,
      );
    });
  });

  group('validatePasswordMin6', () {
    test('retorna mensaje requerido cuando esta vacia', () {
      expect(
        validatePasswordMin6(''),
        'Ingresa una contrasena.',
      );
    });

    test('retorna mensaje por longitud menor a 6', () {
      expect(
        validatePasswordMin6('12345'),
        'La contrasena debe tener al menos 6 caracteres.',
      );
    });

    test('retorna null con contrasena valida', () {
      expect(
        validatePasswordMin6('123456'),
        isNull,
      );
    });
  });

  group('validatePasswordConfirmation', () {
    test('retorna mensaje requerido cuando falta confirmacion', () {
      expect(
        validatePasswordConfirmation('123456', ''),
        'Confirma la nueva contrasena.',
      );
    });

    test('retorna mensaje si no coincide', () {
      expect(
        validatePasswordConfirmation('123456', '123457'),
        'Debes confirmar correctamente la nueva contrasena.',
      );
    });

    test('retorna null cuando coincide', () {
      expect(
        validatePasswordConfirmation('123456', '123456'),
        isNull,
      );
    });
  });
}
