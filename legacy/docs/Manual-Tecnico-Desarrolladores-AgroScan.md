# Manual Tecnico para Desarrolladores - AgroScan IA

## Control del documento

| Campo | Valor |
|---|---|
| Proyecto | AgroScan IA |
| Tipo de documento | Manual tecnico para desarrolladores |
| Version | 1.0 |
| Fecha | 2026-02-24 |
| Estado | Vigente |
| Repositorio cliente | `agroscan - copia` (Flutter) |
| Repositorio backend esperado | `C:\laragon\www\agro` (Laravel/API) |

## Indice

1. Introduccion y contexto del sistema  
2. Objetivo general  
3. Esquema de requerimientos (casos de uso y requerimientos)  
4. Requisitos de hardware (minimos y recomendados)  
5. Software base (SO, servidor BD, servidor web, navegadores)  
6. Desarrollo (lenguajes y versiones)  
7. Estandares (frameworks, librerias, patrones)  
8. Seguridad (protocolos y controles implementados)  
9. Arquitectura (diagramas de componentes y clases)  
10. Modelo de datos (diagrama ER y diccionario de datos)  
11. Instalacion (prerrequisitos y pasos)  
12. Base de datos (scripts de creacion)  
13. Configuracion (parametros del sistema, roles y permisos)  
14. Despliegue (diagrama de despliegue, servidores y puertos)  
15. Errores comunes, causas y soluciones  
16. Matriz de cumplimiento del checklist solicitado

---

## 1. Introduccion y contexto del sistema

AgroScan IA es una aplicacion cliente desarrollada en Flutter que permite:
- autenticacion de usuarios (registro, login, recuperacion y reset de contrasena),
- gestion de conversaciones (chats),
- envio de consultas de texto y de imagen sobre plantas,
- analisis con IA (OpenAI/Gemini),
- persistencia del historial mediante API backend.

Contexto tecnico actual:
- El frontend Flutter vive en este repositorio.
- El backend se espera en un proyecto Laravel externo (`C:\laragon\www\agro`) expuesto como API REST.
- En desarrollo local se usa `http://127.0.0.1:8000/api` o `http://10.0.2.2:8000/api` para Android emulador.

## 2. Objetivo general

Definir la arquitectura, configuracion, instalacion, despliegue y operacion tecnica de AgroScan IA para que un equipo de desarrollo pueda construir, ejecutar, mantener y escalar el sistema de forma consistente.

Objetivo alcanzable porque:
- existe base de codigo funcional,
- existen endpoints y contratos identificados,
- hay pruebas automatizadas para componentes criticos del cliente.

## 3. Esquema de requerimientos (casos de uso y requerimientos)

### 3.1 Casos de uso principales

| ID | Caso de uso | Actor | Resultado esperado |
|---|---|---|---|
| CU-01 | Registrar cuenta | Usuario no autenticado | Cuenta creada y token de sesion |
| CU-02 | Iniciar sesion | Usuario no autenticado | Acceso al modulo de chat |
| CU-03 | Recuperar contrasena | Usuario no autenticado | Codigo/enlace de recuperacion emitido |
| CU-04 | Restablecer contrasena | Usuario no autenticado | Contrasena actualizada |
| CU-05 | Crear nueva consulta | Usuario autenticado | Chat creado |
| CU-06 | Enviar texto y/o imagen | Usuario autenticado | Respuesta IA mostrada y guardada |
| CU-07 | Ver historial de chats | Usuario autenticado | Listado y mensajes recuperados |
| CU-08 | Eliminar chat | Usuario autenticado | Chat removido de historial |
| CU-09 | Cerrar sesion | Usuario autenticado | Token invalidado o removido localmente |

### 3.2 Requerimientos funcionales (resumen)

- RF-01 Registro: `POST /auth/register`
- RF-02 Login: `POST /auth/login`
- RF-03 Forgot password: `POST /auth/forgot-password`
- RF-04 Reset password: `POST /auth/reset-password`
- RF-05 Logout: `POST /auth/logout`
- RF-06 CRUD basico de chats: `GET/POST/DELETE /chats`
- RF-07 Mensajes por chat: `GET /chats/{id}/messages`
- RF-08 Persistencia de mensajes: `POST /messages`
- RF-09 Analisis IA (OpenAI/Gemini) con soporte multimodal
- RF-10 Onboarding tecnico de primer uso: `/me` y `/me/onboarding-complete`

### 3.3 Requerimientos no funcionales (resumen)

- RNF-Rendimiento: timeout de cliente en 8 segundos.
- RNF-Seguridad: autenticacion por Bearer token, recomendacion de TLS en produccion.
- RNF-Disponibilidad: recuperacion controlada ante fallas de red/proveedor IA.
- RNF-Mantenibilidad: separacion modular (`screens`, `services`, `utils`, `widgets`).
- RNF-Portabilidad: Android, iOS, Windows, Linux, macOS y web (capacidad de plataforma Flutter).

## 4. Requisitos de hardware (minimos y recomendados)

### 4.1 Cliente

| Recurso | Minimo | Recomendado |
|---|---|---|
| CPU | 2 nucleos | 4 nucleos |
| RAM | 2 GB | 4 GB |
| Almacenamiento libre | 200 MB | 1 GB |
| Camara/Galeria | Acceso basico | Sensor >= 8 MP |

### 4.2 Servidor backend/API

| Recurso | Minimo | Recomendado |
|---|---|---|
| CPU | 2 vCPU | 4-8 vCPU |
| RAM | 4 GB | 8-16 GB |
| Disco | 80 GB SSD | 200+ GB SSD |
| Red | 20 Mbps simetricos | 100 Mbps simetricos |

## 5. Software base (SO, servidor BD, servidor web, navegadores)

| Componente | Version minima | Recomendado |
|---|---|---|
| SO cliente Android | Android 8 | Android 12+ |
| SO cliente iOS | iOS 13.0 | iOS 16+ |
| SO cliente Windows | Windows 10 | Windows 11 |
| SO servidor | Linux Ubuntu 22.04 LTS | Ubuntu 24.04 LTS |
| Servidor BD | MySQL 8.0 o PostgreSQL 14 | MySQL 8.4 LTS |
| Servidor web/API | Nginx 1.24+ o Apache 2.4+ | Nginx 1.26+ |
| Navegadores (si se usa Flutter web) | Chrome/Edge/Firefox/Safari vigentes | Ultimas 2 versiones estables |

## 6. Desarrollo (lenguajes y versiones)

| Tecnologia | Version observada/requerida | Uso |
|---|---|---|
| Flutter SDK | 3.35.6 (observada) | App cliente |
| Dart | 3.9.2 (observada) | Lenguaje principal |
| SDK constraint en proyecto | `>=3.3.0 <4.0.0` | Compatibilidad declarada |
| Kotlin/JVM | Java 11 target | Android runner |
| Swift | Runner iOS/macOS | Integracion plataforma |
| PHP (backend esperado) | 8.2+ | API Laravel |
| Laravel (backend esperado) | 12.x | API REST |

## 7. Estandares (frameworks, librerias, patrones)

### 7.1 Frameworks y librerias usadas

- Flutter (UI cross-platform)
- `http` (consumo de API REST y OpenAI HTTP)
- `shared_preferences` (persistencia local de token)
- `image_picker` (adjuntos de imagen)
- `google_generative_ai` (Gemini)
- `flutter_test` (pruebas de widget/unidad)
- `flutter_lints` (estilo y calidad de codigo)

### 7.2 Patrones y convenciones

- Service Layer: `ApiService`, `OpenAIService`, `GeminiService`.
- Dependency Inversion: interfaz `PlantAiService` para desacoplar proveedor IA.
- Inyeccion por constructor en UI para pruebas (`ChatScreen(aiService, apiService)`).
- Manejo central de validaciones y errores en `utils/`.
- Ruteo centralizado en `AppRoutes`.

## 8. Seguridad (protocolos y controles implementados)

### 8.1 Controles implementados

- Autenticacion por `Authorization: Bearer <token>`.
- Validaciones de entrada en cliente (email, password minima, confirmacion).
- Manejo de errores de autenticacion mapeados a mensajes seguros para UX.
- Timeouts de red para evitar bloqueos indefinidos.
- Uso de variables de entorno (`--dart-define`) para URL/API keys.

### 8.2 Protocolos recomendados obligatorios en produccion

- HTTPS con TLS 1.2+ entre clientes y backend.
- Rotacion periodica de claves API y secretos.
- Registros de auditoria para login, reset, creacion y eliminacion de chat.

### 8.3 Hallazgo critico actual

En `lib/utils/constants.dart` existen valores por defecto para claves de IA.  
Accion obligatoria antes de cualquier release:
- eliminar claves hardcodeadas,
- inyectar secretos solo por entorno seguro (CI/CD, vault o variables del host).

## 9. Arquitectura (diagramas de componentes y clases)

### 9.1 Diagrama de componentes

```mermaid
flowchart LR
  U[Usuario] --> APP[App Flutter]
  APP --> API[API Laravel /api]
  APP --> AI[Proveedor IA OpenAI o Gemini]
  API --> DB[(MySQL/PostgreSQL)]
  API --> ST[(Storage imagenes)]
```

### 9.2 Diagrama de clases (cliente Flutter)

```mermaid
classDiagram
  class IAPlantApp {
    +build(context)
  }

  class ChatScreen {
    +aiService: PlantAiService
    +apiService: ApiService
  }

  class ApiService {
    +register()
    +login()
    +forgotPassword()
    +resetPassword()
    +getChats()
    +createChat()
    +getMessages()
    +saveMessage()
    +logout()
  }

  class PlantAiService {
    <<interface>>
    +analyzePlant(question, imageBytes, mimeType)
  }

  class OpenAIService {
    +analyzePlant(question, imageBytes, mimeType)
  }

  class GeminiService {
    +analyzePlant(question, imageBytes, mimeType)
  }

  class AuthErrorMapper {
    +mapLoginError(response)
    +mapForgotPasswordError(response)
    +mapResetPasswordError(response)
  }

  ChatScreen --> ApiService
  ChatScreen --> PlantAiService
  OpenAIService ..|> PlantAiService
  GeminiService ..|> PlantAiService
```

## 10. Modelo de datos (diagrama ER y diccionario de datos)

### 10.1 Diagrama entidad-relacion (referencial)

```mermaid
erDiagram
  USERS ||--o{ CHATS : owns
  CHATS ||--o{ MESSAGES : contains
  USERS ||--o{ PASSWORD_RESETS : requests

  USERS {
    bigint id PK
    varchar name
    varchar email UNIQUE
    varchar password_hash
    enum role
    timestamp onboarding_seen_at
    timestamp created_at
    timestamp updated_at
  }

  CHATS {
    bigint id PK
    bigint user_id FK
    varchar title
    timestamp created_at
    timestamp updated_at
  }

  MESSAGES {
    bigint id PK
    bigint chat_id FK
    text prompt
    mediumtext response
    varchar image_url
    varchar model_provider
    varchar model_name
    timestamp created_at
    timestamp updated_at
  }

  PASSWORD_RESETS {
    bigint id PK
    bigint user_id FK
    char code
    timestamp expires_at
    timestamp used_at
    timestamp created_at
  }
```

### 10.2 Diccionario de datos (resumen)

| Tabla | Campo | Tipo | Regla |
|---|---|---|---|
| users | id | bigint | PK autoincrement |
| users | email | varchar(190) | unico, no nulo |
| users | role | enum | `user` o `admin` |
| users | onboarding_seen_at | timestamp | nullable |
| chats | id | bigint | PK autoincrement |
| chats | user_id | bigint | FK a `users.id` |
| chats | title | varchar(120) | no nulo |
| messages | id | bigint | PK autoincrement |
| messages | chat_id | bigint | FK a `chats.id` |
| messages | prompt | text | no nulo |
| messages | response | mediumtext | no nulo |
| messages | image_url | varchar(500) | nullable |
| password_resets | code | char(6) | codigo de recuperacion |

## 11. Instalacion (prerrequisitos y pasos)

### 11.1 Prerrequisitos

- Flutter SDK instalado (`flutter --version`).
- Android Studio o Visual Studio (para desktop Windows C++).
- Backend Laravel operativo y accesible.
- Claves de IA vigentes.

### 11.2 Instalacion del backend (referencia)

1. Clonar/abrir backend en `C:\laragon\www\agro`.
2. Usar `C:\laragon\bin\php\php-8.2.28-nts-Win32-vs16-x64\php.exe` como binario local de referencia.
3. Configurar `.env` (BD, cache, mail, tokens) y dejar `QUEUE_CONNECTION=sync` para desarrollo local.
4. Habilitar `extension=pdo_sqlite` y `extension=sqlite3` en `C:\laragon\bin\php\php-8.2.28-nts-Win32-vs16-x64\php.ini` para poder ejecutar `artisan test`.
5. Ejecutar migraciones y seeders segun el backend.
6. Levantar servidor API:
   - ejemplo local: `C:\laragon\bin\php\php-8.2.28-nts-Win32-vs16-x64\php.exe artisan serve --host=127.0.0.1 --port=8000`
7. Verificar endpoints `/api/auth/*`, `/api/chats`, `/api/messages`.

### 11.3 Instalacion y ejecucion del frontend Flutter

1. Instalar dependencias:
   - `flutter pub get`
2. Limpiar build (opcional):
   - `flutter clean`
3. Ejecutar en Windows:
   - `flutter run -d windows --dart-define=API_BASE_URL=http://127.0.0.1:8000/api --dart-define=OPENAI_API_KEY=***`
4. Ejecutar en Android emulador:
   - `flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000/api --dart-define=OPENAI_API_KEY=***`
5. Ejecutar pruebas:
   - `flutter test`
   - `C:\laragon\bin\php\php-8.2.28-nts-Win32-vs16-x64\php.exe artisan test`

Regla de calidad:
- no se permiten claves de IA hardcodeadas en `lib/utils/constants.dart`;
- toda clave debe llegar por `--dart-define` o por configuracion del entorno de ejecucion.

### 11.4 Prueba de humo recomendada

1. Registrar usuario.
2. Iniciar sesion.
3. Solicitar recuperacion de contrasena y validar mensaje generico + cooldown de reenvio.
4. Restablecer contrasena con codigo valido.
5. Crear chat.
6. Enviar texto y, luego, texto + imagen.
7. Confirmar persistencia en historial.
8. Cerrar sesion y validar token removido.

## 12. Base de datos (scripts de creacion)

Se incluye script de referencia para MySQL 8 en:

- `docs/database/agroscan_schema_mysql.sql`

Nota:
- el backend Laravel real puede usar migraciones propias; este script es baseline tecnico para ambientes de desarrollo/integracion.

## 13. Configuracion (parametros del sistema, roles y permisos)

### 13.1 Parametros del sistema

| Parametro | Tipo | Obligatorio | Descripcion |
|---|---|---|---|
| `API_BASE_URL` | string URL | Si | URL base del backend (`.../api`) |
| `OPENAI_API_KEY` | string | Si (si OpenAI activo) | Clave proveedor OpenAI |
| `GEMINI_API_KEY` | string | Si (si Gemini activo) | Clave proveedor Gemini |
| Timeout HTTP cliente | duracion | Si | 8 segundos |

### 13.2 Roles y permisos

| Rol | Permisos principales |
|---|---|
| Invitado | Registro, login, forgot/reset password |
| Usuario autenticado | CRUD de chats propios, consultas IA, logout, onboarding |
| Admin tecnico (backend/infra) | Gestion operativa, soporte, auditoria, respaldos, despliegue |

## 14. Despliegue (diagrama, servidores y puertos)

### 14.1 Diagrama de despliegue

```mermaid
flowchart TB
  subgraph Cliente
    M[App movil/desktop Flutter]
    W[Cliente web Flutter web opcional]
  end

  subgraph Backend
    N[Nginx/Apache]
    L[Laravel API]
  end

  subgraph Datos
    D[(MySQL/PostgreSQL)]
    S[(Storage de imagenes)]
  end

  subgraph Externo
    O[OpenAI API]
    G[Gemini API]
  end

  M -->|443 prod / 8000 dev| N
  W -->|443 prod / 8000 dev| N
  N -->|PHP-FPM| L
  L -->|3306/5432| D
  L -->|local/S3| S
  M -->|443| O
  M -->|443| G
```

### 14.2 Configuracion de servidores y puertos

| Componente | Puerto | Proposito |
|---|---|---|
| Backend API local | 8000 | Desarrollo |
| Backend API produccion | 443 | Trafico HTTPS |
| MySQL | 3306 | Persistencia SQL |
| PostgreSQL | 5432 | Persistencia SQL alternativa |
| OpenAI/Gemini | 443 | Consumo de IA externo |

## 15. Errores comunes, causas y soluciones

| Error comun | Posible causa | Solucion tecnica |
|---|---|---|
| No conecta al backend (`SocketException`) | API apagada o URL incorrecta | Verificar backend activo y `API_BASE_URL` correcta |
| Timeout al login/registro/chat | Latencia alta o API saturada | Revisar salud API, aumentar capacidad o optimizar endpoint |
| 404/405 en `/auth/*` | URL base sin `/api` o backend equivocado | Confirmar `API_BASE_URL` y que apunte a `agro` |
| 401/403 al consultar chats | Token vencido/invalido/no enviado | Re-login, validar header Bearer y expiracion de token |
| "Configura OPENAI_API_KEY..." | Clave no inyectada | Pasar `--dart-define=OPENAI_API_KEY=...` |
| Error de cuota Gemini | Limite free tier | Usar clave con cuota/facturacion activa |
| Falla al adjuntar imagen | MIME no valido o archivo pesado | Limitar a jpg/png/webp y tamano <= 5 MB |
| Demasiados intentos en login | Reintentos consecutivos del usuario | Esperar unos minutos y reintentar |
| Build Windows falla | Falta workload C++/toolchain | Instalar "Desktop development with C++" |
| Claves expuestas en cliente | Hardcode de secretos | Remover secretos del codigo y usar secretos por entorno |

## 16. Matriz de cumplimiento del checklist solicitado

| Item | Requisito | Estado | Evidencia en este manual |
|---|---|---|---|
| 1 | Indice detallado y organizado | Cumple | Seccion "Indice" |
| 2 | Introduccion con contexto claro | Cumple | Seccion 1 |
| 3 | Objetivo general definido y alcanzable | Cumple | Seccion 2 |
| 4 | Esquema de requerimientos con casos de uso y requerimientos | Cumple | Seccion 3 |
| 5 | Hardware minimo y recomendado | Cumple | Seccion 4 |
| 6 | Software base (SO, BD, web server, navegadores) | Cumple | Seccion 5 |
| 7 | Lenguajes y versiones de desarrollo | Cumple | Seccion 6 |
| 8 | Frameworks, librerias y patrones | Cumple | Seccion 7 |
| 9 | Protocolos de seguridad implementados | Cumple | Seccion 8 |
| 11 | Arquitectura con diagramas de componentes y clases | Cumple | Seccion 9 |
| 11 | Modelo de datos con ER y diccionario | Cumple | Seccion 10 |
| 13 | Prerrequisitos y pasos de instalacion | Cumple | Seccion 11 |
| 14 | Scripts de creacion de BD incluidos o referenciados | Cumple | Seccion 12 + script SQL |
| 15 | Parametros del sistema, roles y permisos | Cumple | Seccion 13 |
| 16 | Diagrama de despliegue, servidores y puertos | Cumple | Seccion 14 |
| 17 | Lista de errores comunes | Cumple | Seccion 15 |
| 18 | Causas posibles de errores | Cumple | Seccion 15 |
| 19 | Soluciones tecnicas efectivas por problema | Cumple | Seccion 15 |

---

Fin del manual.
