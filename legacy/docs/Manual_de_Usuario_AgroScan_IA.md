# Manual de Usuario
# AgroScan IA

## Control del documento

| Campo | Valor |
|---|---|
| Proyecto | AgroScan IA |
| Tipo de documento | Manual de usuario |
| Version | 1.0 |
| Fecha | 2026-03-03 |
| Estado | Borrador base |
| Elaborado para | Usuario final de AgroScan IA |
| Base tomada como referencia | Manual de Usuario Administrador de Compost - Cefa |

## Tabla de contenido

1. Objetivo
2. Alcance
3. Terminos y definiciones
4. Introduccion
5. Objetivo del sistema
6. Alcance funcional y organizacional
7. Acceso al sistema
8. Estructura de navegacion
9. Modulos del sistema
10. Recomendaciones de uso
11. Mensajes y errores frecuentes
12. Soporte y observaciones finales

## 1. Objetivo

Este manual tiene como objetivo guiar al usuario final en el uso de AgroScan IA, explicando de forma clara como registrarse, iniciar sesion, recuperar el acceso, realizar consultas sobre plantas, adjuntar imagenes, revisar el historial y cerrar sesion de manera correcta.

## 2. Alcance

Este documento cubre las funciones visibles actualmente en la aplicacion AgroScan IA:

- Registro de cuenta.
- Inicio de sesion.
- Recuperacion de contrasena.
- Restablecimiento de contrasena mediante codigo.
- Tutorial inicial de primer ingreso.
- Creacion y consulta de chats.
- Envio de preguntas sobre plantas por texto.
- Adjuntar imagenes para mejorar el diagnostico.
- Consulta del historial.
- Eliminacion de chats.
- Cierre de sesion.

## 3. Terminos y definiciones

| Termino | Definicion |
|---|---|
| AgroScan IA | Aplicacion de apoyo para consultas sobre plantas mediante inteligencia artificial. |
| Chat | Conversacion donde se guardan preguntas y respuestas del usuario. |
| Consulta | Mensaje enviado por el usuario para analizar una planta o su condicion. |
| Historial | Listado de consultas anteriores guardadas por el usuario. |
| Onboarding | Instructivo corto que aparece en el primer ingreso al modulo principal. |
| IA | Inteligencia artificial usada para generar respuestas y recomendaciones. |
| Codigo de recuperacion | Codigo temporal enviado al usuario para cambiar la contrasena. |

## 4. Introduccion

AgroScan IA es una aplicacion pensada para apoyar al usuario en la identificacion de posibles problemas en plantas, cultivos, huertas o jardines. El sistema permite escribir sintomas, adjuntar una imagen y recibir una respuesta automatizada con orientacion inicial.

La aplicacion no reemplaza la revision de un agronomo o especialista. Su funcion es informativa y de apoyo, por lo que siempre se recomienda validar la informacion cuando la decision tenga impacto tecnico o economico.

## 5. Objetivo del sistema

El objetivo principal de AgroScan IA es brindar una herramienta digital que permita al usuario:

- Registrar y administrar su acceso de forma sencilla.
- Consultar sintomas observados en una planta.
- Adjuntar imagenes para mejorar el analisis.
- Conservar un historial de consultas para referencia posterior.
- Recibir orientacion rapida sobre posibles problemas, tratamientos y prevencion.

## 6. Alcance funcional y organizacional

AgroScan IA esta orientado a usuarios que requieren una herramienta de apoyo para consultas vegetales. El sistema se enfoca en problemas relacionados con:

- Hojas amarillas, secas o con manchas.
- Marchitez.
- Plagas visibles.
- Problemas de raiz.
- Recomendaciones basicas de tratamiento y prevencion.

El sistema no esta orientado a responder consultas fuera del contexto vegetal. Si el usuario envia informacion ajena a plantas, la aplicacion puede rechazar la solicitud o devolver una respuesta limitada al dominio agricola.

## 7. Acceso al sistema

### 7.1 Requisitos previos

Antes de usar AgroScan IA, tenga en cuenta lo siguiente:

- Dispositivo con acceso a internet.
- Cuenta registrada en la aplicacion, o correo disponible para crearla.
- Acceso al correo electronico para recuperar la contrasena si es necesario.
- Permiso de galeria en el dispositivo si desea adjuntar imagenes.

### 7.2 Inicio de sesion

Ruta de acceso: Pantalla principal de autenticacion.

Pasos:

1. Ingrese su correo electronico.
2. Ingrese su contrasena.
3. Pulse el boton `Iniciar sesion`.
4. Si las credenciales son correctas, el sistema abrira el modulo principal de chat.

Campos de la pantalla:

| Campo | Descripcion |
|---|---|
| Correo electronico | Correo registrado por el usuario. |
| Contrasena | Clave de acceso a la cuenta. |
| Olvidaste tu contrasena | Enlace para iniciar la recuperacion de acceso. |
| Iniciar sesion | Boton para validar credenciales e ingresar. |
| Registrarse | Pestana para crear una cuenta nueva. |

> Captura sugerida: pantalla de inicio de sesion.

### 7.3 Registro de cuenta

Ruta de acceso: Pantalla principal de autenticacion -> pestana `Registrarse`.

Pasos:

1. Abra la pestana `Registrarse`.
2. Ingrese su nombre.
3. Ingrese su correo electronico.
4. Ingrese una contrasena de minimo 6 caracteres.
5. Pulse `Crear cuenta`.
6. Si el registro es exitoso, el sistema lo llevara al chat principal.

Campos de la pantalla:

| Campo | Descripcion |
|---|---|
| Nombre | Nombre del usuario. |
| Correo electronico | Correo de acceso y recuperacion. |
| Contrasena | Clave de acceso con minimo 6 caracteres. |
| Crear cuenta | Boton para registrar la cuenta. |

> Captura sugerida: pantalla de registro.

### 7.4 Recuperar contrasena

Ruta de acceso: `Olvidaste tu contrasena?`

Pasos:

1. Pulse la opcion `Olvidaste tu contrasena?`.
2. Ingrese el correo electronico asociado a su cuenta.
3. Pulse `Continuar`.
4. El sistema mostrara un mensaje de confirmacion y redirigira a la pantalla de nueva contrasena.
5. Si el correo existe, recibira un codigo de recuperacion y se activara el temporizador para `Reenviar codigo`.

> Captura sugerida: pantalla de recuperacion de contrasena.

### 7.5 Restablecer contrasena

Ruta de acceso: Pantalla `Nueva contrasena`.

Pasos:

1. Ingrese o confirme su correo electronico.
2. Digite el codigo de 6 digitos recibido.
3. Ingrese la nueva contrasena.
4. Confirme la nueva contrasena.
5. Pulse `Guardar nueva contrasena`.
6. Si el proceso es exitoso, el sistema regresara a inicio de sesion.

Opciones adicionales:

- `Reenviar codigo`: permite solicitar un nuevo codigo cuando el temporizador lo habilite.
- `Volver a iniciar sesion`: regresa a la pantalla de acceso.

> Captura sugerida: pantalla de nueva contrasena.

## 8. Estructura de navegacion

### 8.1 Pantalla de autenticacion

La pantalla de autenticacion agrupa dos pestanas:

- `Iniciar sesion`
- `Registrarse`

Desde esta misma vista el usuario puede:

- ingresar al sistema,
- crear una cuenta,
- recuperar su contrasena.

### 8.2 Barra lateral

Una vez el usuario inicia sesion, accede al modulo principal. En pantallas amplias se muestra una barra lateral fija; en dispositivos pequenos se abre mediante el icono de menu.

La barra lateral permite:

- crear una `Nueva consulta`,
- ver el historial de conversaciones,
- seleccionar un chat anterior,
- eliminar un chat,
- visualizar el nombre y correo del usuario,
- cerrar sesion.

### 8.3 Barra superior

En la parte superior del modulo principal aparece el titulo `Diagnostico de Plantas`. En dispositivos moviles tambien aparece el icono de menu para abrir la barra lateral.

### 8.4 Area de contenido

Es el espacio central donde se muestran:

- el mensaje de bienvenida,
- tarjetas de sugerencias rapidas,
- los mensajes del usuario,
- las respuestas generadas por la IA.

### 8.5 Barra de composicion

En la parte inferior se encuentra el area para enviar consultas. Esta barra contiene:

| Elemento | Funcion |
|---|---|
| Boton de imagen | Permite adjuntar una foto desde la galeria. |
| Campo de texto | Permite describir sintomas o hacer preguntas sobre la planta. |
| Boton enviar | Envia la consulta al sistema. |
| Vista previa del adjunto | Muestra la imagen seleccionada antes de enviarla. |

> Captura sugerida: vista general del modulo principal con sidebar, historial y barra de envio.

## 9. Modulos del sistema

### 9.1 Tutorial inicial

Al primer ingreso al chat, AgroScan IA puede mostrar un instructivo corto de tres pasos. Este tutorial explica:

1. Como describir el problema de la planta.
2. Como adjuntar una imagen clara.
3. Como revisar el historial y crear nuevas consultas.

El usuario puede avanzar paso a paso o seleccionar `Saltar instructivo`.

### 9.2 Pantalla principal del chat

Cuando no hay mensajes cargados, la aplicacion muestra una bienvenida con sugerencias rapidas como:

- Manchas en hojas
- Marchitez
- Plagas visibles
- Problemas de raiz

Estas tarjetas sirven para iniciar una consulta de forma mas rapida.

> Captura sugerida: estado inicial del chat con tarjetas de sugerencias.

### 9.3 Crear nueva consulta

Ruta de acceso: Barra lateral -> `Nueva consulta`

Funcion:

- limpia la conversacion actual,
- deja listo el sistema para una nueva consulta,
- crea un nuevo chat cuando se envia el primer mensaje.

Si el usuario escribe un mensaje sin tener un chat abierto, el sistema crea automaticamente una nueva conversacion.

### 9.4 Enviar una consulta por texto

Pasos:

1. Escriba en el campo `Describe los sintomas de tu planta...`.
2. Pulse el boton de enviar.
3. El sistema mostrara el mensaje del usuario.
4. La IA analizara la informacion y devolvera una respuesta.

Durante el proceso puede aparecer el mensaje `La IA esta analizando...`.

### 9.5 Adjuntar una imagen

Pasos:

1. Pulse el icono para adjuntar imagen.
2. Seleccione una foto desde la galeria.
3. Revise la vista previa del archivo.
4. Si desea cambiarla, pulse el icono de cierre en la vista previa.
5. Envie la consulta con o sin texto adicional.

Recomendaciones:

- use imagenes claras y bien iluminadas,
- enfoque hojas, tallos, fruto o raiz afectados,
- evite fotos borrosas o muy oscuras.

### 9.6 Consultar historial

Ruta de acceso: Barra lateral.

Funcion:

- muestra la lista de consultas previas del usuario,
- permite abrir una conversacion anterior,
- recupera preguntas, respuestas e imagenes asociadas.

Si no existen consultas previas, el sistema mostrara el mensaje `Sin consultas previas`.

### 9.7 Eliminar un chat

Ruta de acceso: Barra lateral -> icono de eliminar del chat.

Pasos:

1. Ubique el chat que desea borrar.
2. Pulse el icono de eliminar.
3. Confirme la accion en la ventana emergente.
4. El sistema eliminara la conversacion del historial.

Importante:

- esta accion no se puede deshacer.

### 9.8 Cerrar sesion

Ruta de acceso: Barra lateral -> icono `Cerrar sesion`.

Funcion:

- finaliza la sesion actual,
- elimina el acceso guardado localmente,
- devuelve al usuario a la pantalla de autenticacion.

## 10. Recomendaciones de uso

Para obtener mejores resultados en AgroScan IA:

- describa sintomas visibles de forma concreta,
- indique si el problema afecta hojas, tallos, raiz o frutos,
- mencione color, tamano de manchas, presencia de insectos o marchitez,
- adjunte imagenes claras cuando sea posible,
- use una consulta por problema para mantener ordenado el historial,
- valide informacion critica con un especialista.

Ejemplos de consultas utiles:

- `Las hojas del tomate tienen manchas negras y bordes amarillos.`
- `Mi planta esta marchita aunque la riego todos los dias.`
- `Hay pequenos insectos blancos en la parte inferior de las hojas.`

## 11. Mensajes y errores frecuentes

| Situacion | Mensaje esperado o posible | Accion recomendada |
|---|---|---|
| Correo vacio | `Ingresa tu correo electronico.` | Complete el campo antes de continuar. |
| Correo invalido | `Ingresa un correo electronico valido.` | Verifique el formato del correo. |
| Contrasena vacia | `Ingresa una contrasena.` | Ingrese su clave. |
| Contrasena corta | `La contrasena debe tener al menos 6 caracteres.` | Use una contrasena mas larga. |
| Credenciales incorrectas | `Usuario o contrasena incorrectos.` | Revise sus datos o use recuperar contrasena. |
| Correo no registrado | `El correo electronico no esta registrado.` | Registre una cuenta o valide el correo ingresado. |
| Demasiados intentos | `Demasiados intentos. Intenta nuevamente mas tarde.` | Espere un momento y vuelva a intentarlo. |
| Codigo invalido o expirado | `El enlace de recuperacion ha expirado o es invalido...` | Solicite un nuevo codigo. |
| Fallo de historial | `No se pudo cargar el historial.` | Revise conexion e intente de nuevo. |
| Fallo al crear chat | `No se pudo crear el chat.` | Reintente el envio de la consulta. |
| Fallo al eliminar chat | `No se pudo eliminar el chat.` | Intente nuevamente. |
| Imagen no vegetal | `Solo puedo analizar plantas y sus condiciones...` | Envie una imagen real y clara de una planta. |

## 12. Soporte y observaciones finales

AgroScan IA es una herramienta de apoyo orientada al analisis informativo de plantas. Las respuestas generadas por IA pueden contener errores, por lo tanto:

- no deben considerarse como diagnostico profesional definitivo,
- deben revisarse con criterio tecnico cuando el caso lo requiera,
- es recomendable conservar evidencia fotografica y comparar varias consultas si el problema persiste.

Si vas a pasar este documento a Word, la recomendacion es:

1. mantener esta estructura numerada,
2. insertar capturas en cada bloque marcado como `Captura sugerida`,
3. agregar portada institucional y tabla de contenido automatica.
