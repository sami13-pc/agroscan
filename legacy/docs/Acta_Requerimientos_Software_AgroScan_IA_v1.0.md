# ACTA DE REQUERIMIENTOS DE SOFTWARE
# (AgroScan IA)

## 1. Informacion general

- Nombre del proyecto: AgroScan IA
- Cliente / Entidad solicitante: Proyecto academico AgroScan IA (stakeholder academico)
- Version del documento: 1.0
- Fecha de elaboracion: 25/02/2026
- Responsable del documento: Equipo AgroScan IA (Frontend Flutter, Backend Laravel, QA)

### Participantes de la reunion

| Nombre | Cargo / Rol | Entidad | Firma |
|---|---|---|---|
| Pendiente de diligenciar | Product Owner / Stakeholder | AgroScan IA |  |
| Pendiente de diligenciar | Lider Tecnico | AgroScan IA |  |
| Pendiente de diligenciar | Desarrollador Flutter | AgroScan IA |  |
| Pendiente de diligenciar | Desarrollador Backend | AgroScan IA |  |
| Pendiente de diligenciar | QA | AgroScan IA |  |

## 2. Objetivo

El presente documento tiene como finalidad establecer, documentar y formalizar los requerimientos funcionales y no funcionales de AgroScan IA, sirviendo como base tecnica y de aceptacion entre los interesados y el equipo de desarrollo para el diseno, implementacion, pruebas y entrega del software.

## 3. Proposito

Describir de forma clara, estructurada y verificable los requerimientos del sistema AgroScan IA para guiar el desarrollo, las pruebas de calidad, el mantenimiento y la validacion final del producto.

## 4. Alcance del sistema

### Descripcion general

AgroScan IA es una aplicacion cliente (Flutter) con soporte backend (API Laravel) que permite a usuarios autenticados realizar consultas agricolas por texto e imagen, recibir respuestas generadas por IA y conservar el historial de conversaciones para trazabilidad.

### Objetivos del sistema

- Objetivo 1: Implementar autenticacion completa (registro, inicio de sesion, recuperacion y restablecimiento de contrasena).
- Objetivo 2: Permitir consultas por texto e imagen para soporte en diagnostico orientativo de cultivos.
- Objetivo 3: Registrar y consultar historial de chats por usuario autenticado.
- Objetivo 4: Garantizar seguridad, rendimiento y mantenibilidad del sistema en entorno academico-productivo.

## 5. Definiciones, acronimos y abreviaturas

- AgroScan IA: Aplicacion movil de consulta agricola asistida por inteligencia artificial.
- RF: Requisito funcional.
- RNF: Requisito no funcional.
- API: Application Programming Interface.
- CRUD: Create, Read, Update, Delete.
- IA: Inteligencia Artificial.
- Chat: Conversacion logica que agrupa mensajes.
- Prompt: Consulta enviada por el usuario.
- Response: Respuesta retornada por el proveedor de IA.
- RTO: Recovery Time Objective.
- RPO: Recovery Point Objective.

## 6. Descripcion general del sistema

### Perspectiva

AgroScan IA es un sistema cliente-servidor compuesto por:

- App Flutter (Android y Windows para pruebas).
- API backend Laravel para autenticacion, chats y persistencia.
- Proveedor IA externo (OpenAI como principal y Gemini como alterno).
- Base de datos SQL y almacenamiento de imagenes.

### Funciones principales

- Gestion de autenticacion (registro, login, forgot/reset password, logout).
- Gestion de chats (crear, listar, abrir y eliminar conversaciones).
- Envio de consultas por texto e imagen.
- Analisis IA de consultas (texto y multimodal).
- Almacenamiento y recuperacion del historial de mensajes.

### Usuarios y roles

- Usuario no autenticado: Puede registrarse, iniciar sesion y recuperar acceso.
- Agricultor autenticado: Puede crear chats, enviar consultas y revisar historial.
- Administrador tecnico: Supervisa operacion, soporte y continuidad del servicio.

### Restricciones generales

- Tecnologicas: Flutter 3.x, Dart 3.x, API Laravel 12, base de datos SQL.
- Operativas: Dependencia de conectividad para consultas IA.
- Seguridad: Endpoints protegidos por token Bearer en backend.
- Alcance funcional: No reemplaza diagnostico agronomico profesional certificado.

### Suposiciones y dependencias

- Backend disponible en `API_BASE_URL`.
- Claves y configuraciones de IA definidas por entorno.
- Usuario con dispositivo compatible y permisos de galeria/camara.
- Disponibilidad del proveedor IA externo durante la operacion.

## 7. Requerimientos funcionales

- RF-01: El sistema permitira registrar usuarios mediante formulario de alta.
- RF-02: El sistema permitira iniciar sesion y mantener contexto autenticado.
- RF-03: El sistema permitira recuperar y restablecer contrasena.
- RF-04: El sistema permitira cerrar sesion de forma segura.
- RF-05: El sistema permitira crear, listar y eliminar chats por usuario.
- RF-06: El sistema permitira abrir un chat y consultar su historial de mensajes.
- RF-07: El sistema permitira enviar consultas de texto al servicio IA.
- RF-08: El sistema permitira adjuntar una imagen en la consulta.
- RF-09: El sistema mostrara respuesta IA en el flujo conversacional.
- RF-10: El sistema persistira prompt y response en backend.
- RF-11: El sistema notificara errores de red, timeout o proveedor IA sin bloquear la UI.
- RF-12: El sistema aplicara validaciones de entrada en formularios de autenticacion.

## 8. Requerimientos no funcionales

- Rendimiento: Tiempo de respuesta objetivo <= 8 segundos para operaciones de red criticas.
- Seguridad: Autenticacion por Bearer token y manejo seguro de errores.
- Usabilidad: Interfaz clara para flujo de login, chat y envio de imagen.
- Compatibilidad: Soporte principal para Android, con ejecucion de pruebas en Windows.
- Disponibilidad: Objetivo de disponibilidad mensual >= 99.5% (entorno productivo recomendado).
- Mantenibilidad: Codigo modular por capas (`screens`, `services`, `utils`, `widgets`).
- Confiabilidad: Registro de mensajes con trazabilidad por usuario y por chat.

## 9. Casos de uso

### Caso de uso 1: Registro e inicio de sesion

- Actor: Usuario no autenticado.
- Descripcion: El usuario crea una cuenta o inicia sesion para acceder al modulo de chat.

Flujo normal:

1. El usuario abre la app y selecciona registro o login.
2. Ingresa datos requeridos y envia el formulario.
3. El sistema valida datos y autentica.
4. El sistema redirige al modulo principal de chat.

Flujo alternativo:

- Si los datos son invalidos o credenciales no coinciden, el sistema muestra mensaje de error y solicita correccion.

### Caso de uso 2: Consulta IA con texto e imagen

- Actor: Agricultor autenticado.
- Descripcion: El usuario envia una consulta por texto con imagen opcional para obtener una respuesta IA.

Flujo normal:

1. El usuario abre o crea un chat.
2. Escribe consulta y opcionalmente adjunta imagen.
3. Presiona enviar.
4. El sistema procesa la consulta con IA y muestra la respuesta.
5. El sistema guarda prompt y response en historial.

Flujo alternativo:

- Si hay timeout o fallo de red, el sistema informa el error y permite reintentar.
- Si no se obtiene contenido valido del proveedor IA, el sistema muestra mensaje de fallback.

### Caso de uso 3: Consulta de historial

- Actor: Agricultor autenticado.
- Descripcion: El usuario revisa conversaciones previas y mensajes guardados.

Flujo normal:

1. El usuario accede al listado de chats.
2. Selecciona un chat existente.
3. El sistema recupera y muestra mensajes historicos.

Flujo alternativo:

- Si no existen conversaciones, el sistema muestra estado vacio con opcion de crear nuevo chat.

## 10. Requisitos de interfaz

- Interfaz de usuario: Pantallas de bienvenida, autenticacion, recuperacion de contrasena y chat conversacional.
- Interfaz con hardware: Uso en smartphone con camara/galeria; soporte en PC para pruebas.
- Interfaz con software: Integracion con API Laravel (`/auth`, `/chats`, `/messages`) y proveedor IA.
- Interfaz de comunicaciones: Protocolo HTTP/HTTPS, autenticacion Bearer token y manejo de timeout.

## 11. Restricciones y criterios de aceptacion

### Restricciones

- Presupuesto y tiempo ajustados al calendario academico.
- Dependencia de disponibilidad del backend y proveedor IA.
- Cambios de alcance sujetos a aprobacion formal de interesados.

### Criterios de aceptacion

- Cumplimiento del 100% de RF priorizados para la entrega acordada.
- Cumplimiento de RNF minimos definidos (seguridad, rendimiento, disponibilidad objetivo).
- Flujo de autenticacion y chat operando sin errores criticos bloqueantes.
- Persistencia comprobada de historial por usuario.
- Validacion funcional por stakeholder academico y equipo tecnico.

## 12. Anexos

- ERS/SRS: `docs/SRS-AgroScan-Actualizado-2026.md`
- Historias de usuario: `docs/Historia_Usuario_AgroScan_IA_Actualizada_Chat.md`
- Manual tecnico: `docs/Manual-Tecnico-Desarrolladores-AgroScan.md`
- Casos de prueba funcionales: `docs/DOCUMENTO DE CASOS DE PRUEBA FUNCIONALES - AgroScan.docx`

## 13. Plan de entrega y cronograma

| Fase | Descripcion | Responsable | Fecha objetivo |
|---|---|---|---|
| Analisis | Levantamiento y validacion de requerimientos | Equipo AgroScan IA | 26/02/2026 |
| Diseno tecnico | Ajuste de arquitectura y contratos API | Lider Tecnico + Backend | 03/03/2026 |
| Desarrollo | Implementacion y ajustes funcionales priorizados | Frontend + Backend | 20/03/2026 |
| Pruebas | QA funcional y no funcional basica | QA + Equipo tecnico | 27/03/2026 |
| Entrega final | Revision y aprobacion con stakeholder | Stakeholder + Equipo | 31/03/2026 |

## 14. Firmas de aceptacion

| Nombre | Cargo / Rol | Entidad | Firma | Fecha |
|---|---|---|---|---|
| Pendiente de diligenciar | Stakeholder / Cliente | AgroScan IA |  |  |
| Pendiente de diligenciar | Lider Tecnico | AgroScan IA |  |  |
| Pendiente de diligenciar | QA Lead | AgroScan IA |  |  |
| Pendiente de diligenciar | Desarrollador Frontend | AgroScan IA |  |  |
| Pendiente de diligenciar | Desarrollador Backend | AgroScan IA |  |  |

