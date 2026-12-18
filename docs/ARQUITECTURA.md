# Arquitectura de EventOS: PHP y C# conviviendo

> **v7, 2026-12-18** (retro de la fase 4; v1 del 2026-10-25, M1.5.9 del roadmap de la migracion). Estado actual de la convivencia mientras C# reemplaza a
> PHP ruta por ruta. Se actualiza en la retro de cada fase (regla 25); la version final (M5.3.2) es este mismo archivo,
> ya sin PHP ni Node. Lo que se genera desde el codigo no se copia aca (regla 28): quien atiende cada ruta esta en
> [`contratos/rutas-duenos.md`](contratos/rutas-duenos.md), las claves de Redis en
> [`contratos/claves-redis.md`](contratos/claves-redis.md) y las variables en
> [`contratos/variables.md`](contratos/variables.md).

## Como llega un pedido

```
                 Internet
                    │
              ┌─────┴─────┐
              │ Cloudflare │   (en produccion; IP real por cloudflare-realip.conf)
              └─────┬─────┘
                    │
        ┌───────────┴────────────────────────────────────────────┐
        │  Nginx: la unica puerta (80/443)                        │
        │                                                         │
        │  /api/*  ── mapa $dueno_api por metodo y ruta exacta ──┐ │
        │     php    ─► PHP-FPM (Laravel)                        │ │
        │     dotnet ─► C# en 127.0.0.1:8080 (@dotnet)           │ │
        │  /api/admin/v1/* ─► C# siempre                          │
        │  paginas de una lista cerrada (/r/, /join/, /monitor/…)  │
        │     GET cruzado ─► C#; lo demas ─► PHP                  │
        │  webapp  ─► Next (pm2)                                  │
        │  socket. ─► C# 127.0.0.1:8080: /tiempo-real e /internal │
        └───────────────────┬─────────────────────────────────────┘
                            │
        MySQL (una sola base) · Redis (bases 0, 1, 2) · Cloudflare R2
```

- **Nginx decide por metodo y ruta exacta**, no por prefijo (decision 2026-10-25: Nginx, no YARP). El mapa lo
  generan `eventos-api-dotnet/scripts/cruzar.sh` y `descruzar.sh` desde `proxy/rutas-csharp.tsv`; nadie lo edita a
  mano. Una ruta GET de C# tambien atiende HEAD, como en Laravel.
- **Cada respuesta dice quien contesto:** `X-Backend: php` o `X-Backend: dotnet`. El log de Nginx (`eventos_rutas`)
  guarda eso por pedido y `scripts/panel-rutas.sh` arma el panel por ruta y por backend (p95, errores, req/s).
- **C# no se ve desde afuera:** escucha solo en `127.0.0.1:8080`, igual que PHP-FPM detras de su socket.
- **Hoy en produccion todo sigue en PHP:** el `include /etc/nginx/eventos/*.conf` de `infra/deploy.sh` esta dormido
  hasta desplegar C#. **En local, desde la fase 4, ninguna ruta de `/api/v1` la atiende PHP:** la tabla tiene 245 (todas las
  de la API publica mas 9 paginas fuera de `/api/`), probadas de ida y vuelta con el Nginx local y medidas en el MSI.
- **Paginas fuera de `/api/` (M4e.8b):** `cruzar.sh` acepta el GET de una lista cerrada (`PAGINAS` de `scripts/rutas-lib.sh`:
  `/r/`, `/dc-embed/`, `/password/reset/`, `/join/`, `/join-team/`, `/auth/verify-email/`, `/monitor/`, `/display/session/` y
  `/data-center`), con su propia location en `proxy/nginx-api.conf`. El POST de una pagina cruzada y los estaticos
  (`/mission-control/*`, `/js/realtime/*`) siguen saliendo de PHP (`public/`). La pantalla vieja `/data-center` redirige al
  Data Center del panel.

## Lo que comparten

| Pieza | Como se comparte | Regla |
|---|---|---|
| **MySQL** | Una sola base. El esquema lo manda Laravel (migraciones de PHP); C# lo lee con EF Core (`scaffold.ps1`) | Nada de migraciones de EF antes de la fase 5. Fechas en hora de Bogota |
| **Redis base 2** (sin prefijo) | PHP y C# (el hub) leen y escriben lo mismo en JSON, con las claves que eran de Node: fichas del socket (`socketauth:*`), chat, presencia, asistencia por sesion | Mismas claves y misma vida; lo que PHP sigue leyendo va con cruzada en los dos sentidos |
| **Redis base 0 y 1** (prefijo de Laravel) | Solo PHP. C# puede borrar claves por nombre, nunca leerlas (van serializadas en PHP) | Ver `claves-redis.md` |
| **Redis `dotnet:`** | Solo C#: limites de pedidos, cache por evento y su version | PHP no las lee |
| **Canal `eventos:invalidate`** | PHP publica `{eventId, entity, op}` en cada cambio; C# sube la version de su cache | Un aviso perdido lo cubre la vida del valor |
| **Tokens de Sanctum** | `personal_access_tokens`: desde la fase 4 los emite C# (entrada, enlace de acceso, registro, `refresh`) con el mismo formato `id\|secreto`, 7 dias y la ficha `socketauth:t:*`; PHP los sigue aceptando | Se quedan en la fase 5 (M5.1.3): son el contrato de los clientes |
| **`APP_KEY`** | Las tres columnas cifradas (2FA, SMTP por organizacion, sesiones del staff) las leen y escriben los dos; tambien firma los enlaces de correo y el codigo del recap | `Contracts/Cifrado/CifradoDeLaravel`; se queda al apagar PHP (M5.1.4, opcion A): no se re-cifra |

## Lo que sigue en un solo lado

- **Colas y tareas programadas:** el Worker de C# (Hangfire) hace todo lo que salio de PHP: desde la fase 2 el aviso de cambio
  de horario, vencer baneos, push programadas y correo directo; desde la fase 4 el correo con sus dos colas (`mail-priority` y
  `mail`, MailKit, SMTP por organizacion), push de Expo con recibos y Web Push, recordatorios, salidas automaticas de las salas,
  canjes vencidos, limpiezas y webhooks. Un **Worker pesado** aparte (M4e.3, reemplaza `docker/Dockerfile.worker`) atiende las
  colas `exports`, `documents` y `pdf`: los 44 exportes y el ZIP maestro del Data Center, las programadas y la imagen del recap
  con Playwright. Medido con carga (M4e.8c): exportando no le quita a la API (+2 ms de p95). Horizon queda solo para lo que
  todavia dispara PHP. PHP, Api y los dos Workers del mismo corte van juntos al servidor (lista de despliegue).
- **Tiempo real (fase 3):** el hub de SignalR vive dentro de la Api de C# (`/tiempo-real`, solo WebSockets y sin negociacion,
  backplane de Redis con el prefijo `eventos-hub`). Node esta descartado: no corre en ningun lado (decisiones.md 2026-11-23).
  PHP y los avisos de C# le hablan por las mismas rutas `/internal/*` que tenia Node (`FachadaInterna`, con el secreto), por
  `socket.<dominio>`, que el Nginx manda a la Api solo con `/tiempo-real` e `/internal/`. La webapp, la app, el kiosko y las 5
  paginas sueltas usan `@microsoft/signalr` detras de la misma interfaz `Realtime`. Los cambios de configuracion entre copias
  van por el canal `hub:config`; la asistencia por sesion la pasa a la base el Worker (Hangfire, cada minuto). El hub se separa
  de la Api antes del primer evento real con la fase 3 encendida (cada despliegue de la Api corta las conexiones).
- **Panel del staff:** el panel de EventOS (Next + la API del admin en C#) hace todo lo del hito 1. Filament queda de solo
  lectura en las 35 pantallas cubiertas, con el aviso que lleva al panel (M2.7.1 y M2.7.4); se borra entero en la fase 5.
  El Data Center vive en el panel desde M4e.10 (`/admin/data-center/{evento}`): la pantalla de PHP tal cual, con un puente
  de la webapp que pone el token del staff de la cookie y llama a las rutas de C# (el token nunca llega al navegador).
- **Paginas que eran de PHP (M4e.7):** los enlaces de correo (`/password/reset`, `/join`, `/auth/verify-email`), `/join-team`,
  `/dc-embed`, `/r/{code}`, Mission Control (`/monitor`) y el display los sirve C# (`src/Api/Paginas`), con el HTML de PHP tal
  cual y el token del operador emitido en C#.

## Como se protege cada evento en C#

Filtro por evento de raiz (regla 26): toda ruta del evento termina en `.DelEvento()`; sin evento fijado, las 86 tablas
del evento no devuelven nada; guardar algo de otro evento responde 404. Cruzar eventos a proposito solo con
`CruzandoEventos(CruceDeEventos.X)`, una lista cerrada. Detalle en `BUENAS-PRACTICAS-MIGRACION.md`, regla 26.

## La API del admin nuevo (M2.1.4)

El admin nuevo (Next en `eventos-web` bajo `/admin`) habla con una API propia de C#. No espeja a PHP: es contrato nuevo.

- **Donde vive:** todo bajo `/api/admin/v1`. Nginx manda el prefijo entero a C# (`proxy/nginx-api.conf`), sin la tabla
  de rutas cruzadas. Las 37 rutas viejas de `/api/v1/admin` (Mission Control, encuestas y juegos en vivo) son de C# desde la
  fase 4 con su forma de PHP, salvo 8 sin consumidor que no se portaron y salen de PHP en M4d.12.
- **El evento va en la ruta:** `/api/admin/v1/events/{eventId}/...` con `.DelEvento()`, como toda ruta del evento. Lo que
  cruza eventos a proposito tiene su motivo con nombre en `CruceDeEventos`: `GET /api/admin/v1/events` (super_admin,
  `SuperAdmin`) y `GET /api/admin/v1/organizations/{organizationId}/events` (`AdminDeOrganizacion`).
- **Misma forma que la API publica:** `snake_case`, errores 422 de Laravel, paginacion de Laravel. Una accion con
  efectos es un `POST` propio (`/announcements/{id}/publish`): un solo camino por accion.
- **Limite propio:** `admin`, 1.200 por minuto por persona del staff (2.400 en local, `Puerta:AdminPorMinuto`), aparte
  del de asistentes (`api`, 300). En agosto (E8) un organizador activo se pasaba del limite por persona.
- **Contrato generado:** documento OpenAPI aparte (`/openapi/admin.json`, copiado en `eventos-api-dotnet/openapi/admin.json`).
  `ApiDelAdminTest` revisa que cada documento lleve solo sus rutas, que toda ruta del admin tenga resumen y descripcion
  y que el archivo este al dia. De ese archivo salen los tipos de Next: `pnpm tipos:admin` en `eventos-web` escribe
  `src/lib/admin/api-tipos.ts`, que se commitea (Next compila sin el servidor de C#; `--revisar` falla si quedo viejo).

## El admin nuevo en Next (M2.2.7)

- `/admin` en `eventos-web`, sin idioma en la URL (textos en `messages/es.json`). El proxy de Next deja pasar `/admin` sin
  el middleware de idiomas y le pasa la ruta al layout (`x-admin-ruta`) para volver despues del login.
- Todo lo que habla con C# corre en el servidor de Next (Server Components y Server Actions, `src/lib/admin/servidor.ts`),
  con `ADMIN_API_URL` (por defecto `http://localhost:5230/api/admin/v1`). El token del staff vive en la cookie
  `eventos_admin` y el equipo de confianza en `eventos_admin_equipo`: `HttpOnly`, `Secure`, `SameSite=Lax`, solo `/admin`
  (regla 30). El navegador nunca ve el token.
- Next reenvia a C# la IP y el navegador de quien usa el admin. **En el despliegue**, C# tiene que tener la IP interna del
  servidor de Next en `App:TrustedProxies`; si no, el limite del login (5 por minuto por red) seria de todo el staff junto.
- `Secure` siempre: el login funciona por `https` y por `http://localhost`, no por `http` a una IP (Tailscale en
  desarrollo).
- Pruebas de punta a punta: `pnpm e2e:admin` (`playwright.admin.config.ts`) levanta el C# en modo contratos con reloj real
  sobre `eventos_cruzadas_pruebas` y Next en el puerto 3200.

## La torre de control y la Ayuda (fase 2)

- **Torre de control (M2.9.1 y M2.9.2):** pantalla completa solo del super_admin (`/admin/torre`) que lee
  `GET /api/admin/v1/torre`. C# (la Api y, como `sockets`, el hub) y Next reportan cada uno su vigilante por Redis (la base del socket); C# lee el registro
  de Nginx, el pool de FPM y las colas de Horizon y Hangfire. Umbrales en un archivo (`Torre/umbrales.json`); formato en
  `contratos/torre.md`. Las alertas hacia afuera (M2.9.3) llegan con el servidor.
- **Ayuda del panel (M2.8.4):** viaja con la webapp, sin API: los capitulos en `src/lib/admin/ayuda/capitulos/`, las capturas en
  `public/admin/ayuda` y sus cajas en `capturas.json`. `pnpm ayuda:capturar` las saca del panel real (C# en modo contratos);
  `pnpm ayuda:revisar` compara la huella de cada pantalla (texto en `e2e-ayuda/huellas`) y dice que linea cambio. Cada pantalla
  con capitulo lleva "¿Primera vez aquí? Ver cómo funciona" bajo el subtitulo (`comoFunciona.ts`).

## Redis en el equipo de desarrollo (Windows)

El servidor usa Redis 7; Laragon trae Redis 5.0.14 (sin `KEEPTTL` y otras de la 6 y la 7). Decision Kamilo 2026-10-25:
en Windows, Redis 7 por apt dentro de WSL2 (ni Docker Desktop ni el Redis del MSI por Tailscale), escuchando en
localhost:6379 como el de Laragon, asi PHP, C# y las pruebas no cambian de configuracion.

1. Instalado: `wsl --install -d Ubuntu-24.04 --no-launch` y `wsl -d Ubuntu-24.04 -u root -- apt-get install redis-server`
   (7.0.15, `bind 127.0.0.1 -::1`, servicio de systemd `redis-server` habilitado).
2. Hecho 2026-10-26 (pide administrador): apagado el servicio de Windows `Redis` de Laragon, que ocupaba el 6379, en
   una PowerShell de administrador: `Stop-Service Redis; Set-Service Redis -StartupType Disabled`. Si Laragon vuelve
   a arrancar su Redis (su boton), regresa el 5.
   Ojo: WSL publica el puerto en Windows cuando Redis arranca. Si en ese momento el `127.0.0.1:6379` esta ocupado,
   queda publicado solo en IPv6 (`::1`) y desde `127.0.0.1` "rechaza la conexion". Arreglo: `wsl --shutdown` y volver
   a encender (`Start-ScheduledTask "EventOS Redis 7 (WSL)"`).
3. Hecho 2026-10-25: Ubuntu se apaga cuando no hay ninguna terminal abierta, y con el Redis. Lo deja encendido al
   iniciar sesion una tarea programada del usuario (no pide administrador):
   `Register-ScheduledTask -TaskName "EventOS Redis 7 (WSL)" -Action (New-ScheduledTaskAction -Execute conhost.exe -Argument "--headless wsl.exe -d Ubuntu-24.04 -u root --exec sleep infinity") -Trigger (New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME) -Settings (New-ScheduledTaskSettingsSet -ExecutionTimeLimit 0)`.
   Quitarla: `Unregister-ScheduledTask "EventOS Redis 7 (WSL)"`. Sin la tarea, basta abrir `wsl -d Ubuntu-24.04` antes de trabajar.
4. Comprobado 2026-10-26 desde Windows: `C:/laragon/bin/redis/redis-x64-5.0.14.1/redis-cli.exe INFO server` dice `redis_version:7.0.15`.

## Como se cruza una ruta (criterio de la regla 20)

1. Su snapshot pasa contra C# (`scripts/contratos-contra-csharp.sh`) y su OpenAPI coincide con el de PHP
   (`OpenApiContraPhpTest`).
2. Orden explicito en sus listas; si escribe, prueba cruzada (escribe C#, lee PHP) y prueba de cruce entre eventos.
3. Medicion PHP contra C# anotada (M1.5.5) y la ruta probada detras del Nginx real del MSI (regla 29).
4. `scripts/cruzar.sh "METODO /ruta" --docs ... --nginx`: si escribe, antes respalda la base; si algo sale mal,
   `scripts/descruzar.sh` la devuelve a PHP en el acto.

## Como se mide una ruta (M1.5.5, metodo de la fase 4)

`scripts/medir-cruce.sh "METODO /ruta"` en el MSI: rafaga y carga sostenida contra PHP y contra C# con la misma base, p95, CPU por
pedido y errores; `anotar-medicion.sh` lo lleva a `rutas-csharp.tsv` y a `rutas-duenos.md`. Desde BUG-604 la linea trae los errores
y con mas de 1 % dice "MEDICION NO VALIDA" (antes media rechazos 429 sin avisar). Lo que depende de la maquina (el `.env`, la hora)
solo se da por verde en el MSI (BUG-607).

## El runner de verificacion del MSI

`eventos-api-dotnet/.github/workflows/verificar.yml` corre `scripts/verificar.sh` en el MSI (runner propio) en cada push.

- C#: `actions/checkout` del commit que disparo la corrida. Un `gh run rerun` vuelve a usar ese mismo commit, no el ultimo.
- Backend: **no va amarrado a un commit.** Cada corrida borra la copia anterior y clona la cabeza de `main` de
  `eventos-backend` (`git clone --depth 1`). Una corrida de C# se verifica contra el backend que exista en ese momento:
  si se relanza una corrida vieja, usa el backend de hoy, y un cambio en el backend sin push no lo ve. Para reproducir
  una corrida pasada hay que mirar que commit del backend estaba en `main` a esa hora (comprobado 2026-11-01).

Desde la fase 2 hay **dos runners** en el MSI: `msi` (eventos-api-dotnet, `verificar.sh`) y `msi-web` (eventos-web, en
`~/actions-runner-web`: la e2e de la webapp y la revision de la Ayuda). Se turnan con el candado `/tmp/eventos-msi.lock`
(comparten puertos, la base de referencia y la memoria). La e2e de la webapp y la revision de la Ayuda corren contra
`next build` y `next start` (`E2E_NEXT=start`, BUG-545), no contra `next dev`. Las fuentes van en el repo (`next/font/local`,
BUG-555): compilar no sale a Google.

## Historial

| Version | Fecha | Que cambio |
|---|---|---|
| v7 | 2026-12-18 | Retro de la fase 4: ninguna ruta de `/api/v1` en PHP (en local); paginas fuera de `/api/` por lista cerrada; C# emite los tokens; Worker pesado para exportes y recaps; Data Center y paginas del operador en C#; como se mide |
| v6 | 2026-11-23 | Retro de la fase 3: el hub de SignalR dentro de la Api reemplaza a Node (descartado); `socket.<dominio>` va a la Api; los cinco clientes sobre SignalR; la torre recibe los sockets del vigilante de la Api |
| v5 | 2026-11-22 | Retro de la fase 2: el panel reemplaza a Filament (solo lectura), Worker de C#, torre de control, Ayuda, dos runners en el MSI y e2e contra `next build` |
| v4 | 2026-10-26 | El admin nuevo en Next: rutas, cookies, llamadas a C# y lo que pide el despliegue |
| v3 | 2026-10-25 | Redis 7 en el equipo de desarrollo por WSL2 |
| v2 | 2026-10-25 | La API del admin nuevo (M2.1.4): prefijo propio, evento en la ruta, limite propio, OpenAPI y tipos generados |
| v1 | 2026-10-25 | Primera version, al cerrar el bloque 1.5: proxy en Nginx, primeras rutas de C# en la tabla, nada cruzado en produccion |
