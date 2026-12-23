#!/usr/bin/env bash
# La parte que corre EN el MSI (la lanza chat-msi.sh). Ver alla el uso.
set -uo pipefail
NOMBRE="$1"; MS="$2"; OYENTES="${OYENTES:-4400}"; ESCRITORES="${ESCRITORES:-600}"; RITMOS="${RITMOS:-25,50,100}"; TRAMO="${TRAMO:-45}"
M=/srv/eventos-medicion; D="$HOME/medicion-chat"; R="$D/$NOMBRE"; API=http://127.0.0.1:8085
PERSONAS=$(( OYENTES + ESCRITORES + 100 ))
rm -rf "$R"; mkdir -p "$R"
. "$HOME/.eventos-contratos.env"
sql() { mysql -h127.0.0.1 -u"$CONTRATOS_DB_USER" -p"$CONTRATOS_DB_PASSWORD" eventos_medicion -N -e "$1" 2>/dev/null; }

exec 9>/tmp/eventos-msi.lock
echo "== Esperando el candado del MSI"; flock 9

echo "== C# de la carpeta enviada, agrupar cada $MS ms"
HUELLA=$(cd "$D/fuente" && find . -type f -print0 | sort -z | xargs -0 sha1sum | sha1sum | cut -c1-12)
if [ ! -f "$D/api-$HUELLA/Api.dll" ]; then
  MSBUILDDISABLENODEREUSE=1 DOTNET_CLI_USE_MSBUILD_SERVER=0 dotnet publish "$D/fuente/src/Api" -c Release -o "$D/api-$HUELLA" --nologo -v q -p:UseSharedCompilation=false 9>&- | tail -n 3
fi
[ -f "$D/api-$HUELLA/Api.dll" ] || { echo "No compilo"; exit 1; }
sudo systemctl stop eventos-medicion-api 2>/dev/null || true
sudo systemctl reset-failed eventos-medicion-api 2>/dev/null || true
sudo systemd-run --unit=eventos-medicion-api --uid="$USER" --working-directory="$D/api-$HUELLA" -p LimitNOFILE=200000 \
  -E App__Env=production -E ASPNETCORE_URLS=http://127.0.0.1:8085 -E Logging__LogLevel__Default=Warning -E "Chat__AgruparMs=$MS" \
  -E "ConnectionStrings__MySql=Server=127.0.0.1;Port=3306;Database=eventos_medicion;User=$CONTRATOS_DB_USER;Password=$CONTRATOS_DB_PASSWORD" \
  -E ConnectionStrings__Redis=127.0.0.1:6379 -E Puerta__PublicReadPorMinuto=1000000 -E App__QrSecret=secreto_qr_solo_para_las_pruebas_0001 \
  -E "Almacen__RutaPublica=$M/eventos-backend/storage/app/public" -E "Almacen__RutaPrivada=$M/eventos-backend/storage/app/private" \
  /usr/bin/dotnet "$D/api-$HUELLA/Api.dll" > /dev/null 9>&-
for _ in $(seq 1 60); do curl -sf -o /dev/null "$API/api/v1/health" && break; sleep 1; done
curl -sf -o /dev/null "$API/api/v1/health" || { echo "La Api no arranco"; sudo journalctl -u eventos-medicion-api -n 30 --no-pager; exit 1; }
PID=$(systemctl show -p MainPID --value eventos-medicion-api)

echo "== Personas y tokens ($PERSONAS)"
if (( $(sql "SELECT COUNT(*) FROM personal_access_tokens WHERE name LIKE 'medicion-%'") < PERSONAS )); then
  ( cd "$M/eventos-backend" && LOAD_TEST_ATTENDEES=$PERSONAS php artisan db:seed --class='Database\Seeders\LoadTestAttendeeSeeder' --force > /dev/null ) 9>&-
  sql "INSERT INTO personal_access_tokens (tokenable_type, tokenable_id, name, token, abilities, created_at, updated_at)
    SELECT CONCAT('App', CHAR(92), 'Models', CHAR(92), 'User'), u.id, CONCAT('medicion-', u.id),
           SHA2(CONCAT('medicion-', u.id, '-', REPEAT('0', 20)), 256), '[\"*\"]', NOW(), NOW()
    FROM users u WHERE u.email LIKE '%@loadtest.local'
      AND NOT EXISTS (SELECT 1 FROM personal_access_tokens t WHERE t.name = CONCAT('medicion-', u.id))
    ORDER BY u.id LIMIT $PERSONAS"
fi
EVENTO=$(sql "SELECT id FROM events ORDER BY id LIMIT 1")
SESION=$(sql "SELECT id FROM event_sessions WHERE event_id=$EVENTO AND status='live' ORDER BY id LIMIT 1")
T="$D/corrida"; rm -rf "$T"; mkdir -p "$T"
sed "s#/root/#$R/#g" "$D/carga/chat-escritores.js" > "$T/chat-escritores.js"; cp "$D/carga/chat-oyentes.js" "$T/"
cp "$M/eventos-backend/tests/load/hub.cjs" "$T/"
[ -d "$D/node_modules" ] || ( cd "$D" && npm i -s @microsoft/signalr@10.0.11 > /dev/null 2>&1 ) 9>&-
ln -s "$D/node_modules" "$T/node_modules"
sql "SET SESSION group_concat_max_len = 100000000; SELECT JSON_OBJECT('tokens', JSON_ARRAYAGG(JSON_OBJECT('token', CONCAT(t.id, '|', t.name, '-', REPEAT('0', 20)), 'attendeeId', a.id)))
     FROM personal_access_tokens t JOIN attendees a ON a.user_id = t.tokenable_id AND a.event_id = $EVENTO WHERE t.name LIKE 'medicion-%'" > "$T/tokens.json"
{ echo "agrupar cada $MS ms (0 = como hoy); evento $EVENTO, sesion $SESION; oyentes $OYENTES, escritores $ESCRITORES, ritmos $RITMOS (mensajes por segundo), $TRAMO s cada uno"
  echo "tokens $(python3 -c "import json; print(len(json.load(open('$T/tokens.json'))['tokens']))"); $(free -h | awk '/Mem:/ {print "RAM del MSI: " $2}'); $(nproc) hilos"; } | tee "$R/resumen.txt"
sql "DELETE FROM chat_messages WHERE room='chat:session:$SESION'" ; redis-cli -n 2 del "chat:history:session:$SESION" "chat:count:session:$SESION" > /dev/null

echo "== Oyentes"
ulimit -n 200000 2>/dev/null || ulimit -n 65535
TRAMOS=$(echo "$RITMOS" | tr ',' '\n' | wc -l)
MINUTOS=$(( (OYENTES / 100 + ESCRITORES / 100 + 10 + TRAMOS * TRAMO + 90) / 60 + 2 ))
POR=$(( (OYENTES + 2) / 3 )); OY=()
for k in 0 1 2; do
  ( cd "$T" && USERS=$POR OFFSET=$(( k * POR )) SALTO=$ESCRITORES MINUTOS=$MINUTOS SOCKET_URL=$API EVENT_ID=$EVENTO SESSION_ID=$SESION DIR="$R" exec node chat-oyentes.js > "$R/oyentes-$k.salida" 2>&1 ) 9>&- &
  OY+=($!)
done
con() { local t=0 n; for f in "$R"/oyentes-*.log; do n=$(tail -n 1 "$f" 2>/dev/null | awk '{print $2+0}'); t=$(( t + ${n:-0} )); done; echo "$t"; }
for _ in $(seq 1 180); do [ "$(con)" -ge "$OYENTES" ] && break; sleep 1; done
echo "oyentes conectados al empezar: $(con) de $OYENTES" | tee -a "$R/resumen.txt"

# El procesador de la Api cada 2 s: "epoch_ms segundos_de_cpu_acumulados".
( while kill -0 "$PID" 2>/dev/null; do echo "$(date +%s%3N) $(ps -o cputimes= -p "$PID" | tr -d ' ')"; sleep 2; done > "$R/cpu-api.log" ) 9>&- &
CPU=$!

echo "== Escritores: $RITMOS mensajes por segundo, $TRAMO s cada tramo"
( cd "$T" && WRITERS=$ESCRITORES RITMOS=$RITMOS TRAMO=$TRAMO SOCKET_URL=$API EVENT_ID=$EVENTO SESSION_ID=$SESION node chat-escritores.js > "$R/escritores.salida" 2>&1 ) 9>&-
sleep 30
echo "oyentes conectados al terminar: $(con) de $OYENTES" | tee -a "$R/resumen.txt"
kill "$CPU" "${OY[@]}" 2>/dev/null; wait 2>/dev/null
sleep 3
echo "guardados en la base: $(sql "SELECT COUNT(*) FROM chat_messages WHERE room='chat:session:$SESION'") mensajes; rebotes de limite: $(wc -l < "$R/t-chat-rebote.log")" | tee -a "$R/resumen.txt"
python3 "$D/chat-analiza.py" "$R" "$(( OYENTES + ESCRITORES ))" | tee -a "$R/resumen.txt"
sudo journalctl -u eventos-medicion-api --since "-15min" --no-pager 2>/dev/null | grep -ciE "exception|fail" | sed 's/^/lineas con error en el registro de la Api: /' | tee -a "$R/resumen.txt"
sql "DELETE FROM chat_messages WHERE room='chat:session:$SESION'"
sudo systemctl stop eventos-medicion-api 2>/dev/null || true
echo "Listo: $R/resumen.txt"
