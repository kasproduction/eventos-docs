# Guion de servidor: medir en el combo y el mes en un droplet

> Escrito el 2026-12-18 despues de ensayar el despliegue en el MSI (`eventos-api-dotnet/scripts/ensayo-despliegue-msi.sh`); rehecho
> el 2026-12-19 con los dos montajes. Decisiones de Kamilo: todo lo de servidor junto, sin dejar maquinas prendidas de mas (2026-12-16);
> el servidor se instala **limpio**, sin el snapshot de agosto (2026-12-18); **dos montajes** (2026-12-19): el combo para medir, dos o
> tres dias, y un droplet chico el resto del mes. Este guion no repite la lista de despliegue: la ordena en el tiempo y dice que se
> prueba, que se mide y cuando se apaga. El detalle de cada paso esta en `docs/NEXT-SESSION.md`, "DESPLIEGUE PENDIENTE". Nunca valores
> de secretos aqui.
>
> Secciones: antes de prender, montaje A (medicion en el combo), montaje B (el droplet del mes), Humo, Simulacro de evento, entre la
> instalacion y apagar PHP, apagar PHP, lo que dejo el ensayo.

## Antes de prender (en local y en el MSI, sin costo)

Decisiones:

- [x] Los dos montajes (decisiones.md 2026-12-19). Region de los dos: **nyc1** (STACK-PRODUCCION §1; DigitalOcean no tiene Sao Paulo).
- [ ] El dominio y quien es el superadmin (`eventos:instalar` pide organizacion, nombre y correo).

Verificar en el panel de DigitalOcean (la pagina de precios no lo dice; anotar aqui lo que diga el panel):

- [ ] El precio del **nodo standby** de MySQL y de Valkey. Estimado: un segundo nodo al mismo precio.
- [ ] Si un droplet **apagado** se sigue cobrando. Estimado: si; solo deja de cobrar al destruirlo.
- [ ] El tope de droplets de la cuenta: el montaje A pide 8 droplets y 2 bases a la vez.
- [ ] El costo con lo verificado. Precios de la pagina (2026-12-19): se cobra por segundo con minimo de 60 s y tope mensual.
      Montaje A ~0,56 USD por hora (~13,5 por dia, ~41 los tres dias); droplet del mes `s-2vcpu-4gb` 24 USD al mes; subido a
      `s-4vcpu-8gb` 0,07143 USD por hora.

Ensayo de los roles con C# en el MSI (lo que el montaje A estrena; el ensayo del 2026-12-18 fue todo en una maquina):

- [x] `deploy.sh` por rol con C#: **api** (nginx, la Api de C# y PHP-FPM mientras viva Filament), **web** (Next) y **sockets** (la Api de
      C# como hub de tiempo real, el Worker liviano, el Worker pesado con Chromium, Horizon y el scheduler de PHP).
- [x] Cada rol en su maquina, con MySQL y Redis aparte (como los administrados) y un nginx de balanceador delante (`lb-nginx.conf`).
- [x] Lo que se ve por el balanceador y una caida a proposito de un nodo de cada rol (2026-12-19, abajo). El Humo completo con
      aparatos queda para el montaje A: en el ensayo no hay dominio real ni correo.
- [x] Lo que fallo se corrigio en `deploy.sh` y se anota abajo en "Lo que dejo el ensayo de roles".

Lo que se deja listo:

- [ ] `! doctl auth init` con el token nuevo (P.0; lo corre Kamilo).
- [ ] Repos en `main` y en verde: runner del MSI de C#, CI y revision de la Ayuda de la webapp. Los commits que se suben, anotados.
- [ ] Los secretos, todos nuevos (paso 2 de la lista), en el gestor de claves: `APP_KEY`, `APP_QR_SECRET`, `SOCKET_INTERNAL_SECRET`,
      `WEBAPP_INTERNAL_SECRET`, un par VAPID nuevo, Resend, R2, MySQL, Redis, `MAGIC_LINK_SECRET`, Sentry y las llaves reales de
      Turnstile.
- [ ] Las llaves de despliegue de los repos privados (o `git archive` desde el PC, como dice `deploy.sh`).
- [ ] Una cuenta de correo de prueba que reciba (para el Humo) y los aparatos del Simulacro cargados.
- [ ] Los k6 de las mediciones al dia con C# y SignalR (`e4-chat-magistral.js` adaptado) y probados contra el MSI, para no
      arreglar el arnes con el combo cobrando.
- [ ] El ensayo de una maquina otra vez si algo cambio desde el 2026-12-18: `scripts/ensayo-despliegue-msi.sh php limpia csharp
      web nginx probar` y `python3 scripts/ensayo-trabajos.py`. Al terminar, `apagar` (o `borrar`).

## Montaje A: medicion en el combo (dos o tres dias, despues se destruye)

Para que: las cifras para cotizar salen del montaje que se vende (STACK-PRODUCCION §0: un droplet solo es demo y no se cotiza). Es el
Nivel 1 medido el 2026-08-17 y 18, pasado a C#: Node no va; PHP-FPM sigue en los nodos api mientras viva Filament.

| Pieza | Que lleva | Tamaño | Cuantas | USD por hora |
|---|---|---|---|---|
| api | nginx, la Api de C# (toda `/api/v1`), PHP-FPM (Filament y lo que queda de PHP) | `s-4vcpu-8gb` | 2 | 0,14286 |
| web | Next con pm2 | `s-2vcpu-4gb` | 2 | 0,07142 |
| sockets | la Api de C# como hub, Worker liviano y pesado (Chromium), Horizon y scheduler | `s-2vcpu-4gb` | 2 | 0,07142 |
| MySQL | administrado con standby | 1 vCPU / 2 GB | 1 cluster | ~0,091 |
| Valkey | administrado HA con TLS | 1 vCPU / 2 GB | 1 | ~0,089 |
| balanceador | nginx con `lb-nginx.conf` (para vender va Cloudflare LB, con el primer cliente) | `s-2vcpu-2gb` | 1 | 0,02679 |
| carga | k6, misma region, nunca en una maquina medida | `s-4vcpu-8gb` | 1 | 0,07143 |

**El hub vive dentro de la Api:** cada despliegue de la Api corta las conexiones de tiempo real. Para medir no estorba; **se separa de
la Api antes del primer evento real** (ARQUITECTURA, tiempo real).

**Dia 1, instalar y probar:**

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | Las bases administradas y los 8 droplets en la VPC de nyc1; 443 abierto solo al balanceador y la VPC | `doctl` los lista |
| 2 | `deploy.sh` con su `ROL` en cada nodo (lo ensayado en el MSI); secretos nuevos en cada `.env` | `php -v`, `nginx -t` |
| 3 | 184 migraciones, la de `cruce` y `eventos:instalar` (una sola vez, desde un nodo api) | 1 usuario, 0 eventos, 38 plantillas |
| 4 | `security:check` sin criticos; el superadmin activa su 2FA en el panel | entra al panel |
| 5 | La Api en los cuatro nodos que la llevan, los Workers en los dos de sockets | health ok; "Worker en modo" liviano y pesado |
| 6 | La webapp en los dos nodos web, el balanceador y el mapa de 245 rutas | el Humo |
| 7 | **Humo** (abajo), los 10 minutos completos. Si un punto falla, no se sigue | |
| 8 | **Simulacro de evento** (abajo), con los cinco roles y sus aparatos. Tambien es la prueba de Cloudflare, R2, Resend, Turnstile real y Sentry | |

**Dia 2 (y 3 si hace falta), medir.** Las mediciones necesitan un evento: el del Simulacro sirve.

- [ ] P.3: punto de partida con `tests/load/entrar-por-la-puerta.js`.
- [ ] M2.10.1 y M4f.1: la medicion de los hitos 1 y 3 con los k6 de agosto (M4f.1 incluye las 29 escrituras de 4b,
      `e5-e6-fotos-y-control.js` a R2, la ola de login y `e1-puertas-abiertas.js`).
- [ ] M1.5.6 y P.4: lo de bajar pedidos por pantalla (B3.1, B3.2, B3.7 a B3.9) con 300 personas.
- [ ] M3.5.2: 1.000 en una sala con el chat de SignalR (`e4-chat-magistral.js` adaptado), antes de cualquier evento.
- [ ] B5.4: las caidas con carga, apagando un nodo de cada rol; la de api con los nodos de 4 vCPU (en agosto con 2 vCPU no aguanto).
- [ ] M1.2.5: la zona horaria del MySQL administrado.
- [ ] Las rutas cruzadas detras del Nginx real, anotadas con `anotar-medicion.sh` (paso 13 de la lista).

**Al cerrar:** las cifras a STACK-PRODUCCION (el Nivel 1 con C#) y al roadmap; snapshot de un nodo de cada rol si sirve para volver
(~0,06 USD por GB al mes) y **destruir todo**, bases incluidas. Ver en el panel que no quede nada cobrando.

## Montaje B: el droplet del mes (sin las mediciones de los hitos)

Para que: la prueba cerrada de Google Play (la app apuntando al dominio), la revision de Google y apagar PHP. No se vende ni se cotiza.

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | El droplet **nace chico** (`s-2vcpu-4gb`) con `deploy.sh` (`ROL=todo`), instalacion limpia como en el montaje A | el Humo |
| 2 | Alertas externas a health, app y socket (M2.9.3, B4.1) y Sentry con sus etiquetas | la alerta llega al apagar el health |
| 3 | El respaldo cifrado a R2 por cron, con una restauracion probada (B4.2) | la restauracion |
| 4 | `security:check` contra el `.env` real (B1.3) | verde |

**La medicion corta, para comparar con el informe del 2026-08-01** (`docs/infra/INFORME-STRESS-2026-08-01.md`, un droplet de 4 vCPU /
8 GB con todo adentro y la maquina de carga aparte):

- [ ] Subir el droplet a `s-4vcpu-8gb` **solo CPU y RAM** (sin `--resize-disk`; DigitalOcean no achica el disco: si el droplet naciera
      grande, no se podria bajar). Prender la maquina de carga en nyc1.
- [ ] Los mismos escalones del informe: HTTP con 20, 50 a 100, 250 y 500 usuarios (mediana, p95, caudal, errores, CPU libre) y
      conexiones de tiempo real con 200, 1.000 y 2.500 (logradas, tiempo de conexion, ida y vuelta del chat).
- [ ] La tabla de agosto al lado de la de hoy, en el informe nuevo. Es la cifra de PHP contra C# en la misma maquina, no la de cotizar.
- [ ] Destruir la maquina de carga y bajar el droplet a `s-2vcpu-4gb`; el Humo otra vez. Un par de horas en total.

**El resto del mes:** la prueba cerrada de Google Play y la revision; apagar PHP una semana despues como minimo (abajo). **Al cerrar el
mes:** snapshot del droplet y destruirlo. La app no se publica en tiendas sin cliente (la prueba cerrada no es publicar).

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

## Entre la instalacion y apagar PHP (en local)

- Quitar PHP de cada modulo (M4a.6, M4b.9, M4c.10, M4d.12, M4e.9), con el runner del MSI en verde.
- La fase 5 que es local: M5.1.1 (C# toma el esquema), M5.1.3, M5.3.1 y M5.3.2.
- Volver a correr el ensayo con el codigo sin PHP, y el Humo en el MSI: es lo que se sube al apagar PHP.

## Apagar PHP, en el droplet del mes (una semana despues, como minimo)

Objetivo: el sistema final sin PHP ni Node en el droplet del montaje B.

1. Revisar la semana: Sentry, las alertas, `panel-rutas.sh` (errores por ruta). Si alguna ruta se devolvio a PHP, esta sesion
   no apaga PHP.
2. Desplegar el codigo sin PHP (lo que quedo de la fase 4 y la 5 local). El Humo.
3. M5.2.1: quitar el reparto por ruta, todo a C# salvo Next; `X-Backend` se queda.
4. M5.2.2: apagar PHP-FPM, Horizon (antes, sus colas en 0), el cron del scheduler y Telescope; borrar el worker Docker de PHP.
5. M5.1.2 y M5.1.5: borrar las tablas que solo usaba Laravel y `events.silent_disco_enabled`, con respaldo antes.
6. M5.2.3 y M5.2.4: Terraform y pipeline sin el rol PHP; respaldo, alertas y torre apuntando solo a C#.
7. El Humo y el Simulacro otra vez, sin PHP.
8. M5.2.5 (la bateria completa de `tests/load` y el catalogo de niveles sin PHP) no va aqui: el montaje B no mide. Queda para el
   siguiente montaje del combo (con el primer cliente).
9. Al cerrar el mes: snapshot y destruir (o dejar prendido si hay cliente).

## Lo que dejo el ensayo (2026-12-18)

- `deploy.sh` no instalaba .NET ni creaba los servicios de C# (paso 7 de la lista; la plantilla esta en el script del ensayo).
- `deploy.sh` instalaba pnpm sin version (hoy trae la 12, que no instala la webapp) y Node 20; quedo pnpm 10 y Node 22, como la CI.
- El backend compila con npm, no con pnpm. Por ssh, pnpm necesita `CI=true` para instalar sobre un `node_modules` viejo.
- `security:check` bloquea sin `SESSION_SECURE_COOKIE=true` y con la siembra demo; la instalacion limpia sale sin criticos.
- Camino limpio (fase `limpia`): 184 migraciones, la de `cruce` y `eventos:instalar` dejan 1 usuario, 0 eventos y 38 plantillas; el
  superadmin activa el 2FA en el panel nuevo en el primer ingreso.
- La linea "Worker en modo" solo sale con el nivel de registro por defecto. Horizon sigue prendido mientras viva Filament.

## Lo que dejo el ensayo de roles (2026-12-19)

`eventos-api-dotnet/scripts/ensayo-roles-msi.sh`: contenedores de Ubuntu 24.04 con systemd, uno por maquina, con `deploy.sh` tal cual; MySQL
8.4 con TLS obligatorio, Valkey 8 con TLS y clave, SeaweedFS (S3) en lugar de R2 y nginx de balanceador. Seis nodos (2 api, 2 web, 2
sockets). Para repetirlo: `scripts/ensayo-roles-msi.sh preparar datos nodos deploy codigo lb probar` (unos 25 minutos; con dos por rol,
`NODOS="api-1 api-2 web-1 web-2 sockets-1 sockets-2"` y `caida`). Quedo apagado; `borrar` lo quita todo.

- `deploy.sh` no instalaba C# en ningun rol (BUG-645): ahora la Api en api y sockets, los dos Workers en sockets, `/etc/eventos/csharp.env`.
- El backend pide PHP 8.4.1 o mas y Ubuntu 24.04 trae 8.3.6 (BUG-646): `deploy.sh` instala 8.4 del PPA de ondrej.
- `fs.file-max` se bajaba (fuera); `libatomic1` hace falta para el Chromium del Worker pesado; nginx 1.24 de Ubuntu no conoce `http2 on;`
  (en el balanceador va `listen 443 ssl http2`).
- C# contra MySQL con TLS: `SslMode=VerifyCA;SslCa=/etc/ssl/eventos/do-ca.crt` (no estaba escrito en ningun lado). `VerifyFull` fallo con
  un certificado que si nombra al host: revisarlo con la CA real de DigitalOcean.
- Con varias maquinas R2 es obligatorio: sin R2 un exporte queda en el disco de un nodo y el enlace lo sirve otro.
- `pm2 startup` es necesario para que la webapp vuelva sola al reiniciar el nodo (esta en las instrucciones de `deploy.sh`).
- Resultado: por el balanceador la API es C#, `/admin/login` es PHP, el hub acepta el WebSocket (101), `/internal` pide el secreto (401 sin
  el, 200 con el); Api sana en los cuatro nodos que la llevan, los dos Workers y Horizon activos en sockets, cero errores de C#. Apagando de
  golpe api-1, web-1 y sockets-1 (uno a la vez) todo siguio respondiendo; los tres volvieron solos al prenderlos.
- Sin probar aqui (va al montaje A): el Humo con aparatos, el correo, Cloudflare, R2 real, un exporte de punta a punta con el Worker pesado
  y el recap con Chromium.
