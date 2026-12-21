#!/bin/bash
#
# EventOS — despliegue completo sobre Ubuntu 24.04 limpio
#
# Escrito el 2026-08-02 desde lo que REALMENTE se hizo en el primer montaje
# (que tomo ~3 horas descubriendo). Con esto son ~15 minutos.
#
# Uso:
#   scp deploy.sh root@IP:/root/
#   ssh root@IP "DOMINIO=midominio.com bash /root/deploy.sh"              # ROL=todo (Nivel 0, demo)
#   ssh root@IP "DOMINIO=midominio.com ROL=api bash /root/deploy.sh"      # Nivel 1, un rol por maquina
#   ssh root@IP "DOMINIO=midominio.com ROL=web bash /root/deploy.sh"
#   ssh root@IP "DOMINIO=midominio.com ROL=sockets bash /root/deploy.sh"
#   ssh root@IP "DOMINIO=midominio.com ROL=lb bash /root/deploy.sh"       # el balanceador (BUG-658); pide /root/lb-nginx.conf
#
# Variables (todas opcionales salvo DOMINIO):
#   DOMINIO           midominio.com          (obligatorio)
#   ROL               todo | api | web | sockets   (por defecto: todo)
#   EMAIL_SSL         para Let's Encrypt (solo ROL=todo)
#
# ROLES (Nivel 1, `docs/infra/STACK-PRODUCCION.md` §3 — "nada corre en un
# solo lugar"). Con ROL != todo esta maquina NO lleva MySQL ni Redis: los datos
# viven en los servicios administrados de la VPC. Antes de correr el script,
# copiar a /root/:
#   origin.pem + origin.key   certificado de origen de Cloudflare (*.dominio, 15 anos).
#                             Reemplaza a certbot: con 2 nodos detras del balanceador
#                             el reto HTTP de Let's Encrypt cae en el nodo equivocado.
#   do-ca.crt                 CA de la base de datos administrada (SslCa de la cadena de MySQL de C#).
# El puerto 443 se abre SOLO a los rangos de Cloudflare y a la red privada:
# nadie le pega a un nodo directo, y nadie puede falsificar la IP del cliente.
#
# Sin PHP (decisiones.md 2026-12-20, C# solo antes del servidor): ni PHP-FPM, ni Horizon, ni el cron del scheduler, ni
# composer. El esquema lo crea `dotnet Api.dll migrar`; la instalacion, `instalar`; la revision, `security-check`.
#   todo     nginx + Next + la Api de C# + los dos Workers de C# + MySQL + Redis locales
#   api      nginx + la Api de C# (toda la API, el panel, las paginas y sus estaticos) — lo que se multiplica al crecer
#   web      nginx + Next (pm2), escucha 3000 en la red privada para la invalidacion del marco
#   sockets  nginx + la Api de C# como hub de tiempo real + el Worker liviano y el pesado de C# (decisiones 2026-12-19).
#            El hub vive dentro de la Api: cada despliegue de la Api corta las conexiones; se separa antes del primer
#            evento real (ARQUITECTURA, tiempo real). Node no va: Chromium lo trae Playwright.
#
# NO instala el codigo: los repos son privados. Al final imprime que falta.

set -euo pipefail

DOMINIO="${DOMINIO:?Falta DOMINIO=midominio.com}"
ROL="${ROL:-todo}"
EMAIL_SSL="${EMAIL_SSL:-admin@$DOMINIO}"
API="api.$DOMINIO"
APP="app.$DOMINIO"
SOCKET="socket.$DOMINIO"

case "$ROL" in todo|api|web|sockets|lb) ;; *) echo "ROL invalido: $ROL (todo|api|web|sockets|lb)"; exit 1;; esac
# `es api,sockets` → verdadero si ROL es uno de esos
es() { case ",$1," in *",$ROL,"*) return 0;; *) return 1;; esac; }

if [ "$ROL" != todo ]; then
  REQ="origin.pem origin.key do-ca.crt"; [ "$ROL" = lb ] && REQ="origin.pem origin.key lb-nginx.conf"
  for f in $REQ; do
    [ -f /root/$f ] || { echo "Falta /root/$f (ver cabecera del script)"; exit 1; }
  done
fi

echo "══ EventOS · despliegue en $DOMINIO · rol: $ROL ══"
echo

# ─────────────────────────────────────────────────────────────────────────
# 1. Sistema
# ─────────────────────────────────────────────────────────────────────────
echo "[1/7] Usuario, swap y cortafuegos..."
export DEBIAN_FRONTEND=noninteractive

id eventos >/dev/null 2>&1 || adduser --disabled-password --gecos "" eventos
usermod -aG sudo eventos
mkdir -p /home/eventos/.ssh
[ -f /root/.ssh/authorized_keys ] && cp /root/.ssh/authorized_keys /home/eventos/.ssh/
chown -R eventos:eventos /home/eventos/.ssh && chmod 700 /home/eventos/.ssh

# Swap: el build de Next.js pide mas RAM de la que parece
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile >/dev/null && swapon /swapfile
  grep -q swapfile /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

ufw allow OpenSSH >/dev/null
if [ "$ROL" = todo ]; then
  ufw allow 80/tcp >/dev/null; ufw allow 443/tcp >/dev/null
else
  # Nivel 1: 443 solo desde Cloudflare (el balanceador) y desde la VPC.
  CF_RANGES="$(curl -fsS https://www.cloudflare.com/ips-v4) $(curl -fsS https://www.cloudflare.com/ips-v6)"
  for r in $CF_RANGES; do ufw allow from "$r" to any port 443 proto tcp >/dev/null; done
  ufw allow from 10.0.0.0/8 to any port 443 proto tcp >/dev/null
  # El nodo web recibe la invalidacion del marco desde los nodos API por la red privada.
  es web && ufw allow from 10.0.0.0/8 to any port 3000 proto tcp >/dev/null
  # nginx registra la IP real del visitante, no la del borde de Cloudflare.
  # BUG-652 (montaje A): con el balanceador en medio el pedido llega desde la red privada; sin confiar en ella todos los visitantes
  # serian la IP del balanceador y los limites por IP serian de todos juntos.
  { for r in $CF_RANGES; do echo "set_real_ip_from $r;"; done; echo "set_real_ip_from 10.0.0.0/8;"; echo "real_ip_header CF-Connecting-IP;"; } > /root/cloudflare-realip.conf
fi
ufw --force enable >/dev/null

# ─────────────────────────────────────────────────────────────────────────
# 2. Paquetes
# ─────────────────────────────────────────────────────────────────────────
echo "[2/7] Paquetes del rol $ROL..."
apt-get update -qq
PAQ="nginx git unzip curl jq"
es todo    && PAQ="$PAQ mysql-server redis-server certbot python3-certbot-nginx"
# C#: el SDK de .NET 10 de noble-updates (trae el runtime de ASP.NET Core; paso 7 de la lista: 10.0.15 o mas). SDK y no solo el
# runtime: el codigo se clona con la llave de despliegue y se publica en el nodo (Kamilo 2026-12-20, GUION-SERVIDOR "Llaves de despliegue").
es todo,api,sockets && PAQ="$PAQ dotnet-sdk-10.0"
# libatomic1: la pide el Node que trae Playwright para instalar Chromium del Worker pesado (ensayo de roles 2026-12-19).
es todo,sockets && PAQ="$PAQ libatomic1"
apt-get install -y -qq $PAQ >/dev/null

# Node solo donde corre Next (web y todo). Node 22 y pnpm 10, como la CI de la webapp (ensayo 2026-12-18: pnpm sin version trae
# la 12, que se niega a instalar).
if es todo,web; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null 2>&1
  apt-get install -y -qq nodejs >/dev/null
  npm install -g pnpm@10 pm2 --silent >/dev/null 2>&1
fi

# ─────────────────────────────────────────────────────────────────────────
# 3. Base de datos y Redis
# ─────────────────────────────────────────────────────────────────────────
if [ "$ROL" = todo ]; then
echo "[3/7] MySQL y Redis con credenciales propias..."
DBPASS=$(openssl rand -base64 24 | tr -d '/+=' | head -c 30)
REDISPASS=$(openssl rand -base64 24 | tr -d '/+=' | head -c 30)

mysql -e "CREATE DATABASE IF NOT EXISTS eventos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -e "CREATE USER IF NOT EXISTS 'eventos_user'@'localhost' IDENTIFIED BY '${DBPASS}';"
# ALTER y no solo CREATE IF NOT EXISTS: si el usuario ya existia, CREATE lo
# ignora en silencio y el archivo de credenciales queda mintiendo.
mysql -e "ALTER USER 'eventos_user'@'localhost' IDENTIFIED BY '${DBPASS}';"
mysql -e "GRANT ALL PRIVILEGES ON eventos_db.* TO 'eventos_user'@'localhost'; FLUSH PRIVILEGES;"

sed -i '/^requirepass /d; /^# *requirepass /d' /etc/redis/redis.conf
echo "requirepass ${REDISPASS}" >> /etc/redis/redis.conf
grep -q '^maxclients' /etc/redis/redis.conf || echo 'maxclients 20000' >> /etc/redis/redis.conf
systemctl restart redis-server

printf 'MySQL  db=eventos_db  user=eventos_user  pass=%s\nRedis  pass=%s\n' "$DBPASS" "$REDISPASS" > /root/CREDENCIALES.txt
chmod 600 /root/CREDENCIALES.txt
else
echo "[3/7] Sin MySQL ni Redis locales (rol $ROL): datos en los servicios administrados de la VPC."
mkdir -p /etc/ssl/eventos
cp /root/do-ca.crt /etc/ssl/eventos/do-ca.crt && chmod 644 /etc/ssl/eventos/do-ca.crt
fi

# ─────────────────────────────────────────────────────────────────────────
# 4. Limites del sistema — sin esto se mide un techo falso
# ─────────────────────────────────────────────────────────────────────────
echo "[4/7] Limites del sistema..."
cat > /etc/sysctl.d/99-eventos.conf <<'EOF'
net.core.somaxconn = 65535
net.core.netdev_max_backlog = 65535
net.ipv4.tcp_max_syn_backlog = 65535
net.ipv4.ip_local_port_range = 10000 65535
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
EOF
# fs.file-max ya no se fija: en Ubuntu 24.04 viene en 9223372036854775807 y el 2097152 de antes lo BAJABA (ensayo de
# roles 2026-12-19). El tope que importa es el de cada proceso (nofile, abajo y en cada servicio).
# -e: sin parar por una clave que el sistema no tenga (en un contenedor no esta netdev_max_backlog; en un droplet si).
sysctl -e -p /etc/sysctl.d/99-eventos.conf >/dev/null
printf '* soft nofile 65535\n* hard nofile 65535\nroot soft nofile 65535\nroot hard nofile 65535\n' > /etc/security/limits.d/99-eventos.conf
for svc in nginx; do
  mkdir -p /etc/systemd/system/$svc.service.d
  printf '[Service]\nLimitNOFILE=65535\n' > /etc/systemd/system/$svc.service.d/limits.conf
done



es todo && printf '[mysqld]\nmax_connections = 500\n' > /etc/mysql/mysql.conf.d/99-eventos.cnf

# CRITICO: el default de Ubuntu (768) capa en ~1.536 WebSockets sin importar
# el hardware — cada uno con proxy consume DOS conexiones de nginx.
sed -i 's/worker_connections .*/worker_connections 16384;/' /etc/nginx/nginx.conf
grep -q 'worker_rlimit_nofile' /etc/nginx/nginx.conf || sed -i '/^worker_processes/a worker_rlimit_nofile 65535;' /etc/nginx/nginx.conf

systemctl daemon-reload

# ─────────────────────────────────────────────────────────────────────────
# 5. nginx
# ─────────────────────────────────────────────────────────────────────────
echo "[5/7] nginx (rol $ROL)..."
mkdir -p /var/www/api /var/www/web

# Con ROL != todo los sitios escuchan 443 con el certificado de origen de
# Cloudflare (el borde habla con el nodo por HTTPS; modo Full (strict) en la zona).
if [ "$ROL" = todo ]; then
  LISTEN='listen 80;'
else
  mkdir -p /etc/ssl/eventos
  cp /root/origin.pem /etc/ssl/eventos/origin.pem; cp /root/origin.key /etc/ssl/eventos/origin.key
  chmod 600 /etc/ssl/eventos/origin.key
  LISTEN='listen 443 ssl http2; ssl_certificate /etc/ssl/eventos/origin.pem; ssl_certificate_key /etc/ssl/eventos/origin.key;'
  mv /root/cloudflare-realip.conf /etc/nginx/conf.d/cloudflare-realip.conf
fi

# M5.0.4: el sitio de la API es de C#. Su configuracion viaja con el codigo (eventos-api-dotnet/proxy/nginx-api.conf, a
# /etc/nginx/eventos/) junto con el formato del log (proxy/eventos-log.conf, a conf.d); sin ellos todavia, el sitio responde 404.
es todo,api && mkdir -p /etc/nginx/eventos && cat > /etc/nginx/sites-available/$API <<EOF
server {
    $LISTEN
    server_name $API;
    charset utf-8;
    client_max_body_size 50M;
    add_header X-Content-Type-Options "nosniff";
    include /etc/nginx/eventos/*.conf;
}
EOF

es todo,web && cat > /etc/nginx/sites-available/$APP <<EOF
server {
    $LISTEN
    server_name $APP;
    client_max_body_size 50M;
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        # OBLIGATORIOS: sin estos Next filtra el puerto interno y redirige a
        # app.dominio.com:3000, que desde afuera no existe.
        proxy_set_header X-Forwarded-Host \$host;
        proxy_set_header X-Forwarded-Port 443;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

es todo,sockets && cat > /etc/nginx/sites-available/$SOCKET <<EOF
server {
    $LISTEN
    server_name $SOCKET;
    # M3.5.3: el hub de tiempo real de la Api de C# (127.0.0.1:8080, como @dotnet de proxy/nginx-api.conf). Solo pasan el
    # WebSocket del hub y las rutas internas que llama la Api (con X-Internal-Secret); lo demas, 404. Antes iba entero a Node (3001).
    location / { return 404; }
    location /internal/ {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$remote_addr;
        proxy_read_timeout 30s;
    }
    location /tiempo-real {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
    }
}
EOF

# BUG-658 (montaje A): el balanceador con los mismos limites que los nodos (el Nginx de fabrica trae 768 conexiones por proceso y
# con 2.000 personas fallaron 1.250 conexiones). Su configuracion es lb-nginx.conf con las IPs privadas de los nodos.
if [ "$ROL" = lb ]; then
  rm -f /etc/nginx/sites-available/$API /etc/nginx/sites-available/$APP /etc/nginx/sites-available/$SOCKET /etc/nginx/conf.d/cloudflare-realip.conf
  cp /root/lb-nginx.conf /etc/nginx/conf.d/eventos-lb.conf
fi
rm -f /etc/nginx/sites-enabled/default
for s in "$API" "$APP" "$SOCKET"; do
  [ -f /etc/nginx/sites-available/$s ] && ln -sf /etc/nginx/sites-available/$s /etc/nginx/sites-enabled/$s
done
nginx -t && systemctl reload nginx

# ─────────────────────────────────────────────────────────────────────────
# 6. Certificados
# ─────────────────────────────────────────────────────────────────────────
if [ "$ROL" = todo ]; then
echo "[6/7] Certificados SSL..."
certbot --nginx -d "$API" -d "$APP" -d "$SOCKET" \
  --non-interactive --agree-tos -m "$EMAIL_SSL" --redirect >/dev/null 2>&1 \
  && echo "     HTTPS listo" \
  || echo "     OJO: certbot fallo — ¿el DNS ya apunta aca? Reintentar despues."
else
echo "[6/7] Certificado de origen de Cloudflare instalado en /etc/ssl/eventos/."
fi

systemctl restart nginx


# ─────────────────────────────────────────────────────────────────────────
# 7. C#: la Api (api, sockets, todo) y los dos Workers (sockets, todo)
# ─────────────────────────────────────────────────────────────────────────
if es todo,api,sockets; then
echo "[7/7] Servicios de C# (quedan habilitados; arrancan cuando llegue el codigo)..."
mkdir -p /var/www/api /var/www/worker /etc/eventos
# El disco publico y el privado de C# (Almacen__RutaPublica y Almacen__RutaPrivada): solo se usan sin R2, en una maquina.
mkdir -p /var/www/almacen/publico /var/www/almacen/privado && chown -R www-data:www-data /var/www/almacen
[ -f /etc/eventos/csharp.env ] || install -m 600 /dev/null /etc/eventos/csharp.env
# $1 nombre, $2 carpeta, $3 dll, $4 una linea Environment= de mas (opcional)
csharp_servicio() {
cat > /etc/systemd/system/$1.service <<EOF
[Unit]
Description=EventOS $1
After=network.target

[Service]
User=www-data
WorkingDirectory=$2
EnvironmentFile=/etc/eventos/csharp.env
${4:+Environment=$4}
ExecStart=/usr/bin/dotnet $2/$3
Restart=always
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
}
csharp_servicio eventos-api /var/www/api Api.dll "ASPNETCORE_URLS=http://127.0.0.1:8080"
SERVICIOS=eventos-api
if es todo,sockets; then
  csharp_servicio eventos-worker-liviano /var/www/worker Worker.dll "Worker__Modo=liviano"
  csharp_servicio eventos-worker-pesado /var/www/worker Worker.dll "Worker__Modo=pesado"
  SERVICIOS="$SERVICIOS eventos-worker-liviano eventos-worker-pesado"
fi
systemctl daemon-reload && systemctl enable $SERVICIOS >/dev/null 2>&1
# `eventos <comando>`: los comandos de la Api (migrar, instalar, security-check, restablecer-dos-pasos), como `php artisan`, con las
# MISMAS variables y el mismo usuario que el servicio. csharp.env no se puede leer con `. archivo`: la cadena de MySQL lleva `;`.
cat > /usr/local/bin/eventos <<'EOF'
#!/bin/sh
exec systemd-run --pipe --wait --quiet --collect -p EnvironmentFile=/etc/eventos/csharp.env -p User=www-data \
  -p WorkingDirectory=/var/www/api /usr/bin/dotnet /var/www/api/Api.dll "$@"
EOF
chmod 755 /usr/local/bin/eventos
else
echo "[7/7] Sin C# en este rol."
fi

echo
echo "══ Sistema listo (rol $ROL). Falta el codigo ══"
echo
cat <<EOF
Los repos son privados: el codigo baja con una llave de despliegue de solo lectura por repo, que se crea para el montaje y se borra
al destruirlo (APP EVENTOS/docs/infra/GUION-SERVIDOR.md, "Llaves de despliegue"; nunca un token personal). Con la llave ya en el nodo:

  api, sockets y todo:
  git clone --depth 1 git@github-repo:kasproduction/eventos-api-dotnet.git /opt/eventos-api-dotnet && cd /opt/eventos-api-dotnet
  dotnet publish src/Api -c Release -o /var/www/api && dotnet publish src/Worker -c Release -o /var/www/worker
  cp proxy/nginx-api.conf /etc/nginx/eventos/ && cp proxy/eventos-log.conf /etc/nginx/conf.d/                   # api y todo

  web y todo:
  git clone --depth 1 git@github-repo:kasproduction/eventos-web.git /var/www/web

  Despues de un cambio: git pull --ff-only en esa carpeta y otra vez el publish (o el build de la webapp).

En el servidor (api, sockets y todo):

  /etc/eventos/csharp.env (600) con las variables de la lista de despliegue (tabla en docs/contratos/variables.md). Las que
  cuestan una hora si faltan:
    ConnectionStrings__MySql      ...;SslMode=VerifyCA;SslCa=/etc/ssl/eventos/do-ca.crt;Maximum Pool Size=N;Connection Reset=false
                                  BUG-659: la suma de N de todos los procesos (Api en cada nodo api y sockets, y los dos Workers
                                  en sockets) debajo de max_connections de la base (151 en 1 vCPU / 2 GB): 30 en api, 12 en sockets
                                  (VerifyFull fallo en el ensayo de roles: revisarlo con la CA real antes de usarlo)
    ConnectionStrings__Redis      <host privado>:25061,ssl=true,user=default,password=...,abortConnect=false (administrado)
    App__Key, App__QrSecret       nuevos (openssl rand); App__Key es base64:... como la de Laravel
    App__Url=https://$API         real desde el primer arranque: las imagenes de los correos llevan URL absoluta
    App__WebappUrl=https://$APP   si falta, el enlace de acceso apunta a la API y nadie entra
    App__TrustedProxies           127.0.0.1 (Nginx de la maquina). Next tambien reenvia la IP del asistente: con varios nodos
                                  web, sus IP privadas; si no, los limites por red serian de todos juntos
    Servicios__Socket__Url=https://$SOCKET          el hub (C# se avisa a si mismo por ahi); la webapp y la app lo usan como
                                                    NEXT_PUBLIC_SOCKET_URL y EXPO_PUBLIC_SOCKET_URL
    Servicios__Webapp__UrlsInternas=http://<IP privada de cada nodo web>:3000   la invalidacion del marco llega a TODOS
    Servicios__Webapp__SecretoInterno               el MISMO que WEBAPP_INTERNAL_SECRET en /var/www/web/.env.production
    TiempoReal__OrigenesPermitidos=https://$APP,https://$API
    Almacen__R2__*                OBLIGATORIO con varias maquinas: sin R2 un exporte o una foto queda en el disco de un nodo
    Almacen__RutaPublica=/var/www/almacen/publico  Almacen__RutaPrivada=/var/www/almacen/privado   (sin R2, una maquina)
    Correo__*, Sentry__Dsn, Servicios__WebPush__*

  Una sola vez, desde un nodo api (o el todo), con la base vacia (`eventos` = dotnet Api.dll con csharp.env, como artisan):
    eventos migrar                          # la migracion base: 106 tablas (M5.0.1)
    eventos instalar --organizacion="Nombre del cliente" --nombre="Nombre del admin" --email=admin@cliente.com
                                            # la clave se muestra UNA vez; el superadmin activa su 2FA en el panel
    eventos security-check                  # DEBE salir sin CRITICAL antes de abrir nada

  Solo en sockets y todo, Chromium para el Worker pesado (recap):
    cd /var/www/worker && .playwright/node/linux-x64/node .playwright/package/cli.js install-deps chromium
    mkdir -p /var/www/.cache && chown www-data:www-data /var/www/.cache
    sudo -u www-data .playwright/node/linux-x64/node .playwright/package/cli.js install chromium --only-shell

  chown -R www-data:www-data /var/www/api /var/www/worker
  systemctl restart eventos-api (y en sockets y todo: eventos-worker-liviano eventos-worker-pesado)
  curl -s 127.0.0.1:8080/api/v1/health    # todo ok
  nginx -t && systemctl reload nginx       # api y todo, con nginx-api.conf ya copiado

  Si alguien del staff pierde el telefono y no hay super_admin que lo rescate desde el panel:
    eventos restablecer-dos-pasos persona@cliente.com

En los nodos web y el todo, la webapp:

  .env.production con NEXT_PUBLIC_DEFAULT_EVENT_SLUG=<slug del evento> (BUG-654: sin ella busca el evento del demo)
  y WEB_CACHE_REDIS_URL=rediss://default:<clave>@<host privado de Valkey>:25061/3 (trabajo por persona, correccion 2: la
  sesion y el marco de cada persona compartidos entre todos los procesos web; sin ella cada proceso guarda lo suyo como antes)
  En el Valkey administrado: politica de desalojo noeviction (Kamilo 2026-12-21). Con volatile-lru Valkey botaria tambien los
  contadores de los limites, los pases del registro, el pendiente del segundo factor y las fichas del socket. Con noeviction no
  bota nada: la webapp deja de guardar pasado el 70 % de maxmemory (lib/memoriaCompartida.ts) y la torre prende el ambar en el
  70 % (Torre/umbrales.json, redis_memoria). Donde se configura: panel de DigitalOcean > Databases > el cluster de Valkey >
  Settings > Eviction policy, o la API (PUT /v2/databases/{id}/eviction_policy {"eviction_policy":"noeviction"}); el tope
  (maxmemory) lo pone el plan. Confirmarlo en el panel al montar.
  COMPILAR UNA SOLA VEZ (en el primer nodo web) y copiar .next a los demas (BUG-653: cada compilacion nombra sus archivos
  distinto y detras del balanceador la pagina pide archivos que solo tiene el otro nodo; mismo .next/BUILD_ID en todos):
  cd /var/www/web && CI=true pnpm install --frozen-lockfile       # CI=true: por ssh pnpm no se detiene (ensayo 2026-12-18)
  NODE_OPTIONS="--max-old-space-size=3072" pnpm build              # solo en el primer nodo web
  # BUG-661: un proceso por nucleo (con "pnpm start" la webapp usaba 1 de 2 nucleos: 1.000 personas a 3,5 s)
  pm2 start node_modules/next/dist/bin/next --name eventos-web -i max --time -- start -p 3000 && pm2 save && pm2 startup systemd -u root --hp /root
  # pm2 startup es lo que hace que vuelva sola si el nodo se reinicia (ensayo de roles 2026-12-19)

Credenciales generadas (solo todo): /root/CREDENCIALES.txt
EOF
