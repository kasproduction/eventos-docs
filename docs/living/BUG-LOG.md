# Bug Log — EventOS

> Registro completo de bugs encontrados y corregidos. Ordenado por fecha, mas reciente primero.
> Severidades: CRITICA (seguridad/crash/data) | ALTA (feature roto) | MEDIA (visual/UX) | BAJA (cosmetic/warning)

## 2026-12-22 — Trabajo por persona: medidas en el MSI (sesion 89)

### BUG-680: La pantalla de chat suelta de la app no tiene contador de modo lento ni "solo emojis" (ABIERTO, visto al leer el codigo)
- **Severidad propuesta:** BAJA
- **Que pasa:** `app/(app)/session-chat/[id].tsx` (se abre desde "Pasando ahora") tiene su propia lista y su propio campo, sin el
  contador del modo lento ni el modo de solo emojis que si tiene el chat de la sesion en vivo. Fuera de C13 (Kamilo 2026-12-22).

### BUG-679: El QR de la app a veces pide dos veces seguidas (ABIERTO, menor, visto en el emulador el 2026-12-22)
- **Severidad propuesta:** BAJA (un pedido de mas por minuto por persona con la pestaña abierta; nunca se ve un QR vencido)
- **Que pasa:** la app renueva a los 50 s, pero el QR del servidor vale hasta el final de SU minuto: si se pide tarde llega con
  pocos segundos de vida y se pide otro enseguida (visto: dos pedidos con 4 s y con 10 s de diferencia). Al volver a la pestaña
  cerca del final del minuto se ve "Actualizando tu QR" dos veces en 5 s.
- **Lo que si esta bien (visto):** se renueva solo en la pestaña; 75 s en otra pestaña, cero pedidos; al volver, "Actualizando tu
  QR" y el nuevo, nunca el viejo; en pantalla completa se renueva sin pasar por "Actualizando". La puerta acepta el QR de la
  ventana actual, la anterior y la de hace dos (contratos `CheckinTest`: hace dos minutos entra, hace tres da 422).
- **Arreglo propuesto:** renovar contra el reloj del servidor (`expires_in`) y no cada 50 s fijos.

### BUG-678: El tiempo real reintentaba cada segundo sin fin cuando el hub rechazaba la conexion (RESUELTO 2026-12-22)
- **Severidad propuesta:** ALTA (con muchas personas en ese estado es una tormenta de conexiones contra el hub)
- **Que pasa:** visto en el emulador: la app en la bienvenida, con un token guardado que ya no servia, se conecto y se cayo unas
  33 veces en 35 s. El hub acepta la conexion y la rechaza en el saludo (token invalido, o la sexta conexion de una persona);
  para el cliente el arranque "salio bien", la cuenta de intentos volvia a cero y el siguiente intento era al segundo, siempre.
  El mismo codigo estaba en la webapp y en el kiosko. Sin sesion guardada no hay conexion: el caso es el token que ya no sirve
  (sesion cerrada o vencida) y la sexta pestaña. Con 5.000 personas asi: 5.000 intentos por segundo (300.000 por minuto), cada
  uno con su saludo y su consulta de identidad.
- **Arreglo:** una conexion cuenta como buena cuando dura 10 s (los reintentos se espacian 1, 2, 4 y 5 s); con el token
  rechazado, un intento por minuto; y la app le pregunta a la API por su sesion: si ya no sirve, el 401 la cierra y deja de
  conectarse. Web `e42c7c6`, app `3dc33d7`, kiosko `cb6cfdd`.
- **Prueba y control:** webapp, `tests/lib/realtime.test.ts` (rojas antes: 12 arranques en 12 s en vez de 4; un intento al
  segundo con el token rechazado en vez de al minuto). App, en el emulador con un token inventado: 1 conexion en 45 s y la
  sesion cerrada (antes, una por segundo). El kiosko no tiene pruebas: mismo cambio, compila.

### BUG-677: DosWorkersTest, "el pesado no corrio lo suyo" en el runner (ABIERTO, pruebas, intermitente, conteo 1)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** runner 50927748864 (C# `456bd6f`): el Worker pesado no tomo sus tres trabajos en 20 s; el liviano si corrio los suyos.
  No es BUG-649 (aquel era un ObjectDisposedException al armar el servidor). En local pasa 6 de 6. Descartado: que otra prueba
  vacie Redis (el reinicio de contratos vacia la base 15 y esta prueba usa la 14).
- **Que se hizo:** la prueba guarda lo que anota Hangfire y lo pone en el mensaje de la falla (C# `a8e0146`); control: con el
  pesado cambiado por otro liviano, la falla trae el registro. Regla de las intermitentes: a la tercera se investiga con ese registro.

### BUG-676: Los topes de pedidos por pantalla salian rojos segun el instante (RESUELTO 2026-12-22, prueba)
- **Severidad propuesta:** BAJA (solo pruebas; tenia la Ayuda en rojo)
- **Que pasa:** Ayuda 50927755369: "/es/home: 17 pedidos en frio, el tope es 14 (+2)". En local la misma prueba dio para Inicio
  14, 15 y 18, y rojo en Patrocinadores (15 con tope 11) y Preguntas frecuentes (15 con tope 12). La prueba contaba TODOS los
  pedidos que llegan con el token de Ana, y ahi entra lo que es igual para todos: la webapp lo guarda por evento entre 5 y 60 s
  y lo pide quien llega cuando vencio. La cifra dependia del reloj, no del codigo.
- **Arreglo:** el tope cuenta solo lo de la persona (`/auth/me`, `/me/...`, "lo mio", su pasaporte): en cuatro corridas sale
  identico en las 17 pantallas (Inicio 8 o 9 por como se junta "lo mio"). De lo del evento se revisa que ninguna pantalla pida una
  ruta que no se conocia. La falla ahora lista los pedidos (C# `a8e0146` devuelve las rutas en `/__contratos/pedidos`; web `d9b8925`).
- **Control:** con el tope de Inicio bajado a proposito la prueba sale roja y lista los pedidos.
- **Para despues (no es de la prueba):** "lo mio" de Inicio sale en 3 o 4 pedidos (`piezas=agenda` se pide tres veces: la pagina
  y cada precarga en reposo). Juntarlos baja el trabajo por persona; va con las correcciones de la fase 6.

### BUG-675: Con miles entrando a la misma sesion a la vez, a unos pocos el hub les falla la entrada (RESUELTO 2026-12-22, C# `a8e0146`)
- **Severidad propuesta:** MEDIA (esa persona queda sin chat ni avisos de la sesion hasta que reintenta; es C11 de la aceptacion:
  "2 de 5.000 conexiones nunca entraron al tiempo real")
- **Que pasa:** al medir el chat en el MSI con 5.000 entrando a la sesion, 7 `join:session` fallaron con
  `ObjectDisposedException: The CancellationTokenSource has been disposed` en `AudienciaDelHub.Avisar`. Cada entrada cancela la
  espera anterior del aviso de audiencia de la sesion; con muchas a la vez, dos entradas cancelan la misma y la segunda la
  encuentra ya cerrada.
- **Arreglo:** cancelar una espera ya cerrada no es un error. **Prueba** `AudienciaDelHubTest` (300.000 avisos a la vez, sin
  base): roja 2 de 3 sin el arreglo con el mismo error del MSI, verde 6 de 6 con el. Con el arreglo, la corrida siguiente del
  MSI (5.000 entrando) dejo 3 lineas de error en vez de 2.435 (falta mirar cuales son esas 3).

## 2026-12-20 — Montaje A en DigitalOcean (sesion 87)

### BUG-674: Mission Control dice "Socket.IO" en la barra de abajo, pero la conexion es SignalR (ABIERTO)
- **Severidad propuesta:** BAJA (solo el texto)
- **Que pasa:** `eventos-api-dotnet/src/Api/Paginas/mission-control.html` linea 507 quedo con la etiqueta de antes de M3.4.3;
  `wwwroot/js/realtime/motor.js` ya es el cliente de SignalR. Lo vio Kamilo en el montaje A.
- **Arreglo propuesto:** cambiar la etiqueta por "Tiempo real" (y revisar Event Pulse, que tiene el mismo comentario).

### BUG-673: La landing del evento se arma en cada visita: 2 web de 4 vCPU aguantan ~100 por segundo (ABIERTO)
- **Severidad propuesta:** MEDIA (techo de la fase de registro si un correo masivo manda a todos a la vez)
- **Que pasa:** `/es/e/{slug}` 50/s p50 106 ms; 100/s p50 261 ms con las web al 97%; 200/s p50 17 s; 400/s 29% en 502. La API casi
  no trabaja (7-11%): el costo es el render de Next, igual para todos.
- **Arreglo propuesto:** guardar la pagina 60 s (ISR o cache de Cloudflare para el HTML de la landing), como ya hace la API con sus datos.

### BUG-672: El registro de la landing gasta ~0,8 s de procesador por persona y lo hace con la transaccion abierta (ABIERTO)
- **Severidad propuesta:** ALTA (es el techo de la fase de registro)
- **Que pasa:** `RegistroDelAsistente.CrearAsync` calcula `ClaveDeLaravel.Crear` (argon2id 64 MB, t=4) de una contrasena al azar
  DESPUES de `BeginTransactionAsync`. Con 2 API de 4 vCPU: 5 registros/s = 150/150 en 0,8 s; 10/s = CPU al 100% y 7% de 500;
  20/s y 40/s se caen ("All pooled connections are in use", Redis de Hangfire con timeout). 500 a la vez: 143 bien y 357 en 500.
  Medido: ~0,8 s de CPU por registro (el comentario del codigo dice 340 ms; la libreria administrada es mas lenta que la nativa de PHP).
- **Arreglo propuesto:** calcular la clave antes de abrir la transaccion; un tope de cuantas a la vez (cola, no error); y
  medir la libreria nativa (libsodium) que da el mismo formato `$argon2id$`. Con eso, el techo sube y una rafaga espera en vez de fallar.
- **Registro:** `docs/infra/mediciones/montaje-a-2026-12-20-noche/registro.log` y `registro-cpu.log`.

### BUG-671: El balanceador descartaba conexiones nuevas en rafagas: la fila de nginx es 511 (RESUELTO en el montaje y en lb-nginx.conf)
- **Severidad propuesta:** ALTA (con 2.500 pedidos nuevos a la vez, ~30% cortados con ECONNRESET; `TcpExtListenOverflows` 18.261)
- **Arreglo:** `listen 443 ssl http2 backlog=65535;` en el primer `server` del puerto. Despues: 2.500 a la vez, 2.500 en 200 (desde 5
  procesos; un solo proceso de Node no alcanza a abrir 2.500 conexiones TLS a la vez: eso es del generador).

### BUG-670: Aprobar en bloque 500 posts del muro tarda 102 s y los publica de a uno (ABIERTO)
- **Severidad propuesta:** MEDIA (el moderador espera minuto y medio; el muro de los 1.000 se llena de a uno durante ese tiempo)
- **Que pasa:** `POST /api/admin/v1/events/1/wall-posts/publish` con 498 ids: HTTP 200 en 101,9 s, `wall:post` llego a los 999
  conectados repartido en 60 s. Probablemente procesa y avisa post por post (puntos, aviso, auto-post).
- **Ademas, Social con carga:** 498 posts a la vez en 2,4 s; 498 comentarios a un post (p95 6,3 s); likes exactos con los que
  entraron; el muro leido por 1.000 a la vez p50 2,7 s.

### BUG-669: La pantalla de una sesion abierta en la webapp no cambia el nombre ni la hora cuando el panel los edita (ABIERTO)
- **Severidad propuesta:** MEDIA
- **Que pasa:** con 1.000 conectados, `PUT /api/admin/v1/events/1/sessions/1` (nombre y hora): las 1.000 recibieron `data:sync`
  `session.updated` con el dato nuevo en menos de 1 s y la agenda abierta se actualizo sola en 3 s; pero `/es/session-stream/1`, ya
  abierta, siguio mostrando "Sesion de prueba en vivo" y "10:48 p. m. - 5:03 a. m." hasta recargar.
- **Arreglo propuesto:** que la pantalla de la sesion escuche el mismo `data:sync` (o refresque al recibirlo). Lo mismo con la marca: al cambiar el color principal, las 1.000 recibieron `data:invalidate branding` en 0,21 s y la API ya daba el color nuevo, pero la agenda abierta siguio con el color viejo hasta navegar.

### BUG-668: Custom de Mission Control acepta la direccion normal de YouTube y a todos les sale un recuadro roto (ABIERTO)
- **Severidad propuesta:** MEDIA
- **Que pasa:** con `https://www.youtube.com/watch?v=...` la vista previa y la webapp de los 1.000 muestran un iframe roto (YouTube no
  deja incrustar esa direccion); con `/embed/...` funciona. Ademas, al publicar contenido propio el panel reemplaza al chat del
  asistente (decidir si es lo que se quiere).
- **Arreglo propuesto:** convertir `watch?v=`, `youtu.be/` y `/live/` a `/embed/` al guardar, o rechazarlas con un aviso claro.

### Observaciones de Mission Control con 1.000 conectados (2026-12-21, sin numero)
- En la webapp la trivia no muestra la pregunta en la pantalla de la sesion y la encuesta en vivo tampoco (solo el aviso de "Trivia
  en curso"); revisar donde vive el panel de trivia y encuestas en la webapp antes de abrir un BUG.
- Ni la webapp ni la app usan `POST /games/{id}/join`: el sorteo elige entre quienes miran la sesion (identico a PHP).
- El contador de mensajes de Mission Control se quedo en "0/min" despues de pausar la lista del chat.
- El launch de un juego dentro de los 2 minutos del anterior no avisa nada en Mission Control (el boton no hace nada).

### BUG-667: Avisos en tiempo real demasiado frecuentes: la tarjeta de la encuesta parpadea en Mission Control y el ranking se avisa a todos (ABIERTO, visto por Kamilo)
- **Severidad propuesta:** MEDIA (se ve mal en la pantalla del operador y suma carga a los nodos de sockets en el peor momento)
- **Que pasa:** (1) `poll:updated` sale por cada voto: con 1.000 votando, mas de 60 por segundo; Mission Control repinta la tarjeta
  de la encuesta con cada uno y parpadea. (2) `data:invalidate {entity: leaderboard}` sale a todo el evento con cada cambio de puntos
  (con 100 escribiendo en el chat, ~1,5 por segundo a las 1.000 conexiones) y ni la webapp ni la app lo usan (solo Event Pulse).
- **Arreglo propuesto:** agrupar `poll:updated` (como mucho 1-2 por segundo con el conteo final) y mandar el aviso del ranking solo a
  la sala de Pulse; en Mission Control, repintar la tarjeta como mucho cada 500 ms.

### BUG-666: Con muchos votos a la vez la encuesta en vivo pierde la mitad por deadlocks de MySQL (RESUELTO 2026-12-22: C# `19e1491` y la medida de 1.000 en el MSI)
- **Severidad propuesta:** CRITICA (la encuesta de una plenaria es justo este caso: la persona ve un error y su voto no cuenta)
- **Que pasa:** 1.000 votos a la vez a `POST /events/polls/{poll}/vote` (con 1.000 conectados y 100 escribiendo en el chat): 496
  en 200, **503 en 500**, p50 7,1 s. En el registro: `DbUpdateException` → `MySqlException: Deadlock found when trying to get lock;
  try restarting transaction`. `EncuestasDelAsistente` abre una transaccion, bloquea la fila del asistente (`FOR UPDATE`), borra sus
  votos anteriores e inserta los nuevos; con muchos votos sobre la misma pregunta las transacciones se bloquean entre si, MySQL mata
  una y C# no la reintenta.
- **Arreglo propuesto:** reintentar ante deadlock (estrategia de ejecucion de EF o un reintento acotado alrededor de la transaccion),
  y revisar si el borrado e insercion pueden evitar los bloqueos de rango (indices de `live_poll_votes`). Con control: el mismo pico
  de 1.000 votos en el MSI tiene que dar 1.000 en 200.

- **Arreglo (2026-12-21, C3):** el voto lee si la persona ya voto y borra solo por id (el borrado por persona y pregunta bloqueaba un
  rango del indice unico aunque no hubiera nada), la transaccion va en READ COMMITTED y un deadlock se reintenta hasta 3 veces.
  Prueba `VotosAlMismoTiempoTest`: 150 votos a la vez, 150 en 200; control con el codigo de antes: 147 en 500.
- **Medida en el MSI (2026-12-22, 20 GB, 1.000 conectados y 100 en el chat, tres rafagas de 1.000 votos a la vez):** antes
  (`96e8b09`) 448, 898 y 191 guardados, el resto en 500 por deadlock; despues (`456bd6f`) 1.000, 1.000 y 1.000 en 200, cero
  deadlocks en el registro. p50 ~4 s en los dos (la carga sale del mismo MSI: no es cifra de capacidad). Como repetirla:
  `infra/mediciones/trabajo-por-persona-2026-12-22/votos-msi.sh`.

### BUG-665: Mission Control no abre en un evento sin un asistente con rol admin (ABIERTO)
- **Severidad propuesta:** MEDIA
- **Que pasa:** `/monitor/{sesion}` emite el token del operador a nombre del primer asistente `admin` del evento; si el evento lo creo
  el superadmin desde el panel y nadie es asistente admin, responde 500 "No hay administrador activo configurado" (igual que PHP,
  BUG-462). Para abrirlo en el montaje se agrego al superadmin como asistente admin.
- **Arreglo propuesto:** usar el superadmin o el staff del evento como dueño del token, o decir en el panel que falta un admin.

### BUG-664: Los scripts de carga se quedan cortos para medir (RESUELTO en la copia de la maquina de carga; falta pasarlo al repo)
- **Severidad propuesta:** MEDIA (solo pruebas)
- **Que pasa:** `tests/load/helpers.js` parseaba `tokens.json` en cada usuario virtual de k6: con `stress-full.js` (~2.400 VUs)
  k6 se comia 16 GB y el sistema lo mataba antes de mandar pedidos. `e4-chat-magistral.js` contaba "en la sala" a los 3 s de la
  ultima tanda (salia 499 de 1.000). `ban-security-check.js` espera `CHAT_BANNED` y C# rechaza antes, en la conexion (403).
- **Arreglo (en la maquina de carga):** `SharedArray` tambien para los datos del evento (k6 en 1,4 GB); E4 espera hasta 60 s y dice
  cuanto tardaron en entrar. Falta llevarlo a `eventos-backend/tests/load` (o a donde vivan los scripts cuando se archive PHP).

### BUG-663: Con una sesion vencida o invalida la webapp se cae con "Algo salio mal" en vez de pedir iniciar sesion (ABIERTO)
- **Severidad propuesta:** ALTA (le paso a Kamilo: su navegador traia la sesion del primer montaje, ya destruido; todo cliente con un token viejo lo veria)
- **Causa:** al fallar `getCurrentUser` la webapp borra la cookie durante el render de un Server Component, Next no lo permite ("Cookies can only be modified in a Server Action or Route Handler") y la pagina truena.
- **Que pasa:** en los registros de pm2 de los nodos web, bajo carga: "Cookies can only be modified in a Server Action or Route
  Handler". Aparecio junto con el 500 de BUG-662; revisar donde se borra la sesion al fallar `getCurrentUser`.

### BUG-662: Un asistente baneado ve un error 500 en la webapp en vez de una pantalla de acceso suspendido (ABIERTO)
- **Severidad propuesta:** MEDIA
- **Que pasa:** C# responde 403 "Acceso suspendido" en `/auth/me`; la webapp lo toma como "el backend no respondio tras 2
  intentos" y muestra "Algo salio mal" ("No pudimos verificar tu sesion"). En el montaje: 1 de cada ~1.000 pantallas, todas de la
  persona sintetica baneada.
- **Arreglo propuesto:** reconocer el 403 de baneo en `getCurrentUser` y mostrar una pantalla clara (sin reintentar).

### BUG-661: La webapp corre en un solo proceso de Node por nodo y solo usa uno de sus nucleos (RESUELTO en el montaje; falta deploy.sh)
- **Severidad propuesta:** ALTA (1.000 personas por la webapp: p50 3,5 s y p95 9,7 s con los nodos web al 40%)
- **Arreglo:** `pm2 start node_modules/next/dist/bin/next --name eventos-web -i 2 -- start -p 3000` (modo cluster, un proceso por
  nucleo): las mismas 1.000 dieron p50 285 ms. `deploy.sh` y la lista de despliegue todavia dicen `pm2 start "pnpm start"`.

### BUG-660: En la app, la sesion en vivo no muestra "Unirte ahora" en la agenda y abre "Gracias por responder" (ABIERTO, visto por Kamilo)
- **Severidad propuesta:** MEDIA
- **Que pasa:** con una sesion `live` sin enlace de transmision, la agenda de la app no tiene "Unirte ahora" (el carrusel del inicio
  si) y al abrirla sale "Gracias por responder / Tus respuestas han sido registradas" sin haber respondido nada. El chat si funciona.
- **Pendiente:** reproducir en local con una sesion en vivo sin `stream_url`; ese estado deberia decir algo claro ("Sin transmision").

### BUG-659: Las conexiones a MySQL de los 8 procesos de C# pasan el tope de la base administrada (RESUELTO en el montaje; falta deploy.sh)
- **Severidad propuesta:** CRITICA (en E1, 2.000 entrando: "Too many connections" 138 veces, 500 en branding, puntos y anuncios)
- **Que pasa:** MySqlConnector abre hasta 100 por proceso; hay 8 procesos (Api en 4 nodos, 2 Workers en cada nodo de sockets) contra
  `max_connections` 151 del MySQL de 1 vCPU / 2 GB.
- **Arreglo:** `Maximum Pool Size=30` en la cadena de los nodos api y `=12` en los de sockets (tope 132). Con eso E1 dio 2.000/2.000
  y 16.000 pedidos en 200. Falta en `deploy.sh` y en la lista de despliegue (calcular el tope con el tamaño de la base).

### BUG-658: El balanceador sale con el Nginx de fabrica (768 conexiones por proceso) (RESUELTO en el montaje; falta un rol lb)
- **Severidad propuesta:** CRITICA (en E1, 1.250 de 2.000 conexiones de tiempo real fallaron y 10.533 pedidos con error de red; los
  nodos al 10% de CPU)
- **Arreglo:** `worker_connections 16384`, `worker_rlimit_nofile 65535` y los sysctl de red, como en los nodos. `deploy.sh` no tiene
  rol para el balanceador: se instalo a mano. Falta un `ROL=lb` (o un paso escrito) con esos valores.

### BUG-657: Con un token que el servidor rechaza, la app se queda en bucle conectando el tiempo real en vez de pedir iniciar sesion (ABIERTO)
- **Severidad propuesta:** MEDIA
- **Que pasa:** el emulador tenia guardada una sesion de las pruebas locales ("lolo"); contra killjoy.pro el hub respondia "Invalid or
  expired token" cada 3 s y la app seguia mostrando ese usuario con los botones trabados. Deberia cerrar la sesion y volver al ingreso.

### BUG-656: La app entra siempre con el evento del demo: con otro evento sale "el campo event slug no existe" (ARREGLADO EN LOCAL, sin commit)
- **Severidad propuesta:** CRITICA (en cualquier evento que no sea `summit-empresarial-2026` nadie puede iniciar sesion en la app)
- **Que pasa:** `components/onboarding/AuthStep.tsx:31` tenia `DEFAULT_EVENT_SLUG = 'summit-empresarial-2026'` fijo y lo manda en
  el login y el registro.
- **Arreglo (montaje A):** `process.env.EXPO_PUBLIC_EVENT_SLUG ?? 'summit-empresarial-2026'` y `EXPO_PUBLIC_EVENT_SLUG` en el `.env`.
  Falta: commit, `.env.example` y decidir si la app deberia sacar el evento del servidor en vez de una variable por compilacion.

### BUG-655: La app muestra pastillas y cifras inventadas en la bienvenida y el ingreso cuando el evento no las configuro (ABIERTO, visto por Kamilo en el montaje A)
- **Severidad propuesta:** ALTA (un cliente ve datos falsos de su propio evento: "18 Speakers", "29 Sesiones", "3 dias innovacion")
- **Que pasa:** `components/onboarding/WelcomeStep.tsx` tiene `DEFAULT_PILLS` ("Speakers internacionales", "3 dias innovacion",
  "Networking inteligente", "Retos y premios", "Social y momentos") y el subtitulo "The Future of Creative Intelligence." como
  respaldo cuando el evento no trae `steps_config.welcome`; `components/onboarding/AuthStep.tsx:361` tiene fijos "18 Speakers" y
  "29 Sesiones". Un evento recien creado en el panel los muestra.
- **Arreglo pedido (Kamilo 2026-12-20):** sin configuracion, **no mostrar nada** (ni pastillas, ni cifras, ni subtitulo inventado).
  Revisar si la webapp tiene el mismo respaldo.

### BUG-654: `NEXT_PUBLIC_DEFAULT_EVENT_SLUG` no esta en el `.env.example` de la webapp (RESUELTO en el montaje; falta el ejemplo)
- **Severidad propuesta:** MEDIA (en un servidor nuevo la pagina publica y el registro buscan `summit-empresarial-2026`, el del demo: 404)
- **Arreglo:** en el montaje se puso `NEXT_PUBLIC_DEFAULT_EVENT_SLUG=summit-kasproduction` y se recompilo. Falta agregarla a
  `.env.example` y a la lista de despliegue.

### BUG-653: Compilar la webapp en cada nodo web rompe la pagina detras del balanceador (RESUELTO en el montaje; falta el procedimiento)
- **Severidad propuesta:** ALTA (el panel daba "Algo salio mal": ChunkLoadError)
- **Que pasa:** cada `pnpm build` nombra sus archivos distinto; el balanceador reparte y un nodo pide un archivo que solo tiene el
  otro. El ensayo de roles no lo vio porque compilaba una vez y copiaba.
- **Arreglo:** compilar UNA vez y copiar `.next` a todos los nodos web (en el montaje: de web-1 a web-2 por la red privada; mismo
  BUILD_ID). Falta escribirlo en `deploy.sh` y la lista de despliegue.

### BUG-652: Los nodos detras del balanceador veian a todos los visitantes con la IP del balanceador (RESUELTO en el montaje; falta deploy.sh)
- **Severidad propuesta:** ALTA (los limites por IP serian de todos juntos: un evento entero bloqueado por el login)
- **Que pasa:** `deploy.sh` solo confia en los rangos de Cloudflare para `real_ip_header CF-Connecting-IP`; con el balanceador en
  medio el pedido llega desde la red privada y nginx deja la IP del balanceador.
- **Arreglo:** `set_real_ip_from 10.116.0.0/20;` (la VPC) en `cloudflare-realip.conf` de cada nodo. Falta en `deploy.sh`.

## 2026-12-20 — C# solo antes del servidor (sesion 86)

### BUG-651: Los contratos contra C# salian rojos en el runner porque la suite de C# con base ensuciaba la base de referencia (RESUELTO 2026-12-20, visto en el runner 50603764982)
- **Severidad propuesta:** MEDIA (solo pruebas, pero tapaba si los contratos de verdad estaban verdes)
- **Que pasa:** la primera corrida con los 1.397 contratos (despues de BUG-650) dio ~45 rojos en las 5 tandas: enlace magico, ranking y
  puntos, estadisticas del Data Center, premios, muro, salas. En `verificar.sh` la suite de C# con base (`Categoria=MySql`) corre contra
  `eventos_contratos_base` justo antes de los contratos, y varias de sus pruebas escriben ahi (`SesionYClaveTest` borra los enlaces de
  Iris; otras dejan puntos, canjes o fotos). C# copia esa base en cada reinicio, asi que los contratos veian otro mundo. Con la base
  recien sembrada, en local, las mismas tandas salen verdes. Ademas el chequeo de BUG-650 "corrieron menos que nombres" daba rojo siempre:
  las pruebas solo-php estan en la lista y contra C# salen omitidas a proposito.
- **Arreglo:** `verificar.sh` vuelve a sembrar la base de referencia despues de la suite de C# con base (`sembrar_referencia`, ~1 min);
  `contratos-en-tandas.sh` revisa nombre por nombre contra `pest --list-tests` (`scripts/contratos-que-faltan.php`, con control: un
  nombre inventado sale como falta) en vez de contar las verdes.
- **Patron:** dos suites que comparten una base: la que necesita el mundo intacto se siembra justo antes de correr.

### BUG-650: Los contratos contra C# corrian CERO pruebas en el runner desde principios de diciembre (RESUELTO 2026-12-20, visto al revisar el runner)
- **Severidad propuesta:** ALTA (la red principal de C#: tres semanas sin probar nada contra los contratos, en verde)
- **Que pasa:** `verificar.sh` armaba un solo `--filter` con toda `scripts/contratos-csharp.txt` (~74.000 caracteres). Pasado el tope de
  PCRE (entre 20.000 y 44.000 caracteres: con 400 lineas encontraba 402 pruebas, con 800 ninguna) `preg_match` falla, Pest dice "No
  tests found" y sale con 0. Desde que la lista paso de ~700 lineas el paso salia verde sin correr nada; los 1.383 contratos que se veian
  eran los de PHP contra PHP, que no prueban a C#. El 24 de noviembre ya corria solo 12.
- **Arreglo:** `scripts/contratos-en-tandas.sh` (C# `a13912c`): tandas de 300; falla si una tanda no encuentra pruebas, si alguna falla
  o si corren menos que los nombres de la lista. Lo usan `verificar.sh` y `contratos-contra-csharp.sh`. En local, la primera tanda: 298
  en verde, 0 rojos; la lista completa corre en el runner.
- **Patron:** una prueba que puede salir verde sin correr nada no es una red: contar lo que corrio contra lo que se esperaba.

### BUG-649: DosWorkersTest reventaba segun el orden de las clases: el registro global de Hangfire en un servidor de prueba cerrado (RESUELTO 2026-12-20, visto en el runner)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** Hangfire guarda su registro de logs en un lugar global; el ultimo servidor de prueba de la Api lo deja apuntando a su
  LoggerFactory. Si ese servidor ya se cerro cuando `DosWorkersTest` arma sus `BackgroundJobServer`, revienta con ObjectDisposedException.
  Salio en el runner 50597177210 (las clases de prueba nuevas cambiaron el orden); en local no se reprodujo. Conteo 1.
- **Arreglo:** la prueba arranca sus servidores con el registro de Hangfire limpio. **Control determinista:** una fabrica de logs cerrada
  puesta a proposito; sin el arreglo sale el mismo ObjectDisposedException.

### BUG-648: La torre se quedaba sin MySQL en una instalacion nueva: consultaba failed_jobs (RESUELTO 2026-12-20, visto al quitar PHP)
- **Severidad propuesta:** MEDIA (la torre de control sin la tarjeta de MySQL en el servidor nuevo; el producto andaba)
- **Que pasa:** el vigilante de la torre contaba los fallidos de PHP en `failed_jobs`; esa tabla era de Laravel y no nace en la migracion
  base de C# (M5.0.1). La consulta fallaba y la lectura entera de MySQL salia nula. Tambien leia las colas de Horizon y los trabajadores
  de PHP-FPM, que ya no existen.
- **Arreglo:** la torre sin Horizon, sin `failed_jobs` y sin PHP-FPM (C# `f91ccfd`). **Control:** la prueba sobre la base que crea C#
  sale roja con la consulta de vuelta.
- **Patron:** al quitar tablas, buscar quien las lee aunque sea para contar (la regla de las 13 rutas, ahora para tablas).

### BUG-647: Las miniaturas de sesion iban siempre al disco de la maquina, aunque hubiera R2 (RESUELTO 2026-12-20, visto al preparar el combo)
- **Severidad propuesta:** ALTA para el montaje A (con dos nodos api, una miniatura subida a uno daba 404 en el otro)
- **Que pasa:** la subida de la miniatura de sesion forzaba el disco publico (M2.3.5: `thumbnail_path` guarda una ruta, como PHP) y su
  URL siempre era `App:Url/storage/...`. Con una maquina andaba; con varias, el disco de un nodo no lo ve el otro.
- **Arreglo:** con R2 configurado la miniatura va a R2 con la misma ruta y su URL sale del dominio publico de R2; sin R2, como antes
  (C# `1183f97`). **Control:** `MiniaturaDeSesionTest` sale roja con la URL de siempre.
- **Es lo que ya decia decisiones.md 2026-10-29** ("cuando la ruta publica de sesiones pase a C#, las miniaturas pasan a R2"); la
  forma cambia: `thumbnail_path` sigue guardando la ruta y la URL se arma con el dominio de R2 (no la URL completa), sin tocar la
  validacion ni el contrato. `ArchivosTest` afirmaba el comportamiento viejo y salio rojo en el runner 50594352735: actualizada.
- **Pendiente:** si la subida a R2 falla, el almacen cae al disco local y la URL apuntaria a R2 (el borde de siempre del almacen).

## 2026-12-19 — faltas del panel (sesion 85)

### BUG-646: El backend no se instala con el PHP de Ubuntu 24.04: el composer.lock pide PHP 8.4.1 (RESUELTO 2026-12-19, visto en el ensayo de roles)
- **Severidad propuesta:** CRITICA (en el servidor nuevo `composer install` falla y PHP no arranca: ni Filament ni lo poco que queda de PHP)
- **Que pasa:** desde Laravel 12.70 (backend `dac3429`, 2026-10-21) el lock trae Symfony 8, que pide PHP 8.4.1 o mas; `deploy.sh` instalaba
  `php8.3` de Ubuntu 24.04, que es el 8.3.6 (ademas anterior al 8.3.36 que pide la lista por BUG-457). Laragon y el MSI corren 8.4, y el
  ensayo del 2026-12-18 instalo con `--ignore-platform-reqs`: nadie lo vio.
- **Arreglo:** `deploy.sh` instala PHP 8.4 del PPA de ondrej (lo que ya usa el MSI y lo que la lista proponia si apt traia uno viejo) en
  api, sockets y todo; rutas y servicios de FPM en 8.4. En el ensayo: PHP 8.4.28, composer, migraciones y Filament en verde.
- **Patron:** un ensayo con `--ignore-platform-reqs` o con la maquina de siempre no prueba la instalacion: el ensayo de roles parte de
  Ubuntu limpio y corre `deploy.sh` tal cual.

### BUG-645: deploy.sh no instalaba C# en ningun rol y bajaba fs.file-max (RESUELTO 2026-12-19, visto en el ensayo de roles)
- **Severidad propuesta:** ALTA (el montaje A del servidor no habria tenido la Api ni los Workers de C# en ningun nodo)
- **Que pasa:** (1) el encabezado de `docs/infra/deploy.sh` decia que el rol `sockets` lleva la Api de C#, pero el script no instalaba
  .NET ni creaba servicios en ningun rol: el ensayo del 2026-12-18 fue en una maquina con un script propio y no lo vio. (2) fijaba
  `fs.file-max = 2097152`, y en Ubuntu 24.04 viene en 9223372036854775807: lo bajaba.
- **Arreglo:** `aspnetcore-runtime-10.0` (noble-updates) en api, sockets y todo; paso 8 con `eventos-api` (api, sockets, todo) y los
  dos Workers (sockets, todo, decisiones 2026-12-19) con `/etc/eventos/csharp.env`; las instrucciones del codigo de C# al final (R2
  obligatorio con varias maquinas: sin R2 el exporte queda en el disco de un nodo y el enlace lo sirve otro); `fs.file-max` fuera.
- **Control:** el ensayo de roles en el MSI (`eventos-api-dotnet/scripts/ensayo-roles-msi.sh`) corre `deploy.sh` en contenedores de
  Ubuntu 24.04 limpios, un rol por maquina.

### BUG-644: Las capturas de la Ayuda no se rehicieron con Bloqueos, arrastrar y el Escritorio (RESUELTO 2026-12-19, visto en el runner)
- **Severidad propuesta:** BAJA (la Ayuda mostraba el panel de ayer; el producto estaba bien)
- **Que pasa:** la revision "ayuda" del MSI fallo en los dos pushes de la webapp de hoy (50520173004 y 50523814930): 11 capitulos
  con la pantalla cambiada (la pestaña Bloqueos en Personas, "Tambien puedes arrastrarlo aqui" en las subidas, las cifras del
  Escritorio). El commit `8150357` dice "Capturas de la Ayuda al dia", pero solo se rehicieron 2 pasos, y el del Escritorio no
  capturo. Nadie miro el resultado de la revision tras subir. Conteo 1.
- **Arreglo:** revisado el texto de los 11 capitulos (sigue siendo cierto: no nombran las pestañas, el texto de ayuda de las subidas ni
  el contenido del Escritorio) y `pnpm ayuda:capturar` con `AYUDA_REVISADO` de los 11.
- **Patron:** un cambio de pantalla del panel = `ayuda:capturar` en local antes de subir, y despues mirar las dos revisiones del MSI
  (C# y "ayuda" de la webapp), no solo el CI.

### BUG-643: La cruzada del ciclo de la sesion leia el ticket de Expo antes de que C# lo guardara (RESUELTO 2026-12-19, visto en el runner)
- **Severidad propuesta:** BAJA (solo pruebas; el producto hace lo correcto)
- **Que pasa:** `eventos-backend/tests/Cruzadas/CicloDeLaSesionTest.php:86` esperaba el aviso a Expo y enseguida leia `expo_ticket_id`;
  C# (`PushConRegistro`) lo guarda cuando Expo contesta, un instante despues. A ratos la prueba lo veia vacio: runner 50522838470 rojo
  (1 de 342 cruzadas), el anterior 50516153258 verde con el mismo codigo. Conteo 1.
- **Arreglo:** la prueba espera el ticket hasta 15 s, como ya lo hacia `AnunciosTest` (backend `d76c763`).
- **Control:** con 3 s de demora inyectada en `PushConRegistro` antes de guardar el ticket, la prueba vieja sale roja con el mismo error
  del runner y la nueva verde; sin la demora, CicloDeLaSesion, Anuncios y RecibosDeExpo 9/9 contra C#.
- **Patron:** una espera por el efecto visible (el mensaje a Expo) no garantiza el efecto siguiente (el ticket en la base): esperar el
  dato que se lee.

### BUG-642: Cuatro e2e del panel fallan en local sin relacion con el Escritorio (ABIERTO 2026-12-19, visto en la e2e)
- **Severidad propuesta:** MEDIA hasta saber si alguna es del producto (la de Modulos podria serlo)
- **Que pasa:** la e2e completa del panel con `E2E_NEXT=start` dio 94 de 99; cuatro fallan IGUAL con el trabajo del Escritorio guardado
  aparte (mismo commit `8150357`, control hecho), asi que vienen de antes:
  1. `premios-ganados.spec` "sin manage-events": CANJE1 sale "Vencido" y la prueba espera "Sin reclamar". Parece la trampa de BUG-625
     (el mundo sembrado vive el 2026-12-06 y la prueba corre con el reloj real).
  2. `que-le-paso.spec` "desde la fila": no aparece el grupo "Ganó puntos 3 veces" en la historia. Sospecha: la misma trampa de fechas.
  3. `modulos.spec`: tras apagar Agenda y recargar, el interruptor sale encendido. **Puede ser del producto** (el guardado al instante).
  4. `listas-como-filament.spec` "Sesiones cabe a 1440 px": la tabla sobra 3 px (BUG-575 de vuelta).
- Ademas, `identidad.spec` "destacados" fallo una vez en la corrida completa y paso sola al repetirla: conteo 1 (regla de las intermitentes).
- **Sigue:** investigar cada una con su control; la 3 primero.

- **Modulos (2026-12-21): era de la prueba.** La pantalla mueve la fila al instante y guarda en segundo plano; la prueba recargaba
  antes de que respondiera el guardado y lo cortaba. Ahora espera la respuesta (web `ddca39e`): 3 de 3. Matiz de producto: la
  pantalla no muestra que esta guardando. Quedan premios ganados y que le paso (fechas del mundo sembrado), los 3 px de Sesiones
  y la intermitente de destacados. No bloquea la segunda vuelta: solo impide subir la suite completa del panel al runner.

### BUG-641: La e2e de Anuncios esperaba "Programado" en un anuncio fechado el 2026-12-06 (RESUELTO 2026-12-19, visto en la e2e)
- **Severidad propuesta:** BAJA (solo pruebas; el producto hace lo correcto)
- **Que pasa:** `e2e-admin/anuncios.spec.ts` "crear un borrador..." pedia que "Bienvenidos" saliera "Programado"; el seeder lo fecha el
  dia del evento (2026-12-06) y la e2e corre con el reloj real: desde el 7 de diciembre sale "Publicado" y la prueba falla siempre.
  Es la misma trampa de BUG-625 (el mundo sembrado vive el 2026-12-06).
- **Arreglado en:** la prueba espera "Publicado" (una fecha pasada no vuelve a ser futura). Control: la misma corrida antes del
  cambio, en rojo con "Received: Bienvenidos Publicado 06/12/2026 08:00".

## 2026-12-16 — las rutas que seguian en PHP (sesion 82, noche)

### BUG-640: "Asistire presencialmente" guardaba la fecha del favorito en UTC y no en hora de Bogota (RESUELTO 2026-12-16, visto en el codigo)
- **Severidad propuesta:** BAJA (la columna "Fecha favorito" del exporte de favoritos salia 5 horas despues para quien marco Asistire)
- **Causa:** `AsistenciaPresencial` (M4b.7a) escribe `session_favorites` con SQL directo; ahi EF no pasa la fecha por su conversion a la
  hora de la base y fue la UTC.
- **Arreglo:** la hora con `ZonaDeLaApp.HaciaLaBase`, igual en el favorito nuevo de la agenda. Prueba `AsistenciaPresencialTest` (la fila
  dice 10:00 con el reloj sembrado); control: con la UTC dice 15:00. Las filas viejas no se tocan (la funcion aun no esta en produccion).
- **Patron:** fecha escrita con SQL directo sin pasar por la conversion de EF. Buscar `ExecuteSqlAsync` con fechas al portar.

## 2026-12-16 — M4e.10 (sesion 82)

### BUG-639: `SlugDeLaravel` de C# se come los ordinales ("10ª edición" da `10-edicion`; PHP da `10a-edicion`) (ABIERTO 2026-12-16, visto en una prueba)
- **Severidad propuesta:** BAJA (el slug de un evento, de un tipo de sesion o el encabezado de una importacion con "ª" o "º")
- **Que pasa:** `Str::slug` de PHP pasa "ª" a "a" y "º" a "o"; `Api/Comun/SlugDeLaravel` descompone con FormD, que no toca esas dos letras, y
  las descarta. Visto al portar el serial del recap (M4e.5a): `ServicioDeRecapTest` fallo con "Cumbre Ñandú & Café — 10ª edición".
- **Arreglado** solo en el serial del recap (`ServicioDeRecap.SlugSinSeparador`, con su vector de PHP). `SlugDeLaravel` queda igual
  (no bloquea; regla "un bug se anota y se arregla si bloquea o si Kamilo lo decide"): arreglo de dos lineas y un caso en `SlugDeLaravelTest`.

### BUG-638: El organizador que abre a mano una pagina de adentro del panel ve la pagina de error en vez de volver al Data Center (ABIERTO 2026-12-16, visto en la e2e)
- **Severidad propuesta:** BAJA (el organizador no tiene enlaces a esas paginas: entra por `/admin` y ahi si lo lleva al Data Center)
- **Que pasa:** con el rol organizador, `/admin/eventos/1/speakers` (o cualquier pagina de un evento) muestra el error del panel. El
  marco del evento (`eventos/[eventId]/layout.tsx`) pide a la vez quien entra, sus eventos y los contadores; `GET /events` le da 403
  al organizador y ese error llega antes que la redireccion de `quienEntra`. En PHP, `SoloDataCenter` lo devuelve desde cualquier pagina.
- **Visto:** 2026-12-16 en `e2e-admin/data-center.spec.ts` (la primera version de la prueba lo esperaba en el Data Center). Viene de
  antes de M4e.10: la redireccion ya existia, hacia el backend.
- **Sin arreglar** (no bloquea; regla "un bug se anota y se arregla si bloquea o si Kamilo lo decide"). Arreglo probable: en ese
  marco, esperar a `quienEntra` antes de pedir lo demas. La prueba cubre la entrada (`/admin`), que si funciona.

## 2026-12-14 — M4e.2c (sesion 80)

### BUG-633: El ZIP maestro del Data Center en PHP: Excel que no abre, minutos con decimales y contador que baja de mas (RESUELTO EN C# 2026-12-14, M4e.2c)
- **Severidad propuesta:** MEDIA (el boton "Descargar Todo" del Data Center; solo el staff lo ve)
- **Que pasa:** tres fallas de `exportAll` y `ExportMasterZipJob`, vistas al leer el codigo antes de portar:
  1. Con formato Excel el trabajo escribe CSV (`fputcsv`) en archivos con nombre `.xlsx`: Excel no los abre.
  2. El mensaje de la espera hace `(int) ceil($segundos) / 60` (el `(int)` se aplica antes de dividir): dice
     "Intenta en ~29.983333333333 min." en cuanto pasa un segundo.
  3. Al terminar llama `ExportService::markCompleted`, que baja el contador de exportes en cola sin que `exportAll` lo haya subido:
     con uno en cola, deja pedir un tercero.
  Ademas, un `format` que no es texto (un arreglo) da 500 despues de dejar puesta la espera de 30 minutos.
- **Visto:** 2026-12-14. La 1 no se probo abriendo un archivo de PHP en Excel: la cruzada confirma que el `.xlsx` de PHP empieza por
  el BOM de un CSV.
- **Arreglado en:** C# (`GenerarZipMaestro`, `ExportarTodoAsync`). La 1 y la 2 las decidio Kamilo (decisiones.md 2026-12-14); la 3 y
  el formato, sin preguntar. PHP no se toca. Pruebas: cruzadas `M4e.2c` (XLSX contra el exporte suelto de C#, la espera compartida
  con "~30 min" y "~20 min", el contador que no baja) y `ZipMaestroTest`. Controles rojos: CSV dentro del `.xlsx`, minutos con
  decimales y contador bajando.

### BUG-637: La pagina de restablecer la clave manda a una pantalla de la app que no existe, y con el correo mal pegado (ABIERTO 2026-12-14, visto en el codigo)
- **Severidad propuesta:** MEDIA si alguien restablece la clave desde el correo en la app; sin confirmar en un telefono
- **Que pasa:** dos cosas, leidas en el codigo al portar `/password/reset/{token}` (M4e.7a), ninguna probada en un telefono:
  1. La pagina redirige a `eventos://reset-password?token=..&email=..`, pero en eventos-app no encontre una pantalla `reset-password`
     (en `app/(auth)` solo estan `activate-account` y `pending-approval`).
  2. Dentro del `<script>` Blade escribe el enlace con las entidades de HTML: `...token=X&amp;email=Y`. Un script no las traduce, asi
     que la redireccion automatica lleva `amp;email` en vez de `email` (el boton "Abrir EventOS" si lleva el enlace bien).
- **En C#:** portado identico, byte a byte (regla: identico a PHP no se pregunta). Arreglarlo pide decidir primero el punto 1 (si la
  app va a tener esa pantalla o el restablecer se hace en la webapp). PENDIENTES §7.
- **De paso, tambien solo leido:** el display de sesion llama `POST /admin/games/{id}/spin|draw`, que su token de display no tiene
  permitido (`TokenDeOperador`): ese boton deberia dar 401 o 403. Se mira al portar el display (M4e.7d).

### BUG-636: Cruzada intermitente: "retrasar y finalizar antes del fin dejan las mismas horas en C# y en PHP" (ABIERTO 2026-12-14, pruebas, vista 1 vez)
- **Severidad propuesta:** BAJA (prueba; sola pasa)
- **Que pasa:** en la corrida de todas las cruzadas en local (267) salio roja a los 3 segundos; corrida sola dos veces seguidas, verde
  (14 s). No fue una comparacion que fallo sino una excepcion, y no quedo guardado el mensaje (la salida estaba filtrada).
- **Visto:** 2026-12-14, 1 de 267. No toca nada de M4e.4. Conteo: 1. A la tercera se investiga la causa (regla de las intermitentes);
  la proxima vez, guardar el mensaje completo.

### BUG-635: Desde el 2026-12-13 a las 10:00, 93 pruebas de C# con base dan 401: los tokens sembrados vencieron (RESUELTO 2026-12-14, pruebas, sin preguntar)
- **Severidad propuesta:** ALTA para las pruebas (el runner del MSI sale rojo en cualquier subida); el sistema esta bien
- **Que pasa:** `ContratoSeeder` crea los tokens de las personas de prueba con el reloj congelado el 2026-12-06 10:00. Sanctum vence
  un token a los 7 dias de creado (`SANCTUM_TOKEN_EXPIRATION`, 10080 minutos), en PHP y en C#. Las pruebas de C# con base y las
  cruzadas corren con el reloj real: desde el 2026-12-13 a las 10:00 (hora de Bogota) todo pedido con un token sembrado da 401. Es
  la misma familia de BUG-625 (el baneo sembrado que vencia a los 2 dias).
- **Visto:** 2026-12-14, runner 49392828016 (la subida de M4e.2c): C# con base 93 rojas de 524, casi todas "esperaba 200, llego 401".
  El runner anterior (2026-12-13 08:44 UTC, antes de la hora de vencimiento) habia salido verde. Reproducido en local sin los
  cambios de M4e.2c (`Auth.MeTest`: 3 rojas de 4).
- **Arreglado en:** `ContratoSeeder` del backend: los tokens sembrados quedan creados 10 anos adelante (como el baneo de BUG-625). PHP
  de la aplicacion no se toca. Prueba: C# con base en local 524/524 con la base resembrada (antes `Auth.MeTest` 3 rojas de 4, que es
  el control) y 185 contratos de ingreso de PHP en MySQL.

### BUG-634: La cruzada "el programado que crea C# lo entiende el corredor de PHP" falla cada lunes (RESUELTO 2026-12-14, prueba, sin preguntar)
- **Severidad propuesta:** BAJA (solo la prueba; el codigo esta bien)
- **Que pasa:** la prueba pedia que la proxima corrida semanal quedara a 7 dias o menos del inicio de hoy. Un lunes, el proximo
  lunes a las 9:00 queda a 7 dias y 9 horas (7.375): roja. Es lo que hace `now()->next('Monday')` en PHP y lo mismo en C#.
- **Visto:** 2026-12-14 (lunes), al correr la cruzada entera del Data Center para M4e.2c.
- **Arreglado en:** `tests/Cruzadas/DataCenterTest.php` del backend: menos de 8 dias. Control: el mismo dia, con `<= 7`, roja (7.375).

## 2026-12-13 — M4e.1 y M4e.2 (sesion 78)

### BUG-632: El exporte "Favoritos de Sesiones" del Data Center falla siempre en PHP (RESUELTO EN C# 2026-12-13, M4e.2b, sin preguntar)
- **Severidad propuesta:** MEDIA (un boton del Data Center que nunca entrega el archivo; solo el staff lo ve)
- **Que pasa:** `ExportSessionFavoritesJob` escribe `$f->created_at?->format('d/m/Y H:i')`, pero `SessionFavorite` tiene
  `$timestamps = false`: created_at llega como texto y `format()` revienta (`Call to a member function format() on string`).
  La columna es NOT NULL con la hora por defecto, asi que con una sola favorita el exporte falla y llega el aviso de error.
- **Visto:** 2026-12-13, al sacar el SQL de los trabajos de la tanda 1 de M4e.2b contra la base de contratos.
- **Arreglado en:** C# (la fecha sale en `d/m/Y H:i`, lo que el trabajo quiso; Anexo B: es un archivo que baja el staff). PHP no se
  toca. Prueba: cruzada `BUG-632` (PHP revienta; el CSV de C# es el que PHP quiso escribir). Control: con la fecha sin formato, roja.

### BUG-631: Prueba intermitente de C# con base: la lista de quienes miran sale [4,1] en vez de [1,4] (RESUELTO 2026-12-13, prueba, sin preguntar)
- **Severidad propuesta:** BAJA (de pruebas; nada en produccion)
- **Que pasa:** `FachadaInternaTest.Borrar_por_la_API_saca_del_historial_y_avisa_BUG448...` compara `/internal/session/viewers` como
  texto `[1,4]`. C# ordena por la hora de entrada en milisegundos (`AudienciaDelHub.VivasAsync`); si ana y dario entran en el mismo
  milisegundo, el empate sale en el orden del hash de Redis. Node da el orden de llegada. El unico lector, `GameService::getVirtualPool`
  de PHP, hace `merge()->unique()` y sortea: el orden no cuenta, asi que C# no se toca.
- **Visto:** 2026-12-13, runner del MSI de `7d593cc` (run 49049090328): C# con base 523/524; lo demas verde.
- **Arreglado en:** C# (la prueba compara los ids como conjunto, con el porque). Prueba: la sola 3/3 y `FachadaInternaTest` con base
  10/10, sin base 425. Controles: con la lista invertida en C#, verde; con `Take(1)`, roja.

## 2026-12-12 — M4e.1: el Data Center en C# (sesion 77)

### BUG-630: Una prueba de C# con base da 401 desde M4e.1: el token sembrado de kiko se corrio del 11 al 12 (RESUELTO 2026-12-12, prueba)
- **Severidad propuesta:** BAJA (de pruebas; nada en produccion)
- **Que pasa:** M4e.1 (backend `a9242fa`) siembra el token del panel del staff antes que el de kiko: el del staff queda con el id 11
  y el de kiko pasa al 12. `FiltrosDeAccesoTest.Pendiente_de_aprobacion_es_403_como_el_snapshot` armaba `11|contrato-kiko-...` a mano
  y recibia 401 en vez del 403 de "pendiente de aprobacion". Las demas pruebas buscan el token por nombre (buscado en C#, backend y
  e2e). El runner de `cb1aeef` no llego a ese paso (se paro en el orden inverso, BUG-629).
- **Visto:** 2026-12-12, C# con base en local: 523/524.
- **Arreglado en:** C# (la prueba usa el 12, con el porque). Prueba: `FiltrosDeAccesoTest` con base 16/16. Control: la corrida con el 11, roja.

### BUG-629: La comparativa entre eventos y las metas del Data Center salen sin orden en PHP (RESUELTO EN C# 2026-12-10, M4e.1, sin preguntar)
- **Severidad propuesta:** BAJA (en MySQL salen por id y por metrica, por el indice; nadie lo ve hoy, pero nada lo garantiza)
- **Que pasa:** `GET data-center/multi` arma la lista con `whereIn('id', ...)->get()` y `GET data-center/{event}/goals` con
  `dc_event_goals ... ->get()`, los dos sin `orderBy`. MySQL los entrega por id y por metrica (el indice unico `event_id, metric`);
  con otro plan o en sqlite cambian. Lo mismo, ya resuelto con la misma regla en el porte, en las otras listas del Data Center
  (sesiones, patrocinadores, juegos, fotos, acciones, avisos, programados, embeds: decisiones.md 2026-12-10).
- **Visto:** 2026-12-11, runner del MSI de `cb1aeef`: el paso de orden inverso (sqlite) dio 3 rojos de orden (multi, metas, actualizar
  una meta) y 6 de `filters` (columna JSON que MySQL reescribe y sqlite guarda tal cual; no es un bug: diferencia del motor).
- **Arreglado en:** C# `cb1aeef` (multi por id; metas por metrica y id, como MySQL). Los 9 contratos se saltan solo en el orden
  inverso, con su razon (backend, `tests/Contratos/DataCenterTest.php`); en MySQL siguen fijando el orden contra C#. Prueba: orden
  inverso 65 verdes y 9 saltados, MySQL 74/74. Control: el runner de `cb1aeef`, con los 9 rojos.

## 2026-12-09 — M4d.11: el cruce de 4d (sesion 74)

### BUG-628: El mapa de Nginx manda `GET events/support/mine` a C# aunque la ruta este en PHP (RESUELTO 2026-12-09, M4d.11, sin preguntar)
- **Severidad propuesta:** ALTA (de cruce: una ruta que se devuelve a PHP con `descruzar.sh` la sigue atendiendo C#; la salida de
  emergencia no sirve para esa ruta)
- **Que pasa:** el mapa de Nginx convierte cada `{parametro}` en `[^/]+`. `GET /api/v1/events/{eventId}/mine` (cruzada en M4a.5b)
  atrapa tambien `GET /api/v1/events/support/mine`. En Laravel la misma colision ya estaba resuelta con `whereNumber('eventId')`
  (2026-10-21). Con las dos rutas en C# no se nota (ASP.NET prefiere el segmento literal); antes de M4d.10 C# no tenia `support/mine` y
  detras del proxy la ruta habria dado error. El servidor esta en pausa: nadie lo vio.
- **Visto:** 2026-12-09, en la ida y vuelta del cruce de 4d (`probar-cruce-local.sh`, paso 4 "de vuelta en PHP").
- **Arreglado en:** C# `e172883` (`scripts/rutas-lib.sh`): las rutas con `whereNumber` en Laravel llevan solo digitos en Nginx
  (`SOLO_NUMEROS`); `whereNumber` solo existe en esa ruta (buscado en `routes/`). Revisado tambien que ninguna ruta que sigue en PHP
  quede atrapada por una cruzada (las 206 contra `route:list`). Prueba: la ida y vuelta completa (645 revisiones). Control: la primera
  pasada, sin el arreglo, roja en esa ruta.

### BUG-625 (sigue la familia, 2026-12-09): la invitacion sembrada del stand vencio
- La invitacion de Gina (`invitacion-contrato-0001`) vence 3 dias despues del mundo sembrado: el 2026-12-09 a las 10:00. La prueba
  con base de C# (`StandYLeadsTest`, aceptar 20 a la vez) la acepta con `RelojDelMundoSembrado` (C# `7bd355a`) y la cruzada
  (`Cruzadas/StandYLeadsTest`) la deja vigente antes de aceptarla (backend `567a047`). El runner `48409602764` la vio roja (unica
  falla); la C# con base completa en local paso 872.

### El runner `48402162571` rojo sin nada roto: el MSI se actualizo solo
- A las 15:58 del 2026-12-09 `unattended-upgrade` subio `libc6` y reinicio MySQL en medio de la corrida (375 rojos despues de las
  15:59, todo verde antes). No es un bug del producto; queda para Kamilo decidir si el MSI corre las actualizaciones a otra hora.

## 2026-12-08 — M4d.7: la parte en vivo de Mission Control (sesion 70)

### BUG-627: El check-in de un partner por webhook no da los puntos de check-in ni avisa al kiosko (RESUELTO EN C# 2026-12-08, M4d.9, decision de Kamilo)
- **Severidad propuesta:** MEDIA (la persona que entra por el sistema de registro de un partner no recibe sus 50 puntos y el kiosko y
  Pulse no se enteran del ingreso)
- **Que pasa:** `WebhookInboundController` solo hace `$attendee->update(['checked_in_at' => now()])`; no pasa por CheckinService como el
  escaner de la puerta.
- **Visto:** 2026-12-08, leyendo el controlador al portar M4d.9.
- **Arreglado en:** C# `4ffe397` (Kamilo: cuenta como la puerta): da los puntos de check-in y avisa `checkin:update` con el aforo, uno y
  en lote. Contratos `POST webhooks/checkin no da los puntos (PHP)` solo-php y `da los puntos ... (C#, BUG-627)` solo-csharp; la prueba
  con base ve el aviso en el tablero de Pulse. Control: sin los puntos, el contrato de C# rojo.

### BUG-626: El ranking de Event Pulse no desempata: los iguales en puntos y la "ultima accion" de filas de la misma hora salen al azar (RESUELTO EN C# 2026-12-08, M4d.8, sin preguntar)
- **Severidad propuesta:** BAJA (en el tablero proyectado, dos personas empatadas cambian de puesto entre recargas, y la "ultima accion" de
  quien sumo varias cosas a la misma hora puede no ser la ultima)
- **Que pasa:** `PulseController::leaderboard` ordena solo por `SUM(points)` y toma la ultima accion con `orderByDesc('created_at')` y
  `unique('attendee_id')`, sin desempate: MySQL entrega los iguales en cualquier orden (en el hueco, dos corridas seguidas contra PHP en
  MySQL dieron distinto orden de empatados).
- **Visto:** 2026-12-08, en el hueco de M4d.8 (`leaderboard con empates`, escenario `ranking-completo`; en orden inverso y entre corridas).
- **Arreglado en:** C# `d3c3faa`: el ranking desempata por persona (id) y la ultima accion es la ultima escrita (id mayor); igual en las
  demas listas del tablero que PHP no desempata (muro por likes, calificaciones por promedio, gente en sala, ingresos, leads y conexiones
  por hora). Contratos: `leaderboard con empates` pasa a fijar solo los puntos (en PHP y en C#); `GET pulse/{slug}/leaderboard` y
  `con la etiqueta propia del evento` quedan solo-php (y fuera del orden inverso) con sus pares solo de C# (nombres en orden y la ultima
  accion escrita). Control: sin las rutas, los 33 contratos rojos.

### BUG-625: Desde el 2026-12-08 el runner del MSI sale rojo sin nada roto: pruebas de C# que leen el mundo sembrado con el reloj real (RESUELTO 2026-12-08, M4d.8: el runner `48190583306` paso entero, con las dos cruzadas)
- **Severidad propuesta:** ALTA (de pruebas: todo runner rojo esconde un rojo de verdad)
- **Que pasa:** ContratoSeeder siembra el mundo con el reloj congelado el 2026-12-06 a las 10:00; los contratos lo leen congelado, pero
  las pruebas de C# con base (categoria MySql) levantan la Api con el reloj real. Desde el 2026-12-08 a las 10:00: el baneo sembrado de
  Elena (`now()->addDays(2)`) ya vencio (MeTest, FiltrosDeAccesoTest, HubDeTiempoRealTest, PerfilDeAsistenteTest, AsistentesTest,
  IngresoAlEventoTest, RechazosTest x2, AvisoDeCambioDeHorarioTest), la sesion 5 del dia sembrado ya termino (AsistenciaPresencialTest:
  422) y una prueba tenia escrita la fecha 2026-12-06 como futura (CodigosDeAccesoTest: `expired` en true). 12 rojos en
  `48162784554`.
- **Visto:** 2026-12-08, runner `48162784554` (BUG-624), con el codigo de M4d.7 que no toca nada de eso.
- **Arreglado en:** (Kamilo pidio congelar las fabricas; probado asi, rompio otras 13 que necesitan que el tiempo pase de verdad:
  tokens y sesiones del staff, dos pasos, conexiones del hub, webhooks "de hoy". Se cumplio la intencion por otro camino.)
  (1) el baneo sembrado de Elena vence a los 10 anos (33 snapshots y MeTest cambian la fecha); (2) `RelojDelMundoSembrado` en las
  pruebas de C#: una prueba que lee datos sembrados atados al dia los pide con `WithWebHostBuilder(RelojDelMundoSembrado.Congelar)`
  (AsistenciaPresencialTest); (3) la fecha de CodigosDeAccesoTest va al 2036.
- **Las cruzadas tambien (runner `48175585422`, 2 rojos):** usan a proposito el reloj real (TOTP), asi que la prueba pone sus propias
  horas: AsistenciaPresencialTest pasa la sesion 5 a manana (ya habia terminado) y PushProgramadasTest espera tambien la push sembrada
  del 2026-12-06 (ya paso su hora y sale en el mismo despacho) y toma la suya por el titulo. Backend `f1b9c67` y el commit siguiente;
  C# `2a91348`. La categoria MySql de C# ya paso 518/518 en ese runner.
- **Y un contrato de hoy (runner `48183411284`):** `POST admin/attendees/{id}/ban vence sin zona horaria` (M4d.7) mandaba 2026-12-08 18:30
  y el runner corrio a esa hora: el normalizador «ahora» la tapo. Va al 2036 (backend `2f6e672`). Quedan 4 fechas de los snapshots que
  todavia estan en el futuro (09/12 10:00, 10/12 08:00 y 18:00, 13/12 10:00): un runner que corra a menos de 5 minutos de una de
  ellas veria ese rojo pasajero; el riesgo se acaba solo el 2026-12-13 y no se mueven.
- **Revisado y no se toca:** los contratos de PHP congelan el reloj; el normalizador
  «ahora» de los contratos mira el reloj real porque tapa lo que la base escribe con la hora real (solo choco el 2026-12-06 y no
  vuelve: el mundo sembrado ya quedo atras).
- **Control:** el runner `48162784554` (12 rojos en C#) y `48175585422` (C# 518/518; 2 cruzadas rojas, arregladas despues).

### BUG-624: Mission Control no puede poner una sesion en modo Trivia: la configuracion en vivo da 500 (RESUELTO 2026-12-08, M4d.7, decision de Kamilo: migracion de Laravel)
- **Severidad propuesta:** ALTA (la pestana Trivia de Mission Control guarda `interactive_mode: trivia` y la respuesta es un 500; el
  operador ve "Error" y la sesion se queda en el modo anterior; la webapp y la app ya saben mostrar `trivia_enabled`)
- **Que pasa:** `PATCH admin/sessions/{id}/live-config` valida `in:chat,qna,poll,trivia,none`, pero la columna `interactive_mode` de
  `event_sessions` es un enum `chat, qna, poll, none` (migracion `2026_04_06_085014`): MySQL rechaza `trivia`. En sqlite (el paso de
  orden inverso) se guarda, por eso las pruebas de PHP con sqlite no lo veian.
- **Visto:** 2026-12-08, en el hueco de M4d.7 (`PATCH admin/sessions/{id}/live-config cada modo`, la tercera respuesta) contra PHP en MySQL.
- **Arreglado en:** backend (Kamilo 2026-12-08): migracion `2026_12_08_120000_add_trivia_to_event_sessions_interactive_mode` (solo MySQL) que suma
  `trivia` al enum. Contrato `PATCH admin/sessions/{id}/live-config modo trivia como lo guarda Mission Control` (el cuerpo de `saveConfig`
  y la lectura publica) y `cada modo` en 200, contra PHP y contra C# (C# sin cambios de codigo); ya no se salta en orden inverso.
  Control: C# contra la base sin la migracion, los 2 en 500.

## 2026-12-06 — M4d.6: juegos en vivo (sesion 68)

### BUG-623: La ruleta pierde el peso y el color de cada sector, y el jackpot la descripcion y la imagen del premio (RESUELTO EN C# 2026-12-06, M4d.6, decision de Kamilo; la publicacion del ganador queda en PENDIENTES)
- **Severidad propuesta:** MEDIA (todos los sectores pesan 1: la ruleta siempre es pareja aunque Mission Control mande pesos; el premio
  del jackpot sale sin descripcion ni imagen en el Golden Ticket y en game:result)
- **Que pasa:** store valida `config` con reglas por llave y Laravel deja en el arreglo validado solo las llaves con regla: `weight` y
  `color` de cada sector, `prize_description` y `prize_image_url` se descartan. Ademas, la publicacion automatica del ganador queda
  pendiente de moderar y a su nombre (`is_official` no es columna del muro y Laravel la descarta en silencio).
- **Visto:** 2026-12-06, en el hueco de M4d.6 (`POST admin/games ruleta con los valores por defecto`: mando peso 3 y color, guarda 1 y
  el de la lista; `flujo jackpot ...`: el muro no muestra la publicacion).
- **Arreglado en:** C# `63695cd` (Kamilo 2026-12-06): `weight` (entero, minimo 1) y `color` del sector se guardan y la ruleta los usa;
  `prize_description` y `prize_image_url` se guardan y llegan al Golden Ticket y a `game:result`. Contratos solo de C#: peso y color, peso
  invalido (422), el giro con peso, descripcion e imagen; `JuegosEnVivoTest` fija el Golden Ticket. Control: sin el arreglo, los 4 rojos.
- **Pendiente (Kamilo):** la publicacion del ganador aprobada y a nombre del evento pide migracion de Laravel y clientes (PENDIENTES);
  hasta entonces sigue pendiente de moderar a nombre del ganador.

### BUG-622: Unirse al jackpot toma el primer registro de la persona de cualquier evento (RESUELTO EN C# 2026-12-06, M4d.6)
- **Severidad propuesta:** BAJA (alguien inscrito en dos eventos queda "no elegible" en el segundo)
- **Que pasa:** `join` busca `Attendee::where('user_id')->first()` sin el evento del juego.
- **Arreglado en:** C# `8bd9ba5` (`JuegosEnVivo.UnirseAsync`): el registro de la persona en el evento del juego. Prueba:
  `JuegosEnVivoTest.Unirse_usa_el_registro_de_la_persona_en_el_evento_del_juego` (Kiko con un registro antes en otro evento). Control:
  buscando el primero de cualquier evento, 403. Decision "sin preguntar" (regla 26, filtro por evento).

## 2026-12-06 — runner de M4d.5 (sesion 68)

### BUG-621: El contrato de documentos falla desde el 2026-12-06 a las 11:00 por la hora real de la base (RESUELTO 2026-12-06, prueba)
- **Severidad propuesta:** BAJA (de pruebas: el runner del MSI salia rojo sin nada roto)
- **Que pasa:** `documents.created_at` lo pone la base (`useCurrent`, el modelo sin timestamps), asi que el documento que siembra
  ContratoSeeder toma la hora REAL, no la congelada. El escenario `contenido-completo` agrega el Anexo a las 11:00 del 2026-12-06 para
  probar el desempate por fecha; desde ese momento real el sembrado queda despues y el orden se invierte (y seguiria asi siempre).
- **Visto:** 2026-12-06, runner `47673192706` (`GET events/{id}/documents (mismo orden, creado despues)`), repetido en local.
- **Arreglado en:** backend y C# (el escenario fija el documento sembrado a las 10:00 en los dos lados). Prueba: el mismo contrato, en verde.
- **Relacionado, pasajero:** el normalizador marca «ahora» las fechas a menos de 5 minutos del reloj real; solo el 2026-12-06 (el dia del
  mundo de contratos) choca con las horas fijas (8 contratos de agenda y speakers rojos en local a las 11:57). Desde el 2026-12-07 no pasa.

## 2026-12-06 — M4d.5: el stand, los leads y el directorio de patrocinadores (sesion 67)

### BUG-614: El CSV de leads no duplica la comilla que va despues de una barra invertida y Excel corre las columnas (RESUELTO EN C# 2026-12-06, M4d.5, decision de Kamilo)
- **Severidad propuesta:** BAJA (solo una nota o un nombre con `\"` adentro; esa fila sale corrida en Excel)
- **Que pasa:** `fputcsv` de PHP usa `\` como escape: en `C:\"x"` la comilla que sigue a la barra no se duplica y sale `"C:\"x"""`. Un lector
  RFC 4180 (Excel, Google Sheets) cierra la celda ahi y el resto de la fila se corre una columna.
- **Visto:** 2026-12-06, en el hueco de M4d.5 (`GET me/leads/export del pool con celdas dificiles`, nota del lead 963).
- **En C#:** igual a PHP (`Comun/CsvDePhp`, M4e.2 pide las reglas de fputcsv). Prueba: `CsvDePhpTest.La_comilla_despues_de_una_barra_no_se_duplica`.
- **Arreglado en:** C# `78b870a` (Kamilo 2026-12-06): el CSV de leads sale sin escape (`CsvDePhp`, `sinEscape`), cada comilla se duplica.
  Pruebas: `CsvDePhpTest.Sin_escape_cada_comilla_se_duplica` y el contrato solo de C# `GET me/leads/export duplica cada comilla`. Control:
  con el escape de PHP, rojo.

### BUG-615: Transferir el stand deja al nuevo lider tambien como miembro activo (RESUELTO EN C# 2026-12-06, M4d.5, decision de Kamilo)
- **Severidad propuesta:** MEDIA (lo ve el lider y su equipo: cupos mal contados y personas repetidas)
- **Que pasa:** `transferOwnership` no toca la fila de miembro del nuevo lider: aparece en su propio equipo y cuenta dos cupos (`slots_used` 3
  con dos personas). El lider que sale entra por `firstOrCreate` con su correo; si despues el stand vuelve a el, el otro tambien entra por su
  correo y queda con dos filas activas (ida y vuelta: Fabio dos veces, `slots_used` 4 con dos personas). Si el que sale tenia una invitacion
  pendiente con su correo, `firstOrCreate` la devuelve pendiente y pierde el acceso al stand.
- **Visto:** 2026-12-06, en el hueco de M4d.5 (`POST me/stand/transfer y lo que ven los dos despues`, `... ida y vuelta`).
- **En C#:** igual a PHP (`Stand/StandDelPatrocinador.TransferirAsync`), con la fila del stand bloqueada (dos transferencias a la vez no se pisan).
- **Arreglado en:** C# `78b870a` (Kamilo 2026-12-06): la fila del nuevo lider pasa a `removed` (su acceso de vendedor se queda) y el que sale
  reusa la fila que tenga en el stand (por persona o por correo), activa. Contratos solo de C#: `... y el nuevo lider deja de ser miembro` y
  `... ida y vuelta sin filas repetidas`. Control: con lo de PHP, rojos.

### BUG-616: Invitar a alguien que ya es miembro activo crea otra invitacion pendiente (RESUELTO EN C# 2026-12-06, M4d.5, decision de Kamilo)
- **Severidad propuesta:** BAJA (el lider ve a la persona dos veces; si la acepta, queda con dos filas activas)
- **Que pasa:** `addMember` busca si ya esta en el stand solo por `invited_email`; las filas aceptadas por enlace o por id no tienen correo, asi
  que la persona no aparece y se crea otra invitacion.
- **Visto:** 2026-12-06, en el hueco de M4d.5 (`POST me/stand/members a un miembro activo`, Fabio).
- **Arreglado en:** C# `78b870a` (Kamilo 2026-12-06): 409 `ALREADY_IN_STAND` si la persona ya tiene una fila activa o pendiente vigente en el
  stand. Contrato solo de C#: `POST me/stand/members a un miembro activo (C#, 409, BUG-616)`. Control: sin mirar por persona, rojo.

### BUG-617: La Idempotency-Key de los leads no tiene dueño: otra cuenta con la misma clave recibe el lead ajeno (RESUELTO EN C# 2026-12-06, M4d.5; visto bueno de Kamilo el mismo dia)
- **Severidad propuesta:** MEDIA (datos personales: nombre, correo, telefono y empresa del lead; hay que adivinar la clave)
- **Que pasa:** `LeadController::store` guarda la respuesta en `idempotency:lead:{clave}` y la devuelve a cualquiera que mande esa clave, antes
  de mirar quien pide.
- **Visto:** 2026-12-06, leyendo LeadController para M4d.5.
- **Arreglado en:** C# (`Stand/LeadsDelStand`): la clave es por persona (`dotnet:idempotency:lead:{usuario}:{clave}`); un cliente que repite su
  propia clave no ve diferencia. Prueba: `StandYLeadsTest.La_clave_de_idempotencia_de_un_lead_no_le_sirve_a_otra_cuenta`. Control: la clave
  sin la persona, y Dario recibe el lead de Carla.

### BUG-618: La trivia de un stand: la pregunta apagada da puntos y el indice en texto cuenta como incorrecto (RESUELTO EN C# 2026-12-06, M4d.5, decision de Kamilo)
- **Severidad propuesta:** BAJA (puntos que el organizador apago; un cliente que mande el indice en texto siempre falla)
- **Que pasa:** `answerTrivia` no mira si la pregunta esta encendida (pidiendola por id se responde y da el bono: la 953 da 50); compara
  `selected_index === correct_index`, asi que `"0"` nunca es igual a `0` aunque la validacion `integer` lo deja pasar; y responde el bono en
  `points_awarded` aunque los puntos no hayan entrado (tope, rol).
- **Visto:** 2026-12-06, en el hueco de M4d.5 (`... answer apagada`, `... con el indice en texto`).
- **Arreglado en:** C# `78b870a` (Kamilo 2026-12-06): la pregunta apagada (o la de un stand con la trivia apagada) responde 404, el indice se
  compara como numero y `points_awarded` dice lo que entro. Contratos solo de C#: `... answer apagada (C#, 404)` y `... con el indice en texto
  (C#, cuenta)`. Control: con lo de PHP, rojos.

### BUG-619: Dos personas aceptan el mismo enlace del stand a la vez y la segunda pisa a la primera (RESUELTO EN C# 2026-12-06, M4d.5)
- **Severidad propuesta:** BAJA (la primera queda con acceso de vendedor y sin fila en el equipo; el cupo queda mal contado)
- **Que pasa:** `acceptInvitation` mira que la invitacion este pendiente antes de la transaccion; dentro bloquea el stand pero no vuelve a mirar
  el estado, asi que dos aceptaciones a la vez pasan las dos.
- **Arreglado en:** C# (`Stand/StandDelPatrocinador.AceptarAsync`): `UPDATE ... WHERE status = 'pending'` dentro de la transaccion; la segunda
  recibe `INVITATION_NOT_FOUND`. Prueba: `StandYLeadsTest.Aceptar_la_misma_invitacion_muchas_veces_a_la_vez_la_toma_una_sola`. Control: sin
  la condicion, aceptan varias. Decision "sin preguntar" (patron de un solo uso en una sola operacion, Anexo B).

### BUG-620: Dos pedidos a la vez dan 500 en leads, contacto, favorito y trivia (RESUELTO EN C# 2026-12-06, M4d.5)
- **Severidad propuesta:** BAJA (un doble toque devuelve error en vez de "ya estaba")
- **Que pasa:** PHP mira si ya existe y despues inserta; el indice unico frena al segundo con un error de base (500).
- **Arreglado en:** C# (`LeadsDelStand`, `PatrocinadoresDelAsistente`): el duplicado responde lo del repetido (`DUPLICATE_LEAD`,
  `ALREADY_CONTACTED`, favorito marcado, `already_answered`). Decision "sin preguntar" (patron de varios caminos, Anexo B).

## 2026-12-03 — M4d.2: el hueco de salas y totems (sesion 62)

### BUG-613: La salida de una sala sin sesion pone a cada persona 15 minutos mas tarde que la anterior (RESUELTO EN C# 2026-12-05, M4d.4)
- **Severidad propuesta:** MEDIA (los minutos en sala de los reportes salen inflados: la decima persona sale dos horas y media despues)
- **Que pasa:** `SmartAutoCheckoutJob` guarda `scanned_at = $lastEnd->addMinutes(15)` dentro del ciclo; Carbon se modifica, asi que la
  primera sale al fin de la sesion mas 15, la segunda mas 30, la tercera mas 45. El comentario dice "session end + 15min" para todos.
- **Visto:** 2026-12-05, leyendo el trabajo para M4d.4.
- **Arreglado en:** C# `9a813a2` (`Trabajos/Salas/SalidasAutomaticas`): la misma hora para todos. El trabajo de PHP sale del programador.
  Prueba: `SalidasAutomaticasTest.Las_salas_sin_sesion_sacan_a_todos_a_la_misma_hora...` (tres personas, todas a las 12:15). Control:
  sumando 15 minutos en cada vuelta, rojo.

### BUG-612: La lista de quienes estan en una sala responde 500 con alguien adentro (RESUELTO EN C# 2026-12-05, M4d.4)
- **Severidad propuesta:** BAJA (ninguna app usa la ruta hoy)
- **Que pasa:** `RoomCheckinService::getAttendeesInRoom` carga `attendee.user:id,name,email,avatar_url`, pero `avatar_url` es un
  accesor y no una columna de `users`: MySQL responde "Unknown column 'avatar_url'" y la ruta da 500 en cuanto hay alguien adentro.
- **Visto:** 2026-12-05, en el contrato del hueco de M4d.4 (reproducido en tinker).
- **Arreglado en:** C# `9a813a2`: la lista con el avatar de PHP (la foto o el del nombre). PHP queda igual. Prueba: contrato
  `GET events/rooms/{sala}/attendees con gente adentro (C# da la lista, BUG-612)`; el par de PHP fija el 500.

### BUG-611: Quitar todas las salas de un staff sin la llave `room_id` responde 500 (RESUELTO EN C# 2026-12-05, M4d.3; PHP igual)
- **Severidad propuesta:** BAJA (la app manda siempre `room_id`, con null para quitar todas: nadie usa el camino que falla)
- **Que pasa:** `StaffCheckinController::unassign` valida `room_id` como `nullable` y despues lee `$validated['room_id']`; si la llave no
  llega, PHP lanza "Undefined array key" y responde 500 sin quitar nada.
- **Visto:** 2026-12-05, al cerrar el hueco de M4d.3 (contrato sin la llave: 500 y Juan seguia asignado).
- **Arreglo previsto:** en C# (M4d.3), sin la llave cuenta como null (quita todas). PHP queda igual (congelado). El contrato manda null,
  como la app.
- **Arreglado en:** C# `1d8ded7`. Prueba: contrato `POST staff-checkin/unassign sin la llave room_id quita todas (C#, BUG-611)`.
  Control: respondiendo 500 sin la llave, rojo.

### BUG-610: El lote del totem guarda la hora del dispositivo 5 horas corrida (RESUELTO EN C# 2026-12-05, M4d.2; PHP igual hasta el cruce)
- **Severidad propuesta:** MEDIA (los reportes que lean `device_timestamp` ven la hora mal; hoy `scanned_at` usa la del servidor)
- **Que pasa:** el kiosko manda `device_timestamp` como `new Date().toISOString()` (UTC, termina en `Z`). `RoomMovement` lo castea a
  `datetime`: Carbon lo deja en UTC y Eloquent guarda la hora de reloj tal cual en una base que esta en hora de Bogota. Un escaneo de
  las 10:00 de Bogota queda como 15:00.
- **Visto:** 2026-12-03, leyendo `RoomCheckinController::scanBatch` y la migracion `2026_04_20_180000` para el hueco de M4d.2
  (`Carbon::parse('2026-12-06T15:00:00.000Z')->format(...)` da `2026-12-06 15:00:00.000`).
- **Arreglo previsto:** en C# (M4d.2), la hora del dispositivo se pasa a la hora de Bogota antes de guardar, y se corrige con la
  diferencia del reloj (decision de Kamilo 2026-12-03). PHP queda igual (congelado). Prueba en la cruzada: PHP lee la hora que guardo C#.
- **Arreglado en:** C# `Totems/TotemDeSala` (M4d.2): la hora que manda la tablet se lee con su zona y se guarda en hora de Bogota.
  Prueba: cruzada `TotemDeSalaTest` (PHP lee `device_timestamp` en hora de Bogota). Control: guardando la hora UTC como si fuera de
  Bogota, rojo con las 5 horas corridas (`18:03` esperado, `23:03` guardado).

## 2026-12-03 — M4c.7: recordatorios en C# (sesion 61)

### BUG-608: El correo de recordatorio de la sesion favorita llega dos veces (RESUELTO en C#; PHP sale del programador)
- **Severidad propuesta:** MEDIA (lo ve cada asistente con favoritas, en cada sesion)
- **Que pasa:** `SendSessionRemindersJob` corre cada 5 minutos y busca sesiones que empiezan en 55 a 65 minutos: una ventana de 10 con
  vueltas cada 5, asi que cada sesion cae en dos vueltas seguidas y no hay marca de enviado.
- **Visto:** 2026-12-03, leyendo el trabajo para M4c.7.
- **Arreglo (C#, M4c.7, decision de Kamilo):** una marca por sesion en Redis (SET NX, 2 horas). Prueba:
  `Tests/Trabajos/RecordatoriosTest.El_correo_de_la_sesion_sale_una_vez_aunque_la_sesion_caiga_en_dos_vueltas`; control sin la marca, rojo.

### BUG-609: `ReinicioDeContratosTest` falla a veces en el MSI con `event_sessions` distinta (ARREGLADO, de pruebas)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** compara la base de trabajo con la de referencia y corria en paralelo con `FiltroPorEventoTest`, que agrega y borra una
  sesion del evento 2 en la referencia; las dos estaban fuera de la coleccion que corre en serie.
- **Visto:** 2026-12-03, runner `47194584136` (solo esa prueba roja; en local la suite completa paso).
- **Arreglo:** las dos van en la coleccion `EscribeEnLaBaseSembrada`. Sin control reproducible a voluntad (es una carrera); la causa
  quedo a la vista en el codigo.

## 2026-12-03 — M4c.4: registro en C# (sesion 59)

### BUG-607: En el MSI, las cruzadas que leen la cache de PHP no encuentran lo que escribe C# (ARREGLADO, de pruebas)
- **Severidad propuesta:** BAJA (solo el arnes de las cruzadas; en produccion lo fija `Php__Cache__Prefijo`)
- **Que pasa:** `cruzadas-contra-csharp.sh` arrancaba C# con el prefijo de cache por defecto (`eventos_database_eventos_`, base 1), pero
  PHP arma el suyo con el `APP_NAME` y el `CACHE_PREFIX` del `.env` de cada maquina. En Windows coinciden; en el MSI no, y cada lado
  usaba llaves distintas.
- **Visto:** 2026-12-03, runner `47179075583`: rojas solo `Cruzadas/RegistroPublicoTest` (el pase de C# no aparece en PHP) y
  `Cruzadas/RegistroTest` (dc:stats no sube); el resto en verde.
- **Arreglo:** el script le pregunta a PHP su prefijo y su base de cache y se los pasa a C# (`Php__Cache__Prefijo` y
  `Php__Cache__BaseDeRedis`), como el despliegue. Prueba: las 6 cruzadas del registro con `CACHE_PREFIX=msi_` en verde; control: sin
  el arreglo, las mismas 2 rojas del MSI.

## 2026-12-02 — M4c.1: entrada de la persona (sesion 58)

### BUG-606: Con la cuenta bloqueada, el login dice siempre "Intenta en 1 minutos" (RESUELTO en C#; PHP queda igual)
- **Severidad propuesta:** BAJA (texto; el bloqueo dura lo que debe)
- **Que pasa:** `AuthController::login` calcula los minutos con `now()->diffInMinutes($user->locked_until)`; en Carbon 3 sale con
  signo y el `max(1, ...)` lo deja en 1 siempre, con "minutos" en plural aunque falten 29.
- **Visto:** 2026-12-02, escribiendo los contratos de M4c.1 (el 423 con el bloqueo puesto).
- **Arreglo (C#, M4c.1):** los minutos que faltan hasta el fin del bloqueo, hacia arriba, y "1 minuto" en singular. Prueba:
  `Tests/Auth/EntradaDelAsistenteTest.Con_el_bloqueo_puesto_dice_los_minutos_que_faltan` (20 minutos a los 10, "1 minuto" a los 29,5);
  control: minutos fijos en 1, rojo. Va en el Anexo B junto con el bloqueo por quien intenta.

## 2026-12-01 — M4b.5: networking del asistente (sesion 56)

### BUG-605: En el emulador, la opcion elegida del selector de asistencia sale con esquinas cuadradas despues de un toque (ABIERTO)
- **Severidad propuesta:** BAJA (cosmetico; la funcion anda)
- **Que pasa:** en la app (Android, emulador Medium_Phone), "En mi agenda" o "Asistiré presencialmente" elegidos salen redondeados al
  abrir la ficha, pero despues de tocarlos el fondo queda con esquinas cuadradas. Probado sin efecto: fondo siempre puesto, `key` para
  volver a montar, Pressable en vez de ScalePress, borde transparente con overflow, y una capa de fondo fija que solo cambia de
  opacidad. Las demas piezas redondeadas de la pantalla se ven bien (tienen borde).
- **Visto:** 2026-12-02, probando M4b.7a en el emulador (capturas en la sesion 57).
- **Falta:** verlo en un telefono real; si pasa tambien, buscar la causa en la capa nativa antes de otro intento.

### BUG-604: La medicion PHP contra C# del MSI media sobre todo rechazos 429 (ARREGLADO, de pruebas)
- **Severidad propuesta:** ALTA (de pruebas: las cifras que se anotaron para cruzar no median la ruta)
- **Que pasa:** `scripts/medir-cruce.sh` usaba los 10 bearers de ContratoSeeder; con el tope de la API (300 por minuto por persona,
  igual en PHP y en C#) la carga de 400 pedidos por segundo daba 429 a la mitad de los pedidos de PHP y al 68-72 % de los de C#. El
  p95 y la CPU por pedido mezclaban respuestas reales con rechazos cortos. Paso en TODAS las mediciones desde M1.5.5, tambien las
  28 rutas cruzadas el 2026-11-28 (M4a.5b: PHP 47-58 % y C# 10-72 % de errores).
- **Visto:** 2026-12-02, midiendo 4b (M4b.8): el resumen no mostraba los errores; aparecieron al leer los JSON de k6.
- **Arreglo:** medir con 300 personas sinteticas (LoadTestAttendeeSeeder) con token `medicion-{id}`; la linea del roadmap trae los
  errores de cada lado y el script avisa "MEDICION NO VALIDA" con mas de 1 %; toma el candado del MSI. Control: la misma ruta
  (`/me/profile`) con el metodo viejo dio 52,6 % y 68 % de errores; con el nuevo, 0 % y 0 % (PHP p95 5076 ms, C# 4 ms; CPU 33,6 /
  4,2 ms). Falta: volver a medir las 28 rutas de 4a con el metodo nuevo y corregir sus lineas en `proxy/rutas-csharp.tsv`.

### BUG-600: La webapp dice "Pregunta enviada" aunque el servidor la rechace (ARREGLADO en la webapp y la app, M4b.8)
- **Severidad propuesta:** MEDIA (la persona cree que su pregunta llego y no llego: contenido no permitido, tope diario, 403)
- **Que pasa:** `hooks/streaming/useQnA.ts:165-186` no revisa la respuesta y `QAPanel.tsx:47-51` borra el texto y muestra "Pregunta enviada. Aparece publica cuando un moderador la apruebe." siempre.
- **Visto:** 2026-12-02, inventario de errores de 4b en los clientes (M4b.8). Pasa igual con PHP y con C#.
- **Arreglo (2026-12-02, web `8e4cd8e`):** el panel solo dice "enviada" si quedo; si falla, el texto se queda y sale el motivo (textoDelError).

### BUG-601: La app dice "Gracias por tu evaluacion" aunque calificar falle (ARREGLADO en la webapp y la app, M4b.8)
- **Severidad propuesta:** MEDIA (exito falso; la calificacion no queda)
- **Que pasa:** `useSessionRating.ts:43-52` devuelve false en el error pero `session/[id].tsx:161-163` y `AgendaScreen.tsx:945-947` no lo miran; calificar desde el streaming y calificar un speaker no dicen nada. En la webapp movil `rating-pop.tsx:119` hace try/finally sin catch.
- **Visto:** 2026-12-02, inventario de M4b.8.
- **Arreglo (2026-12-02, app `733a30c`, web `8e4cd8e`):** los hooks dejan subir el error y RatingModal (app) y rating-pop (web) lo dicen.

### BUG-602: El texto de los errores de canjear premios nunca se muestra en la webapp (ARREGLADO en la webapp y la app, M4b.8)
- **Severidad propuesta:** BAJA (sale "No se pudo canjear el premio." en vez de "No tienes puntos suficientes.")
- **Que pasa:** `DesafioView.tsx:221-231` y `DesafioM.tsx:194-205` buscan el codigo en `code`, pero PHP (y C#, identico) lo manda en `message` (`abort_if(..., 'INSUFFICIENT_POINTS')`); `desafio-client.ts:71` lee `payload.code`, siempre vacio.
- **Visto:** 2026-12-02, inventario de M4b.8.
- **Arreglo (2026-12-02, web `8e4cd8e`):** textoDelError busca el codigo en `code` y en `message`.

### BUG-603: La persona ve codigos crudos o textos de servidor en ingles en 4b (ARREGLADO en la webapp y la app, M4b.8)
- **Severidad propuesta:** MEDIA (Kamilo 2026-12-01: "una app nunca responde 404")
- **Que pasa:** la app muestra "No se pudo enviar: CONTACT_BLOCKED" (`NetworkingScreen.tsx:104`) y "INSUFFICIENT_POINTS" al canjear (`leaderboard.tsx:334`); la webapp muestra "Backend error 422" en networking (los proxys de Next solo pasan `message` y networking manda solo `code`: `lib/api.ts:104`) y "No query results for model [App\Models\ContactRequest] N" al responder una solicitud que ya no esta; varias pantallas pasan "Too Many Attempts." de un 429. Ademas hay errores en silencio: votar una encuesta cerrada queda como respondida, la foto de perfil de la app no revisa `res.ok`, responder, bloquear y desbloquear en la app no avisan.
- **Visto:** 2026-12-02, inventario de M4b.8 (tabla completa en `docs/contratos/textos-de-error-4b.md`).
- **Arreglo (2026-12-02, textos aprobados por Kamilo; web `8e4cd8e`, app `733a30c`):** textoDelError en los dos clientes, los proxys de Next pasan `code`, y los silencios avisan. Pruebas: textoDelError.test (control rojo) en la webapp; la app sin pruebas ni emulador todavia.

### BUG-599: Premios de PHP: confirmar canjes de otro evento, premio entregado con puntos devueltos y canje que ignora el rol (RESUELTO EN C#)
- **Severidad propuesta:** ALTA (seguridad y puntos: un operador de un evento toca canjes de otro; un premio puede salir gratis)
- **Que pasa (RewardController y RewardService de PHP):** (1) `POST /rewards/confirm` acepta a quien sea admin, admin_content o vendedor en
  CUALQUIER evento, sin comparar con el evento del canje; su `is_super_admin` lee una columna que no existe. (2) `expirePending` lista los
  pendientes vencidos y los cambia sin mirar si siguen pendientes: una confirmacion en el mismo instante deja el premio entregado y los
  puntos devueltos. (3) El canje no revisa el rol del premio (el catalogo lo esconde, el canje lo acepta). (4) Un premio apagado, de otro
  evento o que no existe da el 500 "No se pudo procesar el canje. Intenta de nuevo.".
- **Visto:** 2026-12-01, inventario y contratos de M4b.6.
- **Arreglo (C#, M4b.6, decisiones de Kamilo 2026-12-01):** confirmar solo el operador del evento del canje (404 REDEMPTION_NOT_FOUND al de otro);
  vencer y confirmar solo cambian el canje que sigue pendiente; el canje revisa el rol; premio que no esta o no es para tu rol: 404
  REWARD_NOT_AVAILABLE (el texto en la webapp y la app va en la revision de M4b.8). Prueba: `Gamificacion/PremiosDelAsistenteTest` (con base,
  3 controles) y los contratos en par (1 control). PHP sigue igual hasta el cruce. Anexo B.

### BUG-598: El runner del MSI se cancela a los 30 minutos y nunca llega a C#, cruzadas ni e2e (ARREGLADO, de pruebas)
- **Severidad propuesta:** ALTA (de pruebas: desde el 2026-11-28 ninguna subida se verifico entera en el MSI)
- **Que pasa:** `verificar.yml` tenia `timeout-minutes: 30`; la verificacion entera ya pasa de una hora (contratos de PHP 10 min, orden
  inverso, suite de PHP, C# con base, la lista contra C# ~22 min, cruzadas y e2e). Las corridas 46349737807 (dos veces) terminaron
  "cancelled" en la suite de PHP, sin ningun rojo. El orden inverso ya pasa (BUG-596 arreglado: 589 verdes, 25 saltadas).
- **Visto:** 2026-12-01, log del runner relanzado.
- **Arreglo:** C# `e837e07`: tope de 120 minutos. De paso, `scripts/tormenta-agenda-msi.sh` con permiso de ejecucion en git (el
  `git pull` del MSI lo dejaba sin el y la tormenta de BUG-593 no arrancaba). Se confirma con la corrida de la subida de hoy.

### BUG-597: Networking de PHP: carreras y un id que no existe terminan en 500 o en puntos dobles (RESUELTO EN C#)
- **Severidad propuesta:** BAJA (ningun cliente manda dos veces lo mismo a la vez ni un id inventado; en un evento con mucha gente las
  carreras si pueden pasar con un doble toque)
- **Que pasa (NetworkingController de PHP):** dos `POST /contacts/request` iguales a la vez pasan los dos la revision de la repetida y la
  segunda choca con el indice unico (500). Dos `PUT /contacts/request/{id}` a la vez leen `pending` los dos y aceptan dos veces (avisos y
  push dobles). `POST /contacts/block/{id}` con un id que no existe es el 500 de la llave foranea, y dos bloqueos a la vez el del indice
  unico (firstOrCreate sin candado).
- **Visto:** 2026-12-01, inventario de M4b.5 leyendo el controlador.
- **Arreglo (C#, M4b.5):** la repetida concurrente responde el 409 CONTACT_ALREADY_SENT; la respuesta solo cambia la solicitud que sigue
  pendiente (la otra es el 409 ALREADY_RESPONDED) y los puntos salen una vez; bloquear a quien no existe es el 404 NOT_FOUND y el
  bloqueo concurrente deja uno. Prueba: `Networking/NetworkingDelAsistenteTest` (con base), un control rojo por cada proteccion.
  PHP sigue igual hasta el cruce (M4b.8). Anexo B.

## 2026-11-30 — El runner del MSI (sesion 55)

### BUG-596: El paso de orden inverso de los contratos (sqlite) fallaba con el escenario perfil-completo (ARREGLADO, de pruebas)
- **Severidad propuesta:** BAJA (solo pruebas: el runner del MSI salia rojo y tapaba lo demas)
- **Que pasa:** `verificar.sh` corre `CONTRATO_ORDEN_INVERSO=1 pest tests/Contratos` en sqlite; el escenario `perfil-completo` (M4b.1)
  inserta campos `checkbox_group`, que el enum de field_type de sqlite no tiene (CHECK constraint failed). 14 rojas en PerfilTest.
- **Visto:** 2026-11-30, log de la corrida 46218705016 del runner (la de `ed6dafc`); la lista contra MySQL pasaba entera.
- **Arreglo:** backend `e3750c0`: `escenario()` salta en ese paso los escenarios que usan tipos solo de MySQL (como ya hacia
  PublicoTest con `searchable_select`). Local: 538 verdes y 19 saltadas; el control es la corrida roja del runner.

## 2026-11-29 — M4b.2b: el reinicio de los contratos y el OpenAPI de lo cruzado (sesion 54)

### BUG-595: El OpenAPI de C# no describe las 25 lecturas de 4a que se cruzaron en M4a.5b (ARREGLADO)
- **Severidad propuesta:** MEDIA (pruebas en rojo en el runner; ningun cliente lee el OpenAPI, pero es el contrato escrito de la API)
- **Que pasa:** `OpenApiContraPhpTest` compara cada ruta de `proxy/rutas-csharp.tsv` con el `api.json` de PHP. Las 25 lecturas de
  4a (agenda, tracks, speakers, sponsors, paginas, onboarding, branding, modules, landing, `mine`, `presets`...) salen sin
  parametros (ni el `eventId`: lo lee el filtro `EventoDeLaPeticion`) y sin la forma de la respuesta (`Results.Json` de un objeto
  anonimo). Rojo desde `ae3f515` (M4a.5b, ya subido): el runner del MSI lo tiene que estar marcando desde el 2026-11-28.
- **Visto:** 2026-11-29, suite de C# sin base antes de subir 2b; igual en el commit anterior y con la base.
- **Salida propuesta:** declarar en cada endpoint sus parametros y su respuesta con tipos (como las rutas del panel), sin cambiar lo
  que responde (los contratos lo cuidan). Lo mismo les va a pasar al muro, fotos e historias y el perfil cuando se crucen.
- **Arreglo (C# `36f6428`):** el documento v1 declara el parametro del camino que lee un filtro; `?favorites` atado como texto;
  `.Produces<Forma...>()` con records generados del `api.json` de PHP (`scripts/generar-formas-de-php.py`); 403, 404 y 422 donde
  PHP los declara. La prueba deja de recorrer un componente que ya esta en el camino (la recursion speaker y sesiones cortaba en
  niveles distintos); control: un campo de la sesion cambiado da rojo. `login-slides`, `onboarding` y `landing` van como
  excepcion con motivo (los snapshots de PublicoTest dicen lo mismo que C#; Scramble no lo ve o lo dice de mas). Los tipos de
  las formas son los de Scramble (un `JsonResource` sale como texto): la prueba solo compara nombres. **Para lo que sigue:**
  al cruzar el muro, fotos, historias y el perfil (M4b.8), generar su forma con el mismo script antes de agregarlos a
  `proxy/rutas-csharp.tsv`.

### BUG-594: El reinicio de contratos y cruzadas copiaba sin hora las columnas con DEFAULT CURRENT_TIMESTAMP (ARREGLADO)
- **Severidad propuesta:** MEDIA (solo pruebas: podia esconder o inventar diferencias con PHP)
- **Que pasa:** `ReinicioDeContratos` copia la base de referencia saltando las columnas generadas con `extra NOT LIKE '%GENERATED%'`
  (desde M2.6.5c, por `reward_redemptions.event_photo_prize_id`). MySQL 8 marca `DEFAULT CURRENT_TIMESTAMP` como `DEFAULT_GENERATED`:
  el `created_at` de 28 tablas (historias, anuncios, documentos, encuestas, preguntas, favoritas...) quedaba con la hora real y no
  con la del seeder.
- **Visto:** 2026-11-29, 5 contratos de 2b rojos contra C#: la historia sembrada de Ana salia `«ahora»` y, con fecha del 29 de
  noviembre, no contaba para el limite del dia del 6 de diciembre (201 en vez de 429).
- **Arreglo:** `extra NOT IN ('VIRTUAL GENERATED', 'STORED GENERATED')`. Prueba nueva en `ReinicioDeContratosTest`: cada tabla con
  filas en la referencia queda igual (`CHECKSUM TABLE`); sin el arreglo, roja con announcements, attendee_stories, documents,
  lead_edits, live_poll_votes y mas. La lista entera de contratos se repite despues del arreglo.

## 2026-11-28 — M4a.5b: la tormenta de la agenda y el tope del hub (sesion 53)

### BUG-593: En el peor caso de la agenda, el canario espera 2,7 s mientras 2000 clientes piden la agenda a la vez (ARREGLADO en webapp y app 2026-11-29; MEDIDO en el MSI 2026-12-01; CERRADO 2026-12-18, probado en los clientes)
- **Severidad propuesta:** MEDIA (solo al crear o borrar una sesion con el evento en vivo; mover una sesion va por `data:sync` y sale en verde)
- **Que pasa:** con `data:invalidate` de la agenda, los 2000 clientes la piden a los 800 ms exactos (el debounce del cliente, sin
  reparto: `useDataInvalidation.ts`). C# los atiende todos sin errores y el ultimo tiene la agenda a los 4,0 s (PHP en agosto: 52 s
  con 3000), pero un usuario cualquiera que navega en ese momento espera: canario p95 2664 ms (en reposo 39 ms), veredicto ROJO.
- **Visto:** 2026-11-28, `scripts/tormenta-agenda-msi.sh` en el MSI, corrida "invalidar" (crudos en `/srv/eventos-medicion/tormenta`).
- **Salidas posibles (sin decidir):** repartir el refresco en el cliente (un retraso al azar despues del debounce, como ya hace el
  `connect`), o que crear y borrar una sesion tambien manden el dato (`data:sync`, hoy solo lo hace mover: tocaria PHP). La primera
  es solo de webapp y app.
- **Arreglo (2026-11-29, salida que eligio Kamilo el 2026-11-28):** despues del debounce de 800 ms, la agenda espera un rato
  al azar de hasta 5 s; lo demas sigue a los 800 ms. Webapp `b6d182f` (`useGlobalSocket.tsx`: un solo debounce para avisos y
  encuestas; si en la tanda viene otra entidad, el refresco sale enseguida y trae la agenda con lo demas), 18 pruebas, control
  con el reparto en 0: 6 rojas. App `dae8e80` (`lib/repartoDeAvisos.ts`, que usa `useDataInvalidation.ts`), prueba
  `hooks/__tests__/reparto-de-avisos.test.mjs`, control: rojo. Lo que la prueba no cubre: que el hook de la app use la
  funcion (lo garantiza tsc; no se probo en el emulador). **Falta:** repetir `scripts/tormenta-agenda-msi.sh` "invalidar" con
  el mismo reparto en el simulador (que hoy pide a los 800 ms exactos) y ver el canario en verde, en la subida de 2b.
- **Medido (2026-12-01, `tormenta-agenda-msi.sh` en el MSI, 2000 conexiones):** mover (data:sync) canario p95 14 ms VERDE; invalidar
  con el reparto de 5 s: refresco p95 129 ms, canario p95 53 ms VERDE; invalidar sin reparto (el control): refresco p95 3139 ms,
  canario p95 2779 ms ROJO. El reparto quita la cola sin tocar el servidor.
- **Probado en los clientes (2026-12-18, Kamilo):** el hueco que quedaba (que el hook de la app usara la funcion) cerrado con la app
  real. Contra el hub de C# local se mando el mismo aviso que sale al crear una sesion (`/internal/data/invalidate {agenda}` del
  evento 1, como `AvisosDeCambios`), y se midio desde adentro de cada cliente cuando pide la agenda despues del aviso.
  **App en el emulador de Android** (Expo Go, Sofia, reloj de la app): con el reparto 4,9 / 5,0 / 5,5 / 2,9 / 1,3 / 5,4 s; **control**
  con `REPARTO_AGENDA_MS = 0`: 0,81 / 0,81 / 0,80 / 0,82 / 0,81 / 0,81 s. **Webapp en Chrome** (entrada por el enlace de Mailpit, el
  `router.refresh()` de `/es/agenda`): con el reparto, 16 avisos entre 1,5 y 6,0 s (promedio 3,5 s); **control** con
  `AGENDA_SPREAD_MS = 0`, 16 avisos en 0,8 o 1,7 s (los de 1,7 s caen todos en el mismo milisegundo de cada segundo: Chrome alinea
  sus temporizadores; no es del codigo). Los dos cambios del control se deshicieron con `git checkout` (sin cambios en los repos).

### BUG-592: Las pantallas del operador gastan el tope de 5 conexiones del primer admin del evento (RESUELTO EN C# 2026-12-05, M4d.2b)
- **Severidad propuesta:** ALTA (con dos salas a la vez, la sexta pantalla queda sin tiempo real)
- **Que pasa:** `TokenDeOperador::emitir` (PHP) da los tokens de Mission Control, display, monitor de chat y control de asistencia al
  primer admin del evento, y el hub de C# (`ConexionesDelHub`, M3.1.3) cuenta el tope por cuenta: todas las pantallas de todas las
  salas suman en el cupo de una sola persona. En Node no se veia porque el tope era por proceso.
- **Visto:** 2026-11-28, al revisar el tope de 5 de M3.1.3.
- **Decision:** Kamilo 2026-11-28 (decisiones.md): las pantallas del operador cuentan aparte, con cupo por sesion como el tablero de
  Event Pulse; el 5 queda solo para personas.
- **Arreglo previsto:** en C#: la clave de la conexion de un token con `operador:*` y `sesion:{id}` sale de la sesion y no de la
  persona. PHP no cambia. Con prueba roja (seis pantallas de dos salas con el mismo dueño) y control.
- **Arreglado en:** C# `857cd5c` (M4d.2b): `ConexionesDelHub.LlaveDe` da `-(sesion + 10^12)` a un token de operador con sesion.
  Prueba: `ConexionesDelHubTest.Seis_pantallas_del_operador_de_dos_salas_con_el_mismo_dueno_entran_todas`; control con la llave de la
  persona: rojo ("No se cumplio a tiempo": la sexta no entra).

## 2026-11-28 — M4b.1: el perfil del asistente en C# (sesion 52)

### BUG-590: Guardar los datos del onboarding renumeraba las claves de numeros (RESUELTO EN C# 2026-11-28)
- **Severidad propuesta:** BAJA (ningun cliente usa la ruta hoy)
- **Que pasa:** `PUT /me/onboarding-data` hace `array_merge($actual, $fields)`; con claves de numeros (`{"12": "M"}`, la forma de los
  campos del onboarding por id) PHP las renumera y guarda `{"0": "M"}`: el dato pierde a que campo se referia. Si todas las claves
  quedan seguidas desde 0, se guarda como lista.
- **Visto:** 2026-11-28, en el contrato nuevo de M4b.1 con claves de numeros (snapshot de PHP).
- **Arreglado en:** C# (M4b.1): mezcla por clave; lo que PHP ya dejo como lista se lee con sus posiciones como claves. PHP queda igual
  (congelado, sin consumidor). Anexo B.
- **Prueba:** contrato `... C# las conserva` (solo contra C#), `PerfilDelAsistenteTest` (lo que PHP dejo como lista) y la cruzada
  `MiPerfilTest` (PHP lee las claves intactas). Control: sin leer la lista, rojo.

### BUG-591: El avatar del muro del panel no era el de PHP con nombres con parentesis, `!` o `*` (RESUELTO EN C# 2026-11-28)
- **Severidad propuesta:** BAJA (la imagen sale igual; cambia la URL)
- **Que pasa:** `User::getAvatarUrlAttribute` usa `urlencode`, que codifica todo menos letras, numeros y `-_.`; C# usaba
  `WebUtility.UrlEncode`, que deja `(`, `)`, `!` y `*` sin codificar. Una foto `"0"` tambien contaba como foto (PHP la da por falsa).
- **Visto:** 2026-11-28, en el contrato `PUT me/profile y lo que se lee despues` (nombre "Ana (QA) Torres!").
- **Arreglado en:** C# `Comun/AvatarDePhp` (perfil y muro del panel).
- **Prueba:** `PerfilDelAsistenteTest` (urlencode y foto falsa) y la cruzada `MiPerfilTest` (el avatar de PHP y el de C# son el mismo).
  Control: con `WebUtility.UrlEncode`, rojo.

## 2026-11-28 — M4a.5a: rol solo menu, modulo sin fila, la e2e del tema (sesion 52)

### BUG-589: probar-proxy-local.sh se colgaba en el MSI y dejaba su Nginx vivo (RESUELTO 2026-11-28)
- **Severidad propuesta:** BAJA (scripts de prueba; no toca lo que ve nadie)
- **Que pasa:** en Ubuntu, `curl -X HEAD` espera el cuerpo que anuncia la cabecera y la prueba no terminaba; ademas `nginx -s stop`
  sin su pid apuntaba al Nginx del sistema y el de la prueba seguia ocupando el puerto. Los scripts del MSI no tenian permiso de
  ejecucion en git.
- **Visto:** 2026-11-28, al probar el cruce de las 28 lecturas de 4a detras del Nginx del MSI (regla 29).
- **Arreglado en:** C# `1d2008e` (`--head`, tope de 20 s por pedido, permisos) y `a505acc` (el pid en la carpeta de la prueba).
- **Prueba:** la ida y vuelta del cruce de 4a termino en el MSI con el arreglo. **Control sin registro** (se perdio el chat en el
  apagado del PC): repetir con `-X HEAD` en el MSI cuando el runner y la medicion esten quietos.

### BUG-588: La e2e del tema empujaba /admin/login antes de que Next terminara de hidratar /es/login (RESUELTO 2026-11-28)
- **Severidad propuesta:** BAJA (pruebas; la prueba fallaba siempre en local)
- **Que pasa:** `tema.spec.ts` "de la webapp al panel sin recargar" hacia `router.push("/admin/login")` apenas cargaba `/es/login`. Next
  hidrata la pagina con un `history.replaceState` propio y un push antes de eso se pierde: la URL nunca cambiaba y la prueba caia por
  tiempo. **No era la Api de C# en 5230 apagada** (lo sospeche en la sesion 51 sin confirmarlo): el login del panel no la llama.
- **Visto:** 2026-11-28, en la e2e completa de la webapp (roja tambien sin los cambios del dia). Confirmado con un diagnostico que
  anoto los documentos, el historial y las navegaciones: una sola carga de `/es/login` mas el `replaceState` de Next; esperando a que
  la pagina se asiente, el push llega a `/admin/login`.
- **Arreglado en:** webapp `210c1bc` (`irSinRecargar` espera `networkidle` antes de navegar).
- **Prueba:** `tema.spec.ts` 4/4 dos veces; roja tres veces seguidas sin la espera (control).

### BUG-583 (avance, sesion 52)
- **El rol deja de cerrar** (decision Kamilo 2026-11-28: es solo menu, como en PHP): C# `2fb6ae7` (backend `4d86c51`), webapp
  `7f223ee` (fuera de la lista se le pregunta a la API), app `499dad3` (solo el 403 del modulo de la pantalla). **Modulo sin fila:**
  C# `0b8ae0d` lo cierra con el mismo 403.

## 2026-11-28 — M4a.5a, la puerta de los modulos (sesion 50)

### BUG-587: La webapp guarda speakers una vez por evento y se lo entrega a quien tiene el modulo cerrado (RESUELTO 2026-11-28, sesion 51)
- **Severidad propuesta:** MEDIA (los datos que la API cierra salen igual por la webapp)
- **Que pasa:** `lib/marco.ts` guarda "lo que es igual para todos" una sola vez por evento (`enCompartido`, clave `entidad:{evento}:todos`):
  speakers, agenda, en vivo, destacados, patrocinadores y muro. La primera persona que entra llena la copia con su token y las demas
  la reciben sin que la API las vea. Con un modulo apagado o de otro rol (BUG-583), o solo para un grupo o con check-in (BUG-424),
  quien no lo ve recibe la copia que dejo quien si lo ve. Cerrar la ruta en C# no lo cierra en la webapp.
- **Visto:** 2026-11-28, con la e2e de M4a.5a. Probado solo con speakers; agenda, patrocinadores y muro comparten el mismo patron
  (leido en el codigo, sin prueba).
- **Prueba:** `modulo-cerrado.spec.ts` › `speakers guardado por otra persona no le llega a quien tiene el modulo cerrado` (roja: ve
  los 6 speakers; en `fallasConocidas.ts` como falla esperada).
- **Arreglado en:** webapp `a9d12c2` (decision 2026-11-28 y "sin preguntar" en decisiones.md): `enCompartidoDelModulo` en
  `lib/modules.ts` entrega la copia compartida solo a quien tiene el modulo en su lista (la de cada persona); si la lista no llega,
  pide con su token sin la copia. La usan agenda, speakers, patrocinadores, muro y ranking (en vivo y destacados no tienen modulo).
- **Prueba:** e2e de las cinco copias en `modulo-cerrado.spec.ts` (rojas antes: las cinco filtraban; desafio con la posicion "#4 / 4"
  porque sin datos la pantalla pinta una demo en desarrollo que tambien trae "3.250") y tres unitarias en `compartido.test.ts`
  (control: sin la revision, dos rojas).

### BUG-586: La webapp y la app no tratan el 403 MODULE_NOT_AVAILABLE como "el modulo ya no esta" (RESUELTO 2026-11-28, sesion 51)
- **Severidad propuesta:** ALTA (al apagar un modulo, quien lo tiene abierto ve un error o datos que ya no le tocan)
- **Que pasa, probado:**
  - **Webapp** (e2e con el mock, `modulo-cerrado.spec.ts`): ninguna pantalla mira la lista de modulos (solo el menu la usa). Con el
    403, speakers, anuncios y documentos muestran su vacio ("Sin speakers, aun no se han publicado speakers para este evento"), como
    si el modulo existiera. Sin error en pantalla. Con la pantalla abierta, al llegar el aviso, la lista se va y queda ese vacio. El
    layout pide anuncios y documentos a todos aunque no esten en su lista (`GET /announcements` y `/documents` con 403).
  - **App** (emulador Android, Expo Go, PHP local con anuncios y documentos solo con check-in para Laura, que no llego; PHP ya da
    ese mismo 403): documentos abierto en frio muestra "No se pudieron cargar los documentos." con Reintentar (error en pantalla).
    Anuncios abierto, al volver a pedir (lo mismo que hace el aviso): recibe el 403 (anotado por la consola de la app) y deja la
    lista vieja en pantalla. La app tambien pide anuncios con el modulo cerrado.
- **Visto:** 2026-11-28, al cumplir la condicion de BUG-583 (Kamilo: confirmar con prueba, no con lectura).
- **Prueba:** webapp, `modulo-cerrado.spec.ts` (5 rojas, en `fallasConocidas.ts`). App: sin pruebas automaticas (no tiene corredor
  de pruebas); se probo en el emulador, con capturas.
- **Decision (Kamilo 2026-11-28):** vuelve al inicio con el aviso corto "Este módulo ya no está disponible."; sin lab.
- **Arreglado en:** webapp `7815e99` (`exigirModulo` en las 16 pantallas de modulo, `moduloAbierto` en el marco y el inicio, aviso
  `AvisoDeModulo` en es, en y pt) y app `4192d33` (`GuardiaDeModulos` en el layout de (app) por la lista y por el 403 que avisa
  `lib/api.ts`; los hooks de rutas de modulo no piden si no esta en la lista).
- **Prueba:** webapp `modulo-cerrado.spec.ts` 10/10 (control sin la guardia: rojas). App en el emulador (PHP local, 403 por check-in):
  anuncios abierto recibe el 403 y vuelve al inicio con el aviso; documentos en frio no se pinta ni pide `/documents` (grabacion
  cuadro a cuadro); el inicio ya no pide anuncios ni documentos. El control rojo de la app es la prueba de la sesion 50.

### BUG-583 (avance 2026-11-28)
- **C# hecho** (M4a.5a): `ConAudienciaDelModulo` cierra tambien lo que `ModuleController` saca de la lista: apagado (para todos,
  tambien los admins, como la lista) y de otro rol (los admins del evento pasan). Prueba `FiltrosDeAccesoTest` (roja sin la condicion
  nueva) y contratos `... C# cierra` de speakers y anuncios (rojos con la puerta vieja). Contra PHP siguen los dos snapshots de 200.
- **Condicion de los clientes no cumplida:** BUG-586 y BUG-587. El cruce espera.
- **2026-11-28 (sesion 51):** condicion cumplida (BUG-586 y BUG-587 resueltos). Queda el cruce en M4a.5b, con su dale.

## 2026-11-26 — M4a.4, el aviso a la webapp (sesion 49)

### BUG-585: Moderar el muro desde el panel de C# avisaba al socket antes de soltar la copia de la webapp (RESUELTO 2026-11-26)
- **Severidad propuesta:** BAJA (sin efecto visible hoy: la webapp agrega o saca la publicacion con el dato de `wall:post` y
  `wall:hidden`, sin volver a pedir el muro; quien entraba al muro en ese instante podia ver la copia vieja)
- **Que pasa:** `Muro.CambiarAsync` mandaba `wall:post` o `wall:hidden` por cada publicacion y soltaba `wall` de la webapp al final.
  El resto de los avisos de C# (`AvisosDeCambios`) y de PHP (`InvalidationService::broadcast`) suelta primero la webapp. PHP hace
  lo mismo que hacia C# en `WallController::store` (primero `broadcastPost`); PHP no se toca.
- **Visto:** 2026-11-26, con la prueba del orden de M4a.4 (`tests/Cruzadas/AvisosALaWebappTest`).
- **Arreglado en:** C# (panel de EventOS): primero se cambian las publicaciones, despues se suelta `wall` una vez y al final salen
  los avisos al socket.
- **Prueba:** `muro: publicar y ocultar desde C# suelta wall antes de wall:post y de wall:hidden` (roja antes del arreglo).

## 2026-11-26 — M4a.3, lo mio en un pedido (sesion 48)

### BUG-584: La pieza `muro` de lo mio entrega los likes sin orden (ANOTADO 2026-11-26; sin efecto, C# los ordena)
- **Severidad propuesta:** BAJA (sin efecto visible: la webapp los usa como conjunto, `new Set(mio.liked_ids)` en `lib/social.ts:104`)
- **Que pasa:** `LoMioService::muro` saca los `liked_ids` con un `pluck` sin `orderBy`: el orden depende de la base. Con dos o mas likes
  dentro de las 20 primeras, la corrida en orden inverso (`CONTRATO_ORDEN_INVERSO`) da otro snapshot.
- **Visto:** 2026-11-26, con el escenario `lo-mio-completo` (tres likes dentro de las 20: `[4, 13, 23]` en MySQL y `[23, 13, 4]` invertido).
- **Decision:** PHP no se toca (regla 6, sin consumidor afectado). C# los entrega por publicacion (decisiones.md, 2026-11-26) y el
  escenario deja un solo like dentro de las 20, el de la orilla, para que el snapshot no dependa del orden.
- **Prueba:** `GET events/{id}/mine (lo mio completo, ana)` en verde con MySQL y en orden inverso (control: con tres likes adentro, el
  orden inverso sale rojo).

## 2026-11-25 — M4a.2b, el resto del contenido (sesion 46)

### BUG-583: La ruta de un modulo apagado o de otro rol sigue respondiendo (ABIERTO 2026-11-25; se arregla en C# en M4a.5)
- **Severidad propuesta:** MEDIA (datos que la lista esconde salen por la ruta del modulo)
- **Que pasa:** `ModuleController` saca de la lista un modulo apagado o de un rol que la persona no tiene, pero la puerta de sus rutas
  (`AudienciaDelModulo` en PHP, `ConAudienciaDelModulo` en C#) solo frena por check-in y por grupo. Ejemplo (contratos de M4a.2b):
  con speakers apagado, `GET /events/1/speakers` responde 200 con la lista; con anuncios solo para vendedores, una asistente los lee.
- **Visto:** 2026-11-25, al probar las dos puertas de los modulos en M4a.2b (`modulos-por-audiencia`).
- **Decision (Kamilo 2026-11-25, decisiones.md):** arreglado en C#, en M4a.5 al cruzar las rutas, con dos condiciones: antes confirmar
  que ni la webapp ni la app piden rutas de modulos que no ven (si alguna lo hace, se arregla el cliente primero), y la respuesta
  cerrada es la de PHP al frenar por check-in o grupo (403 `MODULE_NOT_AVAILABLE`). PHP no se toca: su puerta sigue abierta hasta
  que la ruta se cruce.
- **Prueba (cuando se haga):** los contratos de `modulos-por-audiencia` de speakers y anuncios pasan a 403, con control.

### BUG-582: PaginasTest de C# dejaba movido el orden de la pagina del seeder (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (pruebas; el mismo patron que BUG-580)
- **Que pasa:** la prueba de reordenar paginas movia "Mapa del recinto" (sort_order 1 a 2) en `eventos_contratos_base` y no la devolvia.
  Los contratos de paginas que corren despues de las pruebas de C# con base (desde M4a.2b) salian rojos. Antes no se veia porque las
  paginas no estaban en `contratos-csharp.txt`.
- **Arreglado en:** C# `1fd9eb4`: guarda orden y fecha al empezar y los devuelve en DisposeAsync.
- **Prueba:** control contando la base: sin el arreglo, la pagina queda en 2 tras PaginasTest; con el arreglo, 1. Contratos 111/111
  despues de toda la suite de C# con base (437).
- **Patron (2 veces: BUG-580 y 582):** una prueba de C# que escribe en la base de referencia y no la deja como estaba solo se ve si
  los contratos corren despues; por eso la regla de la fase 4 los corre en ese orden.

## 2026-11-25 — M4a.2a, la agenda del asistente (sesion 45)

### BUG-580: OnboardingTest de C# borraba las opciones de la encuesta del seeder (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (pruebas: el MSI salio rojo en `c2ee863` con el contrato `onboarding completo`)
- **Que pasa:** al terminar, la limpieza borraba todas las opciones de la encuesta del evento 1 de `eventos_contratos_base`, tambien
  las 3 del seeder. En `verificar.sh` las pruebas de C# con base corren antes que los contratos: C# veia la encuesta vacia
  (`survey: null`). En local no salio porque los contratos se corrieron antes.
- **Arreglado en:** C# `9156f3e`: guarda las opciones al empezar y las vuelve a poner con sus ids.
- **Prueba:** control contando la base: sin el arreglo, 0 opciones tras OnboardingTest; con el arreglo, 3. Los contratos se
  corrieron despues de las pruebas de C# con base, como en el MSI: 72/72.

### BUG-581: El filtro de miembro del evento dejaba pasar una sesion borrada (RESUELTO 2026-11-25)
- **Severidad propuesta:** BAJA (texto del 404 en rutas con `{sessionId}`; ninguna estaba cruzada a C#)
- **Que pasa:** en PHP `EventSession` usa SoftDeletes: `MiembroDelEvento` y `EventoDeLaPeticion` no ven una sesion borrada y
  responden "Sesion no encontrada.". C# la encontraba y seguia (el .ics daba el 404 del modelo).
- **Arreglado en:** C# `37b9490` (`FiltrosDeAcceso.ConMiembroDelEvento` y `EventoDeLaPeticion.IdAsync` con `DeletedAt == null`).
- **Prueba:** contrato `calendar.ics (borrada)`; control: sin el arreglo, `No query results for model [App\Models\EventSession] 4`.

## 2026-11-25 — M4a.1, publicos de antes del ingreso (sesion 44)

### BUG-578: El 404 de un registro buscado sin id salia sin el punto final de Laravel (RESUELTO 2026-11-25)
- **Severidad propuesta:** BAJA (texto del error; la webapp no lo muestra)
- **Que pasa:** `ModelNotFoundException` de Laravel termina el mensaje con el id (`[App\Models\Event] 9999`) o, si no hay id
  (`firstOrFail()`), con un punto (`[App\Models\Event].`). C# armaba los dos sin punto.
- **Visto:** 2026-11-25, al correr contra C# `GET /api/v1/events/by-slug/no-existe` (PublicoTest): la primera ruta portada que
  busca sin id.
- **Arreglado en:** C# (`ErroresDeLaravel.TextoDeModelo` y `FueraDelEventoException`): sin id, punto final. Las dos esperas de
  `FiltroPorEventoTest` (una fila nueva escrita fuera del evento) pasan a la forma de Laravel.
- **Prueba:** el snapshot de `by-slug que no existe`, rojo contra C# antes del arreglo.

### BUG-579: `ContratoEscenarios` de PHP usaba `DB` sin importarlo (RESUELTO 2026-11-25)
- **Severidad propuesta:** BAJA (pruebas, latente: ninguna prueba de PHP pide `staff-bloqueada`, el unico que lo usaba)
- **Que pasa:** en modo interno, el escenario habria caido con `Class "Database\Seeders\DB" not found`.
- **Arreglado en:** backend (solo pruebas): `use Illuminate\Support\Facades\DB;`, que tambien usan los 3 escenarios de M4a.1.

## 2026-11-25 — La corrida final de la comparacion del panel contra Filament (sesion 43)

### BUG-573: Los encabezados de las columnas que ordenan no salian en mayusculas (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (visual; quedo a medias el arreglo de los encabezados como Lumina de `fafde62`)
- **Que pasa:** en la corrida final de `comparar.mjs`, los encabezados normales ya salen en mayusculas, pero los que ordenan la
  lista no: Agenda (Titulo, Inicio, Fin), Asistentes (Nombre, Registro) y Staff (Nombre, Correo). Se ve en `capturas/03-n.png`:
  "Titulo" e "Inicio" en minusculas al lado de "SALA" y "TIPO".
- **Visto:** 2026-11-25, `design/features/admin/comparacion-2026-11/fichas.json` (pares 03, 24 y 80).
- **Causa:** el encabezado que ordena es un boton (`.adm-orden`) y Chrome les pone `text-transform: none` y
  `letter-spacing: normal` a los botones: `font: inherit` no los trae.
- **Arreglado en:** web `fc9db7c`: `.adm-orden` hereda `text-transform` y `letter-spacing` del th.
- **Prueba:** `e2e-admin/listas-como-filament.spec.ts` ("los encabezados de las columnas que ordenan tambien van en
  mayusculas"): Agenda, Asistentes y Staff, cada boton en `uppercase 1px`. Roja antes del arreglo ("Titulo: none 1px").

### BUG-574: El historial de Emails no paginaba las notificaciones push (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (la lista crece sin limite; Filament pagina el historial de 10 en 10)
- **Que pasa:** en `emails/historial` la tabla de Correos pagina (1 de 5, 107 correos), pero la de Notificaciones push muestra
  todas las filas de una vez (unas 37 en `eventos_db`). La paginacion de las 19 listas de `fafde62` no la incluyo.
- **Visto:** 2026-11-25, `capturas/43-n.png` (par 43).
- **Arreglado en:** web `fc9db7c`: la tabla de push usa `usePaginasDeLaLista` (la lista llega completa del C#, como las otras 19).
- **Prueba:** `listas-como-filament.spec.ts` ("el historial de Emails pagina las notificaciones push"): publica 6 anuncios con
  push (el seeder no trae push), espera el rango y corta con 5. Control: con `Emails.tsx` de antes, roja (no hay pie).

### BUG-575: En Agenda, la accion Borrar de cada sesion se cortaba por la derecha (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (a 1440 px de ancho no se lee la accion; la tabla no cabe en el contenido de 1280 px)
- **Que pasa:** la columna de acciones (Monitor, Editar, Borrar) se sale del recuadro de la tabla y "Borrar" queda cortado en
  "Bo". Ya pasaba en la pasada del 2026-11-24 (`capturas/03-n.png` de ese commit) y la pasada no lo anoto; regla 34: venia de antes
  dice de donde salio, no si se arregla.
- **Visto:** 2026-11-25, `capturas/03-n.png` (par 03).
- **Tambien en Asistentes:** con un registro por aprobar (Aprobar, Perfil y Que le paso) la tabla se salia 57 px; venia de antes
  (medido sin el arreglo de BUG-573). Salio al sacar otra vez las capturas de la Ayuda (vitest: la marca se salia del recorte).
- **Arreglado en:** web `fc9db7c`: en las tablas densas el titulo baja su minimo de 180 a 160 px, las acciones van a 10 px y
  bajan a una segunda linea a la derecha si no caben (antes `nowrap`). Sesiones cabe en una linea a 1440.
- **Prueba:** `listas-como-filament.spec.ts` ("Sesiones cabe a 1440 px"): a 1440 x 900, en Sesiones y Asistentes la tabla no se
  desliza (`scrollWidth - clientWidth = 0`) y Borrar queda dentro. Roja antes (sobraban 23 px en Sesiones y 57 en Asistentes).

### BUG-576: Las pruebas de la Ayuda fallaban en el runner desde los arreglos del panel (RESUELTO 2026-11-25)
- **Severidad propuesta:** MEDIA (pruebas en rojo en el MSI; la Ayuda puede estar mostrando capturas viejas del panel)
- **Que pasa:** el flujo `ayuda` del runner fallo en `ed2f60b` (BUG-570) y `fafde62`: 8 pruebas de `e2e-ayuda` (speakers,
  sponsors, documentos, avisar a todos, soporte, crear tu evento, ponerle la marca, invitar a tu equipo) dicen "la pantalla cambio
  en el paso 1-lista frente a la ultima captura y el capitulo no se toco". Los arreglos del menu, las fotos, la paginacion y los
  encabezados cambiaron esas pantallas; falta revisar captura por captura que el cambio venga de ahi y volver a sacarlas.
- **Visto:** 2026-11-25, corridas 45466155678 y 45485602957 de eventos-web (el CI general de `fafde62` en verde).
- **Causa (tres):** (1) speakers, sponsors, documentos, avisos y soporte: la paginacion y la columna Correo de Soporte, a
  proposito; ningun texto de capitulo los nombra. (2) Crear tu evento e Invitar a tu equipo: Sistema empieza plegado desde
  BUG-568 y la prueba no encontraba el enlace; el capitulo decia "en Sistema, toca" y hay que abrirlo. (3) Ponerle la marca: el
  boton Guardar esta arriba y la pagina, mas larga con el menu nuevo, quedaba bajada del paso anterior.
- **Arreglado en:** web `fc9db7c`: los dos capitulos dicen "abre Sistema y toca", la prueba abre el grupo (`abrirGrupoDelMenu`),
  la marca vuelve arriba antes del paso 5 y las capturas de los 22 capitulos se sacaron otra vez (tambien llevan BUG-573 y 575).
- **Prueba:** la misma revision: `pnpm ayuda:revisar` 22/22 en local; antes 8 rojas, las mismas que en el MSI (control).

### BUG-577: La primera prueba de una corrida de e2e-admin falla en frio y pasa sola (CAUSA HALLADA 2026-12-19: `next dev` en frio; en local, `E2E_NEXT=start`)
- **Severidad propuesta:** BAJA (solo pruebas; el producto no cambia)
- **Que pasa:** en una corrida de 8 archivos (`listas-como-filament marco sesiones agenda asistentes staff emails anuncios`),
  la primera prueba, `agenda.spec` "tracks: crear, editar, ordenar y borrar", fallo a los 26,5 s en un `toBeVisible` (espera de
  20 s); sola paso 2/2 y la corrida completa siguiente paso 29/29. Corria con `next dev` recien levantado (compila cada ruta en la
  primera visita). No es BUG-524 (cerrado: Hangfire en el reinicio).
- **Conteo (regla de Kamilo 2026-11-04: a la tercera se investiga la causa, no se repite la corrida):**
  1. 2026-11-25 (sesion 43): `agenda.spec` "tracks", primera de la corrida.
  2. 2026-12-19 (sesion 85): `asistentes.spec` "lista", primera de la corrida: 30 s cumplidos esperando la descarga del exporte.
  3. 2026-12-19 (sesion 85): `asistentes.spec` "importar", primera de la corrida: 30 s cumplidos esperando la descarga de la plantilla
     (la ruta de descarga compila en su primera visita); el resto 6/6.
- **Investigado (tercer caso, 2026-12-19):** la misma corrida con `E2E_NEXT=start` (`next build` y `next start`, como el runner) paso
  7/7, "importar" en 23,1 s. Causa: la compilacion en frio de `next dev` en la primera visita de cada pagina y cada ruta de descarga;
  no es del producto. Arreglo: en local, la e2e del panel se corre con `E2E_NEXT=start` cuando cuenta como evidencia.
- **Al tercer caso:** ver si es la compilacion en frio de `next dev` (el runner usa `next build`, BUG-545) y, si lo es, calentar las
  rutas antes de la primera prueba o correr local con `E2E_NEXT=start`, con su control.

## 2026-11-24 — El marco del panel contra Filament (sesion 42, lab "Panel nuevo contra Filament")

### BUG-572: La miniatura de la lista de Fotos salia aplastada (25 x 60 px) (RESUELTO 2026-11-24)
- **Severidad propuesta:** MEDIA (visual; salio en la pasada de medicion del panel contra Filament)
- **Que pasa:** la misma causa de BUG-570 (`img { max-width: 100% }` encoge la imagen al ancho de la celda) en otra clase:
  la lista de Fotos usa `.adm-miniatura-foto`, no `.adm-foto`. La nota de BUG-570 decia que su arreglo "vale tambien en Fotos":
  no era cierto para la lista, se dio por hecho sin medirla. Las miniaturas de Sponsors y Premios (`.adm-miniatura`) tenian el
  mismo riesgo: median 96 px de ancho en una celda de 112 px con relleno y se veian de 64.
- **Arreglado en:** web (bloque de arreglos del panel): todas las miniaturas de las listas en 64 x 54 con `max-width: none`
  (decision de Kamilo 2026-11-24: el mismo tamaño en todo el panel); la del Muro conserva sus 40 x 40, tambien con `max-width: none`.
- **Prueba:** `e2e-admin/listas-como-filament.spec.ts` ("la miniatura de la lista de Fotos no se aplasta"): mide 64 x 54 y
  `max-width: none`. Roja antes del arreglo (salia de otra medida). Patron repetido con BUG-570: la regla general de las imagenes
  contra celdas de ancho fijo; toda imagen nueva en una tabla lleva `max-width: none`.

### BUG-571: Paginas y las plantillas de correo dan error 500 al abrirlas en el panel (RESUELTO 2026-11-24)
- **Severidad propuesta:** ALTA (no se podia crear ni editar una pagina ni abrir ninguna plantilla de correo con la direccion)
- **Que pasa:** `EditorConFormato` decidia al abrir si entiende el contenido con `seEntiende` (`src/lib/admin/editor/contenido.ts`),
  que usa `DOMParser`; ese inicializador de `useState` corre tambien cuando el servidor arma la pagina, donde `DOMParser` no existe,
  y Next respondia 500 ("ReferenceError: DOMParser is not defined"). Visto en la pasada de medicion: `paginas/nuevo`, `paginas/1` y
  `emails/invitation`, `welcome` y `welcome_access`. Las e2e de Paginas y Emails pasaban porque llegaban por el menu (la pagina la
  arma el navegador); al recargar o abrir el enlace directo, la arma el servidor.
- **Arreglado en:** web (bloque de arreglos del panel): el servidor dibuja el lugar del editor vacio (`adm-editor--cargando`) y el
  navegador decide y arma el editor al montar (`useSyncExternalStore`, sin diferencias al hidratar).
- **Prueba:** `e2e-admin/editor-en-el-servidor.spec.ts`: entra con la direccion a la plantilla de Bienvenida (HTML real del
  EmailTemplateSeeder) y a la pagina "Mapa del recinto" del seeder y espera 200. Roja antes del arreglo (500 con el error de
  DOMParser en el servidor). La primera corrida en frio dio una vez ERR_ABORTED (el `goto` choco con la navegacion del ingreso):
  la prueba espera la carga antes de ir a la direccion.

### BUG-570: Las fotos de las tablas del panel salian aplastadas (8 x 40 px en Speakers) (RESUELTO 2026-11-24)
- **Severidad propuesta:** MEDIA (visual; Kamilo lo vio en Speakers al comparar con Filament)
- **Que pasa:** la regla general de las imagenes (`img { max-width: 100% }`) encogia `.adm-foto` al ancho que le dejaba la celda:
  `.adm-tabla-foto` media 56 px con 24 px de relleno a cada lado y quedaban 8 px. Medido en el panel de Kamilo con el CSS de antes:
  celda de 56 px y foto de 8 x 40 con la tabla de 1214 px. Filament usa `max-w-none`. Cuanto se aplasta depende de cuanto espacio
  le sobra a la tabla: con los 3 speakers del seeder de pruebas la tabla ensanchaba la columna (88 px) y la foto salia bien.
- **Arreglado en:** web `ed2f60b`: `.adm-foto` con `max-width: none` (vale tambien en Fotos, Muro y el formulario de sesion) y
  la celda de 88 px.
- **Prueba:** `e2e-admin/speakers.spec.ts` ("la foto de la lista sale redonda de 40 x 40"): tamano, forma y la causa
  (`max-width: none`), con una imagen que carga de verdad. Tres controles con medidas no la veian (imagen rota, textos cortos y
  largos); el cuarto, sobre la causa, sale rojo con el CSS de antes. Leccion: cuando la falla depende de los datos, la prueba va
  sobre la causa.

### BUG-569: La e2e de la torre falla porque `web-e2e` sale "sin señal" (ABIERTO)
- **Severidad propuesta:** BAJA (pruebas: `torre.spec.ts`, "el super_admin entra por el menu...", 2 corridas seguidas en local el
  2026-11-24; el menu ya andaba, falla despues)
- **Que pasa:** `web-e2e` (el vigilante de Next de la e2e, cada 10 s) sale con la X de sin señal: la torre lo recuerda de corridas
  anteriores (`torre:servidores`, un dia) y el reporte actual no estaba. Medido: hubo 3 minutos sin reporte de `webapp:web-e2e:next`
  con el `next dev` de la e2e arriba; despues volvio a reportar cada 10 s. Ademas la Api local (5230) y la de la e2e (5092) escriben
  la torre en la misma base 2 de Redis y se mezclan sus servidores. No se busco aun por que el vigilante calla esos minutos.
- **Propuesta:** investigarlo aparte (regla 34); en el MSI la e2e corre con `next build` y Redis limpio, ver si alli tambien falla.
- **2026-11-24 (bloque de arreglos):** la misma prueba fallo otra vez por otra causa: el disco del PC al 93 % pone la X en todos los
  nodos, sin nada roto. La prueba ahora mide la señal ("N de N reportando" y ningun "sin señal") en vez de la X; control: forzar
  `web-e2e` sin señal la pone roja. La causa de este BUG (el vigilante que calla minutos) sigue sin investigar.

### BUG-568: El menu del panel no copiaba el de Filament (sin iconos, sin grupos plegables, espacios en cero) (MENU RESUELTO 2026-11-24; faltan pestanas, tablas y la parte 2)
- **Severidad propuesta:** MEDIA (visual: la regla del panel es copiar Lumina como se ve hoy en Filament, decision de Kamilo
  2026-10-25; Kamilo lo vio al comparar los dos paneles)
- **Que pasa:** medido en el navegador en Agenda > Tracks a 1568 px (lab, version 2): el menu no tenia iconos (0 de 26; Filament
  23 de 23, Heroicons outline de 15 px), ni grupos plegables (Filament 6, Sistema plegado), ni el espacio entre grupos (0 contra
  28 px) ni del titulo a la primera opcion (0 contra 12) ni entre opciones (0 contra 4); opcion de 37 px y 14 px al 60 % contra 30 px y
  13,5 px en el gris de Filament; menu de 256 contra 320 px; barra de 64 contra 52 px; contenido sin el maximo de 1280 px. Los
  espacios en cero tenian una causa: `.adm-grupo` estaba dos veces en `admin.css` (el titulo del menu y el fieldset de los
  formularios) y la segunda regla le borraba el espacio a la primera.
- **Arreglado en (parte 1, el menu):** web `019b291`: iconos sacados de los mismos SVG de Filament (`vendor/blade-ui-kit/blade-heroicons`),
  grupos plegables con la flecha de Filament y el estado en una cookie HttpOnly que lee el servidor (regla 30; Sistema plegado;
  guardada por una ruta: con `localStorage` el menu saltaba de cerrado a abierto al cargar y con una Server Action la pagina se
  refrescaba y cancelaba el clic siguiente, las dos cosas las cazaron las e2e), clase propia `.adm-lado-grupo`, las
  medidas y los tonos de Filament en Noir y Lux (tokens `--lum-menu-*`), barra de 52 px y contenido centrado a 1280 px.
- **Prueba:** `e2e-admin/marco.spec.ts` (medidas en Noir, tonos en Lux, plegar y recordar, el HTML del servidor ya plegado), roja antes; controles: sin el espacio
  de 12 px, rojo; la ruta sin guardar la cookie, rojo. Las e2e que usan Sistema lo abren antes (`abrirGrupoDelMenu`): eventos, staff,
  webhooks y torre; anuncios, ayuda, emails y soporte en verde sin cambios.
- **Falta (siguientes partes):** iconos de las pestanas, encabezados de tabla y "por pagina" (parte 1, siguiente commit);
  notificaciones y buscador global (parte 2, con C#, se propone aparte).

## 2026-11-24 — Encontrado en la prueba de M3.4.2 en el emulador de Android (sesion 42)

### BUG-567: En local con EN_LA_RED, los avisos de C# al hub se perdian por "localhost" (RESUELTO 2026-11-24)
- **Severidad propuesta:** MEDIA (solo local: en produccion `Servicios__Socket__Url` es `https://socket.<dominio>`; pero invalido el
  paso 9 de la prueba de M3.4.2: ocultar en el panel no se repartia)
- **Que pasa:** `api-local.sh` ponia `Servicios__Socket__Url=http://localhost:5230`. Con `EN_LA_RED=1` la Api escucha solo en IPv4
  (`0.0.0.0:5230`); en Windows .NET prueba primero `::1`, que tarda 2,0 s en fallar (medido: `[::1]:5230` 2,003 s,
  `127.0.0.1` 2 ms), y `AvisosDeCambios` corta a los 2 s: "No se pudo avisar a http://localhost:5230/internal/broadcast"
  (`TaskCanceledException`) y `wall:hidden` no salia. Los avisos de PHP no fallaban (usan `127.0.0.1`).
- **Visto:** 2026-11-24, Kamilo oculto "muro desde android m342" (fila `hidden` a las 12:32:22) y la webapp la seguia mostrando; el
  registro de la Api tenia el aviso cancelado.
- **Arreglado en:** C# `29aa974`: `api-local.sh` usa `http://127.0.0.1:5230` (sirve con y sin `EN_LA_RED`).
- **Prueba:** el paso 9 repetido con la Api reiniciada: otra publicacion ocultada desde el panel desaparece de la webapp en menos de
  1 s sin recargar, la app recibe `wall:hidden` (`id: 105`) y la quita, y el registro no tiene ningun aviso cancelado. El rojo es
  la primera corrida (con `localhost`).

### BUG-566: Chrome pintaba de azul los campos autocompletados del panel, en Noir y en Lux (RESUELTO 2026-11-24)
- **Severidad propuesta:** MEDIA (visual: el login y cualquier campo que Chrome llene se ven con el azul de Chrome, fuera del
  sistema Noir/Lux; en Lux el texto pasa a negro puro)
- **Que pasa:** Chrome marca el campo como `:autofill` y le pone su fondo (`rgba(70, 90, 126, 0.4)` en oscuro, `#E8F0FE` en claro)
  y su color de texto con `!important` de la hoja del navegador, que el CSS de la pagina no puede pisar con `background-color`.
  `admin.css` no tenia regla para ese estado. Se vio el 2026-11-24 en el login del panel con la cuenta guardada en Chrome; se dio
  primero por "de antes" (regla 34 de BUENAS-PRACTICAS).
- **Arreglado en:** web `b09bb5f`: `.adm-input:-webkit-autofill` (y `:hover`, `:focus`) con una transicion de
  `background-color` de 99999 s (el cambio al azul de Chrome nunca termina: el campo se queda en `--lum-campo`, tambien
  translucido) y `-webkit-text-fill-color` y `caret-color` en `--lum-t`. Vale para todos los campos `.adm-input` del panel.
- **Prueba:** `e2e/autocompletado-admin.spec.ts` (Noir y Lux, correo y clave): fuerza el estado con el depurador de Chrome
  (`CSS.forcePseudoState` con `autofill`) y compara fondo y color del texto con el campo sin autocompletar. Roja antes (Noir: el
  azul; Lux: `#E8F0FE`). Controles: sin la transicion, rojo en los dos temas; sin `-webkit-text-fill-color`, rojo en Lux (negro
  puro en vez de `--lum-t`; en Noir el blanco de Chrome coincide con `--lum-t`).
- **Queda fuera:** la webapp (`/[locale]`) tiene sus propios campos; no se reviso aqui.

### BUG-565: El panel (y la webapp) quedaba sin tema al pasar de uno al otro sin recargar (RESUELTO 2026-11-24)
- **Severidad propuesta:** ALTA (el panel se ve distinto, sin Noir ni Lux, cada vez que se llega desde la webapp; React avisa en
  la consola "Encountered a script tag while rendering React component")
- **Que pasa:** el tema lo ponia un `<script>` inline en el `<head>` de cada layout raiz (`/admin` y `/[locale]`). Al cargar, va
  en el HTML del servidor y corre. Pero la webapp y el panel tienen cada uno su `<html>`: al navegar de uno al otro sin recargar
  (Next 16 lo hace sin recargar), React arma el `<html>` nuevo en el navegador, crea el `<script>`, no lo ejecuta y avisa;
  `data-theme` queda vacio. Reproducido con `next.router.push('/admin/login')` desde `/es/social`. El comentario de
  `ThemeProvider` decia que ese script "si es safe en Next 16".
- **Las dos formas de Next pedidas, probadas y descartadas (con la misma prueba):**
  - `next/script` con `beforeInteractive`: en el router de app tambien devuelve un `<script>` que React arma
    (`self.__next_s.push(...)`, `next/dist/client/script.js`): sin tema al navegar, y ademas el tema llega ~37 ms DESPUES de la
    primera pintada (lo corre el arranque de Next): parpadeo en Lux.
  - Archivo estatico con `<script src async>`: React lo carga una sola vez (recurso) y no lo vuelve a correr al cambiar de
    layout: sin tema al navegar; y llega ~125 ms despues de la primera pintada.
- **Arreglado en:** web `4c6dc93`: `ScriptDelTema` (componente de cliente) en los dos layouts. Con `useSyncExternalStore`
  devuelve el `<script>` solo en el HTML del servidor y al hidratar (se hidrata, no se crea: React no avisa); en un render del
  navegador no hay `<script>` y la misma funcion corre en `useLayoutEffect`, antes de pintar. El texto del script sale de esa
  funcion (`toString`), una sola fuente. Corregido el comentario de `ThemeProvider`.
- **Prueba:** `e2e/tema.spec.ts`: de la webapp al panel y del panel a la webapp sin recargar (verifica que no recargo), en Lux:
  `data-theme="lux"` y ningun aviso de React (rojas antes); y al cargar `/admin/login` y `/es/login` en Lux el tema esta antes de
  la primera pintada y no hay aviso de hidratacion (guardia contra el parpadeo: verdes antes y despues; rojas con
  `beforeInteractive` y con el archivo). Controles: sin el `useLayoutEffect`, rojo al navegar; con el `<script>` siempre, vuelve
  el aviso de React y la prueba lo caza.
- **Pendiente de ver en el MSI:** la prueba se corrio contra `next dev`; la e2e del MSI la corre con `next build` + `start`.

### BUG-564: El hub rechazaba con 403 a la app de Expo: React Native SI manda Origin (RESUELTO 2026-11-24)
- **Severidad propuesta:** CRITICA (la app en Android, y por la misma causa en iPhone, quedaba sin tiempo real: chat "Offline", sin
  muro en vivo ni avisos; en produccion igual)
- **Que pasa:** M3.1.6 supuso que la app no manda la cabecera Origin y por eso la lista `TiempoReal:OrigenesPermitidos` solo
  lleva la webapp. El WebSocket de React Native la manda con la direccion del propio hub (ws -> `http://`, wss -> `https://`, el
  puerto solo si no es el de siempre): en el emulador `http://192.168.50.142:5230`, en produccion `https://socket.<dominio>`. Como
  no esta en la lista, 403 en el saludo; `realtime.ts` reintenta en silencio (`LogLevel.None`) y la app solo muestra "Offline".
  Node no lo vio nunca: socket.io no revisaba el origen en el WebSocket. El kiosko tampoco "no manda Origin" (es un navegador):
  en produccion vive en `<webapp>/kiosko` y su origen es el de la webapp (si pasa); en local (Vite, 5173) no estaba en la lista de
  `api-local.sh`.
- **Visto:** 2026-11-24, emulador `Medium_Phone` con Expo Go 55: desde adentro de la app (depurador de Hermes), un WebSocket al hub
  con el Origin de React Native da `403 Forbidden`, con el de la webapp abre; el mismo token desde el PC conecta en 10 ms.
- **Arreglado en:** C# `8a78658`: `HubDeTiempoReal.EsSuPropioOrigen`: pasa, aunque no este en la lista, el origen igual a la
  direccion del hub calculada DESPUES de `UseForwardedHeaders` (esquema de X-Forwarded-Proto, host de Host; puerto por defecto 443
  o 80). `api-local.sh` deja entrar al kiosko local (5173) y su comentario ya no dice que la app y el kiosko no mandan Origin.
- **Por que es seguro (confirmado, no supuesto), 2026-11-24:** ningun navegador llega al hub con ese origen porque en produccion
  nada sirve paginas en el dominio del hub:
  - Nginx (bloque del socket de `docs/infra/deploy.sh`) solo deja pasar `/tiempo-real` y `/internal/`; lo demas, 404. Probado con
    Nginx 1.29.1 real y ese bloque copiado tal cual: `/`, `/scalar`, `/openapi/v1.json`, `/api/v1/health`, `/storage/...` e
    `/index.html` dan 404.
  - La Api en produccion no sirve ninguna pagina: no hay `UseStaticFiles` ni `MapStaticAssets` ni respuestas `text/html`; Scalar y
    `/openapi/v1.json` solo se publican si `App:Env` no es `production`, y `appsettings.json` lo trae en `production` (solo
    `appsettings.Development.json` lo cambia a `local`). Probado: la Api con `ASPNETCORE_ENVIRONMENT=Production` da 404 en
    `/scalar`, `/scalar/v1`, `/openapi/v1.json`, `/`, `/index.html`, `/storage/x.png` y `/favicon.ico`. Control: en desarrollo
    `/scalar/v1` da 200 `text/html` (el 404 de produccion no es por una ruta mal escrita).
  - Los archivos subidos van a R2 (`AlmacenDeArchivos`); si R2 falla, al disco publico de PHP, que se sirve en `App:Url/storage`
    (el dominio de PHP), nunca en el del hub. Las unicas descargas de la Api (`Results.File`: exportaciones CSV/Excel, plantilla de
    importacion, spec de webhooks) son de la API del panel, con sesion, como adjunto, y no son HTML.
  - En desarrollo Scalar SI es una pagina en el mismo origen que el hub (`http://<ip>:5230/scalar`): es nuestra y solo existe en
    local.
- **Detras de Nginx (lo que ve la Api en produccion):** la app manda `https://socket.<dominio>` y la Api escucha en http. Nginx
  termina el TLS en los dos modos de `deploy.sh` (certificado de origen de Cloudflare con `ROL != todo`, certbot con `ROL=todo`) y
  manda `Host $host` y `X-Forwarded-Proto $scheme` (`https`) desde 127.0.0.1, que es proxy de confianza por defecto
  (`App:TrustedProxies`). Prueba con Nginx real + TLS (certificado de prueba), la Api en `Production` y solo la webapp en la lista:
  Origin `https://socket.eventos.test` 101; `http://socket.eventos.test` 403; `https://socket.eventos.test:8443` 403;
  `https://atacante.example` 403; la webapp 101; sin Origin 101; directo a la Api sin Nginx con Host del socket y Origin https 403
  (sin X-Forwarded-Proto la Api ve http: el esquema sale de Nginx). Conexion SignalR completa por Nginx con token real y el Origin de
  la app: entra, `join:session` y `chat:send` vuelve por `chat:message`; con otro Origin, rechazada. Control: sin el arreglo, el
  primer caso da 403 por Nginx tambien.
- **Pruebas:** C# `OrigenDelHubTest` (19, sin base: la regla con esquema, host, puerto, mayusculas, `null`, rutas; y
  `ForwardedHeadersMiddleware` con las opciones de `ProxiesDeConfianza`: desde 127.0.0.1 X-Forwarded-Proto vale, desde otra IP no)
  con control (la funcion vacia: 7 en rojo) y `SalasDelHubTest.El_origen_con_la_direccion_del_propio_hub_entra...` (MySQL, la
  lista vacia) con control (sin la llamada en el middleware: rojo). Suite sin base 304/304, transversales y TiempoReal con MySQL
  122/122, cruzadas del hub 8/8.
- **Leccion:** "la app no manda Origin" se supuso sin probarlo en un telefono; Expo solo se habia probado contra Node, que no
  revisaba el origen en el WebSocket. Lo que se supone de un cliente se prueba con ese cliente.

## 2026-11-23 — Encontrado al portar el chat, la asistencia y la audiencia a C# (bloque 3.2, sesion 41)

### BUG-563: Sin Redis al arrancar, el canal de configuracion del hub tumbaba la Api (RESUELTO 2026-11-23)
- **Severidad propuesta:** ALTA (con Redis caido la Api entera no arrancaba, en vez de responder "degraded")
- **Que pasa:** `CanalDeConfiguracion` (M3.2.6) se suscribia a `hub:config` en un BackgroundService sin atrapar el error; un
  BackgroundService que falla detiene el host. En local no se vio porque Redis estaba prendido.
- **Visto:** 2026-11-23, el `verificar` del MSI de `bf5eca6` (4 rojas en la pasada sin base: `SistemaTest` y `ModoContratosTest`).
- **Arreglado en:** C# `d6795bd`: reintenta cada 5 s. Prueba: la suite sin base (la misma que fallo en el MSI). Leccion: correr
  tambien en local la pasada sin base antes de subir.

### BUG-562: La asistencia por sesion se guardaba 5 horas corrida (RESUELTO EN C# 2026-11-23)
- **Severidad propuesta:** ALTA (dato: el Data Center, los CSV y el Recap del asistente dicen 15:00 a quien entro a las 10:00; las
  sesiones despues de las 7 de la noche quedan en el dia siguiente)
- **Que pasa:** el socket anota la hora en UTC (`toISOString`, con `Z`) y `FlushSessionAttendanceJob` de PHP la pasa tal cual a
  `joined_at` y `left_at`; el cast `datetime` de Laravel la guarda con la hora UTC como si fuera de Bogota. La duracion salia bien.
- **Visto:** 2026-11-23, al portar el trabajo (M3.2.3); comprobado con tinker (`2026-12-06T15:00:00.000Z` queda `2026-12-06 15:00:00`).
- **Arreglado en:** `GuardarAsistenciaDeSesiones` de C# (Hangfire, cada minuto) guarda la hora real y sin fracciones (decision de
  Kamilo: arreglar; no hay datos viejos que mezclar). El horario de PHP se apago (`routes/console.php`). Prueba: cruzada
  `ChatYAsistenciaDelHubTest` "con lo mismo en Redis..." (mismas filas y duraciones que PHP, la hora fija la real); control: la hora
  corrida como PHP, rojo.

### BUG-561: Borrar desde el socket un mensaje que no estaba en el historial borraba otro (RESUELTO EN C# 2026-11-23)
- **Severidad propuesta:** ALTA (dato: el moderador borra un mensaje y desaparece el ultimo de la sala, que era de otra persona)
- **Que pasa:** `chat:delete` de Node busca el mensaje en los ultimos 20 de Redis; si no esta (mas viejo, o un id de la base que la
  app cargo por la API), le manda a PHP el pedido sin autor ni texto, y `InternalChatController::borrarMensaje` borra
  `latest('id')` de la sala sin mas filtro.
- **Visto:** 2026-11-23, leyendo `chat.ts` y el controlador para M3.2.1 (no reproducido contra Node).
- **Arreglado en:** `ChatDelHub.BorrarAsync`: sin el mensaje en el historial se avisa el borrado a las pantallas, pero en la base no se
  toca nada (el admin lo borra por la API, BUG-448). Prueba: `ChatDelHubTest` "Borrar_es_solo_del_admin..."; control: borrar igual
  sin historial, rojo.

### BUG-560: El texto del chat se limpiaba solo cuando el lote traia un mensaje (RESUELTO EN C# 2026-11-23)
- **Severidad propuesta:** BAJA (con varios mensajes en 200 ms, las etiquetas HTML quedaban en `chat_messages.body`)
- **Que pasa:** `guardarMensaje` usa `ChatMessage::create` (dispara HasSanitizedHtml: `trim(strip_tags)`); `guardarLote` usa
  `ChatMessage::insert`, que no dispara eventos del modelo. Node manda uno u otro segun cuantos junto.
- **Arreglado en:** `GuardadoDelChat` limpia siempre (lo que pedia el modelo). Lo que se reparte en vivo y el historial de Redis van
  tal cual, como Node. Prueba: `ChatDelHubTest` "Un_mensaje_llega..." y la cruzada del chat; control: sin limpiar, rojo.

### BUG-559: El modo lento por sesion se perdia al reiniciar el socket y no llegaba a todos (RESUELTO EN C# 2026-11-23)
- **Severidad propuesta:** MEDIA (Mission Control pone 10 s a una sesion y, tras un reinicio de Node, vuelve a 2 s sin que nadie lo vea)
- **Que pasa:** Node guardaba el modo lento de cada sesion en un mapa en memoria (`sessionSlowMode`), lleno solo por el aviso de
  `/internal/session-config`; al reiniciar quedaba vacio. La pausa y las palabras del evento vivian 5 min en la memoria de cada proceso.
- **Arreglado en:** `ConfiguracionDelChat`: el modo lento de la sesion sale de la base (`event_sessions.slow_mode_seconds`, lo que
  guarda SessionConfigController), si no el del evento, si no 2 s; los cambios llegan a todas las copias por el canal `hub:config`
  (M3.2.6). Decision de Kamilo. Prueba: `ChatDelHubTest` "El_segundo_mensaje..."; control: sin el de la sesion, rojo.

## 2026-11-22 — Encontrado al portar la entrada del socket a C# (M3.1.2, sesion 40)

### BUG-558: CruceDeRedisConNodeTest "empezando por el hub" fallo una vez en una corrida combinada (CERRADO 2026-11-23: la prueba se borro con Node, M3.5.3)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** en la primera corrida del hub junto con las transversales (justo despues de compilar), "El_limite_es_un_solo_contador_
  empezando_por_el_hub" fallo; el mensaje no quedo. Seis corridas despues (tres del hub solo, tres combinadas) pasaron todas.
- **Visto:** 2026-11-22, M3.1.5.
- **Hecho:** las dos pruebas del limite revisan al empezar que la llave no exista ("La llave del limite ya existia"), para que una
  proxima falla diga el motivo. Regla de Kamilo: a la tercera se investiga la causa.

### BUG-557: El registro sin aprobar entra al socket de Node con la ficha que el mismo Node escribio (RESUELTO EN C#; Node sin tocar)
- **Severidad propuesta:** MEDIA (salta BUG-440: alguien que el organizador no aprobo recibe el tiempo real del evento)
- **Que pasa:** sin ficha en Redis, `auth.ts` valida contra `/auth/me` y guarda esa respuesta como ficha (`writeSharedAuth`) ANTES de
  que `io.use` lo rechace por pendiente. La respuesta de `/auth/me` no trae `pending` (trae `registration_approved_at: null`) y
  `readSharedAuth` solo mira `pending === true`: en la siguiente conexion, dentro de los 15 minutos de la ficha, entra.
- **Visto:** 2026-11-22, leyendo `eventos-socket/src/auth.ts` para M3.1.2 (no reproducido contra Node).
- **Arreglado en:** C# `21922bc`: la ficha se escribe con la forma de PHP (con `pending`) y al leer cuenta tambien
  `registration_approved_at: null`. Node no se toca: se apaga en M3.5.3. Prueba: `HubDeTiempoRealTest` "BUG557 ..." (una ficha con
  la forma de Node para Kiko); control: sin mirar `registration_approved_at`, rojo.

## 2026-11-22 — Revision de la Ayuda en rojo en el MSI y decisiones del 17 (sesion 39)

### BUG-556: En Nuevo documento, "Ver archivo" y el tipo y peso salen pegados (RESUELTO 2026-11-22)
- **Severidad:** BAJA (visual del panel: "Ver archivoPDF, 1 KB")
- **Visto:** 2026-11-22, en la captura `documentos/1-subir` de la Ayuda (M2.8.4b).
- **Causa:** `.adm-archivo-actual` no tenia estilo; el enlace y el texto tenue quedaban sin espacio.
- **Arreglado en:** web `2b24df1`: flex con 12 px entre los dos (admin.css). Visto en la captura nueva `documentos/2-subir`.

### BUG-555: `next build` y `next dev` fallan a veces con `next/font/google` en Turbopack (RESUELTO 2026-11-22)
- **Severidad propuesta:** ALTA (tumba al azar la CI y puede tumbar el build del despliegue)
- **Que pasa:** Turbopack (Next 16.2.4) a veces no resuelve su propio archivo de la fuente: "Module not found: Can't resolve
  '@vercel/turbopack-next/internal/font/google/font'" y "next/font/google queries have exactly one entry" (Urbanist y Plus Jakarta
  Sans, `src/app/admin/layout.tsx` y `src/app/[locale]/layout.tsx`). No es la red: el mensaje es de resolucion interna.
- **Visto:** 2026-11-17 en el MSI (la revision de la Ayuda de `f9379e6`: el `next dev` nunca contesto /admin/login en 180 s y el
  paso solo decia "exit code 1"); 2026-11-22 en local, 1 de 3 `next build` y 1 de 2 arranques de la e2e del panel.
- **Arreglo:** pendiente. Opciones: (a) fuentes servidas desde el repo con `next/font/local` (las mismas, sin bajar nada al
  compilar; recomendada), (b) compilar con webpack (`next build --webpack`), (c) esperar una version de Next que lo arregle.
  Mientras tanto la revision lo dice claro ("El next build fallo antes de revisar ... correr de nuevo").
- **Arreglado en:** web (sesion 39, opcion a de Kamilo): `src/lib/fuentes.ts` con `next/font/local` y los archivos variables latin
  de Fontsource 5.3.0 (los mismos que sirve Google) en `src/fonts`, con sus licencias OFL; las mismas variables `--font-urbanist` y
  `--font-jakarta`. Control: 4 de 4 `next build` sin fallas ni referencias a Google (antes 1 de 3 fallaba); en el navegador cargan
  `urbanist 100 900` y `jakarta 200 800`. Despliegue: paso 9.

## 2026-11-17 — Corridas del runner de M2.9.4a y BUG-543, y la primera revision de la Ayuda en el MSI (sesion 38)

### BUG-554: En escritorio, abrir Anuncios marca todos los anuncios como leidos (RESUELTO 2026-11-22)
- **Severidad propuesta:** MEDIA (lo ve el asistente: la campana queda en 0 y todos los puntos en gris tras abrir uno)
- **Que pasa:** `/anuncios` monta tambien la vista de celular escondida (`AnunciosM`, M.7 `51857d8`, 2026-07-10) y esa vista marca
  TODOS como leidos al montar ("en celular verlo es leerlo"). En escritorio solo se lee lo que se abre.
- **Prueba roja:** `anuncios.spec.ts` "abrir Anuncios en escritorio sin tocar nada no marca ningun anuncio como leido" (sin carreras),
  en la lista de fallas conocidas como falla esperada; las dos pruebas viejas de la campana y del muro quedan apartadas (carrera).
- **Arreglado en:** web (sesion 39, decision de Kamilo 2026-11-22): `AnunciosM` marca todo como leido solo cuando es la vista que se
  ve (`useIsMobile`, el mismo corte de 639 px de `mobile:`). Las tres pruebas salen de la lista de fallas conocidas; nueva e2e "en
  celular, abrir Anuncios sigue marcando todos como leidos" y vitest "escondida en escritorio no marca nada". anuncios.spec 16/16
  contra `next build`. Control: sin el arreglo, la vitest nueva en rojo (y la e2e de escritorio en rojo con el build viejo).

### BUG-553: La e2e de la webapp del asistente tenia 35 pruebas en rojo (RESUELTO contra la lista de fallas conocidas)
- **Severidad:** MEDIA (la suite no protegia nada)
- **Desde:** no hay verde en la CI desde `471cf94` (2026-07-05); la e2e se cancelaba por tiempo desde el 09/07 (BUG-551).
- **Causas:** mock sin las rutas partidas de lo de todos y lo mio (B3.7, B.1 y B3.9, 2026-10-18 a 21) ni `modules`/`pages`; escenarios
  por token cuando by-slug va sin token desde `ab6e6ff` (2026-08-02), y la memoria del servidor los cruzaba; escritorio y celular
  juntos en el DOM desde M.7 (`51857d8`) con selectores estrictos; diseno de julio (inicio ENDED `c30b55d`, cartel con el Desafio,
  titulos canon `a1fabf3`, Ver introduccion `9d02140`); calificaciones en `/mine`. Clasificacion: 33 pruebas viejas, 2 de BUG-554,
  0 intermitentes de causa desconocida.
- **Auditoria del cache (Kamilo):** sin cruce entre personas ni eventos.
- **Arreglo:** web `f9379e6`: el arnes vacia la memoria de la webapp antes de cada escenario; el mock al dia y con el evento por slug
  desde `auth/me`; ruta desconocida = la prueba falla con la lista (`e2e/_helpers/prueba.ts`); `e2e/_helpers/fallasConocidas.ts`.
  Control: sin el arnes 36 en rojo; con las rutas desconocidas visibles 76; al final 224 pasan con un worker. Falta la corrida del MSI.

### BUG-552: La revision de la Ayuda fallaba en el MSI por el dominio de un enlace (RESUELTO)
- **Severidad:** BAJA (solo pruebas)
- **Que paso:** la primera vez que la revision llego a correr en el MSI (corridas `44168225817` y `44168230544`, ya con pnpm) fallaron
  `etiquetas` y `marca`. La huella guardaba la direccion del enlace "en el admin actual", que sale de `NEXT_PUBLIC_API_URL`: con
  dominio en Laragon (`http://eventos-backend.test/...`), relativa en el MSI. Estaba escondido desde M2.8.4b porque antes el paso caia en
  BUG-549.
- **Arreglo:** web `f7368be`, la huella quita el dominio de los enlaces y `capturas.json` de nuevo (las imagenes no cambian). Control: en local
  sin `NEXT_PUBLIC_API_URL`, antes 2 fallidas como en el MSI; despues 8/8 con y sin la variable; en el MSI, `ayuda.yml` y verificar
  en verde.
- **Patron:** lo que mide una prueba no puede depender de la configuracion de la maquina que la corre.

### BUG-551: La e2e de la CI de la web (GitHub) pasa de 15 minutos y se cancela (RESUELTO)
- **Severidad propuesta:** BAJA (solo pruebas; la e2e del admin corre en local y en el MSI)
- **Que pasa:** el trabajo `e2e` de `ci.yml` corre en GitHub con `timeout-minutes: 15` y se cancela antes de terminar. Asi salieron
  las corridas de la CI del 05 y 06/11 (9 canceladas) y la del 17/11 (`44160559401`, 15 min exactos ya con Chromium instalado).
- **Arreglo:** la e2e pasa al runner del MSI con el candado (decision de Kamilo 2026-11-17), web `05f8acb`. La primera corrida ahi
  (`44168226031`) se corto a los 30 minutos: 18 de espera del candado y 11 de pruebas (228, un worker). El tope cuenta la espera:
  sube a 60 (web `54bc95d`). Control: la corrida `44174478258` termino entera en el MSI (22,6 min de pruebas); lo que fallo ahi es
  BUG-553.

### BUG-550: El workflow `ayuda.yml` de la web no tiene runner (RESUELTO)
- **Severidad propuesta:** BAJA (la revision de la Ayuda si corre dentro de `verificar.sh` de C#)
- **Que pasa:** `ayuda.yml` pide `runs-on: [self-hosted, msi]`, pero el runner del MSI esta registrado solo en eventos-api-dotnet
  (eventos-web tiene 0 runners). La corrida espera 24 horas y se cancela: la `42699192133` no fue "MSI apagado", nunca tuvo donde correr.
- **Arreglo (decision de Kamilo 2026-11-17):** segundo runner `msi-web` en el MSI (`~/actions-runner-web`, servicio
  `actions.runner.kasproduction-eventos-web.msi-web`, etiqueta `msi`). Los dos runners se turnan con el candado `/tmp/eventos-msi.lock`
  (`flock`): lo toman `verificar.sh` de C# (`a86e8bb`), `ayuda-revisar.sh` sin `--ya-preparado` y la e2e de la CI (web `05f8acb`).
  Control: en el MSI, un segundo `flock` espera al primero (2,5 s de 3); en vivo, verificar esperaba mientras la Ayuda tenia el
  candado. La corrida `44174478042` de `ayuda.yml` salio verde.

### BUG-549: El runner del MSI no tiene `pnpm` y el paso de la Ayuda de `verificar.sh` falla (RESUELTO)
- **Severidad propuesta:** MEDIA (deja en rojo cada corrida de C# aunque todo lo demas pase)
- **Que pasa:** en la corrida `44160566134` (C# `acd847d`) pasaron C# (285 sin base y 376 con MySQL), los contratos (12) y las
  cruzadas (108); despues `scripts/ayuda-revisar.sh` de la web cae en `pnpm: command not found` (exit 127). El MSI tiene Node 24 y
  corepack, sin `pnpm`.
- **Arreglo (decision de Kamilo 2026-11-17):** sin tocar el MSI, `ayuda-revisar.sh` pone en el PATH un `pnpm` que llama a
  `corepack pnpm@10` si la maquina no tiene uno (lo usa tambien el `pnpm dev` de Playwright), web `05f8acb`. Control en el MSI: sin
  la calza 127, con ella pnpm 10.34.9. La corrida `44168230544` de verificar (repetida) salio verde de punta a punta.

### BUG-548: La CI de la web no instalaba Chromium: `ubuntu-latest` paso a Ubuntu 26.04 (RESUELTO)
- **Severidad:** BAJA (solo pruebas)
- **Que paso:** corrida `42699192380`: "Playwright does not support chromium on ubuntu26.04-x64".
- **Arreglo:** web `e85adbd`, la CI corre en `ubuntu-24.04` fijo. Control: la corrida `44160559401` ya instala Chromium y pasa el
  trabajo `check` (la e2e se corta por BUG-551).

### BUG-547: Una prueba sin base fallaba en la pasada sin MySQL del runner (RESUELTO)
- **Severidad:** BAJA (solo pruebas)
- **Que paso:** corrida `42699180512` (M2.9.4a): `QueLePasoTest.La_puerta_dice_lo_mismo_que_PHP_en_el_mismo_orden` era `[Fact]` dentro
  de una clase que abre MySQL al arrancar (`InitializeAsync`); en la primera pasada de `verificar.sh` (sin `EVENTOS_MYSQL_PRUEBAS`)
  fallaba con "Unable to connect to any of the specified MySQL hosts". En local pasaba porque MySQL estaba prendido.
- **Arreglo:** C# `acd847d`, la prueba pasa a su propia clase `QueLePasoPuertaTest`. Control: sin la variable, antes 1 fallida, despues
  1 pasada y 2 omitidas; en el runner `44160566134`, 285 y 376 pasadas.
- **Patron:** una prueba pura no va en una clase con `IAsyncLifetime` que toca la base.

## 2026-11-09 — De las pruebas (BUG-543)

### BUG-546: Las capturas de la Ayuda cambian de un dia a otro por la fecha de lo importado (ABIERTO)
- **Severidad propuesta:** BAJA (solo la Ayuda: la revision no falla, pero cada `ayuda:capturar` reescribe `importar/3-resultado`)
- **Que pasa:** la fila de Mateo Velez en `importar/3-resultado` muestra la fecha del dia en que se importa (08/11 contra 09/11): la
  importacion de la captura corre con el reloj de verdad, no con el congelado del ContratoSeeder. Tambien se movieron unos pixeles
  las marcas de `importar/3-resultado` y `marca/2-colores`.
- **Visto:** 2026-11-09, al capturar de nuevo `crear-evento` por BUG-543. Se dejaron las capturas de `importar` como estaban.
- **Arreglo:** pendiente (la fecha del importado con el reloj congelado, o taparla en la captura). 2026-11-22: no fue la causa del
  rojo de la Ayuda del 17 (fue BUG-555); la revision no lo ve porque la huella cuenta los numeros como #.

### BUG-545: e2e intermitente por la primera compilacion de Next en dev (RESUELTO 2026-11-22)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Conteo (regla de Kamilo: a la tercera se investiga la causa):**
  1. 2026-11-09: `entrada.spec` "primer ingreso", sola: en `primerIngreso` fallo `toHaveURL` (no llego al Escritorio); la corrida
     siguiente igual paso. La corrida de antes no arranco el servidor web de Playwright ("Process from config.webServer was not
     able to start", exit 1) y la siguiente si.
  2. 2026-11-17: `que-le-paso.spec` "desde la fila", primera corrida del dia: en `primerIngreso` fallo `toHaveURL` (quedo en
     `/admin/login?volver=%2Fadmin` y luego `/admin`, 5 s); la siguiente corrida paso el ingreso. Mismo sintoma que la 1.
  3. 2026-11-17: e2e de la webapp, `anuncios.spec` "CTA ... navega a /desafio": `toHaveURL` paso de 5 s la primera vez que la
     corrida abria /desafio (Next compilando la ruta); las dos corridas siguientes pasaron. Causa comun: la primera compilacion de
     una ruta en `next dev` pasa de la espera de 5 s. Opciones: calentar rutas, e2e contra `next build`, o subir la espera.
  4. 2026-11-22 (investigando BUG-541, en dev): dos veces `primerIngreso` fallo `toHaveURL` en la primera corrida.
- **Arreglo (decision de Kamilo 2026-11-22):** con `E2E_NEXT=start` el servidor de prueba hace `next build && next start` (en el
  arranque de Playwright, para que use las mismas variables; las NEXT_PUBLIC_ quedan fijas en el build). La CI del MSI y
  `ayuda-revisar.sh` lo usan siempre, dentro del candado; en local sigue `next dev` si no se pide. Pruebas: e2e de la webapp
  226 pasan (las 2 rojas eran BUG-554 con el build anterior al arreglo), ninguna fallo y paso al reintento; Ayuda 8/8;
  e2e del panel entrada 9/9 y paginas 2 de 2 sin fallas de ingreso.

## 2026-11-08 — Encontrado al revisar el socket para la torre de control (M2.9.2)

### BUG-544: Event Pulse recibe la cuenta de "en la app" de un solo proceso del socket (RESUELTO EN C# 2026-11-23)
- **Severidad propuesta:** MEDIA (la cifra de usuarios activos de Pulse puede salir baja o saltar entre valores)
- **Que pasa:** `eventos-socket/src/index.ts` (temporizador de 10 s) cuenta las conexiones en la memoria de CADA proceso y emite
  `pulse:active_users` a la sala de Pulse. Con pm2 en modo cluster (`instances: 'max'`) cada proceso emite su propia cuenta por el
  adaptador de Redis, asi que Pulse recibe varias cifras parciales cada 10 s y se queda con la ultima.
- **Visto:** 2026-11-08, leyendo el codigo (no probado con varios procesos).
- **Arreglado en:** `ActivosDelHub` de C# (M3.2.4, decision de Kamilo 2026-11-23): `hub:activos:{evento}` en Redis con la ultima vez
  que se vio a cada persona (al entrar y en cada renovacion de 30 s); cuenta la de los ultimos 90 s de todas las copias, y cada 10 s
  reparte una sola copia (candado). Prueba: `ChatDelHubTest` "Pulse_recibe_la_cuenta_de_todas_las_copias..." (dos servidores sobre el
  mismo Redis); control: contar solo la copia, rojo.

## 2026-11-06 — Encontrado al correr las e2e del panel en M2.8.4b

### BUG-543: El Escritorio del panel dice "admin nuevo" y "admin actual" en pantalla (RESUELTO 2026-11-09)
- **Severidad propuesta:** MEDIA (va contra la regla de decir "el panel de EventOS"; sale en la captura del paso "Tu evento ya existe" de la Ayuda)
- **Que pasa:** el Escritorio de un evento muestra "El admin nuevo se arma pantalla por pantalla. Mientras tanto, cada seccion del
  menu te lleva a su pagina en el admin actual." Es un texto de M2.2.7, de antes de la regla, y hoy casi todas las secciones ya
  tienen pagina propia.
- **Visto:** 2026-11-06, en la captura `crear-evento/6-listo` de la Ayuda (M2.8.4b).
- **Arreglado en:** web `ef60a5c` (opcion b de Kamilo 2026-11-09): una linea de bienvenida, "Desde aquí administras tu evento. Usa el
  menú de la izquierda para ir a cada sección.". Captura `crear-evento/6-listo` de nuevo (lux y noir); el texto del capitulo seguia bien.
  El Escritorio con cifras queda para despues del hito 1, con lab (decisiones.md).
- **Prueba:** `e2e-admin/entrada.spec.ts` "primer ingreso": ve la bienvenida y nada dice "admin nuevo" ni "admin actual" en el
  contenido. Control: con el texto viejo, rojo en esa linea. `ayuda:revisar` 8/8.
- **Queda (no es este bug):** las tarjetas de las secciones que siguen en Filament (`EnElActual`) y algunos botones dicen "admin
  actual"; caen con cada seccion que se porta.

### BUG-542: e2e-admin/entrada.spec "una seccion que no esta hecha" quedo vieja desde M2.7.3 (RESUELTO 2026-11-22: prueba vieja)
- **Severidad propuesta:** BAJA (pruebas: falla siempre, no es el panel)
- **Que pasa:** la prueba usa Event Pulse como la seccion que sigue en Filament, pero Event Pulse tiene pagina propia desde M2.7.3;
  ya no sale "Esta seccion todavia esta en el admin actual". La nota de NEXT-SESSION ya pedia moverla de seccion cuando se portara.
- **Visto:** 2026-11-06, corriendo las e2e del panel para M2.8.4b; falla igual con los cambios de M2.8.4b guardados aparte (git stash).
- **Arreglado en:** web (sesion 39): la unica seccion que sigue llevando al admin actual es Data Center (hasta M4e.10); la prueba va
  ahi y espera el enlace a `/data-center/`. entrada.spec 9/9.

### BUG-541: e2e-admin/paginas.spec pierde la negrita al insertar la imagen (RESUELTO 2026-11-22: carrera de la prueba, el editor esta bien)
- **Severidad propuesta:** MEDIA (la prueba de M2.8.6 esta roja; falta ver si es la prueba o el editor)
- **Que pasa:** despues de poner "mundo" en negrita con la barra, la prueba baja con ArrowRight, Enter y sube una imagen con el "+".
  Al reabrir la pagina, el texto es "Hola" y la imagen: "mundo" desaparecio. Lo mas probable es que la seleccion siguiera sobre
  "mundo" (ArrowRight no la colapso porque el foco quedo en el boton de la barra) y la imagen la reemplazo.
- **Visto:** 2026-11-06, 3 corridas seguidas en rojo (linea 81, `strong` "mundo"); igual con los cambios de M2.8.4b guardados aparte.
- **Causa (sonda con el HTML del editor en cada paso):** el foco si vuelve al editor. "mundo" se pierde en Flecha derecha + Enter:
  la prueba los manda seguidos a ritmo de maquina y el editor todavia tiene "mundo" seleccionado cuando llega el Enter. Con 150 ms
  entre teclas (mas rapido que una persona) "mundo" queda; no le pasa a quien escribe.
- **Arreglado en:** web (sesion 39): despues de la flecha la prueba espera a que se esconda la barra de formato (el editor ya no
  tiene seleccion). paginas.spec 2 de 2 contra `next build`.

## 2026-11-06 — Del runner del MSI

### BUG-540: M2.8.2 se marco hecha con dos pruebas de C# en rojo (RESUELTO 2026-11-06)
- **Severidad propuesta:** ALTA (proceso: el runner paro en C# y no corrio PHP, cruzadas ni e2e de los pushes de M2.8.2 y BUG-539)
- **Que pasa:** la ruta nueva del panel `/events/{id}/badge` no tenia fila en `CoberturaDelBloqueTest` (toda escritura del admin
  tiene que nombrar su servicio, sus efectos y sus pruebas) y `TiposTest` contaba 40 columnas json (con `badge_tags` son 41). Las
  dos corren en segundos, pero no estaban en el filtro "solo del modulo" que use en local.
- **Visto:** 2026-11-06, corridas del runner 42271398622 (M2.8.2) y 42277565108 (BUG-539), las dos en rojo en un minuto.
- **Arreglado:** C# `967e5e6` (fila `badge` sin efectos, porque PHP no lee la columna; 41 columnas). Prueba: las dos en verde en
  local. Control: son las mismas pruebas que lo atraparon.
- **Leccion:** con una columna nueva o una escritura nueva del panel, el filtro local incluye `Eventos.Tests.Datos` y
  `CoberturaDelBloqueTest` (memoria). M2.8.2 queda hecha cuando el runner pase en verde.

## 2026-11-06 — Encontrado al preparar el lab de M2.8.6

### BUG-539: El pie de todos los correos usa "·" como separador (RESUELTO 2026-11-06)
- **Severidad propuesta:** MEDIA (visual; rompe una regla dura de interfaz: nunca "·" como separador, y lo ve cada asistente)
- **Que pasa:** el marco de los correos dice "Este correo fue enviado por EventOS · Powered by Kasproduction". Esta en
  `eventos-api-dotnet/src/Trabajos/Correo/MarcoDeCorreo.cs:65` (el que manda hoy) y en `eventos-backend/app/Support/EmailLayout.php:59`
  (PHP, congelado; ya no arma correos que salgan si C# los manda todos).
- **Visto:** 2026-11-06, en la vista previa de la plantilla Bienvenida del panel de EventOS (captura al preparar el lab de M2.8.6).
- **Arreglo propuesto:** dos lineas o un texto corrido sin separador (por ejemplo "Enviado con EventOS, de Kasproduction"); decide
  Kamilo el texto. Va con M2.8.6, que toca la edicion de correos. Si PHP todavia arma algun correo, ese queda como esta (regla 6)
  hasta que salga.
- **Arreglado 2026-11-06** (Kamilo: "y arreglalo", con el pie del lab): "Este correo fue enviado por EventOS<br>Powered by
  Kasproduction", en C# (`MarcoDeCorreo`, C# `9990a8c`) y tambien en PHP (`EmailLayout`, backend `b0256a8`): PHP todavia manda correos
  (registro publico, enlace magico) y cuatro cruzadas comparan el HTML entero con el de PHP; es solo el texto, como M2.8.3. Prueba:
  `MarcoYPlantillasTest.El_pie_va_en_dos_lineas_sin_separador` (control: con el "·" falla) y cruzadas `CorreoTest`,
  `EmailsDelAdminTest`, `AsistentesTest` y `BaneosTest` 11/11 (control: con el pie viejo solo en PHP, 5 fallan).

## 2026-11-06 — Encontrados al revisar la escarapela (M2.8.2)

### BUG-538: Mi QR usa "·" como separador en el pie de la tarjeta (RESUELTO 2026-11-06)
- **Severidad propuesta:** MEDIA (visual; rompe una regla dura de interfaz: nunca "·" como separador)
- **Que pasa:** `eventos-web/src/components/app/mi-qr/MiQrView.tsx` pinta "QR dinamico · {countdown}s" debajo del QR (y sin tilde en "dinamico"). La escarapela de la confirmacion dice "Código dinámico, cambia en {n} s", sin separador.
- **Visto:** 2026-11-06, leyendo el codigo para proponer M2.8.2 (no hay captura).
- **Arreglo propuesto:** el mismo texto que la confirmacion. Va con M2.8.2 si se toca Mi QR; si no, aparte.
- **Arreglado con M2.8.2** (web `ad61d94`): "Código dinámico, cambia en {n} s", y el subtitulo "cargo · empresa" (el mismo separador, encontrado al arreglar) pasa a "cargo en empresa". Prueba: vitest de Mi QR y la e2e del shell mobile buscan el texto nuevo. Expo tiene los mismos dos textos: van con su siguiente publicacion (`PENDIENTES.md`).

## 2026-11-05 — De las pruebas (runner del MSI)

### BUG-537: El contrato GET admin/polls fallaba al azar por el orden de las encuestas (RESUELTO 2026-11-05)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** `PollController@index` ordena por `created_at` descendente. En `ContratoSeeder` las dos encuestas tomaban la hora REAL de la base (`live_polls` no lleva timestamps de Eloquent): casi siempre el mismo segundo (empate: sale primero la de arriba, como la foto) y a veces la de cierre un segundo despues (sale primero y el contrato no coincide).
- **Visto:** 2026-11-05, corrida del runner del MSI `42126635659` (la ultima verde, la del 2026-11-04, tenia el mismo seeder). En local paso 3 de 3.
- **Arreglado en:** backend: el seeder fija las dos a la hora congelada (la de cierre un minuto antes). Solo datos de prueba; nada de codigo de PHP.
- **Prueba:** `tests/Contratos/JuegosTest` "GET admin/polls" y los 302 contratos contra MySQL en verde. Control: con la de cierre un minuto despues, el contrato falla.

## 2026-11-05 — Encontrados al portar Event Pulse (M2.7.3)

### BUG-536: Tras regenerar o apagar Event Pulse, el socket sigue aceptando el token viejo hasta 15 minutos (ABIERTO, para la fase 3; decision de Kamilo 2026-11-05)
- **Severidad propuesta:** BAJA (un tablero ya abierto con el enlace viejo puede seguir recibiendo datos en vivo hasta 15 minutos)
- **Que pasa:** `eventos-socket/src/auth.ts` guarda el token `ep_` validado en su memoria (`tokenCache`, `TOKEN_CACHE_TTL` = 15 minutos) y no hay forma de borrarlo desde afuera. PHP (`/api/v1/pulse/validate`) lee la base en cada pedido y deja de aceptarlo al instante.
- **Visto:** 2026-11-05, sonda de M2.7.3 (PHP 403 al instante; el socket, leyendo el codigo).
- **Arreglo:** cuando el socket pase a C# (fase 3); no se toca el socket ahora (decision de Kamilo). La pantalla de Event Pulse del admin nuevo lo avisa al regenerar.

### Hueco de solo lectura en Event Pulse de Filament (RESUELTO 2026-11-05 en M2.7.3)
- **Que pasa:** el interruptor "Activar Event Pulse" escribe el token apenas cambia (`afterStateUpdated`), sin pasar por guardar: con la pantalla de solo lectura (formulario bloqueado), empujarlo por Livewire igual activaba o apagaba el tablero.
- **Arreglado en:** backend: el interruptor y "Regenerar token" se frenan con 403 si la llave de las cruzadas no esta abierta (`LlaveDeFilament`).
- **Prueba:** `SoloLecturaEnElAdminNuevoTest` "en Event Pulse de solo lectura el interruptor no toca el token": fallo antes del arreglo (control).

## 2026-11-05 — Encontrados al portar Ajustes de equipos de Sponsors (M2.3.3d)

### BUG-535: Apagar el vencimiento de las invitaciones borra las horas configuradas (RESUELTO 2026-11-05 en M2.3.3d, admin nuevo; RESUELTO POR REEMPLAZO en Filament: la accion salio)
- **Severidad propuesta:** BAJA
- **Que pasa:** en `ajustes_equipos` de `ListSponsors`, "Horas de vigencia" se esconde con el vencimiento apagado; lo escondido no llega a la accion y esta guarda `?? 48`. Con 72 horas, apagar el vencimiento las vuelve 48 y al prenderlo de nuevo aparecen 48. Ademas 1,5 horas se guarda 1 sin avisar y, prendido, el campo vacio se guarda 48.
- **Visto:** 2026-11-05, sonda de Livewire.
- **Arreglado en:** C# (`AjustesDeEquipos.GuardarAsync`, `PUT /events/{e}/sponsors/team-settings`): con el vencimiento apagado las horas se pueden omitir y se conservan; las horas son enteras de 1 a 720 y obligatorias con el vencimiento prendido. Decision de Kamilo (2026-11-05).
- **Prueba:** `SponsorsTest.Los_ajustes_de_equipos_conservan_las_horas_al_apagar_el_vencimiento_y_validan`, la cruzada `SponsorsTest` (la invitacion de PHP vence en 72 horas y, apagado, no vence; las horas siguen en 72) y la e2e `sponsors`. Controles (por el arnes): volver a 48 al apagar, sin el rango y sin pedirlas con el vencimiento prendido, los tres en rojo.

## 2026-11-05 — Encontrados al portar Generar codigos en lote (M2.4.5e)

Sonda de Livewire contra `generate_batch` de `ListAccessCodes` (2026-11-05). Arreglos decididos por Kamilo el mismo dia. En Filament la accion salio (la pantalla queda del todo de solo lectura): RESUELTOS POR REEMPLAZO.

### BUG-533: Los codigos del lote nacen sin fecha de creacion (RESUELTO 2026-11-05 en M2.4.5e, admin nuevo)
- **Severidad propuesta:** MEDIA (el lote recien generado queda al final de la lista y sin "Creado")
- **Que pasa:** `AccessCode` tiene `$timestamps = false` y `generate_batch` no pone `created_at`. La lista del admin nuevo ordena del mas nuevo al mas viejo por `created_at`.
- **Visto:** 2026-11-05, sonda: los 10 codigos de un lote con `created_at` null.
- **Arreglado en:** C# (`CodigosDeAcceso.LoteAsync`): cada codigo lleva la hora de creacion.
- **Prueba:** `CodigosDeAccesoTest.El_lote_valida_crea_los_codigos_con_su_hora_y_notas_y_los_devuelve_para_copiar` (salen primero en la lista), la cruzada `CodigosDeAccesoTest` (PHP ve `created_at`) y la e2e `codigos`. Control: sin la hora, en rojo.

### BUG-534: Validaciones flojas del lote (RESUELTO 2026-11-05 en M2.4.5e, admin nuevo)
- **Severidad propuesta:** BAJA
- **Que pasa:** cantidad 1,5 crea 2 codigos; maximo de usos 0 deja codigos que nunca sirven, -1 rompe en MySQL (columna sin signo) y 2,5 se guarda 2; un vencimiento en el pasado se acepta y los codigos nacen vencidos. Ademas los crea uno por uno sin transaccion.
- **Visto:** 2026-11-05, sonda.
- **Arreglado en:** C#: cantidad entera de 1 a 100, maximo de usos entero desde 1 (como crear uno solo desde M2.4.5a), vencimiento futuro; todos o ninguno en una transaccion; como al crear uno solo, no se leen otros eventos para saber si un codigo existe (regla 26): si el indice unico choca, se deshace y se reintenta con codigos nuevos.
- **Prueba:** `CodigosDeAccesoTest.El_lote_valida...` y la e2e `codigos`. Controles: cantidad sin el rango, maximo 0 y vencimiento pasado, los tres en rojo. "Todos o ninguno": `CodigosDeAccesoTest.Si_algo_falla_entre_el_primer_y_el_ultimo_codigo_del_lote_no_queda_ninguno` (como la importacion, decision de Kamilo 2026-11-05: un interceptor de EF falla despues del segundo INSERT y no queda ninguno); control, guardar uno por uno como Filament: queda uno, en rojo (C# `0815048`).

## 2026-11-05 — Encontrados al portar Campos del formulario (M2.4.1c)

Sonda de Livewire contra `RegistrationFieldResource` de Filament (2026-11-05). Arreglos decididos por Kamilo el mismo dia. En Filament quedan RESUELTOS POR REEMPLAZO: la pantalla quedo de solo lectura con el aviso.

### BUG-529: Renombrar un campo deja sin condicion a los que dependen de el (RESUELTO 2026-11-05 en M2.4.1c, admin nuevo)
- **Severidad propuesta:** ALTA (un campo condicionado deja de salir en el registro y el onboarding)
- **Que pasa:** "Mostrar solo si..." se guarda en `depends_on` con la ETIQUETA del otro campo (`campo:v1,v2`). Renombrar el padre deja al hijo apuntando al nombre viejo; `RegistrationFieldController@index` ya no lo resuelve a un id y la app no encuentra el padre.
- **Visto:** 2026-11-05, sonda: tras renombrar "Tipo de asistente" a "Perfil", el formulario publico manda `Tipo de asistente:Empresarial` en vez de `<id>:Empresarial`.
- **Arreglado en:** C# (`CamposDelFormulario.GuardarAsync`): al cambiar la etiqueta, los que dependian de ella pasan a la nueva en el mismo guardado. El formato de `depends_on` no cambia (lo leen la app y PHP).
- **Prueba:** `CamposDelFormularioTest.Renombrar_un_campo_pasa_a_los_que_dependen_de_el_al_nombre_nuevo`, la cruzada `CamposDelFormularioTest` (PHP lo sigue resolviendo al id) y la e2e `campos`. Control: sin actualizar a los hijos, en rojo.

### BUG-530: Borrar un campo se lleva las respuestas sin avisar y deja colgados a sus dependientes y al onboarding (RESUELTO 2026-11-05 en M2.4.1c, admin nuevo)
- **Severidad propuesta:** ALTA (se pierden las respuestas de los asistentes; un campo condicionado queda oculto para siempre)
- **Que pasa:** `registration_field_values.field_id` borra en cascada. Filament borra con un "¿Seguro?" sin decir que se pierden respuestas; los campos que dependian del borrado quedan con su condicion apuntando a nada (la app no los muestra nunca) y `onboarding_steps_config.forms[].field_ids` conserva el id.
- **Visto:** 2026-11-05, sonda.
- **Arreglado en:** C# (`CamposDelFormulario.BorrarAsync`), decision de Kamilo (2026-11-05): no se borra mientras otro campo dependa de este (422 que los nombra); con respuestas, la confirmacion dice cuantas respuestas y de cuantas personas se pierden y exige escribir la etiqueta tal cual (422 `confirm_label` si no); al borrar sale tambien de los formularios del onboarding (corre lo de guardar el evento y avisa `onboarding`). En la lista solo se elimina desde la fila un campo sin respuestas ni dependientes.
- **Prueba:** `CamposDelFormularioTest.Borrar_se_frena_con_dependientes_pide_la_etiqueta_con_respuestas_y_sale_del_onboarding`, la cruzada (respuesta de Ana guardada por PHP) y la e2e `campos` (escenario `campos-con-respuestas`). Controles: sin el freno de dependientes, sin pedir la etiqueta y sin sacarlo del onboarding, los tres en rojo.

### BUG-531: Caracteres que rompen la condicion y etiquetas repetidas (RESUELTO 2026-11-05 en M2.4.1c, admin nuevo)
- **Severidad propuesta:** MEDIA
- **Que pasa:** PHP y la app cortan `depends_on` en el primer `:` y las respuestas en `,`: una etiqueta como "Sede: ciudad" o una respuesta como "Bogota, centro" rompen la condicion. Filament deja crear "Cargo" y "cargo" y en "Depende del campo" no se distinguen (el formulario publico resuelve sin importar mayusculas).
- **Visto:** 2026-11-05, sonda: se guardo `Sede: ciudad:Bogota, centro`; dos campos "Cargo" y "cargo".
- **Arreglado en:** C#: la etiqueta no lleva `:` y es unica en el evento sin importar mayusculas; una respuesta de la condicion no lleva coma (una opcion de la lista si puede llevarla, pero no se puede usar como condicion). Las etiquetas viejas con `:` se siguen leyendo bien al editar.
- **Prueba:** `CamposDelFormularioTest.Las_reglas_frenan_lo_que_rompia_la_condicion_y_lo_que_filament_dejaba_pasar`. Controles: con dos puntos, con repetidas y con coma, los tres en rojo.

### BUG-532: Validaciones flojas del formulario de campos (RESUELTO 2026-11-05 en M2.4.1c, admin nuevo)
- **Severidad propuesta:** BAJA
- **Que pasa:** un tipo inventado llega a la base (en MySQL, error de servidor por el enum); una lista se crea sin opciones; un campo puede depender de si mismo o quedar en circulo con otro; al cambiar de tipo quedan guardadas las opciones, la lista predefinida y el texto de ayuda viejos (los campos escondidos de Filament no se guardan) y el formulario publico sigue mandando las opciones de un campo de texto.
- **Visto:** 2026-11-05, sonda.
- **Arreglado en:** C#: solo los tipos de la lista; las listas sin lista predefinida con al menos una opcion (sin vacias ni repetidas); sin depender de si mismo ni en circulo; lo que no aplica al tipo se guarda vacio.
- **Prueba:** `CamposDelFormularioTest` (crear y editar, y las reglas) y la cruzada (PHP ya no manda las opciones viejas). Controles: tipo inventado, lista sin opciones, circulo y sin limpiar al cambiar de tipo, los cuatro en rojo.

## 2026-11-05 — Encontrados al portar Premios, el catalogo (M2.4.5d)

Sonda de Livewire contra `RewardResource` de Filament (2026-11-05). Arreglos decididos por Kamilo el mismo dia. En Filament quedan RESUELTOS POR REEMPLAZO: la pantalla quedo de solo lectura con el aviso.

### BUG-525: Un premio sin roles marcados no lo ve nadie en la tienda (RESUELTO 2026-11-05 en M2.4.5d, admin nuevo y migracion)
- **Severidad propuesta:** ALTA (el catalogo entero puede quedar escondido)
- **Que pasa:** el CheckboxList de Filament sin casillas guarda `roles = []` y `RewardService::catalog` solo deja pasar `null` o el rol del asistente: con `[]` no sale para nadie, aunque el campo dice "vacio = todos". Editar un premio viejo con `null` tambien lo deja en `[]`. Misma familia que BUG-510 (anuncios).
- **Visto:** 2026-11-05, sonda: crear con lo minimo guarda `[]` y el catalogo de un asistente sale vacio; editar otro premio sin tocar los roles lo pasa a `[]`.
- **Arreglado en:** C# (`CatalogoDePremios.LeerRoles`): sin roles se guarda null; un `[]` viejo se lee como null. Migracion de Laravel `2026_11_05_120000_roles_vacios_son_para_todos` (decision de Kamilo 2026-11-05): pasa a null los `[]` de premios y tambien de anuncios (BUG-510).
- **Prueba:** `CatalogoDePremiosTest.Se_crea_edita_ordena_y_borra_un_premio_del_catalogo` (null en la base), la cruzada `CatalogoDePremiosTest` (Ana y Carla lo ven) y `tests/Feature/Rewards/RolesVaciosSonParaTodosTest` (la migracion). Controles: guardando `[]` y la migracion sin el update, los dos en rojo.

### BUG-526: La imagen de un premio de Filament sale rota en la webapp (RESUELTO 2026-11-05 en M2.4.5d, admin nuevo)
- **Severidad propuesta:** MEDIA (el premio se ve sin imagen)
- **Que pasa:** `FileUpload` guarda la ruta del disco (`rewards/archivo.png`) y `RewardService::catalog` la devuelve tal cual; `RewardsSheetM` de la webapp la pone en `src` y se rompe.
- **Visto:** 2026-11-05, en la base local: el premio 7 ("Camiseta") tiene `rewards/01KXSYDPA016XECDEQ1B74TPQ7.png`.
- **Arreglado en:** C#: la imagen es una URL completa, la de la subida con el destino nuevo `rewards` (JPG, PNG, WebP o GIF hasta 5 MB). Una ruta vieja se deja si llega igual; el formulario avisa que hay que subirla de nuevo. Las viejas: la migracion `2026_11_05_120000` las pasa a `APP_URL/storage/<ruta>` si el archivo existe en el disco publico (Kamilo 2026-11-05, backend `f93aa65`); solo las que no estan en el disco quedan rotas.
- **Prueba:** `CatalogoDePremiosTest.Las_reglas_frenan_lo_que_filament_dejaba_pasar` (una ruta no pasa en uno nuevo y la vieja se conserva al editar), la cruzada (PHP devuelve la URL completa), la e2e `premios` y `RolesVaciosSonParaTodosTest` (la migracion de las viejas). Controles: aceptar el texto como viene; en la migracion, sin mirar el disco, sin el update y sin APP_URL; todos en rojo.

### BUG-527: Borrar un premio con canjes se lleva los canjes sin devolver los puntos (RESUELTO 2026-11-05 en M2.4.5d, admin nuevo)
- **Severidad propuesta:** ALTA (la persona pierde los puntos y el premio entregado desaparece)
- **Que pasa:** `reward_redemptions.reward_id` borra en cascada. Borrar un premio en Filament se lleva el canje pendiente (los puntos descontados en `points_log` no vuelven) y los ya entregados salen de Premios Ganados.
- **Visto:** 2026-11-05, sonda: saldo 50 antes y despues de borrar, canje borrado, el log del descuento sigue.
- **Arreglado en:** C# (`CatalogoDePremios.BorrarAsync`): con algun canje (de cualquier estado) da 422 y no borra; se apaga con Activo. La lista y la pagina del premio no ofrecen Eliminar si tiene canjes. Decidido por Kamilo (2026-11-05).
- **Prueba:** `CatalogoDePremiosTest.Un_premio_con_canjes_no_se_borra_y_se_puede_apagar`, la cruzada (el canje de Ana sigue tras el 422) y la e2e `premios`. Control (en la base desechable): sin mirar los canjes, en rojo.

### BUG-528: Validaciones flojas del formulario de premios (RESUELTO 2026-11-05 en M2.4.5d, admin nuevo)
- **Severidad propuesta:** BAJA
- **Que pasa:** sin tope de peso en la imagen (entro una de 30 MB); 1,5 puntos se guarda como 1 y 2,5 de stock como 2, sin avisar; acepta 99.999.999.999 puntos (en MySQL, error de servidor); deja poner un stock menor a lo ya canjeado; acepta un patrocinador de otro evento si se arma el pedido a mano.
- **Visto:** 2026-11-05, sonda.
- **Arreglado en:** C#: puntos y stock enteros de 1 a 1.000.000 (tope de Kamilo, 2026-11-05), stock no menor a lo canjeado, patrocinador activo del evento (el que ya tenia se puede dejar aunque este apagado) e imagen de hasta 5 MB por la subida.
- **Prueba:** `CatalogoDePremiosTest.Las_reglas_frenan_lo_que_filament_dejaba_pasar`. Controles: sin tope de puntos, sin el stock minimo y con patrocinadores apagados, los tres en rojo.

## 2026-11-04 — De las pruebas

### BUG-524: e2e del admin intermitentes (RESUELTO 2026-11-05: el reinicio pausa Hangfire; tres corridas completas sin fallas)
- **Severidad propuesta:** BAJA (solo pruebas; el producto no cambia)
- **Que pasa:** una e2e de `pnpm e2e:admin` falla en la primera prueba de la corrida y pasa al repetirla sola. Sospecha: el arranque en frio (C# recien levantado, Next compilando en dev) o el seeder de los contratos (`reiniciar`) todavia trabajando cuando la prueba empieza.
- **Conteo (regla de Kamilo 2026-11-04: a la tercera se investiga la causa, no se vuelve a repetir la corrida):**
  1. 2026-11-03 (sesion 29): `identidad.spec` "destacados": el interruptor de la lista no quedo apagado; sola paso 3/3.
  2. 2026-11-04 (sesion 33): `entrada-del-evento.spec` "registro: guardar solo con cambios...": en `primerIngreso`, "Continuar al admin" no se habilito a tiempo tras marcar "Los guarde" (30 s); sola paso 3/3 y la corrida completa siguiente paso 63/63.
  3. 2026-11-05 (sesion 34, corrida completa con M2.3.3d): `asistentes.spec` "importar: plantilla, archivo con una fila mala...": no salio "Importacion terminada." y la pantalla mostro "La importacion se corto" (el trabajo `ImportarAsistentes` de Hangfire quedo en failed: una falla real del servidor, no una espera de la prueba). No era la primera prueba de la corrida.
- **Investigado (2026-11-05):** la excepcion se perdio: C# la registra en su consola (`ImportarAsistentes {Id}: la importacion se corto`), la e2e no guarda esa salida y el reinicio de la prueba siguiente vacia la base 15 de Redis, donde Hangfire guarda el trabajo fallido. Sola, `asistentes.spec` paso 4/4 con la salida de C# visible; la corrida completa con `DEBUG=pw:webserver` (registro de 52 MB) paso 67/67 y la importacion no se corto. Hipotesis sin confirmar: `/__contratos/reiniciar` vacia la base 15 de Redis (cola de Hangfire y estado de la importacion) y rehace las tablas mientras el servidor de Hangfire de la Api sigue corriendo; un trabajo de una prueba anterior (o el propio, si llega tarde) puede chocar con eso.
- **Arreglado en (decision de Kamilo 2026-11-05):**
  1. La e2e guarda siempre la salida de C# en un archivo (`REGISTRO_CSHARP` de `playwright.admin.config.ts`, tmp/eventos-e2e-admin-csharp.log, se reescribe en cada corrida), web `23e895c`.
  2. El reinicio de contratos pausa Hangfire y espera a que no haya trabajos corriendo antes de vaciar Redis y rehacer las tablas (`PausaDeTrabajos`, filtro de servidor de Hangfire; si un trabajo pasa de 2 minutos, el reinicio falla con un error visible; los que se tomaron durante la pausa se cancelan al reanudar), C# `01cf8fd`.
- **Prueba:** `ReinicioConHangfireTest.El_reinicio_espera_a_que_termine_el_trabajo_que_corre_antes_de_borrar` (un trabajo lento de verdad en el servidor de Hangfire de la Api en modo contratos, sobre la base desechable; el reinicio se pide a mitad y el trabajo termina antes del borrado). Control: sin la pausa, en rojo. Va en una coleccion sin paralelo: Hangfire guarda su registro en una variable global y otra fabrica en paralelo (`ModoContratosTest`) la dejaba apuntando a su servidor cerrado (`ObjectDisposedException`); se vio en la suite completa y se arreglo antes del commit.
- **Cierre (regla de Kamilo 2026-11-05: tres corridas completas sin reproducirse):** 3 corridas de `pnpm e2e:admin`, 67/67 cada una, sin ninguna importacion cortada en el registro de C#.
- **Al tercer caso:** no se repite la corrida; se investiga con la traza de Playwright (`test-results/.../trace.zip`) el arranque de C# (`webServer` de `playwright.admin.config.ts`, espera a `/api/v1/version`) y el reinicio del seeder (`apoyo.reiniciar`), y se arregla la causa con su control.

## 2026-11-04 — Encontrados al portar Seguridad de tu cuenta (M2.2.8)

### BUG-523: Generar codigos de recuperacion nuevos no cuenta los codigos malos para el bloqueo de la cuenta (RESUELTO 2026-11-04 en M2.2.8, admin nuevo; RESUELTO POR REEMPLAZO en Filament: la pagina se oculto y lleva al admin nuevo)
- **Severidad propuesta:** ALTA (con una sesion robada se pueden probar codigos de la app hasta tener codigos de recuperacion propios)
- **Que pasa:** `AccountSecurity::regenerate` solo frena 5 codigos por minuto (`TwoFactorLogin::rateLimitKey`); los fallidos no suman a `StaffLockout`, asi que nunca bloquea. Unos 7.200 intentos al dia.
- **Visto:** 2026-11-04, sonda de Livewire contra Filament: seis codigos malos dan el freno de 60 s y `two_factor_failed_attempts` queda en 0.
- **Arreglado en:** C# (`TuCuenta.CodigosNuevosAsync`): cada codigo malo cuenta para el bloqueo del login (5 seguidos = 30 minutos y correo) y al bloquear se cierra la sesion desde la que se intento; con la cuenta ya bloqueada, 423 y esa sesion se cierra. Decidido por Kamilo (2026-11-04).
- **Prueba:** `TuCuentaTest.Cinco_codigos_malos_seguidos_sumados_a_los_del_login_bloquean_avisan_y_cierran_esta_sesion` y `Codigos_nuevos_..._el_doble_envio_cuenta_una_vez`; controles: sin contar el codigo malo, sin cerrar la sesion al bloquear y ya bloqueada sin cerrar la sesion, los tres en rojo.

### Pruebas de PHP que salieron con la pagina de Filament (M2.2.8) y que las cubre

Al ocultar `AccountSecurity` (su direccion lleva a `/admin/cuenta/seguridad`) fallaron 21 pruebas de PHP: 17 salieron y 4 se adaptaron al
nuevo destino. C# = `eventos-api-dotnet/tests/Tests/Admin/TuCuentaTest`; pantalla = `eventos-web/tests/components/admin/SeguridadDeTuCuenta.test.tsx`;
e2e = `eventos-web/e2e-admin/seguridad-de-tu-cuenta.spec.ts`; cruzada = `eventos-backend/tests/Cruzadas/SeguridadDeTuCuentaTest`.

| # | Prueba de PHP (archivo) | Quien la cubre ahora |
|---|---|---|
| 1 | La pagina abre desde el panel con el 2FA pasado (`AccountSecurityTest`, adaptada) | La misma prueba: ahora lleva al admin nuevo. El acceso con token tras el 2FA: `TokenDelStaffTest` |
| 2 | El menu del avatar lleva a la pagina (`AccountSecurityTest`, adaptada) | La misma prueba, con la URL del admin nuevo; en el admin nuevo, la e2e entra por el menu de la cuenta |
| 3 | Muestra solo mis equipos vigentes y marca este equipo (`AccountSecurityTest`) | C# `Ve_lo_suyo_la_sesion_actual_primero_los_equipos_vigentes_y_su_actividad_en_segunda_persona`; "Este equipo": pantalla, "marca este equipo por la cookie..." |
| 4 | Sin equipos muestra el estado vacio y no ofrece quitar todos (`AccountSecurityTest`) | Pantalla, "sin equipos muestra el estado vacio y no ofrece quitar todos" |
| 5 | Quitar un equipo lo revoca y queda en la bitacora (`AccountSecurityTest`) | C# `Quita_un_equipo_suyo_o_todos_y_nunca_el_de_otra_persona`; la frase en la bitacora: cruzada, "la bitacora que deja C#..." |
| 6 | No se puede quitar el equipo de otra persona (`AccountSecurityTest`) | C# `Quita_un_equipo_suyo_o_todos_y_nunca_el_de_otra_persona` |
| 7 | Quitar todos revoca solo los mios (`AccountSecurityTest`) | C# `Quita_un_equipo_suyo_o_todos_y_nunca_el_de_otra_persona` |
| 8 | Muestra cuantos codigos quedan y avisa cuando son pocos (`AccountSecurityTest`) | C# `Ve_lo_suyo_...` (recovery_left); el aviso: pantalla, "dice desde cuando tiene el segundo factor y cuantos codigos quedan; con pocos, avisa" |
| 9 | Con el codigo de la app genera 8 codigos nuevos y los viejos mueren (`AccountSecurityTest`) | C# `Codigos_nuevos_con_el_codigo_de_la_app_invalidan_los_anteriores_y_el_doble_envio_cuenta_una_vez`; cruzada "los codigos nuevos que genera C# sirven para entrar al panel y los viejos ya no"; e2e |
| 10 | Un segundo envio con el mismo codigo no tapa los codigos recien generados (`AccountSecurityTest`) | C# `Codigos_nuevos_..._el_doble_envio_cuenta_una_vez` (el repetido no cuenta) y la pantalla deja de enviar mientras espera |
| 11 | Sin el codigo correcto no genera nada (`AccountSecurityTest`) | C# `Codigos_nuevos_...` (codigo malo: 422 y los codigos siguen); e2e |
| 12 | Despues de 5 intentos fallidos ni el codigo correcto genera durante un minuto (`AccountSecurityTest`) | C# `Con_el_cupo_de_codigos_del_login_lleno_ni_el_codigo_bueno_genera_y_no_cuenta_como_fallido` |
| 13 | La pagina lista mis sesiones con la actual primero y sin boton Cerrar (`StaffSessionTest`) | C# `Ve_lo_suyo_...` (la actual primero); "sin Cerrar": pantalla, "la sesion actual va marcada y sin Cerrar..." |
| 14 | Cerrar una sesion la destruye de verdad y queda en la bitacora (`StaffSessionTest`) | C# `Cierra_una_sesion_suya_pero_no_la_actual_ni_la_de_otra_persona` (token del admin nuevo); cruzada "una sesion del panel de PHP que se cierra desde C# queda afuera" |
| 15 | No se puede cerrar la sesion actual ni la de otra persona desde la lista (`StaffSessionTest`) | C# `Cierra_una_sesion_suya_pero_no_la_actual_ni_la_de_otra_persona` |
| 16 | Cerrar las demas deja solo la actual (`StaffSessionTest`) | C# `Cierra_las_demas_y_deja_la_actual` |
| 17 | Una sesion de un equipo de confianza avisa y ofrece quitar la confianza (`StaffSessionTest`) | Pantalla, "la sesion actual va marcada y sin Cerrar; la otra ofrece Cerrar y quitar la confianza con un boton, no un enlace" |
| 18 | La persona ve su actividad en segunda persona, con lo fallido (`StaffLockoutTest`) | C# `Ve_lo_suyo_...` ("Entraste"); cruzada "la bitacora que deja C# la cuenta SecurityActivity de PHP con las mismas frases"; pantalla, "la actividad en segunda persona con lo fallido marcado..." |
| 19 | "Mostrar mas" aparece solo con mas de 10 y trae el resto (`StaffLockoutTest`) | C# `Ve_lo_suyo_...` (10 y activity_more; con activity=all, el resto); pantalla, "...Mostrar mas cuando hay mas" |
| 20 | Ninguna pagina del panel le abre al organizador, salvo la seguridad de su cuenta (`OrganizadorTest`, adaptada) | La misma prueba: mi-seguridad lleva al admin nuevo; C# `El_organizador_tambien_ve_y_maneja_su_cuenta` |
| 21 | Seguridad de tu cuenta sigue en Filament (`SoloLecturaEnElAdminNuevoTest`, adaptada) | La misma prueba, al reves: sale del menu y lleva al admin nuevo |

## 2026-11-04 — Pruebas de PHP que salieron en M2.7.1 y que las cubre (backend `4073da3`)

Al dejar Filament de solo lectura, 18 pruebas de PHP que manejaban desde Filament lo que ahora esta cerrado fallaron: 16 salieron,
una se recorto y una cambio de destino. Cada una con la prueba que hoy cubre lo que fijaba. C# = `eventos-api-dotnet/tests/Tests/Admin`;
e2e = `eventos-web/e2e-admin`. "En parte" = la regla esta en C#, pero su prueba no repite el mismo caso.

| # | Prueba de PHP (archivo) | Que fijaba | Quien la cubre ahora |
|---|---|---|---|
| 1 | BUG-406: un event_admin no le da un rol de su nivel o mayor a otro; uno menor si (`Security/JerarquiaDelStaffTest`, salio) | Editar a otro con roles altos deja solo el menor | C# `StaffTest.Editar_a_otro_solo_da_o_quita_roles_de_nivel_menor_y_lo_que_no_puede_tocar_queda_como_estaba` (los mismos tres casos, agregada el 2026-11-04 con su control) |
| 2 | BUG-406: un org_admin no crea otro org_admin; el super_admin da cualquier rol (`JerarquiaDelStaffTest`, salio) | Un org_admin no da org_admin; super_admin si | C# `StaffTest.La_lista_es_de_la_organizacion_y_cada_fila_dice_que_se_puede_hacer_segun_la_jerarquia` (las opciones del org_admin no traen org_admin ni super_admin) y `Crear_valida_como_el_formulario_da_solo_roles_menores_...` |
| 3 | El super_admin ve el aviso, la actividad en tercera persona y puede desbloquear (`Security/StaffLockoutTest`, salio) | Desbloquear deja la cuenta libre y anota quien | C# `StaffTest.Desbloquear_es_de_super_admin_deja_los_contadores_en_cero_y_lo_anota` y `La_actividad_cuenta_la_bitacora_de_90_dias_...`; e2e `staff.spec.ts` "staff: desbloquear, restablecer el segundo factor y ver la actividad de acceso" |
| 4 | Sin bloqueo no aparece Desbloquear, y alguien que no es super_admin nunca lo ve (`StaffLockoutTest`, salio) | Solo super_admin y solo con bloqueo | C# `StaffTest.Desbloquear_es_de_super_admin_...` (sin bloqueo da `NoEstaBloqueada`, `can_unlock` falso y 403 para quien no es super_admin) |
| 5 | Tambien se restablece desde la pagina de edicion (`Security/TwoFactorRescueTest`, salio) | Restablecer el 2FA de otro | C# `StaffTest.Restablecer_el_segundo_factor_lo_borra_lo_saca_de_todos_lados_y_le_avisa`; e2e `staff.spec.ts` (desbloquear y restablecer) |
| 6 | Crear un miembro del staff vuelve a la lista con el aviso (`TwoFactorRescueTest`, salio) | Tras crear se vuelve a la lista (QA Kamilo 2026-09-29) | e2e `staff.spec.ts` "staff: crear con rol menor y evento, editar, ...". C# `StaffTest.Crear_valida_...` para lo que se guarda |
| 7 | El unico super_admin no puede quitarse el rol (`TwoFactorRescueTest`, salio) | Nunca sin super_admin | C# `StaffTest.Nunca_queda_el_panel_sin_un_super_admin_activo` (`UltimoSuperAdmin` al quitarse el rol) |
| 8 | Nadie puede desactivar al unico super_admin (`TwoFactorRescueTest`, salio) | Ni desactivarlo ni que un event_admin lo abra | C# `StaffTest.Nunca_queda_el_panel_sin_un_super_admin_activo` (desactivar da `UltimoSuperAdmin`) y `La_lista_..._segun_la_jerarquia` (un nivel menor no lo administra) |
| 9 | Con otro super_admin activo si se puede desactivar a uno (`TwoFactorRescueTest`, salio) | Control: con dos, si se desactiva | C# `StaffTest.Con_otro_super_admin_activo_si_se_desactiva_a_uno_y_al_ultimo_no` (agregada el 2026-11-04 con dos controles) |
| 10 | BUG-437: elegir a alguien en el selector no da acceso; guardar se lo da al nuevo y se lo quita al anterior (`Security/StandsYCheckinTest`, salio) | Cambiar de lider pasa el acceso de vendedor | C# `SponsorsTest.Se_crea_edita_y_borra_con_servicios_trivias_y_cambio_de_lider` (el nuevo lo recibe y el anterior lo pierde). "Elegir sin guardar" era del selector reactivo de Filament; el admin nuevo solo escribe al guardar. Sigue en PHP la de control "si el lider anterior sigue en el equipo, conserva su acceso" |
| 11 | BUG-385: la especificacion de un partner trae solo su llave de entrada (`Security/PanelAdminSeguridadTest`, salio) | Ninguna llave de otro partner en la especificacion | C# `WebhooksTest.La_especificacion_lleva_el_secreto_y_solo_la_llave_de_ese_partner` |
| 12 | BUG-384: simular manda prueba aunque el endpoint este en modo real, y reenviar no duplica (`PanelAdminSeguridadTest`, recortada) | Simular siempre es prueba; reenviar no duplica | Lo de PHP (`WebhookDispatchService` con `test: true`) sigue en la misma prueba. Reenviar: C# `WebhooksTest.Reenviar_fallidos_vuelve_a_encolar_una_vez_cada_envio_real_de_24_horas_que_nunca_salio_bien` y `Simular_encola_cinco_registros_y_tres_check_ins_como_prueba` |
| 13 | La pagina abre en Entrada con la landing, el codigo y la vista previa (`Admin/LandingWidgetPageTest`, archivo borrado) | La pantalla y su codigo para pegar | e2e `entrada-del-evento.spec.ts` "landing y widget: los dominios se normalizan y se guardan al instante" (abre desde Entrada y revisa el codigo) |
| 14 | Agregar un dominio lo limpia y lo guarda al instante (`LandingWidgetPageTest`) | Normalizar y guardar al agregar | C# `EntradaDelEventoTest.Los_dominios_del_widget_se_normalizan_como_en_PHP`; e2e "landing y widget: ..." |
| 15 | Lo que no es un dominio no se guarda (`LandingWidgetPageTest`) | `localhost` y similares no entran | C# `EntradaDelEventoTest.Los_dominios_del_widget_se_normalizan_como_en_PHP` (`localhost` da error); e2e "Ese no parece un dominio" |
| 16 | Quitar un dominio lo borra del evento (`LandingWidgetPageTest`) | Quitar al instante | C# `EntradaDelEventoTest.Los_dominios_del_widget_se_normalizan_como_en_PHP` (`DELETE /embed-domains/empresa.com`); e2e "Quitar empresa.com" |
| 17 | El tema cambia el codigo para pegar (`LandingWidgetPageTest`) | `data-tema` en el codigo | e2e "landing y widget: ..." (`data-tema="noir"` en el codigo) |
| 18 | Sin eventos el Escritorio lleva al wizard de crear evento (`Admin/PrimerIngresoWizardTest`, cambio de destino) | Una instalacion vacia arranca por crear el evento | La misma prueba de PHP, ahora hacia `/admin/eventos/nuevo` del admin nuevo; el asistente lo cubren C# `EventoNuevoTest` y la e2e `eventos.spec.ts` |

Las filas 1 y 9 quedaban cubiertas solo en parte; el 2026-11-04 se agregaron sus pruebas a `StaffTest` (C# `c3ac832`), con
controles en rojo (roles sin filtrar por nivel; sin cuidar el ultimo super_admin; nunca desactivar a un super_admin). Las 18 quedan cubiertas.

## 2026-11-03 — Encontrados al portar Premiar fotos (M2.6.5c)

### BUG-522: Los puntos por posicion del concurso de fotos nunca se dan (RESUELTO POR REEMPLAZO 2026-11-04: Fotos de Filament quedo de solo lectura (sin "Premiar top fotos"), M2.7.1. Antes: RESUELTO 2026-11-03 en M2.6.5c, admin nuevo; Filament sigue igual hasta su solo lectura en M2.7.1)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Fotos de Filament quedo de solo lectura (sin "Premiar top fotos"); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA (lo que el admin configura en "Puntos por posicion" no llega a nadie, sin aviso)
- **Que pasa:** "Premiar top fotos" pide los puntos con `PointsService::tryAward(..., 'top_photo_bonus', ..., $bonusPoints)`. `top_photo_bonus` no esta en DEFAULT_CONFIG ni se puede configurar en Gamificacion, asi que `isEnabled` da falso y tryAward devuelve null siempre.
- **Visto:** 2026-11-03, leyendo EventPhotoResource y PointsService al portar Premiar; confirmado en la cruzada.
- **Arreglado en (decidido por Kamilo):** C# da los puntos del puesto (`Puntos.BonoDelConcursoAsync`, accion `top_photo_bonus`, una vez por foto, con los avisos de gamification y leaderboard), sin depender de la configuracion de acciones.
- **Prueba:** `PremiosDeFotosTest` (C#) y la cruzada `tests/Cruzadas/PremiosDeFotosTest` (el leaderboard de PHP cuenta los puntos que da C#; tryAward de PHP sigue en null, queda escrito), con su control (el bono pedido como PHP no da nada).

## 2026-11-03 — Encontrados al portar el Muro (M2.6.5a)

### BUG-521: El C# no le pedia a la webapp soltar su copia de sponsors ni del muro (RESUELTO 2026-11-03 en M2.6.5a)
- **Severidad propuesta:** MEDIA (la webapp mostraba sponsors viejos hasta que vencia su copia)
- **Que pasa:** la lista de entidades que C# manda a `/api/internal/invalidate` de la webapp (`AvisosDeCambios.EntidadesDelMarco`) no tenia `sponsors` ni `wall`, que si estan en `ENTIDADES_MARCO_WEBAPP` de PHP. Cambiar sponsors desde el admin nuevo no refrescaba el directorio de la webapp.
- **Visto:** 2026-11-03, al portar el muro, comparando la lista de C# con la de PHP.
- **Arreglado en:** C# agrega `sponsors` y `wall`; una prueba compara la lista de C# con la de PHP (`AvisosDeCambiosTest`) para que no se vuelvan a separar.
- **Prueba:** `AvisosDeCambiosTest` (C#) y la cruzada `tests/Cruzadas/MuroTest` (reordenar sponsors desde C# pide soltar `sponsors`), con su control (sin `sponsors` las dos fallan).

## 2026-11-03 — Encontrados al portar la configuracion del Recap (M2.6.4a)

### BUG-520: Guardar el Recap en Filament de un evento sin configuracion apaga el recap y todos sus bloques (RESUELTO POR REEMPLAZO 2026-11-04: Recap de Filament quedo de solo lectura, M2.7.1. Antes: RESUELTO 2026-11-03 en M2.6.4a, admin nuevo; Filament sigue igual hasta su solo lectura en M2.7.1)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Recap de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** ALTA (el evento deja de generar recaps sin que nadie lo decida)
- **Que pasa:** sin `recap_config`, RecapConfigResolver aplica sus valores de fabrica (todo encendido), pero `EventRecapResource` abre con los interruptores apagados y los textos y umbrales vacios (el `default()` de Filament solo sirve al crear). Al cambiar cualquier texto y guardar, se guardan `enabled: false`, todos los bloques en false y nulls que pisan los textos y umbrales de fabrica (RecapConfigResolver::deepMerge deja pasar el null). `GenerateRecapsForEventJob` mira `enabled ?? true` y no genera nada. Ademas: acepta "Insider hasta 10 h" con "Activo hasta 5 h" y no deja vaciar un texto (el deepMerge de la pagina salta los null).
- **Visto:** 2026-11-03, con una sonda de Livewire sobre EditEventRecapSettings y en la cruzada `tests/Cruzadas/RecapTest`.
- **Arreglado en (decidido por Kamilo):** admin nuevo (C#): la lectura es la configuracion que aplica (un null guardado no pisa el de fabrica) y se guarda la configuracion entera y efectiva; Insider menor que Activo; vaciar un texto vuelve al de fabrica.
- **Prueba:** `RecapTest` (C#, 3) y la cruzada (C# deja el recap encendido para RecapConfigResolver y el job; Filament lo apaga, queda escrito), con 4 controles.

## 2026-11-03 — Encontrados al portar Encuestas (M2.6.1a)

### BUG-518: Duplicado de BUG-382 (anotado por error el 2026-11-03 al portar Encuestas; se cerro en BUG-382)

### BUG-519: El organizador (el cliente) puede usar la API del admin aunque el panel no lo deja entrar (RESUELTO 2026-11-03 en toda /api/admin/v1)
- **Severidad propuesta:** ALTA (seguridad: el cliente, que solo deberia mirar el Data Center, puede escribir con su token)
- **Que pasa:** M2.2.6 hizo que el rol `organizer` caiga directo en el Data Center y no abra el panel (en Filament `SoloDataCenter`, en la web `lib/admin/sesion.ts`). Pero su token de C# es un token del admin y su rol tiene `view-analytics`: toda ruta de la API del admin que pide solo `view-analytics` le responde. Probado con su token: `POST /events/1/surveys/2/activate` dio 200 y `GET /events/1/email-logs` dio 200.
- **Visto:** 2026-11-03, al portar Encuestas (piden `view-analytics`, como su resource de Filament).
- **Arreglado en (decidido por Kamilo):** un filtro global, `UseSinElOrganizador` (middleware despues de UseAuthorization, antes de leer cuerpo y parametros): con su token, toda ruta de /api/admin/v1 responde 403 menos `/me` (la web la usa para mandarlo al Data Center) y salir, marcadas con `AlOrganizadorTambien()`. Quien ademas tiene otro rol del panel entra normal. Cuando el Data Center pase a C# (M2.7.2), sus rutas se marcan igual.
- **Prueba:** `OrganizadorEnElAdminTest` recorre todas las operaciones del OpenAPI que sirve la API (205), con el tipo de contenido que declara cada una, y exige 403 en todas menos `/me`, salir y las del ingreso; mas `EncuestasTest`. Control: sin el filtro, 6 rutas le respondian 2xx (eventos, el evento, historial de correos y de push, encuestas y crear la post-evento).

## 2026-11-03 — Encontrados al portar Chat, Recordatorios y Limites de uso (M2.6.3b)

### BUG-515: Guardar "Limites de uso" en Filament apaga los 7 frenos anti-abuso de un evento que nunca los guardo (RESUELTO 2026-11-03 en M2.6.3b, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** ALTA (posts, comentarios, preguntas, fotos, momentos, soporte y leads quedan sin limite sin que nadie lo decida)
- **Que pasa:** sin `rate_limits` guardado, ChecksRateLimit aplica sus valores por defecto (todos encendidos: 10, 30, 10, 20, 10, 5 y 200 por dia), pero el formulario abre con los 7 interruptores apagados (el `default()` de Filament solo sirve al crear). Al cambiar cualquier cosa y guardar, se guardan los 7 como `enabled: false`.
- **Visto:** 2026-11-03, con una sonda de Livewire sobre EditRateLimitSettings y en la cruzada `tests/Cruzadas/AjustesDelEventoTest` (con 5 solicitudes de hoy, el freno de soporte deja de frenar en el evento guardado por Filament).
- **Arreglado en:** admin nuevo (C#): la lectura es la efectiva de ChecksRateLimit y cada limite que viene se guarda completo; apagar uno conserva su tope.
- **Prueba:** `AjustesDelEventoTest` (C#), la cruzada (ChecksRateLimit frena en C# y no en Filament, queda escrito) y la e2e `ajustes-del-evento.spec`.

### BUG-516: Recordatorios de Filament borra en silencio los minutos que no valen, acepta repetidos y quita los minutos al apagarlos (RESUELTO 2026-11-03 en M2.6.3b, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** MEDIA (el organizador escribe 90 y el recordatorio desaparece sin aviso; activados sin minutos no sale ninguno)
- **Que pasa:** `mutateFormDataBeforeSave` filtra lo que no esta entre 1 y 60 sin avisar, no quita repetidos (15, 5, 5) y deja guardar activados con la lista vacia. Al apagarlos el campo se esconde y `windows` desaparece del JSON: al volver a prenderlos salen 15 y 5.
- **Visto:** 2026-11-03, con la sonda y en la cruzada.
- **Arreglado en:** admin nuevo: 422 con el minuto que no vale, sin repetidos, al menos uno si estan activos, y apagarlos conserva los minutos.
- **Prueba:** `AjustesDelEventoTest` (C#), la cruzada (SendAgendaRemindersJob::resolveConfig igual; el 90 de Filament queda escrito) y la e2e.

### BUG-517: El modo lento del chat vacio tumba Filament con un 500 (RESUELTO 2026-11-03 en M2.6.3b, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** BAJA (error de servidor en vez de un aviso en el campo)
- **Que pasa:** `chat_slow_mode_seconds` no es obligatorio en el formulario; vacio manda null a una columna NOT NULL y MySQL responde con error.
- **Visto:** 2026-11-03, con la sonda.
- **Arreglado en:** admin nuevo: 422 en el campo ("El modo lento: escribe un número.").
- **Prueba:** `AjustesDelEventoTest` (C#) y la e2e. Control: aceptar vacio como 0 hace fallar la prueba de C#.

## 2026-11-03 — Encontrados al portar los Ajustes de Gamificacion (M2.6.3a)

### BUG-513: Filament no guarda la asistencia a sesiones de Gamificacion (RESUELTO POR REEMPLAZO 2026-11-04: Ajustes de Gamificacion de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene: el admin nuevo la guarda desde M2.6.3a. Pendiente de M2.7.1: pasa a RESUELTO POR REEMPLAZO con la fecha en que Ajustes de Gamificacion de Filament quede de solo lectura u oculta; PHP no se arregla)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Ajustes de Gamificacion de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** ALTA (el organizador cambia los puntos por asistir o el criterio del certificado, Filament dice guardado y no cambia nada)
- **Que pasa:** la seccion "Asistencia a sesiones" de `GamificationSettingsResource` edita `attendance_min_minutes`, `attendance_points`, `attendance_bonus_full`, `certificate_min_sessions` y `certificate_min_duration_pct`, pero ninguna esta en `$fillable` de `Event`: `update()` las descarta sin avisar. `AwardSessionAttendancePointsJob` y `RecapService` siguen leyendo los valores por defecto de la migracion.
- **Visto:** 2026-11-03, en la cruzada `tests/Cruzadas/GamificacionTest`: el gemelo guardado por Filament quedo con 10, 25, 50, 1 y 60.
- **Arreglado en:** admin nuevo (C#): `PUT /events/{e}/gamification` las guarda con los topes de Filament. **Decidido por Kamilo (2026-11-03): no se arregla en PHP** (el `$fillable` no se toca); `GamificationSettingsResource` se oculta del panel o queda de solo lectura en M2.7.1, para que nadie guarde ahi creyendo que cambio la asistencia.
- **Prueba:** `GamificacionTest` (C#) y la cruzada (C# las guarda y PHP las lee; Filament no, queda escrito en la prueba).

### BUG-514: Apagar "Tiene premio al completar" del pasaporte no borra el premio (RESUELTO 2026-11-03 en M2.6.3a, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** MEDIA (la app sigue mostrando un premio del pasaporte que el organizador quito)
- **Que pasa:** el interruptor no se guarda (`dehydrated(false)`) y esconde el campo `passport_prize`; un campo escondido no se guarda, asi que el premio queda en la base y `PassportController` lo sigue devolviendo como `prize`.
- **Visto:** 2026-11-03, en la cruzada `tests/Cruzadas/GamificacionTest`.
- **Arreglado en:** admin nuevo: apagar el interruptor manda `passport_prize` vacio y queda null.
- **Prueba:** la cruzada (C# deja null; Filament deja "Cena VIP", queda escrito en la prueba) y la e2e `gamificacion.spec`.

## 2026-11-02 — Encontrados al darle canales de push a Iris en el seeder de contratos

### BUG-512: Las pruebas de documentos de C# borraban los documentos del seeder de la base compartida, y la e2e de documentos dependia de eso (RESUELTO 2026-11-02; solo pruebas)
- **Severidad propuesta:** MEDIA (pruebas que dependen del orden: la e2e pasaba en el MSI solo porque antes corrian las pruebas de C# que vaciaban la base)
- **Que pasa:** el evento 1 de `ContratoSeeder` trae dos documentos ("Programa del evento" y "Diapositivas de la apertura"). `DocumentosTest` y `RegenerarZipDeDocumentosTest` decian "vuelve al mundo del seeder: sin documentos" y al terminar borraban TODOS los documentos del evento 1 de `eventos_contratos_base`. `documentos.spec` (e2e) esperaba la lista vacia.
- **Visto:** 2026-11-02, al sembrar de nuevo la base local para darle canales a Iris: los documentos volvieron y la e2e fallo.
- **Arreglado en:** C# `cbdf779` (`DocumentosSembrados`: las dos pruebas apartan los documentos del seeder al empezar y los devuelven con sus ids al terminar) y web `096ed7a` (la e2e empieza con los dos del seeder y los borra desde la fila).
- **Prueba:** la suite de C# deja los 2 documentos del evento 1 en la base; la e2e completa pasa con la base intacta. Control: sin devolverlos, la base queda sin ellos (detectado).

## 2026-11-02 — Encontrados al portar Anuncios (M2.5.1)

### BUG-510: Un anuncio con la audiencia vacia no lo ve nadie en la app, pero el socket se lo reparte a todos (RESUELTO 2026-11-02 en M2.5.1a, admin nuevo; los `[]` viejos pasan a null con la migracion de BUG-525, 2026-11-05)
- **Severidad propuesta:** MEDIA (un anuncio "para todos" que nadie ve en su lista)
- **Que pasa:** el CheckboxList de Filament sin casillas guarda `roles = []`. La lista de la app (`AnnouncementController@index`) pide `roles IS NULL` o que contenga el rol: con `[]` no sale para nadie. `AnnouncementObserver` usa `empty($roles)` y lo trata como para todos: lo manda con el dato por el socket. La ayuda del formulario dice "Sin marcar ninguno = todos".
- **Verificado:** si, 2026-11-02: en `eventos_db` hay un anuncio con `roles = []`.
- **Arreglado en:** admin nuevo: una audiencia vacia (o desmarcada) se guarda null. Los `[]` que ya existian los pasa a null la migracion `2026_11_05_120000_roles_vacios_son_para_todos` (decision de Kamilo 2026-11-05, con BUG-525).
- **Prueba:** `AnunciosTest.Crear_valida...` (null en la base) y la cruzada `AnunciosTest` (la ven Ana y Carla). Control: guardando `[]` falla.

### BUG-511: El push de un anuncio no le llega a quien solo usa la webapp (RESUELTO 2026-11-02 en M2.5.1b, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** MEDIA (quien no tiene la app movil nunca recibe el push de un anuncio)
- **Que pasa:** `AnnouncementResource::sendPush` elige a los asistentes con `whereNotNull('expo_push_token')`; `dispatchToAttendees` despues manda tambien a los navegadores suscritos, pero solo de esos. Quien tiene solo suscripcion del navegador queda fuera.
- **Verificado:** leyendo el codigo (`AnnouncementResource.php`, `sendPush`), 2026-11-02.
- **Arreglo:** M2.5.1b, decision de Kamilo: la audiencia del push es quien tenga token de Expo o una suscripcion del navegador.
- **Prueba:** `AnunciosTest.Publicar_con_push...` (Nico, solo navegador, tiene su log) y la cruzada `AnunciosTest` (Bruno, solo navegador). Control: con solo Expo falla.

## 2026-11-02 — Encontrados al portar Soporte (M2.4.6)

### BUG-509: Quienes operan el evento no ven Soporte (RESUELTO 2026-11-02 en M2.4.6, admin nuevo; Filament sigue igual hasta apagarse)
- **Severidad propuesta:** ALTA (las preguntas de los asistentes no las ve quien opera el evento)
- **Que pasa:** `SupportRequestResource` pide `view-content`, y en `RoleSeeder` ese permiso lo tienen moderator, attendee y speaker, no `org_admin` ni `event_admin`. En Filament solo el moderador y el super_admin ven Soporte.
- **Verificado:** si, 2026-11-02: la e2e del admin nuevo entra como `event_admin` (staff del seeder) y Soporte daba 404.
- **Arreglado en:** admin nuevo, por decision de Kamilo: Soporte entra con `view-content` o `manage-content` (C# `ConAlgunPermiso`, menu y paginas de la web). Anexo B.
- **Prueba:** `SoporteTest.La_lista_filtra...` (event_admin y org_admin listan; organizer 403) y vitest del menu. Control: con solo `view-content` falla.

## 2026-11-01 — Encontrados al portar los premios (M2.4.5)

### BUG-508: Las horas que guarda C# pueden quedar hasta medio segundo en el futuro (MySQL redondea las fracciones) (RESUELTO 2026-11-01 en M2.4.5; solo C#)
- **Severidad propuesta:** MEDIA donde la hora se compara con `now()` (lo que se publica o se programa); BAJA en el resto
- **Que pasa:** C# escribe las fechas con fracciones de segundo (`hora.Ahora().UtcDateTime`) y las columnas `timestamp` de MySQL las REDONDEAN, no las cortan: 10:00:00,6 queda 10:00:01. Laravel escribe sin fracciones. Un anuncio privado con `published_at` un segundo en el futuro no sale en `AnnouncementController@index` de PHP (`published_at <= now()`), y la app lo pide justo en ese segundo porque C# avisa por el socket al instante: no lo ve hasta el siguiente refresco.
- **Verificado:** si, 2026-11-01, en la cruzada de Golden Tickets (`published_at` 17:46:29 con `now()` de PHP en 17:46:28).
- **Arreglado en:** primero en Premios (M2.4.5b) y despues, por decision de Kamilo, en general: el conversor de fechas de `EventosDb` corta las fracciones al escribir (`ZonaDeLaApp.HaciaLaBase`) a los decimales de la columna; `room_movements.scanned_at` y `device_timestamp` (`timestamp(3)`) conservan las milesimas. Premios ya no corta por su cuenta.
- **Prueba:** `FechasTest.Hacia_la_base_corta_las_fracciones_sin_redondear`, `FechasTest.Una_hora_con_fracciones_queda_en_su_segundo...` (MySQL) y `GoldenTicketsTest.El_anuncio_privado_se_guarda_sin_fracciones_de_segundo` (reloj fijo en x,9 s). Controles: sin cortar fallan las tres; sin la excepcion de `timestamp(3)` falla la de milesimas.

### BUG-507: Una sesion del staff con `session_id` ilegible rompe cerrar sesiones en C# (RESUELTO 2026-11-01 en M2.4.4c; solo C#)
- **Severidad propuesta:** BAJA (hace falta una fila danada o cifrada con una llave que ya no esta; hoy no deberia pasar)
- **Que pasa:** `CierreDeAccesos.CerrarSesionesAsync` (cambiar la clave, desactivar, restablecer el segundo factor) solo atrapa `CryptographicException` al descifrar `staff_sessions.session_id`, pero `CifradoDeLaravel.Descifrar` lanza `CifradoInvalidoException` (MAC invalida, carga invalida) o `FormatException` (base64 roto). Con una fila asi la peticion responde 500 y no se cierra nada.
- **Verificado:** si, 2026-11-01, leyendo `CifradoDeLaravel.Descifrar` (lineas 61, 82 y 119) al escribir la limpieza de M2.4.4c, que ya atrapa las tres (con prueba de una fila ilegible).
- **Arreglo (Kamilo pidio arreglarlo en el mismo bloque, 2026-11-01):** `CierreDeAccesos` atrapa las tres y cierra igual la fila (C# `5957a5f`) (borra `staff_sessions`; no se sabe de que sesion o token era). Prueba `Admin/StaffTest.Una_sesion_ilegible_no_rompe_el_cierre_y_se_borra_igual` (base64 roto y MAC invalida); control: volver a atrapar solo `CryptographicException` la hace fallar.

### BUG-506: Borrar a un miembro del staff con acciones en la bitacora rompe "Eliminar" en Filament (RESUELTO POR REEMPLAZO 2026-11-04: Staff de Filament quedo de solo lectura (sin "Eliminar"), M2.7.1. Antes: ABIERTO en PHP; resuelto en el admin nuevo)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Staff de Filament quedo de solo lectura (sin "Eliminar"); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA (la accion falla con un error de base de datos en vez de explicar que pasa)
- **Que pasa:** `admin_audit_log.user_id` es `restrictOnDelete`. Si la persona aprobo, baneo o hizo cualquier accion que deja bitacora, `DeleteAction` de `EditUser` lanza la violacion de llave foranea.
- **Verificado:** si, 2026-11-01, leyendo la migracion `create_moderation_tables` (`foreignId('user_id')->constrained()->restrictOnDelete()`) y `EditUser::getHeaderActions` (borra sin revisar).
- **Arreglo (decision de Kamilo, 2026-11-01):** el admin nuevo responde 422 con "Tiene acciones en la bitacora: desactivala en vez de eliminarla" y la pantalla ofrece desactivar. La bitacora no se toca.

### BUG-505: La contrasena de un miembro del staff la fija quien crea la cuenta (ABIERTO 2026-11-01; deuda de seguridad aceptada por Kamilo)
- **Severidad propuesta:** MEDIA (quien crea la cuenta conoce la contrasena de otra persona; mitigado porque el segundo factor es obligatorio en el primer ingreso y sin el no se entra)
- **Que pasa:** en "Staff y permisos" (Filament, y el admin nuevo desde M2.4.4a, igual que hoy por decision de Kamilo) quien crea a la persona escribe su contrasena y se la tiene que pasar.
- **Verificado:** si, 2026-11-01, leyendo `UserResource` (campo `password` obligatorio al crear).
- **Flujo correcto:** crear la cuenta sin contrasena y mandarle a la persona un correo con un enlace para fijar la propia.
- **Cuando se cierra (decision de Kamilo, 2026-11-01):** al cerrar el hito 1, o antes si un cliente lo pide.

## 2026-11-01 — Encontrados al portar los webhooks del admin (M2.4.3a, M2.4.3b y M2.4.3c)

### BUG-504: El historial de webhooks de Filament muestra los envios de todos los eventos (RESUELTO POR REEMPLAZO 2026-11-04: el historial de webhooks de Filament se oculto y su direccion lleva al admin nuevo, M2.7.1. Antes: CRUCE ENTRE EVENTOS, regla 26; ABIERTO en PHP; resuelto en el admin nuevo)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el historial de webhooks de Filament se oculto y su direccion lleva al admin nuevo; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** ALTA (cruce entre eventos: el staff de un evento ve los envios y check-ins de partners de otros eventos y organizaciones, con sus datos de personas en el payload)
- **Que pasa:** `WebhookLogResource` no tiene `getEloquentQuery` por evento (los otros dos recursos del cluster si). La tabla y el detalle muestran cualquier `webhook_logs`. Esta fuera del menu desde julio, pero la URL `/admin/webhooks/webhook-logs` abre igual.
- **Verificado:** si, 2026-11-01, leyendo `WebhookLogResource.php` (sin filtro por evento) frente a `WebhookEndpointResource` y `WebhookApiKeyResource` (con `where('event_id', EventContext::id())`).
- **Arreglo:** el historial del admin nuevo (M2.4.3c) pasa por el filtro de raiz de C#: solo los logs que cuelgan de un webhook o una llave del evento; los que quedaron sin ninguno de los dos no se pueden atribuir y no salen. `Admin/HistorialDeWebhooksTest` lo cubre (control: sin el filtro, falla). PHP congelado: muere con Filament (M2.8.3).

### BUG-503: Llaves de entrada de los partners en texto plano hasta M4d.9 (ARREGLADO EN C# 2026-12-08, M4d.9, plan de Kamilo; la migracion a SHA-256 corre con el cruce de M4d.11)
- **Severidad propuesta:** MEDIA (quien lea la tabla `webhook_api_keys`, un respaldo o un volcado de la base, puede marcar check-ins como cualquier partner)
- **Que pasa:** la columna `key` de `webhook_api_keys` guarda la llave `wh_live_...` tal cual. El check-in de partners (`WebhookInboundController`, PHP hasta M4d.9) la busca comparando el texto (`where('key', $key)`), asi que no se puede pasar a hash sin romperlo, y PHP esta congelado.
- **Verificado:** si, 2026-11-01, leyendo `WebhookInboundController::authenticate` y la migracion `create_webhook_api_keys_table` (`string('key', 64)->unique()`).
- **Mientras tanto (M2.4.3b, C# `49e462a`):** la llave completa se entrega una sola vez (al crear o regenerar) y la API del admin nunca la vuelve a devolver; la lista y el detalle solo muestran los ultimos 4 caracteres.
- **Cuando se cierra (decision de Kamilo, 2026-11-01):** en M4d.9, cuando el check-in de partners pase a C#: (1) migracion que pasa las llaves existentes a hash (el partner no nota nada: su llave sigue siendo la misma), (2) columna con los ultimos 4 caracteres (un hash no los guarda), (3) texto nuevo de la especificacion (ya no puede traer la llave completa: "la que se mostro al crearla, termina en abcd").
- **Arreglado en (Kamilo 2026-12-08):** C# `4ffe397`, backend `17587aa`. `key` guarda el SHA-256 (como Sanctum) y `key_last4` los ultimos 4
  (migracion `2026_12_08_130000`); la de pasar las llaves de hoy a SHA-256 vive en `database/migrations/cruce` y corre con el cruce de
  M4d.11 (`--path`) junto con `Webhooks__LlavesConHash=true` (DESPLIEGUE PENDIENTE, paso 14). C# busca por SHA-256 y, hasta el cruce,
  por el texto solo si empieza por `wh_live_` (un SHA-256 leido de la base nunca sirve); el camino en texto sale en M4d.12. La
  especificacion ya no escribe la llave ("termina en abcd"). Pruebas: Feature `HashDeLlavesDeWebhookTest` (control: sin el SHA-256,
  rojo), `Tests/Webhooks/WebhooksEntrantesTest` (SHA-256 y regenerar; control: sin exigir `wh_live_`, el SHA-256 entraba), cruzada de
  llaves (con el interruptor apagado, PHP acepta la llave que crea C#).
- **Etapa 3 (M4d.12, 2026-12-09, C# `66350a1`, backend `55a022a`):** salio el camino en texto y el interruptor `Webhooks:LlavesConHash`: C#
  busca solo por SHA-256 y siempre guarda el SHA-256. Las bases de prueba y de medicion corren la migracion del cruce al sembrar. Prueba:
  `WebhooksEntrantesTest` (una fila en texto ya no entra; control: con la busqueda en texto, rojo); 28 contratos de webhooks contra C#;
  cruzadas de webhooks y de llaves (la de llaves usa el check-in de C#). La migracion del paso 14 de despliegue ahora es obligatoria.

### BUG-501: El resumen de Webhooks de Filament cuenta los envios de todos los eventos (RESUELTO POR REEMPLAZO 2026-11-04: el resumen de Webhooks de Filament se quito, M2.7.1. Antes: ABIERTO en PHP; resuelto en el admin nuevo, C# `8382bd6`)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el resumen de Webhooks de Filament se quito; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA (cruce de eventos: el staff de un evento ve cifras de envios de otros eventos y organizaciones)
- **Que pasa:** `WebhookStatsWidget` cuenta `webhook_logs` sin filtrar por evento ("Enviados hoy", "Check-ins recibidos hoy", "Tasa de exito"). Ademas la tasa dice "Outbound ultimas 24h" y cuenta desde la medianoche.
- **Verificado:** si, 2026-11-01, leyendo `ListWebhookEndpoints.php` (las tres consultas no tienen `event_id` ni pasan por el endpoint).
- **Arreglo:** el resumen del admin nuevo cuenta solo los logs que cuelgan de un webhook o una llave del evento (el filtro de raiz de C#) y dice "de hoy". PHP congelado: muere con Filament (M2.8.3).

### BUG-502: "Enviar prueba" de Filament muestra un resultado viejo con el webhook inactivo y rompe con una caida de red (RESUELTO POR REEMPLAZO 2026-11-04: Webhooks de Filament quedo de solo lectura (sin "Enviar prueba"), M2.7.1. Antes: ABIERTO en PHP; resuelto en el admin nuevo, C# `8382bd6`)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Webhooks de Filament quedo de solo lectura (sin "Enviar prueba"); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (solo el staff, en Filament)
- **Que pasa:** con el webhook inactivo `DispatchWebhookJob` no manda nada, pero la accion lee el ultimo log del endpoint y avisa ese resultado (de otro envio). Con una caida de red el job lanza la excepcion dentro del `dispatchSync` y la accion se rompe sin aviso.
- **Verificado:** si, 2026-11-01, leyendo `WebhookEndpointResource.php` (send_test) y `DispatchWebhookJob::handle`.
- **Arreglo:** en el admin nuevo, inactivo responde 422 "El webhook esta inactivo" sin mandar nada, y sin respuesta dice "no respondio". `Admin/WebhooksTest` lo cubre.

## 2026-11-01 — Encontrados al portar los baneos (M2.4.2)

### BUG-500: La cruzada de aprobar tomaba el primer correo de C# y no esperaba el de Gina (RESUELTO 2026-11-01, backend `22c722f`; infraestructura de pruebas)
- **Severidad propuesta:** MEDIA (la corrida 41280391361 del MSI, la de `dac82ab`, fallo en `Cruzadas\AsistentesTest` igual que la anterior, sin un error de producto)
- **Que pasa:** `activarDosPasosPorCSharp` encola el correo "Activaste la verificacion en dos pasos" del staff. `correosDeCSharp(1)` terminaba la espera con cualquier correo y la prueba buscaba el de Gina, que llegaba segundos despues ("Trying to access array offset on null"). BUG-498 era real, pero no era la causa de este fallo. `BaneosTest` tenia el mismo patron.
- **Verificado:** si, 2026-11-01, en el MSI: al fallar, el registro de C# solo tenia el correo del staff; 5 segundos despues ya estaba el de Gina. Fallaba 3 de 3.
- **Arreglo:** `correosDeCSharp` recibe `para:` y espera los correos de esa direccion (como `webhooksDeCSharp` con `$solo`); `AsistentesTest` y `BaneosTest` lo usan. Control: sin el arreglo, 3 de 3 en rojo; con el arreglo, 3 de 3 en verde, y las cruzadas completas 50/50.

### BUG-498: Restos de corridas anteriores en la cola de Hangfire de las pruebas se colaban en las cruzadas (RESUELTO 2026-11-01, C# `dac82ab`; infraestructura de pruebas)
- **Severidad propuesta:** MEDIA (la corrida 41274882799 del MSI fallo en `Cruzadas\AsistentesTest` sin un error de producto)
- **Que pasa:** la base 15 de Redis guarda la cola de Hangfire del modo contratos. Quedaban trabajos de corridas anteriores (correos que el C# de los contratos encolo antes de apagarse, reintentos de webhooks programados). El C# de las cruzadas los ejecutaba al arrancar o a mitad de una prueba, el correo caia en el registro despues del reinicio y la prueba de aprobar tomaba un correo que no era el de Gina ("Trying to access array offset on null").
- **Verificado:** si, 2026-11-01: en el MSI, el log del C# de las cruzadas corre un correo antes de la primera prueba y la base 15 conservaba un `EnviarWebhook` programado.
- **Arreglo:** en modo contratos, C# vacia la base 15 antes de que arranque el servidor de Hangfire (como cada reinicio; con Redis caido deja un aviso y sigue). `ModoContratosTest` deja un reintento programado y comprueba que no sobrevive; su control (sin el vaciado) falla. Lo que queda: un trabajo que esta corriendo justo cuando una prueba reinicia puede caer despues del reinicio (no se vio).

### BUG-499: BanService guarda la fecha de fin sin convertirla si llega con zona (ABIERTO en PHP; sin consumidor, C# lo hace bien)
- **Severidad propuesta:** BAJA (solo la ruta `/api/v1/admin/attendees/{id}/ban`, que no usan la webapp, la app ni el kiosko; Filament manda la hora local)
- **Que pasa:** `expires_at` = `2027-01-15T04:00:00Z` queda en la base como `2027-01-15 04:00:00` (la hora UTC escrita como si fuera de Bogota: 5 horas de mas). C# la guarda en la hora de la base (`2027-01-14 23:00:00`). La bitacora de PHP guarda el texto tal como llego; la de C#, la fecha en ISO con la zona de la app.
- **Verificado:** si, 2026-11-01: lo destapo la cruzada `Cruzadas\BaneosTest` (la fila de PHP y la de C# no coincidian); con la hora local las dos quedan iguales.
- **Para decidir:** nada que hacer en PHP (congelado y sin consumidor); la ruta muere cuando el admin nuevo reemplace a Filament.

## 2026-11-01 — Encontrados al prender el MSI (runner de verificar.sh)

### BUG-497: El ping del totem de sala no ve una sesion que empezo antes de la medianoche, y su prueba falla entre las 00:00 y las 00:10 (PRUEBA ARREGLADA 2026-11-01, backend `f8f6110`; PING RESUELTO EN C# 2026-12-05, M4d.2)
- **Severidad propuesta:** BAJA en producto (una sesion que cruza la medianoche desaparece del totem) y MEDIA en la verificacion (la suite falla segun la hora a la que corre)
- **Que pasa:** `RoomCheckinController::ping` busca las sesiones del salon con `start_datetime >= hoy 00:00`. `test_ping_returns_active_session` crea una sesion que empezo hace 10 minutos: corrida entre las 00:00 y las 00:10 de Bogota, la sesion queda en el dia anterior y el ping no la devuelve.
- **Verificado:** si, 2026-11-01: el runner del MSI corrio la suite a las 00:0x de Bogota y fallo solo esa prueba ("null is identical to 'Active Talk'"); en la corrida an- **Decision (Kamilo, 2026-11-01): opcion (b).** Ahora se congela la hora en la prueba y PHP no se toca (sigue congelado). Al portar el ping en M4d.2, C# lo arregla: devuelve tambien la sesion en curso aunque haya empezado ayer. Se anota como diferencia con PHP.
- **Arreglo en la prueba:** `test_ping_returns_active_session` fija la hora a las 12:00 con `travelTo`. Control: con la hora a las 00:05 falla igual que en el MSI ("null is identical to 'Active Talk'"); a mediodia pasa, y `RoomCheckinTest` pasa entera (23).ir la sesion en curso aunque haya empezado ayer).
- **Arreglado en C# (M4d.2, 2026-12-05):** el ping incluye las sesiones que empezaron antes de la medianoche y terminan hoy o despues,
  en orden de inicio como PHP. Prueba: contrato `GET rooms/ping con la sesion que empezo ayer (C# la muestra en vivo, BUG-497)`, escenario
  `sesion-desde-ayer`. Control: con el filtro de PHP (solo las que empiezan hoy), rojo.

### BUG-496: Cuatro clases de prueba de C# abrian MySQL en el paso sin base de verificar.sh (RESUELTO 2026-11-01, C# `3aa2d1a`)
- **Severidad propuesta:** MEDIA (el runner del MSI fallaba siempre desde M2.3.3c1 y nadie lo veia: el MSI estaba apagado y las corridas se cancelaban)
- **Que pasa:** `DocumentosTest`, `SesionesTest`, `RegenerarZipDeDocumentosTest` y `DespachoYAsistenteTest` mezclan pruebas con y sin base y limpiaban la base en `DisposeAsync` (el ZIP tambien en `InitializeAsync`) aunque la prueba no la usara; el primer paso de verificar.sh corre sin `EVENTOS_MYSQL_PRUEBAS` y daba 39 errores. En Windows no se veia porque siempre se corre con la base.
- **Arreglo:** sin la variable no se abre la base (como ya hacian `TokenDeSanctumTest`, `FiltroPorEventoTest` y `FiltrosDeAccesoTest`). Sin MySQL: 241 pasan y 191 se omiten.

### BUG-495: ContratoSeeder pone en `staff_room_assignments.assigned_by` el id de la persona y no el del asistente (RESUELTO 2026-11-01 en el seeder, backend)
- **Severidad propuesta:** MEDIA (solo datos de prueba: la suite de PHP contra MySQL fallaba en `ActivacionImportadoTest` segun el orden)
- **Que pasa:** `'assigned_by' => $u['dario']->id` usa el id de `users`, pero la llave apunta a `attendees`. En una base recien creada los dos valen 4 y pasa; con `RefreshDatabase` en MySQL los contadores no vuelven a 1 y la llave falla.
- **Verificado:** si, 2026-11-01: la suite completa contra MySQL fallaba igual en Windows y en el MSI (1452 sobre `staff_room_assignments_assigned_by_foreign`); sola pasaba.
- **Arreglo:** `$a['dario']->id`. En una base nueva deja los mismos datos (los contratos no cambian). Suite de PHP contra MySQL: 1264 pasan.

## 2026-10-31 — Encontrado al portar el perfil del asistente (M2.4.1b)

### BUG-494: Las bases de trabajo de contratos y cruzadas no tienen llaves foraneas (RESUELTO 2026-10-31 en C# `87621ac` y `39a1537`, backend `d923deb`; infraestructura de pruebas)
- **Severidad propuesta:** MEDIA (no rompe produccion, pero las pruebas contra esas bases no ven las cascadas ni las violaciones de llave: una escritura de C# con una referencia invalida pasaria ahi y fallaria en produccion)
- **Que pasa:** `ReinicioDeContratos.CopiarEsquemaAsync` copia cada tabla de `eventos_contratos_base` con `CREATE TABLE ... LIKE`, y MySQL no copia las llaves foraneas con LIKE. La de referencia tiene 192; `eventos_contratos` y `eventos_cruzadas_pruebas`, 0.
- **Verificado:** si, 2026-10-31: en la cruzada `PerfilDeAsistenteTest`, borrar un asistente desde C# dejaba su `points_log` (sin la cascada); `information_schema.REFERENTIAL_CONSTRAINTS` da 192 en la referencia y 0 en las de trabajo.
- **Mientras tanto:** lo que depende de una cascada se comprueba en las pruebas de C# contra la base de referencia (`PerfilDeAsistenteTest` comprueba que se borran los puntos).
- **Arreglo (aprobado por Kamilo 2026-10-31):** `ReinicioDeContratos` recrea, despues de copiar las tablas, todas las llaves de la referencia (nombre, columnas en orden, ON DELETE y ON UPDATE) leidas de `information_schema`. `ReinicioDeContratosTest` copia hacia la base desechable y compara el conteo y la definicion de cada llave con la referencia, y que una cascada borre de verdad; su control (sin recrear las llaves) falla. Con las llaves puestas pasan contratos 12/12, cruzadas 48/48 y e2e admin 35/35: ninguna dependia de que no estuvieran. La cruzada del perfil vuelve a comprobar la cascada.
- **Regla nueva (Kamilo):** los controles destructivos corren contra la base desechable (`scripts/base-desechable.sh`, copia con `mysqldump` de la referencia), nunca contra la compartida (BUENAS-PRACTICAS regla 27, CLAUDE.md de C#). `verificar.sh` la arma antes de las pruebas de C#.
- **Visto de paso:** `eventos_db` (desarrollo local) tiene 191 llaves y la referencia 192: le falta una migracion por aplicar.

## 2026-10-30 — Encontrados al portar los webhooks (M2.3.6b)

### BUG-493: Un 5xx del sistema del cliente no se reintenta en un webhook y el evento se pierde (RESUELTO en C#; ABIERTO en PHP)
- **Severidad propuesta:** MEDIA (un cliente caido un minuto, o un 503 de mantenimiento, pierde ese evento para siempre y su endpoint pasa a `needs_attention` con 3)
- **Que pasa:** `DispatchWebhookJob` solo reintenta los errores de red (la excepcion) y el 429; con cualquier otro codigo que no sea 2xx llama a `fail()` en el primer intento.
- **Verificado:** si, 2026-10-30, leyendo `DispatchWebhookJob::handle` (el `$this->fail(...)` de la rama `! $response->successful()`).
- **En C#:** un 5xx se reintenta a los 60 y 300 s, hasta 3 intentos, igual que un error de red (`EnviarWebhookTest`). Un 4xx y un 3xx no (reintentar no los arregla). Decidido por Kamilo: sin consumidores externos de webhooks al momento del cambio (Anexo B).

### BUG-492: Los webhooks de asistente mandan `phone`, `company`, `job_title` y `photo_url` siempre en null, y `attendee.updated` no salta cuando cambian los datos de la persona (RESUELTO en C#; ABIERTO en PHP)
- **Severidad propuesta:** MEDIA (el CRM del cliente recibe el registro sin telefono, empresa, cargo ni foto, y no se entera de que la persona editó su perfil)
- **Que pasa:** `AttendeeWebhookEffects::enviar` lee `$attendee->phone`, `->company`, `->job_title` y `->photo_url`, pero esas columnas son de `users`, no de `attendees`; Eloquent devuelve null. `CAMPOS_RELEVANTES` mira `name`, `phone`, `company` y `job_title` en el asistente, que tampoco los tiene: solo las etiquetas disparan `attendee.updated`.
- **Verificado:** si, 2026-10-30, con tinker contra la base sembrada: un asistente cuya persona tiene `company` "Empresa Ana" y `job_title` "Cargo Ana" devuelve null en `$attendee->company` y `->job_title`; `attendees` no tiene esas columnas. Y en la cruzada `WebhooksTest`: el job real de PHP manda los cuatro campos en null.
- **En C#:** los cuatro salen con el valor real de la persona, escritos como los escribe `json_encode`, y `attendee.updated` salta tambien por su nombre, telefono, empresa o cargo (`DespachoYAsistenteTest`, `WebhooksTest`). Decidido por Kamilo: sin consumidores externos de webhooks al momento del cambio (Anexo B). Una edicion de perfil que cambie esos datos tiene que llamar al despacho por cada asistente de la persona (uno por evento) cuando se porte la edicion de perfil (M4b).

## 2026-10-30 — Encontrado al portar Onboarding de la app (M2.3.4c)

### BUG-491: Vaciar un texto del onboarding en Filament no lo borra (RESUELTO POR REEMPLAZO 2026-11-04: el Onboarding de Filament (resource oculto y pestana de Branding) quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# lo hace distinto a proposito)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el Onboarding de Filament (resource oculto y pestana de Branding) quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (el organizador no puede quitar un titulo ya escrito; solo cambiarlo por otro)
- **Que pasa:** `EditEventBranding::deepMergeConfig` solo copia un valor si `$value !== null`; Laravel convierte el texto vacio en `null`, asi que al vaciar un campo del onboarding (titulo, subtitulo, botones, hints) el valor guardado queda como estaba.
- **Verificado:** si, 2026-10-30, con la prueba cruzada `tests/Cruzadas/OnboardingTest` (segunda prueba): `title_line1` guardado como `Hola` y vaciado en el formulario de Filament sigue siendo `Hola`.
- **En C#:** vaciar un texto lo quita del JSON y la app vuelve a su texto de siempre. Diferencia decidida (Anexo B); la cruzada la fija. En PHP queda abierto hasta que Filament se apague (M2.7).

## 2026-10-30 — Encontrado al portar Branding (M2.3.4b)

### BUG-490: `organizer_name` admite 255 en Filament pero la columna es de 120 y un nombre largo da error 500 (RESUELTO POR REEMPLAZO 2026-11-04: Branding de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Branding de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (hay que escribir un nombre de organizador de mas de 120 caracteres)
- **Que pasa:** `EventBrandingResource` deja `maxLength(255)` pero `events.organizer_name` es `varchar(120)`; con mas de 120 MySQL responde `Data too long for column` y Filament muestra un 500 en vez de un error del campo.
- **Verificado:** si, 2026-10-30, con tinker contra MySQL: un valor de 121 caracteres da `Data too long`.
- **En C#:** el tope es 120 y devuelve 422 (`BrandingTest`). En PHP queda abierto hasta que Filament se apague (M2.7).

## 2026-10-29 — Encontrado al portar Documentos (M2.3.3c1)

### BUG-489: Reordenar documentos en Filament no arma el ZIP, no borra la cache y no avisa a los clientes (RESUELTO POR REEMPLAZO 2026-10-29: la lista de Documentos de Filament quedo de solo lectura, sin ordenar, en M2.3.3c1; C# ordena con sus efectos)
- **Severidad propuesta:** BAJA (el orden nuevo llega a los asistentes cuando vence la cache de 5 minutos; el ZIP queda con el orden anterior hasta el siguiente cambio)
- **Que pasa:** el arrastre de la tabla de `DocumentResource` (`reorderable('sort_order')`) hace un `UPDATE` directo sin eventos del modelo, asi que `DocumentObserver` y `ContentObserver` no corren: no se programa el ZIP, `event:{id}:documents` sigue en cache y no se avisa `documents`. Misma causa que BUG-484 y BUG-488.
- **Verificado:** si, 2026-10-29, con una prueba temporal contra el codigo anterior de `DocumentResource` (`ListDocuments` con `reorderTable([b, a])`): el orden cambia, pero `RegenerateDocumentsZipJob` no se despacha y la cache vieja sigue; de control, `$documento->update(...)` si despacha el job y borra la cache. No se dejo en el repo (regla 6).
- **En C#:** `POST /documents/reorder` corre los mismos efectos que guardar; `DocumentosTest`. En PHP queda abierto hasta que Filament se apague (M2.7); la lista de Documentos de Filament ya es de solo lectura, sin ordenar.

## 2026-10-28 — Encontrados al portar Identidad (M2.3.3a)

### BUG-488: Reordenar sponsors en Filament no avisa a los clientes (RESUELTO POR REEMPLAZO 2026-11-04: Sponsors de Filament quedo de solo lectura (sin reordenar), M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Sponsors de Filament quedo de solo lectura (sin reordenar); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (el orden nuevo se ve al siguiente arranque o refresco)
- **Que pasa:** el arrastre de la tabla de `SponsorResource` (`reorderable`) hace un `UPDATE` directo sin eventos del modelo, por lo que `SponsorObserver` no corre y no se avisa `sponsors` al socket. Misma causa que BUG-484 (confirmado en Identidad con prueba contra MySQL); en Sponsors no se probo aparte.
- **En C#:** `POST /sponsors/reorder` avisa `sponsors`; `SponsorsTest`. En PHP queda abierto hasta que Filament se apague (M2.7).

### BUG-487: En Filament, puntos por visitar o puntos bonus de mas de 65535 dan error 500 (RESUELTO POR REEMPLAZO 2026-11-04: Sponsors de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Sponsors de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (solo staff, con un numero absurdo)
- **Que pasa:** `visit_points` de `sponsors` y `bonus_points` de `stand_trivias` son `smallint unsigned` y los campos de Filament solo piden `minValue(0)`, sin tope: MySQL rechaza la fila (`Out of range value`) y sale error de servidor.
- **Verificado:** si, 2026-10-29, con una prueba temporal contra MySQL (`CreateSponsor` con `visit_points` 70000 lanza `QueryException` 1264); no se dejo en el repo (regla 6).
- **En C#:** tope de 65535 con su mensaje (422); `SponsorsTest`.

### BUG-486: En Filament, logo, banner o sitio web de mas de 255 caracteres dan error 500 (RESUELTO POR REEMPLAZO 2026-11-04: Sponsors de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Sponsors de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (solo staff, con una URL muy larga)
- **Que pasa:** `SponsorResource` acepta hasta 500 caracteres en logo y banner (`ImageUploadField`) y en el sitio web, pero `logo_url`, `banner_url` y `website_url` de `sponsors` son `string` de 255: MySQL rechaza la fila (`Data too long`) y sale error de servidor. Misma familia que BUG-485.
- **Verificado:** si, 2026-10-29, con una prueba temporal contra MySQL (`CreateSponsor` con un logo de 300 caracteres lanza `QueryException` 1406); no se dejo en el repo (regla 6).
- **En C#:** el tope es el de la columna (255) con el mensaje de Laravel (422); `SponsorsTest`.

### BUG-485: En Filament, un destacado con imagen o destino de mas de 255 caracteres da error 500 (RESUELTO POR REEMPLAZO 2026-11-04: Destacados de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Destacados de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (solo staff, con una URL muy larga)
- **Que pasa:** `HighlightResource` acepta hasta 500 caracteres en la imagen (`ImageUploadField`) y en la URL de destino, pero las columnas `image_url` y `link_url` de `event_highlights` son `string` de 255: MySQL rechaza la fila (`Data too long`) y Filament muestra error de servidor. Los slides del login y las preguntas si tienen columnas de 500.
- **Verificado:** si, 2026-10-28, con una prueba temporal contra MySQL (`CreateHighlight` con una URL de 272 caracteres lanza `QueryException`); no se dejo en el repo (regla 6).
- **En C#:** el tope es el de la columna (255) con el mensaje de Laravel (422); `IdentidadTest`. En PHP queda abierto hasta que Filament se apague (M2.7).

### BUG-484: Reordenar slides del login, destacados o preguntas en Filament no corre sus efectos (RESUELTO POR REEMPLAZO 2026-11-04: Slides del login, Destacados y Preguntas de Filament quedaron de solo lectura (sin reordenar), M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Slides del login, Destacados y Preguntas de Filament quedaron de solo lectura (sin reordenar); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (el orden nuevo se ve a los 5 minutos o al siguiente arranque)
- **Que pasa:** el arrastre de la tabla (`reorderable`) hace un `UPDATE` directo sin eventos del modelo, como en BUG-477: reordenar preguntas no suelta `event:{id}:faqs`, reordenar slides no suelta `login-slides:event:{id}` y reordenar destacados no avisa `highlights` al socket. La app sigue mostrando el orden viejo mientras dure la cache.
- **Verificado:** si, 2026-10-28, con una prueba temporal contra MySQL (`reorderTable` en las tres listas deja la cache y no llama al socket); no se dejo en el repo (regla 6).
- **En C#:** `POST .../reorder` corre los mismos efectos que guardar (`EfectosDeLaIdentidad`); `IdentidadTest`. En PHP queda abierto hasta que Filament se apague (M2.7).

## 2026-10-27 (noche) — Encontrados al portar las sesiones (M2.3.2c1 y c2)

### BUG-483: Con el admin nuevo abierto, ese navegador no muestra los push de la webapp (RESUELTO 2026-11-03)
- **Severidad propuesta:** BAJA (solo le pasa a quien tiene el admin y la app en el mismo navegador)
- **Que pasa:** `public/sw.js` no muestra la notificacion si hay una ventana enfocada del mismo origen (asume que la persona esta mirando la app y la campana ya avisa). El admin nuevo vive en `/admin` del mismo origen que la webapp, asi que una pestaña del admin al frente tambien descarta el push. Se vio en la prueba manual de c2 (Kamilo, 2026-10-27): el servicio de Mozilla acepto el aviso (201) y Firefox no lo mostro con el admin enfocado.
- **Arreglo posible:** que el service worker solo cuente ventanas de la webapp (no las de `/admin`). No toca a los asistentes; queda para el pulido del admin (M2.8.5).
- **Visto ademas (2026-11-03):** tocar una notificacion tomaba la primera pestana del origen y la navegaba a la ruta del push: si era la del admin, la sacaba del admin en medio del trabajo. Y las navegaciones de `/admin` usaban el fallback offline de la webapp.
- **Resuelto 2026-11-03 (Kamilo, antes del hito 1):** `public/sw.js` ignora las pestanas de `/admin` (`esDelAdmin`, `ventanasDeLaWebapp`): no silencian un push, un click nunca las navega (enfoca una de la webapp o abre una nueva) y sus navegaciones no usan el fallback. Prueba: `tests/lib/serviceWorker.test.ts` (6, carga el SW real con pestanas falsas; con el SW viejo fallan 4). Prueba manual en Chrome real (banco de Web Push con FCM, una pestana a la vez porque Playwright le da el foco a todas): con el SW viejo y solo el admin al frente no se mostro nada; con el nuevo si, y con la webapp al frente no, en los dos.

### BUG-482: El ingreso del staff en C# solo verificaba claves bcrypt y PHP las guarda con argon2id (CORREGIDO 2026-10-27, antes de desplegar)
- **Severidad propuesta:** ALTA (con argon2id en el servidor, ningun staff entra al admin nuevo)
- **Que pasa:** `IngresoDelStaff.ContrasenaValida` solo usa BCrypt (`$2y$`). PHP hashea con `config/hashing.php` = `env('HASH_DRIVER', 'argon2id')`; el `.env` local no define `HASH_DRIVER` y las claves de `eventos_db` son `$argon2id$`. `superadmin@eventos.test` recibe "Estas credenciales no coinciden" en el admin nuevo con su clave buena (Kamilo, 2026-10-27, prueba manual de c2).
- **Por que no salio antes:** `phpunit.xml` pone `HASH_DRIVER=bcrypt` y ContratoSeeder siembra bcrypt: cruzadas y e2e del ingreso pasaban. `contratos/variables.md` asumio bcrypt.
- **Por confirmar:** el `HASH_DRIVER` del servidor (la memoria del proyecto dice argon2id en produccion).
- **Corregido:** `Comun/ClaveDeLaravel` verifica argon2id y argon2i con los parametros de cada hash (Konscious 1.3.1) y bcrypt como antes; `ClaveDeLaravelTest` con hashes hechos por PHP y la cruzada `ClavesDelStaffTest` (PHP le pone una clave argon2id a un staff y entra por C#), con control. La prueba encontro de paso que una clave vacia daba 500 (Konscious no la acepta): ahora no coincide.

### BUG-480: En C#, los conteos de sesiones de tracks, tipos y salones contaban las que estan en la papelera (CORREGIDO)
- **Severidad propuesta:** BAJA (un numero de mas en la tabla)
- **Que pasa:** `event_sessions` tiene borrado suave y Laravel cuenta sin las borradas (`withCount`); C# contaba todas (`EventSessions.Count`) en Tracks, Tipos de sesion y en "sesiones que quedan sin salon" al eliminar un salon. No se veia porque el seeder no tiene sesiones borradas.
- **Corregido:** `Count(s => s.DeletedAt == null)` en `TracksYTipos` y `Salones` (C#, M2.3.2c1). Ojo para lo que siga: C# no tiene filtro global de papelera; toda consulta de sesiones pide `DeletedAt == null` a mano.

### BUG-481: En el admin nuevo, la lista de sesiones perdia filtros o clics si se actuaba rapido (CORREGIDO antes de desplegar)
- **Severidad propuesta:** MEDIA (UX)
- **Que pasa:** la busqueda armaba la direccion con los filtros que todavia se veian, no con los ultimos pedidos (filtrar y escribir enseguida volvia al filtro viejo y no salia nada), y al cargar la lista disparaba una navegacion de mas que cancelaba un clic en una pestaña o en "Crear sesion". Lo encontro el e2e.
- **Corregido:** la lista parte de la ultima direccion pedida y la busqueda solo navega si cambio lo que se busca (web, `ListaDeSesiones`).

## 2026-10-27 — Encontrados al portar el asistente de evento nuevo (M2.3.1), la agenda (M2.3.2a) y los salones (M2.3.2b)

### BUG-479: En el admin nuevo, la columna slug de Tipos de sesion desalineaba su fila (CORREGIDO)
- **Severidad propuesta:** BAJA (visual)
- **Que pasa:** la celda usaba `adm-tabla-nota`, que es `display: block`; una celda de tabla en bloque se sale de la grilla y su borde no coincide con el de la fila. Se vio al revisar Salones (la columna Puertas tenia lo mismo antes de salir).
- **Corregido:** clase `adm-tenue` (solo color) para celdas; `CatalogoDeAgenda` y las tablas de Salones la usan (web, M2.3.2b).

### BUG-478: En Filament, una capacidad negativa de salon da error 500 (RESUELTO POR REEMPLAZO 2026-11-04: Salones de Filament quedo de solo lectura, M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Salones de Filament quedo de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (solo staff, al escribir mal)
- **Que pasa:** el campo Capacidad de `EventRoomResource` y `ListEventRooms` solo pide `numeric`; con -1 MySQL rechaza la fila (`SQLSTATE[22003] Out of range value for column capacity`, la columna es sin signo) y Filament muestra error de servidor.
- **Verificado:** si, 2026-10-27, con una prueba temporal contra MySQL (`callAction(create, capacity: -1)` lanza `QueryException`); no se dejo en el repo (regla 6).
- **En C#:** la capacidad es entera de 0 en adelante (422 con el texto de Laravel); `SalonesTest`. En PHP queda abierto hasta que Filament se apague (M2.7).

### BUG-477: Cambiar un tipo de sesion o reordenar tracks y tipos en Filament no refresca la agenda (RESUELTO POR REEMPLAZO 2026-11-04: Tracks y Tipos de sesion de Filament quedaron de solo lectura (sin editar ni reordenar), M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Tracks y Tipos de sesion de Filament quedaron de solo lectura (sin editar ni reordenar); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (la agenda muestra el nombre y color viejos del tipo hasta que vence su cache)
- **Que pasa:** `SessionType` no tiene observer (AppServiceProvider solo observa `SessionTrack` y `EventRoom`), asi que guardar o borrar un tipo no borra `event:{id}:agenda` ni avisa. Y el "Ordenar" de las tablas de Filament guarda con un UPDATE directo (`CanReorderRecords::reorderTable`), que no dispara observers: reordenar tracks o tipos tampoco refresca.
- **Verificado:** leyendo el codigo (AppServiceProvider lineas 176-177 y `vendor/filament/tables/src/Concerns/CanReorderRecords.php`); sin prueba que falle en PHP (regla 6: PHP no se toca).
- **En C#:** `EfectosDeLaAgenda` corre al guardar, borrar y reordenar tracks y tipos (M2.3.2a, `TracksYTiposTest`).


### BUG-476: En el asistente de Filament, un nombre sin letras latinas deja el evento con slug vacio (RESUELTO POR REEMPLAZO 2026-11-04: el asistente de evento nuevo de Filament se cerro (crear eventos es del admin nuevo; el Escritorio lleva alla), M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el asistente de evento nuevo de Filament se cerro (crear eventos es del admin nuevo; el Escritorio lleva alla); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (nombres en japones, chino, arabe; ningun cliente hoy)
- **Que pasa:** `Str::slug('日本')` da `""` (con idioma `en` no translitera), y `CreateEvent` guarda el evento con slug vacio; el segundo queda `-2`. La landing `/e/{slug}` no tiene a donde ir.
- **Verificado:** si, `Str::slug` corrido en PHP el 2026-10-27 (caso en `SlugDeLaravelTest` de C#).
- **En C#:** un slug vacio pasa a `evento` (`EventoNuevo.SlugLibreAsync`), diferencia anotada en M2.3.1. En PHP queda abierto hasta que Filament se apague (M2.7).

### BUG-475: En el asistente de Filament, un nombre largo da error 500 al crear el evento (RESUELTO POR REEMPLAZO 2026-11-04: el asistente de evento nuevo de Filament se cerro (crear eventos es del admin nuevo; el Escritorio lleva alla), M2.7.1. Antes: ABIERTO en PHP; C# no lo tiene)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el asistente de evento nuevo de Filament se cerro (crear eventos es del admin nuevo; el Escritorio lleva alla); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA (hace falta un nombre de mas de ~100 caracteres)
- **Que pasa:** el nombre acepta 255 caracteres, pero el slug sale del nombre sin cortar y la columna `events.slug` es de 100. MySQL en modo estricto lo rechaza ("Data too long for column 'slug'") y el asistente se cae.
- **Verificado:** si, MySQL 8.4 de Laragon con el `sql_mode` de Laravel rechaza un slug de 101 caracteres (2026-10-27).
- **En C#:** la base del slug se corta para que el slug y su sufijo `-N` quepan en 100 (`EventoNuevoTest`). En PHP queda abierto hasta M2.7.

## 2026-10-25 — Encontrados al armar el bloque 2.1 (admin nuevo)

### BUG-474: En el admin nuevo, un evento ajeno mostraba la pagina de "no existe" con estado 200 (RESUELTO 2026-10-26, antes de desplegar)
- **Severidad propuesta:** BAJA (el contenido era correcto; el estado no)
- **Que pasa:** el layout del panel envolvia todo en `<Suspense>` (por `useSearchParams`); la respuesta empezaba a salir antes de que el layout del evento llamara `notFound()`, y el 404 quedaba en 200.
- **Verificado a mano:** si, prueba de punta a punta "un evento que la persona no opera no existe: 404".
- **Resuelto:** sin Suspense en el panel; la ruta de vuelta de la sesion vencida se arma al hacer clic desde `window.location`. Web `43d7635`.

### BUG-473: La activacion del 2FA declaraba dos formas para el mismo 200 y el OpenAPI perdia una (RESUELTO 2026-10-26, antes de desplegar)
- **Severidad propuesta:** MEDIA (los tipos de Next no traian la forma real de la respuesta)
- **Que pasa:** `POST /api/admin/v1/auth/two-factor/setup` respondia `ActivacionRespuesta` o `IngresoRespuesta` segun el caso; el OpenAPI de C# solo guardaba la ultima declarada.
- **Verificado a mano:** si, al usar los tipos generados en el login de Next (M2.2.7).
- **Resuelto:** una sola forma, `ActivacionDatos(status, secret, otpauth_uri)`, con secreto y enlace vacios si el 2FA ya estaba activo. C# `92299b9`; `IngresoDelStaffTest` afirma el status.

### BUG-472: El reloj congelado del modo contratos dejaba a PHP sin codigo TOTP valido en las pruebas cruzadas (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** el C# en modo contratos usa el reloj de ContratoSeeder (6 de diciembre de 2026). Al activar el 2FA marca
  como usado un intervalo del futuro, y PHP (Google2FA mira la hora real, no el reloj congelado de Carbon) ya no acepta
  ningun codigo de hoy. Ademas C# rechazaba el codigo que PHP calculaba con la hora real.
- **Verificado a mano:** si, primera corrida de `tests/Cruzadas` (422 "Ese codigo no coincide").
- **Resuelto:** `Contratos:RelojReal=true` para el C# de las pruebas cruzadas (`scripts/cruzadas-contra-csharp.sh`); los
  contratos siguen con el reloj congelado. C# `8eb07e0`.

### BUG-471: Las pruebas de C# que escriben en la base sembrada rompian a las que la cuentan (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** BAJA (solo pruebas; falla intermitente)
- **Que pasa:** `ModeloTest` y `ReportesDbTest` cuentan las 13 personas de ContratoSeeder; `IngresoDelStaffTest` y
  `AccesoDelStaffTest` crean personas (y la de acceso mueve el evento 2) en paralelo. Segun el orden salian 17 o 18.
- **Verificado a mano:** si, en la suite completa con MySQL (aisladas pasaban).
- **Resuelto:** coleccion de xUnit `EscribeEnLaBaseSembrada` sin paralelo para las clases que escriben. Tres corridas
  seguidas en verde. C# `bf71075`.

### BUG-470: En C#, una ruta sin grupo salia en todos los documentos OpenAPI (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** BAJA (documentacion generada; no llego a ningun lado)
- **Que pasa:** al sumar el documento `admin`, `Microsoft.AspNetCore.OpenApi` incluye por defecto en cada documento las
  rutas sin `GroupName`: `/api/v1/auth/me`, `/health` y `/version` salian tambien en el OpenAPI del admin.
- **Verificado a mano:** si, lo atrapo `ApiDelAdminTest.Cada_documento_lleva_solo_sus_rutas` antes del commit.
- **Resuelto:** `ShouldInclude` explicito en los dos documentos (`OpenApiDeLaApi.cs`). C# `304b993` (M2.1.4).

### BUG-469: El asistente no tenia por donde llegar a una pagina personalizada (CONFIRMADO 2026-10-30; webapp RESUELTO, Expo con la siguiente publicacion)
- **Severidad:** MEDIA (el cliente las usa para cargar su contenido en un iframe, segun Kamilo)
- **Que pasaba:** la app de Expo registra `app/(app)/pages/[id].tsx` y tiene `hooks/usePages.ts`, pero ninguna pantalla enlaza a
  `/pages/`; la webapp no llamaba `GET /api/v1/events/{eventId}/pages`; `ModuleCatalog` no tiene un modulo de paginas y el backend
  no genera ningun deeplink hacia ellas (`app/` entero sin `pages/` ni `'page'`).
- **Verificado:** si, 2026-10-30, leyendo `eventos-app` (app, components, hooks, lib, stores), `eventos-web/src` y `eventos-backend/app`:
  la pantalla de Expo y su hook existen y nadie navega a ellos. No se corrio la app en un telefono: la ausencia de cualquier enlace
  en el codigo es la prueba.
- **Arreglo en la webapp (M2.3.3c2):** el rail suma una entrada que se adapta (decision de Kamilo): ninguna pagina visible para esa
  persona = sin entrada; una sola = su titulo y abre directo (`/paginas/{id}`); varias = "Paginas" con la lista (`/paginas`). El
  backend ya filtra por rol (`CustomPageController`: `enabled` y "Quien la ve"), asi que el boton solo existe para quien puede
  verla y abrir una por id que no le toca da 404. No es un modulo del panel (no se toca PHP): sale del layout con `fetchPaginas`.
  El admin nuevo avisa `pages` al guardar y el boton se actualiza al instante (`lib/marco.ts`, `useGlobalSocket`).
- **Pendiente en Expo (siguiente publicacion, D.5):** la misma regla: una entrada que se adapta (ninguna / una con su titulo / varias
  con lista) usando `usePages` y la pantalla `pages/[id]` que ya existen, visible solo si `GET /events/{id}/pages` devuelve algo para
  esa persona. En `PENDIENTES.md` (Tiendas y build).
- **Archivos:** `eventos-web/src/lib/paginas.ts`, `src/components/shell/paginasEnElRail.ts`, `src/components/app/paginas/`,
  `src/app/[locale]/(app)/paginas/`; Expo: `eventos-app/app/(app)/pages/[id].tsx`, `hooks/usePages.ts`.

## 2026-10-25 — Encontrados al construir la fase 1 en C# (bloques 1.3 a 1.5)

### BUG-468: El `api.json` de PHP describe `/health` como texto (ABIERTO)
- **Severidad propuesta:** BAJA (documentacion generada; la respuesta real esta bien y la fija el snapshot)
- **Que pasa:** Scramble infiere `{"type": "string"}` para la respuesta 200 de `GET /api/v1/health`; la real es
  `{status, checks: {database, redis, queue}, timestamp}` (snapshot `PublicoTest/GET__api_v1_health`). Tampoco documenta el 503.
- **Verificado a mano:** si, al armar M1.5.7 (`OpenApiContraPhpTest` lo tiene como excepcion con motivo).
- **Archivos:** `app/Http/Controllers/Api/V1/HealthController.php`, `docs/api.json`.
- **Cuando se arregla:** cuando se toque `HealthController` (un tipo de retorno o anotacion para Scramble) o al apagar PHP
  (fase 5); hasta entonces la excepcion queda en la prueba.

### BUG-467: C# escuchaba en todas las interfaces con la red de la maquina (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** ALTA (seguridad; no llego a ningun servidor)
- **Que pasa:** `docker-compose.yml` usaba `ASPNETCORE_HTTP_PORTS: 8080` con `network_mode: host`: C# quedaba abierto en
  0.0.0.0:8080 y se podia llegar sin pasar por Nginx (sin el reparto por ruta ni la IP real de Cloudflare).
- **Resuelto:** `ASPNETCORE_URLS=http://127.0.0.1:8080`, como PHP-FPM detras de su socket. C# `90d30bd` (M1.5.1).

### BUG-466: Con `TRUSTED_PROXIES` vacio, C# confiaba en cualquier proxy (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** ALTA (seguridad; no llego a ningun servidor)
- **Que pasa:** en ASP.NET, `ForwardedHeadersOptions` con las listas de proxies y redes vacias confia en todos: cualquier
  cliente podia inventar su IP con `X-Forwarded-For` y saltarse los limites por red. PHP con la lista vacia no confia en nadie.
- **Como se encontro:** un control de M1.4.3 (romper la lista de rangos) dejo pasar un `X-Forwarded-For` de afuera.
- **Resuelto:** lista vacia = no se leen esos encabezados, con su prueba (`Sin_lista_no_se_confia_en_ningun_proxy`) y
  control. C# `54178fa`.

### BUG-465: Las rutas GET de C# respondian 405 a HEAD; en Laravel responden (RESUELTO 2026-10-25, antes de desplegar)
- **Severidad propuesta:** MEDIA (monitores de salud y algunos clientes usan HEAD)
- **Que pasa:** `MapGet` de ASP.NET no atiende HEAD; `Route::get` de Laravel registra GET y HEAD.
- **Como se encontro:** la prueba con Nginx real de M1.5.1 (`scripts/probar-proxy-local.sh`).
- **Resuelto:** `HeadComoLaravel` (cada GET suma HEAD, sin cuerpo) y su prueba. C# `90d30bd`.

### BUG-464: PHP elegia "el registro mas nuevo" solo por fecha: con empate, cualquiera (RESUELTO 2026-10-25)
- **Severidad propuesta:** MEDIA (con dos registros de la persona creados el mismo segundo, el ban o la aprobacion se
  podian revisar sobre el evento equivocado)
- **Que pasa:** `SocketAuthCache::asistenteDe`, `EventoDeLaPeticion::asistente` y `Attendee::activeBan` ordenaban solo con
  `latest()` (`created_at`); MySQL elige cualquiera entre empates (regla 9).
- **Como se encontro:** al portar `/auth/me` y `check.ban` a C# (M1.3.4), que necesitan el mismo orden en los dos lados.
- **Resuelto:** `->latest()->latest('id')` en los tres; C# ordena igual. Backend `28f9daa`; suite PHP 1.257 en verde.

## 2026-10-25 — Encontrados al arrancar la fase 1 (M1.1.4 y parche de PHP)

### BUG-463: Pruebas de PHP con datos que MySQL rechaza (RESUELTO 2026-10-25)
- **Severidad propuesta:** BAJA (solo pruebas; el codigo de la app estaba bien)
- **Que pasa:** Al correr la suite en MySQL (M1.2.6): `session_type 'talk'` en SessionThumbnailTest; `banned_by` con id de asistente (es de usuario) en 3 pruebas; `assigned_by` con id de usuario (es de asistente) en StandsYCheckinTest; un canje pendiente creado sin subir `redeemed_count`, que al vencer bajaba a negativo (en MySQL la columna es sin signo y explota). El flujo real sube el contador al canjear y Filament no lo deja editar: no pasa en produccion.
- **Resuelto 2026-10-25:** pruebas con datos validos. Backend `f134c56`.

### BUG-462: El codigo PHP revisaba roles de asistente que no existen (`organizer`, `moderator`) (RESUELTO 2026-10-25)
- **Severidad propuesta:** MEDIA (codigo muerto que aparentaba permisos)
- **Que pasa:** `attendees.role` (enum de MySQL) solo admite attendee, vendedor y los admin*. QuestionController, RatingController, SessionQuestionResource, AdminDelEvento::EN_VIVO, EnlaceDeOperador::OPERADORES y TokenDeOperador aceptaban `organizer` y `moderator`: nunca se cumplia, solo `admin` entraba. `moderator` existe pero como rol de staff (spatie), otro sistema. El autor de una pregunta anonima se mostraba "si es admin" con roles inexistentes: en produccion siempre quedaba oculto.
- **Fuente:** suite en MySQL (M1.2.6): las pruebas creaban asistentes `organizer` que SQLite aceptaba.
- **Resuelto 2026-10-25:** fuera esos valores, sin cambio de comportamiento; 3 pruebas pasan a `admin`. El rol Organizador para el cliente (solo lectura) se hace en el admin nuevo, M2.2.6 (decisiones.md). Backend `d91ed89`.

### BUG-461: Listas sin orden fijo que MySQL devuelve distinto (RESUELTO 2026-10-25)
- **Severidad propuesta:** MEDIA
- **Que pasa:** Rankings con empate y conteos agrupados sin `ORDER BY`: en MySQL salen en otro orden que en SQLite. Rutas: `data-center/{id}/stats` (sesiones top, distribucion de calificaciones, publicadores top), `sessions/{id}/stats` (`qna.by_status`), `sessions/{id}/export` (preguntas a la misma hora).
- **Fuente:** primera corrida de los contratos contra MySQL.
- **Resuelto 2026-10-25:** orden explicito en todo el panel de `ExportService::stats` (16 consultas: rankings con desempate por id ascendente, conteos por su clave), `SessionStatsService` (`by_status` por estado, linea de tiempo por hora e id) y `PointsService::leaderboard` (empate por asistente). Cambia un snapshot: en publicadores top con empate sale primero el id menor (Bruno antes que Fabio). Decision en `decisiones.md`.

### BUG-460: MySQL reordena las llaves de las columnas JSON y los snapshots comparaban ese orden (RESUELTO 2026-10-25)
- **Severidad propuesta:** BAJA (solo pruebas)
- **Que pasa:** Trivia y jackpot devuelven objetos guardados en columnas JSON; MySQL los guarda con las llaves reordenadas (`correct` antes de `options`).
- **Resuelto 2026-10-25:** `normalizar()` ordena las llaves de los objetos; las listas se comparan estrictas. Snapshots regenerados en commit aparte (backend `21ecc17`). Mismo caso en la columna `meta` de los eventos de seguridad (4 pruebas a `toEqual`, `955cd6f`) con `scripts/comparar-snapshots.py`: 191 cambiados, 191 solo en el orden de llaves, 0 con otro cambio; control con un valor alterado: rojo.

### BUG-459: En produccion `total_points` del leaderboard sale como texto ("75") (RESUELTO 2026-10-25)
- **Severidad propuesta:** MEDIA
- **Que pasa:** `PointsService::leaderboard` devuelve `SUM()` crudo; MySQL lo entrega como texto. La webapp lo declara numero y llama `toLocaleString("es-CO")`: con texto no pone separador de miles (3250 en vez de 3.250). La app (Expo) lo muestra igual; kiosko no lo usa; el Pulse usa otra ruta que ya convertia. Se revisaron los demas `SUM`/`AVG`/`->sum()` del backend: todos convierten o solo comparan.
- **Resuelto 2026-10-25:** `(int)` en `leaderboard()`. Prueba roja: contrato de `leaderboard` y `leaderboard/shared` contra MySQL; control: 302 en verde en MySQL y SQLite.

### BUG-458: El seeder de contratos tenia datos que MySQL rechaza, y los contratos solo corrian en SQLite (RESUELTO 2026-10-25)
- **Severidad propuesta:** ALTA (los snapshots fijaban respuestas imposibles en produccion)
- **Que pasa:** `session_type = 'talk'` (el enum de MySQL no lo tiene) y un `auth_token` de totem de 66 caracteres (la columna admite 64). SQLite no valida enums ni largos.
- **Fuente:** primera siembra de `ContratoSeeder` en MySQL para el modo contratos de C# (M1.1.5).
- **Resuelto 2026-10-25:** seeder con `panel` y token de 64; los contratos corren contra MySQL en una base `*_pruebas` (la proteccion de BUG-344 sigue: otra base MySQL se rechaza, control con `eventos_db`); en MySQL se vacian solo las tablas usadas (`tests/TruncaSoloLoUsado.php`, ~1 s por prueba en el MSI) y la siembra va en una transaccion. Cambia un snapshot (`pulse/rooms`: `talk` a `panel`).

### BUG-457: PHP2Shell (CVE-2026-109618 y CVE-2026-109619) en el servidor real sin parchar (ABIERTO, servidor en pausa)
- **Severidad propuesta:** CRITICA
- **Que pasa:** Ejecucion de codigo sin sesion en PHP (CVSS 9,2, publicada 2026-10-21). Corregida en 8.3.36, 8.4.27, 8.5.12. `docs/infra/deploy.sh` instala `php8.3-*` por apt y el worker usa `php:8.3-cli-alpine`.
- **Fuente:** aviso de Kamilo 2026-10-25; php.net ChangeLog 8.4.27.
- **Hecho 2026-10-25:** MSI 8.4.26 a 8.4.27 (apt); Windows Laragon/Apache 8.3.26 a 8.3.36 (zip oficial verificado con sha256, `php_redis` copiada de 8.3.26, la 8.3.26 queda para volver); PHP de la terminal 8.4.12 a 8.4.27. Contratos 302 y suite 1257 en verde.
- **Falta:** al prender el servidor real, antes de todo: `apt upgrade` (php8.3 a 8.3.36), `systemctl reload php8.3-fpm` y reconstruir la imagen del worker.

### BUG-456: Los contratos solo pasaban con el `.env` de Kamilo; en una copia limpia fallaban los 302 (RESUELTO 2026-10-25)
- **Severidad propuesta:** ALTA (bloqueaba M1.1.4)
- **Que pasa:** Los snapshots salen de valores del `.env` local que `.env.example` trae distinto: `APP_TIMEZONE` (UTC contra Bogota), `APP_LOCALE` (en contra es), `REDIS_CLIENT` (phpredis, que el MSI no tiene) y `VAPID_PUBLIC_KEY` (vacia).
- **Fuente:** primera corrida de `tests/Contratos` en el MSI con un clon limpio.
- **Resuelto 2026-10-25 (M1.1.4):** `phpunit.xml` fija los cuatro (la llave VAPID es la publica, igual a la del snapshot; ningun snapshot cambia). Prueba roja: clon limpio 302 fallidos; control: el mismo clon con `.env.example` de fabrica, 302 en verde en los dos ordenes; suite completa 1257 en verde. Backend `b27279f`.

## 2026-10-23 — Encontrados al arreglar M0.8.6

### BUG-455: La webapp usa un evento fijo (`DEFAULT_SLUG`) en vez del evento de la persona, como hace Expo (RESUELTO 2026-10-24)
- **Severidad propuesta:** MEDIA
- **Que pasa:** Expo toma el evento del asistente de la sesion (`user.eventId`, `eventos-app/app/(app)/_layout.tsx:20`) y si no hay asistente no pide nada. La webapp siempre pide `DEFAULT_SLUG` (`eventos-web/src/app/[locale]/(app)/layout.tsx:51`) y sus gates solo miran ban y aprobacion (`src/lib/auth.ts:144`). Alguien con sesion de otro evento entra igual: antes veia el contenido (BUG-426); desde M0.8.6 le llega 403 `NOT_IN_EVENT` y ve secciones vacias o el mensaje generico de error (`src/lib/apiErrors.ts:87`).
- **Fuente:** pregunta de Kamilo al revisar M0.8.6 ("en Expo estaba contemplado"), verificado leyendo los dos layouts.
- **Arreglo propuesto:** la webapp toma el evento de la persona como Expo; si no tiene asistente en ningun evento, la misma salida que baneado o pendiente (pantalla con lab antes de codear).
- **Archivos:** `eventos-web/src/app/[locale]/(app)/layout.tsx`, `eventos-web/src/lib/auth.ts`, `eventos-web/src/lib/publicEvent.ts`
- **Resuelto 2026-10-24 (M0.6.1):** La webapp toma el evento de la persona (`event_slug` de /auth/me, `fetchMyEvent`) en toda el area autenticada y en push/showcase; sesion sin asistente en ningun evento activo va a `/sin-inscripcion` (lab M0.6.1 opcion A: Noir con borde, Lux con sombra sin borde). Prueba `tests/lib/miEvento.test.ts` (3, con control) y QA con Playwright en Noir y Lux (redireccion y control con asistente). Webapp `cee7ec6`, `b02d206`.

### BUG-454: Sin sesion, las descargas del admin (`/admin/...`) daban 500 en vez de mandar al login (RESUELTO 2026-10-23)
- **Severidad propuesta:** BAJA
- **Que pasa:** El middleware `auth` buscaba la ruta `login`, que no existe (el login es el de Filament): `Route [login] not defined`.
- **Fuente:** al probar la descarga firmada de exports (BUG-408, M0.8.6).
- **Resuelto 2026-10-23 (M0.8.6):** `redirectGuestsTo` al login del panel (la API sigue en 401). Prueba `ExportesPrivadosTest.php`. Backend `9980228`.

### BUG-453: El export de asistencia por sala apuntaba a una ruta `export.download` que no existe (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA
- **Que pasa:** `ExportRoomAttendanceJob` armaba el aviso con `route('export.download')`: el aviso fallaba y nadie recibia el archivo.
- **Fuente:** al mover los exports al disco privado (BUG-408, M0.8.6).
- **Resuelto 2026-10-23 (M0.8.6):** usa la descarga firmada de `App\Support\Exportes`. Backend `9980228`.

## 2026-10-23 — Auditoria de seguridad M0.8.1 (57 nuevos, BUG-396 a BUG-452)

> Auditoria estandar de eventos-backend (`a23884a`) y eventos-socket (`c090f80`), solo lectura de codigo, 54 agentes.
> 65 pistas, todas `needs_validation`: el camino esta en el codigo y lo revisaron dos agentes independientes, pero sin
> sandbox no hubo prueba que lo muestre. Por eso van como **por verificar con prueba**; la prueba que falle se escribe
> al arreglar. 8 pistas ya tenian numero (BUG-373, 374, 376, 385, 386, 387, 389, 391: se les agrego la nota).
> Informe: `~/security-audit-skill/eventos-backend/run-1/REPORT.md` y `NEEDS-VALIDATION.md` (fuera del repo, no se sube).
> Prioridad sugerida -> tarea: A (cruce entre eventos, toma de cuenta o de rol, codigo en el origen del admin) -> M0.8.6;
> B (datos personales o controles dentro del evento) -> M0.8.7; C (puntos, conteos, endurecimiento) -> M0.8.8.
> Nuevos: A 20, B 21, C 16.
> **Validacion 2026-10-23: las 65 CONFIRMADAS con prueba, 0 descartadas** (eventos-backend `tests/Auditoria`, rama
> `auditoria/validacion`; el socket con `tests/Auditoria/navegador/socket-auditoria.cjs`). BUG-452 (bloquear no corta
> contactos e historias): Kamilo decidio que bloquear corta todo, como si nunca hubieran sido contactos (`decisiones.md`).

### BUG-452: Bloquear a un contacto aceptado no le quita el acceso: sigue en Mis contactos y sigue viendo las historias de quien lo bloqueo (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Cuando el asistente B bloquea al asistente A, con quien ya tenia un contacto aceptado, block() crea el ContactBlock pero solo borra las ContactRequest pendientes. La solicitud aceptada sigue existiendo. GET /me/contacts (myContacts) y GET /events/{eventId}/stories (AttendeeStoryController::index) dan acceso con solo esa solicitud aceptada y no consultan ContactBlock.
- **Fuente:** auditoria de seguridad M0.8.1, pista #65 (`eventos-backend/NetworkingController.block:accepted-contact-survives-block`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/networking.php`, `backend: app/Http/Controllers/Api/V1/NetworkingController.php`, `backend: app/Http/Controllers/Api/V1/AttendeeStoryController.php`, `backend: app/Models/ContactBlock.php`, `backend: routes/api/events.php`
- **Decision Kamilo 2026-10-23:** bloquear corta todo en las dos direcciones, como si nunca hubieran sido contactos: nada en mis contactos, historias, directorio, sugerencias ni perfil, y sin solicitudes nuevas. El arreglo: `block()` borra tambien la solicitud aceptada (o `myContacts` e historias filtran `ContactBlock`), y `respondRequest` revisa el bloqueo antes de aceptar.
- **Resuelto 2026-10-23 (M0.8.7):** Bloquear borra la solicitud entre los dos en cualquier estado (tambien la aceptada): sale de contactos e historias en las dos direcciones. Prueba `tests/Feature/Security/BloqueoYBanTest.php`. Backend `1e044de`.

### BUG-451: checkin:update reparte a todo asistente conectado el nombre, rol, id y stand de cada persona que hace check-in, y session:audience reparte hasta 20 espectadores por sesion (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** CheckinService::broadcastCheckin manda en cada check-in de puerta el asistente con id, nombre, rol y stand (CheckinService.php:220-225) y el socket lo emite como checkin:update a event:{id} (index.ts:55), sala comentada como 'kiosk + admin' (54) pero a la que entra cualquier asistente con solo coincidir el evento del token (index.ts:675-683).
- **Fuente:** auditoria de seguridad M0.8.1, pista #64 (`eventos-socket:fanout:attendee-identity-to-shared-rooms`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/index.ts`, `backend: app/Services/CheckinService.php`, `socket: src/chat.ts`, `backend: app/Http/Controllers/Api/V1/NetworkingController.php`, `backend: app/Filament/Resources/AttendeeAdminResource.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** checkin:update a la sala solo con conteos (attendee vacio para apps instaladas); Pulse y la propia persona reciben el detalle; session:audience con nombres solo al staff. Socket `2f99985`, arnes del socket (rojo con el viejo).

### BUG-450: La asistencia virtual que decide el certificado y el nivel sale de la sala del socket sin atarse al horario, al estado ni a una sesion a la vez: unirse a muchas sesiones infla sesiones y horas (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El recap y su tarjeta 'Certificado de asistencia' salen de session_attendances con source 'app', que FlushSessionAttendanceJob arma desde los hashes Redis session:{id}:joined|left que escribe el socket. join:session (eventos-socket/src/chat.ts:252) para un rol no admin solo pide a Laravel que la sesion sea del evento del token (InternalChatController.php:162-164): no mira cancelled_at, horario ni otras sesiones abiertas, y escribe la entrada con la hora actual (chat.ts:299).
- **Fuente:** auditoria de seguridad M0.8.1, pista #63 (`eventos-backend:recap-attendance:socket-presence-duration-unbounded`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/chat.ts`, `backend: app/Http/Controllers/Web/InternalChatController.php`, `socket: src/index.ts`, `backend: app/Jobs/FlushSessionAttendanceJob.php`, `backend: app/Services/RecapService.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** La presencia cuenta en una sesion a la vez (`presencia:{asistente}` en Redis cierra la anterior, socket `57f3e1e`); FlushSessionAttendanceJob recorta al horario efectivo y no cuenta sesiones canceladas ni tiempo fuera de horario. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php` y arnes del socket. Backend `7f20329`.

### BUG-449: Las preguntas de Q&A pendientes de moderacion (texto y autor) se reparten a toda la sala de la sesion (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** QuestionController::store crea la pregunta con status 'pending' (91) y la difunde como question:submitted (100) con id, texto, estado, votos y nombre del autor; el autor solo va nulo si la pregunta es anonima (222).
- **Fuente:** auditoria de seguridad M0.8.1, pista #62 (`eventos-backend:qna:pending-question-broadcast-to-session-room`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/QuestionController.php`, `socket: src/index.ts`, `socket: src/chat.ts`, `backend: public/mission-control/app.js`, `backend: public/chat-monitor.html`
- **Resuelto 2026-10-23 (M0.8.7):** Pregunta sin moderar con audiencia staff; el socket solo la manda a admins y moderadores (socket `2f99985`). Prueba `DatosExpuestosTest.php` y arnes `socket-auditoria.cjs`. Backend `0df110a`.

### BUG-448: Borrar un mensaje del chat por la API (DELETE /admin/chat/messages/{id}) no lo saca del historial que el socket reenvia a cada persona que entra (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El chat tiene dos copias: MySQL (fuente de GET /sessions/{id}/chat/messages, que excluye borrados en ChatController.php:35) y la lista Redis chat:history:session:{id} con los ultimos 20 mensajes y sin vencimiento (chat.ts:145-149), que join:session reenvia a cada socket que entra (280-282) y que eventos-web muestra (useChat.ts:340). El borrado por socket (chat:delete) emite chat:deleted (457) y quita la entrada de Redis (468).
- **Fuente:** auditoria de seguridad M0.8.1, pista #61 (`eventos-backend:chat:rest-delete-keeps-socket-history-copy`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/chat.ts`, `backend: app/Http/Controllers/Api/V1/ChatController.php`, `backend: routes/api/chat.php`, `eventos-web/src/hooks/streaming/useChat.ts`, `backend: tests/Feature/Chat/ChatTest.php`
- **Resuelto 2026-10-24 (M0.8.8):** Al borrar por la API, Laravel llama a `/internal/chat/delete-message` del socket, que lo saca del historial y avisa chat:deleted (socket `ead3c31`). Prueba `tests/Feature/Security/DatosYContenidoTest.php` y arnes `socket-auditoria.cjs`. Backend `6c4abd8`.

### BUG-447: /internal/session-config acepta un secreto vacio si INTERNAL_SECRET no esta definido (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. Los otros 15 endpoints internos del socket rechazan la peticion si config.internalSecret esta vacio, y leen el secreto de la cabecera X-Internal-Secret antes de leer el cuerpo. /internal/session-config lo toma del cuerpo JSON, despues de leer el cuerpo completo, y compara `secret !== config.internalSecret` sin esa guardia.
- **Fuente:** auditoria de seguridad M0.8.1, pista #60 (`eventos-socket:internal:session-config-body-secret-fail-open`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/index.ts`, `socket: src/config.ts`, `socket: .env.example`, `backend: app/Console/Commands/SecurityCheckCommand.php`, `backend: app/Http/Controllers/Api/V1/Admin/SessionConfigController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** /internal/session-config ya no acepta secreto vacio (socket `eab5820`). Arnes del socket con control.

### BUG-446: Un evento de socket sin payload tumba el proceso del servidor (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. Los manejadores desestructuran el payload en la firma y no validan su forma. En Socket.IO 4.8.3, Socket.dispatch llama a los oyentes dentro de process.nextTick y sin try/catch, a traves de EventEmitter de node:events. Correccion: no es @socket.io/component-emitter, que solo usa socket.io-parser. Una excepcion sincronica en un oyente se vuelve uncaughtException, y src no registra ningun process.on.
- **Fuente:** auditoria de seguridad M0.8.1, pista #59 (`eventos-socket:events:unvalidated-payload-crashes-worker`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/index.ts`, `socket: node_modules/socket.io/dist/socket.js`, `socket: node_modules/socket.io/dist/typed-events.js`, `socket: ecosystem.config.js`, `socket: src/chat.ts` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `socket.use` descarta eventos sin payload. Socket `1f148dd`, arnes del socket.

### BUG-445: Un mensaje de un remitente sin asistente (Pulse o cuenta sin evento activo) hace fallar el guardado en lote de los mensajes de otros (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. chat:send no exige attendeeId > 0. Lo pueden enviar un visor de Event Pulse (token ep_ de un panel que la API declara de solo lectura, con attendeeId 0, que puede unirse a las sesiones de su evento) o una cuenta sin asistente activo. persistMessage encola el mensaje con attendee_id 0 en el lote del proceso, que junta los mensajes de todas las sesiones de ese proceso en la ventana de 200 ms.
- **Fuente:** auditoria de seguridad M0.8.1, pista #58 (`eventos-socket:chat:attendee-zero-sender-poisons-persist-batch`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/chat.ts`, `backend: app/Http/Controllers/Web/InternalChatController.php`, `backend: database/migrations/2026_03_28_200015_create_chat_and_polls_tables.php`, `socket: src/auth.ts`, `backend: routes/api.php`
- **Resuelto 2026-10-24 (M0.8.8):** El socket no deja escribir sin asistente (CHAT_NOT_ATTENDEE, socket `431ff50`); Laravel salta del lote los remitentes que no son del evento de la sesion y el guardado individual responde 422. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php`. Backend `a8b6172`.

### BUG-444: Las acciones de moderacion y proyeccion del socket no se atan al evento de la sesion (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. Un asistente con rol admin* de un evento A (admin, admin_content, admin_notifs o admin_analytics) puede unirse desde el socket a sesiones de cualquier evento B, porque join:session no valida la sesion para los roles admin*. Una vez en la sala de B puede borrar mensajes (se emite chat:deleted y se borra en la base de B; si el mensaje no esta en el historial de Redis, borrarMensaje borra el ultimo de la sala), anclar y desanclar.
- **Fuente:** auditoria de seguridad M0.8.1, pista #57 (`eventos-socket:chat:admin-actions-not-bound-to-session-event`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/chat.ts`, `backend: app/Http/Controllers/Web/InternalChatController.php`, `backend: app/Http/Controllers/Api/V1/ChatController.php`, `backend: app/Services/GameService.php`, `backend: app/Http/Controllers/Api/V1/Admin/GameController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** join:session valida el evento tambien para admins y la proyeccion pide estar en la sesion. Socket `1f148dd`, arnes del socket.

### BUG-443: Los tokens revocados en bloque siguen abriendo el socket hasta 24 horas (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo; este candidato incluye el duplicado fusionado eventos-backend:auth:password-reset-bulk-token-delete-skips-socket-revocation. El socket acepta un token si encuentra su ficha socketauth:t:{hash} en Redis. No consulta personal_access_tokens ni expires_at, y le renueva el TTL de 15 minutos en cada lectura, con un tope de 24 h desde iat. La limpieza depende solo del evento de modelo PersonalAccessToken::deleted (AppServiceProvider.php:90-94).
- **Fuente:** auditoria de seguridad M0.8.1, pista #55 (`eventos-socket:auth:shared-ficha-survives-mass-token-revocation`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Providers/AppServiceProvider.php`, `socket: src/index.ts`, `socket: src/auth.ts`, `backend: vendor/laravel/framework/src/Illuminate/Database/Eloquent/Builder.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** `App\Models\PersonalAccessToken`: el borrado en bloque limpia primero las fichas. Prueba `CuentasYTokensTest.php`. Backend `5636d38`.

### BUG-442: El token de solo lectura del display, y el acotado de Mission Control, dan poderes de admin en el socket (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. En Laravel, TokenDeOperador limita el token del display de sala a GET auth/me y GET admin/polls/{poll}/results (BUG-370), y el de Mission Control a sus rutas, su evento y su sesion. El socket no conoce esos permisos. SocketAuthCache::put guarda la ficha del dueño sin abilities, y auth.ts arma la identidad con el asistente activo mas reciente del dueño.
- **Fuente:** auditoria de seguridad M0.8.1, pista #54 (`eventos-socket:auth:operator-token-abilities-ignored`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Web/OperadorController.php`, `backend: app/Support/TokenDeOperador.php`, `backend: app/Services/SocketAuthCache.php`, `backend: public/display/session.html`, `socket: src/auth.ts` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** La ficha del socket y /auth/me llevan el alcance del token de operador (evento y sesion); el display entra con rol "display". Backend `5e68371`, socket `1f148dd`. Prueba `SocketFichaYAlcanceTest.php` y arnes del socket.

### BUG-441: Una cuenta sin asistente en un evento activo recibe el rol 'admin' en el socket y puede moderar y proyectar en cualquier sesion (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. Si la ficha de Redis (SocketAuthCache::buildPayload) o GET /auth/me traen attendee null, auth.ts arma la identidad con role 'admin', eventId 0 y attendeeId 0 (lineas 61-65 y 196-200). attendee es null cuando el usuario no tiene asistente en un evento con is_active=true. El codigo muestra tres caminos.
- **Fuente:** auditoria de seguridad M0.8.1, pista #53 (`eventos-socket:auth:default-admin-role-without-attendee`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/socket-auditoria.cjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Models/User.php`, `backend: app/Services/SocketAuthCache.php`, `socket: src/auth.ts`, `socket: src/chat.ts` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** Sin asistente el rol en el socket es "none". eventos-socket `1f148dd`. Arnes `tests/Auditoria/navegador/socket-auditoria.cjs` con control (el admin legitimo opera su sesion).

### BUG-440: Un registro pendiente de aprobacion entra al socket con acceso completo al evento (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Verificado en el codigo. En un evento con registration_requires_approval, CheckApproval responde 403 en las rutas del evento, incluido el chat HTTP, hasta que un admin aprueba. Sin embargo, POST /api/v1/auth/register le entrega el token al pendiente en la misma respuesta y escribe su ficha. Por la landing, el token se borra pero se envia un enlace magico, y verifyMagicLink emite el token sin revisar la aprobacion. El socket no consulta registration_approved_at.
- **Fuente:** auditoria de seguridad M0.8.1, pista #52 (`eventos-socket:auth:approval-gate-not-enforced`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Services/AuthService.php`, `backend: app/Services/SocketAuthCache.php`, `socket: src/index.ts`, `socket: src/chat.ts` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Ficha con attendee.pending; el socket rechaza la conexion (socket `dbe2713`). Prueba `PendientesDeAprobacionTest.php` y arnes del socket. Backend `b2dd075`.

### BUG-439: El lider de un stand obtiene correo, empresa y rol de cualquier asistente del evento sin que este haya dado su consentimiento (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Un asistente que el staff designa como lider (owner_attendee_id) de un patrocinador puede llamar GET /api/v1/me/stand/search-attendees. El endpoint busca entre todos los asistentes del evento con user.name LIKE '%q%' (q de 2 caracteres o mas, sin escapar % ni _) y no filtra networking_visible ni ContactBlock. Devuelve email, company, photo_url y role: 15 por consulta, sin orden ni paginacion. q='%%' devuelve siempre los mismos 15.
- **Fuente:** auditoria de seguridad M0.8.1, pista #50 (`eventos-backend:stand:owner-harvests-attendee-contact-pii`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/stand.php`, `backend: app/Http/Controllers/Api/V1/StandController.php`, `backend: app/Http/Resources/V1/StandMemberResource.php`, `backend: app/Services/StaffNotificationService.php`, `backend: app/Http/Controllers/Api/V1/NetworkingController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Busqueda del lider sin ocultos ni bloqueos, sin rol y con correo enmascarado. Prueba `DatosExpuestosTest.php`. Backend `0df110a`.

### BUG-438: El cupo de colaboradores del stand no se revalida al aceptar y ni el lider ni el staff pueden retirar invitaciones pendientes (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El staff fija max_collaborators por patrocinador (de 1 a 20, por defecto 4). addMember y generateShareLink solo comparan los miembros activos al crear la invitacion, sin contar las pendientes, y acceptInvitation no revalida el cupo. Al aceptar, activa al miembro y le da has_vendor_access y sponsor_id, que abren el pool de leads del stand: la lista con correo, telefono, empresa y cargo, la exportacion CSV y la captura por QR.
- **Fuente:** auditoria de seguridad M0.8.1, pista #49 (`eventos-backend:stand:invitation-cap-not-enforced-on-accept`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/stand.php`, `backend: app/Http/Controllers/Api/V1/StandController.php`, `backend: app/Filament/Resources/SponsorResource.php`, `backend: app/Http/Controllers/Api/V1/LeadController.php`, `backend: database/migrations/2026_04_15_100000_add_staff_invitation_fields.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** El cupo se revalida al aceptar, con la fila del stand bloqueada (422 STAND_FULL). **Queda fuera:** retirar invitaciones pendientes no tiene pantalla; va al admin nuevo (M2.8.5). Prueba `tests/Feature/Security/DatosYContenidoTest.php`. Backend `6c4abd8`.

### BUG-437: Cambiar o quitar el lider del stand desde el admin no le quita el acceso al pool de leads: el lider anterior, y cualquiera elegido de paso en el selector, sigue listando y exportando los leads con correo y telefono (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** En EditSponsor, el selector 'Lider' tiene live() y afterStateUpdated. Cada vez que el staff elige a alguien, ese asistente recibe has_vendor_access=true y el sponsor_id del stand, aunque el staff no guarde y aunque despues abandone el formulario sin guardar. Al cambiar de lider o vaciar el campo, nadie le quita esas banderas al anterior ni a quien se eligio de paso.
- **Fuente:** auditoria de seguridad M0.8.1, pista #48 (`eventos-backend:stand-leads:leader-select-grants-vendor-access-without-revocation`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Filament/Resources/SponsorResource.php`, `backend: app/Filament/Resources/SponsorResource/Pages/EditSponsor.php`, `backend: app/Http/Controllers/Api/V1/LeadController.php`, `backend: vendor/filament/forms/src/Concerns/InteractsWithForms.php`, `backend: resources/views/filament/forms/sponsor-team-members.blade.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** SponsorObserver: acceso al guardar el lider y se le quita al anterior salvo que siga en el equipo. Prueba `StandsYCheckinTest.php`. Backend `8c64c30`.

### BUG-436: Registrar la vista de un patrocinador no valida que sea del evento ni deduplica, e infla las estadisticas de patrocinadores de otros eventos (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/events/{eventId}/sponsors/{sponsorId}/view solo exige que el usuario sea asistente de eventId. Guarda un ActivityLog con event_id = eventId y target_id = sponsorId sin comprobar que el patrocinador pertenezca a ese evento ni que este habilitado, y sin deduplicar por asistente. Las 'Visitas al perfil' que ve el patrocinador en /me/stand/stats y en el CSV de su stand se cuentan por target_id, sin filtrar por event_id ni por asistentes distintos.
- **Fuente:** auditoria de seguridad M0.8.1, pista #47 (`eventos-backend:sponsors:record-view-not-bound-to-event`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/sponsors.php`, `backend: app/Http/Controllers/Api/V1/SponsorController.php`, `backend: app/Http/Controllers/Api/V1/StandController.php`, `backend: app/Http/Controllers/Api/V1/LeadController.php`, `backend: app/Providers/AppServiceProvider.php`
- **Resuelto 2026-10-24 (M0.8.8):** La vista exige que el patrocinador sea del evento (404) y cuenta una por persona cada 30 minutos. Prueba `tests/Feature/Security/DatosYContenidoTest.php`. Backend `6c4abd8`.

### BUG-435: Trivia en vivo: el puntaje usa el tiempo que manda el cliente y la ronda sigue abierta despues de revelar la respuesta (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Cualquier asistente autenticado y aprobado del evento del juego manda POST /api/v1/events/games/{id}/answer con cuerpo JSON {option: <correcta como entero>, time_elapsed: -20000}. La opcion debe ir como entero JSON porque la comparacion es estricta (GameController.php:416).
- **Fuente:** auditoria de seguridad M0.8.1, pista #46 (`eventos-backend:gamification:trivia-client-asserted-time-score`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/Admin/GameController.php`, `backend: app/Jobs/ProcessTriviaRewardsJob.php`, `backend: app/Services/GameService.php`, `backend: database/migrations/2026_04_21_194545_create_live_game_participants_table.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** `App\Support\RondaDeTrivia`: reloj de la ronda en el servidor (el tiempo del cliente se acota a [0, limite] y nunca es menor que el del servidor menos 2 s de red) y la ronda revelada responde 409. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php`. Backend `a8b6172`.

### BUG-434: Canje de premios: el saldo se calcula con SUM sin bloqueo y canjes simultaneos de premios distintos gastan los mismos puntos (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** RewardService::redeem abre una transaccion y bloquea solo la fila del premio pedido. El saldo del asistente es un SUM de points_log con lectura no bloqueante y la deduccion es un INSERT posterior. Si el mismo asistente pide a la vez dos premios distintos A y B, cada transaccion bloquea una fila diferente y ninguna espera a la otra.
- **Fuente:** auditoria de seguridad M0.8.1, pista #45 (`eventos-backend:gamification:reward-redeem-unlocked-balance`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/rewards.php`, `backend: app/Http/Controllers/Api/V1/RewardController.php`, `backend: app/Services/RewardService.php`, `backend: database/migrations/2026_04_23_095924_add_unique_index_to_points_log.php`
- **Resuelto 2026-10-24 (M0.8.8):** El canje bloquea la fila de la persona antes de leer el saldo y revisa que no quede negativo despues de descontar. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php`. Backend `a8b6172`.

### BUG-433: Acciones de una sola vez (completar intereses y check-in) se premian sin referencia y no se deduplican (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** PointsService::award solo busca duplicados si recibe reference_type y reference_id, y el indice unico points_log_unique_award incluye esas dos columnas nullable; con NULL, MySQL no las trata como duplicadas.
- **Fuente:** auditoria de seguridad M0.8.1, pista #44 (`eventos-backend:gamification:one-time-award-without-reference`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/OnboardingController.php`, `backend: app/Traits/AwardsPoints.php`, `backend: app/Services/PointsService.php`, `backend: app/Filament/Resources/GamificationSettingsResource.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** checkin y complete_interests sin referencia se guardan con referencia al evento: el chequeo y el indice unico los deduplican. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php`. Backend `7f20329`.

### BUG-432: La restriccion 'Quienes ganan estos puntos' del admin no se aplica al otorgar puntos (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El organizador define por accion quienes ganan puntos (gamification_config[accion]['roles']). El panel guarda siempre esa lista al editar la accion y avisa 'Sin ninguno marcado, nadie gana esta accion'. PointsService::isEnabled solo aplica la lista si recibe un rol, pero tryAward lo llama sin rol y no hay otro llamador de isEnabled en app/.
- **Fuente:** auditoria de seguridad M0.8.1, pista #43 (`eventos-backend:gamification:award-ignores-role-restriction`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/GamificationController.php`, `backend: app/Services/PointsService.php`, `backend: app/Filament/Resources/GamificationSettingsResource.php`
- **Resuelto 2026-10-24 (M0.8.8):** tryAward mira la lista de roles con el rol de la persona. Prueba `tests/Feature/Security/PuntosJuegosYChatTest.php`. Backend `7f20329`.

### BUG-431: staff-checkin/unassign deja a un staff de check-in bajar a 'attendee' a cualquier asistente del evento, incluidos los admins (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/events/staff-checkin/unassign usa requireAdmin, que acepta a quien canAssignStaff(), y eso incluye attendees.role 'staff_checkin' (la documentacion del endpoint dice que es solo para admin: QA-MASTER.md:862). El objetivo se busca solo por id dentro del evento de quien llama, sin mirar su rol ni si tiene asignaciones de salon.
- **Fuente:** auditoria de seguridad M0.8.1, pista #42 (`eventos-backend:checkin:staff-unassign-demotes-any-role`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/StaffCheckinController.php`, `backend: app/Models/Attendee.php`, `backend: app/Support/Roles.php`, `backend: app/Http/Controllers/Api/V1/Admin/AttendeeController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** El staff de check-in no cambia a un admin; quitar la ultima sala solo devuelve a attendee a quien es staff_checkin; un admin que acepta sigue admin. Prueba `StandsYCheckinTest.php`. Backend `8c64c30`.

### BUG-430: El check-in de puerta acepta registros pendientes de aprobacion con el QR estatico que reciben al registrarse o iniciar sesion (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** En eventos con registration_requires_approval, AuthService::register crea el asistente con registration_approved_at = null y genera un QR estatico permanente. AuthController::register, login y activate devuelven AttendeeResource con qr_token aunque el registro siga pendiente.
- **Fuente:** auditoria de seguridad M0.8.1, pista #41 (`eventos-backend:checkin:pending-registration-checked-in`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/checkin.php`, `backend: app/Http/Controllers/Api/V1/CheckinController.php`, `backend: app/Services/CheckinService.php`, `backend: app/Services/AuthService.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Puerta: REGISTRATION_PENDING si falta aprobar; el kiosko lo muestra (kiosko `0f46ee3`). Prueba `PendientesDeAprobacionTest.php`. Backend `b2dd075`.

### BUG-429: Banear no borra la ficha de autenticacion del socket si el indice del usuario ya vencio: el baneado reconecta y sigue en el chat (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** SocketAuthCache guarda dos cosas: la ficha por token (socketauth:t:{hash}) y un indice por usuario (socketauth:u:{id}). forgetUser solo revoca a traves de ese indice. El indice nace con un TTL fijo de 1.800 s, en put() al emitir el token o en writeSharedAuth al volver de /auth/me.
- **Fuente:** auditoria de seguridad M0.8.1, pista #40 (`eventos-backend:attendee-api:socket-auth-index-expires-before-token`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `socket: src/index.ts`, `socket: src/auth.ts`, `backend: app/Services/SocketAuthCache.php`, `socket: src/chat.ts`, `backend: app/Providers/AppServiceProvider.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** `SocketAuthCache::forgetUser` encuentra las fichas tambien por los tokens de la base. Prueba `BloqueoYBanTest.php`. Backend `1e044de`.

### BUG-428: Quitar el rol de admin a un asistente no invalida su ficha del socket: conserva poderes de admin en el chat y en las pantallas (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** La ficha de SocketAuthCache copia attendee.role al emitir el token. Los cambios de rol no llaman a forgetUser ni borran la ficha: API Admin/AttendeeController::updateRole, la accion 'Cambiar rol' de Filament y StaffCheckinController (acceptAssignment y unassign). Attendee tiene dos observers, el de webhooks y DataCenterCacheObserver, y ninguno toca la ficha del socket. Solo el hook de AttendeeBan la invalida.
- **Fuente:** auditoria de seguridad M0.8.1, pista #39 (`eventos-backend:attendee-api:socket-auth-cache-role-change-not-invalidated`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/Admin/AttendeeController.php`, `backend: app/Services/SocketAuthCache.php`, `socket: src/auth.ts`, `socket: src/chat.ts`, `backend: app/Providers/AppServiceProvider.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Cambiar rol, aprobacion o evento de un asistente borra su ficha del socket. Prueba `CuentasYTokensTest.php`. Backend `5636d38`.

### BUG-427: PUT /me/registration-fields deja cambiar campos que el organizador bloqueo ('Editable despues del registro' apagado) (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El admin de campos promete: 'Apagado: el asistente no podra cambiarlo desde su perfil.' Pero updateMyFields considera escribible todo campo con show_in onboarding o both aunque editable_after sea false, y lo deja reescribir en cualquier momento, no solo en el primer llenado del onboarding. El docblock del metodo dice lo contrario: 'updates only editable_after=true fields'.
- **Fuente:** auditoria de seguridad M0.8.1, pista #38 (`eventos-backend:attendee-api:registration-field-lock-ignored`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/RegistrationFieldController.php`, `backend: app/Filament/Resources/RegistrationFieldResource.php`, `backend: app/Imports/AttendeesImport.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** Un campo con 'Editable despues del registro' apagado se llena una vez en el onboarding y despues no cambia. Prueba `tests/Feature/Security/DatosYContenidoTest.php`. Backend `6c4abd8`.

### BUG-426: Rutas de contenido del evento solo piden sesion: un asistente de cualquier otro evento lee enlaces de transmision, documentos, anuncios, paginas y preguntas (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Basta un token de cualquier evento. Por ejemplo, el que el registro publico de cualquier evento abierto entrega al instante (PublicRegistrationController.php:81). Con ese token, GET /api/v1/events/{X}/sessions/{S}/live-config devuelve stream_url, stream_iframe, recording_url y custom_url de cualquier sesion de la plataforma: publicShow ignora eventId y hace EventSession::findOrFail(S).
- **Fuente:** auditoria de seguridad M0.8.1, pista #37 (`eventos-backend:attendee-api:event-content-without-membership`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/Admin/SessionConfigController.php`, `backend: app/Http/Controllers/Api/V1/PublicLandingController.php`, `backend: app/Http/Controllers/Api/V1/AgendaController.php`, `backend: app/Http/Controllers/Api/V1/DocumentController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** Middleware `miembro.evento` en `/events` y sponsors: inscrito en el evento de la ruta (o de su sesion, encuesta o juego) y la sesion de la ruta del mismo evento. Prueba `CruceEntreEventosTest.php`. Backend `1a48d93`.

### BUG-425: El ban y la aprobacion se revisan sobre el ultimo evento activo del usuario, no sobre el evento de la ruta (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Un asistente baneado en el evento A sigue usando las rutas HTTP de A si tiene un attendee mas nuevo (por created_at) en otro evento activo B. CheckBan (CheckBan.php:20-26) evalua solo ese attendee de B. Los controladores de A atan el attendee al evento de la ruta pero no miran activeBan: WallController::requireAttendee (290-296), QuestionController::requireAttendee (185-190) y ChatController::index (22-28). Las form requests devuelven authorize() true.
- **Fuente:** auditoria de seguridad M0.8.1, pista #36 (`eventos-backend:attendee-api:ban-checked-on-latest-attendee`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Middleware/CheckBan.php`, `backend: app/Http/Controllers/Api/V1/WallController.php`, `backend: app/Http/Controllers/Api/V1/Admin/BanController.php`, `backend: app/Http/Middleware/CheckApproval.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** `App\Support\EventoDeLaPeticion`: check.ban y check.approval miran el evento de la ruta. Prueba `BloqueoYBanTest.php`. Backend `1e044de`.

### BUG-424: Las restricciones de audiencia se aplican solo al listar: /pages/{id} ignora 'Quien la ve' y los datos de los modulos ignoran grupos, presencia y rol (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** CustomPageController::index filtra las paginas por rol (whereNull('roles') o roles que contengan 'attendee' o 'vendedor', lineas 25-28). show() trae cualquier pagina habilitada del evento por id sin ese filtro (38-39). Asi, un asistente comun lee paginas que el organizador marco solo para 'Equipos de stands' (body HTML e iframe_url), y los ids son enteros consecutivos. El dato expuesto es del mismo evento y no cruza organizaciones.
- **Fuente:** auditoria de seguridad M0.8.1, pista #35 (`eventos-backend:attendee-api:audience-filter-only-on-listing`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/CustomPageController.php`, `backend: app/Http/Resources/V1/CustomPageResource.php`, `backend: app/Filament/Resources/CustomPageResource.php`, `backend: app/Http/Controllers/Api/V1/ModuleController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Paginas por id respetan "Quien la ve" (`e71162d`) y, decision Kamilo, la audiencia de los modulos (grupos y presencia) corta sus datos: middleware `audiencia.modulo` (`112717c`). Pruebas `VariosDelEventoTest.php` y `AudienciaDelModuloTest.php`.

### BUG-423: Un anuncio 'Programado' llega a los asistentes antes de su hora: la API y el socket solo miran que published_at no sea nulo (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Un asistente del evento recibe el titulo, el cuerpo, la imagen y el enlace de un anuncio que el staff dejo 'Programado' para mas tarde. GET /api/v1/events/{id}/announcements lo devuelve apenas se guarda, porque solo exige published_at no nulo. Si el anuncio es para todos, AnnouncementObserver ademas lo reparte completo por socket (data:sync a event:{id}) al crearlo. Si tiene roles, llega antes de hora a los asistentes de ese rol.
- **Fuente:** auditoria de seguridad M0.8.1, pista #34 (`eventos-backend/announcements:anuncio-programado-visible-antes-de-published_at`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AsistenteYLogicaTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/AnnouncementController.php`, `backend: app/Filament/Resources/AnnouncementResource.php`, `backend: app/Observers/AnnouncementObserver.php`, `socket: src/index.ts` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** La API lista solo anuncios con published_at ya cumplido; el observer no reparte uno programado; DispatchScheduledNotificationsJob limpia la cache y avisa a la sala cuando llega la hora (sin push en ese momento). Prueba `tests/Feature/Security/DatosYContenidoTest.php`. Backend `6c4abd8`.

### BUG-422: StorageService::upload conserva la extension del cliente: en el disco public un .php subido por /admin/uploads quedaria ejecutable y un poliglota imagen/HTML del muro, fotos o historias se serviria como HTML en el origen de la API (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** upload arma el nombre con getClientOriginalExtension(). admin/uploads valida solo 'file', y shouldBlockPhpUpload solo corre en mimes, mimetypes y extensions, asi que acepta .php, .phtml, .html y .svg. Las rutas de asistente (muro, fotos, historias) validan 'image', que compara la extension adivinada por contenido y bloquea extensiones php del cliente. Aun asi acepta un poliglota GIF89a/HTML llamado x.html y lo guarda como {uuid}.html.
- **Fuente:** auditoria de seguridad M0.8.1, pista #33 (`eventos-backend:uploads:client-extension-preserved`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/admin.php`, `backend: app/Http/Controllers/Api/V1/Admin/UploadController.php`, `backend: app/Services/StorageService.php`, `backend: vendor/laravel/framework/src/Illuminate/Validation/Concerns/ValidatesAttributes.php`, `backend: app/Http/Requests/Api/V1/StoreWallPostRequest.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** La extension sale del contenido y nunca una ejecutable o HTML. Prueba `AdminApiPorEventoTest.php`. Backend `4cf9f7d`.

### BUG-421: POST y DELETE /api/v1/admin/uploads no exigen ningun rol: cualquier asistente sube archivos de cualquier tipo al almacenamiento publico y borra cualquier objeto del bucket R2 o del disco public por URL (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Quien ataca: cualquier usuario con token Sanctum normal. Por la regla D.1 los tokens del staff del panel se borran, asi que el camino real es un asistente de cualquier evento. El registro publico de la landing entrega ese token al instante en los eventos sin aprobacion. store valida solo file|max:10240 y un directory con regex. Sube con visibilidad public a R2, o al disco public si R2 no esta configurado o la subida a R2 falla, y devuelve la URL.
- **Fuente:** auditoria de seguridad M0.8.1, pista #32 (`eventos-backend:admin-api:uploads-without-authorization`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/admin.php`, `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/Admin/UploadController.php`, `backend: app/Services/StorageService.php`, `backend: app/Http/Controllers/Api/V1/ProfileController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** Uploads solo para admins de un evento activo, bajo `uploads/`; borrar solo lo de `uploads/`. Prueba `AdminApiPorEventoTest.php`. Backend `4cf9f7d`.

### BUG-420: Las acciones admin de encuestas no revisan rol ni evento: cualquier asistente crea, activa, cierra, modera y lee resultados de encuestas de cualquier evento (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Quien ataca: un asistente con token Sanctum normal de cualquier evento activo, que pasa check.ban y check.approval. El registro publico de la landing entrega ese token al instante en los eventos que no exigen aprobacion. Las rutas /api/v1/admin/polls* llegan a PollController sin ningun chequeo de rol ni de evento. (a) store acepta cualquier event_id y session_id, sin comparar la sesion con el evento.
- **Fuente:** auditoria de seguridad M0.8.1, pista #30 (`eventos-backend:admin-api:poll-admin-actions-without-role`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/admin.php`, `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/PollController.php`, `socket: src/index.ts`, `backend: tests/Feature/Polls/PollTest.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** Acciones admin de encuestas con staff en vivo del evento de la encuesta. Prueba `AdminApiPorEventoTest.php`. Backend `4cf9f7d`.

### BUG-419: GameController::authorizeAdmin acepta al admin* de cualquier evento para operar juegos, exportar participantes y sortear premios de otro evento (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Quien ataca: un usuario con un rol admin* (admin, admin_content, admin_notifs o admin_analytics) en el evento A, en la fila de attendees que devuelve Attendee::where('user_id')->first(). La consulta no tiene ORDER BY. Con el indice unico (user_id, event_id) de MySQL suele salir la fila de menor event_id, no la de menor id. Ejemplos: quien fue admin_analytics de un evento anterior y hoy es asistente de B, o el admin de otra organizacion.
- **Fuente:** auditoria de seguridad M0.8.1, pista #29 (`eventos-backend:admin-api:game-admin-check-not-bound-to-game-event`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/admin.php`, `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/Admin/GameController.php`, `backend: app/Models/Attendee.php`, `backend: database/migrations/2026_03_28_200004_create_attendees_table.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `App\Support\AdminDelEvento`: cada accion de juegos con el evento del juego; crear exige sesion y patrocinador del mismo evento. Prueba `AdminApiPorEventoTest.php`. Backend `4cf9f7d`.

### BUG-418: El manifiesto del totem entrega el QR estatico (credencial reutilizable) de todos los asistentes con check-in del evento (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** GET /api/v1/rooms/manifest, con solo el X-Totem-Token de un salon, devuelve todos los asistentes con check-in del evento y, para cada uno, nombre, foto y el valor crudo de su QR estatico (qr_tokens.token). El alcance de evento tiene sentido funcional (cualquier asistente puede llegar a la puerta de cualquier salon), pero el kiosko solo usa ese valor como llave del mapa para mostrar el nombre al escanear; con un hash bastaria.
- **Fuente:** auditoria de seguridad M0.8.1, pista #28 (`eventos-backend:totems:manifest-exposes-static-qr`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/web.php`, `backend: app/Http/Controllers/Api/V1/RoomCheckinController.php`, `backend: app/Services/RoomCheckinService.php`, `eventos-kiosko/src/hooks/useAttendeeCache.ts`, `backend: app/Http/Controllers/Api/V1/LeadController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** El manifiesto del totem trae `token_hash` (sha256); el kiosko compara hashes (eventos-kiosko `68096db`). Prueba `DatosExpuestosTest.php`. Backend `0df110a`.

### BUG-417: El token de Mission Control y del display se sale de su evento y su sesion: solo se ata a los parametros de la ruta, y en el socket actua como el staff dueño (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Cada visita a /monitor/{id} o /display/session/{id} con la firma valida emite un token Sanctum de 12 h a nombre del primer usuario activo con attendee admin, organizer o moderator del evento E, con permisos operador:{tipo}, evento:{E}, sesion:{S}. La unica barrera es TokenDeOperador::permite en el callback de Sanctum, que compara {eventId} y {sessionId} de la ruta y event_id de la query.
- **Fuente:** auditoria de seguridad M0.8.1, pista #27 (`eventos-backend:operator-token:scope-bound-only-to-route-params`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/web.php`, `backend: app/Http/Controllers/Web/OperadorController.php`, `backend: app/Support/TokenDeOperador.php`, `backend: app/Providers/AppServiceProvider.php`, `backend: app/Http/Controllers/Api/V1/Admin/BanController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `TokenDeOperador::permite` ata al evento del token lo que nombra la peticion (asistente, encuesta, voto, juego, control, salon, sesion, event_id del cuerpo). Prueba `CruceEntreEventosTest.php`. Backend `1a48d93`.

### BUG-416: Los enlaces firmados de Mission Control y del display no vencen ni se pueden revocar, y el de una sesion entrega los de todas las sesiones del evento (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** La firma de /monitor/{id} es HMAC-SHA256(app.qr_secret, 'sessionId|eventId') y la de /display/session/{id} es igual con el prefijo 'display|'. No lleva vencimiento, nonce, version ni usuario, y el controlador solo exige ademas que el evento siga activo.
- **Fuente:** auditoria de seguridad M0.8.1, pista #25 (`eventos-backend:operator-pages:hmac-links-no-expiry-no-revocation`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/web.php`, `backend: app/Http/Controllers/Web/OperadorController.php`, `backend: config/app.php`, `backend: .env.production.example`, `backend: app/Console/Commands/SecurityCheckCommand.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Decision Kamilo. `App\Support\EnlaceDeOperador` + migracion `operator_link_version`: vencen un dia despues del evento, boton "Regenerar enlaces" y regeneracion del evento cuando un operador pierde el rol. Prueba `EnlacesDeOperadorTest.php`. Backend `112717c`.

### BUG-415: Un admin de un evento puede lanzar un control de asistencia sobre un salon de otro evento: push a sus asistentes y bloqueo del control legitimo (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/events/attendance-checks/trigger autoriza contra el event_id del cuerpo (attendee con rol de EVENT_ADMINS en E) y comprueba que las sesiones sean de E, pero room_id solo se valida con exists:event_rooms,id.
- **Fuente:** auditoria de seguridad M0.8.1, pista #24 (`eventos-backend:attendance-checks:trigger-room-not-scoped-to-event`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/events.php`, `backend: app/Http/Controllers/Api/V1/RoomCheckinController.php`, `backend: app/Http/Controllers/Api/V1/StaffCheckinController.php`, `backend: app/Support/Roles.php`, `backend: app/Support/TokenDeOperador.php`
- **Resuelto 2026-10-23 (M0.8.6):** El salon del control de asistencia tiene que ser del evento. Prueba `CruceEntreEventosTest.php`. Backend `1a48d93`.

### BUG-414: El embed de stream que guarda un rol admin* del asistente se ejecuta en Mission Control con el origen del backend (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Pueden guardar stream_iframe con PATCH /api/v1/admin/sessions/{id}/live-config dos tipos de usuario: (1) un asistente con attendees.role admin, admin_content, admin_notifs o admin_analytics que no tiene rol Spatie de panel, y por eso conserva su bearer, porque la regla D.1 solo borra tokens de quien entra al panel; (2) quien tenga el token de Mission Control de la sesion. El servidor solo aplica strip_tags(..., '<iframe>').
- **Fuente:** auditoria de seguridad M0.8.1, pista #23 (`eventos-backend:static-pages:stream-iframe-unsandboxed-srcdoc`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/admin.php`, `backend: app/Http/Controllers/Api/V1/Admin/SessionConfigController.php`, `backend: app/Http/Controllers/Web/OperadorController.php`, `backend: public/mission-control/app.js`, `backend: app/Support/Roles.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `App\Support\EmbedDeStream` + mutadores de EventSession: el embed queda en un iframe https limpio por cualquier puerta; Mission Control (inicio y al refrescar) arma el iframe desde el src, sin srcdoc. Pruebas `CodigoEnPaginasDelAdminTest.php` y `xss-paginas.mjs`. Backend `0a3381d`.

### BUG-413: XSS almacenado en Event Pulse: el nombre del asistente se pinta con innerHTML sin codificar, en el mismo origen que /admin (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Un asistente de un evento con el Pulse activo, incluido quien se registra por la landing publica, puede guardar en users.name un valor con marcado HTML. Lo hace con PUT /api/v1/me/profile (regla sometimes|string|max:255) o al registrarse (string|max:255). Ni User ni ningun middleware global lo sanean. El Pulse arma su HTML concatenando cadenas sin ninguna funcion de escape y lo asigna con innerHTML en tres lugares.
- **Fuente:** auditoria de seguridad M0.8.1, pista #22 (`eventos-backend:event-pulse:unescaped-attendee-name-innerhtml`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/ProfileController.php`, `backend: app/Http/Controllers/PulseController.php`, `backend: public/event-pulse/js/moments.js`, `backend: app/Http/Requests/Api/V1/Auth/RegisterRequest.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `EP.esc` en los 42 textos de Event Pulse que van a innerHTML y URLs seguras en style. Prueba `CodigoEnPaginasDelAdminTest.php`. Backend `0a3381d`.

### BUG-412: chat-monitor.html toma stream_iframe y stream_url de la URL, sin token, y los pinta como HTML en el origen del backend (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Ninguna ruta ni controlador sirve chat-monitor.html con __MC_CONFIG__: no hay referencias en app/, routes/, resources/ ni public/. Se entrega como archivo estatico (public/.htaccess sirve directo los archivos que existen), asi que _mc queda vacio y la config sale siempre de la query string. El render del stream corre aunque falte el token: la linea 356 solo muestra un aviso y no detiene el script.
- **Fuente:** auditoria de seguridad M0.8.1, pista #20 (`eventos-backend:chat-monitor:url-query-config-into-html-sinks`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/navegador/xss412-chat-monitor.mjs`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: public/chat-monitor.html`, `backend: public/.htaccess`, `backend: app/Http/Middleware/SecurityHeaders.php`
- **Resuelto 2026-10-23 (M0.8.6):** chat-monitor ya no toma el stream de la URL y arma el iframe desde el src https (sin HTML). Navegador `xss-paginas.mjs`. Backend `0a3381d`.

### BUG-411: Peticiones salientes a URLs configuradas por staff del evento sin politica de destino (ZIP de documentos, webhooks, SMTP) (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Un admin de evento (event_admin, permiso manage-content, RoleSeeder.php:40) puede pegar a mano cualquier URL en el campo file_url de un documento: ImageUploadField::fileField solo aplica ->url() y maxLength 500. Al guardar, DocumentObserver encola RegenerateDocumentsZipJob. El job hace Http::timeout(30)->get($doc->file_url) desde el worker, sin limitar host ni esquema, y siguiendo redirecciones (Guzzle sigue hasta 5 por defecto).
- **Fuente:** auditoria de seguridad M0.8.1, pista #19 (`eventos-backend:outbound-requests:admin-configured-url-fetch-without-host-policy`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/ExportesTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Filament/Components/ImageUploadField.php`, `backend: app/Filament/Resources/DocumentResource.php`, `backend: app/Services/DocumentEffects.php`, `backend: app/Jobs/RegenerateDocumentsZipJob.php`, `backend: database/seeders/RoleSeeder.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** `App\Support\DestinoSaliente`: ZIP y webhooks solo a destinos publicos, sin redirecciones; lo propio se lee del disco. SMTP queda fuera (servidores de correo internos legitimos). Prueba `VariosDelEventoTest.php`. Backend `e71162d`.

### BUG-410: Las variables de las plantillas de correo se insertan como HTML sin escape, incluidas las que controla otra persona (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** EmailTemplate::render sustituye cada {{variable}} con str_replace del valor crudo dentro del HTML ya envuelto por EmailLayout, y BaseEventosMail envia el resultado como htmlString. Solo el encabezado del layout usa e(). Varias variables las controla alguien distinto del destinatario.
- **Fuente:** auditoria de seguridad M0.8.1, pista #18 (`eventos-backend:mail:email-template-raw-html-substitution`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/ExportesTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Services/MagicLinkService.php`, `backend: app/Mail/MagicLinkMail.php`, `backend: app/Models/EmailTemplate.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Variables escapadas en el HTML del correo; el color solo si es hex. Prueba `VariosDelEventoTest.php`. Backend `e71162d`.

### BUG-409: Los exports CSV/XLSX guardan como formula los textos de asistentes que empiezan con '=' (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** BaseExportJob escribe las filas sin neutralizar. En XLSX, Maatwebsite usa su DefaultValueBinder, que viene en la config del paquete porque el proyecto no tiene config/excel.php. Ese binder delega en el de PhpSpreadsheet 1.30.7, que deja como TYPE_FORMULA todo string de mas de un caracter que empieza con '='. El archivo guarda entonces una formula real y no texto. pre_calculate_formulas=false evita que se evalue en el servidor.
- **Fuente:** auditoria de seguridad M0.8.1, pista #17 (`eventos-backend:exports:spreadsheet-formula-injection`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/ExportesTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/ProfileController.php`, `backend: app/Jobs/Exports/ExportAttendeesMasterJob.php`, `backend: app/Jobs/Exports/BaseExportJob.php`, `backend: vendor/maatwebsite/excel/config/excel.php`, `backend: vendor/phpoffice/phpspreadsheet/src/PhpSpreadsheet/Cell/DefaultValueBinder.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** `Exportes::celda/fila/csv`: toda celda de texto que empieza con = + - @ tab o retorno lleva un apostrofo (los numeros quedan igual); todos los CSV y XLSX del staff pasan por ahi. Prueba `tests/Feature/Security/DatosYContenidoTest.php`. Backend `6c4abd8`.

### BUG-408: Los exports del Data Center quedan en almacenamiento publico con nombres que se pueden adivinar (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Los exports del Data Center son 44 tipos. Entre ellos estan asistentes_master (nombre, correo, telefono, empresa, cargo y respuestas del registro), leads, chat y consent_log. Se escriben como exports/{tipo}_{eventId}_{Ymd_His}.csv|xlsx (BaseExportJob.php:53, por ejemplo asistentes_master_1_20261022_163717.csv) en storage/app/public. Si hay un bucket R2 configurado, el archivo se sube al disco r2 con la misma clave y se borra la copia local.
- **Fuente:** auditoria de seguridad M0.8.1, pista #16 (`eventos-backend:exports:public-storage-predictable-filenames`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/ExportesTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/data-center.php`, `backend: app/Http/Controllers/Api/V1/DataCenterController.php`, `backend: app/Jobs/Exports/BaseExportJob.php`, `backend: config/filesystems.php`, `backend: app/Services/StorageService.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `App\Support\Exportes`: todos los exports al disco privado; descarga por enlace firmado (24 h) con sesion del panel y acceso al evento (`/admin/exportes/{evento}/{archivo}`). Prueba `ExportesPrivadosTest.php`. Backend `9980228`.

### BUG-407: El Data Center y /dc-embed pintan nombres de asistentes y de eventos sin escape en innerHTML (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** La SPA del Data Center (/data-center) la sirve Laravel en el mismo host que /admin, solo a super_admin, org_admin y event_admin con sesion y 2FA. Arma el HTML con template literals y lo asigna a innerHTML sin ninguna funcion de escape. Interpolan users.name crudo: el podio y la lista del leaderboard (app.js:809-813, en tabGamificacion), el top de preguntas (1031, tabEngagement) y el top del muro (1106, tabSocial).
- **Fuente:** auditoria de seguridad M0.8.1, pista #15 (`eventos-backend:data-center:unescaped-server-data-innerhtml`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/ExportesTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Http/Controllers/Api/V1/ProfileController.php`, `backend: app/Services/ExportService.php`, `backend: app/Http/Controllers/Api/V1/DataCenterController.php`, `backend: public/data-center/assets/app.js`, `backend: public/data-center/embed.html` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `esc()` en el Data Center (113 textos) y en `/dc-embed`. Prueba `CodigoEnPaginasDelAdminTest.php` y navegador `tests/Auditoria/navegador/xss-paginas.mjs` (rojo con lo viejo, verde con lo nuevo). Backend `0a3381d`.

### BUG-406: Staff y permisos: con manage-users (event_admin, org_admin) se puede subir el propio rol hasta super_admin con un estado Livewire forjado y tomar, editar o borrar cuentas super_admin (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** UserResource (Sistema > Staff y permisos) solo exige manage-users, que RoleSeeder da a org_admin (linea 39) y a event_admin (linea 40). No hay Policies ni Gate::before que limiten registros: el helper authorize de Filament devuelve allow cuando no hay policy (vendor/filament/filament/src/helpers.php:42), asi que canEdit y canDelete son verdaderos sobre cualquier registro listado, incluidos los super_admin (STAFF_LISTING).
- **Fuente:** auditoria de seguridad M0.8.1, pista #12 (`eventos-backend:filament:staff-roles-no-hierarchy`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Filament/Resources/UserResource.php`, `backend: database/seeders/RoleSeeder.php`, `backend: app/Filament/Traits/HasResourcePermission.php`, `backend: vendor/filament/filament/src/Resources/Pages/EditRecord.php`, `backend: app/Filament/Resources/UserResource/Pages/EditUser.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `App\Support\JerarquiaDelStaff` (super_admin > org_admin > event_admin > moderador y check-in), aplicada al guardar y en canEdit/canDelete de UserResource. Prueba `JerarquiaDelStaffTest.php`. Backend `06b2393`.

### BUG-405: El embed publico /dc-embed entrega todas las estadisticas internas, incluidas IP y nombre de los admins y la ultima auditoria (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** DataCenterPageController::embed no pide sesion: con el token UUID (vigente) inyecta en el HTML (window.__DC_EMBED__) el resultado completo de ExportService::getStats. embed.html solo usa registered, checked_in, rating_avg, total_ratings, leads, sessions_total, sponsors y leaderboard (los nombres del leaderboard se muestran a proposito), pero el JSON trae audit.recent_actions con la IP, el nombre y el avatar de cada admin y la accion hecha con su objetivo, audit.top_admins,...
- **Fuente:** auditoria de seguridad M0.8.1, pista #10 (`eventos-backend:data-center:embed-full-stats`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/web.php`, `backend: app/Http/Controllers/Web/DataCenterPageController.php`, `backend: app/Services/ExportService.php`, `backend: public/data-center/embed.html`
- **Resuelto 2026-10-23 (M0.8.7):** /dc-embed lleva solo lo que pinta. Prueba `DatosExpuestosTest.php`. Backend `0df110a`.

### BUG-404: El registro entrega sesion para un correo nunca probado y las reglas que confian en el correo la aceptan (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/public/events/{slug}/register (y /auth/register) crea la cuenta para cualquier correo nuevo y devuelve un bearer al instante, sin prueba de que el correo sea de quien se registra. Ninguna ruta exige email_verified_at. Dar sesion a un registro nuevo es una decision de producto: el comentario del controlador solo la niega a 'existing'. El problema son las decisiones de acceso que se toman sobre ese correo sin probar.
- **Fuente:** auditoria de seguridad M0.8.1, pista #9 (`eventos-backend:public-registration:session-for-unproven-email`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Controllers/Api/V1/PublicRegistrationController.php`, `backend: app/Services/AuthService.php`, `backend: app/Http/Controllers/Api/V1/StandController.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** Decision Kamilo "entra, sin confiar" (decisiones.md). `App\Support\CorreoComprobado`: invitaciones de stand por correo solo con correo comprobado; la primera prueba por enlace de entrada cierra sesiones y contraseña de antes; eventos con restriccion sin sesion hasta comprobar (landing, app y login). App `bde3eff`. Prueba `CorreoSinComprobarTest.php`. Backend `b15ebf2`.

### BUG-403: El limitador del handoff cuenta por un correo que la peticion no trae: 5 canjes por hora para toda la plataforma (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/public/handoff usa throttle:public_register, cuyo limite principal es 5 por hora por sha1 del campo email. El handoff solo manda code (la webapp envia {code}), asi que todas las redenciones de todas las personas caen en el mismo cubo, sha1(''). Fuera de local, despues de 5 canjes en una hora el resto recibe 429: la confirmacion del widget vuelve al registro y la persona no recibe la sesion.
- **Fuente:** auditoria de seguridad M0.8.1, pista #8 (`eventos-backend:public-registration:handoff-throttle-keyed-by-absent-email`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `eventos-web/src/app/api/public/handoff/route.ts`, `backend: app/Providers/AppServiceProvider.php`, `backend: app/Http/Controllers/Api/V1/PublicHandoffController.php`, `eventos-web/src/lib/publicRegistration.ts` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** El handoff tiene su limite propio `public_handoff` por red (600/h), ya no el del registro que contaba por un correo vacio. Prueba `tests/Feature/Security/LimitesYCodigosTest.php`. Backend `6721cda`.

### BUG-402: Un codigo de acceso con un espacio intercalado se valida pero no gasta usos (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** En eventos con requires_access_code, el validador de RegisterRequest (que hereda PublicRegisterRequest) quita los espacios y pasa a mayusculas para buscar el codigo y comprobar isValid(). El merge del valor limpio cambia el input de la peticion, pero no los datos del validador, que se copiaron al crearlo. Por eso validated() entrega el valor crudo.
- **Fuente:** auditoria de seguridad M0.8.1, pista #7 (`eventos-backend:public-registration:access-code-normalization-skips-use-count`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api.php`, `backend: app/Http/Requests/Api/V1/Auth/RegisterRequest.php`, `backend: app/Http/Controllers/Api/V1/PublicRegistrationController.php`, `backend: app/Services/AuthService.php`, `backend: vendor/laravel/framework/src/Illuminate/Foundation/Http/FormRequest.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** `AccessCode::normalizar` en un solo lugar (prepareForValidation del registro y AuthService): se valida y se gasta igual escrito. Prueba `tests/Feature/Security/LimitesYCodigosTest.php`. Backend `6721cda`.

### BUG-401: verify-identity entrega el codigo de activacion a quien sepa el correo y el telefono de un importado (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Caso: un usuario importado por CSV que todavia no activa su cuenta (invitation_token presente, activated_at nulo), cuyo evento activo mas reciente tiene activation_verify_field = 'phone', que es la unica opcion que ofrece el admin. POST /api/v1/auth/verify-identity no pide autenticacion. Compara el valor enviado con users.phone, sin espacios y en minusculas, y si coincide rota invitation_token y lo devuelve en el cuerpo de la respuesta.
- **Fuente:** auditoria de seguridad M0.8.1, pista #6 (`eventos-backend:auth:verify-identity-token-on-field-match`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Services/AuthService.php`, `APP EVENTOS/docs/decisiones.md`, `APP EVENTOS/docs/living/BUG-LOG.md` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** verify-identity ya no devuelve el codigo: manda el enlace de activacion al correo (misma regla que check-email, BUG-363); la app avisa que llego al correo (eventos-app `836e532`). Prueba `EnlacesYActivacionTest.php`. Backend `06b2393`.

### BUG-400: El enlace de restablecer contraseña se arma con el Host de la peticion (sin TrustHosts ni raiz forzada) (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (prioridad A de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/auth/forgot-password crea el token del broker y arma el enlace con route('password.reset', ...). Es una URL absoluta cuya raiz sale del Host de la peticion, o de X-Forwarded-Host si la peticion viene de un proxy confiable. No hay TrustHosts (Laravel lo deja apagado), ni URL::forceRootUrl, ni config('app.url') en esta ruta, a diferencia del magic link (app.webapp_url) y de la invitacion (app.url).
- **Fuente:** auditoria de seguridad M0.8.1, pista #5 (`eventos-backend:auth:password-reset-link-from-request-host`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.6 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Mail/PasswordResetMail.php`, `backend: bootstrap/app.php`, `backend: vendor/laravel/framework/src/Illuminate/Http/Middleware/TrustProxies.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.6):** `App\Support\EnlaceDeCorreo`: restablecer contraseña y verificar correo se arman con la raiz y el esquema de APP_URL. No se activa TrustHosts global: el socket llama al backend por 127.0.0.1. Prueba `tests/Feature/Security/EnlacesYActivacionTest.php`. Backend `06b2393`.

### BUG-399: Desactivar una cuenta (is_active = false) solo frena el login con contraseña: el magic link y los tokens existentes siguen dando acceso (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** El login con contraseña responde 403 'Cuenta desactivada' si is_active es falso, y 'Staff y permisos' ofrece el interruptor 'Cuenta activa'. Ese listado incluye a staff_checkin (rol Spatie sin acceso al panel) y a quien tenga attendees.role admin* en algun evento. Esas cuentas no caen en el veto D.1.
- **Fuente:** auditoria de seguridad M0.8.1, pista #4 (`eventos-backend:auth:is-active-only-enforced-on-password-login`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Services/MagicLinkService.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Filament/Resources/UserResource.php`, `backend: app/Support/Roles.php` (y mas)
- **Resuelto 2026-10-23 (M0.8.7):** Cuenta desactivada: tokens y fichas cerrados, token viejo no autentica, magic link no entra. Prueba `CuentasYTokensTest.php`. Backend `5636d38`.

### BUG-398: Los limites por correo normalizan con strtolower y trim, pero MySQL compara sin acentos ni mayusculas: cada variante abre un cubo nuevo (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** entry_check (check-email, verify-identity) y cuenta_correo (forgot-password, register) cuentan por sha1(strtolower(trim(email))). En PHP 8.2 y despues, strtolower solo cambia ASCII. En cambio, el controlador busca User::where('email', ...) con la colacion por defecto utf8mb4_unicode_ci, que iguala acentos, formas anchas y mayusculas.
- **Fuente:** auditoria de seguridad M0.8.1, pista #3 (`eventos-backend:auth:email-throttle-key-differs-from-db-collation`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Providers/AppServiceProvider.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: config/database.php`, `backend: database/migrations/0001_01_01_000000_create_users_table.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** `App\Support\ClaveDeCorreo` (NFKC + sin acentos + minusculas, como utf8mb4_unicode_ci) en todos los limites por correo. Prueba `tests/Feature/Security/LimitesYCodigosTest.php`. Backend `6721cda`.

### BUG-397: check-email anonimo rota el codigo de activacion y reenvia la invitacion en cada llamada (RESUELTO 2026-10-24)
- **Severidad propuesta:** BAJA (prioridad C de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** POST /api/v1/auth/check-email no pide autenticacion. Para un usuario con invitation_token y sin activated_at, cada llamada rota invitation_token (lineas 51-52, antes incluso de mirar si tiene evento activo). Si tiene asistente en un evento activo, ademas encola un InvitationMail con el enlace nuevo al correo guardado. El unico limite es entry_check: 10 por minuto por texto del correo (600 por hora, 14.400 por dia a un mismo buzon) y 1500 por minuto por red.
- **Fuente:** auditoria de seguridad M0.8.1, pista #2 (`eventos-backend:auth:check-email-anonymous-invitation-rotation-resend`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.8 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: routes/api/auth.php`, `backend: app/Http/Controllers/Api/V1/AuthController.php`, `backend: app/Providers/AppServiceProvider.php`, `backend: config/auth.php`, `backend: app/Services/AuthService.php` (y mas)
- **Resuelto 2026-10-24 (M0.8.8):** check-email ya no rota el codigo en cada consulta: lo cambia solo cuando de verdad reenvia el correo, como mucho una vez cada 10 minutos (respeta BUG-363: el viejo deja de servir). Prueba `tests/Feature/Security/LimitesYCodigosTest.php`. Backend `6721cda`.

### BUG-396: El reto 2FA del panel no cuenta para el bloqueo un codigo TOTP incorrecto repetido en intervalos distintos (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA (prioridad B de la auditoria; la severidad real sale de la prueba)
- **Que pasa:** Alguien que ya tiene la contraseña de una cuenta del staff llega al reto /admin/dos-pasos/verificar. Para no contar dos veces el doble envio (envio automatico al completar 6 digitos y luego Enter), el reto guarda en la sesion una huella del ultimo codigo fallido y no cuenta un fallo igual al anterior. La huella es sha256(id|codigo): no incluye el intervalo TOTP de 30 s ni un tiempo maximo, y solo se borra con un acierto.
- **Fuente:** auditoria de seguridad M0.8.1, pista #1 (`eventos-backend/app/Filament/Auth/TwoFactorChallenge.php:verify:huella-de-codigo-fallido-sin-intervalo-totp`). Dos revisiones de codigo independientes; **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/AccesoTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo). Detalle, rastro y plan en `NEEDS-VALIDATION.md` de la corrida.
- **Cuando se arregla:** M0.8.7 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `backend: app/Filament/Auth/TwoFactorChallenge.php`, `backend: app/Services/TwoFactorService.php`, `backend: app/Support/StaffLockout.php`, `backend: app/Support/TwoFactorLogin.php`, `backend: tests/Feature/Security/StaffLockoutTest.php`
- **Resuelto 2026-10-23 (M0.8.7):** La huella del codigo repetido lleva la ventana TOTP. Prueba `VariosDelEventoTest.php`. Backend `e71162d`.

## 2026-10-22 — App movil: errores de TypeScript en `main` (3 abiertos)

> Salieron al archivar el trabajo de julio (recap, haptics, reintentos) en la rama local
> `archivo/2026-07-recap-haptics-reintentos` de eventos-app (`8176acd`): con `main` limpio `tsc` da 4 errores en 3 archivos.
> **Ya estaban anotados por Kamilo** en `PENDIENTES.md` §7 desde el 2026-07-04 (lista de 5 errores del WIP del recap);
> aqui solo reciben numero.

### BUG-394: `AttendanceCheckModal` no compila en TypeScript (`useRef` sin valor inicial) (RESUELTO 2026-10-24)
- **Severidad:** BAJA (solo tipos; en la app no cambia nada) — `useRef<ReturnType<typeof setInterval>>()` sin argumento,
  que los tipos de React 19 ya no aceptan. Ensucia `tsc` y tapa errores nuevos.
- **Arreglo:** `useRef<...>(undefined)`. **Cuando:** M0.6.1.
- **Archivos:** `eventos-app/components/ui/AttendanceCheckModal.tsx:24`
- **Resuelto 2026-10-24 (M0.6.1):** Ya estaba arreglado en eventos-app `3b845dc` (useRef con valor inicial); se cierra al verificar `tsc` limpio en M0.6.1.

### BUG-393: El banner del concurso de fotos sale sin borde en la app (RESUELTO 2026-10-24)
- **Severidad:** BAJA (visual) — `ContestBanner` lee `border` de `useTheme()`, que no existe en `ThemeTokens`: cae a
  `transparent`. Es diseño: se decide con lab que borde lleva.
- **Cuando:** M0.6.1 con decision de diseño de Kamilo.
- **Archivos:** `eventos-app/components/social/ContestBanner.tsx:25`
- **Resuelto 2026-10-24 (M0.6.1):** Lab M0.6.1 opcion A: Noir con el borde sutil de tarjeta (`surface.border`); Lux tarjeta blanca con `shadow.sm` y sin borde (decision Kamilo: Lux usa elevacion). App `d863e2f`.

### BUG-392: La insignia "reclamado" de la lista de Golden Tickets sale con el estilo del modal (RESUELTO 2026-10-24)
- **Severidad:** BAJA (visual) — en `leaderboard.tsx` los estilos `goldenClaimedBadge` y `goldenClaimedText` estan
  definidos dos veces (lista y modal); el segundo pisa al primero, asi que la lista usa el del modal (padding, borde,
  radio). Arreglarlo cambia como se ve: es diseño, con lab.
- **Cuando:** M0.6.1 con decision de diseño de Kamilo.
- **Archivos:** `eventos-app/app/(app)/leaderboard.tsx:1373-1374, 1387-1388`
- **Resuelto 2026-10-24 (M0.6.1):** Lab M0.6.1 opcion A: la lista usa su propio estilo (`goldenListClaimed*`, solo texto teal); ya no la pisa la pastilla del modal. La pantalla es isla Noir. App `d863e2f`.

## 2026-10-22 — Hallazgos del inventario del admin y de la fase 0 (17 abiertos)

> Orden de arreglo (decision Kamilo 2026-10-22, `decisiones.md`): seguridad en el bloque 0.8 al cierre de la fase 0;
> lo solo-Filament que no es de seguridad va a la lista no repetir del admin nuevo (M2.8.5). La logica que vive en
> hooks de guardar o crear de 20 paginas (no en acciones) queda descrita en `contratos/acciones-admin.md` (hallazgo 15).

### BUG-391: Secretos con valor por defecto inseguro y variables que faltan en `.env.example` (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA si pasa a produccion
- **Que pasa:** `APP_QR_SECRET` (firma QR y enlaces del operador) y los secretos internos caen a `change_this_secret_in_production` si no estan en el `.env`; 12 variables propias no estan en `.env.example`, asi que una instalacion copiada del ejemplo arranca sin ellas. En local `SOCKET_INTERNAL_SECRET` tiene ese valor.
- **Fuente:** catalogo de variables (`docs/contratos/variables.md`, M0.5.4), verificado a mano.
- **Cuando se arregla:** M0.8.5 (bloque de seguridad).
- **Archivos:** `config/app.php:166`, `config/services.php`, `.env.example`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #21 (`eventos-backend:config:qr-secret-insecure-default`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).
- **Resuelto 2026-10-23 (M0.8.5):** `config/app.php` sin valor por defecto; `App\Support\Secretos::qr()` lanza error si el secreto falta o es de ejemplo, asi que nada se firma con una clave conocida. `security:check` suma `WEBAPP_INTERNAL_SECRET`. `.env.example` trae los secretos vacios y las variables que faltaban. En local `APP_QR_SECRET` y `SOCKET_INTERNAL_SECRET` estaban con el valor de ejemplo: rotados en backend y socket (los QR estaticos ya guardados siguen valiendo; los enlaces de Mission Control viejos no). Prueba `tests/Feature/Security/SecretosSinValorPorDefectoTest.php`. Backend `2155f56`.

### BUG-390: `/dc-embed` manda `X-Frame-Options: ALLOWALL`, que no es un valor valido (RESUELTO 2026-10-23)
- **Severidad propuesta:** BAJA
- **Que pasa:** El navegador ignora el valor y aplica su comportamiento por defecto; la intencion (dejar embeber) no queda expresada. Va con `frame-ancestors` de CSP.
- **Fuente:** lectura de `routes/web.php` al mover las rutas (M0.5.2), verificado a mano.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `app/Http/Controllers/Web/DataCenterPageController.php`

- **Resuelto 2026-10-23 (M0.8.4):** el embed declara `frame-ancestors *` por CSP y SecurityHeaders ya no lo pisa con DENY (antes no se podia incrustar). Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-389: Los resultados de cualquier encuesta se ven sin token en `/display/polls/{id}` (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA
- **Que pasa:** La pagina es publica y sin firma: cambiando el numero se ven los resultados de cualquier encuesta de cualquier evento, incluidas las respuestas abiertas (texto libre de los asistentes).
- **Fuente:** lectura de `routes/web.php` al mover las rutas (M0.5.2), verificado a mano.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `app/Http/Controllers/Web/OperadorController.php` (`displayEncuesta`)
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #26 (`eventos-backend:operator-pages:public-poll-display-without-token`); prioridad sugerida B. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/PaginasYOperadorTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).

- **Resuelto 2026-10-23 (M0.8.4):** se borro `/display/polls/{id}`. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-388: El correo de prueba de las plantillas sale por el mailer por defecto, no por el SMTP de la organizacion (RESUELTO 2026-11-05 en M2.8.5, panel nuevo)
- **Severidad propuesta:** BAJA
- **Que pasa:** La prueba no usa el remitente real (`EmailService::mailerFor`): puede salir bien y el correo real fallar.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `EditEmail.php:258`
- **Visto en C# (2026-11-05, M2.8.5):** C# lo habia copiado igual (`EnviarCorreo.PruebaAsync` con `Salida(null)`).
- **Arreglado en:** C# `ce2101b`: `CorreoDePrueba` lleva el evento y la prueba elige SMTP y remitente como el envio real (el de la organizacion si esta listo y verificado; si no, el del sistema). Decision de Kamilo 2026-11-05. Filament de Plantillas ya era de solo lectura.
- **Prueba:** `EnviarCorreoTest.La_prueba_de_una_plantilla_sale_por_el_SMTP_y_el_remitente_de_la_organizacion_como_el_envio_real`. Control (por el arnes): sin el evento, sale por el del sistema y falla.

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
- **Resuelto 2026-11-03 (M2.6.1a):** `POST /events/{e}/surveys/{id}/activate` y `/close` de C# avisan `poll:new` y `poll:closed` con la forma de PollController::formatPoll; cambiar el titulo de una activa avisa `poll:updated`. Prueba: la cruzada `tests/Cruzadas/EncuestasTest` (un aviso de cada uno desde C#, ninguno desde Filament), con control. Se volvio a anotar por error como BUG-518 (duplicado).
### BUG-387: Paginas del admin sin permiso propio y sin permisos por accion (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA
- **Que pasa:** No hay Policies ni `->authorize` en ninguna accion: el acceso es por recurso completo. `LiveGameResults` y `PrizeRedemptions` no definen permiso, entra cualquier usuario del panel.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `app/Filament/Traits/HasResourcePermission.php`, paginas `LiveGameResults` y `PrizeRedemptions`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #11 (`eventos-backend:filament:pages-without-permission`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).

- **Resuelto 2026-10-23 (M0.8.4):** Resultados de juegos pide `view-analytics`, Canjes `manage-checkin`; CSV solo del evento activo. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-386: Importar asistentes: contraseña igual al telefono, invitaciones con enlace roto y archivos que no se borran (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (la contraseña)
- **Que pasa:** En modo telefono la contraseña es el telefono y la cuenta queda activada. Si el correo ya tiene cuenta activada, se manda una invitacion con un token que no se guarda (enlace roto). Corre sincrono dentro de la peticion. El archivo subido y los temporales de fotos oficiales no se borran.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `AttendeesImport.php:72-74, 76, 91-92, 131-138`, `ListAttendeeAdmins.php:95`, `EventPhotoResource.php:411-425`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #13 (`eventos-backend:import:phone-as-password`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).

- **Resuelto 2026-10-23 (M0.8.4):** se quito el modo de importar con telefono como contraseña. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-385: Secretos de webhooks a la vista en notificaciones y en un .txt (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA
- **Que pasa:** `copy_secret` muestra el secreto HMAC en una notificacion; `regenerate` muestra la llave nueva; `download_spec` escribe el secreto y la llave de entrada en un .txt descargable.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `WebhookEndpointResource.php:186, 236, 241, 269`, `WebhookApiKeyResource.php:116`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #51 (`eventos-backend:webhooks:spec-embeds-unbound-inbound-key`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StandsYNetworkingTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).

- **Resuelto 2026-10-23 (M0.8.4):** cada llave de entrada se liga a su partner (`webhook_endpoint_id`); la especificacion trae solo la suya. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-384: Webhooks: "Simular evento" manda asistentes inventados como reales; reenviar puede triplicar (RESUELTO 2026-10-23)
- **Severidad propuesta:** ALTA (datos a terceros)
- **Que pasa:** `simulate_event` marca `test` segun el modo del endpoint: a uno en modo real le llegan asistentes inventados como registros reales. `resend_failed` reenvia cada intento fallido y cada reintento crea su log (hasta 3 envios del mismo payload); no toma los fallos de red (`response_status = 0`). En `send_test`, si la conexion falla el admin ve un error en vez de "Prueba fallo".
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `WebhookDispatchService.php:24`, `WebhookEndpointResource.php:195-204, 315-336`, `DispatchWebhookJob`

- **Resuelto 2026-10-23 (M0.8.4):** Simular evento sale como prueba; Reenviar fallidos una vez por envio e incluye caidas de red. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-383: Abrir dos paginas del admin ya cambia datos (RESUELTO POR REEMPLAZO 2026-11-04: abrir Encuestas ya no crea la post-evento y abrir una solicitud de Soporte ya no la marca leida; las dos pantallas quedaron de solo lectura, M2.7.1. Antes: ABIERTO 2026-10-22)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** abrir Encuestas ya no crea la post-evento y abrir una solicitud de Soporte ya no la marca leida; las dos pantallas quedaron de solo lectura; lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** BAJA
- **Que pasa:** La lista de encuestas crea la encuesta post-evento con 3 preguntas al montarse; abrir una solicitud de soporte la pasa de `open` a `read` aunque nadie la lea.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `ListEventSurveys.php:32-53`, `EditSupportRequest.php:33-40`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
- **2026-11-02 (M2.4.6): la mitad de Soporte no se repite en el admin nuevo:** el GET de la solicitud no cambia nada; la pantalla manda `POST /read` al mostrarla (`SoporteTest.Ver_no_cambia_nada...`, con control). Falta la mitad de encuestas (M2.6.1).
### BUG-382: Activar o cerrar encuestas desde el admin no avisa por socket (RESUELTO POR REEMPLAZO 2026-11-04: Encuestas de Filament quedo de solo lectura (sin activar ni cerrar), M2.7.1. Antes: RESUELTO 2026-11-03 en M2.6.1a, admin nuevo; Filament sigue igual hasta su solo lectura en M2.7.1)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Encuestas de Filament quedo de solo lectura (sin activar ni cerrar); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA
- **Que pasa:** La API emite `poll:new` y `poll:closed`; Filament no: los asistentes no ven la encuesta hasta refrescar.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `EventSurveyResource.php:125-139`, `EditEventSurvey.php:40-56`, `Api/V1/PollController.php:104, 123`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
### BUG-381: `QuestionsRelationManager` de sesiones es codigo muerto (NO APLICA, cerrado 2026-11-05 en M2.8.5: se va con Filament)
- **Severidad propuesta:** BAJA
- **Que pasa:** 5 acciones con aviso al socket que nadie usa: no esta registrado (`getRelations()` devuelve vacio). La moderacion de preguntas vive en Mission Control.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `EventSessionResource/RelationManagers/QuestionsRelationManager.php`, `EventSessionResource.php:393-399`
- **Cierre (decision de Kamilo 2026-11-05):** no aplica al panel nuevo (no existe ahi; la moderacion de preguntas sigue en Mission Control). No se toca PHP: el archivo se va cuando se borre Filament.

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
### BUG-380: Asignar speakers a una sesion no avisa a la app ni a la webapp (CORREGIDO 2026-10-27, M2.3.2c)
- **Severidad propuesta:** MEDIA
- **Que pasa:** `speakers()->sync` cambia la tabla intermedia sin pasar por `EventSessionObserver`: nadie se entera hasta que otra cosa invalide la agenda.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `EventSessionResource.php:130`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
- **En C#:** asignar o quitar speakers (`PUT /sessions/{id}/speakers`) borra la agenda y la lista de speakers de la cache, manda la sesion con sus speakers (`session.updated`) y avisa `speakers` (M2.3.2c1, `SesionesTest` y la cruzada). Cerrado en M2.3.2c3: Filament ya no edita sesiones ni asigna speakers; la prueba de `tests/Auditoria` pasa.

### BUG-379: Muro: seis caminos para publicar u ocultar, cada uno con efectos distintos (RESUELTO POR REEMPLAZO 2026-11-04: el Muro de Filament quedo de solo lectura (sin publicar ni ocultar), M2.7.1. Antes: RESUELTO 2026-11-03 en M2.6.5a, admin nuevo; Filament sigue igual hasta su solo lectura en M2.7.1)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** el Muro de Filament quedo de solo lectura (sin publicar ni ocultar); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA
- **Que pasa:** Fila: puntos y socket, sin webapp. Masivo: puntos, sin socket ni webapp. Detalle: solo webapp. Ocultar (fila o masivo) no avisa a nadie. `WallPost` no tiene observer propio.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `WallPostResource.php:136-163, 174-175, 184-195, 222-224`, `ViewWallPost.php:23-38`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
- **RESUELTO 2026-11-03 (M2.6.5a, decidido por Kamilo):** en C# la fila, el detalle y el masivo llaman la misma funcion (`Muro.CambiarAsync`): publicar da los puntos de `wall_post` una sola vez (aunque lleguen diez a la vez), avisa `wall:post` con la forma de la API y suelta el muro de la webapp; ocultar suelta el muro de la webapp y no avisa al socket (como PHP; `wall:hidden` anotado en M3.4.1). Pruebas: `MuroTest` (C#) y la cruzada `tests/Cruzadas/MuroTest` (el detalle de Filament sin puntos queda escrito).
### BUG-378: Fotos: aprobar da resultados distintos y "aprobar seleccionadas" puede romper (RESUELTO POR REEMPLAZO 2026-11-04: Fotos de Filament quedo de solo lectura (sin aprobar, rechazar ni acciones masivas), M2.7.1. Antes: RESUELTO 2026-11-03 en M2.6.5b, admin nuevo; Filament sigue igual hasta su solo lectura en M2.7.1)
- **Cierre por reemplazo (M2.7.1, 2026-11-04):** Fotos de Filament quedo de solo lectura (sin aprobar, rechazar ni acciones masivas); lo prueba `tests/Feature/Filament/SoloLecturaEnElAdminNuevoTest`. PHP no se arregla (regla 6).
- **Severidad propuesta:** MEDIA
- **Que pasa:** Aprobar en la fila da puntos; en el detalle no. `bulk_approve` no filtra por estado y vuelve a aprobar rechazadas. Si la seleccion incluye una foto oficial (`attendee_id` nulo) llama `tryAward` con null en un `int`: TypeError.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `EventPhotoResource.php:176-179, 255-260`, `ViewEventPhoto.php:24`, `PointsService.php:120-122`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
- **RESUELTO 2026-11-03 (M2.6.5b, decidido por Kamilo):** en C# la fila, el detalle y el masivo llaman la misma funcion (`Fotos.CambiarAsync`): aprobar solo cambia una pendiente y da los puntos de `upload_photo` una vez y solo si la foto tiene autor (la oficial no rompe ni da puntos); rechazar baja una pendiente o una aprobada (antes solo el masivo bajaba una aprobada) y los puntos ya dados se quedan. Sonda 2026-11-03: `tests/Auditoria/InventarioAdminTest` sigue en rojo en Filament. Pruebas: `FotosTest` (C#) y la cruzada `tests/Cruzadas/FotosTest` (el detalle de Filament sin puntos queda escrito).
### BUG-377: "Marcar reclamado" del Golden Ticket no registra quien, no bloquea y no mira vencimiento (RESUELTO en M2.4.5c, 2026-11-01; cerrado en M2.8.5 el 2026-11-05)
- **Severidad propuesta:** MEDIA (premios)
- **Que pasa:** GoldenTicket actualiza directo; PrizeRedemptions usa `RewardService::confirm`, que guarda `confirmed_by`, bloquea la fila y revisa el vencimiento. Dos clics a la vez o un premio vencido pasan igual.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `GoldenTicketResource.php:127-130`, `PrizeRedemptions.php:108`, `RewardService.php:102-121`
- **Resuelto en (M2.4.5c, verificado en M2.8.5):** en el panel nuevo hay una sola accion de confirmar para Golden Tickets y Premios Ganados (`Premios.ConfirmarAsync`, `POST /prize-redemptions/{id}/confirm`): actualiza solo si esta sin reclamar y sin vencer (en una sola sentencia: dos clics no confirman dos veces), guarda quien confirmo y la fecha. Golden Tickets de Filament quedo de solo lectura (M2.7.1). Prueba: `GoldenTicketsTest` y la cruzada `GoldenTicketsTest`.

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
### BUG-376: Cambiar el rol de un asistente tiene reglas distintas en el admin y en la API (RESUELTO 2026-10-23)
- **Severidad propuesta:** MEDIA
- **Que pasa:** Filament ofrece `attendee` y `staff_checkin`; la API acepta `Roles::ATTENDEE_ASSIGNABLE`, que no tiene `staff_checkin` y si tiene `vendedor` y los `admin*`. Hay que confirmar quien puede subir a alguien a admin por la API.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** M0.8.4 (bloque de seguridad, cierre de la fase 0).
- **Archivos:** `AttendeeAdminResource.php:321-324`, `Support/Roles.php:60`, `Api/V1/Admin/AttendeeController.php:65`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #31 (`eventos-backend:admin-api:update-role-sub-admin-self-escalation`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).

- **Resuelto 2026-10-23 (M0.8.4):** solo el admin completo cambia roles por la API y nadie el suyo. Prueba `tests/Feature/Security/PanelAdminSeguridadTest.php`. Backend `8b99911`.
### BUG-375: Cuatro formas de mandar push "ya", cada una con otro publico (RESUELTO 2026-11-02 en el admin nuevo: M2.5.1b y M2.5.2; Filament y /api/v1/admin/.../notifications/send siguen igual hasta apagarse)
- **Arreglo (admin nuevo, decision de Kamilo 2026-11-02):** una sola audiencia para todo push de C# (`Trabajos/Push/AudienciaDelPush`: app o navegador, sus roles, sin baneados) y el anuncio carta en los tres caminos de las programadas (`EnvioDeProgramadas`). El despacho de cada minuto ya es de C# (`DespacharPushProgramadas`).
- **Prueba:** `PushProgramadasTest.cs` y la cruzada `PushProgramadasTest.php` (Enviar ahora sin la persona baneada, la carta en los tres). Controles: sin filtro de baneos, solo Expo y sin carta fallan.
- **Severidad propuesta:** MEDIA
- **Que pasa:** Filament (`sendPush`, `send_now`, `resend`) solo usa Expo (deja fuera a quien solo tiene web push) y no excluye baneados. La API excluye baneados pero tambien solo usa Expo. El job programado si incluye web push y ademas crea un anuncio; `send_now` no.
- **Fuente:** inventario de acciones del admin (`docs/contratos/acciones-admin.md`, M0.5.3), leido por un agente; **por verificar a mano**.
- **Cuando se arregla:** lista no repetir del admin nuevo, M2.8.5 (antes, si aparece un cliente antes de la semana 12).
- **Archivos:** `AnnouncementResource.php:275-276`, `ScheduledNotificationResource.php:111-112, 151-152`, `Admin/NotificationController.php:78-80`, `DispatchScheduledNotificationsJob.php:24-54`

- **CONFIRMADO con prueba 2026-10-23 (M0.8.4):** `tests/Auditoria/InventarioAdminTest.php`, en rojo. Sigue en la lista no repetir (M2.8.5).
## 2026-10-22 — Fase 0, bloque 0.4: tiempo real (3 bugs: 3 resueltos)

### BUG-374: El admin muestra los eventos de todas las organizaciones (RESUELTO 2026-10-23)
- **Severidad:** ALTA cuando haya un segundo cliente (hoy hay una sola organizacion) — `EventResource` no tiene
  `getEloquentQuery`: cualquier usuario con acceso al panel ve todos los eventos y "Trabajar en este" lo deja operar en
  cualquiera, de cualquier organizacion. Los demas recursos filtran por el evento activo, asi que el cruce entra por aqui.
- **Visto:** inventario de acciones del admin (M0.5.3), verificado a mano.
- **Arreglo:** filtrar por `organization_id` del usuario (super_admin ve todo). Agendado: M0.8.3 (bloque de seguridad).
- **Archivos:** `app/Filament/Resources/EventResource.php`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #14 (`eventos-backend:staff:global-scope-no-org-binding`); prioridad sugerida A. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/StaffYAdminApiTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).
- **Resuelto 2026-10-23 (M0.8.3):** `users.organization_id` + tabla `event_staff`; `App\Support\AccesoDelStaff` (super_admin todo, org_admin su organizacion, event_admin y moderador los asignados) en el selector de evento, el contexto por defecto, `EventResource`, el Data Center y el CSV de sesion; Staff y permisos filtra por organizacion. Prueba `tests/Feature/Security/StaffPorOrganizacionTest.php`. Migracion aplicada en la base local. Backend `4a3153f`.

### BUG-373: Banear desde el admin no saca a la persona del socket en el momento (RESUELTO 2026-10-23)
- **Severidad:** MEDIA — `AttendeeAdminResource` crea el `AttendeeBan` pero no llama `/internal/ban/enforce`, que la
  API si llama (`Admin/BanController.php:180`). El `AttendeeBan::created` del AppServiceProvider solo borra la ficha de
  auth del socket: la conexion abierta sigue (chat incluido) hasta que se reconecte.
  Ademas Filament no guarda la IP en la auditoria del ban y la push de ban sale distinta que la de la API
  (`BanController.php:68-79`).
- **Visto:** inventario M0.5.3, verificado a mano.
- **Arreglo:** que las dos puertas usen el mismo servicio de ban. Agendado: M0.8.2 (bloque de seguridad).
- **Archivos:** `app/Filament/Resources/AttendeeAdminResource.php`, `Admin/BanController.php`
- **Auditoria M0.8.1 (2026-10-23):** el camino se sostiene en dos revisiones independientes, pista #56 (`eventos-socket:ban:live-revocation-not-propagated`); prioridad sugerida B. **CONFIRMADO con prueba 2026-10-23** (`tests/Auditoria/SocketLadoLaravelTest.php`, rama `auditoria/validacion` de eventos-backend, en rojo).
- **Resuelto 2026-10-23 (M0.8.2):** `App\Services\BanService` es la unica puerta (API y panel: aviso al socket, IP en la auditoria, misma push). En el socket, `/internal/ban/enforce` publica en `socket:config` y cada proceso desconecta a los suyos. Prueba: `tests/Feature/Security/BanUnicaPuertaTest.php` y el caso de dos procesos del arnes (rojo sin el arreglo, verde con el). Backend `fe92d72`, socket `4a5bb20`.

### BUG-372: "Enviar push" de un anuncio privado se lo manda a todo el evento, con el codigo del premio (RESUELTO 2026-10-22)
- **Severidad:** CRITICA (fuga de codigos canjeables) — `AnnouncementResource::sendPush` arma la audiencia por evento y
  roles e ignora `target_attendee_id`. Los anuncios privados (premio del Golden Ticket "Tienes un premio sin reclamar.
  Codigo: XXXXXX", respuestas de soporte) salen en la misma tabla ya publicados, con el boton "Enviar push" visible.
  Un clic del staff y el codigo llega a todos los telefonos del evento; cualquiera puede reclamar el premio.
- **Visto:** inventario M0.5.3, verificado a mano (`AnnouncementResource.php:273-292`, `GoldenTicketResource.php:143`).
- **Fix (backend a23884a, decision Kamilo):** `sendPush` manda solo al destinatario cuando el anuncio es privado; cubre
  los tres botones. `PushAnuncioPrivadoTest` (falla con el codigo anterior). Suite 1.141.
- **Archivos:** `app/Filament/Resources/AnnouncementResource.php`

### BUG-395: React avisa en desarrollo por el script del tema dentro del layout (RESUELTO por BUG-565, 2026-11-24)
- **Severidad:** BAJA (aviso de consola en `next dev`, no se ve) — `Encountered a script tag while rendering React
  component`: es el script que pone `data-theme` antes de pintar para que no parpadee el tema (`src/app/[locale]/layout.tsx:69`).
  En la primera carga si corre (va en el HTML). Moverlo mal trae de vuelta el parpadeo.
- **Visto:** QA de hidratacion del BUG-358 (2026-10-22).
- **Cuando se arregla:** cuando se toque el layout; opcion `next/script` con `beforeInteractive`, probando que no
  parpadee en las dos pieles.
- **Archivos:** `eventos-web/src/app/[locale]/layout.tsx`
- **Resuelto (anotado 2026-11-25):** por BUG-565 (web `4c6dc93`): el script del tema paso a `ScriptDelTema` en los dos layouts;
  `beforeInteractive` y el archivo estatico se probaron y se descartaron. Prueba `e2e/tema.spec.ts` (4, con 2 controles).

### BUG-371: Con la suite corriendo, un pedido real del servidor local leyo la config de pruebas (ABIERTO 2026-10-22)
- **Severidad:** BAJA (solo local) — durante `./vendor/bin/pest` completo, un pedido de Mission Control por Apache dio
  500: `no such table: personal_access_tokens (Connection: sqlite, database.sqlite)` en entorno production. Alguna
  prueba deja visible a Apache una config con sqlite por un instante. No se reprodujo sin la suite.
- **Regla mientras tanto:** no correr la suite completa mientras se hace QA en vivo contra Laragon.
- **Por revisar:** que prueba escribe algo compartido (`bootstrap/cache`, `.env`, `database.sqlite`).

### BUG-370: Mission Control abre pero la API le rechaza todo desde el 2FA del staff (RESUELTO 2026-10-22)
- **Severidad:** ALTA (herramienta del operador en vivo sin datos) — `/monitor/{id}?token=` crea con `createToken` un
  token de API para un admin/organizador/moderador del evento (`routes/web.php:491`). Desde D.1 del 2FA (backend
  `83e327c`, 2026-09-27) `Sanctum::authenticateAccessTokensUsing` (`AppServiceProvider.php:104`) borra y rechaza todo
  token de quien tiene `hasPanelAccess()`. Resultado: 401 en agenda, live-config, sponsors y juegos; el token desaparece
  de la tabla. El socket si conecta y entra a las salas (chat y Q&A en vivo llegan), pero lo que va por la API no.
  `ROADMAP-SEGURIDAD-STAFF.md:165` daba a Mission Control por "fuera del candado por diseño": no se vio el token interno.
  Chat monitor y control de asistencia usan el mismo token. El display crea `display-session-{id}` igual (por revisar).
- **Visto:** QA en vivo de las 5 paginas sueltas (M0.4.3) con Playwright, 2026-10-22.
- **Fix (backend 13aa3ac, decision Kamilo opcion A):** token acotado `App\Support\TokenDeOperador`: permisos
  `operador:{mission-control|display}`, `evento:{id}`, `sesion:{id}` en vez de `*`; la regla D.1 lo deja pasar solo en
  su lista de rutas (41 de Mission Control, 2 del display) y con su evento y su sesion; afuera 401 sin borrarlo. El
  display quedo de verdad en solo lectura (antes `*` pese al comentario "read-only"). `auth/me` en la lista: el socket
  valida ahi al vencer su ficha de Redis (15 min). 5 pruebas en `TokenDeOperadorTest`; en vivo Mission Control 11/11
  respuestas 200. Suite 1.135.
- **Archivos:** `routes/web.php` (/monitor, /display/session), `app/Providers/AppServiceProvider.php`

### BUG-369: El escaneo del totem de sala esperaba un aviso al socket que nadie recibia (RESUELTO 2026-10-22)
- **Severidad:** MEDIA (rendimiento en puerta) — `RoomCheckinService` mandaba `room:occupancy` a `event:{id}:admin` dentro
  del escaneo, de forma sincrona pese al comentario "async": una consulta de ocupacion + un POST de hasta 2 s antes de
  responderle al totem. Nadie se une a esa sala; ningun totem ni el Event Pulse lo usan (el Pulse pide el aforo a la API).
- **Fix (backend f8c3cde, decision Kamilo M0.4.6):** fuera el envio y el metodo. Junto salio `agenda:updated` (alargar
  sesion), que tampoco escuchaba nadie.
- **Archivos:** `app/Services/RoomCheckinService.php`, `Admin/SessionConfigController.php`

### BUG-368: El cartel de anuncio sobre el video no salia desde julio (RESUELTO 2026-10-22)
- **Severidad:** ALTA (funcion perdida sin aviso) — `useAnnouncementOverlay` escuchaba `announcement:new`, que el socket
  dejo de emitir el 2026-07-04 (los anuncios pasaron a `data:invalidate`). El anuncio llegaba a la campana pero el
  cartel de 5 s encima de la transmision no volvio a salir. Visto al revisar los sobrantes del socket (M0.4.6).
- **Fix (eventos-web dcf4079, decision Kamilo):** el cartel sale de la misma lista que la campana (marco, sin pedidos
  extra): la pagina del stream la recibe, `router.refresh` trae el anuncio nuevo y se muestra el que no estaba al abrir.
  3 pruebas vitest. **Ojo:** el cartel solo existe en escritorio; en celular nunca estuvo.
- **Archivos:** `src/hooks/streaming/useAnnouncementOverlay.ts`, `StreamShell.tsx`, `session-stream/[id]/page.tsx`

## 2026-10-22 — Fase 0, bloque 0.3: congelar las 247 rutas (3 bugs: 3 resueltos; 1 hallazgo por verificar)

### BUG-367: El Data Center no invalida sus estadisticas al cambiar los datos (RESUELTO 2026-10-22)
- **Severidad:** BAJA — `DataCenterCacheObserver` busca `{cache.prefix}:dc:stats:{id}:*` (`eventos_:dc:stats...`), pero la
  clave real es `{REDIS_PREFIX}{cache.prefix}dc:stats...` (`eventos_database_eventos_dc:stats...`, comprobado contra el
  Redis local). El patron nunca coincide y no lanza error, asi que tampoco corre el respaldo. Las cifras quedan viejas
  hasta que vence la cache: 60 s (300 s la del mes anterior). Visto al armar el catalogo de claves (M0.4.4).
- **Fix (backend 3add5d4, decision Kamilo):** version por evento como la de modulos: `ExportService::statsKey` arma
  `dc:stats:{id}:v{ver}` y `invalidateStats` hace INCR de `dc:stats:{id}:ver`. Todas las variantes (filtros, curr30,
  prev30) quedan viejas de una, sin `KEYS`. Las metas (`saveGoal`/`deleteGoal`) usan lo mismo. Probado contra el Redis
  local (v0 -> v1) y con 3 pruebas nuevas (filtradas, metas). Las pruebas no lo veian porque corren con cache en memoria.
- **Archivos:** `app/Observers/DataCenterCacheObserver.php`, `app/Services/ExportService.php`, `DataCenterController.php`

### BUG-366: Mission Control no se entera de que termino una trivia (RESUELTO 2026-10-22)
- **Severidad:** BAJA — `public/mission-control/app.js` escucha `game:ended`, pero Laravel emite `game:finished`
  (`GameController::nextQuestion`, ultima ronda). El panel de juegos del operador no cambia al cerrar la trivia; la
  webapp y la app si (escuchan `game:finished`). Visto al armar el catalogo del socket (M0.4.1).
- **Fix (backend b060f2b, decision Kamilo):** Mission Control escucha `game:finished` (ya une `event:{id}`, la sala
  donde llega). Catalogo del socket al dia.
- **Archivos:** `eventos-backend/public/mission-control/app.js`

### BUG-365: Las pruebas de contrato usaban el Redis de desarrollo y lo que escribian pasaba a la corrida siguiente (RESUELTO 2026-10-22)
- **Severidad:** MEDIA (solo pruebas) — `join` del sorteo guarda el pool en `game:{id}:pool` (TTL 1 h) en la base 0 del
  Redis local. La segunda corrida respondia 409 "Already joined": snapshot distinto segun cuando se corriera, y llaves de
  prueba en el Redis de desarrollo.
- **Fix (backend 749d312):** `ModoContratos::redisAparte`: base 15 solo para contratos, vaciada al empezar cada prueba y en
  `/__contratos/reiniciar`. C# hace lo mismo con su Redis en el reinicio.
- **Archivos:** `app/Support/ModoContratos.php`, `tests/Pest.php`

### BUG-364: En las pruebas de contrato los pasos de un flujo corrian todos como la primera persona (RESUELTO 2026-10-22)
- **Severidad:** ALTA (solo pruebas) — en modo interno el guard de Sanctum guarda al primer usuario autenticado de la
  prueba y no vuelve a leer el bearer: en un flujo dario → ana → fabio, ana y fabio eran dario. Contra un servidor (PHP o
  C#) no pasa. Revisado: ningun snapshot congelado cambio al corregirlo; lo destapo el sorteo con gente (M0.3.11).
- **Fix (backend 749d312):** `app('auth')->forgetGuards()` antes de cada peticion interna en `Apoyo::pedir`.
- **Archivos:** `tests/Contratos/Apoyo.php`

### BUG-363: `check-email` le entregaba el codigo de activacion de una cuenta importada a quien escribiera el correo (RESUELTO 2026-10-22)
- **Severidad:** CRITICA — persona importada por CSV y sin activar: cualquiera que supiera su correo recibia el
  `invitation_token` en la respuesta y podia ponerle su propia contraseña. Solo lo frenaba el dato de verificacion
  (cedula) si el evento lo tenia configurado (fix parcial de abril, 1198cae).
- **Fix (backend 80aef0b, decision Kamilo):** la respuesta ya no trae el codigo: `{status: pending_activation, email_sent}`;
  el codigo viaja solo en el correo (enlace `/join/{token}` que abre la app). La app ya manejaba el caso sin codigo.
- **Archivos:** `app/Http/Controllers/Api/V1/AuthController.php`, `tests/Feature/Auth/ActivacionImportadoTest.php`

### BUG-362: El correo de acceso del registro publico no llegaba nunca (RESUELTO 2026-10-22)
- **Severidad:** CRITICA — `WelcomeAccessMail` hereda de `WelcomeMail`, que guardaba la persona como `private`. Al
  serializar para la cola, `SerializesModels` solo ve las propiedades que la clase hija alcanza, asi que la persona se
  perdia y el job fallaba al salir de Redis. En produccion: registro OK, correo nunca enviado. Desde 7d46d5c (2026-10-12).
  Se vio porque con la cola sincrona de las pruebas de contrato el registro respondia 500.
- **Fix (backend 90e61f8):** `protected readonly` en `WelcomeMail`; prueba de regresion que serializa y vuelve.
- **Archivos:** `app/Mail/WelcomeMail.php`, `tests/Feature/Emails/WelcomeAccessMailTest.php`

### Sin numero: `GET events/{id}/documents/zip` devolvia `generated_at` siempre null (RESUELTO 2026-10-22)
- Faltaba el cast `datetime` de `documents_zip_generated_at`; `optional()` sobre un string devolvia null en silencio.
  Fix en backend 90e61f8 (`app/Models/Event.php`).

### Hallazgo por verificar: 22 columnas con `useCurrent()` toman la hora de la base, no la de la app
- Si el MySQL de produccion no esta en hora de Bogota, esas fechas (votos, historias, ediciones de leads, QR...) quedan
  corridas 5 horas. Se verifica en M1.2.5 (roadmap de la migracion).

## 2026-10-21 — Fase 0 de la migracion a .NET, bloques 0.1 y 0.2 (5 bugs: 5 resueltos)

### BUG-360: Laravel 12 tira el token CSRF al hacer login y la activacion del 2FA volvia a dar 419 (RESUELTO 2026-10-21)
- **Severidad:** ALTA — Al subir a Laravel 12 (backend dac3429), `SessionGuard::login()` paso de `migrate(true)` a
  `regenerate(true)`, que ademas regenera el token CSRF. La pagina de activacion del 2FA sigue abierta con el token viejo
  y el primer clic daba 419 "This page has expired": la misma regresion del QA del 2026-09-26, que el test
  `TwoFactorLoginTest > conserva el token CSRF` cazo al correr la suite completa.
- **Fix (backend dac3429):** `TwoFactorLogin::complete()` guarda el token antes de `login()` y lo vuelve a poner. El id
  de sesion si cambia (la fijacion de sesion sigue cubierta).
- **Archivos:** `app/Support/TwoFactorLogin.php`

### BUG-361: La ruta de "lo mio" se tragaba `GET /events/support/mine` y respondia 500 (RESUELTO 2026-10-21)
- **Severidad:** ALTA — `Route::get('/{eventId}/mine')` (85fd4c0, B3.9 del 2026-10-21) se registraba antes que
  `/support/mine`, asi que `{eventId}` tomaba el valor "support" y `LoMioController::index(int $eventId)` reventaba con
  TypeError. Seis tests de `SupportRequestTest` lo mostraron; en produccion la pantalla de soporte habria quedado sin
  "mis consultas".
- **Fix (backend dac3429):** `->whereNumber('eventId')` en la ruta de lo mio.
- **Archivos:** `routes/api/events.php`

### BUG-344, BUG-347 y BUG-348 (RESUELTOS 2026-10-21, ver sus entradas del 2026-09-13)
- BUG-344: `tests/TestCase::refreshApplication()` aborta con mensaje claro si la configuracion esta cacheada o la
  conexion no es sqlite, antes de que `RefreshDatabase` toque nada (backend dac3429). Probado con `config:cache`.
- BUG-347: `Http::preventStrayRequests()` + fake que contesta 200 solo a los POST hacia el socket, la webapp y exp.host;
  las lecturas las fakea cada test (backend 4cedb3e). Suite completa sin variables de entorno: 1.122 pasan en 153 s
  (antes 30 min con el socket apagado).
- BUG-348: el test prueba que la cache de stats se sirve mientras nada cambia y que un asistente nuevo la invalida de
  inmediato (backend 4cedb3e).

## 2026-10-18 — Navegacion inmediata y agenda/social livianas (4 bugs: 2 resueltos, 2 abiertos)

### BUG-357: La transicion de cambio de modulo mueve toda la tarjeta y encima los titulos (RESUELTO 2026-10-21)
- **Fix (eventos-web `f9e6bfc`, letra A "Relevo" de `design/features/navigation/lab-transicion-contenido.html`):**
  `CanvasCard` envuelve lo de adentro en `.canvas-card-contenido` (`view-transition-name: contenido`); la foto del
  wrapper `modulo` (marco incluido) no se anima; lo viejo se apaga en 120 ms y recien ahi entra lo nuevo (zoom 2%,
  395 ms). En celular, sin tarjeta, la misma secuencia sobre la caja `modulo`. Verificado con Playwright en produccion
  local leyendo `getAnimations()` en `startViewTransition().ready`: escritorio solo anima `contenido`, celular solo
  `modulo`, siempre en secuencia.
- **Texto original (2026-10-18):**
- **Severidad:** MEDIA (visual, lo vio Kamilo) — `TransicionModulo` (View Transitions) fotografia el wrapper completo:
  marco y fondo de la tarjeta hacen zoom, y lo viejo (150 ms) se apaga mientras lo nuevo (300 ms) ya aparece, asi que los
  titulos se cruzan. **Fix revisado sin escribir:** `view-transition-name` solo en un contenedor interno del contenido
  (`CanvasCard` envuelve sus hijos en un div 100%x100%; en celular las pantallas son `.m-screen` con `display: contents`,
  hay que darles caja), grupo `modulo` sin animacion para que el marco quede quieto, y fade through en secuencia (salida
  ~100 ms, entrada despues). Alternativa si no convence: quitar la transicion (corte).
- **Archivos:** `eventos-web/src/components/shell/TransicionModulo.tsx`, `src/app/globals.css`, `src/components/shell/CanvasCard.tsx`

### BUG-358: Error de hidratacion de React #418 en la webapp de produccion (RESUELTO 2026-10-22)
- **Severidad:** BAJA por ahora — dos `Minified React error #418` (texto distinto entre servidor y navegador) en la consola
  de `localhost:3000` (build de produccion) mientras se median pantallas. Sin causa ubicada; sospecha: horas o fechas
  calculadas distinto en servidor y navegador. Reproducir con `next dev` para ver el componente.
- **Causa (2026-10-22, reproducido con `next dev` + Playwright):** la sospecha era correcta. En home y agenda,
  `HappeningNowM` daba "Coming Up 08:00 a. m." con un espacio fino (U+202F) en un lado y normal en el otro, y sin locale
  fijo. 11 componentes formateaban la hora por su cuenta; el formateador comun `lib/format/time.ts` (que ya normalizaba)
  solo lo usaban 3.
- **Fix (eventos-web `2ff14a6`):** todas las horas pasan por `formatLocalTime` (mismas opciones, el texto visible no
  cambia); contadores de asistentes con `es-CO` fijo. `tests/lib/formatoHoras.test.ts` falla si alguien vuelve a usar
  `toLocaleTimeString` fuera de `lib/format/time.ts`. 9 pantallas sin error en escritorio y 5 en telefono. Vitest 688.

### BUG-359: Falta `mobileNav` en `messages/pt.json` (RESUELTO 2026-10-22)
- **Severidad:** BAJA — `pnpm build` imprime `MISSING_MESSAGE: mobileNav (pt)`: la barra movil en portugues sale sin textos.
  Ya venia de antes. **Fix:** copiar la seccion de `es.json` y traducir.
- **Fix (eventos-web `9dab432`):** tambien faltaba `mobileShell` (3 textos de "muy pronto"). 9 textos traducidos con el
  estilo de `pt.json`. `tests/lib/mensajes.test.ts` falla si a `en` o `pt` les falta o sobra un texto frente a `es`.

### BUG-356: La huella del token era un hash de 32 bits y ahora guarda la sesion (RESUELTO)
- **Severidad:** ALTA en cuanto la sesion (`/auth/me`) paso a memoria del servidor — con 32 bits y 5.000 asistentes la
  probabilidad de que dos tokens compartan huella era ~0,3% por evento, y una persona habria visto la sesion de otra.
- **Fix (webapp `368fe81`):** `huellaDeSesion` con SHA-256 (128 bits); la sesion se suelta en cualquier escritura con el
  token (`apiFetch`). Test del marco ajustado.
- **Archivos:** `eventos-web/src/lib/serverCache.ts`, `src/lib/auth.ts`, `src/lib/api.ts`

## 2026-10-16 — Bugs de riesgo para producción (3 resueltos)

### BUG-354: Horas de la webapp corridas 5 h en un servidor en UTC (RESUELTO)
- **Severidad:** ALTA — ~25 partes formatean fechas con la zona del proceso (`toLocaleTimeString` sin `timeZone`, `getHours`, agrupar la agenda por dia). En un servidor en UTC el HTML sale 5 h corrido frente al celular en Bogota y React reporta error de hidratacion.
- **Fix (eventos-web 95f52ca):** `instrumentation.ts` fija `TZ=America/Bogota` al arrancar si el despliegue no define otra. Pendiente para eventos en otra zona: formatear con la zona del evento.
- **Archivos:** `instrumentation.ts`, `tests/lib/zonaHoraria.test.ts`

### BUG-355: Rutas de cuenta sin limite de intentos (RESUELTO)
- **Severidad:** MEDIA — `/register`, `/forgot-password`, `/activate` y `/reset-password` no tenian throttle propio: se podian usar miles de veces para mandar correos o gastar el cupo de Resend.
- **Fix (backend):** limitadores `cuenta_correo` (5/h por correo, 600/h por red) y `cuenta_enlace` (10/h por enlace o correo, 300/min por red), umbrales en `config/auth.php` puerta. `LimitesDeCuentaTest` 5/5.
- **Archivos:** `app/Providers/AppServiceProvider.php`, `routes/api/auth.php`, `config/auth.php`

## 2026-09-29 — Cierre del 2FA del staff, S.4 a S.8 (5 bugs, todos resueltos)

> Contexto: `ROADMAP-SEGURIDAD-STAFF.md` 25/26. Todos cazados en QA vivo con
> Chrome o al implementar, y cada uno con test o medicion. Backend `217bc95`.

### BUG-353: "Copiar" no copiaba nada en el entorno local (RESUELTO)
- **Severidad:** MEDIA — En `http://*.test` no existe `navigator.clipboard` (contexto no seguro): el boton "Copiar" de los codigos de recuperacion y el de la clave del 2FA fallaban en silencio. **Fix:** respaldo con `textarea` + `execCommand("copy")` en la activacion y en "Seguridad de tu cuenta".
- **Archivos:** `resources/views/filament/auth/two-factor-setup.blade.php`, `resources/views/filament/pages/account-security.blade.php`

### BUG-352: La activacion del 2FA no era responsive y obligaba a hacer scroll (RESUELTO)
- **Severidad:** MEDIA (QA de Kamilo) — La tarjeta media ~850 px: 245 px de scroll en un portatil 1366x768 y 286 px en celular. Ademas la fuente monoespaciada caia en la del sistema en Windows. **Fix:** activacion v2 (dos columnas en portatil, clave primero en celular, `--lum-fm` JetBrains Mono, una sola escala de espacios). Lab: `design/features/admin-2fa/lab-2fa-activacion-v2.html`. Medido en la pagina real: 0 px de scroll en los tres tamaños.
- **Archivos:** `resources/css/filament/admin/theme.css`, `resources/views/filament/auth/two-factor-setup.blade.php`, `app/Filament/Auth/TwoFactorSetup.php`

### BUG-351: Restos de otra cuenta en la sesion expulsaban a quien acababa de entrar (RESUELTO)
- **Severidad:** ALTA — Si una cuenta se eliminaba con el admin abierto, su huella de contraseña quedaba en la sesion del navegador. La siguiente persona que entraba en ese navegador pasaba el 2FA y `AuthenticateSession` la expulsaba en su primer clic (huella vieja contra contraseña nueva). El segundo intento si funcionaba. **Fix:** `TwoFactorLogin::complete()` escribe la huella de quien entra. Test de regresion que falla sin el fix.
- **Archivos:** `app/Support/TwoFactorLogin.php`, `tests/Feature/Security/TwoFactorLoginTest.php`

### BUG-350: Una cuenta desactivada seguia entrando al admin (RESUELTO)
- **Severidad:** CRITICA (seguridad, previo a esta sesion) — `User::canAccessPanel()` solo miraba el rol y el login de Filament no revisa `is_active`: apagar "Cuenta activa" no sacaba a nadie. **Fix:** `canAccessPanel` exige `is_active !== false` (Filament lo revisa en el login y en cada peticion) y desactivar cierra sus sesiones y quita la confianza de sus equipos. Verificado en vivo con una sesion real en Redis.
- **Archivos:** `app/Models/User.php`, `tests/Feature/Security/StaffSessionTest.php`

### BUG-349: El doble envio del codigo tapaba los codigos de recuperacion recien generados (RESUELTO)
- **Severidad:** ALTA — El campo del codigo se envia solo al completar 6 digitos; si la persona ademas presionaba Enter llegaba un segundo envio con el mismo codigo, que salia "ya se uso", y el error tapaba los codigos nuevos: los viejos ya muertos y los nuevos sin ver. **Fix:** con codigos en pantalla el segundo envio no hace nada; en el reto, el mismo codigo incorrecto repetido cuenta una sola vez para el bloqueo. Tests de regresion.
- **Archivos:** `app/Filament/Pages/AccountSecurity.php`, `app/Filament/Auth/TwoFactorChallenge.php`

## 2026-09-13 — Auditoria de infraestructura + plan noviembre B1.1/B1.2 (10 bugs: 8 resueltos, 2 abiertos: BUG-345 va en B3.1, BUG-346 resuelto)

> Contexto: posible cliente en noviembre, evento de 5.000 personas. Plan en
> `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` "PLAN DE TRABAJO — EVENTO DE NOVIEMBRE".
> Sin commit al registrar (esperando confirmacion de Kamilo).

### BUG-348: El test "stats are cached for 60s" del Data Center espera un comportamiento que se cambio a proposito en abril (RESUELTO 2026-10-21, backend 4cedb3e)
- **Severidad:** BAJA (test desactualizado, el codigo esta bien) — Es el unico fallo de la suite completa del 2026-09-13 (887 pasan, 1 falla). El test pide las estadisticas, crea un asistente y espera que la segunda consulta devuelva el valor viejo en cache (`registered = 0`); recibe 1. Falla siempre, con cache `array` y con `file`. **Causa:** `DataCenterCacheObserver` borra `dc:stats:{eventId}:*` al crear, actualizar o borrar los modelos del Data Center (registrado en `AppServiceProvider.php:95`). Lo agrego el commit `f6111e6` del 2026-04-25, posterior al commit del test (`07796dc`, mismo dia). La cache de 60 s ahora solo aplica mientras los datos no cambian, que es lo correcto para el organizador.
- **Ajeno a B1.1/B1.2:** ninguno de los archivos de ese cambio toca Data Center, observers, asistentes ni cache.
- **Fix pendiente:** reescribir el test para que pruebe lo que el codigo promete: dos consultas seguidas sin cambios devuelven el valor en cache, y un asistente nuevo invalida la cache y se ve de inmediato.
- **Archivos:** `tests/Feature/DataCenter/DataCenterApiTest.php:76`
### BUG-347: Los tests llaman al servidor de sockets real y la suite completa tarda horas (RESUELTO 2026-10-21, backend 4cedb3e)
- **Severidad:** ALTA (confiabilidad de la suite) — Controladores, servicios y observers avisan al socket con `Http::post` a `SOCKET_SERVER_URL` (`InvalidationService`, `CheckinService`, `GameService`, `WallController`, `PollController` y otros). Ningun test usa `Http::fake()` ni `Http::preventStrayRequests()`. En Windows un puerto cerrado de localhost no rechaza la conexion: espera el tiempo completo, medido en 2,00 s. Con el socket apagado, la suite completa (unos 950 tests en 87 archivos) corrio 29 minutos con 37 s de CPU sin terminar y se detuvo a mano. El resultado de la suite depende de si el socket esta prendido en la maquina.
- **Tambien la webapp:** `InvalidationService` avisa a la webapp local (`WEBAPP_INTERNAL_URLS`, por defecto `http://127.0.0.1:3000`) para soltar su cache del marco, con 1 s de espera por llamada. Con la webapp apagada, los tests unitarios de rate limit tardaban 1-2 s cada uno.
- **Mitigacion usada el 2026-09-13 para validar B1.1/B1.2:** correr Pest con `SOCKET_SERVER_URL=http://0.0.0.0:1` y `WEBAPP_INTERNAL_URLS=http://0.0.0.0:1`: en Windows esa direccion falla en 1 ms en vez de esperar.
- **Fix pendiente:** `Http::preventStrayRequests()` + fake de las rutas `/internal/*` del socket y de la webapp en `tests/TestCase.php`, y revisar los tests que hoy asumen la llamada real.
- **Archivos:** `tests/TestCase.php` (pendiente)

### BUG-346: Avisar al socket la configuracion de una sesion no tiene tiempo de espera propio (RESUELTO 2026-10-16)
- **Severidad:** ALTA — `SessionConfigController::emitConfigUpdate` usa `Http::post(...)` sin `timeout()`. Todas las demas llamadas internas al socket usan `Http::timeout(2)`. Sin tiempo propio aplica el de Laravel (`connect_timeout` 10 s en `PendingRequest`). **En produccion, si el nodo de sockets se cae, cada cambio de configuracion de sesion bloquea un proceso PHP-FPM hasta 10 s**, y con varios moderadores cambiando la configuracion en vivo se come los procesos de la API. En tests, las 17 peticiones que cambian configuracion en `SessionConfigTest` suman minutos.
- **Fix aplicado (backend a20df92):** `Http::timeout(2)` como el resto; los 3 jobs de push a Expo con `timeout(10)`. `tests/Unit/HttpTimeoutTest.php` falla si cualquier `Http::` de `app/` no define timeout.
- **Archivos:** `app/Http/Controllers/Api/V1/Admin/SessionConfigController.php:495`
### BUG-345: El correo no controla su ritmo frente al limite de Resend (ABIERTO → plan B3.1)
- **Severidad:** ALTA — Resend permite 10 peticiones por segundo por equipo (docs de Resend, ampliable por solicitud). `SendEmailJob` no limita el ritmo: solo `tries = 3` y `backoff = 60`. Con 5.000 invitaciones, o 5.000 personas pidiendo enlace de acceso al abrir puertas, los envios que choquen con el limite se reintentan tres veces y se pierden.
- **Fix previsto:** cola limitada por debajo del techo, enlaces de acceso con prioridad sobre invitaciones, reintentos que no pierdan correos y pedir ampliacion a Resend. Item B3.1 del plan de noviembre.
- **Archivos:** `app/Jobs/SendEmailJob.php`

### BUG-344: Pest con la configuracion cacheada corre contra la base MySQL de desarrollo (RESUELTO 2026-10-21, backend dac3429)
- **Severidad:** ALTA (riesgo de perdida de datos) — Con `bootstrap/cache/config.php` presente (lo deja `DEMO-BUILD.bat` via `artisan optimize`), Laravel ignora los `<env>` de `phpunit.xml` y los tests usan `eventos_db` en MySQL. El 2026-09-13 fallaron 53 tests con "connection refused" porque MySQL estaba apagado. **Con MySQL encendido, `RefreshDatabase` habria migrado de cero la base de desarrollo.**
- **Mitigacion aplicada:** `php artisan config:clear` antes de testear + memoria `feedback_tests_config_cache`.
- **Fix pendiente:** guarda en `tests/TestCase.php` que aborte si la conexion no es `sqlite` o si existe la cache de configuracion.
- **Archivos:** `tests/TestCase.php` (pendiente)

### BUG-343: El chequeo nuevo de staff lanzaba excepcion sin roles y se saltaba la revision del evento demo (RESUELTO antes de commit)
- **Severidad:** ALTA — El chequeo de staff con clave "password" usaba `User::role(Roles::PANEL_ACCESS)`, que lanza excepcion si los roles no existen. El `catch` la convertia en advertencia y el chequeo del evento demo, que viene despues, nunca corria: una base sin roles con el evento demo pasaba en verde. Cazado por el test "security:check fails when the demo event exists".
- **Fix:** `User::whereHas('roles', fn ($q) => $q->whereIn('name', Roles::PANEL_ACCESS))`, que no lanza.
- **Archivos:** `app/Console/Commands/SecurityCheckCommand.php`

### BUG-342: La base de tests rechazaba las plantillas de correo de acceso y de recap (RESUELTO)
- **Severidad:** MEDIA (solo entorno de tests) — Los tipos `magic_link` y `recap_ready` se agregan con `ALTER TABLE ... MODIFY ENUM` en las migraciones `2026_04_26_120003` y `2026_05_02_031313`, que solo corren en MySQL. En SQLite la columna quedaba con la lista original y el CHECK rechazaba esas plantillas (`CHECK constraint failed: type`). Ningun test sembraba esas plantillas, por eso nunca aparecio.
- **Fix:** los dos tipos declarados tambien en la migracion original, en `email_templates.type` y `email_logs.type`. En MySQL los ALTER posteriores reescriben el mismo ENUM.
- **Archivos:** `database/migrations/2026_04_05_000001_create_email_templates_table.php`

### BUG-341: En una base sin eventos el admin abria un Escritorio vacio en vez del wizard (RESUELTO)
- **Severidad:** MEDIA — `SetFilamentEventContext` deja el contexto vacio si no hay eventos, y el Escritorio salia sin evento ni tareas. En un servidor nuevo, lo primero que hay que hacer es crear el evento.
- **Fix:** `Dashboard::mount()` redirige al wizard de crear evento cuando no existe ningun evento. Tests `PrimerIngresoWizardTest` (2).
- **Archivos:** `app/Filament/Pages/Dashboard.php`, `tests/Feature/Admin/PrimerIngresoWizardTest.php`

### BUG-340: `security:check` dejaba pasar el demo y la cuenta de prueba (RESUELTO)
- **Severidad:** ALTA — El chequeo revisaba APP_DEBUG y claves de BD, Redis y secretos, pero no la base: un servidor con `superadmin@eventos.test` / `password` y el evento demo salia en verde.
- **Fix:** tres chequeos criticos nuevos: usuarios `@eventos.test`, staff con acceso al panel con clave "password" (solo staff, para no revisar miles de claves con bcrypt) y el evento demo `summit-empresarial-2026` (advertencia en vez de error si `EVENTOS_DEMO=true`). 4 tests nuevos.
- **Archivos:** `app/Console/Commands/SecurityCheckCommand.php`, `tests/Feature/Security/SecurityCheckCommandTest.php`

### BUG-339: Un servidor nuevo quedaba con el demo entero y un superadmin con clave "password" (RESUELTO)
- **Severidad:** CRITICA (seguridad) — `deploy.sh` corria `php artisan db:seed --force`, y `DatabaseSeeder` siembra el evento demo, asistentes, fotos y `UserSeeder` crea `superadmin@eventos.test` con clave `password`. Cualquier cliente montado con el script habria recibido eso.
- **Fix:** `SistemaSeeder` con solo lo global (roles, plantillas de modulos y de correo); comando `php artisan eventos:instalar` (organizacion + sistema + superadmin con clave generada mostrada una vez, se niega si la base tiene datos); `DatabaseSeeder` se niega en produccion salvo `EVENTOS_DEMO=true`; `deploy.sh` y `COMO-VOLVER.md` usan la instalacion. Verificado sobre una base real: 1 organizacion, 1 usuario, 8 roles, 24 plantillas de modulos, 30 de correo, 0 eventos. 6 tests nuevos.
- **Archivos:** `app/Console/Commands/InstalarCommand.php`, `database/seeders/SistemaSeeder.php`, `database/seeders/DatabaseSeeder.php`, `config/app.php`, `.env.production.example`, `tests/Feature/Security/InstalarCommandTest.php`, `docs/infra/deploy.sh`, `docs/infra/COMO-VOLVER.md`

## 2026-06-21 — Sesion DaVinci W.7 Sponsors completo (4 bugs)

### BUG-338: Polish visuales W.7 — 4 issues agrupados (RESUELTO)
- **Severidad:** MEDIA — Detectados en testing live del Wall + DetailPanel:
  1. **Halo accent en hover Platinum** rompia con eventos cuya `primary_color` es rojo/coral (cliente real lo verifico — "outline rojo del accent sobra"). Bug visual coherencia tema.
  2. **Elevacion Noir desaparecia durante living shuffle** porque solo estaba definida en `:hover`. Cuando las cards se reordenan cada 7s, el mouse deja de hovear y volvian a estado plano momentaneamente.
  3. **Heart pop animation CSS vanilla** se veia cortada/forzada (keyframes `sp-heart-pop` 360ms con 3 keyframes scale 1→1.3→1). Usuario reporto "se ve toda forzada y cortada no se ve natural".
  4. **Toast `+puntos por visitar` inline en el hero del detail** violaba el patron lumina del proyecto (todos los toasts viven top-center, 1 a la vez). Tambien aparecia siempre aunque el usuario ya hubiera visitado (ver BUG-337).
- **Fix:**
  1. Removido halo accent. Reemplazado por `box-shadow: 0 8px 20px -8px rgba(0,0,0,0.55)` neutral en Noir (sin tinte de color del cliente).
  2. Shadow base aplicada en estado reposo (no solo hover) — ahora la elevacion sobrevive al shuffle aunque el mouse se pierda del target.
  3. CSS keyframes removidas. Reemplazadas por framer-motion `AnimatePresence` con `key={isFavorite-tick}` que fuerza remount + spring damping 10 stiffness 380 mass 0.6 fresh en cada toggle. Tambien `whileTap` scale 0.88 spring.
  4. Toast movido a `lumina.success({message: "+N puntos por visitar"})` top-center. Hero quedo limpio sin floating toast inline.
- **Archivos:** `sponsors.css` (shadows + remove `.sp-heart-pop` keyframes), `SponsorHero.tsx` (motion.button + AnimatePresence), `SponsorDetailPanel.tsx` (lumina call), removidos halo accent + transition transform CSS para no chocar con framer-motion `layout`
- **Aprendizaje:** **Cuando un elemento usa framer-motion `layout` (shuffle smooth), NO aplicar tambien CSS `transition: transform` — chocan**. Ademas, **animaciones de UX micro (heart pop, badge pulse) deben ir en framer-motion, no en CSS keyframes vanilla** — el spring physics da naturalidad que los keyframes con 3 puntos no logran. CSS keyframes solo para animaciones de carga decorativas (skeleton shimmer).

### BUG-337: visitStand devolvia visit_points sin distinguir si tryAward otorgo (UI mostraba toast falso) (RESUELTO)
- **Severidad:** ALTA — `GamificationController::visitStand` siempre devolvia `visit_points: $sponsor->visit_points`, sin importar si `PointsService::tryAward` efectivamente otorgo puntos. tryAward es idempotente: retorna `null` si el usuario ya visito ese sponsor antes, si gamification esta deshabilitada para la accion `visit_stand`, o si el role del attendee no permite recibir esa accion. **El cliente webapp W.7 mostraba toast `+50 puntos por visitar` cada vez que el usuario abria el detail del mismo sponsor**, aunque ya hubiera recibido los puntos en una visita anterior. UX enganosa — el cliente crei que ganaba puntos cuando no.
- **Fix:** `visitStand` ahora captura el return de `tryAward` (PointsLog o null) y devuelve `points_awarded: int` (0 si null). Cliente solo muestra toast si `points_awarded > 0`. `VisitStandResponse` type frontend tambien agrega el campo.
- **Archivos:** `GamificationController.php` (capture log + return points_awarded), `lib/types/sponsor.ts` (type), `SponsorDetailPanel.tsx` (condicional toast)
- **Aprendizaje:** **Endpoints gamificados que llaman a `tryAward` deben SIEMPRE exponer si efectivamente otorgaron puntos**, no solo el valor configurado. Aplicable a futuros endpoints: rate_session, ask_question, wall_post, vote_poll, etc. tryAward es idempotente por diseno — la respuesta del controller tiene que reflejarlo.

### BUG-336: SponsorResource no exponia trivia_enabled / passport_enabled / visit_points (RESUELTO)
- **Severidad:** MEDIA — Gap del SponsorResource backend: los 3 campos del Sponsor model (`trivia_enabled`, `passport_enabled`, `visit_points`) NO estaban en el toArray. El cliente webapp W.7 los necesita para:
  1. Mostrar badges pasaporte/trivia en las cards del wall ANTES de pegar visit-stand
  2. Decidir si renderizar el panel trivia condicional
  3. Mostrar el valor de visit_points en el toast/UI
  Si el cliente solo se entera de la trivia AL pegar visit-stand, hay un delay UX evidente.
- **Fix:** Agregados los 3 campos al `SponsorResource::toArray` (boolean casts + int cast para visit_points).
- **Archivos:** `app/Http/Resources/V1/SponsorResource.php` (+3 lineas)
- **Aprendizaje:** Antes de implementar el cliente de cualquier feature gamificado, verificar que el Resource expone TODOS los flags de la entidad. Pequeño gap = trabajo de re-fetch innecesario en cliente.

### BUG-335: next-themes 0.4.6 incompatible Next 16 + React 19 ("Encountered a script tag") (RESUELTO)
- **Severidad:** ALTA — `next-themes 0.4.6` inyecta su script anti-FOUC adentro del cliente component (ThemeProvider) con `<script dangerouslySetInnerHTML>`. React 19 + Next 16 Turbopack lo flagea como error de runtime: *"Encountered a script tag while rendering React component. Scripts inside React components are never executed when rendering on the client."* Bug abierto upstream sin fix: issues #385 (Mar 19, 2026) y #387 (Mar 24, 2026), ambos `open + bug + triage`. Sin ETA del mantainer.
- **Fix:** Reemplazo total de next-themes con provider propio en `src/components/providers/ThemeProvider.tsx` (~60 lineas). API minima compatible: `useTheme()` retorna `{theme, resolvedTheme, setTheme}`. Script anti-FOUC inline en `<head>` del LocaleLayout server component (donde si es safe). Actualizado 4 consumers (ThemeToggle, ThemeTogglePill, EventThemeProvider, sonner) cambiando solo el import.
- **Archivos:** `src/app/[locale]/layout.tsx` (script inline en head), `src/components/providers/ThemeProvider.tsx` (rewrite), 4 consumers (cambio import)
- **Aprendizaje:** **Para dependencias que injectan scripts blocking (anti-FOUC, theme detection, analytics critico), preferir provider propio cuando el package tiene bugs upstream sin fix activo**. 60 lineas con context propio es trivial; debugging un bug de tercero puede costar dias. next-themes queda en package.json sin desinstalar por si hay uso indirecto en otra parte de la build.

---

## 2026-06-20 — Sesion DaVinci pulido social + responsive (6 bugs)

### BUG-334: React key warning en BlockedRow (RESUELTO)
- **Severidad:** MEDIA — `SolicitudesView.tsx` linea 136: `<BlockedRow key={item.id} ...>` con `item.id` undefined porque `fetchBlockedAttendees` se tipo como `AttendeeListItem[]` (que tiene `id`), pero el backend `/me/blocked` devuelve shape `BlockedItem` (con `attendee_id` + `blocked_at`, NO `id`). Todos los rows tenian key=undefined → warning React "Each child should have a unique key prop"
- **Fix:** `lib/social.ts` cambio tipo `AttendeeListItem[]` → `BlockedItem[]`. Propagado a `SocialView.tsx` (state `blocked` tipado correcto, handler `handleUnblock` usa `attendee_id`, `handleBlocked` construye BlockedItem con shape correcto + timestamp local optimistic). `SolicitudesView.tsx` props + `BlockedRow` con `key={item.attendee_id}`
- **Archivos:** `eventos-web/src/lib/social.ts`, `src/components/app/social/SocialView.tsx`, `src/components/app/social/SolicitudesView.tsx`

### BUG-333: Skeleton AttendeeProfilePanel v1 sobreprometia (RESUELTO)
- **Severidad:** BAJA — v1 del skeleton renderizaba 3 secciones estructuradas (titulo "Sobre" + 3 lineas + titulo "Intereses" + 5 chips + titulo "Asistira a" + 2 cards). Las secciones reales son CONDICIONALES (`profile.bio?`, `profile.interests.length>0?`, `profile.sessions.length>0?`). Para attendees sin bio/intereses/sesiones, el usuario veia el skeleton elaborado → cargaba → todo desaparecia. Mismatch visual confuso
- **Fix:** v2 neutro — 1 titulo chico + 3 lineas tipo bio sin titulos especificos. Honesto: "viene mas info" sin promesa de estructura. Borrado CSS auxiliar `.sn-pp-sk-*` (chips, sessions, section)
- **Archivos:** `eventos-web/src/components/app/social/AttendeeProfilePanel.tsx`, `src/components/app/social/social.css`

### BUG-332: Boton outline en Lux se veia lavado (RESUELTO)
- **Severidad:** MEDIA — Despues del fix de prominencia (BUG-330 bajamos a outline ghost), el `.sn-pp-btn.primary` usaba `color: var(--slate-light)` y borde con color-mix de slate. `--slate-light` es el MISMO hex en Noir y Lux (token independiente del tema). En Lux (fondo claro #f6f8fa) el slate-light quedaba poco contrastado, casi invisible. Usuario reporto "en lux se ve pesimo"
- **Fix:** Cambio tokens hardcoded a tokens theme-aware — `color: var(--text-primary)` + `border-color: var(--border-strong)` + hover `background: var(--surface-low)`. Mismo patron que `sn-rqx-btn.rej` (Ignorar) que ya estaba bien resuelto. Tokens se invierten automatico Noir↔Lux
- **Archivos:** `eventos-web/src/components/app/social/social.css` linea ~1078

### BUG-331: Boton "Conectar" sobredimensionado / dominante visualmente (RESUELTO)
- **Severidad:** MEDIA — Despues del fix responsive inicial (BUG-329), el boton seguia viendose "gigante como si tuviera ceguera" (palabras del usuario). El boton `.sn-pp-btn.primary` era solido `var(--slate-light)` + texto negro contrastante + bold 700 → pop visual dominante. En una card de directorio el HERO debe ser avatar+nombre, el CTA es terciario
- **Fix:** Pattern espejo de LinkedIn/Twitter "Connect" en directorios. Outline ghost (bg transparent + border + text color), font weight 700→600 (semibold), padding compacto 5/11, max-width 220→150, font-size 11px. Bajada de jerarquia visual completa
- **Archivos:** `eventos-web/src/components/app/social/social.css` linea ~1043

### BUG-330: Grid Personas con tiers fijos truncaba boton "Conectar" en 1366x768 (RESUELTO)
- **Severidad:** ALTA — `.sn-pp-grid` con `grid-template-columns: repeat(2, 1fr)` rigido. En 1366x768 con perfil abierto: 1366 - sidebar W.0 (80) - sn-col-left (260) - sn-col-right (360 perfil abierto) = ~666 px centro / 2 cols = 323 cada card → boton "+ Conectar" se cortaba mostrando "+ Conec". Container query existia (@1280) pero el canvas raiz quedaba >1280 en 1366, asi que NO disparaba
- **Fix (3 iteraciones):**
  1. v1: tiers progresivos 3 niveles container query (1440/1100) + sidebars mas chicos. Parche, no responsive real.
  2. v2: responsive PROPORCIONAL real — `clamp(200px, 17%, 260px)` para sidebars, `repeat(auto-fill, minmax(min(260px, 100%), 1fr))` para grid (espejo de live.css), `min-width: max-content` + `flex-wrap: wrap` en boton para nunca truncar.
  3. v3: compactacion + outline ghost (ver BUG-330).
- **Archivos:** `eventos-web/src/components/app/social/social.css` linea ~7-30 (canvas) y ~951-1085 (grid+btn)

### BUG-329: Suite vitest 194/194 fallando (Node 25 experimental localStorage) (RESUELTO)
- **Severidad:** CRITICA — Bloqueante de cierre formal de cualquier modulo (no se puede declarar W.5 "cerrado" con tests rojos). Re-auditoria 2026-06-20 detecto que TODOS los 194 tests vitest fallaban con `TypeError: localStorage.clear is not a function` en `tests/setup.ts:17`. Causa raiz: Node 25.8.1 expone un `globalThis.localStorage` experimental (warning `--localstorage-file was provided without a valid path`) que shadowea el de jsdom 29 con un stub sin metodos
- **Fix:** `tests/setup.ts` con `beforeAll` que stubea `globalThis.localStorage` Y `window.localStorage` con un Storage propio Map-based via `Object.defineProperty`. Una sesion, un archivo, un fix
- **Archivos:** `eventos-web/tests/setup.ts`

---

## 2026-05-06 — W.0 Shell audit (3 bugs)

### BUG-328: Bell button del sidebar sin onClick (UX confusa) (RESUELTO)
- **Severidad:** BAJA — `SidebarPill.tsx` renderizaba el bell como `<button type="button">` sin `onClick`. Visualmente clickeable, sin accion. Combinado con BUG-326 (badge "3" hardcoded) sugeria al usuario que hay notifs por leer pero al click no pasa nada
- **Fix:** Cambiado a `<span>` con `cursor: default` + tooltip "notifications · proximamente". Cuando W.10 wiree el panel notif, restaurar como `<button>` con handler. Color cambiado a `--text-label` para reforzar visualmente el estado coming-soon
- **Archivo:** `eventos-web/src/components/shell/SidebarPill.tsx`

### BUG-327: Sidebar items navegando a 404 silencioso (RESUELTO)
- **Severidad:** ALTA — `SidebarPill.tsx` listaba 6 items pero solo `/home` y `/agenda` tienen ruta implementada. Click en `/live`, `/networking`, `/social`, `/sponsors` → Next 404 page (sale del shell spatial, rompe la sensacion de app). Estos modulos viven en W.4/W.6/W.7/W.8 (no implementados)
- **Fix:** Refactor a componente interno `<NavSlot>` con flag `available: boolean`. Items NO disponibles renderizan `<span aria-disabled>` con opacity 0.55, cursor default + tooltip "{label} · proximamente". El icono `live` mantiene el dot pulse pero atenuado. Cuando los modulos existan, cambiar `available: false` → `true`
- **Archivo:** `eventos-web/src/components/shell/SidebarPill.tsx`

### BUG-326: unreadNotifications hardcoded a 3 en SpatialShell (RESUELTO)
- **Severidad:** MEDIA — `SpatialShell.tsx` pasaba `unreadNotifications={3}` literal al SidebarPill. Cualquier usuario en cualquier evento veia el badge "3" en el bell sin importar su estado real de notificaciones. Backend NO tiene endpoint de notif count y la app movil tampoco lo consulta (solo registra push token via `/auth/expo-token`)
- **Fix:** Eliminado el hardcode. Prop `unreadNotifications` ahora opcional sin default — si no se pasa, NO se muestra badge. Cuando W.10 implemente panel notif con endpoint real (ej. `GET /me/notifications/unread-count`), pasarlo desde el server component
- **Archivos:** `eventos-web/src/components/shell/SpatialShell.tsx`, `eventos-web/src/components/shell/SidebarPill.tsx`

---

## 2026-05-06 — W.2 Home audit + wired backend recap (3 bugs)

### BUG-325: :focus-visible global pintaba halo accent gigante en TODOS los modulos (RESUELTO)
- **Severidad:** MEDIA — `globals.css` linea 455 definia `:focus-visible` con `outline: 2px solid var(--accent)` + `box-shadow: 0 0 0 4px color-mix(--accent 20%)`. Con `primary_color` rojo del cliente (Bancolombia), TODOS los botones de TODOS los modulos al click mostraban un halo rojo de 4px que el usuario interpretaba como animacion errante. El fix de W.3 (BUG-319) solo cubrio `.agenda-root`; W.2 home y demas modulos seguian afectados
- **Fix:** Override global del `:focus-visible` con outline sutil `color-mix(in srgb, var(--accent) 65%, var(--text-muted))` + outline-offset 2px + SIN box-shadow ring. Mantiene a11y WCAG con outline visible pero sin halo accent. Para CTAs primarios que necesiten ring accent destacado, usar utility `.focus-accent-ring` explicito (TODO crear cuando aplique). El override de `.agenda-root` se mantiene como doble-defensa
- **Archivo:** `eventos-web/src/app/globals.css` linea 455

### BUG-324: TODO referenciaba endpoint inexistente `/me/recap-stats` (RESUELTO)
- **Severidad:** BAJA — `EndedState.tsx` tenia comentario `// TODO: stats reales del usuario via /api/v1/event/{id}/me/recap-stats`. Ese endpoint NO existe en el backend. El real es `GET /events/{id}/my-recap` (controlado por `RecapController@myRecap`) y devuelve un shape muy distinto al asumido (discriminated union de 3 casos: not_enabled, threshold_not_met, available)
- **Fix:** Eliminado TODO obsoleto. Wireado al endpoint real en `lib/recap.ts` con tipo `RecapState` que mapea exactamente los 3 casos. `BACKEND-API-MAP.md` corregido — la entrada anterior decia `{data: {sessions_attended, points_earned, connections_made}}` (inventado por el agent en el barrido inicial), reemplazada con shape real verificado via curl
- **Archivos:** `eventos-web/src/components/app/home/EndedState.tsx`, `eventos-web/src/lib/recap.ts`, `docs/webapp/BACKEND-API-MAP.md`

### BUG-323: EndedState mostraba stats hardcoded a TODOS los usuarios (CRITICA — produccion)
- **Severidad:** CRITICA — `EndedState.tsx` linea 24 declaraba `const stats = { hoursLive: 14, sessionsAttended: 8, connections: 32, followUps: 12, tier: "Gold", tierTopPercent: 18 }`. Cualquier usuario que entrara a un evento ENDED veia exactamente "14h, 8 sesiones, 32 conexiones, Gold Top 18%" sin importar su asistencia real. Marcado en roadmap W.2 como "DONE (mock data)" pero quedo como deuda activa olvidada — bug de produccion latente
- **Fix:** Wireado al endpoint real `/events/{id}/my-recap` + `/me/contacts` para connections count. EndedState ahora maneja 3 casos: (1) recap deshabilitado por organizador → "Gracias por participar", (2) usuario no cumple threshold → mensaje explicativo sin stats, (3) recap disponible → 4 stats reales (hours/sessions/connections/days) + tier real (insider/activo/headliner segun config del organizador) + CTA "Ver mi recap" + "Descargar certificado" condicional al config. Campos inventados eliminados: `followUps` (no existe en backend), `tierTopPercent` (no existe — el ranking percentil no se calcula). `tier` y label vienen de `recap.config.tiers.labels` (customizable per evento)
- **Archivos:** `eventos-web/src/components/app/home/EndedState.tsx`, `eventos-web/src/components/app/home/HomeView.tsx`, `eventos-web/src/lib/recap.ts` (nuevo), `eventos-web/src/app/[locale]/(app)/home/page.tsx`

---

## 2026-05-06 — W.3 Agenda webapp implementacion + barrido backend (5 bugs)

### BUG-322: Re-rate sesion sin manejo del 409 backend (RESUELTO)
- **Severidad:** ALTA — Backend `RatingController@store` valida UNIQUE constraint per user/session y retorna 409 con `{message: "Ya evaluaste esta sesion"}`. La UI permitia reabrir el RatingModal con `initialRating` precargado y al submit el usuario veia toast de error generico
- **Fix:** Estrellas readonly en `SessionCard` ahora son `<span>` (no `<button>`), no clickeables. En `DetailPanel` se oculta el boton "Evaluar" y se muestra `dp-rated` con las estrellas. El modal precarga `initialRating` solo para casos donde aun se permita editar (pendiente decision producto)
- **Archivos:** `eventos-web/src/components/app/agenda/{SessionCard,DetailPanel,RatingModal,AgendaView}.tsx`

### BUG-321: Asistencia mostraba "0 confirmados" con avatares de speakers (RESUELTO)
- **Severidad:** MEDIA — DetailPanel renderizaba seccion "Asistencia" con avatares (mock = primeros 6 speakers) pero el count "X confirmados" usaba `favorites_count` real (a menudo 0). Visualmente: caras visibles + texto "0" → confunde
- **Fix:** Seccion "Asistencia" oculta hasta que exista endpoint `/sessions/{id}/attendees` (W.8). El count de "interesados" (= `favorites_count`) se muestra como meta-row en el card de info, sin avatares. Markup completo del bloque preservado en codigo con TODO documentado
- **Archivos:** `eventos-web/src/components/app/agenda/{AgendaView,DetailPanel}.tsx`

### BUG-320: Heart de SessionCard animaba al favoritar desde DetailPanel (RESUELTO)
- **Severidad:** MEDIA — Patron inicial: `useEffect(() => { if (was=false && now=true) playHeartAnim() }, [is_favorite])`. En spatial UI la lista queda visible al lado del detail; favoritar desde el boton del detail cambia state, dispara effect, anima la card en la lista → doble feedback visual confuso
- **Fix:** Animacion solo en el `onClick` directo del propio botón (heart card o boton detail). Sin useEffect cross-state. Cuando favoriteas desde detail, la card actualiza su fill pero no anima
- **Archivos:** `eventos-web/src/components/app/agenda/{SessionCard,DetailPanel}.tsx`

### BUG-319: focus-visible global pintaba ring rojo en botones del agenda (RESUELTO)
- **Severidad:** MEDIA — `globals.css` define `:focus-visible { outline: 2px solid var(--accent); box-shadow: 0 0 0 4px color-mix(...accent 20%) }` para a11y. En eventos con `primary_color` rojo (Bancolombia), al click en el boton "Favorita" del DetailPanel aparece un halo rojo de 4px que el usuario interpretaba como anim del heart
- **Fix:** Override en `agenda.css` dentro de `.agenda-root` para botones: outline 2px del `--ag-border-strong` (sutil), `box-shadow: none`. Mantiene a11y WCAG sin el halo accent gigante
- **Archivos:** `eventos-web/src/components/app/agenda/agenda.css`

### BUG-318: lumina toast dentro del setState updater (CRITICA — React 19 strict)
- **Severidad:** CRITICA — `toggleFavorite` llamaba `lumina.favorite/info()` dentro de la funcion updater de `setDays((prev) => {...})`. React 19 Strict Mode corre el updater 2x para detectar side effects → toast se disparaba duplicado + setState en `LuminaToastViewport` durante render de `AgendaView` → warning "Cannot update a component (`LuminaToastViewport`) while rendering a different component (`AgendaView`)"
- **Fix:** Lookup ANTES del setDays (`findSession(days, id)`) → setDays con la mutacion pura → toast despues del setDays. El updater queda 100% puro
- **Patron a evitar:** NUNCA llamar funciones con side effects (toast, navigation, analytics) dentro de updater functions de useState. Solo cambios al state.
- **Archivos:** `eventos-web/src/components/app/agenda/AgendaView.tsx`

---

## 2026-05-02 — Auditoria seguridad webapp post-F10 (4 bugs)

### BUG-317: Webapp sin headers de seguridad basicos (RESUELTO)
- **Severidad:** MEDIA — `next.config.ts` no configuraba ningun header de seguridad. Sin `X-Frame-Options` la webapp es embebible en iframes maliciosos (clickjacking). Sin `X-Content-Type-Options: nosniff` browsers pueden inferir MIME types incorrectos (XSS via assets). Sin HSTS, downgrade attacks HTTPS→HTTP posibles
- **Fix:** `next.config.ts` agrega `headers()` con: `X-Frame-Options: SAMEORIGIN` (override per-evento si Bancolombia pide embed via `events.embed_allowed_origins`), `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Strict-Transport-Security: max-age=31536000; includeSubDomains`, `X-DNS-Prefetch-Control: on`. CSP completa diferida a W.4 streaming (necesita whitelisting Vimeo + socket.eventos.app + Sentry tunnel `/monitoring`)
- **Verificacion:** `curl -I http://localhost:3000/es/login` confirma headers en response
- **Archivo:** `eventos-web/next.config.ts`

### BUG-316: PII (nombre usuario) en localStorage + cookie (RESUELTO)
- **Severidad:** MEDIA — `useLastEmail` guardaba `eventos:lastUserName` en localStorage. `login/page.tsx` leia cookie `eventos_last_name`. Email en localStorage es aceptable (low sensitivity, public-ish), pero el nombre + email = PII identificable bajo GDPR. En maquinas compartidas el nombre es visible a otros usuarios via DevTools
- **Fix:** `useLastEmail` ahora solo expone `{ email }`. `forgetEmail()` limpia la key legacy `eventos:lastUserName`. `LoginForm` props `cached: { email }` (sin name). `login/page.tsx` y `verify/page.tsx` no leen cookie name. Si se necesita saludo personalizado, leer del backend tras login y mantener en memoria
- **Archivos:** `eventos-web/src/hooks/useLastEmail.ts`, `components/auth/LoginForm.tsx`, `app/[locale]/(auth)/login/page.tsx`, `app/[locale]/(auth)/verify/page.tsx`

### BUG-315: dangerouslySetInnerHTML con email del usuario en step sent (RESUELTO)
- **Severidad:** ALTA — En `LoginForm` step `sent` el mensaje "Te enviamos un link a {email}" se renderizaba via `dangerouslySetInnerHTML` con email interpolado. Aunque pasaba por `escapeHtml()` (4 caracteres: `&<>"`), la funcion era incompleta (faltaba `'`) y el patron es de alto riesgo XSS por defecto
- **Causa:** Necesidad de inyectar HTML `<strong>` alrededor del email + interpolar `{fromAddress}` (otra cadena con HTML). El refactor anterior no aprovecho el patron `t.rich()` de next-intl
- **Fix:** Reemplazado `dangerouslySetInnerHTML` por `t.rich("magicLinkSent.description", { email, emailTag: chunks => <strong>...</strong>, fromTag: ... })`. El email se interpola como ReactNode (escape automatico). Mensajes i18n actualizados (es/en/pt) con tags `<emailTag>{email}</emailTag>` en lugar de placeholders + HTML inline. Funcion `escapeHtml` eliminada del LoginForm
- **Archivos:** `eventos-web/src/components/auth/LoginForm.tsx`, `messages/{es,en,pt}.json`

### BUG-314: Password schema sin .max() — payload bomb potencial (RESUELTO)
- **Severidad:** CRITICA — `passwordLoginSchema` validaba password con `z.string().min(1)` sin limite superior. Cliente malicioso puede enviar password de varios MB sin que el frontend lo rechace, aumentando carga al backend (parsing JSON + bcrypt comparison sobre string gigante = DoS por amplificacion)
- **Fix:** `passwordLoginSchema.password` ahora `z.string().min(1).max(128, { message: "Contrasena demasiado larga" })`. 128 chars cubre passwords razonables de gestores enterprise (KeePass, 1Password) sin permitir abuso
- **Archivo:** `eventos-web/src/lib/authValidators.ts`

---

## 2026-05-02 — W.1 webapp F10.B + F10.C + auditoria login (8 bugs)

### BUG-313: AnimatedNumber rebote en countdown timer (RESUELTO)
- **Severidad:** MEDIA — En PreEventHome el countdown mostraba "dos numeros" parpadeando cada segundo. Visualmente parecia que habia 2 timers
- **Causa:** AnimatedNumber interpola valores intermedios con framer-motion `animate()`. Pasando de 47→46 atraviesa 46.5, donde `Math.round(46.5)` devuelve 47 mientras el target final es 46 → rebote visual entre los dos numeros
- **Fix:** Quitado AnimatedNumber del CountdownUnit. Vuelve a `String(value).padStart(2, "0")` directo. AnimatedNumber queda disponible solo para deltas grandes (live pulse 247→251, stats finales) donde la animacion suma valor
- **Archivo:** `eventos-web/src/components/app/home/PreEventHome.tsx`

### BUG-312: Next 16 scroll-behavior warning (RESUELTO)
- **Severidad:** BAJA — Console warning "Detected scroll-behavior: smooth on `<html>`. To disable smooth scrolling during route transitions, add data-scroll-behavior=smooth"
- **Fix:** Agregado `data-scroll-behavior="smooth"` al `<html>` en los 3 layouts (`[locale]/layout.tsx`, `not-found.tsx`, `error.tsx`)
- **Archivo:** `eventos-web/src/app/[locale]/layout.tsx`, `app/not-found.tsx`, `app/error.tsx`

### BUG-311: 422 backend errors.email[0] no llegaba al toast (RESUELTO)
- **Severidad:** ALTA — Login con credenciales incorrectas mostraba toast generico "Algo salio mal" en lugar del mensaje real "Credenciales incorrectas. X intentos restantes"
- **Causa:** Laravel `ValidationException::withMessages(['email' => [...]]` devuelve 422 con `{ message: "The given data was invalid", errors: { email: [...] } }`. El frontend leia solo `payload.message` (ingles generico) y la heuristica `looksLocalized` no lo detectaba como localizado → fallback a generic
- **Fix:** `getApiErrorMessage` ahora extrae `errors.{field}[0]` antes de fallback. Proxies (`login`, `magic-link`, `forgot-password`) propagan `errors` desde el ApiError.payload al cliente
- **Archivos:** `eventos-web/src/lib/apiErrors.ts`, `app/api/auth/{login,magic-link,forgot-password}/route.ts`, `components/auth/LoginForm.tsx`, `components/auth/ForgotPasswordSheet.tsx`

### BUG-310: Root layout no importa globals.css (RESUELTO)
- **Severidad:** ALTA — `app/not-found.tsx` y `app/error.tsx` (root pages) no recibian tokens CSS Lumina porque solo `[locale]/layout.tsx` importaba globals.css
- **Fix:** Importado `./globals.css` en `app/layout.tsx` (root pass-through). Los pages root-level ahora tienen tokens disponibles
- **Archivo:** `eventos-web/src/app/layout.tsx`

### BUG-309: fontFamily inline en componentes auth (RESUELTO)
- **Severidad:** MEDIA — `TabletRotateOverlay.tsx` y `LoginSlideshow.tsx` SlideOverlay h2 usaban `style={{ fontFamily: "var(--font-jakarta)" }}` inline en lugar de la utility `font-display`. Inconsistencia con el resto de componentes ya migrados
- **Fix:** Reemplazado por `className="font-display"` (que mapea a `--font-jakarta` via `@theme inline` de globals.css)
- **Archivos:** `eventos-web/src/components/auth/TabletRotateOverlay.tsx`, `components/auth/LoginSlideshow.tsx`

### BUG-308: Button onPointerDown rompe SSR para asChild (RESUELTO)
- **Severidad:** CRITICA — `not-found.tsx` (server component) renderizaba EmptyState con action.href → Button asChild → `<a>`. Yo habia agregado `onPointerDown={handlePointerDown}` automatico al Button base para haptic mobile. Server components NO pueden pasar event handlers (funciones) como props → Next 16 throw "Event handlers cannot be passed to Client Component props" → 500 en cualquier ruta no encontrada
- **Causa:** F10.B1 implemente haptic en el Button shadcn base, pero shadcn Button NO tiene "use client" (intencional para usar en server components). La funcion handler que agregue rompio el contrato server-friendly
- **Fix:** Revertido el haptic del Button base. Solo se conserva el feedback visual via CSS (`active:scale-[0.98]` + `translateY 1px`) que funciona en server o client sin diferencia. Haptic mobile (navigator.vibrate) queda como pendiente para wrapper opt-in `<HapticButton>` cliente puro
- **Archivo:** `eventos-web/src/components/ui/button.tsx`

### BUG-307: Auth gate middleware bloqueaba la pantalla 404 (RESUELTO)
- **Severidad:** ALTA — Cualquier ruta inexistente (`/es/asdfasdf`, etc) era interceptada por el middleware proxy.ts y redirigida a `/login` en lugar de mostrar la pantalla 404. El usuario nunca veia el `not-found.tsx` Lumina
- **Causa:** El middleware tenia auth gate que redirigia TODAS las rutas no publicas a `/login` si no habia cookie auth. Como middleware no sabe si una ruta existe, bloqueaba antes del rendering
- **Fix:** Movido auth gate al server layout `[locale]/(app)/layout.tsx` (que ya hacia `getCurrentUser()` + `redirect('/login')`). Middleware ahora solo hace routing i18n. Trade-off: requests no autenticadas a rutas protegidas ejecutan el server layout (1 fetch backend) antes de redirect — costo aceptable para la 404 correcta
- **Archivo:** `eventos-web/src/proxy.ts`

### BUG-306: not-found.tsx y error.tsx faltan html/body tags (RESUELTO)
- **Severidad:** ALTA — Next 16 reportaba "Missing `<html>` and `<body>` tags in the root layout" cuando se renderizaba la 404 o el error global. Pages root-level (`app/not-found.tsx`, `app/error.tsx`) NO heredan del `[locale]/layout.tsx` que tiene los tags
- **Fix:** Agregado `<html lang="es">` + `<body className="font-sans antialiased bg-[var(--bg-sunken)]">` propios a ambas pages. Sin i18n (texto fijo) porque puede llegar antes del routing de locale
- **Archivos:** `eventos-web/src/app/not-found.tsx`, `app/error.tsx`

---

## 2026-04-26 — Mission Control + Data Center cierre (19 bugs)

### BUG-305: Ruleta MC muestra resultado antes de fin de animacion (RESUELTO)
- **Severidad:** ALTA — En Mission Control, despues de POST /spin el panel mostraba el sector ganador y los puntos inmediatamente, mientras la animacion de la ruleta en el display seguia girando 5s mas
- **Causa:** showGameResult() llamado en el .then() del fetch sin esperar spin_duration_ms
- **Fix:** Disparar projectGameSpin() primero (broadcast socket inicia animacion), luego setManagedTimeout('spin-reveal-{id}', spinDuration) revela el resultado en MC sincronizado con el display
- **Archivo:** public/mission-control/app.js linea 2034

### BUG-304: Socket.IO status bar casi invisible (RESUELTO)
- **Severidad:** BAJA — Indicador "Socket.IO conectado" font-size 10px color t5 sin badge, no se notaba el estado
- **Fix:** Pill con borde+fondo card, dot 7px verde con glow + animacion pulse 2s, "Socket.IO" en var(--t) negrita
- **Archivo:** public/mission-control/styles.css linea 400

### BUG-303: Render sin error boundary (RESUELTO)
- **Severidad:** BAJA — innerHTML = renderX(data) sin null-check podia romper toda la SPA si data venia mal
- **Fix:** Helper safeRender(el, fn, fallback) captura excepciones y muestra mensaje fallback
- **Archivo:** public/mission-control/app.js cleanup section

### BUG-302: Z-index conflicts sin escala centralizada (RESUELTO)
- **Severidad:** BAJA — Modal podia quedar detras de stream cuando fullscreen
- **Fix:** Variables CSS --z-base/stream/drawer/overlay/modal/toast en :root
- **Archivo:** public/mission-control/styles.css linea 14

### BUG-301: ESC no cierra modales (RESUELTO)
- **Severidad:** BAJA — Modales (poll, game, confirm, ban) no respondian a tecla Escape
- **Fix:** Listener global keydown ESC que cierra confirmOverlay, banOverlay, .mc-poll-overlay.on, .mc-game-overlay.on
- **Archivo:** public/mission-control/app.js

### BUG-300: Substring tras HTML escape rompe entities (RESUELTO)
- **Severidad:** BAJA — Linea 550 LED Q&A: esc(q.body).substring(0, 60) cortaba HTML entities a la mitad (&lt; → &lt sin cerrar)
- **Fix:** Truncar primero, escapar despues: esc((q.body || '').substring(0, 60))
- **Archivo:** public/mission-control/app.js linea 550

### BUG-299: Progress bar attendance imprecisa (RESUELTO)
- **Severidad:** MEDIA — Bar usaba contador setInterval cada 1s (drift +/-2s en checks de 30s)
- **Fix:** attendanceEndAt = Date.now() + ttl*1000, calcular msLeft = endAt - now en cada tick
- **Archivo:** public/mission-control/app.js linea 1576

### BUG-298: Doble-click en game spin/draw/launch/trivia (RESUELTO)
- **Severidad:** MEDIA — Click rapido podia disparar 2 spins/draws/jackpot. Doble jackpot = doble premio
- **Fix:** Helper lockButton(key, ms) que rechaza segundas llamadas en ventana de tiempo. Aplicado a: spin (8s), draw (12s), launch (5s), trivia next-question (5s), trivia close-round (5s), trivia launch (5s)
- **Archivo:** public/mission-control/app.js varios callsites

### BUG-297: localStorage parse sin validar tipo (RESUELTO)
- **Severidad:** MEDIA — JSON.parse en try-catch vacio. Si user corrompe localStorage, codigo asume array y .map() falla con TypeError
- **Fix:** Array.isArray() check post-parse para timelineLog y mcTasks; fallback a []
- **Archivo:** public/mission-control/app.js lineas 822, 1144

### BUG-296: Socket no rejoinea al reconnect (RESUELTO)
- **Severidad:** ALTA — Tras desconexion+reconexion, admin "estaba en vivo" pero no recibia eventos nuevos (chat, Q&A, polls). Solo el primer connect emit join:event/session
- **Fix:** socketOn('reconnect', onSocketConnect) que re-emite joins. Tambien onSocketConnect ahora emite SIEMPRE en cualquier connect (no solo el primero)
- **Archivo:** public/mission-control/app.js linea 196

### BUG-295: Race conditions en modales sin lock (RESUELTO)
- **Severidad:** ALTA — Click rapido en "Crear encuesta" + cerrar 3x rapido podia generar overlays apilados o estado de botones inconsistente
- **Fix:** ESC global cierra overlays activos. lockButton(key) rechaza clicks dentro de ventana
- **Archivo:** public/mission-control/app.js cleanup section

### BUG-294: 50+ catches silenciosos en apiFetch (RESUELTO)
- **Severidad:** ALTA — Patron sistemico: .catch(function() {}) sin loguear ni notificar. Backend cae y admin no se entera
- **Fix:** Helper apiCatch(label) que console.error + toast. sed reemplazo masivo de .catch(function(){}) → .catch(apiCatch())
- **Archivo:** public/mission-control/app.js multiple callsites

### BUG-293: Memory leaks de timers en sesiones largas (RESUELTO)
- **Severidad:** ALTA — setInterval/setTimeout sin clearInterval global. CPU creep + memory bloat en sesiones >1h. attInterval, _jackpotTimer, _triviaTimer, liveTimerInterval, _tt acumulaban
- **Fix:** Helpers setManagedInterval/Timeout(key, fn, ms) con registro global. cleanupAll() en beforeunload limpia todo + disconnect socket
- **Archivo:** public/mission-control/app.js cleanup section

### BUG-292: Listeners socket duplicados al reconectar (CRITICO, RESUELTO)
- **Severidad:** CRITICA — Cada socket.on() se acumulaba sin limpieza. Al reconectar o reintentar, mensajes procesados 2x: Q&A aprobadas dobles, metricas infladas
- **Fix:** Wrapper socketOn(event, handler) que registra _socketHandlers[event] y hace socket.off(event, prevHandler) antes de socket.on. Reemplazo masivo en 21 callsites
- **Archivo:** public/mission-control/app.js linea 169

### BUG-291: Token MC expira a 12h sin refresh (CRITICO, RESUELTO)
- **Severidad:** CRITICA — En eventos de 8+h, despues de 12h todos los apiFetch fallaban con 401 silencioso. Admin con UI funcional pero ningun POST/GET surte efecto
- **Fix:** apiFetch detecta 401/419 y dispara handleTokenExpired() con debounce 10s que toast + reload de URL (Laravel /monitor/{id}?token=... emite nuevo token)
- **Archivo:** public/mission-control/app.js apiFetch

### BUG-290: Hero card delta % absurdo en Data Center (RESUELTO)
- **Severidad:** MEDIA — Chip mostraba "+5300%" cuando comparaba total historico del evento vs solo periodo previo (60-30d)
- **Causa:** Logica conceptual incorrecta. cmp.registered eran los nuevos del periodo previo; s.registered eran TODOS historicos
- **Fix:** Backend devuelve compare = { current: ventana 30d, previous: ventana 30-60d }. Frontend con MIN_BASE=5 (si previo<5 muestra "+N 30d" no %), PCT_CAP=150 (>150% muestra absoluto). Tooltip con valores crudos
- **Archivo:** app/Services/ExportService.php + public/data-center/assets/app.js

### BUG-289: Schedule::call con withoutOverlapping requiere name() antes (RESUELTO)
- **Severidad:** ALTA — Cron processor scheduled exports lanzaba LogicException al cargar console.php, rompiendo TODA la suite de tests. Detectado al correr php artisan test
- **Fix:** Reordenar: ->name('dc:scheduled-exports')->everyFiveMinutes()->withoutOverlapping()
- **Archivo:** routes/console.php linea 95

### BUG-288: ExportService HOUR() no portable a SQLite (RESUELTO)
- **Severidad:** ALTA — selectRaw('HOUR(created_at) as h, ...') falla en SQLite ("no such function: HOUR"). Test suite no podia validar Data Center stats
- **Causa:** SQLite usa strftime, no funciones MySQL
- **Fix:** Helper hourSql($col) que detecta DB::connection()->getDriverName() y emite "CAST(strftime('%H', col) AS INTEGER)" en SQLite o "HOUR(col)" en MySQL. Aplicado a 3 lugares: chat_by_hour, checkins_by_hour, net_by_hour
- **Archivo:** app/Services/ExportService.php lineas 122-129

### BUG-287: ExportService HAVING sin GROUP BY (RESUELTO)
- **Severidad:** ALTA — Query session_ratings con ->having('ratings_count', '>', 0) falla en SQLite ("HAVING clause on a non-aggregate query"). Detectado por test
- **Fix:** Cambiado ->having() por ->whereHas('ratings') que filtra sesiones con al menos 1 rating sin requerir GROUP BY
- **Archivo:** app/Services/ExportService.php

## 2026-04-25 — Data Center (8 bugs)

### BUG-286: CSV renombrado a .xlsx genera error en Excel (RESUELTO)
- **Severidad:** ALTA — BaseExportJob generaba CSV con fputcsv pero ponia extension .xlsx cuando el usuario elegia formato Excel
- **Sintoma:** Excel muestra error de formato corrupto al abrir el archivo
- **Fix:** Forzar siempre extension .csv. XLSX real requiere maatwebsite/excel (pendiente P2)

### BUG-285: R2 bucket vacio causa 500 en cada export (RESUELTO)
- **Severidad:** CRITICA — `shouldUploadToR2()` verificaba `config('filesystems.disks.r2.key')` pero en dev la key existe y el bucket esta vacio
- **Sintoma:** `The GetObject operation requires non-empty parameter: Bucket` en cada export
- **Fix:** Verificar `bucket` en vez de `key`, skip completo en environment testing

### BUG-284: readonly + SerializesModels causa 500 al dispatch (RESUELTO)
- **Severidad:** CRITICA — BaseExportJob usaba `public readonly int $eventId` en constructor. `SerializesModels` trait intenta reinicializar propiedades readonly al deserializar el job
- **Sintoma:** `Cannot initialize readonly property from scope ExportAttendeesMasterJob`
- **Fix:** Quitar `readonly` de las 4 propiedades del constructor en BaseExportJob y ExportMasterZipJob

### BUG-283: ExportService stats query — ChatMessage sin relacion session() (RESUELTO)
- **Severidad:** ALTA — `ExportService::computeStats()` usaba `ChatMessage::whereHas('session', ...)` pero ChatMessage no tiene relacion `session()`, tiene campo `room` (string) y relacion `sender()`
- **Sintoma:** 500 en endpoint `/api/v1/data-center/{event}/stats`
- **Fix:** Cambiado a `ChatMessage::where('event_id', $eventId)->count()`. Mismo fix para LiveGame

### BUG-282: N+1 queries en ExportGamesSummaryJob (RESUELTO)
- **Severidad:** MEDIA — Dentro del `cursor()->map()`, ejecutaba `LiveGameParticipant::where()->count()` y `->with()->get()` por cada juego
- **Sintoma:** Performance degradada, potencial timeout con muchos juegos
- **Fix:** Preload `participantCounts` y `triviaWinners` antes del cursor con queries agrupadas

### BUG-281: ExportAttendeesMasterJob — cursor() con HasMany no eager load (RESUELTO)
- **Severidad:** MEDIA — `cursor()` con `with('registrationFieldValues')` (HasMany) no hace eager loading. Cada attendee ejecuta query individual para sus field values
- **Sintoma:** N+1 queries silencioso, lento con muchos asistentes
- **Fix:** Cambiado de `cursor()` a `get()` para que el eager loading funcione correctamente

### BUG-280: ExportSpinResultsJob — NPE en sector null (RESUELTO)
- **Severidad:** MEDIA — `$sector['label']` cuando `$sector` es null (sector index invalido o config corrupta)
- **Sintoma:** Potential TypeError en PHP 7.x (PHP 8 permite null['key'] → null, pero no es defensivo)
- **Fix:** Default `$sector` a `[]` en vez de `null` cuando el index no se encuentra

### BUG-279: Selector de evento faltante en SPA (RESUELTO)
- **Severidad:** ALTA — SPA solo funcionaba si el URL tenia el event ID (`/data-center/1`). No habia forma de seleccionar evento desde la interfaz
- **Sintoma:** Mensaje "Selecciona un evento desde Filament" sin poder hacer nada
- **Fix:** Agregado endpoint `GET /api/v1/data-center/events`, dropdown en header de la SPA, preseleccion por URL

## 2026-04-24 — Concurso de Fotos + Golden Ticket (10 bugs)

### BUG-278: Archivos prize support no commiteados (RESUELTO)
- **Severidad:** ALTA — Announcement.php, Reward.php, bootstrap/app.php sin pushear de sesiones anteriores
- **Fix:** Commit separado con archivos pendientes

### BUG-277: action_url sin scheme eventos:// (RESUELTO)
- **Severidad:** ALTA — Announcements creados con `action_url: 'gamification/rewards'` sin scheme
- **Sintoma:** Android crashea: "No Activity found to handle Intent"
- **Fix:** Cambiar a `eventos://gamification/rewards` en todos los Announcement::create

### BUG-276: Announcement sin published_at (RESUELTO)
- **Severidad:** ALTA — Golden Tickets creaban announcements con `published_at: null`
- **Sintoma:** Announcements no aparecian en la app (endpoint filtra `whereNotNull('published_at')`)
- **Fix:** Agregar `'published_at' => now()` en los 4 Announcement::create de Filament

### BUG-275: LikesMilestoneService crash en fotos oficiales (RESUELTO)
- **Severidad:** CRITICA — `totalLikesForAttendee()` recibia null cuando `attendee_id` es null en fotos oficiales
- **Fix:** Guard `if ($photo->attendee_id !== null)` antes de llamar milestone service

### BUG-274: Self-like check crasheaba en fotos oficiales (RESUELTO)
- **Severidad:** MEDIA — Comparaba `null === $attendee->id` en fotos con attendee_id=null
- **Fix:** Guard `$photo->attendee_id !== null &&` antes de la comparacion

### BUG-273: Route /photos/contest despues de /{photoId} (RESUELTO)
- **Severidad:** MEDIA — Ruta literal despues de parametrizada, fragil ante cambios
- **Fix:** Mover GET /photos/contest antes de las rutas con {photoId}

### BUG-272: PhotoGrid viewer mostraba foto invertida (RESUELTO)
- **Severidad:** MEDIA — Sort por likes en MemoriasContent pero PhotoViewer usaba array original
- **Fix:** Mover sort al parent con useMemo, pasar mismo array sorted a grid y viewer

### BUG-271: Contest entry multiple por attendee (RESUELTO)
- **Severidad:** ALTA — Cada foto subida durante concurso se marcaba como contest entry
- **Fix:** Check `exists()` + `lockForUpdate()` — solo 1 entry por attendee

### BUG-270: ContestBanner crash "cannot read subtle" (RESUELTO)
- **Severidad:** CRITICA — `border.subtle` no existe en theme tokens, `border` es string plano
- **Fix:** Fallback `typeof border === 'string' ? border : border?.subtle`

### BUG-269: console.error en upload foto muestra red screen Expo (RESUELTO)
- **Severidad:** BAJA — `console.error` en catch mostraba error rojo en Expo debug ademas del toast
- **Fix:** Cambiar a `console.warn` solo en `__DEV__`

---

### BUG-268: Filament searchable selects no cargan opciones (RESUELTO)
- **Severidad**: ALTA
- **Fecha reportado**: 2026-04-24
- **Fecha resuelto**: 2026-04-26
- **Donde**: Filament v3.3.49 — TODOS los Select con `->searchable()` en forms y actions
- **Sintoma**: Escribes texto en el campo de busqueda y no retorna resultados. Afecta: Totems (salon), Golden Tickets (asistente), Patrocinadores, y cualquier Select searchable
- **Causa raiz**: `vendor/filament/forms/src/Components/Select.php:622-624` — cuando `Select::searchable()` se invoca sin `->preload()` y sin `getSearchResultsUsing` callback, el metodo `getSearchResults()` retorna `[]` vacio. El AJAX call al escribir vuelve sin resultados aunque las opciones existan
- **Fix aplicado**: Barrido a 26 archivos en `app/Filament/Resources/` y `Pages/` agregando `->preload()` a todos los `Forms\Components\Select::make()` y `Tables\Filters\SelectFilter::make()` que tenian `->searchable()` sin `->preload()`. 27 fixes totales (algunos archivos con multiples Selects). 769 tests backend pasan, 0 regresiones
- **Archivos afectados**: AnnouncementResource, AttendeeAdminResource (form + 2 filters), AttendeeAdminResource\Pages\ListAttendeeAdmins (3), AttendeeBanResource (filter), BannerResource, CustomPageResource, DocumentResource (2), EmailTemplateResource, EventFaqResource, EventOnboardingResource, EventResource\Pages\CreateEvent, EventRoomResource, EventSessionResource, GoldenTicketResource, HighlightResource, LivePollResource (2), ModuleResource, OnboardingSurveyOptionResource, OrganizationEmailSettingsResource, PostEventSurveyResource, RegistrationFieldResource (form + filter), RoomTotemResource, ScheduledNotificationResource, SessionTrackResource, SessionTypeResource, SpeakerResource, SponsorResource (event_id + owner_attendee_id)

---

## 2026-04-24 — Event Pulse Auditoria completa (30 bugs)

### BUG-267: Race condition sessionViewers undefined (RESUELTO)
- **Severidad:** CRITICA — sections.js accedia EP.sessionViewers antes de que socket.js lo inicializara
- **Fix:** Inicializar EP.sessionViewers={} y EP.sessionViewersList={} en data.js (carga primero)

### BUG-266: Memory leak leadsScrollTimer nunca limpiado (RESUELTO)
- **Severidad:** CRITICA — cada vez que se entraba a Leads se creaba un nuevo setInterval sin limpiar el anterior
- **Fix:** clearInterval(leadsScrollTimer) en showSection() al cambiar de seccion

### BUG-265: Null check updateDetailPanel sin guard (RESUELTO)
- **Severidad:** CRITICA — si rooms era null/undefined, el for loop crasheaba
- **Fix:** Guard `if (!rooms || !rooms.length) return` al inicio

### BUG-264: Null check speakers en selectSession (RESUELTO)
- **Severidad:** CRITICA — si speaker era null, acceder a spk.photo_url crasheaba
- **Fix:** Filter `speakers.filter(sp => sp && sp.name)` antes de iterar

### BUG-263: insertSocialPost sin validacion de data (RESUELTO)
- **Severidad:** CRITICA — si socket enviaba data sin body, el DOM insert fallaba
- **Fix:** Guard `if (!data || !data.body) return` al inicio de la funcion

### BUG-262: initials() crashea con nombre vacio o single char (RESUELTO)
- **Severidad:** ALTA — `name.split(' ')` con string vacio o solo espacios producida undefined[0]
- **Fix:** trim() + filter(p => p.length > 0) + guard !parts.length

### BUG-261: N+1 query en PulseController leads() (RESUELTO)
- **Severidad:** ALTA — query de Lead por cada sponsor dentro del map (N+1)
- **Fix:** 1 query con eager load + groupBy en PHP collection

### BUG-260: N+1 query en PulseController leaderboard() (RESUELTO)
- **Severidad:** ALTA — 2 queries por attendee (find + lastAction) dentro del map
- **Fix:** 3 queries batch: topRows, attendees whereIn, lastActions unique

### BUG-259: refreshBootstrap sin retry ni null check (RESUELTO)
- **Severidad:** ALTA — si el API fallaba post-reconnect, counters quedaban stale sin reintentar
- **Fix:** Guard `!data || !data.stats`, retry hasta 3 veces con backoff 5s

### BUG-258: Bootstrap response sin validacion (RESUELTO)
- **Severidad:** ALTA — si API devuelve respuesta incompleta, app.js crasheaba accediendo data.event
- **Fix:** `if (!data || !data.event || !data.stats) throw new Error()`

### BUG-257: API fetch sin timeout (RESUELTO)
- **Severidad:** ALTA — fetch() esperaba indefinidamente si el server no respondia
- **Fix:** AbortController con timeout de 8 segundos

### BUG-256: Charlas auto-select race condition (RESUELTO)
- **Severidad:** MEDIA — auto-select podia seleccionar sesion que ya no estaba live entre fetch y render
- **Fix:** Verificar `.live` en charlasData antes de llamar selectSession

### BUG-255: Session cleanup sin logging en socket server (RESUELTO)
- **Severidad:** MEDIA — errores de limpieza de viewers se silenciaban completamente
- **Fix:** console.warn en catch block del cleanup

### BUG-254: Token pulse sin validacion de longitud (RESUELTO)
- **Severidad:** MEDIA — tokens malformados `ep_x` pasaban al validatePulseToken
- **Fix:** Check `token.length >= 10` ademas de startsWith('ep_')

### BUG-253: Timeline hour edge case null (RESUELTO)
- **Severidad:** MEDIA — si checked_in_at producia hour null en SQLite, groupBy fallaba
- **Fix:** COALESCE en query + filter null keys

### BUG-252: Inline color detail-virt hardcoded (RESUELTO)
- **Severidad:** MEDIA — style="color:var(--blue)" inline en JS, no respetaba cascada CSS
- **Fix:** Clase CSS `.detail-aud-virt` con color: var(--blue)

### BUG-251: CSS orphan .agenda-time .min (RESUELTO)
- **Severidad:** BAJA — selector CSS sin elemento HTML correspondiente
- **Fix:** Eliminado

### BUG-250: CSS orphan m-lead y m-match sin builders JS (RESUELTO)
- **Severidad:** BAJA — estilos CSS completos para moment types sin implementar en JS
- **Fix:** Marcados con comentario "(CSS ready, JS builder pendiente)"

### BUG-249: Toggle CSS especificidad fragil (RESUELTO)
- **Severidad:** BAJA — .toggle-sun/.toggle-moon podian ser sobreescritos por selectores mas amplios
- **Fix:** Scope `.theme-toggle .toggle-*` para mayor especificidad

### BUG-248: Moments interval nunca limpiado (RESUELTO)
- **Severidad:** MEDIA — setInterval de 15s seguia corriendo aunque moment data se recargara
- **Fix:** Guardar en momentPlayInterval, clearInterval antes de crear nuevo

### BUG-247: Magic numbers en moments.js (RESUELTO)
- **Severidad:** BAJA — 5000, 15000, 3000, 20 hardcoded sin contexto
- **Fix:** Constantes MOMENT_DURATION, MOMENT_INTERVAL, MOMENT_FIRST_DELAY, MOMENT_POOL_MAX

### BUG-246: prefers-reduced-motion no respetado (RESUELTO)
- **Severidad:** BAJA — usuarios con accesibilidad reducida veian todas las animaciones
- **Fix:** Media query global que reduce duration a 0.01ms

### BUG-245: Charlas no diferencia sin sesiones vs todas finalizadas (RESUELTO)
- **Severidad:** BAJA — mismo mensaje generico para ambos casos
- **Fix:** "No hay sesiones programadas" vs "Todas las sesiones han finalizado"

### BUG-244: Bootstrap fail sin forma de reintentar (RESUELTO)
- **Severidad:** BAJA — usuario veia "Error cargando datos" sin opcion de retry
- **Fix:** Link "Reintentar" con location.reload()

### BUG-243: Typo "Ubicacion" sin tilde (RESUELTO)
- **Severidad:** BAJA — falta acento en HTML
- **Fix:** `Ubicaci&oacute;n`

### BUG-242: Dead HTML ep-bot-info nunca poblado (RESUELTO)
- **Severidad:** BAJA — div vacio en frame bottom sin JS que lo llene
- **Fix:** Eliminado HTML + CSS bot-left/bot-right

### BUG-241: last_action muestra slug interno (game_spin) en vez de label (RESUELTO)
- **Severidad:** MEDIA — leaderboard mostraba "game_spin" en vez de "Ruleta en vivo"
- **Fix:** PulseController usa PointsService::getConfig() para traducir action key a label

### BUG-240: Nombre evento duplicado en idle (RESUELTO)
- **Severidad:** BAJA — nombre aparecia arriba izquierda (brand) Y abajo izquierda (bot-left)
- **Fix:** Eliminado bot-left, nombre solo en brand-name + ambient center

### BUG-239: Dot verde doble en agenda charlas (RESUELTO)
- **Severidad:** BAJA — sesion live tenia agenda-dot verde + agenda-live-tag con otro dot
- **Fix:** Eliminado agenda-live-tag, solo queda agenda-dot

### BUG-238: Teal usado fuera de gamificacion (RESUELTO)
- **Severidad:** MEDIA — teal (#0D9488) se usaba en eyebrows, badges, timelines, networking. Solo deberia ser gamificacion
- **Fix:** Reemplazo sistematico: live→green, leads→platinum, networking→platinum, eyebrows→ink-50, bars→ink-50

### BUG-237: Pip status conexion siempre verde (RESUELTO)
- **Severidad:** MEDIA — pip del nav arrancaba verde por CSS default aunque socket no estuviera conectado
- **Fix:** Default rojo (offline), JS agrega .online (verde) o .reconnecting (amarillo). Fix especificidad nav.css

---

## 2026-04-24 — Event Pulse RT + Performance 10K (4 bugs)

### BUG-236: session:audience fan-out a 10K sockets (RESUELTO)
- **Severidad:** CRITICA — con 10K usuarios y 10 salones, broadcastAudience generaba ~200K msgs/sec al event room que nadie usaba
- **Causa:** broadcastAudience emitia session:audience a Rooms.event() (todos los usuarios) en vez de un room aislado
- **Fix:** Rooms.pulse(eventId) exclusivo para dashboards Pulse (1-2 sockets). MC sigue via Rooms.session(). App no recibe session:audience

### BUG-235: Sesiones fantasma "live" en Event Pulse (RESUELTO)
- **Severidad:** ALTA — sesiones que terminaron ayer seguian mostrando como "En vivo" en Pulse
- **Causa:** PulseController rooms() solo verificaba actual_end_at === null, sin considerar que publicEnd() ya habia pasado. Si el moderador nunca presiono "Terminar", la sesion quedaba live para siempre
- **Fix:** Agregar check `publicEnd()->isAfter(now())` en la condicion de live. Eliminar fallback a "most recent session"

### BUG-234: viewers[] sin limite en payload session:audience (RESUELTO)
- **Severidad:** MEDIA — con 1000 personas en un salon, el payload tenia 1000 objetos {id, name} (~40KB) enviados a todos
- **Causa:** broadcastAudience recolectaba TODOS los viewers sin limite
- **Fix:** Limitar a max 20 viewers. Pulse muestra max 8 burbujas + badge "+N"

### BUG-233: Counter m-on (En linea) solo se actualizaba cada 5 min (RESUELTO)
- **Severidad:** MEDIA — el counter "En linea" en Pulse solo cambiaba con el bootstrap refresh (5 min)
- **Causa:** socket.js no sumaba EP.sessionViewers al recibir session:audience. Solo el bootstrap cada 5min actualizaba m-on
- **Fix:** Calcular totalOnline sumando todos los EP.sessionViewers al recibir session:audience

---

## 2026-04-23 — Sesion Performance + Async Jobs (5 bugs)

### BUG-232: Redis del wildcard no limpia keys en tests (RESUELTO)
- **Severidad:** MEDIA — tests con cache stale daban falsos positivos
- **Causa:** Redis del con wildcard no limpia keys en tests
- **Fix:** Redis::flushdb()

### BUG-231: points_log sin unique constraint — duplicados posibles en retry (RESUELTO)
- **Severidad:** ALTA — retries podian crear entradas duplicadas de puntos
- **Causa:** points_log sin unique constraint
- **Fix:** Migration unique index + insertOrIgnore

### BUG-230: Trivia answer race condition — check + create sin proteccion (RESUELTO)
- **Severidad:** CRITICA — dos respuestas simultaneas podian ambas pasar el check
- **Causa:** check + create sin proteccion atomica
- **Fix:** firstOrCreate + wasRecentlyCreated

### BUG-229: Trivia closeRound 10K timeout — foreach 10K con awardPoints individual (RESUELTO)
- **Severidad:** CRITICA — closeRound con 10K participantes causaba timeout por foreach con awardPoints individual
- **Causa:** foreach 10K con awardPoints individual
- **Fix:** ProcessTriviaRewardsJob bulk async

### BUG-228: Spin 10K timeout — foreach 10K con 2 queries por participante (RESUELTO)
- **Severidad:** CRITICA — spin con 10K participantes causaba timeout por foreach con 2 queries por participante
- **Causa:** foreach 10K con 2 queries por participante
- **Fix:** ProcessSpinRewardsJob bulk async

---

## 2026-04-23 — Sesion Trivia Kahoot-style (10 bugs)

### BUG-227: loadTrivia llamada antes de definirse — ReferenceError (RESUELTO)
- **Severidad:** MEDIA — setActiveFeature llamaba loadTrivia() que se definia en IIFE posterior
- **Causa:** Orden de ejecucion: setActiveFeature se define antes que initTrivia IIFE
- **Fix:** Guard typeof loadTrivia === 'function'
- **Archivo:** mission-control/app.js

### BUG-226: renderGameTrivia usaba standbyTimer y displayContent inexistentes (RESUELTO)
- **Severidad:** CRITICA — display crasheaba al recibir proyeccion de trivia
- **Causa:** Variables copiadas mal: standbyTimer→_standbyTimer, displayContent→content
- **Fix:** Corregir nombres de variables
- **Archivo:** public/display/session.html

### BUG-225: initGames tenia handlers de trivia huerfanos — crash null addEventListener (RESUELTO)
- **Severidad:** CRITICA — gameTriviaNextBtn/gameTriviaCloseBtn/gameAddQuestion ya no existian en HTML pero los listeners seguian en JS, crash al cargar MC
- **Causa:** Migracion incompleta de trivia de Games a su propio tab
- **Fix:** Eliminar todos los handlers y elementos de trivia del IIFE de initGames
- **Archivo:** mission-control/app.js, mission-control/index.html

### BUG-224: Boton trivia en Games estaba disabled con titulo "Proximamente" (RESUELTO)
- **Severidad:** BAJA — boton de trivia en panel Games tenia disabled y title="Proximamente"
- **Causa:** Placeholder viejo nunca removido
- **Fix:** Removido — trivia ahora vive en su propio tab MC
- **Archivo:** mission-control/index.html

### BUG-223: Toast game:launched decia "Ruleta en curso" para trivia (RESUELTO)
- **Severidad:** BAJA — el label solo chequeaba jackpot, todo lo demas era "Ruleta"
- **Causa:** Ternario simple sin caso trivia
- **Fix:** Record con labels por tipo: spin/jackpot/trivia
- **Archivo:** hooks/useDataInvalidation.ts

### BUG-222: Countdown trivia no se detenia al responder (RESUELTO)
- **Severidad:** MEDIA — despues de responder una pregunta, el timer seguia contando en la app
- **Causa:** useEffect del countdown no observaba myAnswer
- **Fix:** Agregar useEffect separado que limpia el interval cuando myAnswer cambia
- **Archivo:** components/screens/TriviaPanel.tsx

### BUG-221: GameController errores usaban 'error' en vez de 'message' — MC no mostraba mensajes (RESUELTO)
- **Severidad:** MEDIA — apiFetch busca d.message pero backend enviaba d.error, toasts de error vacios
- **Causa:** Inconsistencia en formato de respuesta de error
- **Fix:** Reemplazar todos response()->json(['error' =>]) por ['message' =>]
- **Archivo:** GameController.php (26 ocurrencias)

### BUG-220: configPayload no devolvia feature flags individuales (RESUELTO)
- **Severidad:** ALTA — API devolvia interactive_mode pero no chat_enabled/qna_enabled/polls_enabled/trivia_enabled, frontend no podia derivar activePanel
- **Causa:** configPayload solo retornaba interactive_mode raw
- **Fix:** Derivar flags de interactive_mode en configPayload + derivar activePanel de interactive_mode directamente
- **Archivo:** SessionConfigController.php, useSessionConfig.ts

### BUG-219: effectiveMode mapping no incluia trivia — panel siempre 'none' (RESUELTO)
- **Severidad:** CRITICA — session-stream linea 302 tenia mapping manual hardcodeado que no incluia 'trivia', siempre caia en 'none' mostrando "Interaccion desactivada"
- **Causa:** Se usaba effectiveMode con ternarios en vez de activePanel del config
- **Fix:** Reemplazar mapping manual por activePanel directo de useSessionConfig
- **Archivo:** app/(app)/session-stream/[id].tsx

### BUG-218: publicShow recibia eventId como sessionId — config de sesion incorrecta (RESUELTO)
- **Severidad:** CRITICA — GET /events/{eventId}/sessions/{sessionId}/live-config siempre devolvia config de sesion 1 (eventId) en vez de la sesion real
- **Causa:** publicShow(int $sessionId) solo recibia 1 parametro, Laravel inyectaba el primer parametro de ruta (eventId)
- **Fix:** publicShow(int $eventId, int $sessionId) — recibir ambos parametros
- **Archivo:** SessionConfigController.php

---

## 2026-04-22 — Golden Ticket + Prize Fixes (5 bugs)

### BUG-217: Announcements privados visibles a todos los attendees del mismo rol (RESUELTO)
- **Severidad:** ALTA — announcements con target_attendee_id (ej: "Ganaste el sorteo") se mostraban a todos los attendees del mismo rol, no solo al target
- **Causa:** AnnouncementController filtraba por roles pero no por target_attendee_id
- **Fix:** Separar query: publicos (cacheados por rol, whereNull target_attendee_id) + privados (sin cache, where target_attendee_id = attendee actual)
- **Archivo:** app/Http/Controllers/Api/V1/AnnouncementController.php

### BUG-216: RewardController::myRedemptions() response crash expires_at null (RESUELTO)
- **Severidad:** CRITICA — listar redemptions con prizes (expires_at=null) crasheaba al mapear la respuesta
- **Causa:** `$r->expires_at->toIso8601String()` sin nullsafe
- **Fix:** `$r->expires_at?->toIso8601String()`
- **Archivo:** app/Http/Controllers/Api/V1/RewardController.php

### BUG-215: RewardController::redeem() response crash expires_at null (RESUELTO)
- **Severidad:** MEDIA — aunque redeem() solo crea redemptions con expires_at, la respuesta no usaba nullsafe
- **Causa:** `->toIso8601String()` en campo que podria ser null en futuras extensiones
- **Fix:** `$redemption->expires_at?->toIso8601String()`
- **Archivo:** app/Http/Controllers/Api/V1/RewardController.php

### BUG-214: RewardService::confirm() crash con expires_at null (RESUELTO)
- **Severidad:** CRITICA — confirmar un premio de jackpot (expires_at=null) crasheaba con "Call to a member function isPast() on null"
- **Causa:** abort_if no verificaba null antes de ->isPast()
- **Fix:** `abort_if($redemption->expires_at && $redemption->expires_at->isPast(), 410, ...)`
- **Archivo:** app/Services/RewardService.php

### BUG-213: RewardRedemption::isExpired() crash con expires_at null (RESUELTO)
- **Severidad:** CRITICA — premios tipo prize (jackpot) tienen expires_at=null, isExpired() llamaba ->isPast() en null
- **Causa:** Metodo no contemplaba que prize redemptions no expiran
- **Fix:** Nullsafe operator `$this->expires_at?->isPast()`
- **Archivo:** app/Models/RewardRedemption.php

---

## 2026-04-22 — Agenda end_datetime no se actualizaba en RT

### BUG-212: Hora de fin no se reflejaba en agenda despues de editar en Filament (RESUELTO)
- **Severidad:** ALTA — admin cambiaba hora de fin y la app seguia mostrando la vieja
- **Causa:** `publicEnd()` retorna `adjusted_end_at ?? end_datetime`. Si en algun momento se hizo un delay desde MC, `adjusted_end_at` se seteaba y tenia prioridad permanente sobre `end_datetime`. Al editar `end_datetime` en Filament, la API seguia devolviendo el `adjusted_end_at` viejo.
- **Fix:** `EventSessionObserver::updated()` ahora limpia `adjusted_end_at` via `updateQuietly()` cuando `end_datetime` cambia. Asi `publicEnd()` refleja el nuevo horario.

---

## 2026-04-22 — Auditoria sistema invalidacion RT (10 bugs)

### BUG-211: HTTP response del socket nunca se validaba (RESUELTO)
- **Severidad:** MEDIA — respuestas 4xx/5xx del socket se trataban como exito
- **Fix:** Validar `$response->successful()`, log warning si no es 2xx

### BUG-210: Throttle key se setea ANTES del broadcast — fallo silencioso sin retry (RESUELTO)
- **Severidad:** MEDIA — si HTTP falla, throttle bloquea reintento por 1 segundo
- **Causa:** `Cache::put(throttleKey)` se ejecutaba antes del HTTP POST. Si el POST fallaba, el throttle ya estaba activo.
- **Fix:** Throttle key solo se setea DESPUES de response exitoso. Si falla, retry posible inmediatamente.

### BUG-209: EventObserver cache key modules sin sufijo de rol — no limpia nada (RESUELTO)
- **Severidad:** MEDIA — `Cache::forget("event:{id}:modules")` no matcheaba keys reales `event:{id}:modules:attendee`
- **Fix:** Iterar roles (attendee/vendedor/guest) + vendedor_extra, igual que ModuleObserver

### BUG-208: Docblock InvalidationService dice 200ms, implementacion es 1s (RESUELTO)
- **Severidad:** MEDIA — documentacion inconsistente con implementacion
- **Fix:** Docblock corregido a "1 second"

### BUG-207: EventRoom sin observer — cambios de sala invisibles (RESUELTO)
- **Severidad:** ALTA — renombrar sala no se reflejaba en agenda de la app
- **Causa:** No existia observer para `EventRoom`
- **Fix:** `EventRoomObserver` creado: cache clear agenda + broadcast

### BUG-206: SessionTrack sin observer — cambios de track invisibles (RESUELTO)
- **Severidad:** ALTA — renombrar track o cambiar color no se reflejaba en la app
- **Causa:** No existia observer para `SessionTrack`
- **Fix:** `SessionTrackObserver` creado: cache clear agenda + broadcast

### BUG-205: Speaker y Announcement observers incompletos — uno limpia cache, otro broadcast (RESUELTO)
- **Severidad:** ALTA — doble observer con responsabilidades partidas
- **Causa:** `SpeakerObserver` solo broadcasteaba, `ContentObserver` solo limpiaba cache. Idem `AnnouncementObserver`
- **Fix:** Cada observer dedicado ahora hace cache clear + broadcast. ContentObserver como respaldo

### BUG-204: ModuleObserver limpia cache pero nunca broadcast — app no se entera (RESUELTO)
- **Severidad:** ALTA — cambios de modulos (habilitar/deshabilitar) no llegaban a la app en RT
- **Causa:** Observer solo llamaba `Cache::forget()` + push silencioso, nunca `InvalidationService::broadcast()`
- **Fix:** Agregar `InvalidationService::broadcast($eventId, 'modules')` en created/updated/deleted

### BUG-203: EventObserver isDirty() siempre false en saved() — polls post-evento nunca se activan (RESUELTO)
- **Severidad:** CRITICA — encuestas post-evento nunca se activaban automaticamente
- **Causa:** `isDirty()` en hook `saved()` siempre retorna false porque el modelo ya sincronizo atributos con la DB
- **Fix:** Cambiar a `wasChanged('status')` que funciona correctamente en `saved()`

### BUG-202: broadcastToAttendee llama endpoint inexistente en socket server (RESUELTO)
- **Severidad:** CRITICA — toda invalidacion per-attendee fallaba silenciosamente (404)
- **Causa:** `InvalidationService::broadcastToAttendee()` POSTeaba a `/internal/emit-to-user` que no existia en el socket server
- **Fix:** Endpoint agregado en socket server, usa `attendeeConnections` map para emitir a sockets especificos

---

## 2026-04-22 — Sorteo Ceremony: Rewrite + Bug Fixes (10 bugs)

### BUG-201: Photo src vacio no dispara onerror — imagen rota invisible (RESUELTO)
- **Severidad:** MEDIA — si `photo_url` es null/empty, `src=""` no dispara onerror en todos los browsers
- **Causa:** Celdas del reel usaban `src="${photo_url || ''}"` que es un src vacio
- **Fix:** Si no hay `photo_url`, usar beam directamente como src: `p.photo_url || beamFallback(p.name)`

### BUG-200: Winner beam avatar pixelado — usaba tamaño del reel (RESUELTO)
- **Severidad:** BAJA — beam en reveal se veia borroso
- **Causa:** `beamFallback` usaba `imgSize` del reel (~386px) pero la foto del winner es 320px max. En realidad el beam se pedia a tamaño reel cuando debia ser 320.
- **Fix:** `beamFallback` ahora acepta parametro `size`, winner usa `beamFallback(name, 320)`

### BUG-199: Participants vacio causa crash en ceremony (RESUELTO)
- **Severidad:** ALTA — si backend manda `participants:[]`, `others[random]` da undefined
- **Causa:** No habia fallback cuando la lista de participantes venia vacia
- **Fix:** `if (!others.length) others = participants.length ? participants : [winner]`

### BUG-198: Glow ring desalineado del reel — fotos fuera del borde dorado (RESUELTO)
- **Severidad:** MEDIA — borde dorado no contenia las fotos
- **Causa:** Glow era un `div` separado con tamaño fijo en CSS que no matcheaba el reel responsivo (`min(45vh,420px)`)
- **Fix:** Eliminar div glow separado, usar `outline` directo en el reel con `outline-offset:8px`. Siempre rodea el reel exacto.

### BUG-197: Premio y titulo montados encima del reel (RESUELTO)
- **Severidad:** MEDIA — texto se superponia con las fotos del reel
- **Causa:** `.d-ceremony-info` estaba en el flow normal con `margin-bottom` insuficiente. Al crecer el reel con `min(45vh,420px)`, el espacio no alcanzaba.
- **Fix:** Mover info a `position:absolute; top:0; right:0` — queda al nivel del header, nunca se monta

### BUG-196: Fase participacion mostraba "0 PARTICIPANTES" sin sentido (RESUELTO)
- **Severidad:** MEDIA — confuso para el publico
- **Causa:** El counter de participacion y countdown se mostraban en el display publico. El pool se calcula automaticamente, no hay nada que "unirse".
- **Fix:** Reemplazar counter/countdown por "Preparate..." pulsante. El MC ya tiene el eligible count para el moderador.

### BUG-195: Nombre duplicado en reel — overlay + label debajo (RESUELTO)
- **Severidad:** BAJA — nombre aparecia dentro de la foto Y debajo del reel
- **Causa:** Se renderizaba `.cell-name` overlay dentro de cada celda + `#reelName` debajo del reel simultaneamente
- **Fix:** Quitar overlay de las celdas, dejar solo el label debajo

### BUG-194: Winner name no aparecia en reveal — letters stagger vacias (RESUELTO)
- **Severidad:** ALTA — nombre del ganador no se mostraba
- **Causa:** `gsap.to('.winner-letter', ...)` se agendaba al construir el timeline, pero las letras se creaban dinamicamente en un `call()` posterior. GSAP no encontraba elementos.
- **Fix:** Mover stagger dentro de un `call()` para que ejecute cuando las letras ya existan en DOM

### BUG-193: Confetti no aparecia en winner reveal (RESUELTO)
- **Severidad:** MEDIA — confetti invisible despues del reveal
- **Causa:** CSS `.d-confetti-piece` tenia `animation:confettiFall linear forwards` que competia con GSAP. La CSS animation forzaba opacity a 0, pisando los valores de GSAP.
- **Fix:** Quitar CSS keyframes de confetti, dejar solo GSAP para animar las piezas

### BUG-192: Slot machine 3 reels — feo, demasiado espacio negro, casino feel (RESUELTO)
- **Severidad:** MEDIA — UX/diseño inaceptable para pantalla de evento premium
- **Causa:** Implementacion original usaba 3 columnas de fotos girando (slot machine literal). Se veian 3 puntos focales compitiendo, mucho negro entre reels, aspecto de casino.
- **Fix:** Rewrite completo → "Photo Cascade Ceremony": strip vertical unico con GSAP `power4.out`, 20 celdas max, shockwave, winner reveal con nombre grande (80px) + confetti amber

---

## 2026-04-22 — Live Moments Phase 2: Pool RT + Spin/Jackpot Fixes (15 bugs)

### BUG-191: Standby timer no se limpia en disconnect (RESUELTO)
- **Severidad:** MEDIA — timer seguia corriendo tras desconexion del socket
- **Causa:** clearTimeout + clearInterval no se llamaban al desconectar
- **Fix:** clearTimeout + clearInterval en disconnect handler

### BUG-190: Idle message stuck on error (RESUELTO)
- **Severidad:** MEDIA — mensaje idle quedaba visible despues de un error
- **Causa:** Estado no se restauraba a idle tras un error
- **Fix:** Restore idle state en error handler

### BUG-189: < 2 sectores = pantalla blanca (RESUELTO)
- **Severidad:** ALTA — crear spin con menos de 2 sectores dejaba pantalla en blanco
- **Causa:** spin-wheel lib requiere minimo 2 sectores
- **Fix:** Validation message antes de lanzar

### BUG-188: Spin-wheel module race condition (RESUELTO)
- **Severidad:** MEDIA — modulo spin-wheel fallaba intermitentemente al montar
- **Causa:** Timing issue en inicializacion del canvas
- **Fix:** retry con setTimeout

### BUG-187: CSV formula injection (RESUELTO)
- **Severidad:** ALTA (seguridad) — campos con = + - @ podian ejecutar formulas en Excel
- **Causa:** Export CSV sin sanitizacion de prefijos de formula
- **Fix:** Sanitize prefixes (= + - @) en export

### BUG-186: Jackpot srandmember null → attendee_id=0 (RESUELTO)
- **Severidad:** ALTA — si Redis SRANDMEMBER retornaba null, se asignaba attendee_id=0
- **Causa:** No se verificaba null del resultado de srandmember
- **Fix:** Null check antes de asignar winner

### BUG-185: mt_rand crash con sectors vacio (RESUELTO)
- **Severidad:** CRITICA — mt_rand(0, -1) crasheaba PHP
- **Causa:** sectors array vacio pasaba count()-1 como max a mt_rand
- **Fix:** Early return si sectors vacio

### BUG-184: Race condition double draw — atomic WHERE status=active (RESUELTO)
- **Severidad:** ALTA — dos draws simultaneos podian ejecutarse
- **Causa:** Sin proteccion atomica en cambio de estado
- **Fix:** atomic WHERE status=active en UPDATE

### BUG-183: Race condition double spin — atomic WHERE status=active (RESUELTO)
- **Severidad:** ALTA — dos spins simultaneos podian ejecutarse
- **Causa:** Sin proteccion atomica en cambio de estado
- **Fix:** atomic WHERE status=active en UPDATE

### BUG-182: Race condition double launch — atomic WHERE status=draft (RESUELTO)
- **Severidad:** ALTA — dos launches simultaneos podian crear juego duplicado
- **Causa:** Sin proteccion atomica en cambio de estado
- **Fix:** atomic WHERE status=draft en UPDATE

### BUG-181: Gamificacion invisible — game_spin already in config (RESUELTO)
- **Severidad:** MEDIA — accion de gamificacion no aparecia
- **Causa:** game_spin ya estaba registrado en config
- **Fix:** Verificar duplicados antes de agregar

### BUG-180: Rueda cuadrada (RESUELTO)
- **Severidad:** MEDIA — la rueda se renderizaba como cuadrado
- **Causa:** overflow hidden sin border-radius
- **Fix:** border-radius 50% + overflow hidden

### BUG-179: Pool virtual stale — Redis zombies (RESUELTO)
- **Severidad:** ALTA — participantes desconectados seguian en el pool
- **Causa:** Socket RT no limpiaba pool al desconectar
- **Fix:** Limpiar pool en disconnect handler del socket

### BUG-178: Sectores sin color/weight → rueda gris (RESUELTO)
- **Severidad:** MEDIA — sectores sin configurar se renderizaban grises
- **Causa:** Backend no asignaba defaults de color y weight
- **Fix:** Backend defaults para color y weight en sectores

### BUG-177: Angulo visual no corresponde al sector (RESUELTO)
- **Severidad:** ALTA — la rueda apuntaba a un sector diferente al ganador
- **Causa:** Bug en libreria spin-wheel con calculo de angulos
- **Fix:** Fix en spin-wheel lib para angulos correctos

---

## 2026-04-21 — Kiosk + Staff Check-in (13 bugs)

### BUG-176: HMAC incompatible en StaffCheckinController.resolveAttendeeFromQr (RESUELTO)
- **Severidad:** CRITICA — assign staff siempre fallaba con "QR no valido" para tokens dinamicos
- **Causa:** Implementacion propia usaba formato `{id}.{window}` con sig 12 chars y ventana 30s, pero CheckinService genera `{id}|{event_id}|{window}` con sig 32 chars y ventana 60s
- **Fix:** Delegar a `CheckinService::validateDynamicToken()` como fuente unica de verdad
- **Archivo:** StaffCheckinController.php (resolveAttendeeFromQr)

### BUG-175: assign-staff doble submit al seleccionar room (RESUELTO)
- **Severidad:** MEDIA — tap rapido en room picker podia enviar dos assigns del mismo QR al mismo room
- **Causa:** `handleRoomSelect` no verificaba si ya estaba en estado `assigning`
- **Fix:** Guard `if (scanState.status === 'assigning') return` al inicio
- **Archivo:** app/(app)/assign-staff.tsx

### BUG-174: auto-flush useEffect con stale closure de flush (RESUELTO)
- **Severidad:** MEDIA — el effect usaba `flush` directo como dependencia, que cambiaba en cada render y causaba re-runs innecesarios
- **Causa:** `flush` es un `useCallback` pero sus dependencias cambian, creando nueva referencia cada vez
- **Fix:** `flushRef.current` pattern para evitar dependencia directa en el effect
- **Archivo:** app/(app)/staff-checkin.tsx

### BUG-173: Cola offline descartaba scans fallidos en flush (RESUELTO)
- **Severidad:** ALTA — si scanBatch retornaba errores parciales (ej. NOT_ASSIGNED), flush borraba toda la cola incluyendo scans que podrian reintentarse
- **Causa:** `saveQueue([])` incondicional despues de scanBatch, sin distinguir entre errores permanentes (DEBOUNCE, QR_INVALID) y transitorios
- **Fix:** Solo descartar scans con errores permanentes, re-encolar el resto
- **Archivo:** hooks/useOfflineScanQueue.ts

### BUG-172: acceptAssignment race condition — dos accepts concurrentes (RESUELTO)
- **Severidad:** ALTA — dos requests simultaneos podian ambos leer accepted_at=NULL y ejecutar el update
- **Causa:** Query sin lock, permitia lecturas concurrentes del mismo row
- **Fix:** `lockForUpdate()` en la query de assignment
- **Archivo:** StaffCheckinController.php (acceptAssignment)

### BUG-171: reassign no validaba from_room del mismo evento (RESUELTO)
- **Severidad:** ALTA — admin de evento A podria desactivar assignment de evento B
- **Causa:** `reassign` solo validaba `to_room_id` con `event_id`, pero `from_room_id` se usaba sin verificar pertenencia al evento
- **Fix:** Agregar `firstOrFail()` con `event_id` para from_room antes de desactivar
- **Archivo:** StaffCheckinController.php (reassign)

### BUG-170: RoomAssignmentModal doble tap en aceptar/rechazar (RESUELTO)
- **Severidad:** ALTA — dos taps rapidos enviaban dos API calls, podian activar role dos veces
- **Causa:** `handleAccept` no verificaba `loading` state antes de ejecutar. Entre el tap y el setState async, el segundo tap pasaba el guard.
- **Fix:** Agregar `if (!pending || loading) return` en accept y reject
- **Archivo:** components/ui/RoomAssignmentModal.tsx

### BUG-169: StaffHappeningNow y staff-checkin no respetan tema Lux (RESUELTO)
- **Severidad:** MEDIA — colores hardcoded Noir, BottomSheet invisible en tema Lux
- **Causa:** Componentes creados con tokens Noir estaticos en vez de useTheme()
- **Fix:** Migrado a useTheme() tokens duales, BottomSheet textos/botones theme-aware, boton "Escanear otro" ink #1A1A1A en Lux
- **Archivo:** StaffHappeningNow.tsx, staff-checkin.tsx

### BUG-168: Staff check-in layout aislado en vez de modulo (RESUELTO)
- **Severidad:** MEDIA — staff perdia acceso a agenda, networking, etc.
- **Causa:** Implementacion inicial redirigia a Stack separado sin tabs. El usuario esperaba la misma experiencia que el vendedor (app completa + modulo extra).
- **Fix:** Revertir redirect, agregar como modulo en ModuleMenu y StaffHappeningNow card en home
- **Archivo:** _layout.tsx, ModuleMenu.tsx, index.tsx

### BUG-167: roomCheckinApi usaba api como funcion callable (RESUELTO)
- **Severidad:** ALTA — staff-checkin mostraba "Sin salones asignados" siempre
- **Causa:** `api` es un objeto con `.get()/.post()`, no una funcion. `api<T>(path)` fallaba silenciosamente.
- **Fix:** Cambiar a `api.get<T>(path)` y `api.post<T>(path, body)`
- **Archivo:** lib/roomCheckinApi.ts

### BUG-166: Kiosko socket WebSocket error en consola (RESUELTO)
- **Severidad:** BAJA — error en consola, no afecta funcionalidad
- **Causa:** Kiosko enviaba totem_token al socket server que espera Bearer Sanctum token. Socket rechazaba con 401.
- **Fix:** Eliminar conexion socket del kiosko. Ping HTTP cada 10s es suficiente para actualizaciones.
- **Archivo:** useRoomTotem.ts (socket removed)

### BUG-165: Manifest endpoint crash — undefined variable $now (RESUELTO)
- **Severidad:** ALTA — manifest seguia con 500 despues del fix de BUG-164
- **Causa:** Variable `$now` fue eliminada en el refactor pero seguia usandose en `generated_at`
- **Fix:** Cambiar `$now->toISOString()` a `now()->toISOString()`
- **Archivo:** RoomCheckinController.php (manifest method)

### BUG-164: Manifest endpoint crash — is_banned column not found (RESUELTO)
- **Severidad:** ALTA — manifest retornaba 500, kiosko no cargaba cache de nombres
- **Causa:** Query usaba `get(['id','user_id','checked_in_at','is_banned'])` pero attendees no tiene columna `is_banned`, el ban esta en tabla separada `attendee_bans`
- **Fix:** Remover `is_banned` del select, query separada a `AttendeeBan` con flip() para lookup rapido
- **Archivo:** RoomCheckinController.php (manifest method)

---

## 2026-04-21 — Session Lifecycle + Mission Control + Agenda RT (9 bugs)

### BUG-163: Kiosk ping ignora adjusted_end_at — muestra hora original tras delay (RESUELTO)
- **Severidad:** ALTA — kiosk mostraba hora de fin sin reflejar el retraso
- **Consecuencia:** Moderador retrasa sesion 15 min desde MC, pero el totem en la puerta del salon sigue mostrando la hora original. Asistentes que miran la pantalla creen que la sesion termina antes. Progress bar tambien incorrecta.
- **Causa:** `RoomCheckinController::ping()` usaba `$s->actual_end_at ?? $s->end_datetime` ignorando `adjusted_end_at` (el campo que guarda el delay)
- **Fix:** Cambiar a `$s->actual_end_at ?? $s->publicEnd()` — `publicEnd()` ya prioriza adjusted sobre original
- **Archivo:** RoomCheckinController.php:95

### BUG-162: Push de delay incluia asistentes de sesiones pasadas (RESUELTO)
- **Severidad:** BAJA — notificacion innecesaria a gente que favorito sesiones de hace meses
- **Consecuencia:** Si un salon tuvo un evento hace 6 meses y se reusa, los asistentes del evento viejo que favoritaron sesiones en ese salon recibian push "Agenda retrasada X min" sin contexto.
- **Causa:** Query de favoritos no filtraba por fecha, incluia todas las sesiones del salon sin importar cuando fueron
- **Fix:** Filtro `where('start_datetime', '>=', now()->subHours(2))` para solo incluir sesiones recientes
- **Archivo:** SessionConfigController.php:382

### BUG-161: MC segundo moderador no recibia timer ni stop al cambiar estado (RESUELTO)
- **Severidad:** MEDIA — si dos moderadores abrian MC, el segundo no veia el cronometro correcto
- **Consecuencia:** Moderador 1 inicia sesion. Moderador 2 recibe evento socket `session:started` pero no iniciaba el timer — mostraba "En vivo" sin cronometro. Al finalizar, timer del moderador 2 seguia corriendo.
- **Causa:** Socket listeners para session:started/ended/cancelled solo cambiaban `sessionState` y llamaban `updateControlUI()`, sin llamar `startLiveTimer()`/`stopLiveTimer()` ni usar `actual_start_at` del payload
- **Fix:** Iniciar timer con `actual_start_at` del server al recibir started, detener en ended/cancelled
- **Archivo:** public/mission-control/app.js:1607-1609

### BUG-160: Agenda app no actualizaba horarios en tiempo real (RESUELTO)
- **Severidad:** ALTA — moderador cambiaba horario, asistentes veian hora vieja hasta reabrir app
- **Consecuencia:** Titulo, descripcion y otros campos SI se actualizaban RT. Pero start/end NO. El asistente veia "10:00 AM" cuando la sesion ya estaba movida a "10:30 AM". Llegaba tarde o se confundia.
- **Causa:** 3 problemas simultaneos:
  1. MMKV disk cache (`initialData`) restauraba datos stale al re-montar componentes
  2. FlashList `extraData` no incluia la data de sesiones, no forzaba re-render al cambiar horarios
  3. `ENTITY_KEYS['agenda']` solo invalidaba `['agenda']`, no `['mi-agenda']` — favoritos nunca se refrescaban
- **Fix:** (1) `deleteCached()` del MMKV al recibir invalidation socket, (2) agregar `sessionsForDay` a extraData, (3) agregar `'mi-agenda'` a ENTITY_KEYS
- **Archivos:** useDataInvalidation.ts, AgendaScreen.tsx

### BUG-159: Cancelar sesion retrasada no revertia el delay en la siguiente (RESUELTO)
- **Severidad:** ALTA — la siguiente sesion quedaba desplazada sin razon
- **Consecuencia:** Si sesion A tenia +15 min de delay (empujando sesion B), y luego A se cancelaba, sesion B seguia desplazada +15 min innecesariamente. En un dia con 8 sesiones, esto podia acumular 30+ min de gap fantasma.
- **Causa:** `cancel()` solo seteaba `cancelled_at` sin verificar si habia un delay activo que revertir
- **Fix:** Si la sesion cancelada tenia `adjusted_end_at`, calcular el delay y revertirlo en la siguiente sesion
- **Archivo:** SessionConfigController.php:242-249
- **Test nuevo:** `test_cancel_reverts_delay_on_next_session`

### BUG-158: start() permitia iniciar sesion finalizada o cancelada (RESUELTO)
- **Severidad:** ALTA — moderador podia "reiniciar" una sesion terminada, corrompiendo datos de asistencia
- **Consecuencia:** Si moderador clickeaba "Iniciar" en una sesion ya finalizada (por error de UI o segundo MC), se sobreescribia `actual_start_at`. Todas las metricas de asistencia (duracion, check-in/out) quedaban invalidas.
- **Causa:** Solo se validaba `actual_start_at` (ya iniciada), sin verificar `actual_end_at` ni `cancelled_at`
- **Fix:** Guards para ALREADY_ENDED y CANCELLED antes del check de ALREADY_STARTED
- **Archivo:** SessionConfigController.php:148
- **Tests nuevos:** `test_start_rejects_already_ended`, `test_start_rejects_cancelled`

### BUG-157: Delay podia mover sesiones ya iniciadas (RESUELTO)
- **Severidad:** ALTA — sesion en vivo se movia en la agenda, confundiendo asistentes
- **Consecuencia:** Si la sesion B ya estaba en vivo y el moderador retrasaba sesion A, sesion B se movia en la agenda publica. Asistentes en B veian "Sesion en vivo" con horario futuro, inconsistencia critica.
- **Causa:** `adjustNextSession()` buscaba la siguiente sesion por `start_datetime` sin excluir las que ya tienen `actual_start_at`
- **Fix:** Agregar `->whereNull('actual_start_at')` al query
- **Archivo:** SessionConfigController.php:334
- **Test nuevo:** `test_delay_does_not_move_already_started_next`

### BUG-156: Archivo .ics de calendario ignora delays — hora original (RESUELTO)
- **Severidad:** ALTA — usuario descarga sesion al calendario y la hora no refleja el retraso
- **Consecuencia:** Si una sesion fue retrasada 30 min, el .ics seguia mostrando la hora original. El asistente llegaba 30 min antes al salon vacio, o perdia el inicio real.
- **Causa:** Endpoint calendar usaba `$session->end_datetime` (hora original) en vez de `$session->publicEnd()` (hora ajustada con delay)
- **Fix:** Cambiar a `publicEnd()` que prioriza `adjusted_end_at` sobre `end_datetime`
- **Archivo:** AgendaController.php:63

### BUG-155: Carbon mutation corrompe duracion de siguiente sesion al retrasar (RESUELTO)
- **Severidad:** CRITICA — la siguiente sesion en el salon quedaba con duracion 0 minutos
- **Consecuencia:** Si Salon A tiene sesion de 60 min y se retrasa 10 min, la siguiente sesion pasaba de 60 min a 0 min de duracion (start y end iguales). En la agenda publica la sesion aparecia como instantanea, imposible de entrar al stream.
- **Causa:** `addMinutes()` de Carbon MUTA el objeto en lugar de crear uno nuevo. PHP evalua los valores del array secuencialmente: el primer valor muta el Carbon, el segundo usa el ya-mutado. Ambos campos (`start_datetime`, `end_datetime`) terminan apuntando al mismo valor.
- **Fix:** `->copy()->addMinutes()` para crear instancias independientes
- **Archivo:** SessionConfigController.php:350-354 (adjustNextSession)
- **Test nuevo:** `test_delay_preserves_next_session_duration`

---

## 2026-04-20 — Mission Control: Config Streaming + About Fix (7 bugs)

### BUG-154: Session stats crash — null component en infolist schema (RESUELTO)
- **Severidad:** ALTA — pagina /admin/event-sessions/{id}/stats crasheaba completamente
- **Causa:** Secciones condicionales (top question, polls) retornaban `null` en el array del schema cuando no habia datos. Filament no acepta null como componente.
- **Fix:** Spread operator `...($condition ? [Section] : [])` en vez de ternario con null
- **Archivo:** ViewSessionStats.php
- **Commit:** e9eee0a

### BUG-153: MC tareas texto poco legible — color gris medio (RESUELTO)
- **Severidad:** BAJA — texto de tareas usaba var(--t2) gris, poca legibilidad
- **Fix:** Cambiado a var(--t) blanco principal
- **Archivo:** styles.css

### BUG-152: MC about section margenes vacios sin speakers/descripcion (RESUELTO)
- **Severidad:** BAJA — divs vacios dejaban margin-bottom:10px sin contenido visible
- **Causa:** aboutSpeaker y aboutDesc se renderizaban como elementos vacios
- **Fix:** display:none cuando no hay contenido
- **Archivo:** app.js

### BUG-151: MC stream_iframe acepta HTML arbitrario — vector XSS (RESUELTO)
- **Severidad:** ALTA — admin podia inyectar scripts via campo stream_iframe
- **Causa:** Validacion solo era nullable|string|max:2000, sin sanitizacion
- **Fix:** strip_tags() solo permite tag iframe
- **Archivo:** SessionConfigController.php

### BUG-150: MC apiFetch crasheaba con respuestas error no-JSON (RESUELTO)
- **Severidad:** MEDIA — si el server devuelve HTML en error 500, r.json() lanzaba uncaught exception
- **Causa:** apiFetch asumia que todas las respuestas error eran JSON
- **Fix:** Verificar content-type antes de parsear JSON en errores
- **Archivo:** app.js

### BUG-149: MC custom_url en modal config causaba error 422 (RESUELTO)
- **Severidad:** ALTA — al guardar config streaming, custom_url pasaba por validacion de dominio whitelist y fallaba
- **Causa:** El modal enviaba custom_url que se valida con validateEmbedDomain. Campo duplicado con tab Custom
- **Fix:** Eliminado custom_url del modal config (ya se gestiona en tab Custom)
- **Archivo:** app.js, index.html

### BUG-148: MC boton config streaming invisible en desktop (RESUELTO)
- **Severidad:** MEDIA — boton usaba clase mc-drawer-btn que tiene display:none en desktop
- **Causa:** Clase compartida con el boton hamburguesa del sidebar, oculto hasta tablet
- **Fix:** Nueva clase mc-header-btn con display:flex siempre visible
- **Archivo:** index.html, styles.css

---

## 2026-04-20 — Sesion Quick Wins + Stand Stats + QA (7 bugs)

### BUG-147: Tests BanTest fallaban por activated_at null (RESUELTO)
- **Severidad:** BAJA — solo tests, no produccion
- **Causa:** BanController ahora requiere `activated_at` para enviar push, pero el test creaba users sin ese campo
- **Fix:** Agregar `['activated_at' => now()]` al factory del target user
- **Archivo:** `tests/Feature/Admin/BanTest.php:30`
- **Commit:** 53a535c

### BUG-146: handleRefresh sin error handling — UI congelada si refetch falla (RESUELTO)
- **Severidad:** MEDIA — pull-to-refresh se queda girando infinitamente si hay error de red
- **Causa:** `await refetch()` sin try/catch, `setRefreshing(false)` nunca se ejecutaba en caso de error
- **Fix:** Wrap en `try { await refetch(); } finally { setRefreshing(false); }`
- **Archivos:** `stand-stats.tsx:137`, `stand-contacts.tsx:146`
- **Commit:** ed1f83a

### BUG-145: resolveAvatarUrl llamada con firma incorrecta en stand-contacts (RESUELTO)
- **Severidad:** MEDIA — fotos de solicitudes de contacto se veian en blanco
- **Causa:** `resolveAvatarUrl(att.name)` pasaba nombre como primer argumento (photoUrl), funcion interpretaba el nombre como URL y `fixStorageUrl("Laura Martinez")` retornaba URL invalida
- **Fix:** Cambiar a `resolveAvatarUrl(att.photo_url, att.name)`
- **Archivo:** `app/(app)/stand-contacts.tsx:52`
- **Commit:** ed1f83a

### BUG-144: Polling innecesario en encuestas, gamification y passport (RESUELTO)
- **Severidad:** MEDIA — 6,000 req/min con 500 usuarios sin necesidad
- **Causa:** `refetchInterval` de 15-30s en 3 hooks aunque encuestas ya tenia socket y gamification/passport no necesitaban polling
- **Fix:** Eliminado refetchInterval, agregado socket invalidation targeted via `broadcastToAttendee()`. Leaderboard usa `staleTime: 60s` + `refetchOnWindowFocus`
- **Archivos:** `encuestas.tsx:37`, `useGamification.ts:58,71`, `usePassport.ts:32`, `useDataInvalidation.ts:14`, `PointsService.php:104`, `LeadController.php:159`
- **Commit:** 53a535c + ed1f83a

### BUG-143: Session detail UI inconsistente — colores hardcodeados (RESUELTO)
- **Severidad:** MEDIA — pantalla se veia diferente al resto en dark/light mode
- **Causa:** Card de hora/ubicacion usaba `rgba(255,255,255,0.03)`, botones usaban `#FFF0F3`, `#F0F2F5`, fotos con `#151515` hardcoded en vez de tokens del theme
- **Fix:** Reemplazado por GlassCard, GlassButton, `surface.backgroundElevated`, `surface.low`
- **Archivo:** `app/(app)/session/[id].tsx`
- **Commit:** ed1f83a

### BUG-142: Push ban llega aunque usuario no inicio sesion / esta en onboarding (RESUELTO)
- **Severidad:** ALTA — notificacion de ban en onboarding, UX confuso
- **Causa:** 3 problemas: (1) push token se registraba durante onboarding antes de completar, (2) BanController enviaba push sin verificar `activated_at`, (3) NotificationController no filtraba usuarios baneados en notificaciones masivas
- **Fix:** (1) Guard `onboarding_seen` en useNotifications, (2) check `activated_at` en BanController, (3) `whereDoesntHave('activeBan')` en NotificationController
- **Archivos:** `hooks/useNotifications.ts:102`, `BanController.php:69`, `NotificationController.php:80`
- **Commit:** 53a535c + ed1f83a

### BUG-141: Reload Expo manda al onboarding — race condition hydrate (RESUELTO)
- **Severidad:** ALTA — usuario autenticado pierde sesion al recargar
- **Causa:** `(app)/_layout.tsx` evaluaba `if (!token)` antes de que `hydrate()` terminara de leer de SecureStore. Token era `null` por defecto, no porque el user no estuviera autenticado.
- **Fix:** Agregar `if (!isHydrated) return null` antes del check de token
- **Archivo:** `app/(app)/_layout.tsx:55`
- **Commit:** ed1f83a

---

## 2026-04-20 — QA Hallazgos (no bugs, mejoras pendientes)

- **QA-01:** Colores hardcodeados trending — RESUELTO: constante STATUS_COLORS en stand-stats.tsx
- **QA-02:** require('expo-router') dinamico — RESUELTO: import estatico `import { router } from 'expo-router'`
- **QA-03:** debounceTimers leak — RESUELTO: cleanup en return del useEffect (clearTimeout + batchTimer)

---

## 2026-04-19 — Sesion Mission Control Display + Metricas + Moderacion (13 bugs)

### BUG-140: results endpoint crash por first_name en attendees (RESUELTO)
- **Severidad:** ALTA — pending_answers query fallaba con "Unknown column first_name"
- **Causa:** Query usaba `with('attendee:id,first_name,last_name')` pero attendees no tiene esos campos, el nombre viene de User
- **Fix:** Cambiar a `with('attendee.user:id,name')`
- **Archivo:** PollController.php (results method)

### BUG-139: open_text answers sin moderacion en display publico (RESUELTO)
- **Severidad:** CRITICA — cualquier texto escrito por asistentes salia directamente en pantalla LED sin filtro
- **Causa:** No existia sistema de moderacion para respuestas de texto abierto
- **Fix:** Campo `is_approved` en live_poll_votes (default false para open_text), modal de moderacion en MC, endpoints approve/reject/batch, display solo muestra aprobadas
- **Archivo:** Migracion, LivePollVote model, PollController, app.js, styles.css, index.html

### BUG-138: YouTube iframe overlay bloqueaba controles (RESUELTO)
- **Severidad:** MEDIA — no se podia subir volumen ni interactuar con player YouTube
- **Causa:** `.mc-stream-top` con z-index:2 cubria toda la parte superior del iframe
- **Fix:** `pointer-events:none` en el overlay, `pointer-events:auto` solo en los hijos (chip, fullscreen btn)
- **Archivo:** public/mission-control/styles.css

### BUG-137: navigator.clipboard undefined en HTTP (RESUELTO)
- **Severidad:** MEDIA — boton copiar enlace LED no funcionaba en desarrollo (HTTP)
- **Causa:** `navigator.clipboard` solo existe en contextos seguros (HTTPS/localhost)
- **Fix:** Fallback con `textarea + execCommand('copy')` para HTTP
- **Archivo:** public/mission-control/app.js (copyText function)

### BUG-136: Keyboard shortcuts activos en TEXTAREA (RESUELTO)
- **Severidad:** BAJA — escribir "1" en pin modal cambiaba al tab Chat
- **Causa:** Filter solo excluia INPUT y SELECT, no TEXTAREA
- **Fix:** Agregar TEXTAREA al filtro de keydown
- **Archivo:** public/mission-control/app.js

### BUG-135: apiFetch crash en DELETE sin JSON body (RESUELTO)
- **Severidad:** MEDIA — rechazar respuesta podia crashear si backend devolvia 204 o body vacio
- **Causa:** `r.json()` siempre se llamaba sin verificar content-type
- **Fix:** Verificar content-type contiene `application/json` y status !== 204 antes de parsear
- **Archivo:** public/mission-control/app.js (apiFetch)

### BUG-134: chat:history sobreescribia msgCount de Redis (RESUELTO)
- **Severidad:** MEDIA — counter de mensajes bajaba de 500 a 20 al reconectar
- **Causa:** `msgCount = msgs.length` (historial max 20) reemplazaba el count real de Redis
- **Fix:** Solo actualizar msgCount desde historial si Redis no ha enviado un count mayor
- **Archivo:** public/mission-control/app.js

### BUG-133: Duplicate socket.on('poll:updated') listener en MC (RESUELTO)
- **Severidad:** BAJA — doble fetch de resultados en cada update, race condition potencial
- **Causa:** Un listener para handlePollUpdate (linea 474) y otro para refreshModList (linea 877)
- **Fix:** Integrar refresh del modal dentro de handlePollUpdate, eliminar listener duplicado
- **Archivo:** public/mission-control/app.js

### BUG-132: Respuestas aprobadas en batch salen de golpe en display (RESUELTO)
- **Severidad:** MEDIA — 10 respuestas aprobadas simultaneamente aparecian todas de golpe, no se leian
- **Causa:** Display renderizaba todas las nuevas inmediatamente sin delay
- **Fix:** Cola de presentacion client-side (textQueue): despacha 1 respuesta cada 1.8s, el moderador aprueba cuando quiera
- **Archivo:** public/display/session.html (textQueue, drainTextQueue, showNextText)

### BUG-131: Aprobar todas dispara rate limit 429 (RESUELTO)
- **Severidad:** ALTA — boton "Aprobar todas" en MC lanzaba N requests simultaneos, Laravel rate limiter los bloqueaba
- **Causa:** `Promise.all(ids.map(id => apiFetch(...)))` — un POST por voto
- **Fix:** Nuevo endpoint `POST /admin/polls/votes/approve-batch` que acepta array vote_ids, 1 sola query
- **Archivo:** PollController.php (approveVoteBatch), routes/api/admin.php, app.js

### BUG-130: Open text empuja titulo fuera de pantalla (RESUELTO)
- **Severidad:** ALTA — respuestas crecian infinito, titulo desaparecia del viewport
- **Causa:** Container sin altura fija ni overflow hidden, items se acumulaban sin limite
- **Fix:** `.d-poll` con flex column height:100%, `.d-text-scroll` con flex:1 overflow:hidden, mask-image gradient top, max 20 items DOM
- **Archivo:** public/display/session.html (CSS + JS)

### BUG-129: Animaciones display se resetean en cada voto (RESUELTO)
- **Severidad:** MEDIA — barras parpadean y se reinician con cada poll:updated
- **Causa:** `renderPollResults` usaba `innerHTML` para reconstruir todo el DOM en cada update, reiniciando CSS animations
- **Fix:** Separar `renderPollFull` (primera carga con animaciones) de `updatePollInPlace` (solo cambia widths y counters via CSS transition)
- **Archivo:** public/display/session.html

### BUG-128: Display LED pierde proyeccion al refrescar (RESUELTO)
- **Severidad:** ALTA — operador de pantalla pierde contenido al recargar browser
- **Causa:** Estado de proyeccion (que poll se muestra) solo existia como evento socket transitorio, sin persistencia
- **Fix:** Guardar en Redis `display:active:session:{id}` (TTL 4h) al proyectar. En join:session, socket envia estado guardado al display
- **Archivo:** eventos-socket/src/chat.ts (display:project handler + join:session)

---

## 2026-04-18 — Sesion Mission Control QA Live (28 bugs)

### BUG-127: Mission Control metricas se pierden al refrescar (RESUELTO)
- **Severidad:** MEDIA — msgCount vuelve a 0 al recargar pagina
- **Causa:** Counter es variable JS client-side. Redis guarda ultimos 20 mensajes pero no el count total.
- **Fix:** exactamente el previsto — Redis INCR `chat:count:session:{id}` por mensaje.
- **Verificado 2026-08-01** (auditoria de vigencia, la cadena ya estaba completa y sin
  marcar): `eventos-socket/src/chat.ts:394` incrementa · `:289-291` lo emite al socket
  que entra · `index.ts:415` lo sirve · `mission-control/app.js:926-928` adopta
  `d.chatCount` cuando supera al contador local.

### BUG-126: Toast emoji engana — dice "activado" sin guardar (RESUELTO)
- **Severidad:** MEDIA — moderador cree que emoji only esta activo pero no se guardo
- **Causa:** Toggle mostraba toast inmediato pero el cambio solo se aplicaba al dar "Guardar" manualmente
- **Fix:** Auto-save al togglear emoji only y slow mode (llama `saveConfig()` directamente)
- **Archivo:** `public/mission-control/app.js`

### BUG-125: Mission Control poll form muestra opciones en star_rating/open_text (RESUELTO)
- **Severidad:** MEDIA — UX confusa, inputs de opciones visibles cuando no aplican
- **Causa:** Al cambiar tipo de encuesta en el selector, los inputs de "Opcion 1/2" no se ocultaban
- **Fix:** `updatePollFormType()` oculta `#pollOptsContainer` y `#pollAddOpt` cuando tipo no es multiple_choice
- **Archivo:** `public/mission-control/app.js`

### BUG-124: App crash RangeError status 0 cuando backend/socket cae (RESUELTO)
- **Severidad:** CRITICA — app crashea con `RangeError: Failed to construct 'Response': status 0`
- **Causa:** `fetch()` lanza error crudo cuando servidor no responde (network error, timeout). React Native intenta construir `Response` con status 0 (fuera del rango 200-599). React Query reintentaba el error crudo.
- **Fix:** api.ts: catch en fetch → `ApiError(0, null, msg, 'NETWORK_ERROR')` tanto en `request()` como `upload()`. React Query retry inteligente: no reintenta 401/403/404/422, si reintenta network errors y 5xx hasta 2 veces.
- **Archivos:** `lib/api.ts`, `app/_layout.tsx`

### BUG-123: PinnedBanner invisible en ambos temas (RESUELTO)
- **Severidad:** ALTA — mensaje anclado no se ve, feature roto visualmente
- **Causa:** `surface.medium` es `rgba(255,255,255,0.04)` en Noir y `rgba(0,0,0,0.04)` en Lux — ambos invisibles. Ademas PinnedBanner creaba su PROPIO socket (conexion duplicada innecesaria).
- **Fix:** Reescrito: recibe message/author como props (sin socket propio). Usa `surface.backgroundElevated` (visible). Integrado dentro de ChatPanel.tsx y session-chat/[id].tsx. Eliminado de session-stream/[id].tsx.
- **Archivos:** `components/ui/PinnedBanner.tsx`, `components/screens/ChatPanel.tsx`, `app/(app)/session-chat/[id].tsx`, `app/(app)/session-stream/[id].tsx`

### BUG-122: PollSlides estrellas rojas en Lux — accent del evento como color estrella (RESUELTO)
- **Severidad:** MEDIA — estrellas se ven rojas/feas cuando accent del evento es rojo
- **Causa:** StarRating usaba `accent` del evento como color de estrellas. Si accent=#ff0000, estrellas rojas. Ademas sombras `theme.shadow.sm` en Lux creaban cuadrados blancos feos.
- **Fix:** Color gold fijo `#F5B740` para estrellas (no depende de accent). Sombras eliminadas de options y container. Blur Lux reducido de 60 a 10, fondo 95% opaco.
- **Archivo:** `components/screens/PollSlides.tsx`

### BUG-121: cooldown no se limpia cuando slowModeSeconds cambia a 0 (RESUELTO)
- **Severidad:** MEDIA — usuario queda con countdown activo aunque admin desactivo slow mode
- **Fix:** useEffect con dependencia slowModeSeconds, clearInterval si <= 0
- **Archivo:** ChatPanel.tsx

### BUG-120: response unwrapping incorrecto en useSessionConfig (RESUELTO)
- **Severidad:** ALTA — fallback resp podria mergear shape incorrecto al config
- **Fix:** Usar resp?.data con validacion typeof object
- **Archivo:** useSessionConfig.ts

### BUG-119: token flood en personal_access_tokens (RESUELTO)
- **Severidad:** MEDIA — cada visita al monitor creaba token sin limpiar
- **Fix:** Eliminar tokens MC anteriores de la misma sesion antes de crear nuevo
- **Archivo:** routes/web.php

### BUG-118: sesiones soft-deleted no excluidas en ruta monitor (RESUELTO)
- **Severidad:** ALTA — podria servir monitor de sesion eliminada
- **Fix:** Usar withoutTrashed() explicito en findOrFail
- **Archivo:** routes/web.php

### BUG-117: evento inactivo permite abrir monitor (RESUELTO)
- **Severidad:** MEDIA — monitor funciona en eventos pausados/cancelados
- **Fix:** Verificar event.is_active antes de generar token
- **Archivo:** routes/web.php

### BUG-116: custom_enabled + interactive_mode coexisten sin validacion (RESUELTO)
- **Severidad:** BAJA — estado inconsistente en BD
- **Fix:** Si custom_enabled=true, forzar interactive_mode=none en controller
- **Archivo:** SessionConfigController.php

### BUG-115: Poll results sin validacion de shape (RESUELTO)
- **Severidad:** MEDIA — si r.questions no existe, rendering crashea
- **Fix:** Verificar r && r.questions antes de cachear
- **Archivo:** mission-control/app.js

### BUG-114: API response sin validacion de shape en config load (RESUELTO)
- **Severidad:** MEDIA — si API retorna shape inesperado, falla silenciosamente
- **Fix:** Validar r.data existe y es object antes de usar
- **Archivo:** mission-control/app.js, useSessionConfig.ts

### BUG-113: onclick inline en botones Q&A moderacion (RESUELTO)
- **Severidad:** MEDIA — onclick con q.id y status en strings HTML
- **Fix:** Event delegation con data-qid y data-status en qnaList
- **Archivo:** mission-control/app.js

### BUG-112: onclick inline en lista baneados del monitor (RESUELTO)
- **Severidad:** MEDIA — anti-pattern XSS, onclick con datos dinamicos
- **Fix:** Event delegation con data-aid en bannedList
- **Archivo:** mission-control/app.js

### BUG-111: PollSlides colores hardcoded no coinciden con tema (RESUELTO)
- **Severidad:** MEDIA — encuesta se ve con accent rojo, fondo blanco inconsistente
- **Causa:** PollSlides usaba rgba dark hardcoded. Migrado a useTheme() pero el accent del evento estaba en #ff0000.
- **Fix:** migrado a useTheme(). Accent cambiado a #1A1A1A.
- **Verificado 2026-08-01** (auditoria de vigencia): `PollSlides.tsx` deriva del tema
  (`theme.isDark`, `theme.blur.tint`). Los colores literales que quedan NO son deuda,
  son decisiones posteriores de Kamilo: `#B5A68B` es la dorada unificada
  ([[project_platinum_gold]]) y el verde/rojo de estado sigue el criterio del
  SurveyDeck (cierre en verde, NO accent — el accent puede ser rojo y leerse como
  alarma). El "falta pulido visual" era apreciacion, no defecto.
- **Archivo:** PollSlides.tsx, PollPanel.tsx, QnAPanel.tsx

### BUG-110: poll sync — PollSlides mantenia state del poll anterior (RESUELTO)
- **Severidad:** ALTA — al lanzar nueva encuesta, app mostraba "Gracias por responder" del poll cerrado
- **Causa:** React reutilizaba el componente PollSlides sin reiniciar `useState(currentIdx)`. El currentIdx quedaba en totalQ del poll anterior.
- **Fix:** Agregar `key={activePoll.id}` en PollPanel para forzar remount
- **Archivo:** PollPanel.tsx, useChat.ts
- **Commit:** ca590f9

### BUG-109: emitConfigUpdate usaba secret incorrecto (RESUELTO)
- **Severidad:** ALTA — socket server rechazaba config updates del backend (401)
- **Causa:** Controller usaba `config('services.socket.secret')` que era vacio. El correcto es `config('services.socket.internal_secret')`
- **Fix:** Cambiar a `internal_secret`
- **Archivo:** SessionConfigController.php
- **Commit:** bfeccf1

### BUG-108: abort(422) retornaba HTML en API JSON (RESUELTO)
- **Severidad:** MEDIA — clientes recibían HTML en vez de JSON al enviar URL no permitida
- **Causa:** `abort(422, 'mensaje')` genera respuesta HTML por defecto en Laravel
- **Fix:** Usar `ValidationException::withMessages()` que retorna JSON
- **Archivo:** SessionConfigController.php
- **Commit:** 4e8caaf

### BUG-107: '' literal not terminated — script tag roto por HTML en string JS (RESUELTO)
- **Severidad:** CRITICA — monitor no cargaba, todo el JS fallaba
- **Causa:** HTML embebido en strings JS (srcdoc con `</style></head>`) rompia el parser HTML del browser
- **Fix:** Separar en archivos: mission-control/index.html + styles.css + app.js
- **Archivo:** public/mission-control/*
- **Commit:** 201aeb1

### BUG-106: cookies same-origin causaban 403 en fetch (RESUELTO)
- **Severidad:** CRITICA — PATCH/GET desde monitor daba 403 siempre en browser
- **Causa:** Browser envia cookies automaticamente en same-origin fetch (default). Laravel statefulApi priorizaba cookie sesion web (usuario anonimo) sobre Bearer token.
- **Fix:** `credentials: 'omit'` explicito en fetch — Bearer token only
- **Archivo:** mission-control/app.js
- **Commit:** 87427a6

### BUG-105: XSS en onclick inline del chat monitor (RESUELTO)
- **Severidad:** CRITICA — inyeccion de codigo via mensajes de chat con comillas
- **Causa:** `escAttr()` con comillas simples en onclick inline no era seguro. HTML entities se decodifican dentro de atributos.
- **Fix:** Event delegation con data attributes + msgDataMap (no mas onclick inline)
- **Archivo:** chat-monitor.html
- **Commit:** 4e8caaf

### BUG-104: panel switching no funcionaba en monitor HTML (RESUELTO)
- **Severidad:** ALTA — click en tabs Q&A/Polls/Custom no cambiaba el panel visible
- **Causa:** CSS clase `.panel` era demasiado generica (conflicto con panel-header del sidebar). Luego display:none/flex peleaba con clase .visible.
- **Fix:** Usar IDs directos con style.display + setTimeout para clase .active
- **Archivo:** chat-monitor.html (luego mission-control/app.js)
- **Commit:** varios

### BUG-103: CSRF 419 en PATCH desde Mission Control monitor (RESUELTO)
- **Severidad:** ALTA — no se podia guardar cambios desde el monitor
- **Causa:** HTML servido por ruta web Laravel seteaba cookies de sesion. fetch enviaba cookies (same-origin). Laravel statefulApi aplicaba CSRF verification al detectar cookie.
- **Fix:** `credentials: 'omit'` en fetch + `validateCsrfTokens(except: ['api/*'])`
- **Archivo:** mission-control/app.js, bootstrap/app.php
- **Commit:** 87427a6

### BUG-102: conflicto interactive_mode vs chat_enabled/qna_enabled (RESUELTO)
- **Severidad:** CRITICA — dos sistemas paralelos controlaban lo mismo, app no cambiaba panel
- **Causa:** Mission Control usaba campos boolean (chat_enabled, qna_enabled, polls_enabled) mientras Filament usaba interactive_mode. Ambos emitian eventos socket diferentes. App confundida.
- **Fix:** Eliminar booleans del config. Monitor usa interactive_mode (mismo que Filament). Observer emite session:mode_changed automaticamente.
- **Archivo:** SessionConfigController.php, session-stream/[id].tsx, useSessionMode.ts
- **Commit:** 97d968e

### BUG-101: HMAC route usaba whereHas('roles') inexistente (RESUELTO)
- **Severidad:** ALTA — ruta /monitor/{id} siempre daba 500 "No hay administrador"
- **Causa:** La query usaba `whereHas('roles', ...)` pero Attendee no tiene relacion `roles`, usa campo `role` directo
- **Fix:** Cambiar a `whereIn('role', ['admin', 'organizer', 'moderator'])`
- **Archivo:** `routes/web.php` ruta /monitor
- **Commit:** c18fcc5

### BUG-100: role 'admin' no reconocido en requireModerator Q&A (RESUELTO)
- **Severidad:** ALTA — admin no podia moderar preguntas Q&A
- **Causa:** `requireModerator` en QuestionController solo aceptaba `organizer` y `moderator`, no `admin`
- **Fix:** Agregar `admin` al array de roles permitidos
- **Archivo:** `QuestionController.php:194`, `RatingController.php:117`
- **Commit:** c18fcc5

---

## 2026-04-16 — Sesion Light Mode + Migracion Tokens

### BUG-099: Networking sendRequest crashea "Cannot read property map of undefined" (RESUELTO)
- **Severidad:** ALTA — feature completamente roto, no se podia enviar solicitud de contacto
- **Causa:** `useSendContactRequest` onMutate optimistic update asumia estructura plana (`old.data.map()`) pero `useDirectory` usa `useInfiniteQuery` con estructura `{ pages: [{ data: [...] }] }`. Al acceder `old.data` en infinite query, era `undefined` → `.map()` crasheaba
- **Origen:** Bug pre-existente desde el revert del swipe networking (2026-04-15). Al implementar infinite query en directorio, el onMutate no se actualizo
- **Fix:** Cambiar `old.data.map(...)` por `old.pages.map(page => ({ ...page, data: page.data.map(...) }))`
- **Archivo:** `hooks/useNetworking.ts` linea 73-84
- **Commit:** 6124f0f

---

## 2026-04-14 — Sesion Onboarding Replay + Session Detail + Bancolombia (21 bugs)

### BUG-098: activate endpoint 500 con token ya usado (RESUELTO)
- **Severidad:** MEDIA — excepcion 500 en vez de error limpio 422
- **Causa:** `firstOrFail()` lanza ModelNotFoundException cuando token ya consumido
- **Fix:** Usar `first()` + ValidationException con mensaje claro
- **Archivo:** `AuthService.php:activateAccount()`

### BUG-097: invitation_token expuesto sin verificacion (RESUELTO)
- **Severidad:** MEDIA — token entregado a cualquiera que conozca el email
- **Causa:** check-email devolvia token directo sin verificar identidad
- **Fix:** Si evento tiene `activation_verify_field`, check-email no devuelve token. Nuevo endpoint `POST /auth/verify-identity` valida dato personal antes de entregar token.
- **Archivos:** `AuthController.php`, `AuthStep.tsx`, `authApi.ts`, `RegistrationSettingsResource.php`

### BUG-096: Mensajes API en ingles (RESUELTO)
- **Severidad:** BAJA — "Profile updated" y "Photo removed" aparecian en ingles
- **Fix:** Traducir a "Perfil actualizado." y "Foto eliminada."
- **Archivo:** `ProfileController.php`

### BUG-095: Access code no sanitiza espacios al pegar (RESUELTO)
- **Severidad:** MEDIA — usuario pega codigo con espacio, falla validacion
- **Causa:** Ni el backend ni la app eliminaban whitespace del codigo pegado
- **Fix:** Backend: `preg_replace('/\s+/', '', $value)` + merge limpio. App: `.replace(/\s/g, '')` antes de enviar.
- **Archivos:** `RegisterRequest.php`, `AuthStep.tsx`

### BUG-094: AccessCode race condition en registerUse (RESUELTO)
- **Severidad:** MEDIA — dos registros simultaneos podian exceder max_uses
- **Causa:** `increment('uses_count')` no verificaba max_uses atomicamente
- **Fix:** WHERE atomico con `uses_count < max_uses` en el UPDATE, retorna bool
- **Archivo:** `AccessCode.php:registerUse()`

### BUG-093: invitation_token reutilizable tras intercepcion (RESUELTO)
- **Severidad:** MEDIA — token interceptado podia usarse despues
- **Causa:** check-email devolvia el mismo token siempre, tokens viejos seguian siendo validos
- **Fix:** Regenerar token en cada check-email request. Token anterior se invalida automaticamente.
- **Archivo:** `AuthController.php`

### BUG-092: Session Detail favorite sin error handling (RESUELTO)
- **Severidad:** BAJA — toggle falla sin informar al usuario
- **Causa:** `toggleFavorite.mutate()` sin onError callback
- **Fix:** Agregar `onError` con toast de error
- **Archivo:** `session/[id].tsx`

### BUG-091: FormStep pre-fill falla silenciosamente (RESUELTO)
- **Severidad:** BAJA — usuario no sabe por que campos estan vacios en replay
- **Causa:** `.catch(() => {})` sin feedback al usuario
- **Fix:** Toast de error "No se pudieron cargar tus datos previos"
- **Archivo:** `FormStep.tsx`

### BUG-090: InterestsStep replay — IDs huerfanos no validados (RESUELTO)
- **Severidad:** MEDIA — IDs de opciones eliminadas quedaban seleccionados invisiblemente
- **Causa:** `selected_ids` del API se cargaban sin verificar que existieran en opciones actuales
- **Fix:** Filtrar selected_ids contra IDs validos de options. Esperar a que options carguen antes de fetch.
- **Archivo:** `InterestsStep.tsx`

### BUG-089: PhotoStep replay — foto aparece sin animacion (RESUELTO)
- **Severidad:** BAJA — cosmetic, foto aparece de golpe sin fade-in
- **Causa:** `photoOpacity` se inicializaba a 1 si photoUri existia, pero en replay se seteaba despues del init
- **Fix:** Inicializar opacity a 0, animar a 1 cuando se pre-carga la foto en replay
- **Archivo:** `PhotoStep.tsx`

### BUG-088: registrationApprovedAt fallback sobreescribe dato fresco (RESUELTO)
- **Severidad:** ALTA — usuario con aprobacion revocada podia entrar con cache viejo
- **Causa:** `att?.registration_approved_at ?? user?.registrationApprovedAt` — si servidor devuelve null (pendiente), `??` salta al cache que podia tener 'auto'
- **Fix:** Priorizar dato del attendee fresco; fallback al cache solo cuando no hay attendee
- **Archivo:** `app/index.tsx`

### BUG-087: dynamicOptions stale al cambiar pais en FormStep (RESUELTO)
- **Severidad:** MEDIA — ciudades del pais anterior persisten si API falla
- **Causa:** Al cambiar parent field, se reseteaba el valor del child pero no se limpiaban las opciones dinamicas en `dynamicOptions` state
- **Fix:** Clear `dynamicOptions[field.key]` junto con el reset del child value
- **Archivo:** `FormStep.tsx`

### BUG-086: isReplay/postActivation se pierden en re-renders (RESUELTO)
- **Severidad:** ALTA — replay no funciona (confetti, campos vacios)
- **Causa:** Flags leidos con `getCached()` en cuerpo del componente y borrados inmediatamente. En re-renders, valor era false.
- **Fix:** Usar `useState(() => ...)` con lazy initializer para persistir valor inicial
- **Archivo:** `OnboardingContext.tsx`

### BUG-085: Onboarding custom fields (country/city) no se guardan (RESUELTO)
- **Severidad:** MEDIA — datos de ubicacion se perdian
- **Causa:** FormStep enviaba string keys ("country") a `PUT /me/registration-fields`, pero backend esperaba numeric field IDs
- **Fix:** Nueva columna `onboarding_data` JSON en attendees + endpoints `GET/PUT /me/onboarding-data`
- **Archivos:** Migration, `Attendee.php`, `ProfileController.php`, `api.php`, `FormStep.tsx`

### BUG-084: Onboarding replay — campos vacios, confetti, puntos dobles (RESUELTO)
- **Severidad:** ALTA — 8 sub-bugs en flujo "Ver introduccion de nuevo"
- **Causa:** No habia distincion entre primera vez y replay. Mismo flag `post_activation_onboarding` para ambos flujos
- **Sub-bugs:**
  1. FormStep campos siempre vacios (no pre-fill de profile)
  2. InterestsStep selecciones vacias (no carga my-interests)
  3. PhotoStep no muestra foto actual del usuario
  4. Confetti aparece siempre (sin sentido en replay)
  5. Puntos se otorgan de nuevo (gamificacion inflada)
  6. Titulo dice "Bienvenido" en vez de "Datos actualizados"
  7. Hints repiten info obvia
  8. "Saltar" enganoso (campos vacios sugieren datos perdidos)
- **Fix:** Flag separado `replay_onboarding`, `isReplay` en contexto, pre-fill desde APIs existentes
- **Archivos:** `ProfileScreen.tsx`, `OnboardingContext.tsx`, `PhotoStep.tsx`, `FormStep.tsx`, `InterestsStep.tsx`, `DoneStep.tsx`

### BUG-083: Skip button cuenta campos ocultos (depends_on) (RESUELTO)
- **Severidad:** MEDIA — UX confusa, boton skip desaparece incorrectamente
- **Causa:** `config.fields.some(f => f.required)` incluia campos hidden por depends_on
- **Fix:** Usar `visibleFields` en vez de `config.fields`
- **Archivo:** `FormStep.tsx`

### BUG-082: Fetch cities en cada keystroke de FormStep (RESUELTO)
- **Severidad:** MEDIA — llamadas API innecesarias, rendimiento
- **Causa:** useEffect para cities dependia de `[values]` completo, se ejecutaba en cada cambio de cualquier campo
- **Fix:** Unificar effects, solo ejecutar cuando parent value realmente cambia via prevParentValues ref
- **Archivo:** `FormStep.tsx`

### BUG-081: index.tsx registrationApprovedAt null sin fallback (RESUELTO)
- **Severidad:** ALTA — redirige a pending-approval incorrectamente
- **Causa:** Si `/auth/me` retorna attendee null, `registrationApprovedAt` queda null y redirige a pending-approval
- **Fix:** Fallback a `user?.registrationApprovedAt` del cache cuando attendee es null
- **Archivo:** `app/index.tsx:80`

### BUG-080: index.tsx fetch sin timeout (RESUELTO)
- **Severidad:** ALTA — pantalla negra indefinida si backend no responde
- **Causa:** `fetch('/auth/me')` sin AbortController, emulador con red lenta cuelga forever
- **Fix:** Agregar AbortController con timeout 6s + clearTimeout en finally
- **Archivo:** `app/index.tsx:34`

### BUG-079: Login no pasa event_slug al backend (RESUELTO)
- **Severidad:** ALTA — eventId queda null, home carga vacia
- **Causa:** `authApi.login()` no incluia `event_slug`, backend adivinaba el evento por `is_active` fallback
- **Fix:** Agregar `event_slug: DEFAULT_EVENT_SLUG` al payload de login en AuthStep
- **Archivo:** `AuthStep.tsx:213`

### BUG-078: API onboarding crashea con array_flip en preset cities (RESUELTO)
- **Severidad:** CRITICA — API devuelve 500, onboarding no carga
- **Causa:** `array_flip()` en `resolveStepsConfigUrls()` falla con preset `cities` que es array anidado (country→array de ciudades)
- **Fix:** Skip campos con `depends_on` en la resolucion + verificar `is_string` antes de `array_flip`
- **Archivo:** `OnboardingController.php:170`

---

## 2026-04-12 — Sesion Moderacion + Auth + Error Handling (16 bugs)

### BUG-077: Imagenes Filament no se muestran en app (RESUELTO)
- **Severidad:** ALTA (feature roto)
- **Causa:** Filament guarda path relativo (`onboarding/archivo.png`), app necesita URL completa. Ademas hostname `eventos-backend.test` no resuelve desde dispositivo.
- **Fix:** `resolveStepsConfigUrls()` en API convierte a URL con `asset()`. App aplica `fixStorageUrl()` para reemplazar hostname por IP.
- **Nota:** En produccion con Cloudflare R2, las URLs seran absolutas y este fix no sera necesario. Documentar en DISPONIBILIDAD-HA.md al migrar a R2.

### BUG-076: Titulo/subtitulo visible cuando hero image cubre todo (RESUELTO)
- **Severidad:** MEDIA (UX/diseño)
- **Causa:** No habia forma de ocultar textos cuando el key visual hero ya comunicaba todo.
- **Fix:** Toggle `show_text` en Filament. Si false, solo muestra botones.

### BUG-075: Textos de botones welcome no editables (RESUELTO)
- **Severidad:** MEDIA (config)
- **Causa:** "Crear cuenta" y "Ya tengo cuenta" hardcoded en WelcomeStep.
- **Fix:** Campos `register_button_text` y `login_button_text` en Filament.

### BUG-074: Titulo welcome "Bienvenido a" no editable (RESUELTO)
- **Severidad:** MEDIA (config)
- **Causa:** `title_prefix` hardcoded en WelcomeStep. No habia campo en Filament.
- **Fix:** Campo `title_prefix` en Filament + lectura desde config con fallback.

### BUG-073: "No tienes cuenta? Registrate" visible sin registro habilitado (RESUELTO)
- **Severidad:** MEDIA (UX)
- **Causa:** AuthStep mostraba link toggle login/register sin verificar `show_register_button`.
- **Fix:** Condicional `(isRegister || showRegisterOption)` oculta el link si registro desactivado.

### BUG-072: ConnectionError boton se estira verticalmente (RESUELTO)
- **Severidad:** MEDIA (visual)
- **Causa:** Componente ConnectionError no tenia layout split (content center + boton bottom).
- **Fix:** Reestructurado identico a banned.tsx: content centrado + boton full-width abajo con SafeArea.

### BUG-071: Post-activation onboarding detecta token viejo (RESUELTO)
- **Severidad:** ALTA (flujo roto)
- **Causa:** OnboardingContext usaba `hasToken` para detectar post-activacion. Cualquier token viejo activaba el salto a photo.
- **Fix:** Flag especifico `post_activation_onboarding` que solo activate-account setea, se consume una vez.

### BUG-070: Activate-account sin token deja pantalla sin salida (RESUELTO)
- **Severidad:** MEDIA (edge case)
- **Causa:** Deep link sin parametro `token` mostraba pantalla con campos pero sin poder enviar.
- **Fix:** Redirige a `/onboarding` inmediatamente si no hay token.

### BUG-069: Attendee null causa loop pending-approval (RESUELTO)
- **Severidad:** ALTA (edge case)
- **Causa:** Si backend devuelve `attendee: null`, `registrationApprovedAt` queda `null` y usuario queda atrapado.
- **Fix:** Si no hay attendee, `registrationApprovedAt = 'no_attendee'` (no bloquea).

### BUG-068: onboarding_seen no se limpia al logout (RESUELTO)
- **Severidad:** CRITICA (multi-usuario)
- **Causa:** `clearAuth()` no borraba el flag `onboarding_seen`. Segundo usuario en mismo dispositivo saltaba welcome.
- **Fix:** `clearAuth()` ahora limpia `onboarding_seen` y `post_activation_onboarding`.

### BUG-067: Onboarding fetch sin timeout (RESUELTO)
- **Severidad:** ALTA (UX)
- **Causa:** `onboardingApi.get()` usaba `fetch()` sin AbortController. Si Laravel esta caido, pantalla negra 30-120s.
- **Fix:** AbortController con timeout 6s + ConnectionError screen con boton reintentar.

### BUG-066: registrationApprovedAt null bloquea usuarios sin approval (RESUELTO)
- **Severidad:** CRITICA (flujo roto)
- **Causa:** `AttendeeResource` devuelve `registration_approved_at: null` cuando el evento NO requiere approval. App interpreta null como "no aprobado" y manda a pending-approval.
- **Fix:** Backend devuelve `'auto'` cuando `registration_requires_approval = false`.

### BUG-065: Login no verifica approval antes de mostrar QR (RESUELTO)
- **Severidad:** ALTA (flujo roto)
- **Causa:** AuthStep login iba directo a `goTo('done')` sin verificar `registrationApprovedAt`. Usuario no aprobado veia QR.
- **Fix:** Agregado check `registrationApprovedAt === null` en login flow + index.tsx.

### BUG-064: Toast vacio en pending-approval (RESUELTO)
- **Severidad:** MEDIA (UX)
- **Causa:** `toast.show('texto', 'variant')` — firma incorrecta, espera objeto `{ message, variant }`.
- **Fix:** Corregido en pending-approval.tsx y activate-account.tsx.

### BUG-063: Ban no se valida server-side (RESUELTO)
- **Severidad:** ALTA (seguridad)
- **Causa:** No habia middleware que chequeara ban en cada API call.
- **Fix:** Middleware `CheckBan` aplicado a todas las rutas autenticadas (excepto auth/me, auth/logout).

### BUG-062: Token registro 30d hardcoded (RESUELTO)
- **Severidad:** MEDIA (seguridad)
- **Causa:** `AuthService.php` register y activate usaban `addDays(30)` hardcoded.
- **Fix:** Reemplazado por `config('sanctum.expiration')` en ambos metodos.

### Bugs no criticos detectados (no corregidos — code smells)
- **CS-001:** Race condition en token refresh deduplication — multiples 401 pueden llamar clearAuth() dos veces. Sin impacto real.
- **CS-002:** Flag `post_activation_onboarding` se consume al montar provider — fragil si re-monta, pero no re-monta en flujo normal.
- **CS-003:** Email verified state se resetea al cambiar login/register — UX minor, email queda escrito.

---

## 2026-04-12 — Auditoria de Flujos Auth (39 escenarios + 10 edge cases)

### Escenarios verificados

**Flujo normal (10):** Primera vez UP/DOWN/retry, usuario regresa, token guardado, token expirado refresh/fail, logout.
**Login inteligente (7):** checkEmail not_found/pending_activation/active, password correcto/incorrecto, cuenta bloqueada, error red.
**Registro (5):** Exitoso sin/con approval, email existente, error red, logout+re-registro.
**Activate account (4):** Token valido, sin token, token usado, activacion completa.
**Ban (6):** Socket RT, HTTP 403, reabrir baneado, ban temporal expira, desbanear, ban desde chat.
**Pending approval (4):** Pantalla, verificar pendiente, verificar aprobado, reabrir pendiente.
**Edge cases (3):** Evento sin approval, attendee null, servidor cae mid-onboarding.

**Resultado:** 39/39 escenarios cubiertos. 9 bugs encontrados y corregidos (BUG-064 a BUG-072). 3 code smells documentados.

---

## 2026-04-11 — Sesion Onboarding Steps + Auth + Seguridad (5 bugs)

### BUG-061: Back arrow inconsistente (chevron-left vs arrow-left) (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Onboarding usaba `chevron-left`, resto del app usa `arrow-left`.
- **Fix:** `77a85a4` — unificado a `arrow-left`.

### BUG-060: Logout redirige a login viejo NativeWind (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** `index.tsx` y `_layout.tsx` redirigian a `/(auth)/login` que fue eliminado.
- **Fix:** `9e47000` + `1bfc6c6` — redirige a `/onboarding`. Si `onboarding_seen=true`, empieza en auth step directo.

### BUG-059: Cambiar foto perfil no actualizaba MiQR (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** `useQrToken` tiene `staleTime: Infinity`. Al cambiar foto en perfil, MiQR seguia con la vieja.
- **Fix:** `9965312` — `invalidateQueries(['qr-token'])` al subir/eliminar foto.

### BUG-058: Foto upload no actualizaba authStore (RESUELTO)
- **Severidad:** ALTA (feature roto)
- **Causa:** `api.upload('/me/photo')` en PhotoStep no capturaba la respuesta. El store quedaba con `photoUrl: null`. Mi QR y Perfil mostraban beam avatar.
- **Fix:** `9e47000` — captura `photo_url` de respuesta y actualiza authStore.

### BUG-057: Password input autoCapitalize mayuscula en Android (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Campos password sin `autoCapitalize="none"` ni `autoCorrect={false}`. Android pone primera letra mayuscula.
- **Fix:** `585c8c4` — agregado en 7 inputs (AuthStep, login, register, activate-account).

---

## 2026-04-10 — Sesion Vendedor + Mi Stand + Liquid Glass (3 bugs)

### BUG-056: Teal color en Mi Stand card (solo gamification usa teal) (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Mi Stand card usaba colores teal que estan reservados para gamification.
- **Fix:** `e04b62e` — colores unificados blancos, teal solo en GamificationHud.

### BUG-055: VendorHappeningNow ratio roto en flex (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** flex porcentual no daba anchos correctos para carousel + Mi Stand card.
- **Fix:** `e04b62e` — anchos fijos en pixeles (65%/32%/3% gap) en vez de flex.

### BUG-054: Rules of hooks en VendorHappeningNow (RESUELTO)
- **Severidad:** ALTA (crash)
- **Causa:** Hooks despues de early return violaba reglas de React.
- **Fix:** `e04b62e` — mover todos los hooks antes del early return.

---

## 2026-04-10 — Sesion UI + Rewards (8 bugs)

### BUG-053: Select sponsor vacio en Filament (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** options() con session variable null.
- **Fix:** `1ac843c` — relationship() con preload().

### BUG-052: FlashList v2 estimatedItemSize deprecated (RESUELTO)
- **Severidad:** BAJA
- **Causa:** FlashList v2 calcula tamaño automaticamente.
- **Fix:** `f3ed54a` — prop eliminada de social.tsx.

### BUG-051: Mutation de canje perdia contexto (RESUELTO)
- **Severidad:** ALTA
- **Causa:** setRedeemConfirm(null) cerraba sheet ANTES de mutation.
- **Fix:** `38cd0f5` — mutation primero, cerrar despues, setTimeout 400ms para QR.

### BUG-050: QR Modal de canje detras de BottomSheets (RESUELTO)
- **Severidad:** ALTA
- **Causa:** Overlay con absoluteFillObject dentro del View principal.
- **Fix:** `38cd0f5` — Modal real de RN con transparent + animationType fade.

### BUG-049: QR de canje salia redondo (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Usaba RgbRing (circular) en vez de componente rectangular.
- **Fix:** `6cb955f` — creado RgbRect con borderRadius: 16.

### BUG-048: RewardService usaba campo 'metadata' inexistente (RESUELTO)
- **Severidad:** ALTA
- **Causa:** points_log no tiene columna metadata, usa reference_type/reference_id.
- **Fix:** `4787934` — cambiado a reference_type: 'reward' + reference_id.

### BUG-047: points_log.points era unsigned — no aceptaba descuentos (RESUELTO)
- **Severidad:** ALTA
- **Causa:** `unsignedSmallInteger('points')` rechazaba -50 para canje.
- **Fix:** `4787934` — migration cambia a `smallInteger` (signed). award() permite negativos.

### BUG-046: SQL query expuesto al usuario en error de canje (RESUELTO)
- **Severidad:** CRITICA
- **Causa:** Endpoint `POST /rewards/{id}/redeem` sin try-catch. MySQL error propagaba query raw al cliente.
- **Fix:** `a4f5afc` — try-catch en RewardController. Throwable genera mensaje generico. report() loguea.

---

## 2026-04-10 — Responsive Audit (5 bugs)

### BUG-045: ModuleMenu/HappeningNow/HomeHero tamanos fijos (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Heights y fontSizes hardcoded no se adaptan.
- **Fix:** `5cb8c4e` — proporcionales al screenWidth.

### BUG-044: Leads header 3 botones overflow (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** 3 botones en 1 fila no caben en 360dp.
- **Fix:** `5cb8c4e` — 2 filas.

### BUG-043: Login sin ScrollView (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Formulario se cortaba en pantallas pequenas.
- **Fix:** `5cb8c4e` — ScrollView agregado.

### BUG-042: 12 pantallas SafeArea inconsistente (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** pt-14/pt-6 hardcoded en vez de insets.
- **Fix:** `5cb8c4e` — useSafeAreaInsets().top + 16 en todas.

### BUG-041: Skeletons overflow en pantallas 360dp (x3) (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Width fijo en vez de flex:1.
- **Fix:** `5cb8c4e` — flex:1 en skeletons.

---

## 2026-04-09e — Profile + Branding (3 bugs)

### BUG-040: Flecha en Mi Agenda (es tab, no stack) (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Mi Agenda tenia header de stack con flecha.
- **Fix:** Quitar flecha cuando favoritesOnly=true.

### BUG-039: SVG avatar no renderizaba en social (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** react-native Image no soporta SVG.
- **Fix:** Cambiar a expo-image.

### BUG-038: Beam avatar fallback no funcionaba (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Falta de fallback en Photo component.
- **Fix:** avatar_url accessor con beam fallback en todos los endpoints.

---

## 2026-04-09b — Sponsors (3 bugs)

### BUG-037: Pixel fraccionario en grid 4col (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Calculo sin Math.floor().
- **Fix:** Math.floor() en dimensiones.

### BUG-036: Loop infinito con sponsors = [] (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Comparacion de referencia [] crea nuevo objeto cada render.
- **Fix:** Constante EMPTY_SPONSORS.

### BUG-035: Trivia nunca se mostraba (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** visitStand() no se ejecutaba automaticamente al montar.
- **Fix:** Ejecutar implicitamente en mount.

---

## 2026-04-09 — Social Unificado (7 bugs)

### BUG-034: ~20 bugs menores social (gesture, layout, optimistic updates) (RESUELTO)
- **Severidad:** MEDIA/BAJA
- **Fix:** Sesion dedicada, 30 bugs resueltos en total.

### BUG-033: PhotoViewer initialIndex out of bounds (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** initialIndex > array length.
- **Fix:** Validar indice.

### BUG-032: Upload foto network error con archivos grandes (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** upload_max_filesize 1M en PHP.
- **Fix:** Quality 0.5 + upload_max_filesize 2M.

### BUG-031: MediaTypeOptions deprecated en expo-image-picker (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** API cambio en nueva version.
- **Fix:** Usar ['images'] array directamente.

### BUG-030: Comentarios no scrolleaban en BottomSheet (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** GestureDetector + FlatList conflicto.
- **Fix:** Gesture solo en handle, nestedScrollEnabled=true.

### BUG-029: Stale closures en timer de stories (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Closure captura valores iniciales del state.
- **Fix:** useRef para referencia mutable.

### BUG-028: GestureDetector sin GestureHandlerRootView (x2) (RESUELTO)
- **Severidad:** ALTA (crash)
- **Causa:** GestureDetector requiere GestureHandlerRootView como ancestor.
- **Fix:** Agregar wrapping en layout.

---

## 2026-04-08 — UI Masiva (Agenda, Speakers, Streaming) (9 bugs)

### BUG-027: debounceTimer con useState (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** useState se reinicializa cada render.
- **Fix:** useRef.

### BUG-026: Highlight re-trigger al favoritar (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** State no diferenciaba user tap vs programmatic.
- **Fix:** didHighlight ref.

### BUG-025: BreathingCarousel spring brusco (RESUELTO)
- **Severidad:** BAJA
- **Causa:** Spring behavior en Reanimated.
- **Fix:** withTiming suave + Easing.out(cubic).

### BUG-024: Hero titulo cortado (RESUELTO)
- **Severidad:** BAJA
- **Causa:** numberOfLines 2 + lineHeight incorrecto.
- **Fix:** numberOfLines 3, lineHeight 46.

### BUG-023: Emoji SVG crash en Filament (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Filament no soporta emojis en icon fields.
- **Fix:** Heroicons.

### BUG-022: LayoutAnimation no funciona con FlashList (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** FlashList virtualiza items.
- **Fix:** Key remount para animaciones (DaySlide).

### BUG-021: Animated.View absolute dentro de Pressable rompe Android (RESUELTO)
- **Severidad:** ALTA
- **Causa:** Android stacking context issue con overflow:hidden.
- **Fix:** Remover overlay, animar solo contenedor.

### BUG-020: interpolate template literal crash en worklet (RESUELTO)
- **Severidad:** ALTA (crash)
- **Causa:** Template literals no soportados en Reanimated worklets.
- **Fix:** Remover template literal.

### BUG-019: Flash blanco en Android al cambiar pantalla (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Activity background default blanco.
- **Fix:** backgroundColor #0e0e0e en app.json + ScreenWrapper.

---

## 2026-04-07 — Home + API (3 bugs)

### BUG-018: favoritedBy field name incorrecto (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** API retorna favoritedBy, no favorites.
- **Fix:** Corregir en controller y tipos TS.

### BUG-017: Pressable function style no aplica backgroundColor en Android (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Limitacion de React Native en Android.
- **Fix:** Separar View (bg) + Pressable (gesture).

### BUG-016: start_datetime/end_datetime API mismatch (RESUELTO)
- **Severidad:** ALTA
- **Causa:** Codigo esperaba start_datetime, API retorna start/end.
- **Fix:** Cambiar toda la app a start/end.

---

## 2026-04-07 — Security Audit (SEC-1/2/3)

### BUG-005 a BUG-015: 11 vulnerabilidades de seguridad (RESUELTO)
- **Severidad:** CRITICA
- Socket room auth, HTMLPurifier 8 modelos, token expiration, security headers, CORS, HTTPS, account lockout, Redis rate limiting, FormRequests, .env.production, security:check
- **Fix:** 42 tests, 11 fixes. Documentado en docs/FASE-SEGURIDAD.md.

---

## 2026-04-07 — Photobooth/Social/Gamification (2 bugs)

### BUG-004: Error de limite fotos silenciado (RESUELTO)
- **Severidad:** MEDIA
- **Causa:** Mensaje del backend se perdia en error handling.
- **Fix:** Mostrar mensaje real.

### BUG-003: useSessionRating no persistia en Expo Go (RESUELTO)
- **Severidad:** ALTA
- **Causa:** MMKV no sincroniza entre pantallas en Expo Go.
- **Fix:** Reescribir con react-query.

---

## 2026-04-06 — Agenda/Favorites (2 bugs)

### BUG-002: Filament SelectFilter dot notation crash (RESUELTO)
- **Severidad:** ALTA
- **Causa:** Filament no soporta relaciones anidadas en SelectFilter.
- **Fix:** Query manual.

### BUG-001: Favoritos Mi Agenda no sincronizaban (RESUELTO)
- **Severidad:** ALTA
- **Causa:** onMutate del toggleFavorite fallaba sin cache previa de mi-agenda.
- **Fix:** extractFavorites() — mi-agenda siempre derivada de agenda.

---

## Resumen acumulado

| Severidad | Count | Resueltos | Pendientes |
|-----------|-------|-----------|------------|
| CRITICA | 32 | 32 | 0 |
| ALTA | 83 | 83 | 0 |
| MEDIA | 104 | 104 | 0 |
| BAJA | 24 | 24 | 0 |
| **Total** | **243+** | **243+** | **0** |

> Nota: BUG-005 a BUG-015 cuentan como 11 bugs individuales en una sola entrada.

> **Corregido 2026-10-16:** la tabla de arriba quedo en agosto. Hoy hay **4 abiertos** (BUG-344, 345, 347 y 348, sesion
> 2026-09-13; BUG-345 con codigo en B3.1). Las tareas viven en `PENDIENTES.md` §3.

Historico 2026-08-01: Bugs pendientes: **NINGUNO**. Los dos ultimos (BUG-127 metricas MC persist, BUG-111
PollSlides accent) se cerraron el 2026-08-01 por auditoria de vigencia: ambos ya
estaban resueltos en codigo y nadie los habia marcado. Detalle en cada entrada.

---

## Patrones recurrentes (para prevenir)

1. **Android vs iOS** — Pressable, GestureDetector, flash blanco, stacking contexts
2. **Reanimated worklets** — no template literals, no shared values en render
3. **FlashList** — no LayoutAnimation, no absolute positioning, v2 rompe estimatedItemSize
4. **Filament** — no dot notation en SelectFilter, no emojis en icons
5. **Expo SDK** — APIs deprecated entre versiones, verificar changelogs
6. **Integracion** — NUNCA integrar 3+ componentes de golpe, uno a la vez
7. **DB schema** — si un campo puede ser negativo en el futuro, usar signed desde el inicio
8. **Error handling** — NUNCA exponer errores tecnicos al usuario, siempre try-catch en endpoints
9. **Carbon mutation** — `addMinutes()`/`addHours()` MUTAN el objeto. SIEMPRE usar `->copy()->addMinutes()` cuando se necesita el valor original intacto
10. **Race conditions** — SIEMPRE usar atomic WHERE o lockForUpdate() para cambios de estado concurrentes
11. **Bulk operations** — NUNCA foreach con query individual para 1000+ registros. Jobs async con bulk insert/update
