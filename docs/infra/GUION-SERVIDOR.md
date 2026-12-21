# Guion de servidor: medir en el combo y el mes en un droplet

> Escrito el 2026-12-18 despues de ensayar el despliegue en el MSI (`eventos-api-dotnet/scripts/ensayo-despliegue-msi.sh`); rehecho
> el 2026-12-19 con los dos montajes. Decisiones de Kamilo: todo lo de servidor junto, sin dejar maquinas prendidas de mas (2026-12-16);
> el servidor se instala **limpio**, sin el snapshot de agosto (2026-12-18); **dos montajes** (2026-12-19): el combo para medir, dos o
> tres dias, y un droplet chico el resto del mes; **C# solo antes del servidor** (2026-12-20): PHP no llega al servidor, el servidor ve
> solo C# desde el primer dia y no hay semana de espera ni sesion para apagar PHP. Este guion no repite la lista de despliegue: la ordena en el tiempo y dice que se
> prueba, que se mide y cuando se apaga. El detalle de cada paso esta en `docs/NEXT-SESSION.md`, "DESPLIEGUE PENDIENTE". Nunca valores
> de secretos aqui.
>
> Secciones: antes de prender, montaje A (medicion en el combo), montaje B (el droplet del mes), Humo, Simulacro de evento, lo que
> dejaron los ensayos.

## Antes de prender (en local y en el MSI, sin costo)

Decisiones:

- [x] Los dos montajes (decisiones.md 2026-12-19). Region de los dos: **nyc1** (STACK-PRODUCCION §1; DigitalOcean no tiene Sao Paulo).
**Lo de Kamilo** (revisado 2026-12-20 contra lo que quedo de agosto; los dos montajes y la prueba cerrada de Google Play van con
`killjoy.pro`: es para pruebas, el dominio del producto se decide con el primer cliente, PENDIENTES §1, sueltos de infraestructura). Cada casilla dice el dato que
hace falta. Ningun valor secreto pasa por el chat: las comprobaciones leen el secreto de un archivo y solo imprimen si esta vivo.

Se reusa (listo; comprobar el dia del montaje que sigue vivo):

- [x] **El dominio `killjoy.pro` en Cloudflare.** Visto el 2026-12-20: sus servidores de nombres son de Cloudflare (`cora` y `odin`).
      `api.`, `app.` y `socket.` **ya existen** y apuntan a los droplets de agosto, que ya no son nuestros: el token de Cloudflare los
      **cambia** (no los crea) a la IP del balanceador nuevo. Comprobar: `nslookup -type=NS killjoy.pro 1.1.1.1`.
- [x] **Resend con el dominio verificado.** Visto el 2026-12-20: el registro DKIM (`resend._domainkey`) y el MX de `send.killjoy.pro`
      siguen publicados. La llave de API: **comprobada el 2026-12-20** (en `.eventos-cloudflare.env` como `RESEND`; `killjoy.pro` dice `verified`). Es de acceso
      completo (ve tambien el dominio de Masterlub): para un servidor que dure mas que un dia, una nueva de solo envio. Antes: si no, una nueva en
      Resend, API Keys (1 minuto, "Sending access" solo para `killjoy.pro`). Comprobar sin mostrarla, con la llave en un archivo de una linea:
      `curl -s -H "Authorization: Bearer $(cat ~/resend.key)" https://api.resend.com/domains | grep -o '"name":"killjoy.pro","status":"[a-z]*"'`
      (debe decir `verified`).
- [x] **R2 con su bucket y `cdn.killjoy.pro`.** Visto el 2026-12-20: `cdn.killjoy.pro` contesta por Cloudflare. Faltan las llaves de
      acceso (no estan en el PC ni en el MSI): **las del gestor si estan**; si no, R2, Manage API Tokens, una nueva "Object Read & Write"
      solo para ese bucket. Comprobar sin mostrarlas (con `R2_ID`, `R2_SECRETO` y `R2_CUENTA` leidos de un archivo):
      `AWS_ACCESS_KEY_ID=$R2_ID AWS_SECRET_ACCESS_KEY=$R2_SECRETO aws s3 ls s3://<bucket> --endpoint-url https://$R2_CUENTA.r2.cloudflarestorage.com --region auto | head -1`
      (lista algo o nada; un error `InvalidAccessKeyId` o `AccessDenied` = llave muerta).
- [x] **Sentry con sus proyectos** (el de C# aparte, decisiones.md 2026-10-25). Los DSN no son secretos: se copian del proyecto
      (Settings, Client Keys). Comprobar: en Client Keys la llave dice **Enabled**; despues de prender, `eventos security-check` ya no
      avisa de Sentry y un error a proposito aparece en el proyecto.
- [?] **El certificado de origen de Cloudflare de agosto** (`*.killjoy.pro`, 15 años): no esta en el PC ni en el MSI. **Si esta en el
      gestor** (`origin.pem` y `origin.key`), se reusa. Comprobar: `openssl x509 -in origin.pem -noout -subject -enddate` (dice
      `*.killjoy.pro` y una fecha de 2041) y que la llave sea la del certificado:
      `[ "$(openssl x509 -in origin.pem -noout -pubkey | sha256sum)" = "$(openssl pkey -in origin.key -pubout | sha256sum)" ] && echo pareja`.
      Si no esta: SSL/TLS, Origin Server, Create Certificate (`*.killjoy.pro` y `killjoy.pro`, 15 años), y se guardan los dos archivos.
- [x] **Los secretos internos**: nuevos, generados el 2026-12-20 (abajo, "Lo que se deja listo").

Falta crear o renovar (solo Kamilo):

- [x] **El token temporal de DigitalOcean** (2026-12-20: en `doctl`, contexto `default`, leido de `.eventos-cloudflare.env`; `doctl account
      get` activo; el contexto muerto `web-evento` borrado). Lo que se pidio: API, Tokens, uno nuevo de lectura y escritura que **venza el dia despues del montaje**;
      Kamilo lo pega en `! doctl auth init`, nunca en el chat. Comprobar: `doctl account get` responde. **Viejos para borrar:** los dos
      contextos de `doctl` de este PC (`default` y `web-evento`) tienen tokens que DigitalOcean ya rechaza (401, visto el 2026-12-20):
      `doctl auth remove --context web-evento`; y en el panel (API, Tokens) borrar los tokens de agosto que sigan listados.
- [x] **El token temporal de Cloudflare** (creado el 2026-12-20: `montaje-eventos-dns`, vence el 27 de diciembre; comprobado `active`, ve la
      zona y los registros `api.`, `app.` y `socket.`; en `C:\Users\Kasproduction\.eventos-cloudflare.env`, fuera de los repos). Lo que se pidio: My Profile, API Tokens, Custom token, con **Zone, DNS, Edit** y **Zone, Zone, Read**,
      Zone Resources solo `killjoy.pro`, que venza el dia despues del montaje (y si se puede, filtrado a la IP del PC). Va en
      `$HOME\.eventos-cloudflare.env` como `CLOUDFLARE_API_TOKEN=...`. Comprobar sin mostrarlo:
      `curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" https://api.cloudflare.com/client/v4/user/tokens/verify | grep -o '"status":"[a-z]*"'`
      (debe decir `active`). **Viejos para borrar:** en la misma pantalla, cualquier token de agosto que siga listado y nadie use.
      Con el token solo de DNS, el modo **Full (strict)** y el certificado de origen (si hay que hacer uno) son a mano en el panel.
- [ ] **Las llaves reales de Turnstile:** Turnstile, Add widget, para `app.killjoy.pro` (hoy van las de prueba, que aprueban a
      cualquiera). Dos valores: la del sitio (no es secreta) y la secreta.
- [ ] **El superadmin:** el nombre de la organizacion, el nombre de la persona y un correo que reciba (los avisos de seguridad del
      staff). Ese mismo correo va en el `mailto:` de VAPID; Kamilo lo da al prender.
- [x] **El tope de droplets: 25** (2026-12-20, `doctl account get`; el montaje A pide 8 y hay 2 de otro proyecto encendidos, `eer-*`).
      Los precios del standby se ven al crear las bases. Lo que se pidio: con el token nuevo los saco yo (`doctl account get` da el tope; los precios,
      del formulario o de la pagina). El montaje A pide 8 droplets (la maquina de carga incluida) y 2 bases a la vez.
- [ ] **Una cuenta de correo de prueba que reciba** (para el Humo) y los aparatos del Simulacro cargados.

- [ ] El costo con lo verificado. Precios de la pagina (2026-12-19): se cobra por segundo con minimo de 60 s y tope mensual.
      Montaje A ~0,56 USD por hora, un solo dia de unas 10 a 12 horas (~6 a 7 USD; decisiones.md 2026-12-20); droplet del mes `s-2vcpu-4gb` 24 USD al mes; subido a
      `s-4vcpu-8gb` 0,07143 USD por hora.

Ensayo de los roles con C# en el MSI (lo que el montaje A estrena; el ensayo del 2026-12-18 fue todo en una maquina):

- [x] `deploy.sh` por rol, **solo C#** (2026-12-20): **api** (nginx y la Api de C#), **web** (Next) y **sockets** (la Api de C# como hub
      de tiempo real, el Worker liviano y el Worker pesado con Chromium).
- [x] Cada rol en su maquina, con MySQL y Redis aparte (como los administrados) y un nginx de balanceador delante (`lb-nginx.conf`).
- [x] Lo que se ve por el balanceador y una caida a proposito de un nodo de cada rol (2026-12-19, abajo). El Humo completo con
      aparatos queda para el montaje A: en el ensayo no hay dominio real ni correo.
- [x] Lo que fallo se corrigio en `deploy.sh` y se anota abajo en "Lo que dejo el ensayo de roles".
- [x] **Sin PHP** (2026-12-20): `eventos migrar`, `instalar` y `security-check` desde un nodo api; cero pedidos contestados por PHP en
      el log de Nginx; caidas verdes (abajo).

Lo que se deja listo:

- [ ] Repos en `main` y en verde: runner del MSI de C#, CI y revision de la Ayuda de la webapp. Los commits que se suben, anotados.
- [x] **Los secretos internos, nuevos** (paso 2 de la lista), generados el 2026-12-20 en
      `C:\Users\Kasproduction\.eventos-montaje-secretos.env` (solo el usuario de Kamilo; pasarlos al gestor y borrar el archivo):
      `App__Key`, `App__QrSecret`, los dos secretos internos, el par VAPID nuevo y `MAGIC_LINK_SECRET`. Los de servicios de afuera
      estan arriba, en "Lo de Kamilo"; las claves de MySQL y Valkey las da DigitalOcean al crear las bases.
- [ ] **Las llaves de despliegue** (Kamilo 2026-12-20): una llave de **solo lectura por repositorio**, creada para el montaje y
      **borrada al destruirlo**; nunca el token personal de Kamilo en un servidor. Van dos repos: `eventos-api-dotnet` (nodos api y
      sockets: se clona y se publica en el nodo, por eso `deploy.sh` instala ahi `dotnet-sdk-10.0`) y `eventos-web` (nodos web).
      `eventos-backend` no va (sin PHP). Los comandos, abajo en "Llaves de despliegue".
- [x] Los scripts de carga al dia con SignalR (`hub.cjs`, M3.5.3) y ensayados en seco contra el C# del MSI (2026-12-19,
      `scripts/ensayo-carga-seco-msi.sh`): socket-load, e1, e4, el canario, evento-en-vivo, auth-security y e5 de punta a punta.
- [x] **La siembra de carga sin PHP** (2026-12-20): `eventos-api-dotnet/scripts/sembrar-carga.sh <slug> <personas> <tokens.json>`, solo
      bash y el cliente de MySQL con TLS (`--ssl-mode=VERIFY_CA`, la CA de DigitalOcean en `MYSQL_SSL_CA`); hace lo de
      `LoadTestAttendeeSeeder` y deja el `tokens.json` de k6 con tokens al azar (los de `medir-cruce.sh` son fijos, adivinables con
      dominio real). Ya no hace falta PHP ni el backend en la maquina de carga. Se corre desde la **maquina de carga** (nunca un nodo
      medido) despues de crear y publicar el evento del Simulacro **en el panel** (asi nace con sus modulos). Ensayado en el MSI desde
      afuera de los contenedores contra el MySQL con TLS obligatorio del ensayo de roles: 5.000 personas y tokens en menos de 1 s;
      `auth/me` por el balanceador 200 con el primero y el ultimo, 401 con uno inventado; otra corrida no duplica a nadie y deja sin
      valor los tokens viejos; controles: con otra CA, sin TLS y con un slug que no existe, no siembra. Al terminar el dia, borrar:
      `DELETE FROM personal_access_tokens WHERE name LIKE 'carga-%'` y `DELETE FROM users WHERE email LIKE '%@loadtest.local'`.
- [ ] **`ban-security-check.js`:** no usa un token de admin: prueba que un asistente **ya baneado** no pueda escribir en el chat. Lo
      prepara alguien del staff: banear a una de las personas sinteticas desde el panel (Asistentes, Bloqueos), y correr el script con
      su `TOKEN` (de `tokens.json`) y su `ATTENDEE_ID`. Sale verde con `CHAT_BANNED`.
- [x] **El ensayo de roles otra vez con el `deploy.sh` del SDK** (2026-12-20): verde (salida 0), SDK 10.0.116 y ASP.NET 10.0.16 en los seis
      nodos, sin PHP, caidas verdes. Si algo vuelve a cambiar: `NODOS="api-1 api-2 web-1 web-2 sockets-1 sockets-2" scripts/ensayo-roles-msi.sh
      preparar datos nodos deploy codigo lb probar caida` (unos 30 minutos). Al terminar, `apagar` (o `borrar`). El de una maquina
      (`ensayo-despliegue-msi.sh`) era con PHP y ya no aplica.

## Llaves de despliegue (una por repo, de solo lectura, se borran al destruir)

Desde el PC de Kamilo, con el `gh` que ya tiene sesion ahi (esa sesion nunca sale del PC). `FECHA` es el dia del montaje; en el montaje
B la llave vive el mes que vive el droplet y se borra con el.

```bash
FECHA=AAAAMMDD
# 1. Una llave nueva por repo (sin frase: el nodo la usa solo; vive en el nodo solo lo que vive el nodo)
ssh-keygen -t ed25519 -N "" -C "montaje-$FECHA-api" -f ~/.ssh/montaje-$FECHA-api
ssh-keygen -t ed25519 -N "" -C "montaje-$FECHA-web" -f ~/.ssh/montaje-$FECHA-web

# 2. Subirlas como llaves de despliegue. gh las crea de SOLO LECTURA (no pasar --allow-write)
gh repo deploy-key add ~/.ssh/montaje-$FECHA-api.pub -R kasproduction/eventos-api-dotnet -t "montaje-$FECHA"
gh repo deploy-key add ~/.ssh/montaje-$FECHA-web.pub -R kasproduction/eventos-web -t "montaje-$FECHA"
gh repo deploy-key list -R kasproduction/eventos-api-dotnet      # debe decir read-only
gh repo deploy-key list -R kasproduction/eventos-web

# 3. A cada nodo SOLO la llave de su rol: api y sockets la de api; web la de web
for IP in <ip-api-1> <ip-api-2> <ip-sockets-1> <ip-sockets-2>; do
  scp ~/.ssh/montaje-$FECHA-api root@$IP:/root/.ssh/github-repo
done
for IP in <ip-web-1> <ip-web-2>; do
  scp ~/.ssh/montaje-$FECHA-web root@$IP:/root/.ssh/github-repo
done

# 4. En cada nodo: el alias de ssh y la huella de GitHub (comparar la que imprime con la de
#    https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints antes de seguir)
chmod 600 /root/.ssh/github-repo
cat >> /root/.ssh/config <<'EOF'
Host github-repo
  HostName github.com
  User git
  IdentityFile /root/.ssh/github-repo
  IdentitiesOnly yes
EOF
ssh-keyscan -t ed25519 github.com > /tmp/gh.pub && ssh-keygen -lf /tmp/gh.pub && cat /tmp/gh.pub >> /root/.ssh/known_hosts

# 5. Clonar (api y sockets / web) y seguir con lo que dice el final de deploy.sh
git clone --depth 1 git@github-repo:kasproduction/eventos-api-dotnet.git /opt/eventos-api-dotnet
git clone --depth 1 git@github-repo:kasproduction/eventos-web.git /var/www/web
# Una actualizacion despues: cd <carpeta> && git pull --ff-only, y otra vez el publish o el build.

# 6. Al destruir (el mismo dia, antes de cerrar la sesion): borrar las llaves de GitHub y del PC
for R in eventos-api-dotnet eventos-web; do
  for ID in $(gh repo deploy-key list -R kasproduction/$R --json id,title -q ".[] | select(.title == \"montaje-$FECHA\") | .id"); do
    gh repo deploy-key delete "$ID" -R kasproduction/$R
  done
  gh repo deploy-key list -R kasproduction/$R       # ya no aparece montaje-$FECHA
done
rm -f ~/.ssh/montaje-$FECHA-api ~/.ssh/montaje-$FECHA-api.pub ~/.ssh/montaje-$FECHA-web ~/.ssh/montaje-$FECHA-web.pub
```

Una llave de despliegue de GitHub sirve para un solo repo (GitHub no deja poner la misma en dos), por eso son dos. Si el kiosko se
sirve desde el servidor algun dia, una tercera igual.

## Montaje A: medicion en el combo (un solo dia, despues se destruye)

> **Hecho el 2026-12-20 (sesion 87), de 7:30 p. m. a 10:40 p. m., destruido al final.** Cifras en `STACK-PRODUCCION.md` §3.5; registros en `mediciones/montaje-a-2026-12-20/`; lo corregido a mano, en BUG-652 a BUG-661 y en PENDIENTES §1. Faltaron e3, e7, stress-full y ban-security (M5.2.5).

Para que: las cifras para cotizar salen del montaje que se vende (STACK-PRODUCCION §0: un droplet solo es demo y no se cotiza). Es el
Nivel 1 medido el 2026-08-17 y 18, pasado a C#: ni Node ni PHP. Es tambien la medicion unica del sistema final (M2.10.1, M3.5.2,
M4f.1 y M5.2.5, decisiones.md 2026-12-20).

| Pieza | Que lleva | Tamaño | Cuantas | USD por hora |
|---|---|---|---|---|
| api | nginx y la Api de C# (la API, el panel, las paginas y sus estaticos) | `s-4vcpu-8gb` | 2 | 0,14286 |
| web | Next con pm2 | `s-2vcpu-4gb` | 2 | 0,07142 |
| sockets | la Api de C# como hub, Worker liviano y pesado (Chromium) | `s-2vcpu-4gb` | 2 | 0,07142 |
| MySQL | administrado con standby | 1 vCPU / 2 GB | 1 cluster | ~0,091 |
| Valkey | administrado HA con TLS | 1 vCPU / 2 GB | 1 | ~0,089 |
| balanceador | nginx con `lb-nginx.conf` (para vender va Cloudflare LB, con el primer cliente) | `s-2vcpu-2gb` | 1 | 0,02679 |
| carga | k6, misma region, nunca en una maquina medida | `s-4vcpu-8gb` | 1 | 0,07143 |

**El hub vive dentro de la Api:** cada despliegue de la Api corta las conexiones de tiempo real. Para medir no estorba; **se separa de
la Api antes del primer evento real** (ARQUITECTURA, tiempo real).

**Un solo dia** (Kamilo 2026-12-20): se prende en la manana y se destruye en la noche; no queda prendido de noche. El combo completo, con
standby y dos nodos por rol. Si algo se alarga, se destruye igual y se vuelve a montar otro dia (`deploy.sh`: menos de una hora).

**Primero, instalar y probar** (unas 2 a 3 horas con el Humo y el Simulacro):

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | Las bases administradas y los 8 droplets en la VPC de nyc1; 443 abierto solo al balanceador y la VPC | `doctl` los lista |
| 2 | `deploy.sh` con su `ROL` en cada nodo (lo ensayado en el MSI); el codigo y `/etc/eventos/csharp.env` con los secretos nuevos | `dotnet --list-runtimes`, `nginx -t` |
| 3 | `eventos migrar` y `eventos instalar` (una sola vez, desde un nodo api) | 106 tablas; 1 usuario, 0 eventos, 38 plantillas |
| 4 | `eventos security-check` sin criticos; el superadmin activa su 2FA en el panel | entra al panel |
| 5 | La Api en los cuatro nodos que la llevan, los Workers en los dos de sockets | health ok; "Worker en modo" liviano y pesado |
| 6 | La webapp en los dos nodos web, `nginx-api.conf` (solo C#) en los api y el balanceador | el Humo |
| 7 | **Humo** (abajo), los 10 minutos completos. Si un punto falla, no se sigue | |
| 8 | **Simulacro de evento** (abajo), con los cinco roles y sus aparatos. Tambien es la prueba de Cloudflare, R2, Resend, Turnstile real y Sentry | |

**La carga va directo al balanceador, sin Cloudflare** (Kamilo 2026-12-20). El Humo y el Simulacro van por Cloudflare, el camino real.
La maquina de carga no: son miles de pedidos desde una sola IP, Cloudflare los puede tomar como ataque y ademas cambiaria las cifras.

| Que | Como queda |
|---|---|
| A que direccion pegan los scripts | A los nombres de siempre (`https://api.killjoy.pro/api/v1`, `https://socket.killjoy.pro`, `https://app.killjoy.pro`), pero en la maquina de carga `/etc/hosts` los manda a la **IP privada del balanceador** en la VPC: `<ip-privada-lb> api.killjoy.pro app.killjoy.pro socket.killjoy.pro`. Asi el nombre, el SNI y el certificado son los mismos que por Cloudflare y el balanceador no cambia. `tokens.json` sale de `sembrar-carga.sh` con `LOAD_BASE_URL=https://api.killjoy.pro/api/v1` y `LOAD_SOCKET_URL=https://socket.killjoy.pro`; `hub.cjs` y `ban-security-check.js` usan esos mismos nombres. |
| Con que certificado | El balanceador sirve el **certificado de origen** (`origin.pem`, `*.killjoy.pro`), firmado por la CA de origen de Cloudflare, que no esta en el almacen publico. En la maquina de carga se instala esa CA (la RSA y la ECC de developers.cloudflare.com/ssl/origin-configuration/origin-ca, comparadas con la pagina) en `/usr/local/share/ca-certificates/` y `update-ca-certificates`: k6 la toma del sistema; Node necesita `NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/cloudflare-origin.crt` (las dos en un archivo). **Nunca** `insecureSkipTLSVerify` ni `-k`. |
| Quien la deja entrar | El cortafuegos del balanceador abre 443 solo a los rangos de Cloudflare y a la VPC (la maquina de carga entra por la VPC); los nodos, solo a la VPC. |
| Como se comprueba antes de medir | En la maquina de carga, `eventos-api-dotnet/scripts/carga-sin-cloudflare.sh killjoy.pro`: para `api.`, `app.` y `socket.` revisa que resuelvan a una IP privada, que el certificado se verifique y que la respuesta **no traiga `cf-ray`** ni `server: cloudflare`. Si falla, no se mide. Control: desde el PC (por Cloudflare) `curl -sI https://api.killjoy.pro/api/v1/version` si trae `cf-ray`. Probado el 2026-12-20: verde desde un contenedor en la red del ensayo de roles con la CA instalada; rojo sin la CA, con una IP publica y con una respuesta de Cloudflare (`cf-ray`). |

**Despues, el mismo dia, medir** (unas 4 a 6 horas). Las mediciones necesitan un evento: el del Simulacro sirve.

- [ ] P.3: punto de partida con `tests/load/entrar-por-la-puerta.js`.
- [ ] M2.10.1 y M4f.1: la medicion de los hitos 1 y 3 con los k6 de agosto (M4f.1 incluye las 29 escrituras de 4b,
      `e5-e6-fotos-y-control.js` a R2, la ola de login y `e1-puertas-abiertas.js`).
- [ ] M1.5.6 y P.4: lo de bajar pedidos por pantalla (B3.1, B3.2, B3.7 a B3.9) con 300 personas.
- [ ] M3.5.2: 1.000 en una sala con el chat de SignalR (`e4-chat-magistral.js` adaptado), antes de cualquier evento.
- [ ] B5.4: las caidas con carga, apagando un nodo de cada rol; la de api con los nodos de 4 vCPU (en agosto con 2 vCPU no aguanto).
      `e7-se-cae-algo.js` pide la caida a mano: cuando imprime ">>> AHORA: matar el proceso del socket en el servidor", apagar
      (`systemctl stop eventos-api` o `poweroff`) un nodo de sockets; detecta la caida y mide `ESPERA` segundos de recuperacion.
- [ ] E3 (`e3-agenda-storm.js`): la tormenta de la agenda pide un cambio a mano. Cuando imprime ">>> AHORA: cambiar una sesion de la
      agenda en el admin", cambiar la hora de una sesion del evento en el panel (Agenda); espera el aviso `data:invalidate` 2 minutos.
- [ ] M5.2.5: la bateria completa de `tests/load` contra el sistema final y el catalogo de niveles en `STACK-PRODUCCION.md`.
- [ ] `ban-security-check.js` con el asistente baneado (arriba, "Antes de prender").
- [ ] M1.2.5: la zona horaria del MySQL administrado.
- [ ] Las rutas detras del Nginx real, anotadas con `anotar-medicion.sh` (paso 12 de la lista).

**Al cerrar:** las cifras a STACK-PRODUCCION (el Nivel 1 con C#) y al roadmap; snapshot de un nodo de cada rol si sirve para volver
(~0,06 USD por GB al mes) y **destruir todo**, bases incluidas. Ver en el panel que no quede nada cobrando.

## Montaje B: el droplet del mes (sin las mediciones de los hitos)

Para que: la prueba cerrada de Google Play (la app apuntando al dominio) y la revision de Google. No se vende ni se cotiza. Solo C#,
como el montaje A (`deploy.sh` con `ROL=todo`).

| Paso | Que | Como se sabe que quedo |
|---|---|---|
| 1 | El droplet **nace chico** (`s-2vcpu-4gb`) con `deploy.sh` (`ROL=todo`), instalacion limpia como en el montaje A | el Humo |
| 2 | Alertas externas a health, app y socket (M2.9.3, B4.1) y Sentry con sus etiquetas | la alerta llega al apagar el health |
| 3 | El respaldo cifrado a R2 por cron, con una restauracion probada (B4.2) | la restauracion |
| 4 | `eventos security-check` contra `csharp.env` real (B1.3) | sin criticos |

**La medicion corta, para comparar con el informe del 2026-08-01** (`docs/infra/INFORME-STRESS-2026-08-01.md`, un droplet de 4 vCPU /
8 GB con todo adentro y la maquina de carga aparte):

- [ ] Subir el droplet a `s-4vcpu-8gb` **solo CPU y RAM** (sin `--resize-disk`; DigitalOcean no achica el disco: si el droplet naciera
      grande, no se podria bajar). Prender la maquina de carga en nyc1.
- [ ] Los mismos escalones del informe: HTTP con 20, 50 a 100, 250 y 500 usuarios (mediana, p95, caudal, errores, CPU libre) y
      conexiones de tiempo real con 200, 1.000 y 2.500 (logradas, tiempo de conexion, ida y vuelta del chat).
- [ ] La tabla de agosto al lado de la de hoy, en el informe nuevo. Es la cifra de PHP contra C# en la misma maquina, no la de cotizar.
- [ ] Destruir la maquina de carga y bajar el droplet a `s-2vcpu-4gb`; el Humo otra vez. Un par de horas en total.

**El resto del mes:** la prueba cerrada de Google Play y la revision. **Al cerrar el mes:** snapshot del droplet y destruirlo. La app no se publica en tiendas sin cliente (la prueba cerrada no es publicar).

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

## PHP no llega al servidor (decisiones.md 2026-12-20)

Lo que eran las secciones "Entre la instalacion y apagar PHP" y "Apagar PHP" se hace en local antes de prender (roadmap M5.0): la
migracion base y `eventos instalar` en C# (M5.0.1), `security-check` y el rescate del 2FA (M5.0.2), los estaticos y las rutas web (M5.0.3),
`deploy.sh` y Nginx sin PHP (M5.0.4) y las pruebas y la torre (M5.0.5). PHP queda en local y en el MSI solo como herramienta de pruebas;
`eventos-backend` se archiva (nunca se borra) cuando las pruebas ya no lo necesiten.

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
- El backend pide PHP 8.4.1 o mas y Ubuntu 24.04 trae 8.3.6 (BUG-646): `deploy.sh` instalaba 8.4 del PPA de ondrej (ya no aplica: sin PHP desde el 2026-12-20).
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

## Lo que dejo el ensayo de roles sin PHP (2026-12-20)

`NODOS="api-1 api-2 web-1 web-2 sockets-1 sockets-2" scripts/ensayo-roles-msi.sh preparar datos nodos deploy codigo lb probar caida`,
con el C# de M5.0.1 a M5.0.4: verde (salida 0).

- `deploy.sh` sin PHP en los seis nodos; ningun nodo tiene `php`. `eventos migrar` (la migracion base), `eventos instalar` y
  `eventos security-check` (sin criticos: los avisos de Sentry, del dominio de prueba y del 2FA pendiente) desde api-1.
- Por el balanceador: la API es C#, `/admin/login` ya no existe (404 de C#), `/` va a la webapp, los estaticos salen de Nginx, el hub
  acepta el WebSocket y `/internal` pide el secreto. En `eventos-api.log` de los dos nodos api: solo `dotnet` y `nginx`, **ningun `php`**.
- Caidas: apagando de golpe api-1, web-1 y sockets-1 (uno a la vez) todo siguio respondiendo; los tres volvieron solos (la webapp con
  `pm2 startup`).
- Salio en el camino: `deploy.sh` cerraba mal su texto final (un `EOF` de mas); `csharp.env` no se puede leer con `. archivo` (la cadena
  de MySQL lleva `;`): por eso existe el comando `eventos` (systemd-run con el `EnvironmentFile`).
