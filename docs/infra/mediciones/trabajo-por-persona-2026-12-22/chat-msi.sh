#!/usr/bin/env bash
# C13, el prototipo medido (Kamilo 2026-12-21): el chat de una sala grande en el MSI con el hub de hoy (un envio por mensaje, freno
# de 20 por segundo por sala) y con los mensajes agrupados cada 500 ms (`Chat__AgruparMs=500`, solo el hub: ningun cliente real lo
# escucha todavia). Desde el equipo de Kamilo (Git Bash), con el MSI prendido:
#
#   bash chat-msi.sh <carpeta local de eventos-api-dotnet> <nombre> <ms de agrupar: 0 = como hoy>
#   OYENTES=4400 ESCRITORES=600 RITMOS=25,50,100 TRAMO=45 por defecto (sala de 5.000).
#
# Manda al MSI el codigo de ESA carpeta tal como esta (sin commit: es un prototipo), lo publica en el entorno de medicion y corre
# chat-msi-remoto.sh. Deja <nombre>/resumen.txt aqui. La carga sale del mismo MSI: sirve para comparar antes y despues.
set -euo pipefail
FUENTE="$(cd "${1:?Uso: chat-msi.sh <eventos-api-dotnet> <nombre> <ms>}" && pwd)"; NOMBRE="${2:?Falta el nombre}"; MS="${3:?Falta los ms (0 = como hoy)}"
MSI="${MSI:-servidor@100.94.231.75}"
AQUI="$(cd "$(dirname "$0")" && pwd)"; CARGA="$AQUI/../../aceptacion/carga"
ssh -o BatchMode=yes "$MSI" 'mkdir -p ~/medicion-chat/carga ~/medicion-chat/fuente'
( cd "$FUENTE" && git ls-files -z src ':(glob)*' | tar --null -T - -czf - ) \
  | ssh -o BatchMode=yes "$MSI" 'rm -rf ~/medicion-chat/fuente/* && tar -xzf - -C ~/medicion-chat/fuente'
scp -q "$CARGA/chat-escritores.js" "$AQUI/chat-oyentes.js" "$MSI:medicion-chat/carga/"
scp -q "$AQUI/chat-msi-remoto.sh" "$AQUI/chat-analiza.py" "$MSI:medicion-chat/"
ssh -o BatchMode=yes "$MSI" "OYENTES=${OYENTES:-4400} ESCRITORES=${ESCRITORES:-600} RITMOS=${RITMOS:-25,50,100} TRAMO=${TRAMO:-45} bash ~/medicion-chat/chat-msi-remoto.sh $NOMBRE $MS"
mkdir -p "$AQUI/$NOMBRE"
scp -q "$MSI:medicion-chat/$NOMBRE/resumen.txt" "$AQUI/$NOMBRE/"
