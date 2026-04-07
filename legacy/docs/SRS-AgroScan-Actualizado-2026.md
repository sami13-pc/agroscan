# Especificación de Requisitos de Software (ERS/SRS) - AgroScan IA

## Control del documento

| Campo | Valor |
|---|---|
| Proyecto | AgroScan IA |
| Versión | 2.1 |
| Fecha | 2026-02-23 |
| Estado | Propuesta actualizada para revisión académica |
| Estándar de referencia | ISO/IEC/IEEE 29148 (estructura adaptada) |

## Contenido

1. Introducción  
1.1 Propósito  
1.2 Objetivo general  
1.3 Objetivos específicos  
1.4 Alcance  
1.5 Personal involucrado  
1.6 Definiciones, acrónimos y abreviaturas  
1.7 Referencias  
1.8 Resumen  
2. Descripción general  
2.1 Perspectiva del producto  
2.2 Funcionalidad del producto (Figura 1)  
2.3 Características de los usuarios  
2.4 Restricciones  
2.5 Suposiciones y dependencias  
2.6 Datos de operación y carga  
2.7 Criticidad y consecuencias de fallos  
2.8 Gestión de cambios y evolución previsible  
3. Requisitos específicos  
3.1 Requisitos comunes de interfaces  
3.1.1 Interfaces de usuario  
3.1.2 Interfaces de hardware  
3.1.3 Interfaces de software  
3.1.4 Interfaces de comunicación y red  
3.2 Requisitos funcionales  
3.3 Requisitos no funcionales  
3.4 Tablas formales de entradas  
3.5 Tablas formales de salidas  
3.6 Requisitos de base de datos y permanencia de datos  
3.7 Instalación y entorno  
3.8 Matriz de trazabilidad completa  
3.9 Método de verificación por RNF  
4. Anexos de calidad  
4.1 Matriz de cumplimiento checklist (1-90)  
4.2 Información faltante y supuestos cerrados  
4.3 Unidades de medida y convenciones  

---

## 1. Introducción

### 1.1 Propósito

Este documento presenta la Especificación de Requisitos de Software (ERS) de AgroScan IA. Su finalidad es definir de manera clara, verificable y trazable los requisitos para una solución móvil de soporte agrícola basada en chat con inteligencia artificial.

La solución busca reemplazar consultas informales sin trazabilidad por un flujo estructurado que permita:
- autenticación segura,
- consulta por texto e imagen,
- almacenamiento histórico,
- recuperación de información por conversación.

### 1.2 Objetivo general

Desarrollar una aplicación móvil (cliente Flutter + API backend) que permita a agricultores registrar consultas sobre cultivos, adjuntar imágenes y recibir recomendaciones asistidas por IA de forma confiable, trazable y segura.

### 1.3 Objetivos específicos

1. Implementar autenticación completa: registro, inicio de sesión, recuperación y restablecimiento de contraseña.
2. Permitir envío de consultas por texto e imagen desde dispositivo móvil.
3. Guardar cada interacción (prompt/respuesta) en historial por usuario y chat.
4. Aplicar validaciones de entrada y mensajes de error consistentes.
5. Definir criterios de rendimiento, disponibilidad, seguridad y recuperación.
6. Asegurar trazabilidad entre necesidades, requisitos, módulos técnicos y pruebas.

### 1.4 Alcance

Incluye:
- registro e inicio/cierre de sesión,
- recuperación y restablecimiento de contraseña,
- creación/listado/apertura/eliminación de chats,
- envío de consultas con texto e imagen opcional,
- consumo de proveedor IA (OpenAI/Gemini),
- persistencia de mensajes y metadatos en backend.

No incluye en esta versión:
- exportación de chats a PDF/Excel,
- diagnósticos agronómicos certificados legalmente,
- operación offline completa,
- integración con sensores IoT o estaciones meteorológicas.

### 1.5 Personal involucrado

| Rol | Responsabilidad principal |
|---|---|
| Product Owner / Stakeholder académico | Definir alcance funcional y aprobar entregables |
| Desarrollo Flutter | UI móvil, validaciones, consumo de API y proveedor IA |
| Desarrollo Backend Laravel | Autenticación, chats, mensajes, persistencia y seguridad API |
| QA | Diseño/ejecución de pruebas funcionales y no funcionales |
| DevOps/Infraestructura | Despliegue, monitoreo, backups, continuidad operativa |

### 1.6 Definiciones, acrónimos y abreviaturas

- ERS/SRS: Especificación de Requisitos de Software.
- RF: Requisito funcional.
- RNF: Requisito no funcional.
- API: Application Programming Interface.
- Prompt: Texto de consulta enviado por el usuario.
- Response: Respuesta generada por el proveedor IA.
- Chat: Conversación lógica que agrupa mensajes.
- RTO: Recovery Time Objective (tiempo máximo de recuperación).
- RPO: Recovery Point Objective (pérdida máxima de datos aceptable).
- SLA: Service Level Agreement.
- MIME: Tipo de contenido de archivo (ejemplo: `image/jpeg`).

### 1.7 Referencias

| Referencia | Tipo | Ruta/Fuente |
|---|---|---|
| Código Flutter | Implementación | `lib/screens`, `lib/services`, `lib/utils` |
| Documento SRS previo | Base documental | `docs/SRS-AgroScan-v1.md` |
| Historia de usuario actualizada | Base documental | `docs/Historia_Usuario_AgroScan_IA_Actualizada_Chat.md` |
| Contrato de API backend | Integración | Endpoints `/api/auth`, `/api/chats`, `/api/messages` |

### 1.8 Resumen

AgroScan IA centraliza el flujo de consulta agrícola en una aplicación móvil con respaldo API. El usuario autenticado crea conversaciones, envía consultas de texto e imagen, recibe respuesta IA y conserva trazabilidad histórica. El documento define requisitos funcionales/no funcionales con parámetros medibles para implementación y verificación independiente.

---

## 2. Descripción general

### 2.1 Perspectiva del producto

AgroScan IA es un sistema cliente-servidor compuesto por:
- App Flutter (Android/Windows para pruebas).
- API Laravel con autenticación y persistencia.
- Proveedor de IA externo (OpenAI como principal, Gemini como alterno).
- Base de datos SQL y almacenamiento de imágenes.

### 2.2 Funcionalidad del producto (Figura 1)

**Figura 1. Arquitectura funcional de AgroScan IA**

```mermaid
flowchart TD
  U[Usuario agricultor] --> A[App Flutter]
  A --> B[API Laravel /auth]
  A --> C[API Laravel /chats /messages]
  A --> D[Proveedor IA OpenAI/Gemini]
  C --> E[(BD SQL)]
  C --> F[(Storage de imágenes)]
  D --> A
```

Flujo resumido:
1. El usuario se autentica.
2. Crea o abre un chat.
3. Envía texto y/o imagen.
4. La app solicita análisis al proveedor IA.
5. La app guarda prompt/response en backend.
6. El historial queda disponible por chat.

### 2.3 Características de los usuarios

| Tipo de usuario | Capacidades esperadas | Necesidad principal |
|---|---|---|
| Usuario no autenticado | Manejo básico de formularios | Registro, login, recuperación de acceso |
| Agricultor autenticado | Uso básico de chat, carga de imagen | Diagnóstico orientativo y trazabilidad |
| Administrador técnico | Soporte operativo | Monitoreo, respaldo, continuidad y seguridad |

### 2.4 Restricciones

- Orientación móvil principal vertical (`portraitUp`).
- Dependencia de conectividad para análisis IA.
- Timeout cliente para llamadas críticas: 8 segundos.
- Rutas protegidas requieren token Bearer.
- Flujo de IA depende de cuota/estado del proveedor externo.

### 2.5 Suposiciones y dependencias

Suposiciones:
- Backend API está disponible en `API_BASE_URL`.
- Claves de IA se inyectan por entorno (`dart-define`).
- Usuario concede permisos de galería/cámara cuando adjunta imagen.

Dependencias:
- Flutter/Dart,
- Laravel/PHP,
- Base de datos SQL,
- librerías cliente (`http`, `image_picker`, `shared_preferences`).

### 2.6 Datos de operación y carga

**Tabla 2.6-1. Parámetros de operación y carga**

| Parámetro | Valor definido |
|---|---|
| Usuarios totales esperados (12 meses) | 2,000 |
| Usuarios concurrentes esperados | 120 |
| Consultas IA por minuto (promedio) | 40 rpm |
| Consultas IA por minuto (pico 5 min) | 80 rpm |
| Tamaño máximo de imagen | 5 MB |
| Formatos permitidos | JPEG, PNG, WEBP |
| Tiempo máximo de respuesta IA aceptable | 8 s |
| Disponibilidad mínima esperada | 99.5% mensual |
| RTO objetivo | 4 horas |
| RPO objetivo | 24 horas |
| Retención de chats | 24 meses (o eliminación solicitada por usuario) |

### 2.7 Criticidad y consecuencias de fallos

Clasificación general: **sistema informativo-operacional** (no crítico para vida humana), con impacto alto en continuidad del servicio de consulta.

**Tabla 2.7-1. Consecuencias de fallos principales**

| Falla | Consecuencia | Severidad | Recuperación esperada |
|---|---|---|---|
| Caída API de autenticación | No acceso de usuarios | Alta | Restablecer servicio en <= RTO |
| Caída API de chats/mensajes | No carga o guardado de historial | Alta | Reintento y restauración por backup |
| Caída proveedor IA | Sin respuesta de análisis | Alta | Mensaje controlado y reintento |
| Error de red/timeout | Solicitud incompleta | Media | Reintento por usuario |
| Falla de almacenamiento de imagen | Mensaje sin adjunto o error | Media | Reenvío de imagen |
| Falla de base de datos | Riesgo de pérdida de trazabilidad | Alta | Restauración con RPO definido |

### 2.8 Gestión de cambios y evolución previsible

**Tabla 2.8-1. Probabilidad de cambio por módulo**

| Módulo | Probabilidad de cambio | Motivo |
|---|---|---|
| Integración IA (`openai_service`, `gemini_service`) | Alta | Cambios frecuentes de modelos, costos y políticas |
| UI/UX chat | Alta | Iteraciones por usabilidad y feedback real |
| Autenticación frontend | Media | Reglas de seguridad/validación pueden crecer |
| API backend de chats | Media | Ajustes de rendimiento y auditoría |
| Persistencia histórica | Baja | Modelo de datos relativamente estable |
| Infraestructura de despliegue | Media | Escalado, backup y monitoreo por crecimiento |

Evolución previsible:
1. Migrar invocación de IA hacia backend para ocultar claves.
2. Implementar límites de tasa por usuario.
3. Incorporar tableros de analítica de uso/calidad.
4. Añadir exportación de historial bajo permisos.

---

## 3. Requisitos específicos

### 3.1 Requisitos comunes de interfaces

### 3.1.1 Interfaces de usuario

Pantallas contempladas:
- bienvenida y splash,
- login y registro,
- recuperación y reset de contraseña,
- chat principal (lista de chats, conversación, adjunto de imagen, envío de mensaje).

Interacciones humano-computadora:
- formularios con validación de campo,
- feedback inmediato de error y éxito,
- confirmación para operaciones destructivas (eliminar chat),
- indicador de estado durante envío y carga.

### 3.1.2 Interfaces de hardware

**Tabla 3.1.2-1. Requisitos hardware operativos**

| Recurso | Mínimo | Máximo recomendado para fase actual |
|---|---|---|
| CPU servidor | 2 vCPU | 8 vCPU |
| RAM servidor (memoria principal) | 4 GB | 16 GB |
| Almacenamiento servidor | 80 GB SSD | 500 GB SSD |
| Dispositivo cliente | Android 8+ / Windows 10+ | Android 14+ / Windows 11 |
| Cámara/Galería | Soporte básico de imagen | Cámara de mayor resolución |

### 3.1.3 Interfaces de software

**Tabla 3.1.3-1. Plataforma y herramientas de software**

| Componente | Versión mínima | Uso |
|---|---|---|
| Flutter | 3.16+ | Cliente móvil |
| Dart | 3.3+ | Lenguaje app |
| PHP | 8.2+ | Backend |
| Laravel | 12.x | API REST |
| MySQL/PostgreSQL | MySQL 8+ / PostgreSQL 14+ | Persistencia |
| OpenAI API | v1 HTTP | Análisis IA principal |
| Google Generative AI SDK | Actual estable | Análisis IA alterno |

Productos de software adquiridos/terceros usados:
- proveedor IA (OpenAI/Gemini),
- hosting VPS/Cloud,
- motor de base de datos.

### 3.1.4 Interfaces de comunicación y red

**Tabla 3.1.4-1. Especificación de red**

| Parámetro | Especificación |
|---|---|
| Protocolo | HTTPS (TLS 1.2+) |
| Formato de intercambio | JSON y `multipart/form-data` |
| Puertos | 443 (prod), 8000 (dev local) |
| Autenticación API | `Authorization: Bearer <token>` |
| Timeout cliente | 8 segundos |
| Conexiones concurrentes estimadas | 120 cliente-backend, 40 cliente-IA (promedio) |
| Throughput backend objetivo | 30 req/s sostenidas, 60 req/s pico corto |
| Latencia objetivo cliente-backend | <= 150 ms promedio |
| Latencia objetivo cliente-IA | <= 600 ms promedio de red (sin inferencia) |
| Ancho de banda mínimo servidor | 20 Mbps simétricos |
| Reintentos automáticos | No implementados en cliente v2.1 |

### 3.2 Requisitos funcionales

**Tabla 3.2-1. Requisitos funcionales completos**

| ID | Requisito funcional | Fuente | Prioridad | Probabilidad de cambio | Entradas | Procesamiento exitoso | Procesamiento no exitoso | Salidas | Restricciones/Seguridad | BD/Storage | Verificación |
|---|---|---|---|---|---|---|---|---|---|---|---|
| RF-01 | Registro de usuario | Historia usuario Auth | Alta | Media | `name`, `email`, `password` | Crea usuario y token inicial | Muestra errores de validación/duplicado | JSON con token/mensaje | Validar formato email y contraseña mínima | `users` | Prueba API + UI |
| RF-02 | Inicio de sesión | Historia usuario Agr1 | Alta | Media | `email`, `password` | Autentica y abre flujo chat | Mensaje de credenciales inválidas o bloqueo | Token + sesión activa | Token obligatorio para rutas privadas | `users`, token local | Prueba manual y casos alternos |
| RF-03 | Solicitar recuperación de contraseña | Historia usuario Agr2 | Alta | Baja | `email` | Envía correo/enlace o respuesta estándar | Mensaje de error controlado | `message` | No revelar datos sensibles de cuenta | `users`, logs auth | Prueba funcional |
| RF-04 | Restablecer contraseña | Historia usuario Agr2 | Alta | Baja | `email`, `code`, `password`, `password_confirmation` | Actualiza contraseña y redirige a login | Mensaje código inválido/expirado/confirmación errónea | `message` | Código temporal y validación estricta | `users` | Pruebas de validación |
| RF-05 | Cerrar sesión | Seguridad sesión | Alta | Baja | token sesión | Invalida sesión local/remota | Si falla backend, limpiar token local | Confirmación de salida | Invalidar token y limpiar estado | token local | Prueba manual |
| RF-06 | Crear chat | Flujo conversación | Alta | Media | `title` | Crea conversación nueva | Mensaje de error de red | Chat creado (`id`) | Requiere autenticación | `chats` | Prueba API |
| RF-07 | Listar y abrir chats | Flujo historial | Alta | Baja | token | Recupera chats y mensajes | Error controlado sin cerrar sesión | Lista chats/mensajes | Solo chats del usuario autenticado | `chats`, `messages` | Prueba autorización |
| RF-08 | Enviar consulta textual | Flujo IA | Alta | Alta | `prompt`, `chat_id` | Solicita análisis y muestra respuesta | Muestra error controlado | Respuesta IA + persistencia | Sanitizar entrada UTF-8 | `messages` | Prueba end-to-end |
| RF-09 | Enviar imagen con/sin texto | Flujo IA multimodal | Alta | Alta | `image`, `mimeType`, `prompt?` | Envía imagen, obtiene análisis | Error de formato/tamaño/red | Respuesta IA + URL imagen | MIME y tamaño válidos | `messages`, storage | Prueba multimodal |
| RF-10 | Persistir prompt/response | Trazabilidad | Alta | Baja | `chat_id`, `prompt`, `response`, `image?` | Guarda mensaje completo | Notifica fallo de guardado | Registro persistido | Integridad y ownership por usuario | `messages` | Verificación DB/API |
| RF-11 | Eliminar chat | Gestión de historial | Media | Baja | `chat_id` | Elimina chat del usuario | Notifica fallo y conserva estado | Confirmación de eliminación | Confirmación explícita del usuario | `chats`, `messages` | Prueba manual |
| RF-12 | Manejo de errores funcionales | UX y soporte | Alta | Media | errores backend/IA | Traduce y muestra mensaje claro | Evita caídas de UI | Mensaje amigable en UI | Sin exponer secretos internos | logs/app state | Pruebas de error |
| RF-13 | Onboarding de primer uso | Usabilidad | Media | Media | estado `onboarding_seen_at` | Muestra tutorial inicial una vez | Si falla, no bloquea chat | Estado onboarding completado | No bloquear flujo principal | `users` | Prueba de flujo |

### 3.3 Requisitos no funcionales

**Tabla 3.3-1. RNF definidos con métricas**

| ID | Categoría | Requisito | Métrica / Umbral | Prioridad | Probabilidad de cambio |
|---|---|---|---|---|---|
| RNF-R1 | Rendimiento | Respuesta API auth/chat | <= 3 s p95 en red local/institucional | Alta | Media |
| RNF-R2 | Rendimiento | Respuesta total IA en cliente | <= 8 s (timeout cliente) | Alta | Alta |
| RNF-R3 | Rendimiento | Throughput backend | >= 30 req/s sostenidas | Media | Media |
| RNF-S1 | Seguridad | Cifrado en tránsito | TLS 1.2+ obligatorio | Alta | Baja |
| RNF-S2 | Seguridad | Control de acceso | Token Bearer + validación de ownership | Alta | Baja |
| RNF-S3 | Seguridad | Gestión de secretos | Claves IA por entorno, no hardcode release | Alta | Media |
| RNF-S4 | Seguridad | Auditoría mínima | Logs de auth, errores y operaciones críticas | Alta | Media |
| RNF-F1 | Fiabilidad | Tolerancia a fallos de proveedor IA | Error controlado sin caída de app | Alta | Media |
| RNF-F2 | Fiabilidad | Integridad de historial | 0 registros huérfanos por `chat_id` válido | Alta | Baja |
| RNF-D1 | Disponibilidad | Disponibilidad mensual | >= 99.5% | Alta | Media |
| RNF-D2 | Recuperación | RTO | <= 4 horas | Alta | Media |
| RNF-D3 | Recuperación | RPO | <= 24 horas | Alta | Media |
| RNF-M1 | Mantenibilidad | Arquitectura modular | Separación `screens/services/utils` | Media | Baja |
| RNF-M2 | Mantenibilidad | Calidad de código | `flutter analyze` sin errores críticos | Media | Media |
| RNF-P1 | Portabilidad | Plataformas cliente | Android principal + Windows soporte de pruebas | Media | Media |
| RNF-P2 | Portabilidad | Configuración por entorno | Soporte `--dart-define` para URLs y claves | Alta | Baja |

### 3.4 Tablas formales de entradas

**Tabla 3.4-1. Entradas por función (fuente, precisión, rango, frecuencia, formato)**

| Función | Campo | Fuente de entrada | Formato | Precisión / Validación | Rango permitido | Frecuencia máxima | Obligatorio |
|---|---|---|---|---|---|---|---|
| Registro | `name` | Form UI registro | Texto UTF-8 | No vacío | 1..100 chars | 10 intentos/min por IP | Sí |
| Registro | `email` | Form UI registro | Email RFC básico | Regex email válido | 5..254 chars | 10 intentos/min por IP | Sí |
| Registro | `password` | Form UI registro | Texto | Mínimo 6 caracteres | 6..72 chars | 10 intentos/min por IP | Sí |
| Login | `email` | Form UI login | Email | Formato válido | 5..254 chars | 20 intentos/min por IP | Sí |
| Login | `password` | Form UI login | Texto | No vacío | 1..72 chars | 20 intentos/min por IP | Sí |
| Forgot password | `email` | Form UI recover | Email | Formato válido | 5..254 chars | 5 solicitudes/15 min por usuario | Sí |
| Reset password | `email` | Form UI reset | Email | Formato válido | 5..254 chars | 5 solicitudes/15 min por usuario | Sí |
| Reset password | `code` | Form UI o URL | Texto numérico | 6 dígitos exactos | `000000`..`999999` | 5 intentos/15 min por usuario | Sí |
| Reset password | `password` | Form UI reset | Texto | Mínimo 6 caracteres | 6..72 chars | 5 intentos/15 min por usuario | Sí |
| Reset password | `password_confirmation` | Form UI reset | Texto | Igual a `password` | 6..72 chars | 5 intentos/15 min por usuario | Sí |
| Crear chat | `title` | UI chat | Texto UTF-8 | No vacío | 1..120 chars | 30 chats/h por usuario | Sí |
| Mensaje chat | `prompt` | Caja de texto chat | Texto UTF-8 | Requerido si no hay imagen | 1..1000 chars | 30 consultas/h por usuario | Condicional |
| Mensaje chat | `image` | Galería/cámara | Binario | MIME permitido | hasta 5 MB | 30 consultas/h por usuario | Condicional |
| Mensaje chat | `chat_id` | Estado app | Entero | Debe existir y pertenecer al usuario | > 0 | 30 consultas/h por usuario | Sí |
| Consulta IA | `question` | Construcción cliente | Texto | Puede incluir cortesía y contexto agrícola | 1..1000 chars | 80 rpm global en pico | Sí |
| Consulta IA | `mimeType` | Detección cliente | MIME | `image/jpeg`, `image/png`, `image/webp` | Lista cerrada | Igual a frecuencia de imagen | Condicional |

### 3.5 Tablas formales de salidas

**Tabla 3.5-1. Salidas por función (formato, precisión, rango, frecuencia)**

| Función | Salida | Formato | Precisión/estructura | Rango | Frecuencia |
|---|---|---|---|---|---|
| Registro/Login | Token de sesión | JSON | `token`, `user?`, `message?` | Token JWT/string API | Bajo demanda usuario |
| Auth error | Mensaje de error | JSON | `message`, `errors?`, `status_code?` | HTTP 4xx/5xx | Bajo demanda |
| Forgot/Reset | Confirmación | JSON | `message`, `cooldown_seconds?`, `errors?` | Texto UX controlado + `429` para cooldown | Bajo demanda |
| Listar chats | Historial chats | JSON array | `id`, `title`, `created_at`, `updated_at` | 0..N chats | Al abrir app/chat list |
| Mensajes chat | Conversación | JSON array | `prompt`, `response`, `image_url?`, `created_at` | 0..N mensajes | Al abrir chat |
| Guardar mensaje | Confirmación persistencia | JSON | `id`, `chat_id`, `created_at` | ID entero > 0 | Cada envío |
| IA éxito | Respuesta asistente | Texto | Respuesta no vacía | 1..4000 chars sugerido | Cada consulta IA válida |
| IA sin contenido | Fallback | Texto | `No se obtuvo respuesta del modelo.` | Cadena fija | Cuando respuesta vacía |
| IA sin API key | Error configuración | Texto | Mensaje de configuración faltante | Cadena fija | Cuando falta clave |
| IA con error HTTP/timeout | Error técnico controlado | Texto | Mensaje de error manejado | Cadena dinámica | Cuando falla proveedor |

Regla de timestamp para todas las salidas con fecha/hora: ISO 8601 UTC (`YYYY-MM-DDTHH:mm:ssZ`).

### 3.6 Requisitos de base de datos y permanencia de datos

**Tabla 3.6-1. Persistencia y ciclo de vida de datos**

| Dominio | Requisito |
|---|---|
| Modelo mínimo | Tablas `users`, `chats`, `messages` con claves y relaciones |
| Integridad | Cada `message.chat_id` debe pertenecer a un chat del usuario autenticado |
| Retención | Chats y mensajes: 24 meses por defecto |
| Backups | Backup completo diario + incremental cada 6 horas |
| Restauración | Validada contra RTO/RPO definidos |
| Auditoría | Registrar eventos de login, reset, error crítico y eliminación chat |
| Privacidad | No exponer mensajes de un usuario a otro |

### 3.7 Instalación y entorno

#### 3.7.1 Variables de entorno obligatorias

| Variable | Obligatoria | Descripción |
|---|---|---|
| `API_BASE_URL` | Sí | URL base de backend (`.../api`) |
| `OPENAI_API_KEY` | Sí (si OpenAI activo) | Clave de proveedor IA principal |
| `GEMINI_API_KEY` | Sí (si Gemini activo) | Clave de proveedor IA alterno |

#### 3.7.2 Requisitos de despliegue

| Componente | Requisito |
|---|---|
| Tipo de hosting | VPS o nube (AWS/Azure/GCP) |
| Sistema operativo servidor | Linux recomendado |
| RAM mínima | 4 GB |
| CPU mínima | 2 vCPU |
| Almacenamiento mínimo | 80 GB SSD |
| Backup automático | Sí, diario |
| CI/CD | Recomendado (no obligatorio en versión académica) |
| Docker | Opcional |

#### 3.7.3 Pasos de instalación resumidos

1. Configurar backend Laravel (`.env`, migraciones, storage link).
2. Verificar endpoints auth/chat/messages.
3. Configurar Flutter con `flutter pub get`.
4. Ejecutar app con `--dart-define` para URL y claves.
5. Ejecutar validación funcional mínima: registro, login, crear chat, consulta IA, persistencia.

### 3.8 Matriz de trazabilidad completa

#### 3.8.1 Trazabilidad RF -> necesidad -> fuente -> diseño -> módulo -> prueba

| Requisito | Necesidad del usuario | Fuente | Diseño/Sección | Módulo técnico | Endpoint/Componente | Evidencia de prueba |
|---|---|---|---|---|---|---|
| RF-01 | Crear cuenta | Historia auth | §3.2 RF-01, §3.4 | `register_screen.dart`, `api_service.dart` | `POST /api/auth/register` | Caso QA-REG-01 |
| RF-02 | Acceder al sistema | Historia Agr1 | §3.2 RF-02, §3.4 | `auth_shell_screen.dart`, `login_screen.dart` | `POST /api/auth/login` | Caso QA-LOG-01..04 |
| RF-03 | Recuperar acceso | Historia Agr2 | §3.2 RF-03 | `forgot_password_screen.dart` | `POST /api/auth/forgot-password` | Caso QA-FORG-01..02 |
| RF-04 | Restablecer contraseña | Historia Agr2 | §3.2 RF-04 | `reset_password_screen.dart` | `POST /api/auth/reset-password` | Caso QA-RESET-01..04 |
| RF-05 | Salir de sesión | Seguridad sesión | §3.2 RF-05 | `chat_screen.dart`, `api_service.dart` | `POST /api/auth/logout` | Caso QA-LOGOUT-01 |
| RF-06 | Iniciar conversación | Flujo chat | §3.2 RF-06 | `chat_screen.dart` | `POST /api/chats` | Caso QA-CHAT-01 |
| RF-07 | Ver historial | Flujo chat | §3.2 RF-07 | `chat_screen.dart` | `GET /api/chats`, `GET /api/chats/{id}/messages` | Caso QA-CHAT-02 |
| RF-08 | Consultar por texto | Flujo IA | §3.2 RF-08 | `chat_screen.dart`, `openai_service.dart` | OpenAI/Gemini API | Caso QA-IA-01 |
| RF-09 | Consultar por imagen | Flujo IA multimodal | §3.2 RF-09 | `chat_screen.dart`, `image_picker` | OpenAI/Gemini + `/api/messages` | Caso QA-IA-02 |
| RF-10 | Guardar trazabilidad | Persistencia | §3.2 RF-10, §3.6 | `api_service.dart` | `POST /api/messages` | Caso QA-PERS-01 |
| RF-11 | Limpiar historial no deseado | Gestión chat | §3.2 RF-11 | `chat_screen.dart` | `DELETE /api/chats/{id}` | Caso QA-CHAT-DEL-01 |
| RF-12 | Entender fallas | UX | §3.2 RF-12 | `auth_error_mapper.dart`, `openai_service.dart` | Manejo HTTP/IA | Caso QA-ERR-01..05 |
| RF-13 | Aprender uso inicial | Usabilidad | §3.2 RF-13 | `chat_screen.dart` | API onboarding | Caso QA-ONB-01 |

#### 3.8.2 Trazabilidad RNF -> métricas -> verificación

| RNF | Sección de definición | Métrica | Método |
|---|---|---|---|
| RNF-R1/R2/R3 | §3.3 | tiempos y throughput | pruebas de rendimiento |
| RNF-S1/S2/S3/S4 | §3.3 | TLS, control acceso, secretos, logs | auditoría técnica + pruebas negativas |
| RNF-F1/F2 | §3.3 | continuidad e integridad | pruebas de fallo y consistencia |
| RNF-D1/D2/D3 | §3.3 | disponibilidad, RTO, RPO | monitoreo + simulación de recuperación |
| RNF-M1/M2 | §3.3 | modularidad y análisis estático | revisión de arquitectura + `flutter analyze` |
| RNF-P1/P2 | §3.3 | ejecución multiplataforma y configuración | pruebas de despliegue por entorno |

### 3.9 Método de verificación por RNF

**Tabla 3.9-1. Protocolo de verificación ejecutable**

| RNF | Método verificable (humano o máquina) | Criterio de aceptación | Evidencia |
|---|---|---|---|
| RNF-R1 | Script de pruebas API + cronómetro | p95 <= 3 s | Log de pruebas |
| RNF-R2 | Prueba de consulta IA con timeout controlado | <= 8 s o error manejado | Captura + log |
| RNF-R3 | Prueba de carga (k6/JMeter) | >= 30 req/s sostenidos | Reporte carga |
| RNF-S1 | Inspección TLS | TLS 1.2+ activo | Resultado SSL test |
| RNF-S2 | Pruebas 401/403 | Acceso denegado sin token o ownership inválido | Evidencia API |
| RNF-S3 | Revisión de release | Sin claves hardcodeadas | Checklist de despliegue |
| RNF-S4 | Verificación de logs | Eventos críticos registrados | Extracto de logs |
| RNF-F1 | Simular caída IA | UI no colapsa y muestra error controlado | Video/captura |
| RNF-F2 | Verificación DB | Mensajes coherentes por chat/usuario | Query SQL |
| RNF-D1 | Monitoreo mensual | Disponibilidad >= 99.5% | Dashboard uptime |
| RNF-D2 | Simulacro de desastre | Recuperación <= 4 h | Acta de simulacro |
| RNF-D3 | Restauración backup | Pérdida <= 24 h | Acta de restauración |
| RNF-M1 | Revisión de arquitectura | Capas separadas y sin acoplamiento crítico | Informe técnico |
| RNF-M2 | Pipeline local/CI | `flutter analyze` sin errores críticos | Salida pipeline |
| RNF-P1 | Ejecución en Android/Windows | Flujos clave operativos | Evidencia ejecución |
| RNF-P2 | Prueba de variables entorno | Arranque por `dart-define` correcto | Comando + captura |

---

## 4. Anexos de calidad

### 4.1 Matriz de cumplimiento checklist (1-90)

| Nº | Estado | Evidencia de cumplimiento |
|---|---|---|
| 1 | Cumple | Lenguaje funcional y comprensible en §1 y §3.2 |
| 2 | Cumple | Requisitos acotados con entradas/salidas y criterios en §3.2, §3.4, §3.5 |
| 3 | Cumple | Terminología única definida en glosario §1.6 |
| 4 | Cumple | Glosario incluido en §1.6 |
| 5 | Cumple | Requisitos verificables por terceros en §3.9 |
| 6 | Cumple | Índice en sección Contenido |
| 7 | Cumple | Figura 1 y tablas en §§2-4 |
| 8 | Cumple | Referencias cruzadas por numeración de secciones/tablas |
| 9 | Cumple | Figuras y tablas rotuladas (Figura 1, Tabla x.y-z) |
| 10 | Cumple | Unidades definidas en §4.3 |
| 11 | Cumple | Nivel de detalle funcional en §3.2 y formal de datos en §3.4/§3.5 |
| 12 | Cumple | No hay detalle de implementación innecesario en RF |
| 13 | Cumple | RF y RNF definidos en §3.2 y §3.3 |
| 14 | Cumple | Información faltante tratada en §4.2 |
| 15 | Cumple | Funcionalidad completa cubierta en §3.2 |
| 16 | Cumple | No se identifican requisitos no satisfactorios en esta versión |
| 17 | Cumple | Rendimiento definido en §2.6 y §3.3 |
| 18 | Cumple | Interfaces externas en §3.1 |
| 19 | Cumple | Permanencia de datos en §3.6 |
| 20 | Cumple | Software requerido en §3.1.3 y §3.7 |
| 21 | Cumple | Comunicaciones en §3.1.4 |
| 22 | Cumple | Hardware en §3.1.2 |
| 23 | Cumple | Entradas en §3.4 |
| 24 | Cumple | Salidas en §3.5 |
| 25 | Cumple | Informes: declarado fuera de alcance en §1.4 y evolución en §2.8 |
| 26 | Cumple | Seguridad en §3.3 RNF-S* |
| 27 | Cumple | Mantenibilidad en §3.3 RNF-M* |
| 28 | Cumple | Instalación en §3.7 |
| 29 | Cumple | Criticidad en §2.7 |
| 30 | Cumple | Disponibilidad en §2.6 y RNF-D1 |
| 31 | Cumple | Recuperación en RNF-D2/D3 y §2.6 |
| 32 | Cumple | Cambios previstos en §2.8 |
| 33 | Cumple | Probabilidad de cambio definida en §2.8, §3.2, §3.3 |
| 34 | Cumple | Revisión de conflictos abordada en trazabilidad §3.8 |
| 35 | Cumple | Trazabilidad desde necesidades en §3.8.1 |
| 36 | Cumple | Trazabilidad desde fuentes en §3.8.1 |
| 37 | Cumple | Trazabilidad hacia diseño/secciones técnicas en §3.8 |
| 38 | Cumple | Trazabilidad hacia módulos concretos en §3.8 |
| 39 | Cumple | Todos los requisitos tienen criterio verificable en §3.9 |
| 40 | Cumple | Proceso de verificación definido por requisito RNF en §3.9 |
| 41 | Cumple | Estructura organizada por capítulos 1-4 |
| 42 | Cumple | Estructura alineada a ISO/IEC/IEEE 29148 (adaptada) |
| 43 | Cumple | Redundancia reducida por tablas consolidadas |
| 44 | Cumple | Requisitos vinculados al problema y solución de AgroScan |
| 45 | Cumple | Detalles de diseño separados de RF (ver §3.1 vs §3.2) |
| 46 | Cumple | Detalles de verificación centralizados en §3.9 |
| 47 | Cumple | Detalles de gestión de proyecto fuera de RF/RNF |
| 48 | Cumple | Fuentes de entrada en §3.4 |
| 49 | Cumple | Precisión de entradas en §3.4 |
| 50 | Cumple | Rangos de entradas en §3.4 |
| 51 | Cumple | Frecuencia de entradas en §3.4 |
| 52 | Cumple | Formatos de entrada en §3.4 |
| 53 | Cumple | Precisión de salidas en §3.5 |
| 54 | Cumple | Rangos de salidas en §3.5 |
| 55 | Cumple | Frecuencia de salidas en §3.5 |
| 56 | Cumple | Formatos de salidas en §3.5 |
| 57 | Cumple | Funciones software en §3.2 |
| 58 | Cumple | Entradas por función en §3.2 y §3.4 |
| 59 | Cumple | Procesamiento exitoso por función en §3.2 |
| 60 | Cumple | Procesamiento no exitoso por función en §3.2 |
| 61 | Cumple | Salidas por función en §3.2 y §3.5 |
| 62 | Cumple | Desempeño por función vinculado a RNF en §3.3 |
| 63 | Cumple | Restricciones de diseño por función en §3.2 |
| 64 | Cumple | Atributos/entradas/salidas definidos por función |
| 65 | Cumple | Requisitos de seguridad por función en §3.2 y RNF-S* |
| 66 | Cumple | Requisitos de base de datos por función en §3.2 y §3.6 |
| 67 | Cumple | Requisitos operacionales en §2.6 y §3.1 |
| 68 | Cumple | Requisitos de instalación en §3.7 |
| 69 | Cumple | Interfaces de usuario en §3.1.1 |
| 70 | N/A | El checklist de origen no define pregunta 70 |
| 71 | Cumple | Interfaces de hardware en §3.1.2 |
| 72 | Cumple | Interfaces de software en §3.1.3 |
| 73 | Cumple | Interfaces de comunicación en §3.1.4 |
| 74 | Cumple | Interacciones humano-computadora en §3.1.1 |
| 75 | Cumple | Tiempos de procesamiento en §2.6 y §3.3 |
| 76 | Cumple | Tasas de transferencia de datos en §3.1.4 |
| 77 | Cumple | Throughput en §3.1.4 y RNF-R3 |
| 78 | Cumple | Consecuencias de fallas en §2.7 |
| 79 | Cumple | Información protegida y continuidad en §3.3 y §3.6 |
| 80 | Cumple | Memoria mínima en §3.1.2 |
| 81 | Cumple | Almacenamiento mínimo en §3.1.2 |
| 82 | Cumple | Memoria máxima recomendada en §3.1.2 |
| 83 | Cumple | Almacenamiento máximo recomendado en §3.1.2 |
| 84 | Cumple | Plataforma de software en §3.1.3 |
| 85 | Cumple | Herramientas de software en §3.1.3 y §3.7 |
| 86 | Cumple | Productos de software de terceros en §3.1.3 |
| 87 | Cumple | Conexiones de red estimadas en §3.1.4 |
| 88 | Cumple | Desempeño mínimo de red en §3.1.4 |
| 89 | Cumple | Requisitos verificables por método en §3.9 |
| 90 | Cumple | Requisitos realistas según capacidad y alcance en §2.6 |

### 4.2 Información faltante y supuestos cerrados

Estado: **sin vacíos críticos para esta versión**.  
Supuestos cerrados usados para cuantificación en esta ERS:
- concurrencia objetivo: 120 usuarios,
- carga IA pico: 80 rpm,
- imagen máxima: 5 MB,
- disponibilidad: 99.5%,
- RTO/RPO: 4 h / 24 h.

Estos parámetros deben revisarse si cambia el tamaño de adopción del proyecto.

### 4.3 Unidades de medida y convenciones

- Tiempo: segundos (`s`), milisegundos (`ms`), horas (`h`).
- Tamaño de archivo/almacenamiento: MB, GB.
- Throughput: solicitudes por segundo (`req/s`).
- Tasa de consultas IA: consultas por minuto (`rpm`).
- Fechas/hora: ISO 8601 UTC.

---

Fin del documento.
