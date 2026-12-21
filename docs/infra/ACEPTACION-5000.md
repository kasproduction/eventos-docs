# Aceptacion para un evento de 5.000

Objetivo: si mañana piden un evento de 5.000, solo hay que desplegar. Esta bateria se corre igual en las dos vueltas:
la primera (2026-12-21) saca la lista de correcciones; la segunda, despues de corregir, tiene que pasar entera.

Reglas de la corrida:

- En la primera vuelta no se arregla producto: se anota y se sigue. Solo se arregla configuracion si impide continuar,
  y queda anotada para `deploy.sh`.
- Se mide desde maquinas de carga dentro de la red privada, directo al balanceador, salvo la prueba 11 (por Cloudflare).
- **Una prueba no vale si alguna maquina de carga pasa del 70 % de procesador** durante la ventana medida: se repite
  repartida en mas maquinas.
- "Ya en marcha" = desde que entro la ultima persona. El primer minuto de entrada se reporta aparte y no cuenta para el
  criterio (en la segunda noche se vio que ese pico era del script).
- "Fallo" = respuesta 5xx, 429, corte de conexion o mas de 10 s sin respuesta. Errores de la propia maquina de carga no
  cuentan, pero si pasan del 0,5 % la prueba no vale.
- **En todas:** se reporta el procesador maximo de cada rol (web, API, sockets, balanceador), de MySQL y de Valkey.
  Columna "margen": se marca si algun rol pasa del 60 % con todo arriba (sin apagones).
- Activo en la webapp = una pantalla cada 30 s en promedio, con la mezcla de la puerta (inicio, agenda, sesion, social,
  desafio, perfil). 5.000 activos = ~170 pantallas por segundo.

Comando unico: `bash scripts/aceptacion-5000.sh` en la maquina de carga 1. Corre todo en orden, avisa al empezar cada
prueba y deja `aceptacion-AAAA-MM-DD.md` con la tabla prueba, criterio, resultado, procesador maximo por rol, margen, pasa o no pasa, mas los registros.

## Combo de la primera vuelta

6 web `s-4vcpu-8gb`, 2 API `s-4vcpu-8gb`, 2 sockets `s-4vcpu-8gb`, balanceador nginx `s-2vcpu-2gb`, MySQL 2 vCPU / 4 GB
con standby, Valkey 1 vCPU / 2 GB con standby, 3 maquinas de carga `s-8vcpu-16gb`. La prueba 13 usa un droplet aparte. Tope de la cuenta: 25 droplets; el
combo usa 15 (17 con los 2 que no son del montaje).

## Las pruebas

| # | Prueba | Como se mide | Criterio de aprobado |
|---|---|---|---|
| 1 | Webapp con 5.000 activos, 10 min | 5.000 por la puerta y navegando; minuto 4 se apaga un web, minuto 7 una API | Ya en marcha: p50 < 500 ms, p95 < 2 s, 0 fallos. Con un web o una API apagados: p50 < 500 ms, p95 < 3 s en el minuto siguiente, 0 fallos |
| 2 | Tiempo real con 5.000 conectados | 5.000 al hub; se mandan 5 avisos (agenda, anuncio, encuesta, modulo, fase) | Cada aviso a 5.000 de 5.000, de la primera a la ultima < 2 s |
| 3 | Se cae un nodo de sockets | Con los 5.000 conectados se apaga sockets-1 | Todos de vuelta < 15 s, 0 colgados, el aviso siguiente llega a todos |
| 4 | Ingreso desde una sola red | 5.000 piden su enlace o codigo y entran en 15 min (~5,6 por s), todos desde la misma IP, con el correo desviado | 0 rechazados por limite (429), p95 < 3 s por paso, 5.000 de 5.000 dentro |
| 5 | Interacciones de 5.000 | Votar una encuesta, responder trivia, votar una pregunta y calificar: 5.000 cada una repartidas en 10 s. Ademas, como dato sin criterio, las 5.000 en el mismo segundo | En 10 s: 0 perdidos (lo guardado = lo aceptado), p95 < 5 s, el resultado llega a todos < 2 s |
| 6 | Chat en una sala de 5.000 | Se sube de 25 a 50, 100 y 200 mensajes por segundo | A 50 msg/s: entrega p95 < 2 s. Se anota el maximo con p95 < 2 s. Por encima: cada mensaje llega en < 10 s o quien escribe recibe un aviso de espera; nunca entregas de minutos; 0 perdidos y la navegacion sigue en p50 < 500 ms |
| 7 | Landing en el combo grande | 200 visitas por segundo, 2 min | Dato, sin criterio (la fase de registro se juzga en la 13) |
| 8 | Registro en el combo grande | 20 por segundo durante 2 min, y 500 de golpe | Dato, sin criterio |
| 9 | Push a 5.000 | Un aviso a todo el evento, con 5.000 suscripciones a un receptor de prueba | 5.000 entregados en < 2 min, 0 fallos |
| 10 | Check-in en 4 puertas | 4 escaneres a la vez, 5.000 en 60 min (~1,4 por s), con picos de 4 por s | p95 < 1 s por escaneo, 0 dobles, 0 fallos |
| 11 | Por Cloudflare | 500 activos y 500 en tiempo real entrando por `app` y `socket` con Cloudflare | 0 bloqueos de Cloudflare (403, 429, desafio), p95 < 2 s, avisos < 2 s |
| 12 | Conjunta, 15 min | 5.000 activos (60 % app, 40 % webapp), 50 msg/s en el chat, una encuesta, una trivia, check-in a 1,4 por s; minuto 8 se apagan un web y un sockets | Los criterios de 1, 2, 3, 5 y 10 a la vez. **La persona 5.001**: Kamilo navega en telefono, webapp y panel durante la prueba; cada pantalla en < 1 s y nada raro. A la mitad se lanza "Descargar todo" del Data Center y las cifras de la prueba no cambian |
| 13 | Fase de registro en un droplet | Un `s-2vcpu-4gb` con `ROL=todo` y la base chica (MySQL 1 vCPU / 2 GB). Correo a 5.000: el 30 % abre la landing en 5 min (1.500, ~5 por s) y el 10 % se registra en esos 5 min (500, ~1,7 por s) | p95 < 3 s, 0 fallos |

## Fuera de la bateria (se decide sin montaje)

- Balanceador de Cloudflare en lugar del nginx unico.
- Plan de Resend y su ritmo de envio (la prueba 4 mide la API con el correo desviado).
- La app en iPhone.
- Un dia entero prendido y el paso de la base a su respaldo: se ensayan en un montaje corto si se piden.

## Resultados

| Vuelta | Fecha | Pasan | No pasan | Registro |
|---|---|---|---|---|
| 1 | 2026-12-21 | 2, 3, 9 (4.998 de 4.998 suscritas), 10, 11; la 4 sin el limite por red | 1 (tres veces: base de 2 vCPU, ya con K3, y con la base de 8 vCPU), 4 con el limite por red, 5, 6, 12, 13; 7 y 8 son dato | `mediciones/aceptacion-5000-2026-12-21/aceptacion.md`, correcciones en `aceptacion/CORRECCIONES-5000.md`, parametros del montaje en `aceptacion/montaje-5000/` |

## Lo que se aprendio en la primera vuelta

- El cuello con 5.000 es el trabajo por pedido: cada pedido consulta ~5 veces la base para saber quien es (C1). Con MySQL de
  2 vCPU la base llega al 99 %; con 8 vCPU baja al 53 % y el cuello pasa a las API (98 %) y la web (100 %). Agrandar no basta.
- El tiempo real ya cumple con 5.000 (avisos en 0,3 s, caida de un nodo de sockets resuelta en 4 s), el push y el check-in tambien.
- La bateria corre con `bash docs/infra/aceptacion/aceptacion-5000.sh` desde el equipo del operador. Antes de la segunda vuelta:
  pasar K1 a K5 a `deploy.sh`, los scripts de `aceptacion/carga/` a la maquina de carga, el receptor de correo y el de push, y
  las puertas con un rol que pueda escanear. Errores de la medicion de esta noche ya corregidos en los scripts: finales de linea
  de Windows, la hora del lanzamiento tomada en la carga, el nombre `data:sync agenda`, el `scope` de la encuesta, el QR que cambia
  cada minuto, `event_id` y https en la suscripcion de push, comillas simples por ANSI_QUOTES.
