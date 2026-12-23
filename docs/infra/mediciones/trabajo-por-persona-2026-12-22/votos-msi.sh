#!/usr/bin/env bash
# C3 (BUG-666), la medida que faltaba: 1.000 votos a la vez a una encuesta en el MSI, con 1.000 conectados al hub y 100 escribiendo
# en el chat. Meta: 1.000 en 200, 1.000 guardados y 0 errores. Se corre desde el equipo de Kamilo (Git Bash), con el MSI prendido:
#
#   bash votos-msi.sh <commit de eventos-api-dotnet> <nombre>      (ejemplo: bash votos-msi.sh 96e8b09 antes)
#
# Copia al MSI los scripts de carga de la aceptacion (rafaga.js y tiempo-real.js) y votos-msi-remoto.sh, que publica ESE commit de
# C# en el entorno de medicion (/srv/eventos-medicion, base eventos_medicion), siembra las personas y corre tres rafagas:
# 1 y 3 con la encuesta sin votos, 2 con todas cambiando su voto. Deja el resumen en <nombre>/resumen.txt de esta carpeta.
# Ojo: la carga sale del mismo MSI (comparte procesador con la Api y MySQL): sirve para comparar antes y despues, no como capacidad.
set -euo pipefail
COMMIT="${1:?Uso: votos-msi.sh <commit> <nombre>}"; NOMBRE="${2:?Falta el nombre (antes, despues)}"
MSI="${MSI:-servidor@100.94.231.75}"
AQUI="$(cd "$(dirname "$0")" && pwd)"; CARGA="$AQUI/../../aceptacion/carga"
ssh -o BatchMode=yes "$MSI" 'mkdir -p ~/medicion-votos/carga'
scp -q "$CARGA/rafaga.js" "$CARGA/tiempo-real.js" "$MSI:medicion-votos/carga/"
scp -q "$AQUI/votos-msi-remoto.sh" "$MSI:medicion-votos/"
ssh -o BatchMode=yes "$MSI" "PERSONAS=${PERSONAS:-1100} VOTOS=${VOTOS:-1000} bash ~/medicion-votos/votos-msi-remoto.sh $COMMIT $NOMBRE"
mkdir -p "$AQUI/$NOMBRE"
scp -q "$MSI:medicion-votos/$NOMBRE/resumen.txt" "$AQUI/$NOMBRE/"
