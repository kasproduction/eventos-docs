# Guion de las dos sesiones de servidor

> Escrito el 2026-12-18 despues de ensayar el despliegue en el MSI (`eventos-api-dotnet/scripts/ensayo-despliegue-msi.sh`).
> Decision de Kamilo (2026-12-16): todo lo de servidor junto, en **dos** sesiones, para no pagar el servidor prendido. Este guion no
> repite la lista de despliegue: la ordena en el tiempo y dice que se mide, que se decide y cuando se apaga. El detalle de cada paso
> esta en `docs/NEXT-SESSION.md`, "DESPLIEGUE PENDIENTE" (pasos 1 a 15). Nunca valores de secretos aqui.

## Antes de prender (en local, sin costo)

Decisiones que tienen que estar tomadas, porque cambian lo que se hace en la sesion 1:

1. **La siembra demo del snapshot.** El ensayo mostro que `security:check` bloquea el despliegue si la base trae los usuarios
   `@eventos.test`, el staff con clave "password" y el evento `summit-empresarial-2026`. Si el snapshot de agosto la trae: borrarla o
   instalar limpio con `eventos:instalar` (Kamilo).
2. **El nivel.** Nivel 0 (una maquina, `ROL=todo`) o Nivel 1 (roles separados, base y Redis administrados). Las mediciones del hito
   (M2.10.1, M4f.1, M3.5.2) se hacen sobre el nivel que se vaya a vender.
3. **Costo por hora** del nivel elegido (P.1: inventario de snapshots y bases), para saber cuanto cuesta cada hora de las sesiones.

Lo que se deja listo en local:

- [ ] `! doctl auth init` con el token nuevo (P.0; lo corre Kamilo).
- [ ] Repos en `main` y en verde: runner del MSI de C# y CI de la webapp. Los commits exactos que se suben, anotados.
- [ ] Los secretos a mano (paso 2 de la lista), en el gestor de claves, no en un archivo del repo: `APP_KEY` (la del snapshot),
      `APP_QR_SECRET`, `SOCKET_INTERNAL_SECRET`, `WEBAPP_INTERNAL_SECRET`, VAPID, Resend, R2, MySQL, Redis, `MAGIC_LINK_SECRET`,
      Sentry y las llaves reales de Turnstile.
- [ ] Las llaves de despliegue de los repos privados para el servidor (o `git archive` desde el PC, como dice `deploy.sh`).
- [ ] Repetir el ensayo si algo cambio desde el 2026-12-18: `scripts/ensayo-despliegue-msi.sh base php csharp web nginx probar cruce`
      en el MSI (unos 20 minutos) y `python3 scripts/ensayo-trabajos.py` (el ZIP maestro y un recap de verdad). Al terminar,
      `apagar` (o `borrar`).

## Sesion 1: prender, desplegar y medir

Objetivo: el sistema de hoy (C# atiende toda la API) en el servidor, verificado, con las mediciones del hito y las alertas puestas.
Termina con el servidor en marcha una semana (la regla de "quitar PHP una semana despues del cruce en produccion").

**1. Prender** (P.2): las maquinas desde los snapshots de agosto, con el codigo de hoy. `TRUSTED_PROXIES` revisado SIEMPRE.

**2. Desplegar**, en el orden de la lista (detalle y comandos en cada paso):

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | Parche PHP2Shell y la imagen del worker de PHP | `php -v` 8.3.36 o mas |
| 2 | Secretos en el `.env` real, con `SESSION_SECURE_COOKIE=true` | `security:check` (paso 5) |
| 3 | `outbox_emails` sin mandar en 0, si la tabla existe; respaldo de la base | el conteo y el archivo del respaldo |
| 4 | 28 migraciones de Laravel y las dos siembras de plantillas | `migrate:status --pending` vacio |
| 5 | Sesiones web vaciadas, `security:check` en verde, el super_admin entra con el 2FA | sin "critical" |
| 6 | Caches de Laravel y Filament, `npm ci && npm run build` | `public/build/manifest.json` |
| 7 | .NET 10.0.15 o mas, Api publicada, su servicio y sus variables | `curl 127.0.0.1:8080/api/v1/health` todo ok |
| 8 | Worker liviano y pesado (dos servicios), Chromium para el pesado | "Worker en modo liviano" y "pesado" en el registro |
| 9 | Webapp con pnpm 10, `CI=true`, sus variables | `app.<dominio>` abre |
| 10 | Totems actualizados (kiosko `8c0fb21`) | un lote sin conexion sin "hora dudosa" |
| 11 | PHP, Api y Workers del mismo corte; Horizon prendido; colas de PHP vacias | 17 recurrentes en Hangfire |
| 12 | Nginx: `nginx-api.conf`, el mapa (245 rutas) y la location de las paginas | ver la lista de prueba de abajo |
| 14 | Migracion `database/migrations/cruce` (llaves de webhooks a SHA-256), en el mismo despliegue | un partner de prueba entra |

**3. Probar** (lo mismo que paso en el ensayo, ahora con el dominio real):

- [ ] `https://api.<dominio>/api/v1/version` y `/health` con `X-Backend: dotnet`.
- [ ] `https://api.<dominio>/data-center` da 302 al Data Center del panel; `/mission-control/index.html` sale de PHP.
- [ ] `socket.<dominio>/internal/data/invalidate`: 401 sin el secreto, 200 con el.
- [ ] El hub: la webapp conecta (WebSocket 101) y un origen ajeno da 403.
- [ ] Entrar a la webapp con el enlace de acceso (llega por Resend: lo que el ensayo no pudo probar).
- [ ] El panel: entrar con el 2FA, pedir el ZIP maestro del Data Center y regenerar el recap de alguien que llegue al minimo; ver
      el ZIP y el PNG en R2 (en el ensayo: 44 archivos y un PNG de 866 KB).
- [ ] Una subida real a R2, el ZIP de documentos en R2 y el push silencioso contra Expo real (paso 13).
- [ ] Cloudflare: la IP real del asistente llega (un 429 por IP no le cae a todos).

**4. Medir** (todo en esta sesion, con el sistema ya desplegado):

- [ ] M1.2.5: la zona horaria del MySQL de produccion.
- [ ] P.3: punto de partida con `tests/load/entrar-por-la-puerta.js`.
- [ ] M2.10.1 y M4f.1: la medicion de los hitos 1 y 3 con los k6 de agosto (M4f.1 incluye las 29 escrituras de 4b,
      `e5-e6-fotos-y-control.js` a R2, la ola de login y `e1-puertas-abiertas.js`).
- [ ] M1.5.6 y P.4: lo de bajar pedidos por pantalla (B3.1, B3.2, B3.7 a B3.9) con 300 personas.
- [ ] M3.5.2: 1.000 en una sala con el chat de SignalR (`e4-chat-magistral.js` adaptado), antes de cualquier evento.
- [ ] Las rutas cruzadas detras del Nginx real, anotadas con `anotar-medicion.sh` (paso 13).

**5. Dejar puesto** (para la semana de espera):

- [ ] M2.9.3 y B4.1: alertas externas a health, app y socket (BetterStack o UptimeRobot) y Sentry con sus etiquetas.
- [ ] B4.2: respaldo cifrado a R2 por cron, con una restauracion probada.
- [ ] B1.3: `security:check` contra el `.env` real, en verde.

**6. Antes de cerrar la sesion:** anotar en el roadmap las cifras y los commits desplegados; decidir si el servidor queda
prendido la semana (es la red para devolver una ruta a PHP con `descruzar.sh`) o se apaga con snapshot y se vuelve a prender
en la sesion 2.

## Entre las dos sesiones (en local)

- Quitar PHP de cada modulo (M4a.6, M4b.9, M4c.10, M4d.12, M4e.9), con el runner del MSI en verde.
- La fase 5 que es local: M5.1.1 (C# toma el esquema), M5.1.3, M5.3.1 y M5.3.2.
- Volver a correr el ensayo con el codigo sin PHP: es lo que se sube en la sesion 2.

## Sesion 2: apagar PHP (una semana despues, como minimo)

Objetivo: el sistema final sin PHP ni Node, medido y con el catalogo de niveles actualizado.

1. Revisar la semana: Sentry, las alertas, `panel-rutas.sh` (errores por ruta). Si alguna ruta se devolvio a PHP, esta sesion
   no apaga PHP.
2. Desplegar el codigo sin PHP (lo que quedo de la fase 4 y la 5 local).
3. M5.2.1: quitar el reparto por ruta, todo a C# salvo Next; `X-Backend` se queda.
4. M5.2.2: apagar PHP-FPM, Horizon (antes, sus colas en 0), el cron del scheduler y Telescope; borrar el worker Docker de PHP.
5. M5.1.2 y M5.1.5: borrar las tablas que solo usaba Laravel y `events.silent_disco_enabled`, con respaldo antes.
6. M5.2.3 y M5.2.4: Terraform y pipeline sin el rol PHP; respaldo, alertas y torre apuntando solo a C#.
7. M5.2.5: la bateria completa de `tests/load` y el catalogo de niveles en `STACK-PRODUCCION.md`.
8. Snapshot nuevo y apagar (o dejar prendido si hay cliente).

## Lo que aprendimos del ensayo (2026-12-18)

- `deploy.sh` no instalaba .NET ni creaba los servicios de C# (paso 7 de la lista; la plantilla de los servicios esta en el script
  del ensayo).
- `deploy.sh` instalaba pnpm sin version (hoy trae la 12, que no instala la webapp) y Node 20; quedo pnpm 10 y Node 22, como la CI.
- El backend compila con npm, no con pnpm.
- Por ssh, pnpm necesita `CI=true` para instalar sobre un `node_modules` viejo.
- `security:check` bloquea sin `SESSION_SECURE_COOKIE=true` y con la siembra demo en la base.
- El paso 3 (outbox) no aplica desde la base de agosto: la tabla nace en octubre.
- Las migraciones desde agosto son 28 y corren en unos 2 segundos.
- La linea "Worker en modo" solo sale con el nivel de registro por defecto.
- Horizon tiene que seguir prendido mientras viva Filament.
