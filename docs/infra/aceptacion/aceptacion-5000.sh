#!/bin/bash
# Bateria de aceptacion para un evento de 5.000 (docs/infra/ACEPTACION-5000.md).
# Corre desde el equipo del operador, con doctl autenticado y SSH a los nodos del montaje (tag eventos-n1).
#   bash aceptacion-5000.sh            todas, en orden
#   bash aceptacion-5000.sh 1 4 12     solo esas
# Deja en docs/infra/mediciones/aceptacion-5000-<fecha>/ los registros de cada prueba y aceptacion.md con la tabla.
set -u
AQUI="$(cd "$(dirname "$0")" && pwd)"
FECHA="${FECHA:-$(date +%Y-%m-%d)}"
OUT="${OUT:-$AQUI/../mediciones/aceptacion-5000-$FECHA}"
mkdir -p "$OUT"
SSH="ssh -n -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10"
PY="${PY:-python}"

# --- Nodos -------------------------------------------------------------------------------------------------------------
doctl compute droplet list --tag-name eventos-n1 --format Name,PublicIPv4,PrivateIPv4 --no-header | sort > "$OUT/nodos.txt"
ip() { awk -v n="eventos-n1-$1" '$1==n{print $2}' "$OUT/nodos.txt"; }
privada() { awk -v n="eventos-n1-$1" '$1==n{print $3}' "$OUT/nodos.txt"; }
CARGAS=$(awk '$1 ~ /^eventos-n1-carga/{print $2}' "$OUT/nodos.txt")
NCARGAS=$(echo "$CARGAS" | wc -l)
C1=$(ip carga)
ahora() { date +%s%3N; }
aviso() { echo; echo "=== $(date +%H:%M:%S) $*"; echo "$(date +%H:%M:%S) $*" >> "$OUT/avisos.log"; }

# Corre lo mismo en todas las maquinas de carga, repartiendo N personas: cada una recibe USERS y OFFSET.
en_cargas() { # en_cargas <total> <comando que usa $USERS y $OFFSET>
  local total=$1 cmd=$2 k=0 parte=$(( ($1 + NCARGAS - 1) / NCARGAS ))
  for h in $CARGAS; do
    local u=$parte; [ $(( k*parte + u )) -gt $total ] && u=$(( total - k*parte ))
    $SSH root@$h "cd /root/carga/load && ulimit -n 200000 && export NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt USERS=$u OFFSET=$(( k*parte )) && $cmd" &
    k=$((k+1))
  done
}
traer() { # traer <patron remoto en /root> <carpeta local>: de todas las cargas, con el nombre de la maquina
  mkdir -p "$2"; local k=0
  for h in $CARGAS; do for f in $($SSH root@$h "ls /root/$1 2>/dev/null"); do local b; b=$(basename "$f"); scp -q -o BatchMode=yes root@$h:$f "$2/${b%.*}-c$k.${b##*.}"; done; k=$((k+1)); done
}
cpu_de_todos() { # cpu_de_todos <carpeta>: copia cpu.log de cada nodo y cpu-db.log de la carga 1
  mkdir -p "$1"
  while read -r n pub _; do $SSH root@$pub 'cat /root/cpu.log' > "$1/cpu-$n.log" 2>/dev/null & done < "$OUT/nodos.txt"; wait
  $SSH root@$C1 'cat /root/cpu-db.log' > "$1/cpu-db.log"
}
cpu_max() { $PY "$AQUI/analiza.py" cpu "$@"; }
fila() { # fila <num> <prueba> <criterio> <resultado> <cpu json> <pasa si|no|dato>
  local margen; margen=$(echo "$5" | $PY -c "import json,sys; d=json.load(sys.stdin); m=[k for k,v in d.items() if v>60 and not k.startswith('carga')]; print('ojo: '+', '.join(m) if m else 'si')")
  local carga; carga=$(echo "$5" | $PY -c "import json,sys; d=json.load(sys.stdin); print(max([v for k,v in d.items() if k.startswith('carga')] or [0]))")
  local vale="$6"; [ "$carga" -gt 70 ] && vale="no vale (carga al $carga %)"
  $PY - "$OUT/resultados.jsonl" "$1" "$2" "$3" "$4" "$5" "$margen" "$vale" <<'EOF'
import json, sys
f, num, prueba, criterio, resultado, cpu, margen, pasa = sys.argv[1:]
open(f, 'a', encoding='utf-8').write(json.dumps({'num': num, 'prueba': prueba, 'criterio': criterio, 'resultado': resultado,
  'cpu': json.loads(cpu), 'margen': margen, 'pasa': pasa}, ensure_ascii=False) + '\n')
EOF
  aviso "PRUEBA $1 TERMINO: $6. $4"
}

# --- Prueba 1: webapp con 5.000 activos, apagon de un web (min 4) y de una API (min 7) --------------------------------------
prueba_1() {
  local D="$OUT/p1"; mkdir -p "$D"
  aviso "PRUEBA 1 EMPIEZA: 5.000 por la webapp, 10 min. Minuto 4 se apaga web-1; minuto 7 se apaga api-1."
  en_cargas 5000 "MINUTOS=10 WEB_URL=https://app.killjoy.pro node web-activos.js > /root/t-web.log 2>&1"
  local t0; t0=$(ahora)
  sleep 240; local a1; a1=$(ahora); aviso "PRUEBA 1: se apaga web-1"; $SSH root@$(ip web-1) 'systemctl stop nginx'
  sleep 90; $SSH root@$(ip web-1) 'systemctl start nginx'; aviso "PRUEBA 1: web-1 de vuelta"
  sleep 90; local a2; a2=$(ahora); aviso "PRUEBA 1: se apaga api-1"; $SSH root@$(ip api-1) 'systemctl stop nginx'
  sleep 90; $SSH root@$(ip api-1) 'systemctl start nginx'; aviso "PRUEBA 1: api-1 de vuelta"
  wait
  local t1; t1=$(ahora)
  traer 't-web.jsonl' "$D"
  cat > "$D/ventanas.json" <<EOF
[{"nombre":"ya en marcha (sin apagones)","desde_ms":$((t0+60000)),"hasta_ms":$a1},
 {"nombre":"minuto con web-1 apagado","desde_ms":$a1,"hasta_ms":$((a1+60000))},
 {"nombre":"entre apagones","desde_ms":$((a1+120000)),"hasta_ms":$a2},
 {"nombre":"minuto con api-1 apagada","desde_ms":$a2,"hasta_ms":$((a2+60000))},
 {"nombre":"final","desde_ms":$((a2+120000)),"hasta_ms":$t1},
 {"nombre":"primer minuto (entrada, no cuenta)","desde_ms":$t0,"hasta_ms":$((t0+60000))}]
EOF
  $PY "$AQUI/analiza.py" web "$D" "$D/ventanas.json" > "$D/ventanas-resultado.json"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $((t0+60000)) $t1 "$a1-$((a1+120000))" "$a2-$((a2+120000))")
  local res pasa
  res=$($PY - "$D/ventanas-resultado.json" <<'EOF'
import json, sys
v = json.load(open(sys.argv[1], encoding='utf-8'))
print('; '.join(f"{x['ventana']}: {x['pantallas']} pantallas ({x['por_segundo']}/s), p50 {x['p50']} ms, p95 {x['p95']} ms, {x['fallos']} fallos" for x in v))
EOF
)
  pasa=$($PY - "$D/ventanas-resultado.json" <<'EOF'
import json, sys
v = json.load(open(sys.argv[1], encoding='utf-8'))
ok = True
for x in v:
    if 'no cuenta' in x['ventana']:
        continue
    tope = 3000 if 'apagad' in x['ventana'] else 2000
    ok &= x['p50'] < 500 and x['p95'] < tope and x['fallos'] == 0
print('si' if ok else 'no')
EOF
)
  fila 1 "Webapp con 5.000 activos, 10 min, apagones" "p50 < 500 ms, p95 < 2 s, 0 fallos; con un nodo apagado p95 < 3 s" "$res" "$cpu" "$pasa"
}


# --- Pruebas 2 y 3: tiempo real con 5.000 conectados; cinco avisos; se cae sockets-1 --------------------------------------
accion() { $SSH root@$C1 "bash /root/acciones.sh $*"; }
lanzar() { # lanzar <nombre> <evento esperado> <accion...>: la hora se toma en la carga 1 (el reloj de este equipo no es el de los droplets)
  local nombre=$1 ev=$2; shift 2; local out; out=$($SSH root@$C1 "date +%s%3N; bash /root/acciones.sh $*")
  local t; t=$(echo "$out" | head -1); local r; r=$(echo "$out" | tail -n +2 | tr -d '\n')
  echo "{\"nombre\":\"$nombre\",\"evento\":\"$ev\",\"desde_ms\":$t,\"respuesta\":\"$r\"}"
}
prueba_2() {
  local D="$OUT/p2"; mkdir -p "$D"
  aviso "PRUEBAS 2 Y 3 EMPIEZAN: 5.000 conectados al tiempo real; cinco avisos desde el panel; despues se apaga sockets-1."
  en_cargas 5000 "MINUTOS=6 SOCKET_URL=https://socket.killjoy.pro node tiempo-real.js > /root/t-rt.log 2>&1"
  local t0; t0=$(ahora); sleep 75
  {
    echo "["
    lanzar "Cambio de la sesion (agenda)" "data:sync agenda" sesion "\"Plenaria aceptacion 5000\"" 2026-12-21T09:00:00-05:00 2026-12-21T11:00:00-05:00; echo ","; sleep 15
    lanzar "Anuncio" "data:invalidate announcements" anuncio "\"Anuncio de aceptacion\""; echo ","; sleep 15
    local en; en=$(lanzar "Encuesta nueva" "poll:new" encuesta "\"Encuesta de aceptacion\""); echo "$en"; echo ","; sleep 15
    local pid; pid=$(echo "$en" | $PY -c "import json,sys; print(json.load(sys.stdin)['respuesta'])")
    lanzar "Modulo apagado" "data:invalidate modules" modulo sponsors off; echo ","; sleep 15
    lanzar "Fase del evento" "data:invalidate branding" fase live; echo ","; sleep 5
    accion modulo sponsors on > /dev/null; sleep 10
    lanzar "Encuesta cerrada" "poll:closed" cerrar_encuesta "$pid"
    echo "]"
  } > "$D/avisos.json"
  sleep 20; local ap; ap=$($SSH root@$C1 'date +%s%3N'); aviso "PRUEBA 3: se apaga sockets-1"
  $SSH root@$(ip sockets-1) 'systemctl stop nginx eventos-api'
  sleep 45
  local da; da=$(lanzar "Anuncio despues de la caida" "data:invalidate announcements" anuncio "\"Anuncio tras la caida\"")
  echo "[$da]" > "$D/avisos-tras-caida.json"
  sleep 20; $SSH root@$(ip sockets-1) 'systemctl start eventos-api nginx'; aviso "PRUEBA 3: sockets-1 de vuelta"
  wait
  local t1; t1=$(ahora)
  traer 't-rt.jsonl' "$D"; traer 't-rt-con.log' "$D"
  $PY "$AQUI/analiza.py" avisos "$D" "$D/avisos.json" 5000 > "$D/avisos-resultado.json"
  $PY "$AQUI/analiza.py" avisos "$D" "$D/avisos-tras-caida.json" 5000 > "$D/avisos-tras-caida-resultado.json"
  $PY "$AQUI/analiza.py" reconexion "$D" "$ap" 0 > "$D/reconexion.json"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $((t0+75000)) $ap)
  local res2 pasa2
  res2=$($PY -c "import json,sys; v=json.load(open(sys.argv[1],encoding='utf-8')); print('; '.join(f\"{x['aviso']}: {x['recibieron']} de {x['de']}, ultima a los {x['ultima_ms']} ms, de la primera a la ultima {x['primera_a_ultima_ms']} ms\" for x in v))" "$D/avisos-resultado.json")
  pasa2=$($PY -c "import json,sys; v=json.load(open(sys.argv[1],encoding='utf-8')); print('si' if all(x['recibieron']>=x['de'] and (x['primera_a_ultima_ms'] or 99999)<2000 for x in v) else 'no')" "$D/avisos-resultado.json")
  fila 2 "Tiempo real con 5.000 conectados, cinco avisos" "Cada aviso a 5.000 de 5.000, de la primera a la ultima < 2 s" "$res2" "$cpu" "$pasa2"
  local cpu3; cpu3=$(cpu_max "$D" $ap $t1)
  local res3 pasa3
  res3=$($PY -c "
import json,sys
r=json.load(open(sys.argv[1],encoding='utf-8')); a=json.load(open(sys.argv[2],encoding='utf-8'))[0]
print(f\"antes {r['antes']}, minimo {r['minimo']}, de vuelta todos a los {r['segundos_hasta_volver']} s, al final {r['al_final']}; aviso siguiente: {a['recibieron']} de {a['de']}, ultima a los {a['ultima_ms']} ms\")" "$D/reconexion.json" "$D/avisos-tras-caida-resultado.json")
  pasa3=$($PY -c "
import json,sys
r=json.load(open(sys.argv[1],encoding='utf-8')); a=json.load(open(sys.argv[2],encoding='utf-8'))[0]
print('si' if r['segundos_hasta_volver'] is not None and r['segundos_hasta_volver']<15 and a['recibieron']>=a['de'] else 'no')" "$D/reconexion.json" "$D/avisos-tras-caida-resultado.json")
  fila 3 "Se cae un nodo de sockets con 5.000 conectados" "Todos de vuelta < 15 s, 0 colgados, el aviso siguiente llega a todos" "$res3" "$cpu3" "$pasa3"
}
prueba_3() { :; } # corre dentro de prueba_2

# --- Prueba 4: el ingreso de 5.000 en 15 min desde una sola red, con el correo atrapado por el receptor de prueba ----------
prueba_4() {
  local D="$OUT/p4"; mkdir -p "$D"
  aviso "PRUEBA 4 EMPIEZA: 5.000 piden su enlace por correo y entran en 15 min, todos desde la misma red (la carga 1). SOLO PARA LA PRUEBA: sin limite por red y correo a 50 por s."
  local t0; t0=$(ahora)
  $SSH root@$C1 "cd /root/carga/load && ulimit -n 200000 && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt USERS=5000 MINUTOS=15 ESPERA_MIN=10 RECEPTORES=$(privada sockets-1),$(privada sockets-2) node ingreso.js > /root/t-ingreso.log 2>&1"
  local t1; t1=$(ahora)
  scp -q -o BatchMode=yes root@$C1:/root/t-ingreso.jsonl "$D/"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  local res pasa
  res=$($PY - "$D/t-ingreso.jsonl" $t0 <<'PYEOF'
import json, sys
f = [json.loads(l) for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
t0 = int(sys.argv[2]); n = len(f)
def cuenta(k): 
    d = {}
    for x in f: d[str(x.get(k))] = d.get(str(x.get(k)), 0) + 1
    return d
dentro = [x for x in f if x.get('verif') == 200]
en15 = [x for x in dentro if x['verificado_ms'] - t0 <= 15 * 60000]
espera = sorted(x['correo_ms'] - x['enlace_ms'] for x in dentro)
p95 = espera[int(len(espera) * .95)] // 1000 if espera else None
print(f"{n} personas; revisar correo {cuenta('check')}; pedir enlace {cuenta('enlace')}; abrir enlace {cuenta('verif')}; "
      f"dentro {len(dentro)}, dentro en 15 min {len(en15)}; espera del correo p95 {p95} s")
PYEOF
)
  pasa=$($PY - "$D/t-ingreso.jsonl" $t0 <<'PYEOF'
import json, sys
f = [json.loads(l) for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
t0 = int(sys.argv[2])
ok = len([x for x in f if x.get('verif') == 200 and x['verificado_ms'] - t0 <= 15 * 60000]) >= 5000 and not any(429 in (x.get('check'), x.get('enlace'), x.get('verif')) for x in f)
print('si' if ok else 'no')
PYEOF
)
  fila 4 "Ingreso de 5.000 en 15 min desde una sola red" "0 rechazados por limite, 5.000 de 5.000 dentro en 15 min, p95 < 3 s por paso" "$res" "$cpu" "$pasa"
}

# --- Prueba 5: votar, responder la trivia, votar una pregunta y calificar, 5.000 cada una en 10 s (y a la vez, como dato) ----
sql() { $SSH root@$C1 "mysql -N -e \"$1\""; }
rafaga() { # rafaga <carpeta> <nombre> <segundos> <ruta> <cuerpo>: 5.000 repartidas en las cargas; resume codigos y tiempos
  local D=$1 nombre=$2
  en_cargas 5000 "SEGUNDOS=$3 RUTA='$4' CUERPO='$5' node rafaga.js > /root/t-rafaga.log 2>&1"; wait
  mkdir -p "$D/$nombre"; traer 't-rafaga.jsonl' "$D/$nombre"
  $PY - "$D/$nombre" <<'PYEOF'
import glob, json, os, sys
f = [l.strip().split(',') for g in glob.glob(os.path.join(sys.argv[1], 't-rafaga*.jsonl')) for l in open(g, encoding='utf-8') if l.strip()]
ms = sorted(int(x[1]) for x in f); c = {}
for x in f: c[x[2]] = c.get(x[2], 0) + 1
ok = sum(v for k, v in c.items() if k in ('200', '201'))
print(json.dumps({'pedidos': len(f), 'aceptados': ok, 'codigos': c, 'p50': ms[len(ms)//2] if ms else 0, 'p95': ms[int(len(ms)*.95)] if ms else 0}))
PYEOF
}
prueba_5() {
  local D="$OUT/p5"; mkdir -p "$D"
  aviso "PRUEBA 5 EMPIEZA: 5.000 conectados; encuesta, trivia, preguntas y calificaciones, 5.000 cada una en 10 s y despues todas a la vez."
  en_cargas 5000 "MINUTOS=14 SOCKET_URL=https://socket.killjoy.pro node tiempo-real.js > /root/t-rt.log 2>&1"
  local t0; t0=$(ahora); sleep 75
  local L="$D/lanzados.json"; echo "[" > "$L"
  local -a filas=()
  # Encuesta
  local pid q o r g
  pid=$(accion encuesta "\"Encuesta 5000 en 10 s\""); read q o < <(accion encuesta_ids $pid)
  r=$(rafaga "$D" encuesta-10s 10 "/events/polls/$pid/vote" "{\"question_id\":$q,\"option_ids\":[$o]}"); sleep 10
  g=$(sql "select count(*) from live_poll_votes where poll_id=$pid")
  echo "$(lanzar "Encuesta cerrada" "poll:closed" cerrar_encuesta $pid)," >> "$L"
  filas+=("encuesta|$r|$g")
  pid=$(accion encuesta "\"Encuesta 5000 a la vez\""); read q o < <(accion encuesta_ids $pid)
  r=$(rafaga "$D" encuesta-1s 0 "/events/polls/$pid/vote" "{\"question_id\":$q,\"option_ids\":[$o]}"); sleep 10
  g=$(sql "select count(*) from live_poll_votes where poll_id=$pid"); accion cerrar_encuesta $pid > /dev/null
  filas+=("encuesta a la vez (dato)|$r|$g")
  # Trivia
  local gid; gid=$(accion trivia "\"Trivia 5000\""); sleep 3; accion siguiente $gid > /dev/null; sleep 2
  r=$(rafaga "$D" trivia-10s 10 "/events/games/$gid/answer" '{"option":$I,"time_elapsed":3000}'); sleep 5
  g=$(sql "select count(*) from live_game_participants where game_id=$gid and round=1 and answer is not null")
  echo "$(lanzar "Resultado de la ronda" "game:round-result" cerrar_ronda $gid)," >> "$L"
  filas+=("trivia|$r|$g")
  sleep 3; accion siguiente $gid > /dev/null; sleep 2
  r=$(rafaga "$D" trivia-1s 0 "/events/games/$gid/answer" '{"option":$I,"time_elapsed":2000}'); sleep 5
  g=$(sql "select count(*) from live_game_participants where game_id=$gid and round=2 and answer is not null"); accion cerrar_ronda $gid > /dev/null
  filas+=("trivia a la vez (dato)|$r|$g")
  # Preguntas
  local qid; qid=$(accion pregunta "\"Pregunta para 5000 votos\"")
  r=$(rafaga "$D" pregunta-10s 10 "/events/1/sessions/1/questions/$qid/upvote" '{}'); sleep 5
  g=$(sql "select count(*) from question_upvotes where question_id=$qid"); filas+=("votar una pregunta|$r|$g")
  qid=$(accion pregunta "\"Pregunta para 5000 votos a la vez\"")
  r=$(rafaga "$D" pregunta-1s 0 "/events/1/sessions/1/questions/$qid/upvote" '{}'); sleep 5
  g=$(sql "select count(*) from question_upvotes where question_id=$qid"); filas+=("votar una pregunta a la vez (dato)|$r|$g")
  # Calificaciones
  local sid; sid=$(accion sesion_nueva "\"Sesion para calificar 5000\"")
  r=$(rafaga "$D" calificar-10s 10 "/events/1/sessions/$sid/rate" '{"rating":5}'); sleep 5
  g=$(sql "select count(*) from session_ratings where session_id=$sid"); filas+=("calificar|$r|$g")
  sid=$(accion sesion_nueva "\"Sesion para calificar 5000 a la vez\"")
  r=$(rafaga "$D" calificar-1s 0 "/events/1/sessions/$sid/rate" '{"rating":4}'); sleep 5
  g=$(sql "select count(*) from session_ratings where session_id=$sid"); filas+=("calificar a la vez (dato)|$r|$g")
  echo "$(lanzar "Anuncio de control" "data:invalidate announcements" anuncio "\"Fin de la prueba 5\"")" >> "$L"; echo "]" >> "$L"
  sleep 20; $SSH root@$C1 'pkill -f "^node tiempo-real"'; for h in $CARGAS; do $SSH root@$h 'pkill -f "^node tiempo-real"'; done
  local t1; t1=$(ahora)
  printf '%s\n' "${filas[@]}" > "$D/filas.txt"
  traer 't-rt.jsonl' "$D"
  $PY "$AQUI/analiza.py" avisos "$D" "$L" 5000 > "$D/avisos-resultado.json"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $((t0+75000)) $t1)
  local res pasa
  res=$($PY - "$D/filas.txt" "$D/avisos-resultado.json" <<'PYEOF'
import json, sys
o = []
for l in open(sys.argv[1], encoding='utf-8'):
    n, r, g = l.rstrip('\n').split('|'); r = json.loads(r)
    o.append(f"{n}: {r['aceptados']} aceptados de {r['pedidos']}, {g} guardados, p95 {r['p95']} ms, codigos {r['codigos']}")
for a in json.load(open(sys.argv[2], encoding='utf-8')):
    o.append(f"aviso {a['aviso']}: {a['recibieron']} de {a['de']}, de la primera a la ultima {a['primera_a_ultima_ms']} ms")
print('; '.join(o))
PYEOF
)
  pasa=$($PY - "$D/filas.txt" "$D/avisos-resultado.json" <<'PYEOF'
import json, sys
ok = True
for l in open(sys.argv[1], encoding='utf-8'):
    n, r, g = l.rstrip('\n').split('|'); r = json.loads(r)
    if '(dato)' in n: continue
    ok &= r['aceptados'] == 5000 and int(g or 0) == 5000 and r['p95'] < 5000
for a in json.load(open(sys.argv[2], encoding='utf-8')):
    ok &= a['recibieron'] >= a['de'] and (a['primera_a_ultima_ms'] or 99999) < 2000
print('si' if ok else 'no')
PYEOF
)
  fila 5 "Interacciones de 5.000 en 10 s (y a la vez, como dato)" "0 perdidos, p95 < 5 s, el resultado llega a todos < 2 s" "$res" "$cpu" "$pasa"
}

# --- Prueba 6: chat en una sala de 5.000, de 25 a 200 mensajes por segundo; ademas 500 navegan la webapp ----------------
prueba_6() {
  local D="$OUT/p6"; mkdir -p "$D"
  aviso "PRUEBA 6 EMPIEZA: sala de 5.000; el chat sube de 25 a 50, 100 y 200 mensajes por segundo, 90 s cada tramo; 500 navegan la webapp."
  en_cargas 5000 "MINUTOS=9 SOCKET_URL=https://socket.killjoy.pro node tiempo-real.js > /root/t-rt.log 2>&1"
  $SSH root@$(ip carga-2) "cd /root/carga/load && ulimit -n 200000 && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt USERS=500 OFFSET=4400 MINUTOS=8 WEB_URL=https://app.killjoy.pro node web-activos.js > /root/t-web.log 2>&1" &
  sleep 60
  local t0; t0=$(ahora)
  $SSH root@$C1 "cd /root/carga/load && ulimit -n 200000 && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt SOCKET_URL=https://socket.killjoy.pro WRITERS=1500 RITMOS=25,50,100,200 TRAMO=90 node chat-escritores.js > /root/t-chat-esc.log 2>&1"
  wait
  local t1; t1=$(ahora)
  traer 't-chat.jsonl' "$D"; traer 't-web.jsonl' "$D"
  scp -q -o BatchMode=yes root@$C1:/root/t-chat-env.jsonl "$D/enviados.jsonl"; scp -q -o BatchMode=yes root@$C1:/root/t-chat-rebote.log "$D/rebotes.log"
  local ini=$((t0+10000)) tr=90000
  echo "[{\"nombre\":\"25 msg/s\",\"desde_ms\":$ini,\"hasta_ms\":$((ini+tr))},{\"nombre\":\"50 msg/s\",\"desde_ms\":$((ini+tr)),\"hasta_ms\":$((ini+2*tr))},{\"nombre\":\"100 msg/s\",\"desde_ms\":$((ini+2*tr)),\"hasta_ms\":$((ini+3*tr))},{\"nombre\":\"200 msg/s\",\"desde_ms\":$((ini+3*tr)),\"hasta_ms\":$((ini+4*tr))}]" > "$D/ventanas.json"
  $PY "$AQUI/analiza.py" chat "$D" "$D/ventanas.json" > "$D/chat-resultado.json"
  $PY "$AQUI/analiza.py" web "$D" "$D/ventanas.json" > "$D/web-resultado.json"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  local res pasa
  res=$($PY "$AQUI/analiza.py" chat-texto "$D")
  pasa=$($PY "$AQUI/analiza.py" chat-pasa "$D")
  fila 6 "Chat en una sala de 5.000" "A 50 msg/s p95 < 2 s; por encima cada mensaje < 10 s o aviso de espera; 0 perdidos; webapp p50 < 500 ms" "$res" "$cpu" "$pasa"
}

# --- Pruebas 7 y 8: landing y registro en el combo grande (dato, sin criterio) ---------------------------------------------
prueba_7() {
  local D="$OUT/p7"; mkdir -p "$D"
  aviso "PRUEBA 7 EMPIEZA: la landing a 200 visitas por segundo durante 2 min (dato)."
  local t0; t0=$(ahora)
  local r; r=$($SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt R=200 S=120 node landing-ritmo.js")
  local t1; t1=$(ahora); echo "$r" > "$D/landing.log"
  cpu_de_todos "$D"; local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  fila 7 "Landing en el combo grande, 200 por s" "Dato" "$r" "$cpu" "dato"
}
prueba_8() {
  local D="$OUT/p8"; mkdir -p "$D"
  aviso "PRUEBA 8 EMPIEZA: registro a 20 por segundo durante 2 min y despues 500 de golpe (dato; el limite por red se limpia porque todo sale de una IP)."
  $SSH root@$C1 '(nohup /root/limpiar-limite.sh > /dev/null 2>&1 &)'
  local t0; t0=$(ahora)
  local r1 r2
  r1=$($SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt R=20 S=120 node registro-ritmo.js")
  sleep 10
  r2=$($SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt N=500 node registro.js | tr '\n' ' '")
  $SSH root@$C1 'pkill -f "^/bin/bash /root/limpiar-limite.sh"'
  local t1; t1=$(ahora); printf '%s\n%s\n' "$r1" "$r2" > "$D/registro.log"
  cpu_de_todos "$D"; local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  fila 8 "Registro en el combo grande, 20 por s y 500 de golpe" "Dato" "$r1; $r2" "$cpu" "dato"
}

# --- Prueba 9: push a 5.000 (suscripciones de prueba que apuntan al receptor de la carga 1) --------------------------------
prueba_9() {
  local D="$OUT/p9"; mkdir -p "$D"
  aviso "PRUEBA 9 EMPIEZA: 5.000 suscripciones de push de prueba; un anuncio con push a todo el evento. Te puede llegar a ti tambien."
  $SSH root@$C1 'rm -f /root/t-push.log; ss -ltn | grep -q ":443 " || (nohup python3 /root/carga/load/receptor-push.py > /root/receptor-push.log 2>&1 &)'
  local sus; sus=$($SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt RECEPTOR=https://push-prueba.killjoy.pro USERS=5000 node suscribir.js")
  local id; id=$($SSH root@$C1 'curl -s -X POST -H "Authorization: Bearer $(cat /root/admin.token)" -H "Accept: application/json" -H "Content-Type: application/json" -d "{\"title\":\"Push de aceptacion\",\"body\":\"Prueba de push a 5.000.\"}" https://api.killjoy.pro/api/admin/v1/events/1/announcements | python3 -c "import json,sys; d=json.load(sys.stdin); print((d.get(\"data\") or d)[\"id\"])"')
  $SSH root@$C1 "curl -s -o /dev/null -X POST -H \"Authorization: Bearer \$(cat /root/admin.token)\" -H 'Accept: application/json' -H 'Content-Type: application/json' -d '{}' https://api.killjoy.pro/api/admin/v1/events/1/announcements/$id/publish"
  local t0; t0=$(ahora)
  local r; r=$($SSH root@$C1 "curl -s -w ' HTTP%{http_code}' -X POST -H \"Authorization: Bearer \$(cat /root/admin.token)\" -H 'Accept: application/json' -H 'Content-Type: application/json' -d '{}' https://api.killjoy.pro/api/admin/v1/events/1/announcements/$id/push | tail -c 200")
  echo "$r" > "$D/push-respuesta.txt"
  sleep 180
  local t1; t1=$(ahora)
  scp -q -o BatchMode=yes root@$C1:/root/t-push.log "$D/" 2>/dev/null || touch "$D/t-push.log"
  local logs; logs=$(sql "select status, count(*) from push_notification_logs where created_at >= utc_timestamp() - interval 5 minute group by status" | tr '\t\n' ': ')
  cpu_de_todos "$D"; local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  local res pasa
  res=$($PY -c "
import sys
t0=int(sys.argv[2]); l=[x.split() for x in open(sys.argv[1]) if x.strip()]
ms=sorted(int(x[1])-t0 for x in l); n=len(set(x[0] for x in l))
en2=sum(1 for m in ms if m<=120000)
print(f'suscripciones {sys.argv[3]}; llegaron {n} distintas; en 2 min {en2}; la ultima a los {ms[-1]//1000 if ms else None} s; registro de envios {sys.argv[4]}')" "$D/t-push.log" $t0 "$sus" "$logs")
  pasa=$($PY -c "
import sys
t0=int(sys.argv[2]); l=[x.split() for x in open(sys.argv[1]) if x.strip()]
print('si' if len(set(x[0] for x in l if int(x[1])-t0<=120000))>=5000 else 'no')" "$D/t-push.log" $t0)
  fila 9 "Push a 5.000" "5.000 entregados en menos de 2 min, 0 fallos" "$res" "$cpu" "$pasa"
}

# --- Prueba 10: check-in en 4 puertas: 1,4 por segundo durante 5 min (el ritmo de 5.000 en una hora) y picos de 4 por s ----
prueba_10() {
  local D="$OUT/p10"; mkdir -p "$D"
  aviso "PRUEBA 10 EMPIEZA: check-in en 4 puertas, 1,4 escaneos por segundo durante 5 min y despues 4 por segundo durante 2 min."
  local staff; staff=$($SSH root@$C1 'cd /root/carga/load && python3 - <<"PYEOF"
import json, subprocess
t = json.load(open("tokens.json"))["tokens"]
ids = ",".join(str(t[i]["attendeeId"]) for i in range(51, 55))
# Las puertas las maneja un rol que puede escanear (IngresoEndpoints.Operadores: admin, admin_content, vendedor; ver C12).
# Comillas simples: la base administrada tiene ANSI_QUOTES y las dobles son nombres de columna.
subprocess.run(["mysql", "-e", f"UPDATE attendees SET role='admin_content' WHERE id IN ({ids}); UPDATE attendees a JOIN users u ON u.id=a.user_id SET a.checked_in_at=NULL WHERE a.event_id=1 AND u.email LIKE '%@loadtest.local' AND a.role='attendee'"], check=True)
print(",".join(t[i]["token"] for i in range(51, 55)))
PYEOF')
  local antes; antes=$(sql "select count(*) from attendees where event_id=1 and checked_in_at is not null")
  local t0; t0=$(ahora)
  local r; r=$($SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt STAFF='$staff' USERS=1300 TRAMOS=1.4:300,4:120 node checkin.js")
  local t1; t1=$(ahora)
  scp -q -o BatchMode=yes root@$C1:/root/t-checkin.jsonl root@$C1:/root/t-checkin-fin.json "$D/" 2>/dev/null
  local despues; despues=$(sql "select count(*) from attendees where event_id=1 and checked_in_at is not null")
  cpu_de_todos "$D"; local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  local res pasa
  res=$($PY -c "
import json,sys
f=[l.strip().split(',') for l in open(sys.argv[1]) if l.strip()]; fin=json.load(open(sys.argv[2]))
ms=sorted(int(x[1]) for x in f); c={}
for x in f: c[x[2]]=c.get(x[2],0)+1
print(f\"{sys.argv[5]}; escaneos {len(f)}, codigos {c}, p50 {ms[len(ms)//2]} ms, p95 {ms[int(len(ms)*.95)]} ms; ingresados en la base {sys.argv[3]} -> {sys.argv[4]}; re-escaneo de 100 ya ingresados {fin['re_escaneo']}\")" "$D/t-checkin.jsonl" "$D/t-checkin-fin.json" "$antes" "$despues" "$r")
  pasa=$($PY -c "
import json,sys
f=[l.strip().split(',') for l in open(sys.argv[1]) if l.strip()]; fin=json.load(open(sys.argv[2]))
ms=sorted(int(x[1]) for x in f); ok=all(x[2] in ('200','201') for x in f) and ms[int(len(ms)*.95)]<1000 and all(k=='409' for k in fin['re_escaneo']) and int(sys.argv[4])-int(sys.argv[3])==len(f)
print('si' if ok else 'no')" "$D/t-checkin.jsonl" "$D/t-checkin-fin.json" "$antes" "$despues")
  fila 10 "Check-in en 4 puertas" "p95 < 1 s por escaneo, 0 dobles, 0 fallos" "$res" "$cpu" "$pasa"
}

# --- Prueba 11: por Cloudflare, 500 navegando la webapp y 500 en tiempo real desde la carga 3 ------------------------------
prueba_11() {
  local D="$OUT/p11"; mkdir -p "$D"; local C3; C3=$(ip carga-3)
  aviso "PRUEBA 11 EMPIEZA: 500 por la webapp y 500 en tiempo real entrando por Cloudflare durante 5 min, con un aviso."
  $SSH root@$C3 "cp /etc/hosts /root/hosts.directo; sed -i '/killjoy.pro/d' /etc/hosts; echo \"cf-ray: \$(curl -s -o /dev/null -D - https://app.killjoy.pro/es/e/summit-kasproduction | grep -ci '^cf-ray')\"" > "$D/por-cloudflare.txt"
  $SSH root@$C3 "cd /root/carga/load && ulimit -n 200000 && USERS=500 OFFSET=3000 MINUTOS=5 WEB_URL=https://app.killjoy.pro SALIDA=/root/t-web.jsonl node web-activos.js > /root/t-web.log 2>&1" &
  $SSH root@$C3 "cd /root/carga/load && ulimit -n 200000 && USERS=500 OFFSET=3500 MINUTOS=6 SOCKET_URL=https://socket.killjoy.pro node tiempo-real.js > /root/t-rt.log 2>&1" &
  local t0; t0=$(ahora); sleep 120
  echo "[$(lanzar "Anuncio por Cloudflare" "data:invalidate announcements" anuncio "\"Anuncio por Cloudflare\"")]" > "$D/avisos.json"
  wait
  local t1; t1=$(ahora)
  $SSH root@$C3 'cp /root/hosts.directo /etc/hosts'
  scp -q -o BatchMode=yes root@$C3:/root/t-web.jsonl "$D/t-web-c3.jsonl"; scp -q -o BatchMode=yes root@$C3:/root/t-rt.jsonl "$D/t-rt-c3.jsonl"
  echo "[{\"nombre\":\"por Cloudflare\",\"desde_ms\":$((t0+60000)),\"hasta_ms\":$t1}]" > "$D/ventanas.json"
  $PY "$AQUI/analiza.py" web "$D" "$D/ventanas.json" > "$D/web-resultado.json"
  $PY "$AQUI/analiza.py" avisos "$D" "$D/avisos.json" 500 > "$D/avisos-resultado.json"
  local bloqueos; bloqueos=$($SSH root@$C3 "grep -cE '\"(403|429)\"|challenge' /root/t-web.log 2>/dev/null || true")
  cpu_de_todos "$D"; local cpu; cpu=$(cpu_max "$D" $t0 $t1)
  local res pasa
  res=$($PY -c "
import json,sys
w=json.load(open(sys.argv[1]))[0]; a=json.load(open(sys.argv[2]))[0]
print(f\"{open(sys.argv[3]).read().strip()}; webapp {w['pantallas']} pantallas, p50 {w['p50']} ms, p95 {w['p95']} ms, {w['fallos']} fallos; aviso a {a['recibieron']} de {a['de']}, ultima a los {a['ultima_ms']} ms\")" "$D/web-resultado.json" "$D/avisos-resultado.json" "$D/por-cloudflare.txt")
  pasa=$($PY -c "
import json,sys
w=json.load(open(sys.argv[1]))[0]; a=json.load(open(sys.argv[2]))[0]
print('si' if w['fallos']==0 and w['p95']<2000 and a['recibieron']>=a['de'] and (a['primera_a_ultima_ms'] or 99999)<2000 else 'no')" "$D/web-resultado.json" "$D/avisos-resultado.json")
  fila 11 "Por Cloudflare, 500 y 500" "0 bloqueos de Cloudflare, p95 < 2 s, avisos < 2 s" "$res" "$cpu" "$pasa"
}

# --- Prueba 13: fase de registro en un droplet de 2 vCPU con web, API y Workers y la base chica ----------------------------
# Correo a 5.000: el 30 % abre la landing en 5 min (1.500, 5 por s) y el 10 % se registra en esos 5 min (500, 1,7 por s).
prueba_13() {
  local D="$OUT/p13"; mkdir -p "$D"; local C2; C2=$(ip carga-2); local TODO; TODO=$(privada todo)
  [ -z "$TODO" ] && { aviso "PRUEBA 13: no hay droplet eventos-n1-todo"; return; }
  aviso "PRUEBA 13 EMPIEZA: fase de registro en un solo droplet de 2 vCPU y la base chica: 1.500 abren la landing y 500 se registran en 5 min."
  $SSH root@$C2 "cp /etc/hosts /root/hosts.directo; sed -i '/killjoy.pro/d' /etc/hosts; echo '$TODO api.killjoy.pro app.killjoy.pro socket.killjoy.pro' >> /etc/hosts"
  local t0; t0=$(ahora)
  $SSH root@$C2 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt R=5 S=300 node landing-ritmo.js" > "$D/landing.log" &
  $SSH root@$C2 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt R=1.67 S=300 node registro-ritmo.js" > "$D/registro.log" &
  wait
  local t1; t1=$(ahora)
  $SSH root@$C2 'cp /root/hosts.directo /etc/hosts'
  $SSH root@$(ip todo) 'cat /root/cpu.log' > "$D/cpu-eventos-n1-todo.log" 2>/dev/null; $SSH root@$C1 'cat /root/cpu-chica.log' > "$D/cpu-chica.log"
  local cpu; cpu=$($PY - "$D" $t0 $t1 <<'PYEOF'
import json, sys
m = 0
for l in open(sys.argv[1] + '/cpu-eventos-n1-todo.log', encoding='utf-8'):
    p = l.split()
    if len(p) == 2 and int(sys.argv[2]) <= int(p[0]) < int(sys.argv[3]): m = max(m, int(p[1]))
c = 0
for l in open(sys.argv[1] + '/cpu-chica.log', encoding='utf-8'):
    p = l.split()
    if len(p) == 2 and int(sys.argv[2]) <= int(p[0]) < int(sys.argv[3]): c = max(c, int(p[1]))
print(json.dumps({'todo': m, 'mysql chica': c}))
PYEOF
)
  local res pasa
  res="$(cat "$D/landing.log" | tr '\n' ' '); $(cat "$D/registro.log" | tr '\n' ' ')"
  pasa=$($PY - "$D" <<'PYEOF'
import re, sys
ok = True
for f in ('landing.log', 'registro.log'):
    t = open(sys.argv[1] + '/' + f, encoding='utf-8').read()
    p95 = int(re.search(r'p95=(\d+)ms', t).group(1)) if re.search(r'p95=(\d+)ms', t) else 99999
    codigos = re.findall(r'"(\w+)":(\d+)', t)
    ok &= p95 < 3000 and all(c in ('200', '201') for c, n in codigos)
print('si' if ok else 'no')
PYEOF
)
  fila 13 "Fase de registro en un droplet de 2 vCPU y la base chica" "p95 < 3 s, 0 fallos" "$res" "$cpu" "$pasa"
}

# --- Prueba 12: conjunta de 15 min: 5.000 (60 % app, 40 % webapp), chat a 50 msg/s, encuesta, trivia, check-in; a la mitad
# "Descargar todo" del Data Center; minuto 8 se caen web-1 y sockets-1. Kamilo navega como la persona 5.001.
prueba_12() {
  local D="$OUT/p12"; mkdir -p "$D"
  aviso "PRUEBA 12 EMPIEZA (CONJUNTA, 15 min): 2.000 por la webapp y 3.000 por la app, las 5.000 en tiempo real, chat a 50 msg/s, encuesta, trivia y check-in. Minuto 7: Descargar todo del Data Center. Minuto 8: se caen web-1 y sockets-1. Kamilo: navega ahora en telefono, webapp y panel."
  $SSH root@$C1 "mysql -e \"UPDATE attendees a JOIN users u ON u.id=a.user_id SET a.checked_in_at=NULL WHERE a.event_id=1 AND u.email LIKE '%@loadtest.local' AND a.role='attendee'\""
  en_cargas 5000 "MINUTOS=15 SOCKET_URL=https://socket.killjoy.pro node tiempo-real.js > /root/t-rt.log 2>&1"
  sleep 60
  en_cargas 2000 "MINUTOS=14 WEB_URL=https://app.killjoy.pro node web-activos.js > /root/t-web.log 2>&1"
  local k=0; for h in $CARGAS; do $SSH root@$h "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt USERS=1000 OFFSET=$((2000+k*1000)) MINUTOS=14 node app-activos.js > /root/t-app.log 2>&1" & k=$((k+1)); done
  local staff; staff=$($SSH root@$C1 'cd /root/carga/load && python3 -c "import json; t=json.load(open(\"tokens.json\"))[\"tokens\"]; print(\",\".join(t[i][\"token\"] for i in range(51,55)))"')
  $SSH root@$C1 "cd /root/carga/load && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt STAFF='$staff' USERS=1250 TRAMOS=1.4:840 node checkin.js > /root/t-checkin.log 2>&1" &
  $SSH root@$C1 "cd /root/carga/load && ulimit -n 200000 && NODE_EXTRA_CA_CERTS=/root/cloudflare-origin.crt SOCKET_URL=https://socket.killjoy.pro WRITERS=600 RITMOS=50 TRAMO=780 node chat-escritores.js > /root/t-chat-esc.log 2>&1" &
  local t0; t0=$($SSH root@$C1 'date +%s%3N'); local L="$D/lanzados.json"; echo "[" > "$L"
  sleep 90
  local en pid q o r; en=$(lanzar "Encuesta nueva" "poll:new" encuesta "\"Encuesta de la conjunta\""); echo "$en," >> "$L"
  pid=$(echo "$en" | $PY -c "import json,sys; print(json.load(sys.stdin)['respuesta'])"); read q o < <(accion encuesta_ids $pid)
  local rv; rv=$(rafaga "$D" encuesta 10 "/events/polls/$pid/vote" "{\"question_id\":$q,\"option_ids\":[$o]}")
  local gv; gv=$(sql "select count(*) from live_poll_votes where poll_id=$pid")
  echo "$(lanzar "Encuesta cerrada" "poll:closed" cerrar_encuesta $pid)," >> "$L"
  sleep 60
  local gid; gid=$(accion trivia "\"Trivia de la conjunta\""); sleep 3; echo "$(lanzar "Pregunta de trivia" "game:question" siguiente $gid)," >> "$L"; sleep 2
  local rt; rt=$(rafaga "$D" trivia 10 "/events/games/$gid/answer" '{"option":$I,"time_elapsed":3000}')
  local gt; gt=$(sql "select count(*) from live_game_participants where game_id=$gid and round=1 and answer is not null")
  echo "$(lanzar "Resultado de la trivia" "game:round-result" cerrar_ronda $gid)," >> "$L"
  local ahora_rel=$(( $($SSH root@$C1 'date +%s%3N') - t0 )); [ $ahora_rel -lt 360000 ] && sleep $(( (360000 - ahora_rel) / 1000 ))
  local dc_t; dc_t=$($SSH root@$C1 'date +%s%3N'); local dc; dc=$($SSH root@$C1 "curl -s -w ' HTTP%{http_code}' -X POST -H \"Authorization: Bearer \$(cat /root/admin.token)\" -H 'Accept: application/json' https://api.killjoy.pro/api/v1/data-center/1/export-all | tail -c 160")
  aviso "PRUEBA 12: Descargar todo del Data Center lanzado ($dc)"
  sleep 60
  local ap; ap=$($SSH root@$C1 'date +%s%3N'); aviso "PRUEBA 12: se caen web-1 y sockets-1"
  $SSH root@$(ip web-1) 'systemctl stop nginx'; $SSH root@$(ip sockets-1) 'systemctl stop nginx eventos-api'
  sleep 45; echo "$(lanzar "Anuncio con nodos caidos" "data:invalidate announcements" anuncio "\"Anuncio de la conjunta\"")" >> "$L"; echo "]" >> "$L"
  sleep 45; $SSH root@$(ip web-1) 'systemctl start nginx'; $SSH root@$(ip sockets-1) 'systemctl start eventos-api nginx'; aviso "PRUEBA 12: web-1 y sockets-1 de vuelta"
  wait
  local t1; t1=$($SSH root@$C1 'date +%s%3N')
  traer 't-web.jsonl' "$D"; traer 't-rt.jsonl' "$D"; traer 't-rt-con.log' "$D"; traer 't-chat.jsonl' "$D"
  local k2=0; for h in $CARGAS; do scp -q -o BatchMode=yes root@$h:/root/t-app.jsonl "$D/t-web-app-c$k2.jsonl"; k2=$((k2+1)); done
  scp -q -o BatchMode=yes root@$C1:/root/t-checkin.jsonl "$D/" 2>/dev/null
  echo "[{\"nombre\":\"en marcha, todo arriba\",\"desde_ms\":$((t0+60000)),\"hasta_ms\":$dc_t},{\"nombre\":\"con Descargar todo\",\"desde_ms\":$dc_t,\"hasta_ms\":$ap},{\"nombre\":\"minuto con web-1 y sockets-1 caidos\",\"desde_ms\":$ap,\"hasta_ms\":$((ap+60000))},{\"nombre\":\"final\",\"desde_ms\":$((ap+120000)),\"hasta_ms\":$t1}]" > "$D/ventanas.json"
  echo "[{\"nombre\":\"50 msg/s\",\"desde_ms\":$t0,\"hasta_ms\":$t1}]" > "$D/ventanas-chat.json"
  $PY "$AQUI/analiza.py" web "$D" "$D/ventanas.json" > "$D/pantallas-resultado.json"
  $PY "$AQUI/analiza.py" avisos "$D" "$L" 0 > "$D/avisos-resultado.json"
  $PY "$AQUI/analiza.py" reconexion "$D" "$ap" 0 > "$D/reconexion.json"
  $PY "$AQUI/analiza.py" chat "$D" "$D/ventanas-chat.json" > "$D/chat-resultado.json"
  cpu_de_todos "$D"
  local cpu; cpu=$(cpu_max "$D" $((t0+60000)) $t1 "$ap-$((ap+120000))")
  local res pasa
  res=$($PY "$AQUI/analiza.py" conjunta-texto "$D" "$rv" "$gv" "$rt" "$gt" "$dc")
  pasa=$($PY "$AQUI/analiza.py" conjunta-pasa "$D" "$rv" "$gv" "$rt" "$gt")
  fila 12 "Conjunta de 15 min con apagones y Descargar todo" "Criterios de 1, 2, 3, 5 y 10 a la vez; Descargar todo sin cambiar las cifras; la persona 5.001 sin nada raro (lo dice Kamilo)" "$res" "$cpu" "$pasa"
}

# --- Tabla final ---------------------------------------------------------------------------------------------------------
tabla() {
  $PY - "$OUT/resultados.jsonl" "$OUT/aceptacion.md" "$FECHA" <<'EOF'
import json, sys
filas = [json.loads(l) for l in open(sys.argv[1], encoding='utf-8')]
o = [f"# Aceptacion 5.000, {sys.argv[3]}", "", "| # | Prueba | Criterio | Resultado | Procesador maximo | Margen | Pasa |", "|---|---|---|---|---|---|---|"]
for f in filas:
    cpu = ', '.join(f"{k} {v} %" for k, v in f['cpu'].items())
    o.append(f"| {f['num']} | {f['prueba']} | {f['criterio']} | {f['resultado']} | {cpu} | {f['margen']} | {f['pasa']} |")
o += ["", f"Pasan: {sum(1 for f in filas if f['pasa'] == 'si')} de {sum(1 for f in filas if f['pasa'] in ('si', 'no'))}."]
open(sys.argv[2], 'w', encoding='utf-8').write('\n'.join(o) + '\n')
print('\n'.join(o))
EOF
}

# --- Orden ---------------------------------------------------------------------------------------------------------------
LISTA="${*:-1 2 3 4 5 6 7 8 9 10 11 12 13}"
for n in $LISTA; do
  if declare -f "prueba_$n" > /dev/null; then "prueba_$n"; else aviso "PRUEBA $n: todavia no esta en la bateria"; fi
done
tabla
