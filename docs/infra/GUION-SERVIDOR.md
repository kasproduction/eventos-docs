# Guion de las dos sesiones de servidor

> Escrito el 2026-12-18 despues de ensayar el despliegue en el MSI (`eventos-api-dotnet/scripts/ensayo-despliegue-msi.sh`).
> Decisiones de Kamilo: todo lo de servidor junto, en **dos** sesiones, para no pagar el servidor prendido (2026-12-16), y el servidor
> se instala **limpio**, sin el snapshot de agosto: no hay datos de cliente que conservar (2026-12-18). Este guion no repite la lista
> de despliegue: la ordena en el tiempo y dice que se prueba, que se mide y cuando se apaga. El detalle de cada paso esta en
> `docs/NEXT-SESSION.md`, "DESPLIEGUE PENDIENTE" (pasos 1 a 15). Nunca valores de secretos aqui.
>
> Secciones: antes de prender, sesion 1, Humo (10 minutos tras cada despliegue), Simulacro de evento (un recorrido por rol), entre las
> dos sesiones, sesion 2, lo que dejo el ensayo.

## Antes de prender (en local, sin costo)

Decisiones que tienen que estar tomadas:

1. **El nivel: decidido (Kamilo, decisiones.md 2026-12-19).** Un solo droplet con todo adentro (Nivel 0, `ROL=todo`), por un mes:
   4 vCPU dedicada solo mientras se mide (paso 4 de la sesion 1), despues se baja al mas chico que aguante la demo, y al cerrar el
   mes imagen (snapshot) y destruir. Las mediciones de los hitos (M2.10.1, M4f.1, M3.5.2) quedan medidas en Nivel 0, no en el nivel
   que se vende.
2. **Costo por hora** de la 4 vCPU dedicada y del tamaño chico, para saber cuanto cuesta cada hora de las sesiones y el mes.
3. **El dominio** y quien es el superadmin de la instalacion (`eventos:instalar` pide organizacion, nombre y correo).

Lo que se deja listo:

- [ ] `! doctl auth init` con el token nuevo (P.0; lo corre Kamilo).
- [ ] Repos en `main` y en verde: runner del MSI de C# y CI de la webapp. Los commits que se suben, anotados.
- [ ] Los secretos, todos nuevos (paso 2 de la lista), en el gestor de claves: `APP_KEY`, `APP_QR_SECRET`, `SOCKET_INTERNAL_SECRET`,
      `WEBAPP_INTERNAL_SECRET`, un par VAPID nuevo, Resend, R2, MySQL, Redis, `MAGIC_LINK_SECRET`, Sentry y las llaves reales de
      Turnstile.
- [ ] Las llaves de despliegue de los repos privados (o `git archive` desde el PC, como dice `deploy.sh`).
- [ ] Una cuenta de correo de prueba que reciba (para el Humo) y los aparatos del Simulacro cargados.
- [ ] Repetir el ensayo si algo cambio desde el 2026-12-18, en el MSI: `scripts/ensayo-despliegue-msi.sh php limpia csharp web
      nginx probar` (unos 20 minutos) y `python3 scripts/ensayo-trabajos.py` (con la base limpia hace falta un evento: crearlo antes en
      el panel). Al terminar, `apagar` (o `borrar`).

## Sesion 1: instalar, probar y medir

Objetivo: el sistema de hoy (C# atiende toda la API) instalado limpio, probado con el Humo y el Simulacro, con las mediciones de los
hitos y las alertas puestas. Termina con el servidor en marcha una semana (la regla de "quitar PHP una semana despues del cruce").

**1. Instalar**, en el orden de la lista:

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | El droplet en el tamaño chico (decisiones 2026-12-19), luego `deploy.sh` (Ubuntu 24.04), PHP 8.3.36 o mas | `php -v`, `nginx -t` |
| 2 | Secretos nuevos en el `.env` real desde `.env.production.example` | `security:check` (paso 5) |
| 3 | La base vacia y el respaldo programado | el usuario entra; el cron del respaldo |
| 4 | 184 migraciones, la de `cruce` y `eventos:instalar` | 1 usuario, 0 eventos, 38 plantillas de correo |
| 5 | `security:check` sin criticos; el superadmin activa su 2FA en el panel | entra al panel |
| 6 | Caches de Laravel y Filament, `npm ci && npm run build` | `public/build/manifest.json` |
| 7 | .NET 10.0.15 o mas, la Api publicada, su servicio y sus variables | `curl 127.0.0.1:8080/api/v1/health` todo ok |
| 8 | Worker liviano y pesado (dos servicios), Chromium para el pesado | "Worker en modo liviano" y "pesado" en el registro |
| 9 | Webapp con pnpm 10, `CI=true`, sus variables | `app.<dominio>` abre |
| 10 | Totems con el kiosko `8c0fb21` | el kiosko abre contra el dominio |
| 11 | PHP, Api y Workers del mismo corte; Horizon prendido | 17 recurrentes en Hangfire |
| 12 | Nginx: `nginx-api.conf`, el mapa (245 rutas) y la location de las paginas | el Humo |

**2. Humo** (abajo): los 10 minutos completos. Si un punto falla, no se sigue al Simulacro.

**3. Simulacro de evento** (abajo), con los cinco roles y sus aparatos reales. Es tambien la prueba de lo que el ensayo no pudo ver:
Cloudflare, R2, Resend, Turnstile real y Sentry (paso 15).

**4. Medir**, con el sistema ya probado (las mediciones necesitan un evento: el del Simulacro sirve). Antes, subir el droplet a 4 vCPU
dedicada, solo CPU y RAM, y repetir el Humo:

- [ ] M1.2.5: la zona horaria del MySQL de produccion.
- [ ] P.3: punto de partida con `tests/load/entrar-por-la-puerta.js`.
- [ ] M2.10.1 y M4f.1: la medicion de los hitos 1 y 3 con los k6 de agosto (M4f.1 incluye las 29 escrituras de 4b,
      `e5-e6-fotos-y-control.js` a R2, la ola de login y `e1-puertas-abiertas.js`).
- [ ] M1.5.6 y P.4: lo de bajar pedidos por pantalla (B3.1, B3.2, B3.7 a B3.9) con 300 personas.
- [ ] M3.5.2: 1.000 en una sala con el chat de SignalR (`e4-chat-magistral.js` adaptado), antes de cualquier evento.
- [ ] Las rutas cruzadas detras del Nginx real, anotadas con `anotar-medicion.sh` (paso 13).

**5. Dejar puesto** para la semana de espera:

- [ ] M2.9.3 y B4.1: alertas externas a health, app y socket (BetterStack o UptimeRobot) y Sentry con sus etiquetas.
- [ ] B4.2: el respaldo cifrado a R2 por cron, con una restauracion probada.
- [ ] B1.3: `security:check` contra el `.env` real, en verde.

**6. Antes de cerrar la sesion:** las cifras y los commits desplegados al roadmap. Con la medicion hecha, bajar el droplet al tamaño
chico (`doctl compute droplet-action resize`, apagado unos minutos) y que el Humo pase otra vez. DigitalOcean no achica el disco: el
droplet **nace en el tamaño chico** y para medir se sube a 4 vCPU dedicada **solo CPU y RAM** (sin `--resize-disk`); si naciera
grande, no se podria bajar. Se
queda prendido la semana: es la red para devolver una ruta a PHP con `descruzar.sh`.

**Al cerrar el mes** (decisiones.md 2026-12-19): imagen del droplet (snapshot) y destruirlo. La app no se publica en tiendas sin
cliente.

## Humo: 10 minutos despues de cada despliegue

Sirve en el servidor y en el MSI. Se necesita: el PC con el panel abierto, un telefono con la app (cuenta de prueba de asistente),
un segundo aparato con la webapp (otra cuenta de prueba), un telefono con la app del staff de puerta y una terminal en la maquina.

| # | Que | Como | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|---|
| 1 | La API es C# | `curl -sI https://api.<dominio>/api/v1/version` | 200 con `X-Backend: dotnet` | [ ] | [ ] |
| 2 | Los dos Workers vivos | `journalctl -u <worker-liviano> -u <worker-pesado> \| grep "Worker en modo"` y Hangfire | las dos lineas; 17 recurrentes | [ ] | [ ] |
| 3 | Un correo de prueba | en la webapp, pedir el enlace de acceso con la cuenta de prueba | llega en menos de 1 minuto y entra | [ ] | [ ] |
| 4 | La webapp entra y la agenda carga | despues de entrar, abrir Agenda | las sesiones del evento, sin error | [ ] | [ ] |
| 5 | El panel con 2FA | entrar a `/admin` con el codigo de la app de autenticacion | el panel abre en el evento | [ ] | [ ] |
| 6 | Chat en tiempo real | la app y la webapp en la misma sesion en vivo; escribir en una | aparece en la otra en menos de 1 segundo | [ ] | [ ] |
| 7 | Un check-in | con la app del staff, escanear el Mi QR de la cuenta de prueba | "ingreso registrado" y la cifra sube en el panel | [ ] | [ ] |
| 8 | Un push de prueba | en el panel, Anuncios, publicar uno con push (o Push programadas, Enviar ahora) | llega al telefono y abre el anuncio | [ ] | [ ] |
| 9 | Las paginas que eran de PHP | `curl -sI https://api.<dominio>/data-center` | 302 al Data Center del panel, `X-Backend: dotnet` | [ ] | [ ] |
| 10 | Sin errores nuevos | Sentry y `journalctl -p err --since "-15min"` de los servicios | nada nuevo | [ ] | [ ] |

Si un punto sale en "no lo vi": se anota cual, en que aparato y que se vio; si es del despliegue de hoy, `descruzar.sh` o volver al
corte anterior antes de seguir.

## Simulacro de evento

Un evento falso de principio a fin, para ver con los ojos de cada rol lo que las pruebas no ven. Sirve igual en local (la API de C#
con `api-local.sh`, la webapp, el emulador de Android y el kiosko en el navegador) y en el servidor. Cada rol tiene su pagina; se
marca "lo vi" o "no lo vi" en cada paso y lo que no se vio va al BUG-LOG con el paso y el aparato.

**El evento:** "Simulacro", un dia, dos salones (Auditorio y Sala A), cuatro sesiones (una en vivo durante el simulacro), un sponsor
con stand, el modulo de preguntas, una encuesta y una pagina personalizada. **Las personas:** el organizador, tres asistentes de
prueba (uno con la etiqueta VIP), un staff de puerta, un vendedor del sponsor y un operador. Se hace en orden: organizador (antes),
asistente y staff de puerta (la llegada), operador y vendedor (durante), organizador (despues).

### Organizador — PC con el navegador (el panel)

| # | Paso | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|
| 1 | Entrar a `/admin` con el 2FA | el panel abre | [ ] | [ ] |
| 2 | Crear el evento en `/admin/eventos/nuevo` | queda elegido en el panel | [ ] | [ ] |
| 3 | Identidad: logo, colores y la etiqueta VIP en la Escarapela | la vista previa los muestra | [ ] | [ ] |
| 4 | Salones y Agenda: dos salones y cuatro sesiones, una que empiece ya | aparecen en la agenda de la webapp | [ ] | [ ] |
| 5 | Speakers y Sponsors: uno de cada uno; el sponsor con su stand | salen en la webapp y en la app | [ ] | [ ] |
| 6 | Entrada: el enlace de registro o una invitacion; los tres asistentes | les llega el correo de acceso | [ ] | [ ] |
| 7 | Asistentes: a uno, el rol de staff de puerta; al vendedor, el stand | lo ven en su app al volver a entrar | [ ] | [ ] |
| 8 | Paginas: una pagina personalizada para todos | sale en Perfil de la app y en el menu de la webapp | [ ] | [ ] |
| 9 | Anuncios: uno con push | llega al telefono de los asistentes | [ ] | [ ] |
| 10 | Encuestas: una con tres opciones, lista para el operador | aparece en Mission Control | [ ] | [ ] |
| 11 | Durante: Data Center | las cifras suben con los ingresos y la participacion | [ ] | [ ] |
| 12 | Despues: terminar el evento | a quien llego al minimo le llega el recap (imagen y correo) | [ ] | [ ] |
| 13 | Data Center: exportar todo | llega el aviso y baja el ZIP | [ ] | [ ] |

### Asistente — telefono Android con la app (y otro con la webapp en el navegador del telefono)

| # | Paso | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|
| 1 | Abrir el correo de acceso y entrar | entra sin clave | [ ] | [ ] |
| 2 | Bienvenida: foto e intereses | los intereses sin emoji; suma los puntos | [ ] | [ ] |
| 3 | Agenda: marcar una sesion y "Asistire presencialmente" | queda en Mi agenda | [ ] | [ ] |
| 4 | Mi QR | la credencial con el evento, el contador y, al VIP, la banda | [ ] | [ ] |
| 5 | Llegar a la puerta y mostrar el QR | el staff lo registra; el asistente lo ve en su app | [ ] | [ ] |
| 6 | Entrar a la sesion en vivo: chat y una pregunta | el chat llega a los demas; la pregunta, al operador | [ ] | [ ] |
| 7 | Votar la encuesta cuando el operador la abra | el voto cuenta; ve los resultados al cerrarse | [ ] | [ ] |
| 8 | Social: subir una foto al muro | sale en el muro de los otros asistentes | [ ] | [ ] |
| 9 | Networking: pedir contacto a otro asistente | al otro le llega el aviso | [ ] | [ ] |
| 10 | Perfil: abrir la pagina personalizada | se lee en el tema de la app | [ ] | [ ] |
| 11 | Al terminar el evento: el recap | la imagen con sus horas y sesiones | [ ] | [ ] |

### Staff de puerta — telefono Android con la app (rol staff de puerta) y la tablet con el kiosko en la sala

| # | Paso | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|
| 1 | Entrar a la app con su cuenta | ve el escaner de la puerta | [ ] | [ ] |
| 2 | Aceptar la asignacion a su sala (la hace un admin desde la app, Asignar Staff) | la sala queda en su pantalla | [ ] | [ ] |
| 3 | Escanear el QR de un asistente | "ingreso registrado" con su nombre | [ ] | [ ] |
| 4 | Escanear el mismo QR otra vez | dice que ya entro, sin contarlo dos veces | [ ] | [ ] |
| 5 | Escanear un QR de otro evento o vencido | lo rechaza con el motivo | [ ] | [ ] |
| 6 | Sin conexion: modo avion, escanear dos, volver | al volver se suben los dos, con su hora (sin "hora dudosa") | [ ] | [ ] |
| 7 | Tablet con el kiosko de la sala: un asistente escanea | entra a la sala y la ocupacion sube | [ ] | [ ] |

### Vendedor — telefono Android con la app

| # | Paso | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|
| 1 | Aceptar la invitacion al stand (correo o enlace) | ve su stand en la app | [ ] | [ ] |
| 2 | Escanear el QR de un asistente | queda como contacto (lead) | [ ] | [ ] |
| 3 | Clasificarlo y dejar una nota | se guarda; sale en el historial | [ ] | [ ] |
| 4 | Estadisticas del stand | las cifras con ese contacto | [ ] | [ ] |
| 5 | Exportar en CSV y en Excel | bajan los dos archivos con las mismas filas | [ ] | [ ] |

### Operador — PC o tablet con Mission Control y una pantalla (TV o segunda pantalla) con el display

| # | Paso | Tiene que pasar | Lo vi | No lo vi |
|---|---|---|---|---|
| 1 | Abrir Mission Control de la sesion en vivo desde la Agenda del panel | abre sin pedir clave (enlace firmado) | [ ] | [ ] |
| 2 | Abrir el display en la pantalla | muestra la sesion | [ ] | [ ] |
| 3 | Ver "personas participando" | sube cuando los asistentes escriben o votan | [ ] | [ ] |
| 4 | Aprobar una pregunta y mostrarla | sale en el display y en la app | [ ] | [ ] |
| 5 | Abrir la encuesta, cerrarla y mostrar los resultados | los votos llegan en vivo; el display muestra el resultado | [ ] | [ ] |
| 6 | Borrar un mensaje del chat | desaparece en la app y en la webapp | [ ] | [ ] |
| 7 | Event Pulse en otra pestana | las cifras del evento se mueven | [ ] | [ ] |
| 8 | Terminar la sesion | la app la muestra terminada | [ ] | [ ] |

## Entre las dos sesiones (en local)

- Quitar PHP de cada modulo (M4a.6, M4b.9, M4c.10, M4d.12, M4e.9), con el runner del MSI en verde.
- La fase 5 que es local: M5.1.1 (C# toma el esquema), M5.1.3, M5.3.1 y M5.3.2.
- Volver a correr el ensayo con el codigo sin PHP, y el Humo en el MSI: es lo que se sube en la sesion 2.

## Sesion 2: apagar PHP (una semana despues, como minimo)

Objetivo: el sistema final sin PHP ni Node, medido y con el catalogo de niveles actualizado.

1. Revisar la semana: Sentry, las alertas, `panel-rutas.sh` (errores por ruta). Si alguna ruta se devolvio a PHP, esta sesion
   no apaga PHP.
2. Desplegar el codigo sin PHP (lo que quedo de la fase 4 y la 5 local). El Humo.
3. M5.2.1: quitar el reparto por ruta, todo a C# salvo Next; `X-Backend` se queda.
4. M5.2.2: apagar PHP-FPM, Horizon (antes, sus colas en 0), el cron del scheduler y Telescope; borrar el worker Docker de PHP.
5. M5.1.2 y M5.1.5: borrar las tablas que solo usaba Laravel y `events.silent_disco_enabled`, con respaldo antes.
6. M5.2.3 y M5.2.4: Terraform y pipeline sin el rol PHP; respaldo, alertas y torre apuntando solo a C#.
7. El Humo y el Simulacro otra vez, sin PHP.
8. M5.2.5: la bateria completa de `tests/load` y el catalogo de niveles en `STACK-PRODUCCION.md`.
9. Snapshot y apagar (o dejar prendido si hay cliente).

## Lo que dejo el ensayo (2026-12-18)

- `deploy.sh` no instalaba .NET ni creaba los servicios de C# (paso 7 de la lista; la plantilla esta en el script del ensayo).
- `deploy.sh` instalaba pnpm sin version (hoy trae la 12, que no instala la webapp) y Node 20; quedo pnpm 10 y Node 22, como la CI.
- El backend compila con npm, no con pnpm. Por ssh, pnpm necesita `CI=true` para instalar sobre un `node_modules` viejo.
- `security:check` bloquea sin `SESSION_SECURE_COOKIE=true` y con la siembra demo; la instalacion limpia sale sin criticos.
- Camino limpio (fase `limpia`): 184 migraciones, la de `cruce` y `eventos:instalar` dejan 1 usuario, 0 eventos y 38 plantillas; el
  superadmin activa el 2FA en el panel nuevo en el primer ingreso.
- La linea "Worker en modo" solo sale con el nivel de registro por defecto. Horizon sigue prendido mientras viva Filament.
