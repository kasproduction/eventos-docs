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
#   do-ca.crt                 CA de la base de datos administrada (MYSQL_ATTR_SSL_CA).
# El puerto 443 se abre SOLO a los rangos de Cloudflare y a la red privada:
# nadie le pega a un nodo directo, y nadie puede falsificar la IP del cliente.
#
#   todo     nginx + PHP-FPM + Next + la Api de C# + los dos Workers de C# + Horizon + MySQL + Redis locales
#   api      nginx + la Api de C# (toda /api/v1 y el panel) + PHP-FPM (Filament y lo poco de PHP, mientras viva)
#            — lo que se multiplica al crecer
#   web      nginx + Next (pm2), escucha 3000 en la red privada para la invalidacion del marco
#   sockets  nginx + la Api de C# como hub de tiempo real + el Worker liviano y el pesado de C# (decisiones
#            2026-12-19) + Horizon + cron del scheduler (PHP-CLI, sin FPM). Node ya no va en ningun rol (M3.5.3).
#            El hub vive dentro de la Api: cada despliegue de la Api corta las conexiones; se separa antes del
#            primer evento real (ARQUITECTURA, tiempo real).
#
# NO instala el codigo: los repos son privados. Al final imprime que falta.

set -euo pipefail

DOMINIO="${DOMINIO:?Falta DOMINIO=midominio.com}"
ROL="${ROL:-todo}"
EMAIL_SSL="${EMAIL_SSL:-admin@$DOMINIO}"
API="api.$DOMINIO"
APP="app.$DOMINIO"
SOCKET="socket.$DOMINIO"

case "$ROL" in todo|api|web|sockets) ;; *) echo "ROL invalido: $ROL (todo|api|web|sockets)"; exit 1;; esac
# `es api,sockets` → verdadero si ROL es uno de esos
es() { case ",$1," in *",$ROL,"*) return 0;; *) return 1;; esac; }

if [ "$ROL" != todo ]; then
  for f in origin.pem origin.key do-ca.crt; do
    [ -f /root/$f ] || { echo "Falta /root/$f (ver cabecera del script)"; exit 1; }
  done
fi

echo "══ EventOS · despliegue en $DOMINIO · rol: $ROL ══"
echo

# ─────────────────────────────────────────────────────────────────────────
# 1. Sistema
# ─────────────────────────────────────────────────────────────────────────
echo "[1/8] Usuario, swap y cortafuegos..."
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
  { for r in $CF_RANGES; do echo "set_real_ip_from $r;"; done; echo "real_ip_header CF-Connecting-IP;"; } > /root/cloudflare-realip.conf
fi
ufw --force enable >/dev/null

# ─────────────────────────────────────────────────────────────────────────
# 2. Paquetes
# ─────────────────────────────────────────────────────────────────────────
echo "[2/8] Paquetes del rol $ROL..."
# PHP 8.4 del PPA de ondrej (ensayo de roles 2026-12-19): el composer.lock del backend pide PHP 8.4.1 o mas desde Laravel 12.70
# (Symfony 8), y el php8.3 de Ubuntu 24.04 es el 8.3.6, que ademas es anterior al 8.3.36 que pide la lista (BUG-457). El MSI y
# Laragon ya corren 8.4.
if es todo,api,sockets; then
  apt-get update -qq && apt-get install -y -qq software-properties-common >/dev/null
  add-apt-repository -y ppa:ondrej/php >/dev/null 2>&1
fi
apt-get update -qq
PAQ="nginx git unzip curl jq"
PHP_EXT="php8.4-cli php8.4-mysql php8.4-redis php8.4-mbstring php8.4-xml php8.4-curl php8.4-zip php8.4-gd php8.4-intl php8.4-bcmath"
es todo    && PAQ="$PAQ mysql-server redis-server certbot python3-certbot-nginx php8.4-fpm $PHP_EXT"
es api     && PAQ="$PAQ php8.4-fpm $PHP_EXT"
es sockets && PAQ="$PAQ $PHP_EXT"          # Horizon y el scheduler son PHP-CLI, sin FPM
# C#: el runtime de ASP.NET Core 10 viene en noble-updates de Ubuntu (paso 7 de la lista: 10.0.15 o mas).
es todo,api,sockets && PAQ="$PAQ aspnetcore-runtime-10.0"
# libatomic1: la pide el Node que trae Playwright para instalar Chromium del Worker pesado (ensayo de roles 2026-12-19).
es todo,sockets && PAQ="$PAQ libatomic1"
apt-get install -y -qq $PAQ >/dev/null

# Node en TODOS los roles: web y sockets lo corren; api lo necesita para
# compilar los recursos de Filament con Vite (sin `public/build` el admin no abre).
# Node 22 y pnpm 10, como la CI de la webapp (ensayo 2026-12-18: pnpm sin version trae la 12, que se niega a instalar).
curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null 2>&1
apt-get install -y -qq nodejs >/dev/null
npm install -g pnpm@10 pm2 --silent >/dev/null 2>&1
if es todo,api,sockets; then
  curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer >/dev/null 2>&1
fi

# ─────────────────────────────────────────────────────────────────────────
# 3. Base de datos y Redis
# ─────────────────────────────────────────────────────────────────────────
if [ "$ROL" = todo ]; then
echo "[3/8] MySQL y Redis con credenciales propias..."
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
echo "[3/8] Sin MySQL ni Redis locales (rol $ROL): datos en los servicios administrados de la VPC."
mkdir -p /etc/ssl/eventos
cp /root/do-ca.crt /etc/ssl/eventos/do-ca.crt && chmod 644 /etc/ssl/eventos/do-ca.crt
fi

# ─────────────────────────────────────────────────────────────────────────
# 4. Limites del sistema — sin esto se mide un techo falso
# ─────────────────────────────────────────────────────────────────────────
echo "[4/8] Limites del sistema..."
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
for svc in nginx php8.4-fpm; do
  mkdir -p /etc/systemd/system/$svc.service.d
  printf '[Service]\nLimitNOFILE=65535\n' > /etc/systemd/system/$svc.service.d/limits.conf
done

if es todo,api; then
# PHP-FPM dimensionado a la RAM de la maquina: ~7 hijos por GB (60 en 8 GB,
# que fue lo medido; ~28 en los nodos API de 4 GB del Nivel 1).
RAM_GB=$(awk '/MemTotal/ {printf "%d", $2/1024/1024 + 0.5}' /proc/meminfo)
FPM_MAX=$(( RAM_GB * 7 )); [ "$FPM_MAX" -gt 60 ] && FPM_MAX=60; [ "$FPM_MAX" -lt 12 ] && FPM_MAX=12
FPM_START=$(( FPM_MAX / 5 )); FPM_MIN=$(( FPM_MAX / 8 )); FPM_SPARE=$(( FPM_MAX * 2 / 5 ))
P=/etc/php/8.4/fpm/pool.d/www.conf
sed -i "s/^pm = .*/pm = dynamic/;s/^pm.max_children = .*/pm.max_children = $FPM_MAX/;s/^pm.start_servers = .*/pm.start_servers = $FPM_START/;s/^pm.min_spare_servers = .*/pm.min_spare_servers = $FPM_MIN/;s/^pm.max_spare_servers = .*/pm.max_spare_servers = $FPM_SPARE/" $P
grep -q '^pm.max_requests' $P && sed -i 's/^pm.max_requests = .*/pm.max_requests = 500/' $P || echo 'pm.max_requests = 500' >> $P
fi

# OPcache + JIT: +25% de capacidad medido, gratis
#
# TRAMPA DE DESPLIEGUE (verificada el 2026-08-02): `validate_timestamps=0` hace
# que PHP-FPM NUNCA vuelva a mirar los archivos. Subir codigo nuevo, o correr
# config:cache / route:cache, NO TIENE NINGUN EFECTO hasta recargar FPM:
#
#     systemctl reload php8.4-fpm
#
# Pasa en silencio: el servidor sigue respondiendo 200 con la version vieja.
# Se descubrio regenerando la cache de rutas y viendo 404 en rutas que
# `route:list` sí mostraba.
if es todo,api; then
cat > /etc/php/8.4/fpm/conf.d/99-eventos-opcache.ini <<'EOF'
opcache.enable=1
opcache.memory_consumption=256
opcache.interned_strings_buffer=32
opcache.max_accelerated_files=20000
opcache.validate_timestamps=0
opcache.jit=tracing
opcache.jit_buffer_size=128M
EOF
fi

es todo && printf '[mysqld]\nmax_connections = 500\n' > /etc/mysql/mysql.conf.d/99-eventos.cnf

# CRITICO: el default de Ubuntu (768) capa en ~1.536 WebSockets sin importar
# el hardware — cada uno con proxy consume DOS conexiones de nginx.
sed -i 's/worker_connections .*/worker_connections 16384;/' /etc/nginx/nginx.conf
grep -q 'worker_rlimit_nofile' /etc/nginx/nginx.conf || sed -i '/^worker_processes/a worker_rlimit_nofile 65535;' /etc/nginx/nginx.conf

systemctl daemon-reload

# ─────────────────────────────────────────────────────────────────────────
# 5. nginx
# ─────────────────────────────────────────────────────────────────────────
echo "[5/8] nginx (rol $ROL)..."
mkdir -p /var/www/backend /var/www/web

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

es todo,api && cat > /etc/nginx/sites-available/$API <<EOF
server {
    $LISTEN
    server_name $API;
    root /var/www/backend/public;
    index index.php index.html;
    charset utf-8;
    client_max_body_size 50M;
    add_header X-Content-Type-Options "nosniff";

    # "index.html" y "\$uri/index.html" son OBLIGATORIOS: las SPA del backend
    # (event-pulse, mission-control) se sirven como carpetas con index.html.
    # Solo con "index index.php" nginx intenta listar el directorio y responde
    # 403 — los tableros no cargan (verificado 2026-08-02).
    # Migracion a .NET (M1.5.1): reparto por ruta entre PHP y C#. Sin archivos en /etc/nginx/eventos/ (C# todavia no
    # desplegado) no incluye nada y todo sigue en PHP. Al desplegar C#: copiar eventos-api-dotnet/proxy/nginx-api.conf
    # a /etc/nginx/eventos/, proxy/eventos-log.conf a /etc/nginx/conf.d/ (formato del log del panel, M1.5.4) y
    # correr scripts/cruzar.sh ... --nginx (instala el mapa en conf.d y recarga).
    include /etc/nginx/eventos/*.conf;

    location / {
        index index.php index.html;
        try_files \$uri \$uri/ \$uri/index.html /index.php?\$query_string;
    }
    location = /favicon.ico { access_log off; log_not_found off; }
    location = /robots.txt  { access_log off; log_not_found off; }

    location ~ \.php\$ {
        fastcgi_pass unix:/run/php/php8.4-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$realpath_root\$fastcgi_script_name;
        include fastcgi_params;
        fastcgi_read_timeout 120;
    }
    # El .env vive un nivel ARRIBA de la raiz publica, asi que ya es
    # inalcanzable. Esta regla es la segunda reja.
    location ~ /\.(?!well-known).* { deny all; }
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
    # WebSocket del hub y las rutas internas que llama PHP (con X-Internal-Secret); lo demas, 404. Antes iba entero a Node (3001).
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

rm -f /etc/nginx/sites-enabled/default
for s in "$API" "$APP" "$SOCKET"; do
  [ -f /etc/nginx/sites-available/$s ] && ln -sf /etc/nginx/sites-available/$s /etc/nginx/sites-enabled/$s
done
nginx -t && systemctl reload nginx

# ─────────────────────────────────────────────────────────────────────────
# 6. Certificados
# ─────────────────────────────────────────────────────────────────────────
if [ "$ROL" = todo ]; then
echo "[6/8] Certificados SSL..."
certbot --nginx -d "$API" -d "$APP" -d "$SOCKET" \
  --non-interactive --agree-tos -m "$EMAIL_SSL" --redirect >/dev/null 2>&1 \
  && echo "     HTTPS listo" \
  || echo "     OJO: certbot fallo — ¿el DNS ya apunta aca? Reintentar despues."
else
echo "[6/8] Certificado de origen de Cloudflare instalado en /etc/ssl/eventos/."
fi

es todo,api && systemctl restart php8.4-fpm
systemctl restart nginx

# ─────────────────────────────────────────────────────────────────────────
# 7. Horizon
# ─────────────────────────────────────────────────────────────────────────
if es todo,sockets; then
echo "[7/8] Servicio de colas y scheduler..."
cat > /etc/systemd/system/horizon.service <<'EOF'
[Unit]
Description=Laravel Horizon
After=network.target

[Service]
Type=simple
User=www-data
Restart=always
ExecStart=/usr/bin/php /var/www/backend/artisan horizon
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload && systemctl enable horizon >/dev/null 2>&1

# Scheduler de Laravel. En el Nivel 1 corre en LOS DOS nodos de sockets: cada
# tarea lleva `onOneServer()` (candado en el Redis compartido), asi que no se
# duplica y sobrevive a la caida de cualquiera de los dos.
echo '* * * * * www-data cd /var/www/backend && /usr/bin/php artisan schedule:run >/dev/null 2>&1' > /etc/cron.d/eventos-scheduler
chmod 644 /etc/cron.d/eventos-scheduler
else
echo "[7/8] Sin Horizon en este rol."
fi

# ─────────────────────────────────────────────────────────────────────────
# 8. C#: la Api (api, sockets, todo) y los dos Workers (sockets, todo)
# ─────────────────────────────────────────────────────────────────────────
if es todo,api,sockets; then
echo "[8/8] Servicios de C# (quedan habilitados; arrancan cuando llegue el codigo)..."
mkdir -p /var/www/api /var/www/worker /etc/eventos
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
else
echo "[8/8] Sin C# en este rol."
fi

echo
echo "══ Sistema listo (rol $ROL). Falta el codigo ══"
echo
cat <<EOF
Los repos son privados, asi que el codigo se sube aparte. Desde tu maquina:

  cd eventos-backend && git archive --format=tar HEAD | ssh root@IP "tar -xf - -C /var/www/backend"
  cd eventos-web     && git archive --format=tar HEAD | ssh root@IP "tar -xf - -C /var/www/web"

(Para produccion de verdad: llave de despliegue en el servidor y \`git pull\`.)

Despues, en el servidor:

  cd /var/www/backend
  COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader
  cp .env.production.example .env    # y completar TODO
  php artisan key:generate --force
  php artisan migrate --force
  # Instalacion limpia (2026-09-13): organizacion + sistema + superadmin con
  # clave generada que se muestra UNA vez. SIN demo. db:seed ya NO va aqui:
  # sembraba el demo entero y superadmin@eventos.test con clave "password".
  php artisan eventos:instalar --organizacion="Nombre del cliente" --nombre="Nombre del admin" --email=admin@cliente.com
  #   Droplet de DEMO en vez de lo anterior: EVENTOS_DEMO=true en .env + php artisan db:seed --force
  php artisan security:check         # DEBE dar verde antes de abrir nada
  php artisan config:cache && php artisan route:cache && php artisan view:cache

  # NO ES OPCIONAL Y NO ES SOLO DEL ADMIN — vale ~8,7 ms en CADA peticion de
  # la API, la use un asistente que jamas abre el panel.
  # Medido el 2026-08-02 sobre el droplet: sin esta cache, el proveedor de
  # Filament arrancaba en 10,47 ms por peticion resolviendo sus iconos de
  # Blade; con ella, 0,51 ms. El piso del framework paso de 19,8 a 11,4 ms.
  # La primera vez que se corrio, el 2026-08-01, se salto justamente porque
  # parecia un paso cosmetico del panel.
  php artisan filament:optimize

  mkdir -p storage/app/purifier && chown -R www-data:www-data storage bootstrap/cache

  # OBLIGATORIO: el panel Filament necesita sus recursos compilados con Vite.
  # Sin esto TODO el admin da "Error del servidor" (Vite manifest not found)
  # y el Data Center, que vive detras del login del admin, tampoco entra.
  # Se descubrio recien al abrirlo en el navegador (2026-08-02).
  # El backend usa npm (package-lock.json), no pnpm (ensayo 2026-12-18).
  npm ci && npm run build
  chown -R www-data:www-data public/build

  # Verificar que la cache quedo escrita — si esta vacia, no se aplico:
  #   find bootstrap/cache/filament -type f   # debe listar panels/admin.php
  #   ls bootstrap/cache/blade-icons.php

  # CI=true: por ssh, sin terminal, pnpm no borra un node_modules viejo y se detiene (ensayo 2026-12-18).
  cd /var/www/web && CI=true pnpm install --frozen-lockfile
  NODE_OPTIONS="--max-old-space-size=3072" pnpm build
  pm2 start "pnpm start" --name eventos-web --time && pm2 save && pm2 startup systemd -u root --hp /root

  systemctl start horizon

C# (roles api, sockets y todo). Publicado en tu maquina y subido como el resto:

  cd eventos-api-dotnet
  dotnet publish src/Api -c Release -o /tmp/api && tar -C /tmp/api -cf - . | ssh root@IP "tar -xf - -C /var/www/api"
  dotnet publish src/Worker -c Release -o /tmp/worker && tar -C /tmp/worker -cf - . | ssh root@IP "tar -xf - -C /var/www/worker"

  En el servidor: /etc/eventos/csharp.env (600) con las variables de la lista de despliegue (pasos 7 y 8; tabla en
  docs/contratos/variables.md). Contra el MySQL administrado, la cadena de C# verifica la CA como PHP:
    ConnectionStrings__MySql=Server=<host privado>;Port=25060;Database=...;User=...;Password=...;SslMode=VerifyCA;SslCa=/etc/ssl/eventos/do-ca.crt
  (VerifyFull fallo en el ensayo de roles con un certificado que si nombra al host: revisarlo con la CA real antes de usarlo.)
  Redis: <host privado>:25061,ssl=true,user=default,password=...,abortConnect=false
  Con varias maquinas, Almacen__R2__* es OBLIGATORIO: sin R2 el Worker pesado deja los
  exportes en su disco y el enlace lo sirve otro nodo (404).
  Solo en sockets y todo, Chromium para el Worker pesado (recap):
    cd /var/www/worker && .playwright/node/linux-x64/node .playwright/package/cli.js install-deps chromium
    sudo -u www-data .playwright/node/linux-x64/node .playwright/package/cli.js install chromium --only-shell
  Solo en api y todo, el reparto por ruta de Nginx (eventos-api-dotnet/proxy):
    nginx-api.conf a /etc/nginx/eventos/, eventos-log.conf y rutas-csharp.conf a /etc/nginx/conf.d/, nginx -t, reload
  systemctl restart eventos-api (y en sockets y todo: eventos-worker-liviano eventos-worker-pesado)
  curl -s 127.0.0.1:8080/api/v1/health    # todo ok

VARIABLES QUE NO SE PUEDEN OLVIDAR (cada una costo una hora de depuracion):

  APP_URL=https://$API          real desde el primer arranque: las imagenes de
                                los correos se guardan con URL absoluta
  WEBAPP_URL=https://$APP       si falta, el magic link apunta a la API y nadie
                                puede entrar
  SOCKET_SERVER_URL=https://$SOCKET        el hub de C# (M3.3.2): PHP le avisa ahi y se la pasa a
                                las paginas sueltas; la webapp y la app la usan como
                                NEXT_PUBLIC_SOCKET_URL y EXPO_PUBLIC_SOCKET_URL
  KIOSK_URL=https://$APP/kiosko
  QUEUE_CONNECTION=redis        en desarrollo es 'sync'
  CLOUDFLARE_R2_PUBLIC_URL      sin esto las URLs de archivos salen rotas

  TRUSTED_PROXIES=127.0.0.1,::1,\$(curl -s http://169.254.169.254/metadata/v1/interfaces/public/0/ipv4/address)
        LA IP PUBLICA DE ESTA MAQUINA, NUNCA QUEMADA A MANO. La webapp le habla
        al backend por https://api.<dominio>, o sea desde la IP publica del
        propio droplet; si esa IP no esta en la lista, Laravel ignora el
        X-Forwarded-For y ve a TODOS los asistentes como una sola IP → los
        limitadores por IP (login, magic link, by-slug) se agotan entre todos.
        Cazado el 2026-08-17: al restaurar el snapshot en un droplet nuevo, el
        .env traia la IP del droplet anterior y la persona 301 recibia 429.
        **Al restaurar un snapshot, ESTA variable hay que revisarla siempre.**

  WEBAPP_INTERNAL_URLS=http://127.0.0.1:3000   (en el .env de Laravel)
  WEBAPP_INTERNAL_SECRET=\$(openssl rand -hex 32)  MISMO valor en el .env de
        Laravel y en /var/www/web/.env.production. Es el aviso con el que el
        backend le dice a la webapp que suelte su cache del marco (anuncios,
        modulos, documentos, solicitudes, evento). Sin el, un anuncio nuevo
        tarda hasta 60 s en la campana.

Credenciales generadas: /root/CREDENCIALES.txt

NIVEL 1 (ROL != todo) — lo que cambia en el .env respecto al droplet unico:

  DB_HOST / DB_PORT / DB_USERNAME / DB_PASSWORD   del MySQL administrado (host PRIVADO de la VPC)
  MYSQL_ATTR_SSL_CA=/etc/ssl/eventos/do-ca.crt   la BD administrada exige TLS
  REDIS_CLIENT=predis                            NO phpredis: con TLS se cuelga en ~0,5% de las
                                                 conexiones nuevas esperando el AUTH, sin timeout
                                                 posible en el handshake (medido 2026-08-18)
  REDIS_HOST=tls://<host privado del Valkey>      el esquema tls:// enciende TLS
  REDIS_PORT=25061  REDIS_USERNAME=default  REDIS_PASSWORD=...
  REDIS_PERSISTENT=true  REDIS_TIMEOUT=5  REDIS_READ_TIMEOUT=30
  DB_PERSISTENT=true
        Sin persistentes, PHP hacia 2-3 handshakes TLS a Redis + 1 a MySQL
        (40-70 ms) POR PETICION; el Valkey de 1 vCPU termina ~25 handshakes/s
        y con 300 personas la cola era de minutos. Persistente = uno por worker.
  (socket: REDIS_TLS=true REDIS_USERNAME=default y el mismo host/puerto/clave)

  TRUSTED_PROXIES=<rangos IPv4+IPv6 de Cloudflare>,<IP publica de web-1>,<IP publica de web-2>,10.0.0.0/8
        Cloudflare porque es quien nos habla; los nodos web porque Next reenvia
        la IP real del asistente en X-Forwarded-For y Laravel solo la cree si
        el que la trae es de confianza (bug 41b8040 / 2026-08-17).

  WEBAPP_INTERNAL_URLS=http://<IP privada web-1>:3000,http://<IP privada web-2>:3000
        La invalidacion del marco tiene que llegar a TODOS los nodos web.

  Solo en sockets ademas: HORIZON corre aqui y el scheduler (cron) tambien; los
  dos nodos comparten Redis, onOneServer() evita duplicados.

  El codigo del backend va en api Y en sockets (Horizon y el scheduler lo
  necesitan); el de web solo en web; el del socket solo en sockets.
EOF
