# books_mobile

Proyecto Flutter con soporte para Windows Desktop y dispositivos moviles.

## Requisitos

- Flutter SDK 3.x (estable)
- Visual Studio con "Desktop development with C++" para compilar en Windows
- Windows desktop habilitado en Flutter:
  - `flutter config --enable-windows-desktop`

## Ejecucion en Windows

1. Limpiar artefactos:
   - `flutter clean`
2. Instalar dependencias:
   - `flutter pub get`
3. Ejecutar en Windows:
   - `flutter run -d windows`

## Configuracion del backend (error de servidor)

Backend esperado para esta app:
- `C:\laragon\www\agro`

Modo local soportado:
- Backend levantado con `C:\laragon\bin\php\php-8.2.28-nts-Win32-vs16-x64\php.exe artisan serve --host=127.0.0.1 --port=8000`
- `QUEUE_CONNECTION=sync` en `C:\laragon\www\agro\.env`
- PHP local con `extension=pdo_sqlite` y `extension=sqlite3` habilitadas para ejecutar `artisan test`

Importante:
- No levantes `agro` y `agroscan` al mismo tiempo en `127.0.0.1:8000`.
- Si el puerto 8000 apunta al proyecto equivocado, login/registro fallaran por endpoint invalido.

Si necesitas otra URL, ejecuta con `API_BASE_URL` explicita:

- Windows:
  - `flutter run -d windows --dart-define=API_BASE_URL=http://127.0.0.1:8000/api`
- Android emulador:
  - `flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api`
- Android fisico (misma red local):
  - `flutter run --dart-define=API_BASE_URL=http://TU_IP_LOCAL:8000/api`

## Notas de reparacion aplicadas

- `API_BASE_URL` ya no queda fija a una IP LAN; ahora usa `--dart-define` o fallback por plataforma.
- Las claves `OPENAI_API_KEY` y `GEMINI_API_KEY` se gestionan solo en backend y en variables de entorno seguras.
- El flujo OTP volvio a usar cooldown de reenvio y limite de intentos en backend.
- `flutter analyze`, `flutter test`, `flutter build web`, `flutter build windows` y `artisan test` quedan validados en local.
- Se actualizaron y ordenaron dependencias en `pubspec.yaml`.
- Se definieron rutas de navegacion centralizadas y manejo basico de errores en `lib/main.dart`.
- Se usa navegacion por rutas nombradas para evitar importaciones cruzadas fragiles.
- La carpeta efimera de plugins de Windows debe regenerarse automaticamente con `flutter pub get` y `flutter run -d windows`.
