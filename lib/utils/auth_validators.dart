final RegExp _emailRegex =
    RegExp(r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$", caseSensitive: false);

String? validateRequired(String? value, {required String message}) {
  if (value == null || value.trim().isEmpty) {
    return message;
  }
  return null;
}

String? validateEmail(String? value) {
  final required = validateRequired(
    value,
    message: 'Ingresa tu correo electronico.',
  );
  if (required != null) return required;

  if (!_emailRegex.hasMatch(value!.trim())) {
    return 'Ingresa un correo electronico valido.';
  }
  return null;
}

String? validatePasswordMin6(String? value) {
  final required = validateRequired(
    value,
    message: 'Ingresa una contrasena.',
  );
  if (required != null) return required;

  if (value!.length < 6) {
    return 'La contrasena debe tener al menos 6 caracteres.';
  }
  return null;
}

String? validatePasswordConfirmation(String? password, String? confirmation) {
  final required = validateRequired(
    confirmation,
    message: 'Confirma la nueva contrasena.',
  );
  if (required != null) return required;

  if ((password ?? '') != confirmation) {
    return 'Debes confirmar correctamente la nueva contrasena.';
  }
  return null;
}
