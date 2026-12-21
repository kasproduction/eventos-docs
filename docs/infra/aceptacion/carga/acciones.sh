#!/bin/bash
# Acciones del panel y de Mission Control para la bateria de ACEPTACION-5000. Corre en la maquina de carga 1.
# Necesita /root/admin.token (token del panel) y /root/operador.token (asistente con rol admin del evento).
#   acciones.sh sesion "<titulo>" <inicio ISO> <fin ISO>     cambia la sesion 1 (aviso data:sync session)
#   acciones.sh anuncio "<titulo>"                           crea y publica un anuncio (data:invalidate announcements)
#   acciones.sh encuesta "<titulo>"                          crea e inicia una encuesta en la sesion 1 (poll:new); imprime su id
#   acciones.sh cerrar_encuesta <id>                         la cierra (poll:closed)
#   acciones.sh modulo <slug> on|off                         prende o apaga un modulo (data:invalidate modules)
#   acciones.sh fase <registration|published|live|ended>     cambia la fase del evento (data:invalidate branding)
API=https://api.killjoy.pro
PANEL="Authorization: Bearer $(cat /root/admin.token)"
OPER="Authorization: Bearer $(cat /root/operador.token)"
J=(-H "Accept: application/json" -H "Content-Type: application/json")
case "$1" in
  sesion)
    curl -s -o /dev/null -w "%{http_code}" -X PUT -H "$PANEL" "${J[@]}" \
      -d "{\"title\":\"$2\",\"start_datetime\":\"$3\",\"end_datetime\":\"$4\",\"session_type_id\":null,\"interactive_mode\":\"chat\"}" \
      $API/api/admin/v1/events/1/sessions/1 ;;
  anuncio)
    id=$(curl -s -X POST -H "$PANEL" "${J[@]}" -d "{\"title\":\"$2\",\"body\":\"Aviso de la bateria de aceptacion.\"}" \
      $API/api/admin/v1/events/1/announcements | python3 -c "import json,sys; d=json.load(sys.stdin); print((d.get('data') or d)['id'])")
    curl -s -o /dev/null -w "%{http_code}" -X POST -H "$PANEL" "${J[@]}" -d "{}" $API/api/admin/v1/events/1/announcements/$id/publish ;;
  encuesta)
    id=$(curl -s -X POST -H "$OPER" "${J[@]}" -d "{\"event_id\":1,\"session_id\":1,\"scope\":\"session\",\"title\":\"$2\",\"questions\":[{\"question_text\":\"Como va el evento?\",\"question_type\":\"multiple_choice\",\"options\":[{\"option_text\":\"Muy bien\"},{\"option_text\":\"Bien\"},{\"option_text\":\"Regular\"}]}]}" \
      $API/api/v1/admin/polls | python3 -c "import json,sys; d=json.load(sys.stdin); d=d.get('data', d); print(d.get('poll_id') or d.get('id'))")
    curl -s -o /dev/null -X POST -H "$OPER" "${J[@]}" -d "{}" $API/api/v1/admin/polls/$id/start
    echo "$id" ;;
  cerrar_encuesta)
    curl -s -o /dev/null -w "%{http_code}" -X POST -H "$OPER" "${J[@]}" -d "{}" $API/api/v1/admin/polls/$2/close ;;
  modulo)
    mid=$(curl -s -H "$PANEL" -H "Accept: application/json" $API/api/admin/v1/events/1/modules | python3 -c "
import json,sys; d=json.load(sys.stdin); l=d.get('data',d); l=l if isinstance(l,list) else l.get('modules',[])
print([m['id'] for m in l if m.get('slug')=='$2'][0])")
    curl -s -o /dev/null -w "%{http_code}" -X PUT -H "$PANEL" "${J[@]}" -d "{\"enabled\":$([ "$3" = on ] && echo true || echo false)}" \
      $API/api/admin/v1/events/1/modules/$mid ;;
  fase)
    curl -s -H "$PANEL" -H "Accept: application/json" $API/api/admin/v1/events/1/branding > /tmp/fase.json
    python3 -c "import json,sys; d=json.load(open('/tmp/fase.json')); d=d.get('data',d); d['status']=sys.argv[1]; json.dump(d,open('/tmp/fase2.json','w'))" "$2"
    curl -s -o /dev/null -w "%{http_code}" -X PUT -H "$PANEL" "${J[@]}" --data @/tmp/fase2.json $API/api/admin/v1/events/1/branding ;;
  encuesta_ids) # imprime "pregunta opcion" de la encuesta $2
    curl -s -H "$OPER" -H "Accept: application/json" "$API/api/v1/admin/polls?event_id=1" | python3 -c "
import json,sys; d=json.load(sys.stdin); l=d if isinstance(d,list) else d.get('data',d); l=l if isinstance(l,list) else l.get('polls',[])
p=[x for x in l if str(x.get('id') or x.get('poll_id'))=='$2'][0]; q=p['questions'][0]; print(q['id'], q['options'][0]['id'])" ;;
  trivia) # crea y lanza una trivia de 3 preguntas en la sesion 1; imprime su id
    id=$(curl -s -X POST -H "$OPER" "${J[@]}" -d "{\"event_id\":1,\"session_id\":1,\"type\":\"trivia\",\"title\":\"$2\",\"config\":{\"questions\":[{\"text\":\"Primera\",\"options\":[\"A\",\"B\",\"C\"],\"correct\":0,\"time_limit\":60},{\"text\":\"Segunda\",\"options\":[\"A\",\"B\",\"C\"],\"correct\":1,\"time_limit\":60},{\"text\":\"Tercera\",\"options\":[\"A\",\"B\",\"C\"],\"correct\":2,\"time_limit\":60}]}}" \
      $API/api/v1/admin/games | python3 -c "import json,sys; d=json.load(sys.stdin); d=d.get('data',d); print(d.get('id') or d.get('game_id') or d)")
    curl -s -o /dev/null -X POST -H "$OPER" "${J[@]}" -d "{}" $API/api/v1/admin/games/$id/launch
    echo "$id" ;;
  siguiente) curl -s -o /dev/null -w "%{http_code}" -X POST -H "$OPER" "${J[@]}" -d "{}" $API/api/v1/admin/games/$2/next-question ;;
  cerrar_ronda) curl -s -o /dev/null -w "%{http_code}" -X POST -H "$OPER" "${J[@]}" -d "{}" $API/api/v1/admin/games/$2/close-round ;;
  pregunta) # la hace el operador y la aprueba; imprime su id
    id=$(curl -s -X POST -H "$OPER" "${J[@]}" -d "{\"body\":\"$2\"}" $API/api/v1/events/1/sessions/1/questions | python3 -c "import json,sys; d=json.load(sys.stdin); d=d.get('data',d); print(d.get('id'))")
    curl -s -o /dev/null -X PATCH -H "$OPER" "${J[@]}" -d "{\"status\":\"approved\"}" $API/api/v1/events/1/sessions/1/questions/$id/moderate
    echo "$id" ;;
  sesion_nueva) # crea una sesion de hoy para calificar; imprime su id
    curl -s -X POST -H "$PANEL" "${J[@]}" -d "{\"title\":\"$2\",\"start_datetime\":\"2026-12-21T01:00:00-05:00\",\"end_datetime\":\"2026-12-21T02:00:00-05:00\",\"session_type_id\":null,\"interactive_mode\":\"chat\"}" \
      $API/api/admin/v1/events/1/sessions | python3 -c "import json,sys; d=json.load(sys.stdin); d=d.get('data',d); print(d.get('id') or d)" ;;
  *) echo "accion desconocida: $1"; exit 1 ;;
esac
