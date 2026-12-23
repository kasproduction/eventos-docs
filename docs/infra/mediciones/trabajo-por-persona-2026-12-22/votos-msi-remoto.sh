#!/usr/bin/env bash
# La parte que corre EN el MSI (la lanza votos-msi.sh). Ver alla el uso.
set -uo pipefail
COMMIT="$1"; NOMBRE="$2"; PERSONAS="${PERSONAS:-1100}"; VOTOS="${VOTOS:-1000}"
M=/srv/eventos-medicion; D="$HOME/medicion-votos"; R="$D/$NOMBRE"; REPO="$HOME/Proyectos/eventos-api-dotnet"
API=http://127.0.0.1:8085
rm -rf "$R"; mkdir -p "$R"
. "$HOME/.eventos-contratos.env"
sql() { mysql -h127.0.0.1 -u"$CONTRATOS_DB_USER" -p"$CONTRATOS_DB_PASSWORD" eventos_medicion -N -e "$1" 2>/dev/null; }

exec 9>/tmp/eventos-msi.lock
echo "== Esperando el candado del MSI"; flock 9

echo "== C# en $COMMIT"
git -C "$REPO" fetch -q origin 9>&-
ARBOL="$D/arbol-$COMMIT"
[ -d "$ARBOL" ] || git -C "$REPO" worktree add -q --detach "$ARBOL" "$COMMIT" 9>&- || exit 1
git -C "$ARBOL" log --oneline -1 | tee "$R/resumen.txt"
if [ ! -f "$D/api-$COMMIT/Api.dll" ]; then
  MSBUILDDISABLENODEREUSE=1 DOTNET_CLI_USE_MSBUILD_SERVER=0 dotnet publish "$ARBOL/src/Api" -c Release -o "$D/api-$COMMIT" --nologo -v q -p:UseSharedCompilation=false 9>&- | tail -n 3
fi
sudo systemctl stop eventos-medicion-api 2>/dev/null || true
sudo systemctl reset-failed eventos-medicion-api 2>/dev/null || true
# Las mismas variables que scripts/preparar-medicion-msi.sh (produccion; la identidad guardada queda en lo que traiga ese commit).
sudo systemd-run --unit=eventos-medicion-api --uid="$USER" --working-directory="$D/api-$COMMIT" \
  -E App__Env=production -E ASPNETCORE_URLS=http://127.0.0.1:8085 -E Logging__LogLevel__Default=Warning \
  -E "ConnectionStrings__MySql=Server=127.0.0.1;Port=3306;Database=eventos_medicion;User=$CONTRATOS_DB_USER;Password=$CONTRATOS_DB_PASSWORD" \
  -E ConnectionStrings__Redis=127.0.0.1:6379 -E Puerta__PublicReadPorMinuto=1000000 -E App__QrSecret=secreto_qr_solo_para_las_pruebas_0001 \
  -E "Almacen__RutaPublica=$M/eventos-backend/storage/app/public" -E "Almacen__RutaPrivada=$M/eventos-backend/storage/app/private" \
  /usr/bin/dotnet "$D/api-$COMMIT/Api.dll" > /dev/null 9>&-
for _ in $(seq 1 60); do curl -sf -o /dev/null "$API/api/v1/health" && break; sleep 1; done
curl -sf -o /dev/null "$API/api/v1/health" || { echo "La Api no arranco"; sudo journalctl -u eventos-medicion-api -n 30 --no-pager; exit 1; }

echo "== Personas y tokens"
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
read -r ENCUESTA PREGUNTA OPCION OTRA < <(sql "SELECT p.id, q.id, MIN(o.id), MAX(o.id) FROM live_polls p JOIN live_poll_questions q ON q.poll_id=p.id
  JOIN live_poll_options o ON o.question_id=q.id WHERE p.event_id=$EVENTO AND p.status='active' GROUP BY p.id, q.id ORDER BY p.id, q.id LIMIT 1")
T="$D/corrida"; rm -rf "$T"; mkdir -p "$T"
sed "s#/root/#$R/#g" "$D/carga/rafaga.js" > "$T/rafaga.js"; sed "s#/root/#$R/#g" "$D/carga/tiempo-real.js" > "$T/tiempo-real.js"
cp "$M/eventos-backend/tests/load/hub.cjs" "$T/"
[ -d "$D/node_modules" ] || ( cd "$D" && npm i -s @microsoft/signalr@10.0.11 > /dev/null 2>&1 ) 9>&-
ln -s "$D/node_modules" "$T/node_modules"
sql "SELECT JSON_OBJECT('tokens', JSON_ARRAYAGG(JSON_OBJECT('token', CONCAT(t.id, '|', t.name, '-', REPEAT('0', 20)), 'attendeeId', a.id)))
     FROM personal_access_tokens t JOIN attendees a ON a.user_id = t.tokenable_id AND a.event_id = $EVENTO WHERE t.name LIKE 'medicion-%'" > "$T/tokens.json"
echo "evento $EVENTO, sesion $SESION, encuesta $ENCUESTA (pregunta $PREGUNTA, opciones $OPCION y $OTRA), tokens $(python3 -c "import json; print(len(json.load(open('$T/tokens.json'))['tokens']))")" | tee -a "$R/resumen.txt"
free -h | awk '/Mem:/ {print "RAM del MSI: " $2}' | tee -a "$R/resumen.txt"

echo "== $VOTOS conectados y 100 escribiendo en el chat (10 mensajes por segundo entre todas)"
ulimit -n 200000 2>/dev/null || ulimit -n 65535
( cd "$T" && USERS=$VOTOS WRITERS=100 RITMO_CHAT=10 MINUTOS=6 SOCKET_URL=$API EVENT_ID=$EVENTO SESSION_ID=$SESION exec node tiempo-real.js > "$R/rt.log" 2>&1 ) 9>&- &
RT=$!
for _ in $(seq 1 120); do
  [ "$(tail -n 1 "$R/t-rt-con.log" 2>/dev/null | awk '{print $2}')" = "$VOTOS" ] && break; sleep 1
done
echo "conectadas al empezar: $(tail -n 1 "$R/t-rt-con.log" | awk '{print $2}')" | tee -a "$R/resumen.txt"
sleep 10

rafaga() { # nombre cuerpo
  local desde; desde=$(date '+%Y-%m-%d %H:%M:%S')
  ( cd "$T" && API_URL=$API/api/v1 USERS=$VOTOS SEGUNDOS=0 RUTA="/events/polls/$ENCUESTA/vote" CUERPO="$2" node rafaga.js > "$R/rafaga-$1.log" 2>&1 ) 9>&-
  mv "$R/t-rafaga.jsonl" "$R/rafaga-$1.jsonl"; sleep 5
  python3 - "$R/rafaga-$1.jsonl" "$1" "$(sql "SELECT COUNT(*), COUNT(DISTINCT attendee_id) FROM live_poll_votes WHERE poll_id=$ENCUESTA" | tr '\t' ' ')" \
    "$(sudo journalctl -u eventos-medicion-api --since "$desde" --no-pager 2>/dev/null | grep -ci deadlock)" <<'PY' | tee -a "$R/resumen.txt"
import sys
f = [l.strip().split(',') for l in open(sys.argv[1]) if l.strip()]
ms = sorted(int(x[1]) for x in f); c = {}
for x in f: c[x[2]] = c.get(x[2], 0) + 1
filas, personas = sys.argv[3].split()
print(f"{sys.argv[2]}: {len(f)} votos, codigos {dict(sorted(c.items()))}, p50 {ms[len(ms)//2]} ms, p95 {ms[int(len(ms)*.95)]} ms, max {ms[-1]} ms; "
      f"guardados {filas} filas de {personas} personas; 'deadlock' en el registro de la Api: {sys.argv[4]} lineas")
PY
}
sql "DELETE FROM live_poll_votes WHERE poll_id=$ENCUESTA"
rafaga 1-sin-votos "{\"question_id\":$PREGUNTA,\"option_ids\":[$OPCION]}"
sleep 65   # el limite api es por persona y por minuto; y que la identidad no cambie la segunda
rafaga 2-cambian-el-voto "{\"question_id\":$PREGUNTA,\"option_ids\":[$OTRA]}"
sleep 65
sql "DELETE FROM live_poll_votes WHERE poll_id=$ENCUESTA"
rafaga 3-sin-votos "{\"question_id\":$PREGUNTA,\"option_ids\":[$OPCION]}"
echo "conectadas al terminar: $(tail -n 1 "$R/t-rt-con.log" | awk '{print $2}')" | tee -a "$R/resumen.txt"

kill "$RT" 2>/dev/null; wait "$RT" 2>/dev/null
sql "DELETE FROM live_poll_votes WHERE poll_id=$ENCUESTA"
sudo systemctl stop eventos-medicion-api 2>/dev/null || true
echo "Listo: $R/resumen.txt"
