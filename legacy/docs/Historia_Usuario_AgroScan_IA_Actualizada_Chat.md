# Historia de Usuario Actualizada - Chat IA (AgroScan)

## Enunciado
- `ID`: `AGR-006`
- `Rol`: Agricultor
- `Característica / Funcionalidad`: Consulta IA (Texto + Foto)
- `Razón / Resultado`: Obtener orientación y diagnóstico desde el chat con texto e imagen opcional.

## Criterios de aceptación
| Identificador (ID) de la historia | Rol | Característica / Funcionalidad | Razón / Resultado | Número (#) de Escenario | Criterio de Aceptación (Título) | Contexto | Evento | Resultado / Comportamiento esperado |
|---|---|---|---|---:|---|---|---|---|
| AGR-006 | Agricultor | Consulta IA (Texto + Foto) | Obtener orientación y diagnóstico desde el chat con texto e imagen opcional. | 6.1 | Consulta enviada y respuesta IA | El Agricultor está en el chat y tiene conexión a internet. | El Agricultor escribe una consulta (de plantas o general), opcionalmente adjunta una imagen y pulsa "Enviar". | La app crea o usa el chat activo, envía texto e imagen opcional al servicio IA sin validación previa de dominio, muestra la respuesta en pantalla y guarda prompt/respuesta en historial. |
| AGR-006 | Agricultor | Consulta IA (Texto + Foto) | Obtener orientación y diagnóstico desde el chat con texto e imagen opcional. | 6.2 | Consulta con saludo o cortesía | El Agricultor está en el chat. | El Agricultor envía mensajes como "hola", "¿cómo estás?" o "gracias". | La app envía igualmente el mensaje al modelo IA y muestra la respuesta obtenida, sin respuestas locales fijas. |
| AGR-006 | Agricultor | Consulta IA (Texto + Foto) | Obtener orientación y diagnóstico desde el chat con texto e imagen opcional. | 6.3 | Consulta con tema general | El Agricultor está en el chat y envía una consulta no vegetal. | El Agricultor envía un mensaje general como "dime el clima". | La app no bloquea la consulta y la envía al modelo IA. La respuesta se visualiza y se guarda en historial. |
| AGR-006 | Agricultor | Consulta IA (Texto + Foto) | Obtener orientación y diagnóstico desde el chat con texto e imagen opcional. | 6.4 | Consulta con solo imagen | El Agricultor adjunta una imagen sin escribir texto. | El Agricultor pulsa "Enviar". | La app envía la imagen con prompt por defecto: "Analiza esta imagen y dame un diagnóstico y recomendaciones." y presenta la respuesta de IA. |
| AGR-006 | Agricultor | Consulta IA (Texto + Foto) | Obtener orientación y diagnóstico desde el chat con texto e imagen opcional. | 6.5 | Persistencia de conversación | El usuario envió una consulta y se obtuvo respuesta de IA. | La app registra el intercambio en backend (prompt, response e imagen opcional). | El historial queda disponible para consultas posteriores del mismo usuario autenticado. |

## Historia técnica complementaria
- `ID`: `AGR-006-API`
- `Rol`: Servicio IA (OpenAI/Gemini)
- `Característica / Funcionalidad`: Procesar consulta y generar respuesta
- `Razón / Resultado`: Devolver una respuesta útil al Agricultor desde el chat.

| Identificador (ID) de la historia | Rol | Característica / Funcionalidad | Razón / Resultado | Número (#) de Escenario | Criterio de Aceptación (Título) | Contexto | Evento | Resultado / Comportamiento esperado |
|---|---|---|---|---:|---|---|---|---|
| AGR-006-API | Servicio IA (OpenAI/Gemini) | Procesar consulta y generar respuesta | Devolver una respuesta útil al Agricultor desde el chat. | 3.1 | Procesamiento y respuesta exitosa | La app envía una solicitud con texto y una imagen opcional al proveedor de IA. | El servicio IA recibe la petición y procesa el contenido. | El servicio retorna una respuesta textual. La app valida el resultado y lo muestra al usuario en el chat. |
| AGR-006-API | Servicio IA (OpenAI/Gemini) | Procesar consulta y generar respuesta | Devolver una respuesta útil al Agricultor desde el chat. | 3.2 | Fallo de conexión o timeout | La app intenta consultar el proveedor IA pero hay problemas de red o tiempo de espera. | La solicitud no completa correctamente. | La app informa el error al usuario y mantiene la conversación sin bloquear la interfaz. |
| AGR-006-API | Servicio IA (OpenAI/Gemini) | Procesar consulta y generar respuesta | Devolver una respuesta útil al Agricultor desde el chat. | 3.3 | Respuesta vacía o formato no válido | El proveedor IA responde sin contenido útil o con estructura no esperada. | La app intenta extraer el texto de respuesta. | La app muestra un mensaje de fallback: "No se obtuvo respuesta del modelo." |
| AGR-006-API | Servicio IA (OpenAI/Gemini) | Procesar consulta y generar respuesta | Devolver una respuesta útil al Agricultor desde el chat. | 3.4 | Error HTTP del proveedor IA | El proveedor responde con código HTTP de error. | La app recibe el estado de error del servicio IA. | La app presenta el detalle del error y permite seguir enviando consultas. |
