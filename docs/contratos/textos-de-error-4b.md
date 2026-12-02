# Textos de error de 4b para la persona (M4b.8) — APROBADOS por Kamilo el 2026-12-02

> Regla de Kamilo (2026-12-01): la persona nunca ve un codigo, un 404 ni un texto en ingles; lee que paso, en espanol.
> Inventario hecho el 2026-12-02 en `eventos-web` (sin el panel) y `eventos-app`. Bugs: BUG-600 a BUG-603.
> La API no cambia (PHP y C# responden igual): lo que cambia es como lo dicen la webapp y la app.

## Como se arregla (igual en los dos clientes)

1. **Un traductor de errores por cliente** (`textoDelError(error, accion)`): toma el codigo (venga en `code` o en `message`), lo
   pasa al texto de la tabla; un texto en espanol que manda el servidor y esta en la lista de abajo sale tal cual; todo lo demas
   (texto en ingles de Laravel, "Backend error 4xx", "HTTP 4xx") sale con el texto general de la accion.
2. **Los proxys de Next pasan `code`** ademas de `message` (hoy networking llega como "Backend error 422").
3. **Ningun exito falso ni silencio:** "Pregunta enviada" y "Gracias por tu evaluacion" solo si el servidor dijo que si; votar una
   encuesta cerrada, responder, bloquear, desbloquear y la foto de perfil de la app avisan si fallan.
4. Cada texto con su prueba en el cliente (vitest en la webapp; la app no tiene pruebas: se revisa en el emulador).

## Textos por codigo

| Codigo o texto que llega | Donde | Texto propuesto |
|---|---|---|
| `INSUFFICIENT_POINTS` | canjear premio | No tienes puntos suficientes para este premio. |
| `REWARD_OUT_OF_STOCK` | canjear premio | Este premio se agotó. |
| `REDEMPTION_ALREADY_PENDING` | canjear premio | Ya tienes un canje pendiente de este premio. Muéstralo en el stand. |
| `REWARD_NOT_AVAILABLE` (solo C#) | canjear premio | Este premio ya no está disponible. (y refresca el catalogo; decidido 2026-12-01) |
| `REWARDS_DISABLED` | canjear premio | Los premios no están disponibles en este momento. |
| `DAILY_LIMIT` (networking) | enviar solicitud | Ya enviaste las 30 solicitudes de hoy. Mañana puedes enviar más. |
| `EVENT_LIMIT` | enviar solicitud | Llegaste al límite de 100 solicitudes en este evento. |
| `CONTACT_ALREADY_SENT` | enviar solicitud | Ya tienes una solicitud con esta persona. |
| `CONTACT_BLOCKED` | enviar solicitud | No puedes enviarle una solicitud a esta persona. |
| `INVALID_TARGET` (a ti mismo) | enviar solicitud | No puedes enviarte una solicitud a ti mismo. |
| `NOT_FOUND` (networking) | enviar solicitud, ver perfil | Esta persona ya no está disponible en el networking. |
| `ALREADY_RESPONDED` | aceptar o ignorar | Esta solicitud ya fue respondida. (y refresca la lista) |
| `FORBIDDEN` (networking) | todas | No tienes acceso a esta acción. |
| `DAILY_LIMIT` (muro, fotos, historias, preguntas) | publicar | El texto del servidor: "Has alcanzado el límite de N por día." |
| `SESSION_ENDED` / `SESSION_CANCELLED` / `EVENT_NOT_IN_PERSON` | Asistiré | Esta sesión ya terminó. / Esta sesión se canceló. / Este evento es solo virtual. (ya puestos en M4b.7a) |
| "La pregunta contiene contenido no permitido." | preguntar | Tal cual. |
| "Ya evaluaste esta sesión." / "Ya evaluaste este speaker." | calificar | Tal cual (hoy en varios lados se pierde o dice "Gracias"). |
| "La encuesta no está activa." | votar | Esta encuesta ya cerró. |
| "No puedes dar like a tu propia foto." | like | Tal cual (la app hoy no lo dice). |
| "Concurso no activo." | concurso | Nada (el banner no sale; asi esta bien). |
| "No eres asistente de este evento." / "No tienes un evento activo." | todas | No estás registrado en este evento. |
| 404 de Laravel ("No query results for model ...") | todas | Esto ya no está disponible. (y refresca la lista) |
| 429 de Laravel ("Too Many Attempts.") | todas | Vas muy rápido. Espera un momento e intenta de nuevo. |
| 422 de validacion | formularios | Los campos marcados (como ya hace el perfil de escritorio); si no hay campos: Revisa los datos e intenta de nuevo. |
| Sin red o el servidor no responde | todas | Sin conexión. Intenta de nuevo. |
| Lo demas (500, desconocido) | todas | El texto general de la accion, por ejemplo "No pudimos enviar tu comentario. Intenta de nuevo." |

## Inventario (resumen; el detalle con archivo y linea quedo en la sesion del 2026-12-02)

- **Codigo crudo a la vista:** app, enviar solicitud ("No se pudo enviar: CONTACT_BLOCKED") y canjear ("INSUFFICIENT_POINTS"); webapp,
  networking ("Backend error 422/409/404/403", "No se pudo enviar: Backend error 422").
- **Ingles de Laravel a la vista:** responder una solicitud que ya no esta ("No query results for model ..."); los 429 ("Too Many
  Attempts.") en muro, fotos, historias, perfil, preguntas y canje.
- **Mapeo que no corre:** canjear en la webapp (BUG-602).
- **Exito falso:** preguntar en la webapp (BUG-600); calificar sesion en la app (BUG-601).
- **Silencio:** calificar en la webapp movil y en la app (speaker, streaming); votar encuestas (un 422 queda como respondida); upvote;
  likes en la webapp movil y la app; responder, bloquear y desbloquear en la app; foto de perfil de la app con 422 o 429; onboarding
  (encuesta y campos) en la app.
