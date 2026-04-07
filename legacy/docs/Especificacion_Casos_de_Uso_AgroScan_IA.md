# Especificacion de Casos de Uso
# AgroScan IA

## Historial de Versiones

| Fecha | Version | Autor | Organizacion | Descripcion |
|---|---|---|---|---|
| 2026-03-01 | 1.0 | Equipo AgroScan IA | AgroScan IA | Documento inicial de casos de uso adaptado al proyecto |

## Informacion del Proyecto

| Campo | Valor |
|---|---|
| Empresa / Organizacion | Proyecto academico AgroScan IA |
| Proyecto | AgroScan IA |
| Fecha de preparacion | 2026-03-01 |
| Cliente | Stakeholder academico / usuario final del proyecto |
| Patrocinador principal | Pendiente de diligenciar |
| Gerente / Lider de Proyecto | Pendiente de diligenciar |
| Gerente / Lider de Desarrollo de Software | Pendiente de diligenciar |

## Aprobaciones

| Nombre y Apellido | Cargo | Departamento u Organizacion | Fecha | Firma |
|---|---|---|---|---|
| Pendiente de diligenciar | Stakeholder academico | AgroScan IA |  |  |
| Pendiente de diligenciar | Lider tecnico | AgroScan IA |  |  |
| Pendiente de diligenciar | QA | AgroScan IA |  |  |

## Resumen Ejecutivo

Este documento describe los casos de uso de AgroScan IA, una aplicacion cliente desarrollada en Flutter con soporte de una API Laravel y proveedores de inteligencia artificial para consultas agricolas. El sistema cubre autenticacion, recuperacion de acceso, instructivo inicial, gestion de conversaciones, envio de consultas por texto e imagen, almacenamiento del historial y cierre de sesion.

El objetivo de esta especificacion es dejar trazables los flujos funcionales observables en el proyecto, alineados con la implementacion actual del repositorio y con la documentacion ya existente en el SRS y el manual tecnico.

## Alcance Cubierto por este Documento

- Registro de cuenta e inicio de sesion.
- Solicitud de codigo de recuperacion y restablecimiento de contrasena.
- Visualizacion del instructivo inicial para primer ingreso.
- Creacion, consulta y eliminacion de chats.
- Envio de consultas por texto e imagen opcional.
- Analisis mediante proveedor IA y persistencia del historial.
- Cierre de sesion del usuario.

## Diagrama de Casos de Uso

```mermaid
flowchart LR
  V[Usuario no autenticado] --> UC1[AGRO-01 Registrar cuenta]
  V --> UC2[AGRO-02 Iniciar sesion]
  V --> UC3[AGRO-03 Solicitar recuperacion]
  V --> UC4[AGRO-04 Restablecer contrasena]

  A[Agricultor autenticado] --> UC5[AGRO-05 Ver instructivo inicial]
  A --> UC6[AGRO-06 Crear nueva consulta]
  A --> UC7[AGRO-07 Enviar consulta de texto e imagen]
  A --> UC8[AGRO-08 Consultar historial de chats]
  A --> UC9[AGRO-09 Eliminar chat]
  A --> UC10[AGRO-10 Cerrar sesion]

  S[API Laravel] --> UC1
  S --> UC2
  S --> UC3
  S --> UC4
  S --> UC5
  S --> UC6
  S --> UC8
  S --> UC9
  S --> UC10

  IA[Proveedor IA OpenAI o Gemini] --> UC7
```

## Descripcion de Actores

### [Usuario no autenticado]

| Campo | Valor |
|---|---|
| Actor | Usuario no autenticado |
| Identificador | ACT-UNA-001 |
| Descripcion | Persona que aun no ha iniciado sesion y necesita registrarse, autenticarse o recuperar el acceso. |
| Caracteristicas | Manejo basico de formularios, correo electronico valido y acceso a dispositivo compatible. |
| Relacion | Interactua con los modulos de registro, login, recuperacion y reset de contrasena. |
| Referencias | AGRO-01, AGRO-02, AGRO-03, AGRO-04 |

**Atributos**

| Nombre | Descripcion | Tipo |
|---|---|---|
| Nombre | Nombre visible del usuario durante el registro | Varchar |
| Correo | Correo usado para autenticacion y recuperacion | Varchar |
| Contrasena | Credencial de acceso | Varchar |
| Codigo de recuperacion | Codigo temporal de 6 digitos para reset | Numeric |

**Comentarios**

Actor primario para el flujo de acceso al sistema. No puede consultar el modulo de chat sin una sesion valida.

### [Agricultor autenticado]

| Campo | Valor |
|---|---|
| Actor | Agricultor autenticado |
| Identificador | ACT-AGR-001 |
| Descripcion | Usuario que accede al sistema para crear conversaciones, enviar consultas de plantas y revisar el historial. |
| Caracteristicas | Manejo basico de chat, texto libre e imagen desde galeria. |
| Relacion | Interactua con chat, historial, instructivo inicial y cierre de sesion. |
| Referencias | AGRO-05, AGRO-06, AGRO-07, AGRO-08, AGRO-09, AGRO-10 |

**Atributos**

| Nombre | Descripcion | Tipo |
|---|---|---|
| Id de usuario | Identificador interno recuperado por backend | Integer |
| Nombre | Nombre mostrado en el panel lateral | Varchar |
| Correo | Correo asociado a la cuenta | Varchar |
| Token | Token Bearer para consumir la API | String |
| Chats | Conversaciones del usuario | Coleccion |

**Comentarios**

Es el actor principal del producto. Puede iniciar una consulta nueva, revisar conversaciones previas y pedir analisis asistido por IA.

### [Administrador tecnico]

| Campo | Valor |
|---|---|
| Actor | Administrador tecnico |
| Identificador | ACT-ADM-001 |
| Descripcion | Rol de soporte no expuesto como modulo funcional en la app cliente, responsable de disponibilidad de API, almacenamiento y configuracion de claves. |
| Caracteristicas | Acceso a infraestructura, backend y configuracion de entorno. |
| Relacion | Actor secundario de soporte para la operacion general del sistema. |
| Referencias | Soporte transversal a todos los casos de uso |

**Atributos**

| Nombre | Descripcion | Tipo |
|---|---|---|
| URL de API | Endpoint base consumido por la app | String |
| Estado del backend | Disponibilidad de la API Laravel | Boolean |
| Claves IA | Secretos de OpenAI o Gemini | String |
| Almacenamiento | Persistencia de mensajes e imagenes | Recurso |

**Comentarios**

No ejecuta acciones desde la interfaz Flutter actual, pero su labor condiciona el correcto funcionamiento de los flujos documentados.

## Especificacion de Casos de Uso

### AGRO-01

| Campo | Valor |
|---|---|
| Caso de Uso | Registrar cuenta |
| Identificador | AGRO-01 |
| Actores | Usuario no autenticado |
| Tipo | Primario |
| Referencias | RF-01, RF-12 |
| Precondicion | El usuario no tiene sesion iniciada y desea crear una cuenta. |
| Postcondicion | La cuenta queda registrada, el token se almacena localmente y el usuario ingresa al modulo de chat. |
| Descripcion | Permite al usuario crear una cuenta desde la pestana de registro del modulo de autenticacion. |
| Resumen | Alta de cuenta con validacion basica de nombre, correo y contrasena. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Abre la pantalla de autenticacion y selecciona la pestana "Registrarse". |
| 2 | Usuario | Ingresa nombre, correo electronico y contrasena. |
| 3 | Sistema | Valida nombre requerido, formato de correo y longitud minima de contrasena. |
| 4 | Sistema | Envia la solicitud `POST /auth/register` al backend. |
| 5 | Sistema | Si el registro es exitoso, guarda el token recibido. |
| 6 | Sistema | Redirige al usuario al modulo de chat. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 3.1 | Si el nombre esta vacio, se muestra "Ingresa tu nombre". |
| 3.2 | Si el correo no es valido, se muestra el mensaje de validacion correspondiente. |
| 3.3 | Si la contrasena tiene menos de 6 caracteres, se informa al usuario. |
| 4.1 | Si el backend retorna error de validacion o correo duplicado, el sistema muestra el mensaje recibido. |
| 4.2 | Si hay timeout o no hay conexion con la API, el sistema informa el problema y no cambia de pantalla. |

### AGRO-02

| Campo | Valor |
|---|---|
| Caso de Uso | Iniciar sesion |
| Identificador | AGRO-02 |
| Actores | Usuario no autenticado |
| Tipo | Primario |
| Referencias | RF-02, RF-12 |
| Precondicion | El usuario ya posee credenciales validas registradas en el sistema. |
| Postcondicion | La sesion queda autenticada y el usuario accede al chat. |
| Descripcion | Permite autenticar al usuario por correo y contrasena desde la pestana de inicio de sesion. |
| Resumen | Acceso al sistema mediante credenciales. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Abre la app y visualiza la pantalla de autenticacion. |
| 2 | Usuario | Ingresa correo electronico y contrasena. |
| 3 | Sistema | Valida que ambos campos cumplan las reglas del formulario. |
| 4 | Sistema | Envia la solicitud `POST /auth/login` al backend. |
| 5 | Sistema | Recibe token de autenticacion y lo guarda localmente. |
| 6 | Sistema | Redirige al modulo de chat. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 3.1 | Si faltan campos obligatorios, el formulario bloquea el envio y muestra el mensaje correspondiente. |
| 4.1 | Si las credenciales no coinciden, se notifica al usuario con un mensaje de error. |
| 4.2 | Si el endpoint esta mal configurado, expira o no responde, el sistema muestra un mensaje tecnico orientado a revisar `API_BASE_URL` y el backend. |

### AGRO-03

| Campo | Valor |
|---|---|
| Caso de Uso | Solicitar recuperacion de contrasena |
| Identificador | AGRO-03 |
| Actores | Usuario no autenticado |
| Tipo | Secundario |
| Referencias | RF-03, RF-12 |
| Precondicion | El usuario olvido su contrasena y conoce el correo registrado. |
| Postcondicion | El backend emite un codigo de recuperacion y la app redirige al formulario de restablecimiento. |
| Descripcion | Inicia el proceso de recuperacion mediante el formulario de "Olvidaste tu contrasena". |
| Resumen | Emision de codigo de recuperacion vinculado al correo. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Hace clic en "Olvidaste tu contrasena". |
| 2 | Sistema | Muestra la pantalla de recuperacion de acceso. |
| 3 | Usuario | Ingresa su correo electronico y pulsa "Continuar". |
| 4 | Sistema | Valida el formato del correo. |
| 5 | Sistema | Envia la solicitud `POST /auth/forgot-password` al backend. |
| 6 | Sistema | Muestra el mensaje devuelto por el backend y redirige a la pantalla de nueva contrasena. |
| 7 | Sistema | Si el backend informa `cooldown_seconds`, inicia el temporizador para reenvio. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 4.1 | Si el correo no cumple formato valido, el formulario impide continuar. |
| 5.1 | Si el correo no existe o no puede procesarse la solicitud, el sistema muestra el error mapeado por el cliente. |
| 5.2 | Si hay timeout o no hay conexion con la API, el sistema muestra el error y no navega al siguiente paso. |
| 5.3 | Si el backend responde con `429` y `cooldown_seconds`, el sistema mantiene bloqueado `Reenviar codigo` hasta terminar el contador. |

### AGRO-04

| Campo | Valor |
|---|---|
| Caso de Uso | Restablecer contrasena |
| Identificador | AGRO-04 |
| Actores | Usuario no autenticado |
| Tipo | Secundario |
| Referencias | RF-03, RF-12 |
| Precondicion | El usuario cuenta con correo, codigo de recuperacion y nueva contrasena. |
| Postcondicion | La contrasena queda actualizada y el sistema redirige al login. |
| Descripcion | Permite registrar una nueva contrasena a partir de un codigo temporal enviado por el backend. |
| Resumen | Cambio de contrasena por codigo de verificacion. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Abre la pantalla de nueva contrasena. |
| 2 | Sistema | Precarga el correo si fue enviado desde la pantalla de recuperacion. |
| 3 | Usuario | Ingresa correo, codigo de 6 digitos, nueva contrasena y confirmacion. |
| 4 | Sistema | Valida el correo, el formato del codigo y la consistencia de las contrasenas. |
| 5 | Sistema | Envia `POST /auth/reset-password` al backend. |
| 6 | Sistema | Muestra el mensaje de confirmacion y redirige al login. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 4.1 | Si el codigo no tiene 6 digitos numericos, el sistema informa la regla y no envia la solicitud. |
| 4.2 | Si las contrasenas no coinciden o incumplen la politica minima, se muestra el error correspondiente. |
| 5.1 | Si el codigo expiro, es invalido o el backend rechaza la operacion, el sistema muestra el error recibido. |
| 5.2 | Si el usuario necesita un nuevo codigo, puede usar la accion "Reenviar codigo"; si existe enfriamiento, el sistema habilita el boton solo al terminar el contador. |
| 5.3 | Si supera el limite de intentos del codigo, el sistema informa el bloqueo del codigo actual y solicita pedir uno nuevo. |

### AGRO-05

| Campo | Valor |
|---|---|
| Caso de Uso | Ver instructivo inicial |
| Identificador | AGRO-05 |
| Actores | Agricultor autenticado |
| Tipo | Secundario |
| Referencias | RF-10 |
| Precondicion | El usuario ya inicio sesion y accede al chat por primera vez o no ha marcado el instructivo como visto. |
| Postcondicion | El instructivo se presenta en pasos y, al completarse, el backend registra el estado de onboarding. |
| Descripcion | Muestra un tutorial corto con recomendaciones de uso del chat, imagenes y panel lateral. |
| Resumen | Onboarding guiado para primer acceso al modulo de consultas. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Sistema | Al entrar al chat, consulta `GET /me`. |
| 2 | Sistema | Recupera nombre y correo del usuario para el panel lateral. |
| 3 | Sistema | Verifica si `onboarding_seen_at` esta vacio. |
| 4 | Sistema | Muestra tres cuadros de dialogo con instrucciones de uso. |
| 5 | Usuario | Avanza por cada paso hasta completar el instructivo. |
| 6 | Sistema | Envia `POST /me/onboarding-complete` para registrar el instructivo como completado. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 1.1 | Si no se puede consultar `GET /me`, el sistema omite el instructivo y no bloquea el uso del chat. |
| 5.1 | Si el usuario pulsa "Saltar instructivo", el flujo de dialogos se detiene. |
| 6.1 | Si no se puede registrar el onboarding completado, el usuario sigue usando el chat, aunque el backend puede volver a mostrar el instructivo en un acceso futuro. |

### AGRO-06

| Campo | Valor |
|---|---|
| Caso de Uso | Crear nueva consulta |
| Identificador | AGRO-06 |
| Actores | Agricultor autenticado |
| Tipo | Primario |
| Referencias | RF-05 |
| Precondicion | El usuario tiene una sesion activa y acceso al modulo de chat. |
| Postcondicion | Existe un chat activo listo para recibir mensajes. |
| Descripcion | Permite iniciar una nueva conversacion desde el boton "Nueva consulta" o de forma automatica al enviar el primer mensaje. |
| Resumen | Alta de chat con titulo derivado del primer prompt o titulo por defecto. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Desde el panel lateral, pulsa "Nueva consulta" o intenta enviar un primer mensaje sin chat seleccionado. |
| 2 | Sistema | Limpia el estado de mensajes, imagen adjunta y chat actual. |
| 3 | Sistema | Define el titulo del chat a partir del primer prompt o usa "Consulta sobre plantas". |
| 4 | Sistema | Envia `POST /chats` al backend. |
| 5 | Sistema | Inserta el nuevo chat en el panel lateral y lo deja como chat actual. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 4.1 | Si no se puede crear el chat, el sistema muestra "No se pudo crear el chat" y no continua con el envio. |
| 4.2 | Si el usuario ya tiene un proceso de creacion en curso, el sistema evita duplicar la operacion. |

### AGRO-07

| Campo | Valor |
|---|---|
| Caso de Uso | Enviar consulta de texto e imagen |
| Identificador | AGRO-07 |
| Actores | Agricultor autenticado |
| Tipo | Primario |
| Referencias | RF-07, RF-08, RF-09, RF-10, RF-11 |
| Precondicion | El usuario tiene sesion activa y un chat disponible o creable. |
| Postcondicion | La respuesta IA se muestra en pantalla y el sistema intenta persistir el intercambio en backend. |
| Descripcion | Permite redactar una consulta, adjuntar una imagen opcional, enviar el contenido al proveedor IA y guardar el resultado en el historial. |
| Resumen | Analisis de plantas con entrada multimodal. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Escribe una consulta y opcionalmente adjunta una imagen desde la galeria. |
| 2 | Sistema | Verifica que exista texto o imagen para poder enviar. |
| 3 | Sistema | Si no hay chat activo, crea uno automaticamente. |
| 4 | Sistema | Agrega el mensaje del usuario a la interfaz y limpia la caja de texto y el adjunto local. |
| 5 | Sistema | Envia la consulta al proveedor IA configurado. |
| 6 | Sistema | Recibe la respuesta del modelo y la guarda en backend mediante `POST /messages`. |
| 7 | Sistema | Muestra la respuesta IA en la conversacion y desplaza el scroll al final. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 2.1 | Si el usuario intenta enviar sin texto ni imagen, la accion se ignora. |
| 5.1 | Si el proveedor IA falla, el sistema utiliza un mensaje fallback como "No se pudo analizar la informacion". |
| 5.2 | Si la clave IA no esta configurada o la cuota fue agotada, la respuesta del proveedor informa el problema. |
| 6.1 | Si la persistencia del mensaje falla, la respuesta puede seguir visible en la UI, pero el historial recuperado desde backend puede quedar incompleto. |

### AGRO-08

| Campo | Valor |
|---|---|
| Caso de Uso | Consultar historial de chats |
| Identificador | AGRO-08 |
| Actores | Agricultor autenticado |
| Tipo | Primario |
| Referencias | RF-05, RF-06 |
| Precondicion | El usuario cuenta con sesion activa. |
| Postcondicion | El usuario visualiza el listado de conversaciones y puede abrir cualquiera de ellas. |
| Descripcion | Recupera la lista de chats del usuario y, al seleccionar uno, consulta sus mensajes persistidos. |
| Resumen | Consulta del historial conversacional por usuario. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Sistema | Al entrar al chat, solicita `GET /chats`. |
| 2 | Sistema | Muestra el panel lateral con la lista de conversaciones. |
| 3 | Usuario | Selecciona un chat existente. |
| 4 | Sistema | Solicita `GET /chats/{id}/messages`. |
| 5 | Sistema | Reconstruye la conversacion con prompts, respuestas e imagenes asociadas. |
| 6 | Sistema | Muestra el historial y desplaza la vista hasta el final. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 1.1 | Si la carga de chats falla, el sistema muestra "No se pudo cargar el historial". |
| 2.1 | Si el usuario no tiene conversaciones previas, se muestra el estado vacio "Sin consultas previas". |
| 4.1 | Si un mensaje no tiene prompt, respuesta o imagen valida, el sistema omite la parte vacia al reconstruir la conversacion. |

### AGRO-09

| Campo | Valor |
|---|---|
| Caso de Uso | Eliminar chat |
| Identificador | AGRO-09 |
| Actores | Agricultor autenticado |
| Tipo | Primario |
| Referencias | RF-05 |
| Precondicion | El usuario tiene sesion activa y existe al menos un chat en el historial. |
| Postcondicion | El chat seleccionado desaparece del listado y, si era el activo, se limpia la conversacion o se abre otro chat disponible. |
| Descripcion | Permite remover una conversacion del historial mediante confirmacion previa. |
| Resumen | Eliminacion controlada de un chat. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Pulsa el icono de eliminar en un chat del panel lateral. |
| 2 | Sistema | Muestra un dialogo de confirmacion irreversible. |
| 3 | Usuario | Confirma la eliminacion. |
| 4 | Sistema | Envia `DELETE /chats/{id}` al backend. |
| 5 | Sistema | Elimina el chat del panel lateral. |
| 6 | Sistema | Si hay otros chats, abre el primero disponible; si no, deja la vista vacia. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 3.1 | Si el usuario cancela la confirmacion, no ocurre ningun cambio. |
| 4.1 | Si el backend rechaza la eliminacion o no responde, el sistema muestra "No se pudo eliminar el chat". |

### AGRO-10

| Campo | Valor |
|---|---|
| Caso de Uso | Cerrar sesion |
| Identificador | AGRO-10 |
| Actores | Agricultor autenticado |
| Tipo | Primario |
| Referencias | RF-04 |
| Precondicion | El usuario tiene una sesion activa en la aplicacion. |
| Postcondicion | El token local se elimina y el usuario es redirigido a login. |
| Descripcion | Cierra la sesion actual del usuario y limpia las credenciales guardadas localmente. |
| Resumen | Finalizacion segura de la sesion activa. |

**Curso Normal**

| Nro. | Ejecutor | Paso o Actividad |
|---|---|---|
| 1 | Usuario | Pulsa la accion de cerrar sesion desde el modulo de chat. |
| 2 | Sistema | Si existe token, intenta enviar `POST /auth/logout` al backend. |
| 3 | Sistema | Elimina el token almacenado en `SharedPreferences`. |
| 4 | Sistema | Redirige al usuario a la pantalla de login. |

**Cursos Alternos**

| Nro. | Descripcion de acciones alternas |
|---|---|
| 2.1 | Si el backend no responde al logout, la app igualmente elimina el token local y finaliza la sesion en cliente. |

## Matriz Resumen de Casos de Uso

| ID | Caso de uso | Actor principal | Resultado esperado |
|---|---|---|---|
| AGRO-01 | Registrar cuenta | Usuario no autenticado | Cuenta creada e ingreso al chat |
| AGRO-02 | Iniciar sesion | Usuario no autenticado | Sesion autenticada |
| AGRO-03 | Solicitar recuperacion de contrasena | Usuario no autenticado | Codigo emitido y paso a reset |
| AGRO-04 | Restablecer contrasena | Usuario no autenticado | Contrasena actualizada |
| AGRO-05 | Ver instructivo inicial | Agricultor autenticado | Onboarding mostrado o marcado como visto |
| AGRO-06 | Crear nueva consulta | Agricultor autenticado | Chat activo creado |
| AGRO-07 | Enviar consulta de texto e imagen | Agricultor autenticado | Respuesta IA mostrada y guardado intentado |
| AGRO-08 | Consultar historial de chats | Agricultor autenticado | Conversaciones recuperadas |
| AGRO-09 | Eliminar chat | Agricultor autenticado | Chat removido del historial |
| AGRO-10 | Cerrar sesion | Agricultor autenticado | Token eliminado y vuelta a login |

## Anexos y Referencias

- SRS actualizado: `docs/SRS-AgroScan-Actualizado-2026.md`
- Manual tecnico: `docs/Manual-Tecnico-Desarrolladores-AgroScan.md`
- Acta de requerimientos: `docs/Acta_Requerimientos_Software_AgroScan_IA_v1.0.md`
- Codigo de autenticacion y consumo API: `lib/services/api_service.dart`
- Flujo principal de consulta: `lib/screens/chat_screen.dart`
- Pantallas de autenticacion: `lib/screens/auth_shell_screen.dart`, `lib/screens/forgot_password_screen.dart`, `lib/screens/reset_password_screen.dart`
