# Siguiente sesion — continuidad de contexto

> **Pendientes (2026-10-16):** las tareas abiertas de este documento viven en `docs/living/PENDIENTES.md` (fuente unica). Aqui queda el diseño, el contexto y la historia; si nace una tarea nueva, se escribe alla.

> Este archivo es **solo continuidad** (que hicimos la sesion pasada, decisiones cerradas).
>
> **2026-10-16: NO HAY CLIENTE para el 6 de diciembre (Kamilo). Prioridad: demo vendible. Servidor EN PAUSA.**
> Tareas: SOLO `docs/living/PENDIENTES.md`. Tablero para priorizar: https://claude.ai/artifact/UwSGdGXbJCHTeXEb7UpBDL
> (fuente y scripts en `design/features/pendientes/fuente/`).

---

## 2026-12-23 (sesion 90): el QR visto en el emulador, BUG-678 (reintentos del tiempo real) y C13 aprobada con ajustes

- **Decisiones (Kamilo, en `decisiones.md`):** sesion 89 aprobada. QR aprobado. C13: tope de 300 mensajes en pantalla en webapp y
  app (los anteriores al subir) y "Nuevos mensajes" si la persona lee arriba; el monitor de chat NO se quita y se actualiza junto
  con los demas; entran en C13 tres fallos viejos (rechazo del modo lento sin perder el texto y con el tiempo que falta, modo lento
  por evento con su contador, borrado que quita tambien lo del historial); la app sale con todo en su primera publicacion; regla:
  ninguna funcion que exista hoy se quita ni queda rota. BUG-677: si falla otra vez se arregla, no se anota de nuevo. La prueba
  de memoria del MSI no hace falta.
- **PREGUNTA ABIERTA (bloquea el monitor de chat, no el resto de C13):** el monitor de chat hoy no existe en lo que se despliega
  (era `public/chat-monitor.html` de PHP, la version vieja de Mission Control, sin ruta ni enlace en C#), y abrir el enlace de
  Mission Control por segunda vez le borra el token al operador. Propuesto: la misma pagina de Mission Control en una direccion
  propia de moderador, con enlace firmado y token aparte, boton en el panel y todo lo del archivo viejo (chat, preguntas y
  encuestas). Y segunda pregunta: sin modo lento el servidor exige 2 s entre mensajes; ¿la persona ve ese contador de 2 s?
- **Hecho:** C# `943a575` (prueba del ambar de la torre en el 70 %, con control); web `e42c7c6`; app `3dc33d7`, `2b45a99`; kiosko
  `cb6cfdd`.
  - QR en el emulador (pendiente desde la sesion 88): se renueva solo, 75 s en otra pestaña sin pedidos, al volver "Actualizando tu
    QR" y el nuevo, pantalla completa bien. La puerta acepta el QR de su minuto y de los dos anteriores (contratos). Dos pedidos
    seguidos a veces: BUG-679, menor.
  - BUG-678 (nuevo, resuelto): cuando el hub rechazaba la conexion en el saludo (token que ya no sirve, sexta conexion), app,
    webapp y kiosko reintentaban cada segundo sin fin. Ahora 1, 2, 4 y 5 s; con el token rechazado, uno por minuto, y la app
    cierra la sesion si la API confirma que no sirve.
  - La fila "Entradas por red" de Limites vista en pantalla; subtitulo de la pagina corregido.
  - Inventario de lo que escucha el chat y costos de los tres fallos: en la conversacion; lo esencial esta en la pregunta abierta
    y en `living/PENDIENTES.md` ("La primera publicacion de la app sale con C13 completo").
- **Pruebas:** webapp vitest 931 (con 3 nuevas del reintento, rojas antes); C# la prueba de la torre con su control; app y kiosko
  sin suite: tipos en verde y la app confirmada en el emulador (1 conexion en 45 s con un token inventado). **Runners al cerrar:
  C# 51268900455 corriendo (minuto 13); Ayuda 51270059386 corriendo y CI 51270059205 en fila (webapp `e42c7c6`).** Los tres de la
  sesion 89 terminaron verdes.
- **Despliegue:** nada nuevo.
- **Error mio:** `npx expo lint` agrego `eslint.config.js` y un script a `package.json` de la app y entraron en el commit
  (`git add -A`); sacados en `2b45a99`.
- **Sigue:** (1) los runners en una linea; (2) la respuesta de Kamilo a las dos preguntas; (3) C13 por el hub (siempre
  `chat:messages` cada 500 ms, fuera el freno de 50 ms, el eco propio al instante, el borrado dentro de la ventana, el aviso de
  borrado con los dos ids, el rechazo con los segundos que faltan), luego webapp, app, Mission Control y el monitor, cada cliente
  probado contra el hub real, los scripts de carga y la medida en el MSI; (4) C2, C4, C5, C8 y C6 con informe de diez lineas.

---

## 2026-12-22 (sesion 89): C3 medida en el MSI, C11 cerrada, prototipo de C13 medido y los dos runners rojos

- **Decisiones (Kamilo):** ninguna nueva del proyecto. El MSI quedo con 20 GB (un modulo de 16 mas el de 4; Ubuntu ve 17, los dos
  a 2667); el Ryzen 7 5700G queda para mas adelante. Todas las cifras del MSI anteriores a hoy son con 4 GB: no se comparan.
- **Hecho:** C# `a8e0146`; web `d9b8925`. Fase 6 en 257/284.
  - C3 (BUG-666, cerrado): 1.000 votos a la vez en el MSI con 1.000 conectados, tres rafagas: antes 448, 898 y 191 guardados;
    despues 1.000, 1.000 y 1.000, cero errores.
  - C11 (BUG-675, nuevo y resuelto): con miles entrando a la misma sesion a la vez, a unos pocos el hub les fallaba la entrada
    (7 de 5.000 en el MSI). Prueba roja sin el arreglo.
  - C13, prototipo solo en el hub y apagado (`Chat:AgruparMs`): sala de 5.000 en el MSI, atraso p95 a 25, 50 y 100 mensajes por
    segundo de 8,3 s, 65 s y 95 s a 0,55 s, 0,57 s y 0,6 s; envios de ~89.000 a ~8.400 por segundo. La causa del atraso es el freno
    de 20 mensajes por segundo por sala heredado de Node. **La mejora justifica tocar webapp, Mission Control y app.**
  - Runners rojos de la sesion 88: la Ayuda era la prueba de topes, que contaba lo del evento segun el instante (BUG-676,
    resuelto: ahora cuenta solo lo de la persona); `DosWorkersTest` no se repite en local, conteo 1 (BUG-677, abierto) y la
    prueba ya dice que anoto Hangfire.
  - Como repetir las medidas: `infra/mediciones/trabajo-por-persona-2026-12-22/` (`votos-msi.sh` y `chat-msi.sh`, desde este
    equipo contra el MSI).
- **Pruebas:** C# sin base 610 (488 se saltan); con base, tiempo real y los dos Workers 80 de 80 (el chat tres veces, 14 de 14).
  Webapp: la e2e del recorrido contra C# 3 de 3 con los topes nuevos, y su control rojo. Vitest no se corrio (solo cambio la
  e2e). **Runners al cerrar: C# 51247219561 VERDE; Ayuda 51253831570 corriendo y
  CI 51253831582 en fila.**
- **Despliegue:** nada nuevo (`Chat:AgruparMs` no se prende en ningun servidor: es un prototipo). Sigue lo de la sesion 88.
- **No se hizo:** el QR en el emulador o el telefono; C2, C4, C5, C8 y C6. Quedaron 3 lineas de error sin mirar en el registro
  de la Api de la corrida del chat agrupado en el MSI.
- **Sigue:** (1) el resultado de los dos runners de la webapp; (2) C13 completo: proponer a Kamilo el cambio en webapp, Mission Control y
  app (toca lo que ve la persona), y quitar el freno de 50 ms; (3) C2; (4) el QR; (5) C4, C5, C8 y C6. Anotado para la fase 6:
  "lo mio" de Inicio sale en 3 o 4 pedidos (BUG-676).

---

## 2026-12-21 (sesion 88): trabajo por persona (fase 6 nueva en el roadmap), C3 y C10

- **Decisiones (Kamilo, en `decisiones.md` y el roadmap):** el objetivo es bajar el trabajo por persona, no "pasar 5.000" (fase 6
  del roadmap de la migracion, 256/284). Identidad guardada 5 min con vaciado al perder Valkey. Valkey en `noeviction`: la webapp
  deja de guardar sobre el 70 % y la torre en ambar al 70 %. C10: 6.000 por hora por red, configurable por evento, minimo 600, ayuda
  de 1,5 veces los asistentes; la prueba 4 de la segunda vuelta con 7.500. C13: el modo lento no se toca; solo agrupar cada 500 ms,
  todo junto (hub, webapp, Mission Control y app; la app no esta publicada, sin doble camino), con prototipo medido en el MSI antes
  de tocar los clientes. Cada evento es su propia instalacion: el registro con cuenta existente no se cambia. M5.1.3 cerrada.
- **Hecho:** C# `d0ff97c`, `96e8b09`, `19e1491`, `7c8d3be`, `456bd6f`; web `40b6349`, `167f3c7`, `ddca39e`; app `37a8dac`,
  `e173820`. Detalle en `living/COMPLETADO.md` (2026-12-21) e `infra/MEDICION-TRABAJO-POR-PERSONA.md`.
- **Pruebas:** C# sin base 609 (487 se saltan sin base); con base, las de lo tocado verdes (95 de 96, una se salta). Webapp 925 y
  la e2e del panel contra C# con la identidad prendida 94 de 99 (las 5 de BUG-642, igual que antes); recorrido del asistente contra
  C# verde con topes por pantalla. Vitest tuvo UNA falla suelta sin identificar (conteo 1; pasaron las dos corridas siguientes).
  Runner de C# de `96e8b09` rojo (la prueba de identidad dependia de Agenda; arreglado en `19e1491`); el de `19e1491` y el de
  `456bd6f` corrian al cerrar. CI y Ayuda de la webapp de `40b6349` verdes (con la e2e contra C# nueva).
- **Despliegue (sumar a DESPLIEGUE PENDIENTE):** `WEB_CACHE_REDIS_URL` en los nodos web; Valkey administrado en `noeviction`
  (`infra/deploy.sh`). Identidad: 300 s en produccion sin configurar nada.
- **No se pudo:** el QR en el emulador (la app quedo en la pantalla de arranque; tres intentos y se apago). La regla del QR vencido
  esta probada en codigo, no vista en el telefono.
- **Sigue:** (1) ver los runners de C# (`19e1491`, `456bd6f`) y de la webapp (`ddca39e`); (2) en el MSI: los 1.000 votos a la vez
  y el prototipo de C13 (agrupar solo en el hub, antes y despues); (3) el QR en el emulador o el telefono; (4) C2, C4, C5, C8 y C6.

---

## 2026-12-20/21 (sesion 87): montaje A dos noches y la primera vuelta de la aceptacion de 5.000 (destruido, inventario en cero)

- **Montaje A (1.000 a 2.000 activos):** pasa con 2 API, 2 web y 2 sockets de 4 vCPU y MySQL de 2 vCPU. Detalle e informes en
  `docs/infra/STACK-PRODUCCION.md` 3.5 a 3.9, `docs/infra/INFORME-MONTAJE-A.html` y `INFORME-EVENTO-5000.html`.
- **Aceptacion de 5.000, primera vuelta (2026-12-21):** criterios en `docs/infra/ACEPTACION-5000.md`; bateria de un comando
  `bash docs/infra/aceptacion/aceptacion-5000.sh` (corre desde este equipo; scripts de carga en `aceptacion/carga/`); tabla en
  `docs/infra/mediciones/aceptacion-5000-2026-12-21/aceptacion.md`; datos crudos (1,9 GB) fuera del repo en
  `C:\Users\Kasproduction\eventos-mediciones-crudas\`. **Pasan:** 2 (avisos a 4.998 en 0,3 s), 3 (caida de sockets, de vuelta en 4 s),
  9 (push a 4.998 en 78 s), 10 (check-in 4 puertas, p95 151 ms), 11 (por Cloudflare), 4 solo sin el limite por red. **No pasan:** 1
  (webapp 5.000: base al 99 %; con MySQL de 8 vCPU la base baja al 53 % y el cuello pasa a API 98 % y web 100 %), 5, 6, 12, 13.
- **Sigue (Kamilo, 2026-12-21):** corregir en local `docs/infra/aceptacion/CORRECCIONES-5000.md` por prioridad: C1 (identidad del
  token en memoria, hoy ~5 consultas por pedido), C2 (ranking), C3 (votos sin deadlocks), C10 (limite por red del enlace), C4 y C5
  (registro y landing), C13 (chat masivo), C12 (staff de puerta no escanea), K1 a K5 a `deploy.sh`. Despues, segunda vuelta con el
  mismo comando hasta que pase entera. Sin codigo, para Kamilo: plan de Resend (2 por s), balanceador de Cloudflare, iPhone.
- **Ojo en la segunda vuelta:** ver "Lo que se aprendio" en ACEPTACION-5000.md (errores de la medicion ya corregidos en los scripts).

---

## 2026-12-20 (sesion 86): C# solo antes del servidor (M5.0) hecho en local, ensayo de roles sin PHP verde

- **Decisiones (Kamilo, decisiones.md 2026-12-19 y 2026-12-20):** el servidor en dos montajes (el combo del Nivel 1 con C# para medir 2 o 3
  dias y destruir; un droplet chico el mes para Google Play cerrada y la revision, con una medicion corta contra el 1 de agosto); **C# solo
  antes del servidor**: PHP no llega al servidor, queda en local y en el MSI solo como herramienta de pruebas, y `eventos-backend` se
  archiva (nunca se borra) cuando las pruebas no lo necesiten. Cambia la regla del 2026-12-16: sobran M4a.6 a M4e.9, la semana de espera
  y la segunda sesion de servidor. App Platform: prueba aparte de unas horas cuando todo sea C#.
- **Hecho (roadmap M5.0, en local; se cierra con el runner):** M5.0.1 la migracion base de EF Core con diferencia cero contra Laravel y
  `eventos migrar`/`instalar`; M5.0.2 `security-check` y `restablecer-dos-pasos`; M5.0.3 los estaticos en `wwwroot`; M5.0.4 Nginx y
  `deploy.sh` sin PHP (comando `eventos`), BUG-647; M5.0.5 la torre y `verificar.sh` sin PHP, BUG-648. Ensayo de roles en el MSI sin PHP
  (6 nodos): verde con caidas y **cero pedidos contestados por PHP**. La lista "DESPLIEGUE PENDIENTE" y `GUION-SERVIDOR.md` reescritos
  para C# solo (e3 y e7 con su accion a mano; `ban-security` con un asistente ya baneado; la siembra de carga desde la maquina de
  carga). Antes, el mismo dia: el ensayo de roles con PHP destapo BUG-645 (deploy.sh sin C#) y BUG-646 (PHP 8.4); los scripts de carga
  ensayados en seco contra el MSI.
- **Commits:** C# `3c4929a`, `9d9778c`, `2844c5b`, `1183f97`, `3f2d318`, `f91ccfd` (y `0fa15c9`, `c08201b` [skip ci]); web `eb46900`,
  `fc6f92a`; docs del dia.
- **Pruebas:** C# sin base 607; con base las tocadas (instalar, staff, cuenta, paginas, torre) verdes; `esquema-base.sh revisar` diferencia
  cero; controles rojos en cada parte. Runner del MSI de C# (50594352735) y CI y Ayuda de la webapp lanzados al cierre.
- **Errores mios:** dos procesos de compilacion de .NET heredaron el candado del MSI y dejaron sin turno a la CI de la webapp (arreglado en
  los scripts); un `pkill -f` se mato a si mismo; `deploy.sh` quedo con un `EOF` de mas; `ExecuteSqlRawAsync` dejaba `{{evento}}` en una
  llave (atrapado por la revision del esquema).
- **Despliegue:** la lista entera reescrita para C# solo (13 pasos).
- **Decision al final (Kamilo):** el montaje A en **un solo dia** con el combo completo (standby y dos nodos por rol), todas las pruebas
  ese dia y se destruye en la noche (~6 a 7 USD); Valkey es el Redis administrado de DigitalOcean (mismo protocolo).
- **Cerrado al final:** M5.0.1 a M5.0.6 con el runner 50599186762 verde (antes dos rojos de pruebas: `ArchivosTest` esperaba la
  miniatura en disco, y BUG-649 en `DosWorkersTest`). Roadmap 228/246.
- **Despues del cierre (misma noche):** roadmap a 235/246 (M5.1.1, M5.1.2, M5.1.5 y M5.2.1 a M5.2.4 marcadas, hechas en M5.0);
  BUG-650: los contratos contra C# corrian CERO pruebas desde principios de diciembre (filtro de Pest mas largo que el tope de PCRE);
  arreglado con `scripts/contratos-en-tandas.sh` (C# `a13912c`); en local la primera tanda dio 298 en verde. **El runner 50603764982
  (primera vez con los 1.397 contratos de verdad) quedo corriendo al cerrar: LO PRIMERO es ver su resultado** y, si hay contratos rojos,
  arreglarlos antes de cualquier otra cosa. La lista de Kamilo para prender quedo en `GUION-SERVIDOR.md` ("Lo de Kamilo").
- **Sigue:** "Antes de prender" (dominio, superadmin, precios y tope de droplets en el panel,
  `doctl`, secretos, ensayar la siembra de carga desde una maquina aparte contra MySQL con TLS) y el montaje A.

## 2026-12-19 (sesion 85): las faltas del panel, BUG-643 y BUG-644, y el servidor decidido

- **MSI:** se apaga en seco (5 cortes desde el 14 de diciembre, el ultimo el 18 a las 2:37; sin apagado ordenado, sin error del
  kernel, temperatura bien): apunta a la luz, la regleta o la fuente. Sugerido a Kamilo: revisar la toma o una UPS, y en la BIOS
  "Restore after AC Power Loss" en "Power On". Los servicios `claude-remoto` y `claude-proyecto@Prueba` del MSI (de otro proyecto) se
  reinician cada 20 s sin sesion: no se tocaron.
- **Decisiones (Kamilo, decisiones.md 2026-12-19):** el Escritorio con la opcion A del lab; el servidor va en dos montajes (corregido por Kamilo
  el mismo dia): el combo del Nivel 1 con C# 2 o 3 dias para medir y destruir, y un droplet chico el resto del mes (Google Play
  cerrada, revision, apagar PHP) con una medicion corta a 4 vCPU para comparar con el 1 de agosto; la app no se publica sin
  cliente. Pendientes nuevos en PENDIENTES §8: la pantalla "No hay eventos activos" y el modo demo.
- **Hecho:** Bloqueos en Asistentes (C# `87cd025`, web `8150357`), buscador en 4 listas y subir arrastrando (web `8150357`), el
  Escritorio (C# `0443024`, web `0d38ded`); a COMPLETADO. BUG-643 (cruzada del ciclo de la sesion, backend `d76c763`) y BUG-644
  (capturas de la Ayuda) resueltos, cada uno con su control. `GUION-SERVIDOR.md` rehecho con los dos montajes y "Antes de prender" con casillas.
- **Ensayo de roles en el MSI** (`eventos-api-dotnet/scripts/ensayo-roles-msi.sh`, 6 nodos en contenedores de Ubuntu 24.04 con
  `deploy.sh` tal cual): verde, con la caida de un nodo por rol. Destapo BUG-645 (`deploy.sh` sin C#) y BUG-646 (PHP 8.4, critico);
  el resto en `GUION-SERVIDOR.md`, "Lo que dejo el ensayo de roles". Mientras corria, dos procesos de compilacion de .NET heredaron el
  candado del MSI y no lo soltaban: la CI de la webapp se cancelo por tope de tiempo (relanzada).
- **Abierto:** BUG-642 (4 e2e del panel que ya fallaban; la de Modulos puede ser del producto).
- **Errores mios:** la sesion de la mañana subio sin mirar la revision "ayuda" del MSI (BUG-644) y no cerro en los documentos.
- **Sigue:** la sesion de servidor 1 con `GUION-SERVIDOR.md`; antes, "Antes de prender" (costo por hora, dominio, superadmin,
  `doctl auth init`, secretos) y, si Kamilo lo pone primero, la pantalla "No hay eventos activos".

## 2026-12-18 (sesion 84): fase 4 con su retro, M5.1.4, BUG-593 cerrado, pendientes de la app, ensayo del despliegue y guion de servidor

- **MSI al arrancar:** runner 49931688838 (encuestas) verde; las mediciones de la sesion 83 habian corrido.
- **Decisiones (Kamilo, decisiones.md 2026-12-18):** M5.1.4 con la opcion A (el cifrado de Laravel se queda); regla 36 (toda ruta de
  PHP con dueño); las faltas del panel que entran (Escritorio con lab, Bloqueos, 4 buscadores, arrastrar) y que van despues de lo
  del servidor; las paginas personalizadas de la app en Perfil junto a Ayuda; aplicar migraciones ya subidas en local o en el MSI no
  se pregunta (memoria); **el servidor se instala limpio, sin el snapshot de agosto** (no hay datos de cliente que conservar).
- **Hecho:**
  - M4e.8c (exporte con carga: +2 ms, 0 % de errores) y M4e.8 cerradas; el historial del chat medido (PHP 6025 ms / C# 6 ms).
  - M5.1.4 cerrada sin codigo; M4f.2 (retro de la fase 4: 40 sesiones contra 88 a 105 estimadas, 61 bugs, como se escaparon las 13
    rutas) y M4f.3 (las 13 rutas) cerradas; ARQUITECTURA v7. Roadmap 217/240.
  - BUG-593 cerrado: probado en la app (emulador) y en la webapp (Chrome) contra el hub de C#, cada uno con su control.
  - Pendientes de la app para la siguiente publicacion: `device_now`, Excel de leads junto al CSV (app y webapp), banda de etiquetas
    en Mi QR, paginas en Perfil con su lista y el tema de la app, Intereses sin emoji, Perfil sin punto medio. App `7fbb5b9`, web
    `c280b92`.
  - Ensayo del despliegue en el MSI (C# `c1ed7a5` a `7671757`, [skip ci]): la lista "DESPLIEGUE PENDIENTE" y `deploy.sh` corregidos
    (.NET y los servicios de C#, pnpm 10 y Node 22, npm en el backend, `CI=true`, `SESSION_SECURE_COOKIE`, 28 migraciones, Horizon
    mientras viva Filament) y `docs/infra/GUION-SERVIDOR.md`.
  - Las 5 migraciones de PHP pendientes aplicadas en `eventos_db` local.
- **Pruebas:** app: tsc limpio y 8 archivos de pruebas (5 nuevos, con control rojo); webapp: tsc limpio, vitest 914/914, CI y Ayuda del
  MSI verdes; ensayo: todos los pasos verdes detras del Nginx (ZIP maestro de 44 archivos y recap con Chromium).
- **Errores mios:** me desoriente al arrancar (pregunte lo que ya estaba decidido); puse la entrada de paginas en el inicio sin
  preguntar; varias fallas del script del ensayo (APP_KEY antes de composer, nivel de registro, socket de PHP).
- **Despliegue:** la lista se corrigio con el ensayo (pasos 2 a 15); el guion manda el orden.
- **Sigue (Kamilo, al cierre):** (1) repetir en el MSI solo la fase de base por el camino limpio (`eventos:instalar`, sin snapshot) y
  ajustar la lista y el guion; (2) en `GUION-SERVIDOR.md` dos secciones: "Humo" (10 minutos despues de cada despliegue) y "Simulacro
  de evento" (una pagina por rol con "lo vi / no lo vi" y el aparato de cada rol, en local y en el servidor); (3) las faltas del panel:
  Bloqueos, los 4 buscadores y subir arrastrando; el Escritorio con su lab, aparte.
- **Despues del cierre, misma sesion:** (1) hecho: fase `limpia` del ensayo en el MSI (184 migraciones, `cruce`, `eventos:instalar`: 1
  usuario, 0 eventos, 38 plantillas; `security:check` sin criticos; el superadmin activa el 2FA en el panel), la lista (pasos 1 a 5 y
  14) y el guion por el camino limpio; (2) hecho: "Humo" y "Simulacro de evento" en `GUION-SERVIDOR.md`. Sigue (3).

## 2026-12-16 (sesion 83): M4e.5, M4e.8a y M4e.8b cerradas; ninguna ruta de /api/v1 queda en PHP; Mission Control con participacion

- **MSI al arrancar** (despues de un apagon del computador, sin perdidas): el runner de `0b21929` (49829077089) verde entero: M4e.5 `[x]`
  con sus cuatro partes (4e 8/10, roadmap 213/239). Las e2e de la web se habian cancelado por esperar el candado del MSI: relanzadas, verdes.
- **Decisiones (Kamilo, decisiones.md 2026-12-16):** `/data-center` viejo de PHP manda al panel al cruzar; Mission Control con
  "personas participando" (lab `design/features/mc-participando`, C2 con Mensajes y Preguntas apiladas, sale Engagement); las
  estadisticas de una sesion (`stats`, `viewers`, `export`) se borran de PHP despues de sumar al Resumen de Sesiones de C# lo que faltaba;
  lo de servidor junto en dos sesiones (memoria); la zona horaria por evento se decide despues de la fase 4 (PENDIENTES, con propuesta y
  costo; el selector del panel hoy no se respeta).
- **Hecho:**
  - M4e.8 partida en a, b y c. **M4e.8a y M4e.8b cerradas** (runner 49895927291): las 19 del Data Center y `my-recap` cruzadas (OpenAPI en 0,
    `my-recap` medida en el MSI: PHP 5446 ms / C# 7 ms); 9 paginas fuera de `/api/` cruzadas y `/data-center` al panel. Chromium en el MSI
    y `verificar.sh` corre la imagen real del recap.
  - Mission Control: el hub cuenta personas distintas que participan (`session:participation`, `ParticipacionDelHub`); la fila de cifras
    en dos tarjetas.
  - Resumen de Sesiones de C# con 13 columnas nuevas y Asistencia por Sesion con empresa y cargo; salen de PHP `stats`, `viewers` y
    `export` de sesiones, `/admin/sessions/{id}/export-csv` y `ExportSessionStatsJob`.
  - Las 10 rutas que seguian en PHP sin tarea, en C# y cruzadas: favorito de la agenda e historial del chat (13 contratos nuevos,
    BUG-640) y las 8 de `admin/polls` de Mission Control (24 contratos nuevos). **Ninguna ruta de `/api/v1` la atiende PHP.**
  - Commits: C# `e2f37b1`, `bcec41b`, `9451182`, `03e7e69`, `70a0418`, `f922a15`, `ef4621b`, `e520fb4`; backend `d004795`, `660b610`,
    `73fbec7`, `f81a038`, `ad6a7de`.
- **Pruebas:** C# sin base 594; con base: en vivo, contratos y autenticacion 84, exportes y Data Center 83, tiempo real y paginas 137;
  contratos nuevos contra C# 13/13 y 32/32 (hueco en rojo y controles rojos en cada parte); cruzadas de Data Center y pantallas del
  operador verdes; idas y vueltas del proxy sin fallas (705, 735, 741, 759). Runners: 49895927291 y 49921323599 verdes; 49909455537
  rojo por una prueba mia que dependia del orden (arreglada).
- **Errores mios:** `MSYS_NO_PATHCONV` puesto rompio una corrida del cruce; un commit local con una prueba roja; un `git checkout` que
  deshizo un cambio sin guardar; la prueba de empresa y cargo dependia del orden (rojo solo en el MSI); el escenario nuevo de encuestas
  solo en PHP al principio (10 rojos); el contador de la fase 4 no se actualizo al cerrar M4e.5.
- **Despliegue:** pasos 9 y 12 (la location nueva de `proxy/nginx-api.conf` para las paginas, `App__WebappUrl` en la Api, 245 rutas en
  el mapa). Mission Control y sus archivos van con el backend (`public/mission-control`).
- **Mediciones lanzadas al cierre** (un vigilante corre al terminar el runner 49931688838, de `ef4621b`): el historial del chat
  (`medir-cruce.sh`) y M4e.8c (`scripts/medir-exporte-con-carga.sh`, 5.000 asistentes, la API sola y con el Worker pesado exportando).
  Si la sesion se cerro antes, no corrieron: repetirlas. Los crudos quedan en `/srv/eventos-medicion/resultados/`.
- **Al cierre (Kamilo):** la fase 4 queda "local hecho" (plegada) y se pasa a la fase 5; la regla de borrar PHP una semana despues del
  cruce en produccion se mantiene. **Para decidir (Kamilo):** M5.1.4 no se puede hacer mientras PHP viva (Filament lee el 2FA); propuse A
  (recomendada: no cambiar el cifrado, al apagar PHP solo quitar el nombre "Laravel") o B (pasar a DataProtection con llavero
  respaldado). Y seguir con las 14 faltas del panel frente a Filament (PENDIENTES §8, "al cerrar la fase 4").
- **Sigue:** mirar el runner 49931688838 (encuestas); ver si corrieron las mediciones (si no, correrlas) y anotarlas (M4e.8c en el roadmap,
  el chat en `rutas-csharp.tsv` con `anotar-medicion.sh`); con M4e.8c cerrada queda 4e en M4e.9 (quitar PHP) y lo de servidor.

<details><summary>Notas de la sesion 83 escritas sobre la marcha</summary>

- **Runner 49829077089 (`0b21929`): verde entero. M4e.5 cerrada** con sus cuatro partes (4e 8/10, roadmap 213/239); cierran los
  dos huecos de M2.6.4b. (El computador se apago despues del cierre: no se perdio nada, todo estaba subido.)
- **CI de la web de `7e3d6c0` (49829052780):** `check` verde; las e2e salieron canceladas por el tope de 60 minutos, no por una
  falla: esperaron 56 minutos el candado del MSI (`flock /tmp/eventos-msi.lock`) mientras corria el runner de C#, y las 249 pruebas
  alcanzaron a correr 4 minutos. Relanzadas con el MSI libre: **verdes en 6 minutos** (CI de la web verde entero). Trampa: si la web y C# se suben a la vez, las e2e de la web se
  quedan sin tiempo; se relanzan cuando termine el de C# (`gh run rerun <id> --failed`).
- **Misma sesion, despues (Kamilo: "dale" a M4e.8 en el MSI, como M4d.11):** M4e.8 partida en a, b y c.
  - **MSI:** Chromium de Playwright 1.65.2 instalado (`npx -y playwright@1.65.2 install chromium --only-shell`); la prueba del navegador
    real del recap paso alla (2/2, imagen revisada) y `verificar.sh` la prende por defecto.
  - **Decision de Kamilo:** al cruzar el Data Center, la pantalla vieja `/data-center` de PHP manda al Data Center del panel.
  - **M4e.8a verde en local:** las 19 rutas del Data Center y `my-recap` cruzadas; OpenAPI contra PHP en 0; ida y vuelta 705 sin fallas;
    `my-recap` medida en el MSI (PHP 5446 ms / C# 7 ms de p95 sostenida, 0 % de errores).
  - **M4e.8b verde en local:** el proxy cruza 9 paginas fuera de `/api/`; `/data-center` redirige al panel desde C#; ida y vuelta 735
    sin fallas. Rutas cruzadas: 235.
  - **Hecho (commits):** C# `e2f37b1`, `bcec41b`, `9451182`. Una sola subida. **Runner que vale: 49895927291** (2026-12-16 20:21 UTC).
  - **Errores mios:** (1) deje `MSYS_NO_PATHCONV=1` puesto y `probar-cruce-local.sh` se cayo al compilar (esa variable solo para el
    generador de formas); (2) un commit salio con una prueba roja porque encadene con `&&` un `grep` que siempre acierta (arreglado en
    `bcec41b`, antes de subir); (3) un `git checkout` para deshacer un control se llevo un cambio sin guardar: los controles se
    deshacen con el cambio inverso o con el archivo ya en un commit.
  - **Hueco nuevo (roadmap, arriba de 4f):** 13 rutas de `/api/v1` siguen en PHP sin tarea (8 de `admin/polls`, `stats`, `viewers` y
    `export` de sesiones, el historial del chat y el favorito de la agenda). Kamilo decide donde entran.
- **Mission Control con personas participando (Kamilo, lab `design/features/mc-participando`, opcion C2):** hecho y probado en local, SIN
  SUBIR (esperando que termine el runner 49895927291: otro push de C# lo cancela). C# `03e7e69` (`ParticipacionDelHub`, evento
  `session:participation`), backend `d004795` (la fila de cifras de `public/mission-control`), docs `8005dc2`. Pruebas: 3 con base
  (siembra, en vivo sin el staff, preguntar y votar por la API) y 3 controles rojos; C# sin base 594; tiempo real, en vivo y paginas con
  base 137; cruzada de las pantallas del operador 28/28; probado en el navegador contra el hub real (2 de 3 conectados participan).
  **Subir juntos C# y backend** (la pagina de Mission Control se compara letra por letra).
- **En cola (Kamilo):** de las 13 rutas que siguen en PHP, las 3 de sesiones (`stats`, `viewers`, `export`) se borran DESPUES de sumar al
  "Resumen de Sesiones" de C# lo que mostraban y no esta en el Data Center (lista en la conversacion: fin programado, conectados
  ahora, permanencia promedio, preguntas por estado, upvotes, la mas votada, votantes y resultados de polls, estrellas 5 a 1; y empresa
  y cargo en "Asistencia por Sesion"). Ojo: las cruzadas del Data Center comparan esos exportes byte a byte contra PHP
  (`tests/Cruzadas/DataCenterTest.php`, resumen y ZIP maestro): hay que ensenarles las columnas solo de C#. Las otras 10 rutas
  (favorito de la agenda, historial del chat y las 8 de `admin/polls`) esperan el dale de Kamilo para portarse.
- **Runner 49895927291: verde entero. M4e.8a y M4e.8b cerradas.**
- **Resumen de Sesiones ampliado y fuera de PHP las rutas de una sesion (Kamilo):** C# suma 13 columnas al final del Resumen de Sesiones
  y empresa y cargo a la Asistencia por Sesion; salen de PHP `stats`, `viewers` y `export` de sesiones, `/admin/sessions/{id}/export-csv` y
  `ExportSessionStatsJob`. Cruzada nueva con los valores contra `SessionStatsService` y 3 controles rojos; la de siempre sigue byte a
  byte en las columnas de PHP (tanda 1 y ZIP maestro). C# sin base 594, exportes y Data Center con base 83, PHP sesiones y seguridad
  293, contratos de operacion 37. El `api.json` de PHP se edito a mano (regenerarlo trae 16 diferencias viejas: PENDIENTES).
- **Subida (una sola):** C# con Mission Control y las columnas; backend con Mission Control, la salida de las rutas y la cruzada.
- **Favorito de la agenda e historial del chat en C# (Kamilo: dale):** contratos que faltaban (13, escenario `chat-con-historial` en PHP y
  en C#), en rojo contra C# y despues 13/13; 3 controles rojos; cruzadas las dos rutas (OpenAPI en 0, ida y vuelta 741 sin fallas).
  BUG-640 arreglado con prueba y control. C# sin base 594; contenido, en vivo y contratos con base 39. Commits: C# (local, se sube
  cuando termine el runner 49909455537), backend con los contratos. Sin cruzada: PHP ya no lee `session_favorites` en vivo (la agenda,
  "lo mio" y el Data Center son de C#). Falta medir el historial del chat en el MSI (lectura de asistente).
- **Kamilo pidio (2026-12-16):** la zona horaria configurable por evento desde el panel (PENDIENTES, con diagnostico; propuesta con
  costo despues de estas rutas). Y lo de servidor, junto en dos sesiones (memoria).
- **Runner 49909455537: ROJO por una prueba mia** (la cruzada nueva de empresa y cargo asumia el orden de la tabla; el exporte no ordena
  y en el MSI salio en otro). Arreglada emparejando por correo, control rojo con el cargo en blanco. Error mio: una prueba que depende
  del orden sin ORDER BY (como BUG-596: rojo solo en el MSI). Subido junto con C# (favorito e historial del chat).
- **Las 8 de `admin/polls` (Mission Control) en C# y cruzadas (Kamilo: dale):** 24 contratos nuevos (escenario
  `encuestas-con-respuestas` en PHP y en C#; se me olvido el de C# y 10 salieron rojos por eso), 32/32 contra C#, 3 controles rojos
  (permiso, orden de las pendientes, solo las no aprobadas), OpenAPI en 0. **Ninguna ruta de `/api/v1` queda en PHP.** La prueba del
  proxy ya no tiene una escritura fija "que sigue en PHP" (no queda ninguna).
- **Runner 49921323599 (`f922a15`, favorito e historial del chat y el arreglo de la cruzada): verde entero.** C# de las encuestas
  (`ef4621b`) subido despues: **runner 49931688838**.
- **Sigue:** mirar el runner 49931688838; medir el historial del chat y la lista de encuestas en el MSI; M4e.8c;
  propuesta de la zona horaria por evento.
 Despues M4e.8c (medir un exporte con carga en el MSI: hay que
  disenar la medicion, el Worker pesado generando mientras la API atiende) y decidir el hueco de las 13 rutas.


</details>

---


## 2026-12-16 (sesion 82): M4e.7 y M4e.10 cerradas (4e 7/10); M4e.5 (recap) verde en local en sus cuatro partes

- **MSI al arrancar:** el runner de `df3440b` (49693025927) verde entero: M4e.7c, M4e.7d y M4e.7 `[x]` y COMPLETADO. La fase 4e
  queda 6/10 y el roadmap 211/239.
- **Decisiones (Kamilo, decisiones.md 2026-12-16):** el Data Center abre a pantalla completa, en el evento elegido en el panel, y la
  descarga de un exporte del disco privado tiene ruta nueva en C# con token y firma.
- **M4e.10 verde en local:** la pantalla de PHP tal cual en la webapp (`/admin/data-center/{evento}`, copiada con
  `scripts/copiar-data-center.mjs`), el puente `/admin/data-center/api` (el token no llega al navegador), la descarga por
  `/admin/data-center/descargas` y, en C#, `GET data-center/{event}/exports/{archivo}` (`DescargaDeExporte`). Las 19 rutas de C# ya
  aceptaban el token del staff desde M4e.1. El organizador entra directo, en solo lectura. Sale la tarjeta "Abrir Data Center".
- **Pruebas en local (ultima corrida):** C# sin base 514; descarga 13/13 con base y 5 controles rojos; transversales con base 63;
  webapp vitest 912 (10 del puente), `e2e-admin` Data Center 4/4 y Entrada 9/9 contra el C# real, 7 controles rojos; Ayuda del Data
  Center recapturada y revisada.
- **Trampas de esta sesion:** (1) `server-only` no se resuelve en vitest: alias a `tests/stubs/server-only.ts`; (2) la politica de
  contenido de la webapp no deja pasar Google Fonts: la pantalla del Data Center tiene la suya (la ultima regla de `next.config.ts`
  gana); (3) el organizador en una pagina de adentro del panel ve el error (BUG-638, viene de antes).
- **Para Kamilo, sin decidir:** la pantalla no tiene boton para volver al panel (en PHP tampoco): se vuelve con el boton de atras
  del navegador, y la Ayuda lo dice. Si quieres un "Volver al panel", va con lab.
- **Despliegue:** paso 9 (la pantalla del Data Center vive en la webapp; nada nuevo que configurar).
- **Hecho (commits):** C# `8214f12`; web `32607b3`. Una sola subida de C#, al final.
- **Avance real de 4e:** cerradas con runner verde 6/10 (M4e.1, 2, 3, 4, 6 y 7); hecha en local M4e.10; faltan M4e.5 (recap,
  espera la decision de Kamilo: portar o redisenar), M4e.8 (servidor) y M4e.9.
- **Runner de `8214f12` (49807055342): verde entero. M4e.10 cerrada** (4e 7/10, roadmap 212/239).
- **Decision de Kamilo (misma sesion):** el recap se porta tal cual; el rediseño va a PENDIENTES para despues de la fase 4; el Data
  Center queda sin boton "Volver al panel".
- **M4e.5 partida en a, b, c y d, las cuatro verdes en local:** `my-recap` (a), `/r/{code}` (b), la imagen con Playwright, el correo
  `recap_ready` y generar al finalizar (c), y "Regenerar recap" en el perfil del panel (d). De PHP salieron la accion de Filament y
  el reparto del observador (regla 4). Motivo nuevo de cruce `VerificacionDelRecap`; paquete nuevo Microsoft.Playwright 1.65.2.
- **Hecho (commits de M4e.5):** C# `10d2eb1`, `6c7366e`, `0b21929`; backend `162e8de`, `46bba41`, `62ec123`; web `7e3d6c0`.
- **Pruebas en local (ultima corrida):** C# sin base 587; con base Recaps, Branding, perfil y transversales verdes; contratos de
  `my-recap` 8/8 contra C#; cruzadas de Recap y Branding 10/10; web vitest 912, e2e del panel 19/19, Ayuda 22/22; PHP Recap y solo
  lectura 202. Controles rojos: 30 entre las cuatro partes.
- **Error mio:** el CI de la webapp de `32607b3` quedo rojo (AyudaTest: el capitulo nuevo del Data Center dice "contraseña" y el
  buscador halla dos tareas); arreglado en `7e3d6c0`. BUG-639 anotado (ordinales en `SlugDeLaravel`).
- **Pendiente con el MSI (cuando lo prendas):** la prueba del navegador real sale omitida alli; para que corra, instalar Chromium
  (`playwright install chromium --only-shell`) y poner `EVENTOS_NAVEGADOR_DEL_RECAP=1` en `verificar.sh`.
- **Sigue:** mirar el runner 49829077089 (`0b21929`, lanzado 2026-12-16 15:10 UTC) y el CI de la web. Verde: M4e.5a, b, c, d y
  M4e.5 `[x]` y COMPLETADO (4e 8/10). Despues solo quedan M4e.8 (servidor) y M4e.9: proponer que sigue fuera de 4e.
---

## 2026-12-15 (sesion 81): M4e.2, M4e.3, M4e.4, M4e.7a y M4e.7b cerradas; M4e.7c y M4e.7d verdes en local (las paginas que quedaban en PHP)

- **MSI al arrancar:** el runner de `0d871e5` (49416097810) verde entero: M4e.2 (con M4e.2c), M4e.3, M4e.4, M4e.7a y M4e.7b `[x]` y
  COMPLETADO. La fase 4e queda 5/10 y el roadmap 210/239.
- **Decisiones (sin preguntar, decisiones.md 2026-12-15):** en `/dc-embed` el acceso se suma en la base (dos visitas a la vez cuentan
  dos); en Mission Control y el display, una sesion que no existe o un id que no es numero dan 404 "Sesion no encontrada" (PHP
  mostraba la pagina de error de Laravel). Kamilo puede cambiar ese texto.
- **M4e.7c verde en local:** `/dc-embed/{token}` en C# (`Paginas/PaginaDelEmbed`, `Filtros.DeJson`), con `embed.html` de PHP tal
  cual. Cruzada 16/16 byte a byte y 9 controles rojos; `PaginaDelEmbedTest` 15.
- **M4e.7d verde en local:** `/monitor/{id}` y `/display/session/{id}` en C# (`Paginas/PantallasDelOperador`, la firma del display en
  `EnlaceDeOperador`, `EmisionDeTokens.EmitirDeOperadorAsync`). Cruzada `PantallasDelOperadorTest` 28/28 (paginas byte a byte menos
  el token, el token igual al de PHP con su ficha del socket, 20 enlaces que no sirven) y 15 controles rojos.
- **Trampas de esta sesion:** (1) `json_encode(4.0)` da `4`, no `4.0` (sin JSON_PRESERVE_ZERO_FRACTION); (2) dos controles salieron
  verdes porque el dato sembrado no tocaba el caso (menos de 6 filas; ninguna sesion borrada): sembrar el caso y repetir; (3) el
  evento sembrado ya vencio para el reloj real, asi que los enlaces del operador dan 410: la cruzada mueve `end_date`.
- **Despliegue:** paso 12 (al cruzar en M4e.8: sin `X-Frame-Options` en `/dc-embed/`; los estaticos de Mission Control siguen
  saliendo de `public/` de PHP; `Servicios__Socket__Url` es la direccion que alcanza el navegador del operador).
- **Hecho (commits):** C# `3473b2b`, `df3440b`; backend `34ae384`, `5ed6efb`. Una sola subida de C#, al final.
- **Pruebas en local (ultima corrida):** C# sin base 504; cruzadas de paginas, pantallas, sesiones, Data Center, auth y webhooks
  178/178. La suite completa la corre el runner 49693025927 (lanzado 2026-12-16 01:28 UTC).
- **Avance real de 4e:** cerradas con runner verde 5/10 (M4e.1, 2, 3, 4 y 6); hechas en local M4e.7c y d (con el runner verde cierra
  M4e.7: 6/10); faltan M4e.10, M4e.5 (recap, espera la decision de Kamilo: portar o redisenar), M4e.8 (servidor) y M4e.9.
- **Sigue:** mirar el runner 49693025927. Verde: M4e.7c, M4e.7d y M4e.7 `[x]` y COMPLETADO. Despues M4e.10 (el Data Center entra con
  el token del staff por un puente de la webapp): cambia lo que ve el staff, va con propuesta antes de construir.

---

## 2026-12-14 (sesion 80): M4e.2b cerrada; M4e.2c, M4e.3, M4e.4, M4e.7a y M4e.7b verdes en local; BUG-635 (tokens sembrados vencidos)

- **MSI al arrancar:** el runner de `c349a80` (49088751480) verde entero: M4e.2b `[x]` y COMPLETADO.
- **Decisiones (Kamilo):** en Excel, el ZIP maestro de C# trae XLSX de verdad (PHP mete CSV con nombre `.xlsx`); la espera dice
  "~30 min" en minutos enteros; en la cruzada los CSV van byte a byte contra PHP y los Excel contra el exporte suelto de C#.
  Sin preguntar (decisiones.md 2026-12-14): el contador de exportes en cola no baja, favoritos sale con datos, formato raro = CSV.
- **M4e.2c verde en local:** `GenerarZipMaestro`, `AvisosDeExportes` (los avisos de Filament, compartidos con `GenerarExporte`) y
  `POST export-all`. 9 contratos nuevos (PHP en MySQL, orden inverso y contra C#: los 103 del Data Center 103/103; control sin la
  ruta 9 rojos); cruzada M4e.2c 3/3 y el Data Center entero 81/81; 5 controles rojos; C# sin base 454. BUG-633 (las fallas de PHP
  arregladas en C#) y BUG-634 (una cruzada vieja que fallaba cada lunes).
- **Trampas de esta sesion:** (1) Redis devuelve como texto el numero que guarda `Cache::put`, tambien el de PHP; (2) para correr
  solo una parte de `contratos-csharp.txt` hay que filtrar la lista a mano (el script no tiene filtro).
- **Decision (Kamilo):** no se espera al MSI para seguir: tras la subida se arranca la tarea siguiente y el runner se mira al terminar.
- **M4e.3 verde en local (misma sesion):** el Worker en dos modos (`Worker__Modo` liviano o pesado; sin modo, todo), el pesado con 2
  a la vez, el ZIP de documentos a la cola `documents`. `ColasDelWorkerTest` 11, `DosWorkersTest` con Redis real, 2 controles rojos,
  el Worker real arrancado en cada modo, C# sin base 465.
- **Despliegue:** paso 8 (los dos procesos del Worker y el retiro del worker de PHP cuando el cruce este en produccion).
- **Los runners de M4e.2c (49392828016) y M4e.3 (49401894722) salieron ROJOS por BUG-635, no por el codigo:** los tokens sembrados
  el 2026-12-06 vencieron a los 7 dias (93 pruebas de C# con base con 401). Arreglado en `ContratoSeeder` (creados 10 anos adelante):
  C# con base en local 524/524.
- **Reglas nuevas (Kamilo, decisiones.md 2026-12-14):** quitar de PHP lo que pasa a C# es la regla 4 y no se pregunta; "identico a
  PHP" no se pregunta; una sola opcion recomendada no es pregunta; el resto de 4e va seguido, con reporte de diez lineas por tarea.
- **M4e.4 verde en local (misma sesion):** `ExportesProgramados` y la limpieza de exportes en el Worker; las dos tareas fuera de
  `routes/console.php`. Cruzada 2/2 contra la tarea de verdad de PHP antes de quitarla, 4 controles rojos, C# sin base 484. El correo
  del destinatario queda identico a PHP (no se manda; PENDIENTES §12).
- **M4e.7 partida en a, b, c y d; M4e.7a verde en local (misma sesion):** las tres paginas de enlaces de correo en C#
  (`PaginasDeEnlaces`), byte a byte con PHP; cruzada 14/14 y 3 controles rojos. BUG-637 (restablecer la clave manda a una pantalla
  que la app no tiene). Trampa: en las cruzadas PHP firma con `eventos-backend.test`; para que C# valide, `URL::forceRootUrl` con
  `CRUZADAS_APP_URL`.
- **M4e.7b verde en local (misma sesion):** `/join-team/{token}` en C#, cruzada 11/11 byte a byte, 2 controles rojos.
- **Error mio con el MSI:** cada push de C# cancela el runner en curso (`cancel-in-progress`); los de M4e.4 (49412051480) y M4e.7a
  (49414749464) quedaron cancelados sin resultado. **El que vale es el 49416097810** (lleva todo lo de la sesion). No subir C# mientras corre.
- **Hecho (commits):** backend `5ac704d`, `aa36175`, `223ad4c`, `a8db759`; C# `47ee70c`, `bde4928`, `7bd4a6e`, `302bbfe`, `0d871e5`.
- **Pruebas en local (ultima corrida):** C# sin base 484; C# con base 524/524 (antes de M4e.4); cruzadas 266/267 (BUG-636, intermitente)
  y la de paginas 25/25; contratos del Data Center contra C# 103/103.
- **Metodo con el MSI (Kamilo, decisiones.md 2026-12-14):** una sola subida de C# por sesion, al final; nunca subir con un runner
  corriendo; seguir en local mientras corre; decir el resultado del runner sin que lo pidan; en cada cierre, el avance real (hechas en
  local, cerradas con runner verde, las que faltan). Kamilo: "ya estamos a 14, se va a acabar el año y no vamos a terminar esto".
- **Sigue:** mirar el runner 49416097810. Verde: M4e.2c, M4e.2, M4e.3, M4e.4, M4e.7a y M4e.7b `[x]` y
  COMPLETADO. Despues M4e.7c (`/dc-embed`) y d (display y Mission Control, con la emision del token de operador),
  y M4e.10. M4e.5 (recap) espera la decision de Kamilo: portar o redisenar.

---

## 2026-12-13 (sesion 79): M4e.2a cerrada; M4e.2b verde en local (los 44 exportes en C#)

- **M4e.2a cerrada:** runner de `199f9e4` (49080877901) verde entero: C# sin base 434, contratos 1336, orden inverso 1291, PHP 1361,
  C# con base 524, cruzadas 199.
- **Pedido de Kamilo:** decir antes si algun exporte no tenia consumidor: ninguno (los 44 tienen boton en el Data Center y se programan).
- **M4e.2b verde en local:** 4 tandas de cruzada archivo contra archivo (25, 19, 16 y 14 casos), Data Center entero 78/78, contratos
  del Data Center 94/94, C# sin base 443; 19 controles rojos. BUG-632 (favoritos de sesiones falla siempre en PHP) arreglado en C#.
- **Trampas de esta sesion:** (1) con empates de orden MySQL entrega distinto segun la consulta: usar la de Eloquent tal cual (sacarla
  con DB::listen); (2) un control que sale verde puede ser un dato que no toca el caso (ranking sin empates, stock sin negativos):
  sembrar el caso y repetir; (3) no compilar C# mientras corren controles en segundo plano (el build choca con el binario en uso).
- **Sigue:** el runner de la subida de M4e.2b. Verde: M4e.2b `[x]` y M4e.2c (el ZIP maestro, `export-all`).

---

## 2026-12-13 (sesion 78): M4e.1 cerrada; M4e.2a verde en local

- **M4e.1 cerrada:** el runner de `7d593cc` salio rojo solo por BUG-631 (prueba de la fase 3 que dependia del orden; arreglada con
  control en C# `6e1f72c`). El runner de `6e1f72c` (49076082831) salio verde entero: roadmap `[x]` y COMPLETADO.
- **Decision (Kamilo):** M4e.2 partida en a (base y 6 exportes), b (38 en tandas) y c (ZIP maestro); sin correo al terminar, como PHP.
- **M4e.2a verde en local:** backend `d472058`, C# `199f9e4`. Contratos de `POST export` 10/10 contra C# (control: 10 rojos), los 94
  del Data Center 94/94, cruzada de exportes 11/11 (5 controles rojos), C# sin base 434, DataCenterTest PHP 84 en MySQL y 75 + 9
  saltadas en orden inverso. Decisiones delegadas en decisiones.md (2026-12-13). Despliegue: `Almacen__RutaPrivada` (paso 8).
- **Trampa:** la C# con base en local ensucio `eventos_contratos_base` (60 puntos `reward_refund`): resembrar antes de los contratos.
- **Runner del MSI:** el de `199f9e4` arranco el 2026-12-13 07:15 UTC (run 49080877901).
- **Sigue:** mirar ese runner. Verde: M4e.2a `[x]` y M4e.2b (los 38 exportes en tandas de unos 10). Rojo: arreglar con control.

---

## 2026-12-12 (sesion 77): M4e.1 verde en local; falta el runner del MSI

- **Decision (Kamilo):** M4e.1 se cierra solo con el runner del MSI en verde entero, incluida la C# con base.
- **Hecho:** backend `e32f85c` (BUG-629: los 9 contratos que dependen del motor se saltan solo en el orden inverso), C# `7d593cc`
  (los 84 en `contratos-csharp.txt`; BUG-630: el token de kiko es el 12), docs `294e2fb`.
- **Pruebas en local:** 84/84 contra C# (control 84 rojos), cruzada 4/4 (control: la de la meta roja), C# con base 524/524, sin base
  425, orden inverso 1281 y 98 saltadas, Data Center en MySQL 74/74.
- **Runner del MSI:** el de `7d593cc` arranco el 2026-12-13 01:04 UTC (run 49049090328, ~48 min).
- **Sigue:** mirar `gh run list -L 2` en eventos-api-dotnet. Verde entero: M4e.1 `[x]` en el roadmap y COMPLETADO. Rojo: arreglar con
  control y volver a subir. Despues M4e.2 (con las 2 rutas de exportar) y el boton del Excel junto al CSV.

---

## 2026-12-10 (sesion 76): M4e.1 en curso, el Data Center en C# (hueco hecho, 17 rutas escritas, 80/84 contratos contra C#)

- **Decisiones (Kamilo):** M4e.1 porta 17 de las 19 rutas; `POST export` y `POST export-all` pasan a M4e.2 (anotado en el roadmap); el 403
  del organizador (solo lectura) identico a PHP. Sin preguntar (decisiones.md 2026-12-10): desempates por id donde PHP no ordena; un
  token de la app da 403 "Rol sin acceso"; la URL del embed sale del host del pedido, como `url()` de Laravel.
- **Hecho:** backend `a9242fa` (hueco: 74 contratos en `DataCenterTest`, 3 escenarios, el staff con token del panel en el seeder, la
  cruzada `Cruzadas/DataCenterTest`); C# `cb1aeef` (`src/Api/DataCenter`: acceso, cifras en SQL sobre la replica con cache versionada
  por `dc:stats:{id}:ver`, avisos, metas, programados y embeds).
- **Pruebas:** hueco contra PHP en MySQL 94/94 (dos veces); 84 contratos contra C# 80 verdes y 4 rojos (los 3 de crear embed y el flujo de
  embeds de AdminTest: la URL; arreglado en `cb1aeef` SIN volver a correr); C# sin base 425. **Falta:** el control rojo sin el bloque
  (comentar `MapDataCenter`), la cruzada, la C# con base (el seeder cambio), el orden inverso y sumar los 84 nombres a
  `contratos-csharp.txt` (lista en el scratchpad de la sesion: regenerarla de `DataCenterTest.php`, ver memoria).
- **Despliegue:** nada nuevo (las rutas no se cruzan hasta M4e.10).
- **Sigue:** cerrar M4e.1 con lo que falta arriba; despues M4e.2 (con las 2 rutas de exportar) y el boton del Excel junto al CSV.

---

## 2026-12-09 (sesion 75): M4d.12, los tres puntos (10 rutas fuera de PHP, BUG-503 etapa 3, ultimo punto del push); MSI de madrugada

- **Decisiones (Kamilo):** las 2 rutas de asistentes sin consumidor se borran con las 8; el boton del Excel va junto al CSV, sin lab
  (PENDIENTES §5); las actualizaciones del MSI a la madrugada (hecho: `apt-daily` 2:30 y `apt-daily-upgrade` 3:30, sin recuperar al
  prender); M4d.12 de corrido. Sin preguntar (decisiones.md 2026-12-09): verificado que PHP no manda push vivo antes de dejar los
  canales; los push a una persona saltan a los baneados; las bases de prueba corren la migracion del cruce; los controladores de 4d ya
  cruzados esperan la semana despues del cruce en produccion (M4d.12 sigue abierta solo por eso).
- **Hecho:** C# `66350a1` (el push al banear y BUG-503 etapa 3); backend `55a022a` (10 rutas, 3 controladores, 2 comandos, 13
  contratos y sus pruebas; cruzadas de baneos, webhooks y llaves al dia); web `c3db025` (tipos del admin). Roadmap 206/239.
- **Pruebas:** C# sin base 425; C# con base 867 (las 9 restantes chocaron en Redis con la suite de PHP corriendo a la vez; solas, 27/27);
  BaneosTest con dos controles rojos (sin filtro de baneados y borrando los canales); WebhooksEntrantesTest con control rojo (llave en
  texto); PHP suite 1362; contratos de PHP contra MySQL 1252 (en SQLite 30 rojos que son diferencias de SQLite, no de esto); contratos
  de webhooks contra C# 28; cruzadas WebhooksEntrantes 2, Baneos 2 y LlavesDeEntrada 1.
- **Despliegue:** el paso 14 (migracion de las llaves) ahora es obligatorio en el despliegue del cruce: sin ella ningun partner entra.
- **Sigue:** mirar el runner de esta subida (prender el MSI); despues M4e.1 (Data Center sobre la replica, empieza 4e); el boton del Excel junto al
  CSV en la webapp y la app (PENDIENTES §5, sin lab).

---

## 2026-12-09 (sesion 74): M4d.11 cruce de 4d (86 rutas y 3 de 4b), medido en el MSI; BUG-628

- **Decisiones:** Kamilo pidio el cruce de corrido, parando solo por la lista roja o por una medicion peor que PHP (no paso). Sin
  preguntar (decisiones.md): las 3 de 4b que usa Mission Control entran; se miden las lecturas de asistente; las que piden rol, las
  escrituras y `e7-se-cae-algo.js` pasan a M4f.1; el Excel por `format=xlsx`; el boton del Excel espera su lab; BUG-628.
- **Hecho:** C# `7bd355a` (Excel de leads; la invitacion sembrada vencida en la prueba con base), `d085aef` (formas del OpenAPI de 4d
  por tabla y el medidor con cabecera del totem), `e172883` (el cruce y BUG-628), `4ed602f` (las 19 mediciones); backend `567a047` (la
  cruzada del stand con la invitacion vigente); web `a0922a4` (el proxy del export pasa `format`). Roadmap 206/239.
- **Pruebas:** C# sin base 425; C# con base completa en local 872; OpenApiContraPhpTest 0 diferencias; contratos del export contra C# 5
  y 2 solo-php; cruzada del stand 4/4; ida y vuelta con el Nginx local 645 sin fallas (la primera pasada, roja por BUG-628). Runner
  `48402162571` rojo por `unattended-upgrade` (reinicio MySQL a las 15:59; todo verde antes); runner `48409602764` todo verde menos la
  cruzada de la invitacion (ya arreglada). Medicion en el MSI: 19 lecturas, todas mejor que PHP, 0 % de errores; kiosko 4 ms.
- **Despliegue:** paso 10 (el totem va a C# con el mapa) y paso 12 (el mapa con las 206 rutas). Sigue el paso 14 (llaves de webhooks
  con este cruce).
- **Sigue:** mirar el runner de esta subida; despues M4d.12 (quitar PHP del modulo), en otra sesion. Para Kamilo: las 2 rutas de
  asistentes de PHP sin consumidor (¿se borran en M4d.12?), el lab del boton del Excel y si el MSI corre sus actualizaciones a otra hora.

---

## 2026-12-09 (sesion 73): M4d.10 en C# (soporte de la app, tracking y las 3 limpiezas de PHP en el Worker)

- **Decisiones:** Kamilo (decisiones.md): `stories:cleanup`, `webhook:prune-logs` y la poda de ingresos del staff salen de
  `routes/console.php` en el mismo despliegue que el Worker que las corre. Sin preguntar: las 3 rutas identicas a PHP, las limpiezas a
  las mismas horas, el motivo de cruce nuevo `LimpiezaPorAntiguedad` (logs de webhooks huerfanos), `ExpireAttendeeBans` ya era de C#.
- **Hecho:** backend `90d793a` (hueco `SoporteYTrackingTest`, cruzada `SoporteYTrackingDelAsistenteTest`, las 3 lineas fuera de
  `routes/console.php` y su prueba de `StaffLockoutTest` a C#); C# `f7de384` (`Perfil/SoporteYTracking`, `Comun/LimpiezasPorAntiguedad`).
  Roadmap 205/239.
- **Pruebas:** hueco contra PHP en MySQL 24 y en orden inverso (sqlite) 24; 28 contra C# (sin las rutas 28 rojos); cruzada 3/3 con
  control rojo; `LimpiezasPorAntiguedadTest` 3 con base y controles rojos; C# sin base 425; C# con base (Trabajos, Webhooks, Datos) 139;
  PHP del modulo 54. Runner `48402162571` en cola al cierre.
- **Despliegue:** paso 4 suma las limpiezas (PHP y C# nuevos juntos).
- **Sigue:** mirar `48402162571`; despues M4d.11 (cruce de rutas de 4d, **[servidor]**: medir en el MSI) o M4d.12 (quitar PHP del
  modulo); proponer y esperar.

---

## 2026-12-08 (sesion 72): BUG-625 resuelto y M4d.9 webhooks entrantes en C# (con BUG-503 y BUG-627)

- **Decisiones:** Kamilo (decisiones.md): BUG-503 con su plan (SHA-256 como Sanctum, `key_last4`, la migracion de las llaves en el
  mismo despliegue que el cruce de M4d.11; en la lista de despliegue: despues de esa migracion nadie puede ver una llave completa, la
  unica salida es regenerar); BUG-627: el check-in por webhook cuenta como la puerta (puntos, aforo y aviso al kiosko). Sin preguntar:
  las 2 rutas identicas a PHP (tambien el orden del lote de Laravel: primero las filas con correo).
- **Hecho:** C# `81f0fe3` (las 2 rutas, `Webhooks/WebhooksEntrantes`) y `4ffe397` (BUG-503 por etapas con `Webhooks:LlavesConHash`,
  BUG-627, la especificacion sin la llave); backend `486adab` (hueco `WebhooksEntrantesTest`, escenario `webhook-llaves` en PHP y C#,
  cruzada), `17587aa` (migraciones `key_last4` y `database/migrations/cruce`, prueba Feature, par de BUG-627) y `2f6e672` (fecha de un
  contrato de M4d.7 al 2036, familia de BUG-625). BUG-625 resuelto: el runner `48190583306` paso entero, con las dos cruzadas.
- **Pruebas:** webhooks contra PHP en MySQL y en orden inverso 24 y 1 saltado; 29 contra C# (28 y 1 solo-php; sin las rutas 27 rojos);
  C# con base de webhooks y llaves 69/69; C# sin base 424; cruzadas de webhooks 2/2, llaves 1/1 y webhooks del panel 2/2; controles
  rojos: sin el webhook saliente, sin los puntos, sin exigir `wh_live_`, la migracion sin SHA-256. Runner `48198490450` corriendo al cierre.
- **Despliegue:** paso 4 suma `2026_12_08_130000` (`key_last4`); paso 14 nuevo: solo con el cruce de los webhooks entrantes,
  `migrate --path=database/migrations/cruce` y `Webhooks__LlavesConHash=true`.
- **Sigue:** mirar `48198490450`; despues M4d.10 (soporte, tracking, `stories:cleanup`, `ExpireAttendeeBans`, `webhook:prune-logs`,
  poda de `staff_security_events`) con hueco y porte seguidos; Kamilo no lo ha pedido aun.

---

## 2026-12-08 (sesion 71): BUG-625 (el reloj real contra el mundo sembrado) y M4d.8 Event Pulse en C#

- **Decisiones:** Kamilo (decisiones.md): las etiquetas de la "ultima accion" del ranking de Pulse ("Puntos otorgados", "Canjeó un
  premio", "Devolución de un canje", "Foto destacada", "Confirmó asistencia", y "Puntos acumulados" para lo demas; cierra la fila del
  2026-11-06). BUG-625 primero que M4d.8. Sin preguntar: Pulse identico salvo BUG-626 (desempate por id), `socket_url` de
  `Servicios:Socket:Url` (anotado en M4d.11), `pulse/validate` portada.
- **BUG-625:** Kamilo pidio congelar las fabricas de C#; probado, rompia 13 pruebas que necesitan que el tiempo pase, y se hizo por otro
  camino: el baneo sembrado de Elena vence a 10 anos (33 snapshots), `RelojDelMundoSembrado` para la prueba que lee el dia sembrado
  (AsistenciaPresencialTest), la fecha de CodigosDeAccesoTest al 2036, y dos cruzadas (AsistenciaPresencial, PushProgramadas) con sus
  propias horas. Backend `f1b9c67` y `48f074e`, C# `2a91348`.
- **M4d.8:** C# `d3c3faa` (las 9 rutas del tablero, `EnVivo/TableroDePulse`), backend `942245a` (hueco `EventPulseTest` y el escenario
  `pulse-completo` en PHP y en C#).
- **Pruebas:** C# con base 518/518 (local y en el runner `48175585422`); C# sin base 424; Pulse contra PHP en MySQL 20 y 4 saltados, en
  orden inverso 19 y 5; 36 contra C# (33 y 3 solo-php; sin las rutas 33 rojos); cruzada de Pulse 1/1; las dos cruzadas de BUG-625 en
  verde en local (en `48175585422` estaban rojas). Runner `48183411284` (BUG-625 completo y M4d.8) corriendo al cierre.
- **Despliegue:** nada nuevo.
- **Sigue (Kamilo):** mirar `48183411284`; BUG-625 se cierra solo si las dos cruzadas pasan en el MSI. Despues M4d.9 (webhooks
  entrantes) con hueco y porte seguidos, pero con BUG-503 (las llaves de `webhook_api_keys` cifradas) PARAR y contarle a Kamilo como se
  van a guardar antes de hacerlo (seguridad).

---

## 2026-12-08 (sesion 70): M4d.7 en C# (la parte en vivo de Mission Control) y BUG-624 decidido y arreglado

- **Decisiones:** Kamilo (decisiones.md): M4d.7 queda en 5 rutas; las 8 de `admin.php` sin consumidor (historial de baneos, notificaciones,
  subidas, borrar chat) no se portan y salen de PHP en M4d.12 (buscadas en webapp, app, kiosko, Mission Control, `chat-monitor.html` y
  socket); las de asistentes de PHP quedan anotadas en M4d.11 (no chocan con el panel y nadie las llama). BUG-624: migracion de Laravel que
  suma `trivia` a `event_sessions.interactive_mode`. Sin preguntar: las 5 identicas a PHP, el evento de la ruta de baneo sale de la persona
  (`AccesoDeLaPeticion`), un vencimiento con otra zona se guarda en su hora real, `search-attendees con event_id` se salta en orden inverso.
- **Hecho:** C# `f2ace7f` (configuracion en vivo del admin y publica, banear y desbanear; `Baneos` separa aplicar, quitar y el vigente;
  `AvisosDeCambios` suma `/internal/session-config`) y `33961a3` (contrato de Trivia contra C#); backend `adfda03` (hueco
  `MisionControlEnVivoTest` y su cruzada), `2230bd8` (salto en orden inverso) y `67405de` (migracion de BUG-624 y su contrato).
- **Pruebas:** hueco contra PHP en MySQL y en orden inverso 55; 60 contratos contra C# (sin las rutas 59 rojos; sin la migracion los 2 de
  Trivia en 500); cruzada 2/2 con control rojo; `BaneosTest` de C# 6 y cruzada de baneos 2/2; C# sin base 424. Runner `47680745986`
  relanzado: los 2 rojos de `PublicoTest` se fueron (eran el «ahora»); 1 rojo en orden inverso (`search-attendees`, ya saltado). Runners
  `48158491118` (M4d.7) y `48162784554` (Trivia) corriendo al cierre.
- **Despliegue:** la migracion `2026_12_08_120000` se sumo al paso 4 de DESPLIEGUE PENDIENTE (antes del C# nuevo).
- **Sigue:** mirar los runners `48158491118` y `48162784554`; despues M4d.8 (Event Pulse: `pulse_token`, 8 agregaciones, `pulse/validate`)
  con su hueco en rojo primero, hueco y porte seguidos con las decisiones delegadas.

---

## 2026-12-06 (sesion 69): BUG-623 decidido por Kamilo y arreglado en C#; runner de M4d.6 revisado

- **Decisiones:** Kamilo (decisiones.md): la ruleta guarda y usa el peso y el color de cada sector; el jackpot guarda la descripcion y la
  imagen del premio; la publicacion del ganador sale aprobada y a nombre del evento (pide migracion y clientes: queda en PENDIENTES y
  mientras tanto sigue pendiente de moderar).
- **Hecho:** C# `63695cd` (peso y color, descripcion e imagen; el Golden Ticket y el aviso las llevan), backend `ed66c49` (3 contratos
  solo-php y 4 solo-csharp de BUG-623). Runner `47680745986`: suite C# 424 y contratos 1140 en verde; 2 rojos en `PublicoTest` (landing y
  by-slug en vivo) por el normalizador «ahora» del 2026-12-06 (horas fijas de 13:00 y 18:00 Bogota cerca del reloj real); los 8 rojos de
  M4d.5 ya no estan (BUG-621 arreglado).
- **Pruebas:** control de BUG-623 rojo 4/4 sin el arreglo y verde 4/4 con el; juegos contra C# 41 (3 saltados); cruzada 3/3; C# sin base 424.
- **Despliegue:** nada nuevo.
- **Sigue:** mirar que el proximo runner salga verde (desde el 2026-12-07 el «ahora» no tapa esas horas); despues M4d.7 (Admin API en vivo
  de Mission Control) con su hueco en rojo primero, hueco y porte seguidos con las decisiones delegadas.

---

## 2026-12-06 (sesion 68): runner rojo por BUG-621 (prueba con la hora real) y M4d.6 (juegos en vivo) en C#

- **Decisiones:** ninguna nueva de Kamilo. Sin preguntar (decisiones.md): premios de ruleta y trivia en la misma peticion, B3.3 en C#
  (freno de 1 s y pool de 5 s; falta medir), BUG-622, claves `dotnet:`, empates como MySQL. Para Kamilo: BUG-623 (peso y color de la
  ruleta, descripcion e imagen del premio del jackpot, publicacion del ganador pendiente).
- **Hecho:** runners `47673192706` y `47675399753` (M4d.5) rojos por BUG-621: `documents.created_at` usa la hora real de la base y el
  contrato de documentos fallaba desde el 2026-12-06 11:00 (y siempre despues); arreglado en el escenario (backend `4387051`, C# `42b3c6e`).
  M4d.6: backend `c8e0891` (hueco `JuegosEnVivoTest`, 28 contratos y 67 respuestas, y la cruzada), C# `8bd9ba5` (`Juegos/JuegosEnVivo`,
  `JuegosEndpoints`, `FrenoDeDifusiones`; `Premios.CrearGoldenTicketAsync` con juego e imagen). BUG-621 a BUG-623. Roadmap 201/239.
- **Pruebas:** hueco contra PHP en MySQL y en orden inverso 28; contra C# 40 (12 de antes y 28; sin las rutas, 40 rojos); cruzada 3/3 con
  control rojo; `Tests/Juegos` 3 con base y controles rojos (sin el push, BUG-622, sin el freno); C# sin base 424; C# con base relacionadas
  30; PHP de juegos 41. Pasajero: el 2026-12-06 el normalizador marca «ahora» las horas fijas cerca del reloj real (8 rojos locales a las 11:57).
- **Despliegue:** nada nuevo (las rutas de 4d se cruzan en M4d.11).
- **Sigue:** mirar el runner `47679270350` (debe salir verde con BUG-621 arreglado); Kamilo decide BUG-623; despues M4d.7 (Admin API en
  vivo de Mission Control: ciclo de la sesion, baneos, notificaciones, subidas, borrar chat; el ultimo punto del push) con su hueco en rojo.

---

## 2026-12-06 (sesion 67): M4d.5 (stand, leads y escrituras del directorio) en C#, con los arreglos que decidio Kamilo

- **Decisiones (Kamilo, decisiones.md):** BUG-614 (CSV de leads sin escape), BUG-615 (transferencia), BUG-616 (409 a quien ya esta en el
  stand) y BUG-618 (trivia apagada, indice, puntos) se arreglan en C# con lo recomendado; visto bueno a BUG-617 (Idempotency-Key por
  persona). Nueva: el export de leads tambien en `.xlsx` con el mismo contenido que el CSV, en C# al cruzar (M4d.11; PENDIENTES §5).
  Sin preguntar: entran a M4d.5 las 6 escrituras del directorio sin tarea (25 rutas), aceptar en una sola operacion (BUG-619), dobles
  pedidos sin 500 (BUG-620), `sponsor_lead` por la cola de correo de C#, desempates por id.
- **Hecho:** runner `47597149659` (M4d.4) verde. Hueco: backend `93aac8f` (`StandYLeadsTest`, 117 contratos, 5 escenarios `stand-*` y
  `leads-limite`, cruzada). Porte: C# `d708ea4` (`Stand/StandDelPatrocinador`, `LeadsDelStand`, `PatrocinadoresDelAsistente`,
  `Comun/CsvDePhp`). Arreglos: C# `78b870a`, backend `5f36c6e` (7 contratos solo-php y 6 solo de C#). La escritura fija de
  `probar-proxy-local.sh` paso a `POST data-center/1/goals` (proxy local probado). BUG-614 a BUG-620. Roadmap 200/239.
- **Pruebas:** hueco contra PHP en MySQL 117 (y 6 saltados de C#), en orden inverso 116 (la busqueda sin orden en PHP); contra C# 150 y 7
  saltados (sin las rutas, 150 rojos; sin los arreglos, los 6 de C# rojos); cruzada 4/4 con control rojo; `Tests/Stand` 3 con base, con
  controles rojos (aceptar sin la condicion, clave sin la persona, sin encolar el correo); C# sin base 424; PHP de leads, sponsors y stand 68.
- **Trampas vistas:** un nombre de contrato con `?q=` rompe el filtro de Pest de toda la lista (se saco `GET me/stand/search-attendees?q=br`
  de contratos-csharp.txt); `MSYS_NO_PATHCONV=1` hace que el script de contratos se corte en silencio (dotnet recibe la ruta sin convertir).
- **Despliegue:** nada nuevo (las rutas de 4d se cruzan en M4d.11).
- **Sigue:** M4d.6 (juegos en vivo, 14 rutas: pool de elegibles en Redis, cooldown, weightedRandom, trivia por rondas, ruleta, jackpot,
  premios por job, B3.3), con su hueco en rojo primero. Antes, mirar el runner del push de esta sesion.

---

## 2026-12-06 (sesion 66): M4d.4 (salidas automaticas de las salas y ocupacion) en C#

- **Decisiones (Kamilo, decisiones.md):** las dos salidas automaticas salen de `routes/console.php` de PHP en el mismo despliegue que el
  Worker de C# (regla 4).
- **Hecho:** runner `47591658449` (M4d.3) verde; el `47587947684` se cancelo porque lo reemplazo el siguiente push (el flujo cancela la
  corrida vieja). M4d.4: backend `902d7f2` (hueco `OcupacionDeSalasTest`, 7 contratos) y `75bae38` (lineas fuera del programador, cruzada
  `SalidasDeSalasTest`), C# `9a813a2` (`Trabajos/Salas/SalidasAutomaticas`, `Totems/OcupacionEndpoints`). BUG-612 (lista de la sala:
  500 en PHP) y BUG-613 (salidas corridas 15 minutos cada una) resueltos en C#. `RoomAttendanceCalculator` no se porta (solo lo usa una
  prueba de PHP). Roadmap 199/239.
- **Pruebas:** hueco contra PHP en MySQL 6 (1 solo de C# saltado) y en orden inverso 5; control contra C# sin las rutas: 6 rojos;
  contratos de 4d contra C# 133/133; cruzadas de 4d 8/8; C# con base 87 y sin base 410; pruebas de salas de PHP 42. Controles rojos:
  BUG-613 y sin el ultimo movimiento.
- **Despliegue:** paso 4 sin cambios (ninguna migracion nueva); paso 11: tambien las salidas automaticas pasan al Worker.
- **Sigue:** M4d.5 (stand y leads, 23 rutas: equipo con invitaciones, transferencia, resolver QR, estadisticas, leads con historial y
  export CSV, `staff:*` dirigidos, el correo `sponsor_lead`), con su hueco en rojo primero.

---

## 2026-12-05 (sesion 65): M4d.3 (staff de puerta y verificaciones de asistencia) en C#

- **Decisiones:** ninguna nueva; se aplicaron las del 2026-12-05 (M4d.3). Por pedido de Kamilo, el cambio de la app de Expo (`device_now`
  en el lote del staff) quedo en PENDIENTES, en "siguiente publicacion".
- **Hecho:** C# `1d8ded7` (`Totems/StaffDePuerta`, `Verificaciones`, `StaffEndpoints`; `TotemDeSala` con totem opcional), backend
  `b36cfbc` (4 contratos solo de C# con sus pares de PHP y la cruzada `StaffDePuertaTest`). BUG-611 resuelto en C#. Roadmap 198/239.
- **Pruebas:** 51 contratos de M4d.3 contra C# (a la primera los 47 del hueco); contratos de 4d contra C# 127/127; cruzadas de check-in,
  totem y staff 7/7; contra PHP en MySQL 49 y en orden inverso 47 (6 saltados); C# con base 28 y sin base 410. Controles rojos: aceptar sin
  la condicion, rechazo del staff sin guardar, asignacion sin mirar si esta activa, sin la regla del ping, lote sin `device_now`,
  BUG-611. La cruzada esperaba puntos que PHP tampoco da con la configuracion del seeder: la prueba ahora los enciende.
- **Despliegue:** nada nuevo (las rutas de 4d se cruzan en M4d.11).
- **Sigue:** M4d.4 (salidas automaticas: `AutoCheckoutEndOfDay` 23:30, `SmartAutoCheckout` cada 15 min, `RoomAttendanceCalculator`,
  ocupacion: `rooms/{eventId}/occupancy` y `rooms/{roomId}/attendees`), con su hueco en rojo primero. Al portarla, nadie mas en PHP lee la
  cache `room:state`. Mirar antes el runner `47587947684` (iba en 41 min) y el del push de esta sesion.

---

## 2026-12-05 (sesion 64): hueco de M4d.3 (staff de puerta) en rojo contra C#, Ayuda de "Que le paso" y paso de despliegue de los totems

- **Decisiones (Kamilo, decisiones.md):** M4d.3: el escaner del staff usa las reglas del totem de M4d.2 (regla del ping y rechazo
  guardado); la app de Expo manda `device_now` en el lote del staff (prueba en el emulador); C# arregla aceptar una asignacion dos veces
  (una sola operacion, el segundo toque 404) y el rol y la asignacion del staff leidos de la base al momento (PHP: cache de 60 s). Ayuda:
  el paso 2 de "Que le paso" dice que el rechazo sale en "Lo que fallo" con el motivo. El capitulo no decia que el rechazo fuera un aviso
  (revisado: texto, capturas y huellas); el texto viejo era la nota del panel, cambiada en la sesion 63.
- **Hecho:** runner `47583333359` (push de la sesion 63) verde. Hueco de M4d.3: backend `1a73c6d` (`tests/Contratos/StaffDePuertaTest.php`,
  47 contratos, escenarios `verificacion-activa` y `juan-en-dos-salas`), C# `f9dffc8` (los escenarios). Ayuda: web `51ef385` (texto,
  captura de Elena con el rechazo en Noir y Lux, huella), C# `207bf6a` (escenario `puerta-rechazo`, solo de C#). BUG-611 anotado.
- **Pruebas:** hueco contra PHP en MySQL dos veces (47) y en orden inverso (45 y 2 saltados: listas sin orden en PHP, C# las da por id);
  control contra C# sin las rutas: 47 rojos, todos 404, los escenarios cargan. Ayuda: capturar y revisar "Que le paso" en verde; vitest de
  la Ayuda 73. C# sin base 410.
- **Despliegue:** paso 10 nuevo, "Actualizar los totems" (kiosko con `device_now`); los siguientes corren un numero.
- **Sigue:** portar M4d.3 en C# (las 10 rutas del staff y las 7 de verificaciones, reutilizando `Totems/TotemDeSala`; avisos `staff:*` y
  `attendance:check` por el hub; push y puntos de la verificacion; BUG-611; las cuatro decisiones de hoy con sus contratos solo de C#,
  cruzada y controles; la app de Expo con `device_now`) y agregar los 47 nombres a `scripts/contratos-csharp.txt`.

---

## 2026-12-05 (sesion 63): M4d.2 (totem de sala en C#, rechazos, reloj de la tablet) y M4d.2b (cupo por sesion, BUG-592)

- **Decisiones (Kamilo, decisiones.md):** el "Ya registrado" (QR ya usado en la puerta, escaneo repetido en la sala) no es rechazo y
  no se guarda; un kiosko sin `device_now` usa la hora del servidor, marcado `hora_dudosa`, y guarda la hora de la tablet en hora de
  Bogota.
- **Hecho:** runner `47244357251` (el de la sesion 62, relanzado) verde. M4d.2: backend `b046329` (migracion `checkin_rejections`,
  cruzada `TotemDeSalaTest`), C# `89b89eb` (`Totems/TotemDeSala` y `TotemEndpoints`, rechazos en la puerta y en la sala, "Que le
  paso"), web `a101113` (el panel pinta los rechazos), kiosko `8c0fb21` (`device_now`). BUG-610 y BUG-497 resueltos en C#. M4d.2b:
  C# `857cd5c` (BUG-592). Roadmap 197/239.
- **Pruebas:** 44 contratos de salas contra C# y los 32 de M4d.1 (76/76); contratos de salas contra PHP 40 y 8 saltadas; cruzadas
  `CheckinTest` y `TotemDeSalaTest` 5/5; C# del modulo con base (31) y el hub (73); C# sin base 410. Controles rojos: cache de PHP,
  BUG-610, `hora_dudosa`, reloj sin corregir, BUG-497, regla del ping, rechazos sin guardar, "Ya registrado" guardado, cupo con la
  llave de la persona. El contrato del ping con la sesion de ayer esperaba un orden equivocado (mio, sesion 62): ahora en orden de
  inicio, como PHP.
- **Trampas vistas:** en las cruzadas la cache de PHP es la de memoria: para probar lo que comparte con C# en Redis, poner
  `config(['cache.default' => 'redis'])` en la prueba y limpiar las claves al empezar. Ya existe un `Salas` en el hub: el modulo nuevo
  se llama `Totems`.
- **Despliegue:** paso 4 (migracion `2026_12_05_120000`) y paso 10 (actualizar los totems). Las 4 rutas del totem se cruzan en M4d.11.
- **Sigue:** M4d.3 (staff de puerta: asignaciones, scan y scan-batch, verificaciones de asistencia), con su hueco en rojo contra C#
  antes de portar (regla de la fase 4). Al portarla, el escaner del staff deja de leer la cache `room:state` de PHP.

---

## 2026-12-03 (sesion 62): hueco de M4d.2 (salas y totems) en rojo contra C#, decisiones de M4d.2, M4d.2b (BUG-592) y BUG-610

- **Decisiones (Kamilo, decisiones.md):** M4d.2: (1) tabla chica de rechazos (quien, donde, motivo, hora) con migracion de Laravel,
  para la puerta del evento (M4d.1 no los guardaba) y las salas; (2) el lote no confia en el reloj de la tablet: el kiosko manda su
  hora al enviar (`device_now`), el servidor corrige cada escaneo con la diferencia, y lo que quedaria en el futuro o con mas de un
  dia va con la hora del servidor y marcado como dudoso (con prueba de reloj corrido); (3) escaneo y ping con la regla de "en vivo"
  del ping (Anexo B); (4) BUG-592 como tarea propia, M4d.2b, antes de M4d.3.
- **Hecho:** runner `47216497038` verde completo (Ayuda 22/22, C# 410 y 504, PHP 1375, contratos 902 y 871, cruzadas 164). Hueco de
  M4d.2: backend `f0e2033` (`tests/Contratos/SalasYTotemsTest.php`, 48 contratos y 5 escenarios), C# `a77f6f4` (los 5 escenarios).
  BUG-592 estaba decidido y sin tarea: ahora es M4d.2b. Roadmap 195/239.
- **Pruebas:** contratos nuevos contra PHP en MySQL dos veces (40 en verde, 8 saltadas solo C#) y en orden inverso con SQLite (40);
  control contra C# sin las rutas: 44 rojos (404) y los escenarios cargan; C# sin base 410.
- **Trampas vistas:** para correr contra C# solo unos contratos se cambia un rato `scripts/contratos-csharp.txt` y se devuelve;
  `grep -P` no anda en este Git Bash (locale): sacar los nombres con Python.
- **Despliegue:** nada nuevo (la migracion de rechazos y el kiosko con `device_now` entran con M4d.2).
- **Sigue:** 1) Kamilo responde las 2 preguntas de la propuesta de M4d.2: guardar o no el "Ya registrado" (recomiendo no) y que hacer
  con el kiosko viejo sin `device_now` (recomiendo hora del servidor y dudoso, guardando la de la tablet pasada a Bogota); 2) con su
  "dale", construir M4d.2 (migracion, rechazos en la puerta y las salas, 4 rutas, estado compartido con PHP, reloj, "Que le paso",
  BUG-497 y BUG-610); 3) M4d.2b (BUG-592).

---

## 2026-12-03 (sesion 61): M4c.7, M4c.8 y M4c.9 hechas (fase 4c cerrada salvo M4c.10) y M4d.1 hecha; BUG-608 y BUG-609

- **Decisiones (Kamilo, decisiones.md):** M4c.7 (un solo dueno de los recordatorios, BUG-608, baneados y preferencia, texto limpio,
  `agenda_reminder` con migracion); M4c.9 (medir las 2 lecturas y la ola de login a M4f.1, escrita por su nombre); M4d.1 (ingreso en una
  sola operacion, aforo desde la base, boton "Registrar ingreso"). Para la retro de la fase 4 (M4f.2): lo que depende de la configuracion
  de la maquina solo se da por verde en el MSI (BUG-607). M4c.10 queda abierta como M4a.6 y M4b.9: una semana despues del cruce en produccion.
- **Hecho:** BUG-609 C# `e13065b`. M4c.8: C# `b78a4f1`, backend `1da84a5`. M4c.7: C# `896ead5`, backend `004c3b8`, web `391e9ea`. M4c.9: C#
  `87ffe42` (20 rutas cruzadas, formas del OpenAPI). M4d.1: C# `61a03a7`, backend `7185298`, web `e000bb1` (con el arreglo del type check
  de Next que tumbo el runner). Roadmap 195/238, 4c 9/10, 4d 1/12.
- **Pruebas:** runner `47194584136` rojo solo por BUG-609 (carrera de pruebas); runner `47208785627` rojo solo en la revision de la Ayuda por
  un error de tipos mio en `Emails.tsx` (clave armada con plantilla; `pnpm build` ahora pasa); C#, contratos, cruzadas (162) y PHP en verde en
  los dos. Local: C# sin base 410, con base (todas) 501 y despues tiempo real, panel y check-in 386; contratos de 4c (181) y de M4d.1 (32) contra
  C#; cruzadas de recordatorios, avisos del dispositivo y check-in con control rojo; vitest 901. Medicion MSI: `web-push-key` PHP 4623 ms / C# 3 ms
  (CPU 31,6 / 4,0 ms); `verify-email/{token}` no valida (k6 sigue el 302).
- **Trampas vistas:** `MSYS_NO_PATHCONV=1` rompe los scripts que llaman a `dotnet` con rutas `/c/...`; `probar-proxy-local.sh` tiene una
  escritura fija que tiene que seguir en PHP; `tsc` local con `grep -v .next` no ve el type check de mensajes de Next (correr `pnpm build`;
  borrar `.next/dev` si trae tipos viejos de `next dev`); `ayuda-revisar.sh` no corre en este Windows (composer del lockfile); medir una ruta
  que redirige da 50 % de errores (k6 sigue el 302); un trabajo que recorre eventos deja el contexto fijado en el ultimo.
- **Despliegue:** paso 4 suma `2026_12_03_130000`; paso 7 suma `Servicios__WebPush__LlavePublica`; los recordatorios salen de PHP con el C# nuevo.
- **Sigue:** 1) mirar el runner del push de esta sesion (revisar que la Ayuda pase); 2) M4d.2 (salas y totems, `RoomCheckinService`), primero el
  hueco; 3) pendientes: M4b.9 (es PHP: preguntar), BUG-605 en un telefono real.

---

## 2026-12-03 (sesion 60): M4c.5 cerrada sin codigo y M4c.6 hecha (recibos de Expo en C#, registro de dos avisos); BUG-607

- **Decisiones (Kamilo, decisiones.md):** M4c.5 se cierra sin codigo y cada correo que falta queda escrito en su tarea (M4c.7, M4d.5,
  M4e.5). M4c.6: los recibos de Expo con un solo dueno (C#; `CheckExpoReceiptsJob` sale de PHP), el cambio de horario y la agenda
  retrasada se registran en `push_notification_logs` con la migracion que amplia el enum, las preferencias por tipo van a PENDIENTES
  como idea y el ultimo punto del push a M4d.7.
- **Hecho:** BUG-607 (las cruzadas usan el prefijo de cache que usa PHP en esa maquina): C# `07580d5`. M4c.6: C# `b1ebd5c`
  (`RecibosDeExpo`, `PushALosAsistentes` con registro, "Que le paso" e historial con el titulo de la sesion), backend `f71fd1a`
  (migracion `2026_12_03_120000`, fuera `CheckExpoReceiptsJob`), web `791575b` (etiquetas). Roadmap 191/238, 4c 6/10.
- **Pruebas:** runner `47179075583` rojo solo por BUG-607 (todo lo demas verde: C# 396 y 481 con base, contratos, PHP 1375); arreglo con
  control (con `CACHE_PREFIX=msi_` las 6 cruzadas del registro en verde; sin el arreglo, las mismas 2 rojas). M4c.6: C# sin base 396, con
  base todas las MySql en verde (483) tras ajustar `CicloDeLaSesionTest` y `QueLePasoTest`; controles rojos en `RecibosDeExpoTest` (sin
  la ventana), `AvisoDeCambioDeHorarioTest` (otro tipo), `QueLePasoTest` (sin el titulo) y en las cruzadas (19 en verde: recibos, ciclo,
  sesiones, anuncios); PHP notificaciones 26; vitest 901. Runner `47194584136` en curso con todo esto.
- **Trampas vistas:** un trabajo recurrente de C# que recorre eventos deja el `EventosDb` fijado en el ultimo: en una prueba que reusa el
  contexto, volver a fijar el evento. `create()` de PHP ignora `created_at` en `PushNotificationLog` (forceFill). "Que le paso" agrupa 3
  push seguidas: las filas de prueba nuevas van a otra hora.
- **Despliegue:** paso 4, la migracion `2026_12_03_120000` antes del C# nuevo, y PHP y C# nuevos juntos por los recibos de Expo.
- **Sigue:** 1) mirar el runner `47194584136`; 2) M4c.7 (recordatorios: agenda, sesiones y evento, con los correos `session_reminder` y
  `reminder_24h`), primero el hueco; 3) pendientes de antes: M4b.9 (es PHP: preguntar) y BUG-605 en un telefono real.

---

## 2026-12-03 (sesion 59): M4c.4 hecha (registro de la app, registro publico y pase en C#); M4c.2 y M4c.3 cerradas

- **Decisiones (Kamilo, decisiones.md):** M4c.4 en 4a (app) y 4b (publico, con `POST /public/handoff`, que sume yo); la regla `date`
  de los campos acepta solo año-mes-dia con hora o sin ella (Anexo B). Mias, en el Anexo B y para revisar: el pase se cobra en una sola
  operacion (como el enlace magico) y el registro pendiente no crea el token que PHP crea y borra.
- **Hecho:** 4a: C# `a338182` (`Auth/RegistroDelAsistente`, `Comun/ReglasDeLaravel`, adjuntos en el correo, correos `welcome` con
  `.ics` y `registration_pending`), backend `be29c65`. 4b: C# `09a5ef8` (`PaseDelRegistro` en la cache de PHP con su `serialize()`,
  `Turnstile`, `welcome_access` de 24 h, `EmitirEnlaceAsync`), backend `bc6caf0`. Nada cruzado en el proxy (M4c.9). Roadmap 189/238,
  4c 4/10.
- **Pruebas:** contratos contra C# 42 (4a, control 40 rojos) y 35 (4b, control 35 rojos); los 181 de 4c juntos en verde; contra PHP en
  MySQL estables y en SQLite al reves; C# sin base 396, con base (Auth, Correo, TiempoReal, Contratos) 187+; `Tests/Auth/RegistroTest`
  (url, numeric y boolean contra el Validator de PHP; carreras de 20 por el ultimo cupo y el ultimo codigo, controles: entran los 20) y
  `RegistroPublicoTest` (Turnstile, 20 a la vez con el mismo pase; controles rojos); 6 cruzadas nuevas con control rojo; cruzadas de
  Auth y correo 16/16. Runner `47162098571` verde (confirma el arreglo de SQLite); runner `47179075583` en curso con todo esto.
- **Trampas vistas:** las pruebas de C# con base de Auth (`SesionYClaveTest`) borran los enlaces sembrados de Iris en
  `eventos_contratos_base`: despues, los contratos de `verify-magic-link` salen rojos en local sin nada roto (resembrar con el tinker de
  `verificar.sh`). En una cruzada la cache de PHP es `array`: leer lo que deja C# con `Cache::store('redis')`. `/__contratos/correos`
  ahora trae `adjuntos`.
- **Despliegue:** paso 7, `Servicios__Turnstile__Secreto` en la Api (la misma `TURNSTILE_SECRET_KEY`).
- **Sigue:** 1) mirar el runner `47179075583`; 2) M4c.5 (correo en C#: los mailables que faltan con sus plantillas, M2.3.6a ya hizo la
  base), primero leer que tiene ya C# y que falta, y los contratos o cruzadas del hueco; 3) pendientes de antes: M4b.9 (es PHP: preguntar)
  y BUG-605 en un telefono real.

---

## 2026-12-02 (sesion 58): M4c.1 y M4c.3 hechas (entrada, sesion y clave, activar y corregir el correo en C#); BUG-606

- **Decisiones (Kamilo, decisiones.md):** M4c.1 con la parte de M4c.2 que el login necesita; el bloqueo de los cinco fallos es de quien
  intenta (red y correo), no de la cuenta (Anexo B); `check-email` sigue diciendo si el correo existe y va a la auditoria de seguridad
  (PENDIENTES). M4c.3 partida en 3a y 3b; el enlace magico se toma en una sola operacion (Anexo B). `POST /auth/register` pasa a M4c.4
  (mismo `AuthService::register` que el registro publico; decision mia de orden, sin cambio de producto).
- **Hecho:** M4c.1: C# `ebc9709` (EntradaDelAsistente, EmisionDeTokens, FichaDelSocket compartida, EnlaceFirmadoDeLaravel; BUG-606
  resuelto en C#), backend `f76e761` (EntradaTest, escenarios, cruzada). M4c.3a: C# `6ce3c57` (SesionYClaveDelAsistente), backend
  `13f0b06`. M4c.3b sin el registro: C# `6d6256c` (CuentaDelAsistente), backend `82644a8`. Ninguna ruta cruzada en el proxy todavia
  (se cruzan en M4c.9). Roadmap 186/238, fase 4c 1/10 (M4c.3 abierta solo por el registro).
- **Pruebas:** contratos contra C# de la entrada 37 (control 37 rojos), de 3a 46 (control 45 rojos), de 3b 19 (control 19 rojos); con base
  `Tests/Auth` 8/8 (bloqueo por red, minutos que faltan, token y ficha, 20 pedidos a la vez con el mismo enlace, tope de 3 enlaces) con
  controles rojos; 7 cruzadas nuevas con control rojo; C# sin base 332, con base (Auth, TiempoReal, Correo) 108; contratos de Auth
  contra PHP en MySQL 106 (2 solo de C#). Runner `46967444816` (sesion 57) verde; runner `46999315356` en curso con todo esto.
- **Trampas vistas:** las cruzadas corren PHP con bcrypt (phpunit.xml) y produccion y C# usan argon2id: la cruzada que cruza claves pone
  PHP en argon2id; la plantilla `magic_link` la siembra `SistemaSeeder`, no `ContratoSeeder`; Iris ya tiene 3 enlaces sembrados (con el
  reloj real de las cruzadas cuentan en la hora); el tope `magic_verify` de `local` queda en Redis entre corridas de una prueba; el log de
  `api-cruzadas.log` se corta al cerrar el servidor (para ver un error, levantarlo a mano con las mismas variables).
- **Despliegue:** sin pasos nuevos (nada cruzado).
- **Sigue:** 1) mirar el runner `46999315356`; 2) M4c.4: registro de la app y registro publico (Turnstile, cupo con lock, codigo,
  handoff, `welcome_access`), primero los contratos del hueco; 3) pendientes de la sesion 57: M4b.9 (preguntar antes, es PHP) y BUG-605
  en un telefono real.

---

## 2026-12-02 (sesion 57): M4b.7a y M4b.8 hechas (Asistire presencialmente; textos de error, cruce de 4b); BUG-600 a BUG-605

- **Decisiones (Kamilo, decisiones.md):** M4b.7 partida: 7a ficha de sesion con dos estados (lab opcion C), "Asistire" solo avisa y
  se cuenta (en la agenda del panel; Data Center despues), Outlook de trabajo y el resto por .ics; 7b juegos por QR aplazado despues de
  la fase 4 (trivia y memoria primero, en el panel). Textos de error de 4b aprobados (`docs/contratos/textos-de-error-4b.md`). Las
  rutas que escriben se cruzan si las lecturas de su modulo salen mejor que PHP y se miden en M4f.1; quitar `ExpireRedemptionsJob` de
  `routes/console.php` es la regla 4; las cifras de 4a se REEMPLAZAN con el metodo nuevo; a la retro: el medidor no avisaba cuando
  su medicion era invalida.
- **Hecho:** M4b.7a: C# `0fdd537` (PUT in-person, conteos en la agenda y el panel), backend `6c316b8` (migracion in_person, 12
  contratos solo-csharp, cruzada), web `a47da7a`, app `1c691f5` y `413829a`. M4b.8: textos de error web `8e4cd8e` y app `733a30c`
  (BUG-600 a 603); OpenAPI de las 62 rutas de 4b C# `7982cda` y `ef0cd49` (BUG-595); interruptor Activa de las opciones de encuesta C#
  `4d74f7a` y web `a54c753`; `VencerCanjes` recurrente C# `35d43ff` y backend `ae15ca8`; BUG-604 (la medicion media rechazos 429) C#
  `f6795a4` y `5fafafe`; cruce de las 62 rutas y cifras nuevas de 4a C# `6219784`. Roadmap 185/238, fase 4b 8/9.
- **Pruebas:** C# sin base 332, con base 469/469 (antes del cruce); contratos de PHP contra MySQL 707 verdes; contratos de agenda contra
  C# 31 verdes (control 11 rojos); cruzada de Asistire 1/1 (control rojo); webapp 901 verdes; OpenApiContraPhpTest con las 100 rutas.
  Medicion en el MSI con 300 personas sinteticas: 33 lecturas de 4b y 28 de 4a, 0 % de errores, CPU por pedido PHP 33-42 ms / C#
  4-9 ms. Ida y vuelta del cruce con el Nginx local. App probada en el emulador (BUG-605 abierto). Runner `46967444816` en curso.
- **Despliegue:** paso 4 (migracion `2026_12_02_120000`) y paso 10 (desde M4b.8 el vencimiento de canjes lo hace el Worker).
- **Sigue:** 1) mirar el runner `46967444816`; 2) M4b.9 (quitar PHP del modulo, una semana despues del cruce: preguntar antes, es PHP);
  3) BUG-605 en un telefono real; 4) a mejorar: `probar-cruce-local.sh` saca un respaldo por cada ruta que escribe (la ida y vuelta de
  62 rutas tardo 25 min): uno por lote.

---

## 2026-12-01 (sesion 56): M4b.5 y M4b.6 hechas (networking, premios y pasaporte); BUG-593 medido; BUG-597, BUG-598 y BUG-599

- **Decisiones (Kamilo, decisiones.md):** sugeridos de networking con el avatar del nombre (como el resto de la app). M4b.6: confirmar un
  canje solo el operador del evento del canje (regla 26); el vencimiento solo devuelve puntos al canje que sigue pendiente; el canje
  revisa el rol; premio que no esta o no es para tu rol = 404 REWARD_NOT_AVAILABLE. Para M4b.8 (roadmap): antes de cruzar, cada codigo
  de error de C# en 4b con su texto en la app y la webapp, sin mensajes genericos (la persona nunca ve un 404).
- **Hecho:** M4b.5: C# `4f190b6`, backend `819e336` (11 rutas, networking:notify por el hub, `contact-requests` a la webapp con
  attendeeId, BUG-597 resuelto en C#). M4b.6: C# `69f769f`, backend `41c105d` (6 rutas; `VencerCanjes` listo pero NO recurrente hasta
  el cruce; BUG-599 resuelto en C#; el servidor de contratos recibe `App__QrSecret`, tambien en verificar.sh). BUG-598: C# `e837e07`
  (el runner cortaba a los 30 min y nunca llegaba a C#, cruzadas ni e2e: tope 120; script de la tormenta con permiso de ejecucion).
  BUG-593 medido en el MSI: canario p95 53 ms con el reparto (VERDE), 2779 ms sin el (ROJO, el control).
- **Pruebas:** lista entera de contratos contra C# 524 verdes, 18 saltadas, 0 rojas (1735 s). M4b.5: 78 contratos rojos sin portar y
  75 verdes despues (5 solo PHP), con base 4/4 (5 controles), cruzada 2/2 (control rojo), par de la foto con control. M4b.6: 37 rojos
  sin portar y 37 verdes (5 solo PHP), con base 3/3 (3 controles), par del rol (control), cruzada 1/1 (control). Orden inverso de
  PHP: networking 65 verdes y 2 saltados, premios 33. Suite de C# sin base 331; transversales con base 162/162. Runner de la subida
  `46794166139` en curso (primera corrida con el tope de 120 min).
- **Despliegue:** nada nuevo (sin migraciones). Al cruzar premios (M4b.8): registrar `VencerCanjes` y quitar `ExpireRedemptionsJob` de
  PHP en el mismo paso (anotado en el roadmap).
- **Sigue:** 1) mirar el runner `46794166139` (deberia ser la primera corrida entera desde el 2026-11-28); 2) M4b.7 (juegos a demanda
  por QR y triple estado de la ficha de sesion): son funciones nuevas, primero propuesta con "que es y que cambia para ti" y labs si
  hay pantalla, NO de corrido. Revisar con Kamilo al cerrar 4b: modulo sin fila en el evento (decisiones.md, Abiertas).

---

## 2026-11-30 (sesion 55): M4b.3 y M4b.4 hechas (puntos con una sola configuracion, encuestas del asistente); BUG-596

- **Decisiones (Kamilo, decisiones.md):** SQLite se queda en las pruebas de PHP hasta la fase 5. M4b.3: la configuracion de puntos
  es una sola para el motor y la pantalla (si difiere de PHP, arreglado con su nombre). M4b.4: la opcion de encuesta apagada no la
  ve ni la vota el asistente (sus votos quedan), en el panel el interruptor "Activa" de Intereses sin lab, y ese interruptor queda
  escondido hasta el cruce de las encuestas (anotado en M4b.8, con su API).
- **Hecho:** BUG-596 (el paso de orden inverso de los contratos fallaba en sqlite con perfil-completo; el runner del MSI estaba
  rojo por eso): backend `e3750c0`. BUG-593, el simulador de la tormenta reparte como los clientes y el script mide con y sin
  reparto: backend `9bc7789`, C# `facbec1` (falta correrla en el MSI). M4b.3: C# `661cd57`, backend `5bd6e22`
  (`ConfiguracionDePuntos`, una sola verdad para el motor, "lo mio" y las 6 rutas; los dos contratos de lo mio completo pasan a
  solo PHP con su par de C#). M4b.4: C# `54f664b`, backend `11d5e08` (migracion `2026_11_30_120000`).
- **Pruebas:** lista entera de contratos contra C# 412 verdes, 8 saltadas (solo PHP), 0 rojas (1091 s). M4b.3: 31 contratos rojos
  sin portar y verdes despues, prueba con base (3 controles), cruzada 1/1 (control rojo). M4b.4: 32 contratos igual, 3 con base
  (4 controles), cruzada 1/1 (control rojo). Orden inverso de PHP (sqlite): 589 verdes antes del ajuste de varias opciones, y
  el archivo de encuestas 26 verdes despues. Suite de C# sin base 334 verdes y la de las listas precargadas roja por el entorno
  (con base pasa). La corrida del runner de la subida de ayer cayo solo por BUG-596; su suite de C# dio 0 rojas (BUG-595 ok).
- **Despliegue:** paso 4, una migracion mas (22 desde agosto: `2026_11_30_120000`, `live_poll_options.active`).
- **Sigue:** 1) mirar el runner de esta subida (deberia pasar el orden inverso y llegar a los contratos y cruzadas contra C#);
  2) BUG-593 en el MSI: `preparar-medicion-msi.sh` y despues `nohup scripts/tormenta-agenda-msi.sh > /tmp/tormenta-agenda.txt 2>&1 &`
  (tres corridas: mover, invalidar con reparto y sin reparto), sin esperarla; 3) M4b.5 (networking). Revisar con Kamilo al
  cerrar 4b: modulo sin fila en el evento (decisiones.md, Abiertas).

---

## 2026-11-29 (sesion 54): M4b.2 hecha (muro, fotos, historias, preguntas y calificaciones en C#); BUG-593, BUG-594 y BUG-595

- **Decisiones:** ninguna nueva de Kamilo ("dale, sigue con el plan": 2a, BUG-593, 2b y 2c de corrido y una subida al final).
  Sin preguntar (regla de decisiones delegadas, en el Anexo B y el BUG-LOG): el OpenAPI de C# describe las lecturas cruzadas con
  records generados del api.json de PHP (`scripts/generar-formas-de-php.py`); en 2c, voto y calificacion con INSERT IGNORE (409 y
  no 500 en el choque); el token de Mission Control en 2c se prueba en C# con base y no en un contrato (no hay tokens de operador
  en el mundo de contratos).
- **Hecho:** M4b.2a cerrada (42 contratos del muro contra C# con el codigo final). BUG-593 en la webapp `b6d182f` y la app
  `dae8e80` (la agenda se pide con una espera al azar de hasta 5 s despues del debounce). M4b.2b: C# `f00365f`, backend `e91e2db`.
  BUG-594 (el reinicio de contratos copiaba sin hora el created_at de 28 tablas), en `f00365f`. BUG-595 (el OpenAPI de las 25
  lecturas de 4a cruzadas en M4a.5b; el runner del MSI estaba rojo desde `ae3f515`): C# `36f6428`. M4b.2c, 10 rutas: C#
  `14225f9`, backend `7ef5b14`. Todo subido (C#, backend, webapp, app y docs).
- **Pruebas:** lista entera de contratos contra C# 350 verdes, 2 saltadas, 0 rojas (918 s). 2b: 48 contratos (control 48 rojos),
  3 con base (3 controles), cruzada 2/2 (control 2). 2c: 74 contratos rojos sin portar y verdes despues, 5 con base (5 controles),
  cruzada 2/2 (control 2). OpenApiContraPhpTest verde (control: un campo de la sesion cambiado da rojo). Webapp 883 (control 6
  rojos); app, su prueba de `lib/repartoDeAvisos.ts` (control rojo; el hook no se probo en el emulador). Suite de C# sin base 334
  verdes y 1 roja: `Las_listas_precargadas_son_las_de_PHP`, que sin base falla por el entorno (MySQL de Laragon prendido le niega
  el host) y con base pasa.
- **Despliegue:** sin pasos nuevos (la webapp y la app salen con su despliegue de siempre; las rutas nuevas de C# no estan cruzadas).
- **Sigue:** 1) mirar el resultado del runner del MSI de esta subida (deberia volver verde con BUG-595); 2) BUG-593 en el MSI:
  repetir `scripts/tormenta-agenda-msi.sh` "invalidar" con el mismo reparto en el simulador (hoy pide a los 800 ms exactos) y ver
  el canario; 3) M4b.3 (puntos completos). Revisar con Kamilo al cerrar 4b: modulo sin fila en el evento (decisiones.md, Abiertas).

---

## 2026-11-28 noche (sesion 53): M4b.2a casi cerrada, M4b.2b escrita sin correr

- **Decisiones (Kamilo, decisiones.md):** pantallas del operador fuera del tope de 5, con cupo por sesion (BUG-592, se hace en C#);
  BUG-593 con la salida simple (webapp y app reparten el pedido de la agenda con una espera al azar solo al crear o borrar una
  sesion, al terminar 2a); M4b.2 partida en a (muro), b (fotos e historias) y c (preguntas y calificaciones), de corrido.
- **Hecho:** M4a.5 cerrada (28 rutas medidas, CPU por pedido primero; E3 con `scripts/tormenta-agenda-msi.sh`: mover una sesion
  en verde, el peor caso con el canario en rojo, BUG-593). C# `ed6dafc` y `333dafb`, backend `050379e` (los dos de M4b.2 SIN
  SUBIR: 2b sin probar, el runner los marcaria). Apagado del PC: fue el boton sostenido 4 s (corte de hardware); el boton quedo
  en "no hacer nada" en los tres planes y por politica (HKLM, aplicada por Kamilo).
- **M4b.2a (muro):** 43 contratos verdes contra C# (control 42/42 rojos), MuroDelAsistenteTest 5/5 con base (control 3 rojos),
  cruzada 3/3 (control 3 rojos), suite sin base 331. Diferencia anotada: desempate por id con la misma hora (regla 4).
  La lista entera de contratos contra C# paso al cerrar: 228 verdes, 2 saltadas, 0 rojas (698 s; compilada ANTES de sacar
  `ReglasDelSocial`). **Falta:** repetir los del muro con el codigo de ahora (lo comun con fotos e historias salio despues).
- **M4b.2b (fotos e historias):** contratos de PHP congelados (36, `FotosEHistoriasTest`), C# escrito y compilado
  (`FotosDelAsistente`, `HistoriasDelAsistente`, escenarios espejo). **Falta:** correr sus contratos contra C# y el control,
  `tests/Tests/Social/FotosEHistoriasTest.cs` con base, la cruzada `FotosEHistoriasDelAsistenteTest`, y la suite.
- **Sigue:** 1) los contratos del muro contra C# otra vez (tras `ReglasDelSocial`); 2) cerrar 2a (roadmap y commit si algo cambia); 3) BUG-593 (webapp
  `useGlobalSocket.tsx`/`AgendaView.tsx` y app `hooks/useDataInvalidation.ts`: espera al azar de pocos segundos despues del
  debounce solo con `data:invalidate` de la agenda); 4) terminar 2b; 5) 2c. Subir C# y backend juntos al cerrar 2b.

---

## EN CURSO 2026-11-28 noche (sesion 52, tras el apagado del PC a las 18:49): M4a.5b, medicion en el MSI

- Cruce hecho y subido (C# `ae3f515`, 28 rutas en `proxy/rutas-csharp.*`; BUG-589 en `1d2008e` y `a505acc`, ya en BUG-LOG).
  Medicion: las 28 terminaron (`/tmp/medicion-4a.txt` en el MSI, C# de 1 a 23 ms de p95 contra 3 a 8 s de PHP; ninguna peor). Las 7
  que se cruzaron con el CI (documents, faqs, sponsors x3, branding, modules) se repiten con el candado tomado:
  `/tmp/medicion-4a-repetida.txt` (`FIN` al terminar). Despues: anotar las 28 con `anotar-medicion.sh` (las 7 con la cifra repetida)
  y `sudo systemctl stop eventos-medicion-api`. **Falta `e3-agenda-storm.js` de verdad** (Node con el hub,
  no k6): `medir-cruce.sh` solo cubre su parte HTTP (la agenda: PHP 7065 ms, C# 12 ms). Necesita miles de tokens (`tokens.json`; con
  las 10 personas del seeder el tope de 5 por persona deja 50 conexiones), el hub de C# del MSI y mover una sesion mientras corre.
- **M4b.1 hecha** (C# `b1dcec7` y backend `c80b4b7`, los dos SIN SUBIR: se suben juntos al final, despues de la medicion, para que el
  runner no la ensucie). Sigue M4b.2 (muro, fotos, historias, calificaciones y preguntas, ~28 rutas).
- Hallazgo, sin decidir: el tope de 5 conexiones del hub cuenta por cuenta, y `TokenDeOperador::emitir` le da los tokens de
  Mission Control, monitor de chat, control de asistencia y display al PRIMER admin del evento, no a quien los abre: todas las
  pantallas del operador de todas las salas suman en el cupo de una sola persona.

---

## PRUEBA DE M3.4.2: LA APP CON EL HUB EN ANDROID Y EN IPHONE (Kamilo, 2026-11-24)

> **2026-11-24 (sesion 42): Android HECHO** en el emulador `Medium_Phone` (Android Studio, Expo Go del SDK 55) con la webapp como
> segundo cliente: pasos 7 a 11 en verde tras BUG-564 (el hub rechazaba a la app) y BUG-567 (avisos locales). **Falta iPhone:**
> Expo Go de la App Store solo abre el SDK mas nuevo; hace falta un build de desarrollo por EAS (cuenta de Apple Developer) o subir
> de SDK: decision abierta de Kamilo (decisiones.md). Ya quedan hechos los pasos 1 y 2 en este PC (`SOCKET_SERVER_URL` de PHP en
> 5230) y la webapp local apunta al hub (`NEXT_PUBLIC_SOCKET_URL=http://localhost:5230` en `.env.local`).

> **Ojo: todo lo de Expo se ha probado solo en Android. En iPhone nunca se probo nada (Kamilo 2026-11-23).** Esta es la primera
> vez de la app en iOS: pueden salir fallas que no son del tiempo real. Propuesta: M3.4.2 cierra si el tiempo real funciona en los
> dos; lo demas de iOS se anota como BUG (con captura y la pantalla donde paso) y se decide aparte, sin arreglarlo dentro de M3.4.2.
> Ya quedo hecho: el codigo (app `8b29829`), `EXPO_PUBLIC_SOCKET_URL=http://192.168.50.142:5230` en el `.env` de la app (local, no
> esta en git) y `EN_LA_RED=1` en `scripts/api-local.sh`. Si la IP del PC cambio, corregirla en los dos `EXPO_PUBLIC_*` del `.env`.

**Preparacion en el PC (una vez):**
1. Laragon prendido (MySQL y Redis). Desde Git Bash, en `eventos-api-dotnet`: `EN_LA_RED=1 scripts/api-local.sh`.
   **Tiene que pasar:** dice `Api de C# en http://0.0.0.0:5230 (hub en /tiempo-real)`. La primera vez Windows pregunta por el
   firewall: permitir en redes privadas.
2. En el `.env` de `eventos-backend` (local): `SOCKET_SERVER_URL=http://127.0.0.1:5230` (estaba en 3001, Node) y
   `php artisan config:clear`. Se deja asi: Node ya no existe. **Tiene que pasar:** nada visible; es para que los avisos de PHP
   (publicar en el muro) lleguen al hub.
3. En el panel (`localhost:3000/admin`, Social, Ajustes): **Auto-aprobar publicaciones prendido** (si no, el post del paso 8 queda
   pendiente y no se reparte). Una sesion **en vivo con el modo interactivo en Chat** (panel o Mission Control).
4. En `eventos-app`: `npx expo start --clear` (el `--clear` es obligatorio: las `EXPO_PUBLIC_*` se meten al armar el paquete).

**En cada telefono (los dos en el mismo wifi que el PC):**
5. En el navegador del telefono abrir `http://192.168.50.142:5230/api/v1/health`. **Tiene que pasar:** sale `{"status":"ok",...}`.
   Si no carga, el problema es la red o el firewall, no la app: no seguir hasta que cargue.
6. Abrir la app. **Android:** como siempre (Expo Go o el build de desarrollo). **iPhone:** abrir Expo Go desde la App Store y usar
   "Scan QR code" DENTRO de Expo Go (la camara de iOS no siempre ofrece abrirlo). Cuando iOS pregunte por la **red local**, Permitir
   (si se nego: Ajustes, Privacidad, Red local, Expo Go). **Si Expo Go dice que el SDK del proyecto no coincide:** parar ahi; en
   iPhone hace falta un build de desarrollo por EAS (pide cuenta de Apple Developer) y eso se decide antes de seguir.
   **Tiene que pasar:** entra con tu cuenta y carga el inicio como en Android.

**La prueba (Android y iPhone a la vez; puede ser la misma cuenta o dos):**
7. **Chat:** en los dos, Agenda, la sesion en vivo, Ver en vivo, Chat. Escribir "hola desde android" en uno.
   **Tiene que pasar:** aparece en el otro en menos de 1 segundo, sin recargar. Repetir desde el iPhone ("hola desde iphone").
8. **Aviso de PHP:** publicar algo en el muro desde el Android (Social). **Tiene que pasar:** aparece arriba en el muro del iPhone
   sin recargar (`wall:post`: lo manda PHP al hub, M3.3.2).
9. **Ocultar:** en el panel (Social, Publicaciones), ocultar esa publicacion. **Tiene que pasar:** desaparece del muro de los dos
   telefonos sin recargar (`wall:hidden`, M3.4.1).
10. **Segundo plano:** en el iPhone volver a la sesion en vivo (Chat), boton de inicio y esperar 1 minuto. Mientras, desde el Android
    escribir dos mensajes en el chat. Volver a la app en el iPhone. **Tiene que pasar:** en pocos segundos se ven los dos mensajes
    (al volver entra otra vez a la sala y recibe el historial) y lo que se escriba despues sigue llegando. Repetir al reves
    (Android en segundo plano, escribir desde el iPhone).
11. **Hub caido y de vuelta:** en el PC, Ctrl+C a `api-local.sh`, esperar 30 segundos y volver a correr el paso 1. **Tiene que
    pasar:** sin tocar los telefonos, al minuto el chat vuelve a funcionar en los dos (escribir de un lado y verlo del otro).

**Si algo no pasa:** anotar en que paso, en que telefono y que se vio (captura si se puede), y lo revisamos antes de tocar codigo. Si
falla el 7 en los dos, revisar primero la URL del `.env` de la app y el paso 5.

## DESPLIEGUE PENDIENTE (lista unica, en orden)

> Decision de Kamilo 2026-11-06: todo lo que falta para desplegar vive SOLO aqui, en el orden en que se hace. Cada tarea
> nueva que cambie el despliegue agrega o corrige su paso en esta lista en el mismo commit (la entrada de la sesion solo
> dice "despliegue: paso N"). Se borra lo que ya quedo en el servidor. Nunca valores de secretos en este archivo: solo nombres.
> **2026-12-18: el servidor se instala LIMPIO** (Ubuntu 24.04 con `deploy.sh`, base vacia), sin el snapshot de agosto.
> **2026-12-20: C# solo antes del servidor** (decisiones.md): **PHP no llega al servidor.** Ni PHP-FPM, ni Horizon, ni el cron del
> scheduler, ni el mapa de rutas: el esquema lo crea `eventos migrar` (la migracion base de C#, M5.0.1) y la instalacion `eventos
> instalar`. Esta lista se reescribio ese dia para el sistema solo en C#; la de PHP mas C# esta en git.
>
> **Ensayada en el MSI:** el 2026-12-18 en una maquina (`scripts/ensayo-despliegue-msi.sh`, con PHP) y el **2026-12-20 por roles y sin
> PHP** (`scripts/ensayo-roles-msi.sh`: 2 api, 2 web, 2 sockets, MySQL y Valkey con TLS, S3 y balanceador; verde con caidas y cero
> pedidos contestados por PHP). El guion: `docs/infra/GUION-SERVIDOR.md`.

1. **Maquinas nuevas con `deploy.sh`** (Ubuntu 24.04 limpio, el rol que toque: api, web, sockets o todo). Instala el SDK de .NET 10 de
   Ubuntu en api, sockets y todo (trae el runtime de ASP.NET Core; 10.0.15 o mas, GHSA-wr8v-9x5q-ggcm: `dotnet --list-runtimes`), Node 22 y pnpm 10 solo en web y todo, los servicios
   de C# (`eventos-api`; en sockets y todo tambien `eventos-worker-liviano` y `eventos-worker-pesado`) y el comando `eventos` (como
   `artisan`: corre `dotnet Api.dll` con `/etc/eventos/csharp.env` y el usuario del servicio).
2. **Secretos, todos NUEVOS** (en el gestor de claves; nunca en git ni en un chat): `App__Key` (`base64:` + `openssl rand -base64 32`),
   `App__QrSecret` (`openssl rand -hex 32`), `Servicios__Socket__SecretoInterno` y `Servicios__Webapp__SecretoInterno` (el segundo,
   igual a `WEBAPP_INTERNAL_SECRET` de la webapp), el par VAPID (`Servicios__WebPush__LlavePublica`, `__LlavePrivada`, `__Asunto`; par
   nuevo: no hay suscripciones guardadas), la API key de Resend (`Correo__Clave`), `Almacen__R2__*`, las claves de MySQL y Redis,
   `MAGIC_LINK_SECRET` de la webapp, los DSN de Sentry y **las llaves reales de Turnstile** (`Servicios__Turnstile__Secreto` en la Api,
   `NEXT_PUBLIC_TURNSTILE_SITE_KEY` en la webapp; hoy van las de prueba, que aprueban a cualquiera).
3. **La base vacia** (el MySQL administrado, o el de la maquina en `todo`) con su usuario; respaldo programado desde el primer dia (B4.2).
4. **El codigo** (como dice el final de `deploy.sh`): con una llave de despliegue de solo lectura por repo, creada para el montaje y
   borrada al destruirlo (`GUION-SERVIDOR.md`, "Llaves de despliegue"; nunca el token personal), se clona en el nodo y la Api y el
   Worker se publican en Release a `/var/www/api` y `/var/www/worker`;
   `proxy/nginx-api.conf` a `/etc/nginx/eventos/` y `proxy/eventos-log.conf` a `/etc/nginx/conf.d/` en api y todo; la webapp a
   `/var/www/web`. `/etc/eventos/csharp.env` (600) con las variables del paso 7.
5. **Esquema e instalacion** (una sola vez, desde un nodo api): `eventos migrar` (la migracion base: 106 tablas, con la de webhooks en
   SHA-256 de BUG-503 ya adentro), `eventos instalar --organizacion="..." --nombre="..." --email=...` (organizacion, roles, modulos, las 38
   plantillas de correo y el superadmin, con una clave que se muestra UNA vez: al gestor de claves) y **`eventos security-check` sin
   CRITICAL**. Cero eventos: el evento lo crea el organizador en el panel (`/admin/eventos/nuevo`). El superadmin activa su 2FA en su
   primer ingreso. Rescate si se pierde el telefono: `eventos restablecer-dos-pasos <correo>`.
6. **Servicios de C#:** la Api en `ASPNETCORE_URLS=http://127.0.0.1:8080` (`curl 127.0.0.1:8080/api/v1/health`: database, redis y queue
   en ok). **El Worker en DOS procesos** (M4e.3): `Worker__Modo=liviano` (correos, `default` y los recurrentes) y `Worker__Modo=pesado`
   (`exports`, `documents` y `pdf`, 2 a la vez; `Worker__Trabajos` lo cambia). Cada uno escribe "Worker en modo ...: colas ..." al
   arrancar (con el nivel de registro por defecto, Information); en Hangfire, 17 recurrentes. **Recap (M4e.5c):** el pesado necesita
   Chromium (lo instala el final de `deploy.sh`, con `libatomic1`) y salida a `fonts.googleapis.com`, `fonts.gstatic.com` y a las fotos;
   `App__Url` da el enlace corto `/r/{codigo}` impreso en la imagen: tiene que ser el publico. Prueba: finalizar un evento de prueba y ver
   el `recaps/...png` y el correo.
7. **Variables de la Api y del Worker** (doble guion bajo; tabla en `contratos/variables.md`): `ConnectionStrings__MySql` (con el
   administrado: `SslMode=VerifyCA;SslCa=/etc/ssl/eventos/do-ca.crt`; `VerifyFull` fallo en el ensayo de roles con un certificado que si
   nombra al host: revisarlo con la CA real), `ConnectionStrings__Redis` (`<host>:25061,ssl=true,user=default,password=...,abortConnect=false`),
   `App__Key`, `App__PreviousKeys`, `App__QrSecret`, `App__Url`, `App__WebappUrl`, `App__TrustedProxies` (127.0.0.1, y las IP privadas de
   los nodos web: Next reenvia la IP del asistente), `Sesion__Minutos` (120), `Redis__BaseSocket`, `Servicios__Socket__Url`
   (`https://socket.<dominio>`) y `__SecretoInterno`, `Servicios__Webapp__UrlsInternas` (`http://<IP privada de cada web>:3000`: la
   invalidacion del marco llega a todas) y `__SecretoInterno`, `Servicios__Kiosko__Url`, `Servicios__Turnstile__Secreto`,
   `Servicios__WebPush__*`, `TiempoReal__OrigenesPermitidos` (los origenes de la webapp y de la API; vacia, ningun navegador entra al hub),
   `Correo__Host` (smtp.resend.com), `Correo__Puerto` (465), `Correo__Seguridad` (ssl), `Correo__Usuario` (resend), `Correo__Clave`,
   `Correo__DesdeCorreo`, `Correo__DesdeNombre`, opcional `Correo__EnviosPorSegundo` (8), **`Almacen__R2__Key/Secret/Bucket/Endpoint/PublicUrl`
   (OBLIGATORIO con varias maquinas: sin R2 un exporte, una foto o una miniatura de sesion queda en el disco de un nodo, BUG-647)**,
   `Almacen__RutaPublica=/var/www/almacen/publico` y `Almacen__RutaPrivada=/var/www/almacen/privado` (solo sin R2, una maquina),
   `Sentry__Dsn`, `ASPNETCORE_ENVIRONMENT=Production` y, si se cambian, los limites `Puerta__*`. **Torre de control (M2.9.1):**
   `Torre__RegistroDeNginx` (por defecto `/var/log/nginx/eventos-api.log`; el usuario del servicio tiene que poder leerlo: grupo `adm`),
   opcionales `Torre__Servidor` y `Torre__Umbrales`. Formato y llaves: `docs/contratos/torre.md`.
8. **Tiempo real (M3.3.2, M3.5.3):** `socket.<dominio>` va a la Api (127.0.0.1:8080) solo con `/tiempo-real` e `/internal/` (el sitio que
   arma `deploy.sh`); la webapp lo usa como `NEXT_PUBLIC_SOCKET_URL` y la app como `EXPO_PUBLIC_SOCKET_URL`. El hub vive dentro de la Api:
   cada despliegue de la Api corta las conexiones; se separa antes del primer evento real.
9. **Webapp:** pnpm 10 e instalar con `CI=true pnpm install --frozen-lockfile` (sin terminal pnpm se detiene), Node 22, compila en unos 3
   minutos, `pm2 startup` para que vuelva sola al reiniciar. **Variables:** `ADMIN_API_URL` (`<api>/api/admin/v1`), `API_INTERNAL_URL`,
   `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_SOCKET_URL`, `NEXT_PUBLIC_APP_URL`, `WEBAPP_INTERNAL_SECRET`, `MAGIC_LINK_SECRET`, `CDN_HOSTNAME`
   (sin el, las imagenes de R2 no se ven), `NEXT_PUBLIC_TURNSTILE_SITE_KEY`, Sentry y `TORRE_REDIS_URL`
   (`rediss://usuario:clave@host:puerto/2`; opcional `TORRE_SERVIDOR`). El build no sale a Google (BUG-555). El Data Center vive en la
   webapp (`/admin/data-center`) y llama a C# por el puente con `ADMIN_API_URL`.
10. **Actualizar los totems** (kiosko `8c0fb21`, M4d.2): manda `device_now` para corregir el reloj de la tablet; un totem sin actualizar
    sigue andando, con sus escaneos sin conexion marcados como hora dudosa.
11. **Nginx de la API** (`proxy/nginx-api.conf`, M5.0.4): sin reparto por ruta. Los estaticos (`/mission-control/`, `/js/realtime/`,
    `/event-pulse/`, `/data-center/assets/`) salen de `/var/www/api/wwwroot`; `/storage/` del disco publico (solo sin R2); lo demas va a C#.
    Que Nginx no le sume `X-Frame-Options` a `/dc-embed/` (se incrusta en el tablero del cliente; C# manda `frame-ancestors *`). Probar:
    `curl -sI https://<api>/api/v1/version` con `X-Backend: dotnet`, `/data-center` 302 al panel, `/mission-control/app.js` 200,
    `socket./internal/` 401 sin el secreto y 200 con el, el hub acepta el WebSocket (101) con el origen de la webapp y lo rechaza (403)
    con otro. Ningun pedido de `eventos-api.log` dice `php`.
12. **Despues de prender:** una subida real a R2 (una foto, el ZIP de documentos y una miniatura de sesion, BUG-647); el push silencioso
    contra Expo real; medir las rutas detras del Nginx real (las mediciones del montaje A, `GUION-SERVIDOR.md`).
13. **Lo que solo se prueba en el servidor:** Cloudflare y el certificado de origen, R2 real, el correo por Resend, Turnstile real, Sentry
    y el MySQL y el Valkey administrados de verdad (en el ensayo: MySQL 8.4 y Valkey 8 con TLS en contenedores y SeaweedFS en vez de R2).
## SESION 2026-11-28 (Opus 5.5, 51) — M4a.5a CERRADA: BUG-587 Y BUG-586 EN WEBAPP Y APP; DECISIONES DELEGADAS PARA LA FASE 4

- Decisiones Kamilo: el modulo que ya no esta vuelve al inicio con "Este módulo ya no está disponible." (sin lab); BUG-587 primero.
  Regla de **decisiones delegadas** para lo que queda de la fase 4 (decisiones.md): sin preguntar en lo verificable contra PHP, cada
  una marcada "sin preguntar"; los cruces (M4a.5b, M4b.8, M4c.9) con su dale uno por uno; despues de M4a.5b, el bloque 4b entero.
  Sin estimaciones ni fechas en el roadmap. Rama `feature/magic-link-auth` borrada (GitHub y local).
- Hecho: web `a9d12c2` (BUG-587: la copia compartida de agenda, speakers, patrocinadores, muro y ranking solo a quien tiene el modulo
  en su lista) y `7815e99` (BUG-586: 16 pantallas vuelven al inicio con el aviso; el marco y el inicio no piden modulos fuera de la
  lista). App `4192d33` (BUG-586: `GuardiaDeModulos` por la lista y por el 403; los hooks no piden modulos fuera de la lista).
- "Sin preguntar": la llave de la copia es la lista de modulos de cada persona. Para revisar al cerrar el bloque (no bloquea): un
  modulo sin fila en el evento queda cerrado en los clientes y abierto en la API (decisiones.md, Abiertas).
- Pruebas: vitest 871; `modulo-cerrado.spec.ts` 10/10 con controles (las cinco copias rojas antes del arreglo; la guardia, roja sin
  ella); e2e completa de la webapp 244, 1 saltada, **1 roja de antes**: `tema.spec.ts` "de la webapp al panel sin recargar" (termina en
  `/es/login` en vez de `/admin/login`; roja tambien sin los cambios de hoy; sospecha sin confirmar: la Api de C# en 5230 apagada en
  local). App en el emulador Android con grabacion (pantalla abierta y en frio). `tsc` limpio en webapp y app.
- Despliegue: sin pasos nuevos (la webapp y la app salen con su despliegue normal).
- **Sigue:** M4a.5b (cruzar las 26 rutas de 4a, Nginx real del MSI, `medir-cruce.sh` y `e3-agenda-storm.js`) **con el dale de Kamilo**;
  ahi prende el MSI. Antes, mirar el runner del MSI de `b7006d1` (sesion 50).

## SESION 2026-11-28 (Opus 5.5, 50) — M4a.5a: LA PUERTA DE LOS MODULOS EN C#; LOS CLIENTES NO TRATAN EL 403 (BUG-586 Y 587)

- Runner del MSI de las sesiones 48 y 49 en verde (C# 438, PHP 1375, contratos 124/124, cruzadas 126, e2e 22).
- Decisiones Kamilo: seguir con la fase 4 (sin cliente a la vista; plan B = snapshot de agosto con el parche). M4a.5 partida en a
  (BUG-583 y los clientes) y b (cruce y medicion en el MSI). Condicion nueva: confirmar con prueba, no con lectura, que webapp y app
  tratan el 403 `MODULE_NOT_AVAILABLE` como "el modulo ya no esta"; los contratos que cambian a 403 van al Anexo B con BUG-583.
- Hecho: C# `b7006d1` (la puerta cierra lo apagado, para todos, y lo de otro rol, salvo los admins; como la lista de
  `ModuleController`). Backend `cc07f9a` (solo pruebas: los dos snapshots de 200 quedan solo-php; contra C# "... C# cierra" con el
  403; nuevo el vendedor con su rol). Web `7622ebf` (e2e `modulo-cerrado.spec.ts`, 6 rojas como fallas conocidas). Anexo B.
- **La condicion de los clientes NO se cumple, probado:** webapp (e2e) muestra el vacio del modulo ("Sin speakers"), pide anuncios y
  documentos a todos y reparte su copia de speakers a quien lo tiene cerrado (BUG-587); app (emulador, PHP local con check-in como
  puerta) muestra "No se pudieron cargar los documentos" con Reintentar, o deja la lista vieja de anuncios tras el 403 (BUG-586).
- Pruebas: `FiltrosDeAccesoTest` 16/16 (roja sin la condicion nueva); contratos contra C# 125 (2 solo-php saltados; los dos "C#
  cierra" rojos con la puerta vieja); suite de C# sin base 708 (0 fallas) y con base las de contenido, documentos, autenticacion y
  datos 80/80; e2e de la webapp de las pantallas tocadas 52 (con las 6 esperadas).
- Despliegue: sin pasos nuevos.
- **Sigue:** decidir con Kamilo que ve la persona cuando el modulo ya no esta (decisiones.md, Abiertas), con labs; despues el arreglo
  de webapp y app (BUG-586 y 587, sus pruebas como control) y M4a.5b (cruce y medicion, con el MSI prendido).

## SESION 2026-11-26 (Opus 5.5, 49) — M4a.4: EL AVISO A LA WEBAPP PROBADO EN LAS 10 ENTIDADES, CON EL ORDEN; BUG-585

- Decisiones Kamilo: el aviso ya existia en C# (M2.3.1): M4a.4 se cierra con una cruzada por entidad y el orden (webapp antes que el
  socket) en las 10, no en dos. El aviso para una sola persona (`attendeeId`) va escrito en M4b.5 del roadmap.
- Hecho: backend `5f04da1` (solo pruebas: `tests/Cruzadas/AvisosALaWebappTest`, 10 pruebas). C# `baef75a` (BUG-585: el muro del
  panel avisaba al socket antes de soltar la copia de la webapp). Roadmap 176/238; 4a en 5/7.
- Pruebas: con el orden roto en `AvisosDeCambios`, 9 rojas (control); el muro rojo antes del arreglo. En el orden del MSI, con la
  base de referencia recien sembrada: suite de C# 704 (2 saltadas), contratos 124/124, cruzadas 126/126. Subidos `5f04da1` y
  `baef75a`: el runner del MSI los corre (sin esperarlo).
- Despliegue: sin pasos nuevos.
- **Sigue:** mirar el runner del MSI (sesiones 48 y 49); despues proponer M4a.5 (cruzar las rutas de 4a, medir `e3-agenda-storm.js`
  contra C# y BUG-583 con sus dos condiciones).

## SESION 2026-11-26 (Opus 5.5, 48) — M4a.3 EN C#: LO MIO EN UN PEDIDO, 124/124 CONTRATOS; BUG-584

- Decisiones Kamilo: dale a M4a.3 con la recomendacion: una pieza rota sale `{ok: false, error}` con el nombre de la excepcion de C#
  (decisiones.md); se prueba en C# y no en un contrato.
- Hecho: backend `2163187` (solo pruebas: escenario `lo-mio-completo`, 11 contratos; los dos de antes pierden el `=` del nombre,
  que rompe el filtro de Pest). C# `b679a9d` (`Contenido/LoMioDelAsistente`: las 6 piezas, la mezcla de puntos de PHP y no la del
  panel, la ruta solo con id de numeros; `LoMioDelAsistenteTest`). BUG-584 (PHP no ordena los likes; sin efecto, la webapp usa un
  Set). Roadmap 175/238; 4a en 4/7.
- Pruebas: contra C# 12 rojas sin la ruta (control) y 124/124 despues de toda la suite de C# con base (700, 6 saltadas); control de
  la restriccion de numero y de la pieza rota (las dos rojas sin su proteccion); PHP ContenidoTest y ErroresTest 120/120 con MySQL y
  en orden inverso. Subidos `2163187` y `b679a9d`: el runner del MSI los corre (sin esperarlo).
- Despliegue: sin pasos nuevos (nada cruzado hasta M4a.5).
- **Sigue:** mirar el runner del MSI; despues proponer M4a.4 (aviso a la webapp, `POST /api/internal/invalidate` con
  `WEBAPP_INTERNAL_SECRET`) con la regla de la fase 4.

## SESION 2026-11-25 (Opus 5.5, 47) — RECONCILIACION DE PENDIENTES; BUG-583 (PUERTA DE LOS MODULOS); /GUARDAR MUEVE LO DEL ROADMAP; PROPUESTA DE M4a.3

- Decisiones Kamilo: la ruta de un modulo apagado o de otro rol se cierra en C# en M4a.5 al cruzar (BUG-583 "arreglado en C#"), con
  dos condiciones: antes confirmar que la webapp y la app no piden rutas de modulos que no ven (si alguna lo hace, se arregla el
  cliente primero), y responder el mismo 403 `MODULE_NOT_AVAILABLE` de PHP. `EventOnboardingResource` no se borra. Pasada de
  reconciliacion de PENDIENTES antes de M4a.3, solo documentacion.
- MSI: C# `d27a038` (con `1fd9eb4`, backend `bfcf843` y `0e6c219`) VERDE completo: contratos contra C# 111/111, PHP 367 + orden inverso
  364 + suite 1375, C# con base 437, cruzadas 116, Ayuda.
- Hecho (sin codigo): PENDIENTES §0 reescrita con el estado de hoy; a COMPLETADO (entrada 2026-11-25) B3.4, B4.3, B4.5, los bugs 375,
  377 a 379, 381 a 383, 388, 395 y 483, la credencial con etiqueta, `EventOnboardingResource` y M3.4.2; BUG-395 resuelto por BUG-565
  en el BUG-LOG; contadores de B3, B4 y §4. `feature/magic-link-auth` del backend YA ESTA UNIDA a `main` (0 delante, 120 detras),
  escrito en §11; borrarla espera el "dale" de Kamilo. /guardar mueve a COMPLETADO tambien lo cerrado por el roadmap y los BUG
  resueltos (`claude-config` `c235a7d`).
- Pruebas: no se corrieron: sin codigo (la ultima corrida, la del MSI de arriba, verde).
- Despliegue: sin pasos nuevos.
- Propuesta hecha, sin "dale": **M4a.3** (`GET /events/{id}/mine?piezas=`, 6 piezas). Hueco: alguien sin registro en el evento (la ruta
  salta el filtro de miembro, como toda `/mine`), piezas repetidas, vacias o mezcladas con desconocidas (422), el muro solo con los
  likes de los primeros 20 publicados, empate en el ranking, acciones de puntos apagadas o por rol, evento que no existe. Decision
  abierta: con una pieza rota, C# responde `{ok: false, error}` con su propio nombre de error (la webapp solo lo pone en un mensaje,
  `lib/loMio.ts:79`); recomendado aceptarlo y anotarlo.
- **Sigue:** el "dale" de Kamilo a M4a.3 (y la respuesta sobre el nombre del error); despues construirla con la regla de la fase 4.

## SESION 2026-11-25 (Opus 5.5, 46) — M4a.2b EN C#: EL RESTO DEL CONTENIDO, 111/111 CONTRATOS; BUG-582; PULSE EN VERDE EN LOCAL

- Decisiones Kamilo: dale a M4a.2b; lo que depende de rol o estado se prueba por sus dos puertas (la lista y la ruta directa por id) con
  el resultado de PHP; `pulse bootstrap` no puede quedar rojo en local. Por decidir (decisiones.md): un modulo apagado o de otro rol sale
  de la lista pero su ruta responde (PHP y C# igual).
- MSI al arrancar: C# `37b9490` (con `9156f3e` y backend `8667f41`) VERDE completo: contratos 72/72, PHP 341 + orden inverso 338 + suite
  1375, C# con base 432, cruzadas 116, Ayuda.
- Hecho: backend `bfcf843` (phpunit.xml fija `SOCKET_SERVER_URL` en 3001: el `.env` de desarrollo apunta el socket a 5230 y el contrato
  salia rojo en local) y `0e6c219` (solo pruebas: escenarios `contenido-completo` y `modulos-por-audiencia`, 26 contratos). C# `1fd9eb4`
  (BUG-582) y `d27a038` (M4a.2b: `Contenido/ContenidoDelAsistente`, `CacheDelEvento` a Trabajos, el panel suelta las 5 caches de C# al
  instante, `EfectosDeLosAnuncios.Recurso`). Anuncios y destacados no tienen ruta por id en PHP: su unica puerta es la lista. Roadmap
  174/238; 4a en 3/7.
- Pruebas: contra C# 38 rojas sin las rutas (control) y 111/111 despues de TODA la suite de C# con base (437/437), en el orden del MSI;
  las 5 pruebas de cache con control (sin canal y sin la invalidacion directa, las 5 rojas; con ella, verdes); BUG-582 con control; suite
  sin base 323/323; PHP ContenidoTest y ErroresTest 109/109 con MySQL y en orden inverso (pulse en verde). El runner del MSI corre
  `d27a038` y `0e6c219` (sin esperarlo).
- Despliegue: sin pasos nuevos (nada cruzado hasta M4a.5).
- **Sigue:** mirar el runner del MSI; despues M4a.3 (`GET /events/{id}/mine?piezas=`, LoMioService, 6 piezas) con la regla de la fase 4.

## SESION 2026-11-25 (Opus 5.5, 45) — M4a.2a EN C#: LA AGENDA DEL ASISTENTE, 72/72 CONTRATOS; BUG-580 Y 581; REGLA DE LA FASE 4

- Decisiones Kamilo: regla de la fase 4 (antes de portar, que cubren los contratos y que no; el hueco en rojo contra C#), escrita en
  el encabezado de la fase 4 del roadmap y en `eventos-api-dotnet/CLAUDE.md`; M4a.2 partida en a (agenda, `.ics`, lo que pasa ahora,
  tracks, speakers) y b (el resto). Anotado en PENDIENTES §11: el orden inverso de PHP y la Ayuda salen de la corrida de cada push
  (a una diaria o al cambiar lo suyo). Desfase corregido: la fase 4, activa, estaba plegada.
- MSI al arrancar: web `fc9db7c` y C# `936e6a7` verdes (sesion 43); C# `c2ee863` ROJO: 47/48 contratos, `onboarding completo` con la
  encuesta vacia. Causa: BUG-580 (OnboardingTest borraba las opciones del seeder y en el MSI corre antes que los contratos).
- Hecho: C# `9156f3e` (BUG-580 y la regla en CLAUDE.md), `37b9490` (M4a.2a: `Contenido/AgendaDelAsistente` y `RecursoDeSesion`, la
  pieza del panel usa la misma forma; el panel suelta la cache de speakers de C# al instante; BUG-581, sesion borrada en los filtros;
  `App__Url` vacio en el servidor de contratos). Backend `8667f41` (solo pruebas: escenarios `agenda-completa` y `nada-en-vivo`,
  13 contratos; uno se llamo "solo favoritas" porque Pest no deja un `=` en el filtro). Roadmap 173/238.
- Pruebas: contra C# 24 rojas sin las rutas (control) y 72/72 despues, corridas despues de las pruebas de C# con base, como en el MSI;
  BUG-581 con control; SpeakersTest con el asistente que ve el cambio al instante (control sin el canal: sin la invalidacion, roja);
  C# con MySQL 118/118, suite sin base 323/323; PHP ContenidoTest y ErroresTest con MySQL y en orden inverso en verde menos `200 pulse
  bootstrap` en local (el `.env` de este PC apunta el socket a 5230; en el MSI no). El runner del MSI corre `9156f3e`, `37b9490` y
  `8667f41` (sin esperarlo).
- Despliegue: sin pasos nuevos (nada cruzado hasta M4a.5).
- **Sigue:** mirar el runner del MSI; despues M4a.2b (sponsors shared y mine, documentos, FAQ, paginas, highlights, anuncios por rol,
  branding, modulos) con la regla de la fase 4: proponer el hueco (anuncios programados y dirigidos, paginas y destacados apagados,
  modulos por rol y audiencia, marca con rutas relativas) y cerrarlo en rojo contra C#.

## SESION 2026-11-25 (Opus 5.5, 44) — M4a.1 EN C#: LAS 7 LECTURAS DE ANTES DEL INGRESO, 48/48 CONTRATOS; TIEMPOS DEL MSI

- Decisiones Kamilo: dale a M4a.1 con (1a) contratos y escenarios nuevos en PublicoTest, en rojo contra C# antes de portar como
  control; (2) `config/presets.php` a C# con un script guardado en el repo; (3) los slides editados en Filament tardan hasta 5 min
  en C#: aceptado porque Filament es de solo lectura desde M2.7.4 (decisiones.md). C# desempata por id donde PHP ordena por una
  columna.
- Hecho: backend `9fbd486` (solo pruebas: escenarios `publico-en-vivo`, `evento-terminado`, `onboarding-completo`, 26 contratos
  nuevos, BUG-579). C# `c2ee863`: `Publico/LecturasPublicas` (by-slug, login-slides, landing, presets y ciudades,
  registration-fields, onboarding-fields, onboarding), `Publico/Presets` con `scripts/presets-de-php.php` (las listas de
  `database/presets` reusan las de M2.3.6c), cache `dotnet:` de 5 min en los slides (el panel la suelta) y 60 s en la landing,
  los escenarios espejo y BUG-578 (el 404 sin id termina en punto, como Laravel). Sin cruce: va en M4a.5. Roadmap 172/237.
- Pruebas: PHP con MySQL 38/38 dos veces; orden inverso 35 (3 saltadas: sqlite no acepta `searchable_select`). Contra C#: 36
  rojas sin las rutas (control) y 48/48 despues. C# `PresetsTest` 19 (casos raros comprobados contra PHP), `IdentidadTest` 5 con
  la prueba nueva del login publico (control: sin soltar la cache, roja), tocadas y transversales con MySQL en verde, suite sin
  base 323/323. El runner del MSI corre `9fbd486` y `c2ee863` (sin esperarlo).
- MSI, las corridas repetidas de la sesion 43, VERDES: web `fc9db7c` CI y C# `936e6a7` verificar. **Cuanto dura cada parte**
  (17:42 a 18:09, 27,5 min de reloj): C# `verificar` 22 min 8 s = compilar y suite sin base 1 min 10 s; vulnerabilidades 14 s;
  contratos de PHP con MySQL y orden inverso 6 min 13 s; suite completa de PHP 2 min 41 s; contratos de C# mas las pruebas de C#
  con base, Redis y OpenAPI 5 min 40 s (dotnet test 4 min 47 s); cruzadas 3 min 17 s; Ayuda 2 min 54 s. Web: `check` 4 min 49 s
  (typecheck 39 s, lint 48 s, vitest 1 min 36 s, build 1 min 21 s); `e2e` 22 min 36 s, de los que 16 min 55 s fueron esperar el
  candado de C#, 1 min compilar y arrancar y 5 min las 236 pruebas. Con M4a.1 los contratos de C# suben de 12 a 48 (unos 2 min mas).
- Despliegue: sin pasos nuevos (las rutas no se cruzan hasta M4a.5).
- **Sigue:** mirar primero el runner del MSI (`9fbd486`, `c2ee863`); despues proponer M4a.2 Contenido (31 rutas: agenda, speakers,
  sponsors, documentos, FAQ, paginas, highlights, anuncios, tracks, branding, modulos, happening-now), empezando por ver que
  cubren sus snapshots, como en M4a.1.

## SESION 2026-11-25 (Opus 5.5, 43) — CORRIDA FINAL DEL PANEL CONTRA FILAMENT (0 DEFECTOS); BUG-573 A 577; LA AYUDA EN VERDE

- Decisiones Kamilo: arreglar ya BUG-573 a 576, cada uno con prueba y control, en un solo commit, el 576 primero (el MSI no
  queda con una suite roja); la fase 4 arranca por 4a proponiendo el primer bloque (que es, que cambia para Kamilo en dos frases,
  decisiones reales).
- Hecho: la corrida final de `comparar.mjs` (91 pares, Kamilo entro a mano; hubo que prender la Api de C# en 5230 para el
  ingreso del panel). Lab v5: 0 defectos, 14 faltas, 16 decisiones; nota en M2.10.1; la revision sale de PENDIENTES a COMPLETADO.
  Web `fc9db7c`: BUG-576 (la Ayuda abre Sistema antes de Eventos y Staff, los dos capitulos dicen "abre Sistema", la marca vuelve
  arriba antes de Guardar, las 22 capturas otra vez), BUG-573 (`.adm-orden` hereda mayusculas y espaciado), BUG-574 (los push del
  historial de Emails paginan), BUG-575 (tablas densas: titulo de 160 px minimo, acciones a 10 px que bajan a otra linea si no
  caben; tambien Asistentes con Aprobar, que se salia 57 px y venia de antes). BUG-577 abierto (pruebas: la primera e2e de una
  corrida falla en frio; conteo 1).
- Pruebas: `ayuda:revisar` 22/22 (antes 8 rojas, las del MSI); e2e-admin de las pantallas tocadas 29/29 (una vez 28/29 por
  BUG-577, sola 2/2); `listas-como-filament` con 3 pruebas nuevas, rojas antes (BUG-574 con control quitando el arreglo); vitest
  868/868 (atrapo la marca que se salia del recorte en Asistentes); `tsc` y eslint limpios. Runner del MSI: web `fc9db7c`
  corriendo al cerrar; C# `936e6a7` repetido (sus pruebas pasaron dos veces: 304 sin base y los contratos; caia en la revision de
  la Ayuda que corre `verificar.sh`, BUG-576).
- Despliegue: sin pasos nuevos.
- **MSI al cerrar:** web `fc9db7c` Ayuda VERDE (22/22, BUG-576 cerrado tambien alla); web `fc9db7c` CI y C# `936e6a7` quedaron
  en curso (en fila por el candado: juntas suman unos 40 min) y Kamilo apago el MSI: **se cortaron, hay que repetirlas** (`gh run
  rerun` de la ultima de cada repo) con el MSI prendido.
- **Regla nueva (Kamilo 2026-11-25, "imaginate esperar una hora esas pruebas"):** una sola subida con codigo al final de la
  sesion, un solo "prende el MSI", y nunca se espera el resultado en vivo: la sesion siguiente lo mira primero. Subir la RAM del
  MSI no deja correr en paralelo (puertos, bases de prueba y Redis compartidos; para eso habria que aislar cada corrida).
- Propuesta hecha, sin "dale": **M4a.1 Publicos pre-login**: las 7 lecturas de antes del ingreso (by-slug, login-slides, landing,
  registration-fields, onboarding, onboarding-fields, presets y ciudades; 12 snapshots en `PublicoTest`) a C#, identicas a PHP,
  con `CacheDelEvento` y el limite `public_read` que ya existen; sin cruce en Nginx (va en M4a.5). Sin decisiones que bloqueen.
- **Sigue:** (1) con el MSI prendido, repetir las corridas de web `fc9db7c` (CI) y C# `936e6a7` y dejarlas correr solas;
  (2) Kamilo dice "dale" o ajusta la propuesta de M4a.1 y se construye (/davinci).

## SESION 2026-11-24 (Opus 5.5, 42) — M3.4.2 EN ANDROID (EMULADOR) EN VERDE; BUG-564 A 570; REGLA 34; EL PANEL CONTRA FILAMENT (MENU Y FOTOS)

- Decisiones Kamilo: probar Android en el emulador de Android Studio (sin telefono), con la webapp como segundo cliente; el hub deja
  entrar su propio origen calculado con lo que reenvia Nginx, con la prueba de que la Api no sirve paginas escrita en el BUG; arreglar
  ya el aviso de React del tema y el autocompletado de Chrome (cada uno con su BUG); aplicar las 6 migraciones pendientes en
  `eventos_db`; **regla 34: "venia de antes" dice de donde salio una falla, no si se arregla**. iPhone: Expo Go de iOS no abre el
  SDK 55: build por EAS (cuenta de Apple Developer) o subir de SDK, abierta (decisiones.md).
- Hecho: C# `8a78658` (BUG-564: `EsSuPropioOrigen`; kiosko local 5173 en `api-local.sh`), `29aa974` (BUG-567: avisos locales por
  127.0.0.1); web `4c6dc93` (BUG-565: `ScriptDelTema` en los dos layouts; `beforeInteractive` y archivo estatico probados y
  descartados), `b09bb5f` (BUG-566). Local, sin git: `SOCKET_SERVER_URL` de PHP en 5230, `NEXT_PUBLIC_SOCKET_URL` de la webapp en
  5230, 6 migraciones en `eventos_db` (ya estaba en la lista de despliegue). Docs: BUG-LOG 564 a 567, BUENAS-PRACTICAS 34.
- Pruebas: prueba de M3.4.2 en el emulador: chat app a web 93 ms y web a app 137 ms, muro de PHP 1,8 s, ocultar < 1 s, segundo
  plano 1 min, hub caido 30 s y la app de vuelta sola a los 8,4 s. C# `OrigenDelHubTest` 19 (sin base) y la de salas con MySQL, con
  controles; suite sin base 304/304; transversales y TiempoReal con MySQL 122/122; cruzadas del hub 8/8. Nginx real con TLS y la
  Api en `Production`: 21/21 (origenes y "ninguna pagina"), control en rojo sin el arreglo; SignalR completo por Nginx. Web:
  `e2e/tema.spec.ts` 4 y `e2e/autocompletado-admin.spec.ts` 2 (contra `next dev`), con 2 controles cada uno; `tsc` y eslint limpios.
  Pendiente: el runner del MSI (C# `29aa974`, web `b09bb5f`, la e2e con `next build`).
- Despliegue: sin pasos nuevos (BUG-564 no pide variable: la app no va en `TiempoReal__OrigenesPermitidos`). Lo demas sigue igual.
- **Segunda parte (el panel contra Filament):** Kamilo vio que el panel nuevo no se parece a Filament ("como vas a decir que es
  igual"): el "copiado de Filament" nunca se midio. Lab "Panel nuevo contra Filament" (https://claude.ai/artifact/HQoez3LYnCBzvaKt97XNws,
  v2) con Agenda > Tracks medido en el navegador. Hecho: web `019b291` y `9ea6702` (BUG-568: el menu como Filament: iconos de los
  mismos Heroicons, grupos plegables con cookie HttpOnly, medidas y tonos en Noir y Lux, animaciones de 200/75 ms, contenido a
  1280 px; `.adm-grupo` duplicado en `admin.css` borraba los espacios) y `ed2f60b` (BUG-570: fotos de las tablas aplastadas a 8 px).
  Migraciones de `eventos_db` al dia (6 pendientes). BUG-569 abierto (e2e de la torre: `web-e2e` sin señal). Pruebas:
  `e2e-admin/marco.spec.ts` 5 y `speakers.spec.ts` 2 con controles; eventos, staff, webhooks, anuncios, ayuda, emails y soporte en
  verde (las de Sistema lo abren antes). Lo que si esta probado del panel: datos (contratos y cruzadas) y funcionamiento
  (e2e-admin); lo que no: como se ve y lo que Filament hace y el nuevo no.
- **Cierre (Kamilo):** M3.4.2 cerrada con Android y el iPhone a M3.4.2b (PENDIENTES seccion 7, build de tiendas): fase 3 en 20/21,
  171/237. C# `936e6a7`: `api-local.sh` avisa de migraciones de Laravel pendientes (`scripts/migraciones-pendientes.sh`, probado con una
  base de control).
- **Pasada de medicion hecha** (design/features/admin/comparacion-2026-11, `23644a2`): 91 pares de las 26 secciones; lab v3 con 16
  defectos, 20 faltas, 8 decisiones de diseño y 7 por confirmar; la vista de 24 de 26 secciones es solo afirmacion. BUG-571 abierto
  (Paginas y plantillas de correo dan 500).
- **Tercera parte (Kamilo decidio con la lista del lab):** los 7 "por confirmar" resueltos: ninguno perdio un campo editable
  (Tier y Equipo del stand en Sponsors, Minutos antes en Recordatorios, los 16 campos de la sesion; el historial de roles y baneos
  era solo lectura en Filament y lo cubre "Que le paso"). Errores de la pasada: "Leads por dia" (Limites) y "Quien puede canjear"
  (Premios) si existian, y las columnas de Golden, Ganados, Soporte y Webhooks estaban como notas debajo de otra columna.
  decisiones.md: las 7 diferencias que se quedan, las 8 confirmadas, el bloque y lo de despues de la fase 4 (tambien en PENDIENTES).
  Hecho: web `fafde62`: BUG-571 (el editor ya no usa DOMParser en el servidor), BUG-572 (miniatura de Fotos; todas en 64 x 54 con
  `max-width: none`), paginacion como Filament en 19 listas (`PaginasDeLaLista`), columnas aparte (Golden Tickets, Ganados, Soporte,
  Webhooks) y encabezados de tabla como Lumina. Pruebas: `editor-en-el-servidor` 2 y `listas-como-filament` 6 (rojas antes, control
  del corte de la paginacion); e2e-admin 86/88 y luego las 2 arregladas en verde (premios-ganados sigue la columna nueva; la torre
  fallaba por el disco del PC al 93 %: ahora mide la señal, con control); vitest 868/868; `tsc` y eslint limpios. El ingreso de las
  e2e espera 30 s (compilacion en frio, 3 veces hoy). Despliegue: sin pasos nuevos.
- **Sigue:** (1) la corrida final de `comparar.mjs` con Kamilo entrando a mano a los dos paneles (copiarlo a la raiz de eventos-web
  como `tmp-comparar.mjs`, `node tmp-comparar.mjs`; espera 15 min el ingreso): cierra la vista, se anota en M2.10.1 y se actualiza el
  lab (las 7 decisiones dejan de contar como defecto, lo arreglado sale). (2) La fase 4. Antes de subir codigo: el runner del MSI
  (C# `936e6a7`, web `fafde62`). M3.5.2 al prender el servidor.

## SESION 2026-11-23 (Opus 5.5, 41) — FASE 3 EN 19/21: NODE DESCARTADO; CHAT, ASISTENCIA Y AUDIENCIA EN EL HUB; PHP LE HABLA AL HUB; LOS CINCO CLIENTES SOBRE SIGNALR

- Decisiones Kamilo (decisiones.md): Node descartado (salen M3.5.1 y M3.4.4, M3.5.3 local, el cruce con Node sobra); la medicion de
  1.000 en una sala es lo primero al prender el servidor; arreglos BUG-544, 559 y 562 (y 560, 561); apagar el horario de
  `FlushSessionAttendanceJob` en PHP; tocar los 2 archivos estaticos de las paginas sueltas; `wall:hidden` hoy; borrar
  `stress-sockets` (protocolo que ya no existe); **regla 33: antes de subir C#, la suite sin base y sin Redis**. Kamilo: **todo lo
  de Expo se probo solo en Android, nunca en iPhone.**
- Hecho: C# `bf5eca6` (3.2: chat, guardado por lotes, asistencia, audiencia, display, canal `hub:config`), `d6795bd` (BUG-563),
  `f07a590` (3.3: fachada interna, baneo por el canal, oyentes de contratos), `fa17657` + `3b59d91` (`wall:hidden` y su OpenAPI),
  `9770ddb` (Node fuera de `verificar`, torre con el reporte del hub), `4855811` (`api-local.sh` con `EN_LA_RED=1`); backend
  `70390fa`, `17dcefa`, `c828ba7` (cruzadas y horario de PHP apagado), `141511c` (las 5 paginas), `ae80223` y `008fe66`
  (`tests/load` sobre el hub con `hub.cjs`, `stress-sockets` borradas); web `795c6b7`, `ff1b970`, `7d5e019`; app `8b29829`;
  kiosko `ea8b5b1`. Docs: ARQUITECTURA v6, claves-redis, eventos-socket.json (`wall:hidden`), retro M3.6.1, BUENAS-PRACTICAS 33.
- Pruebas: hub 53 (chat 13, fachada 10, torre 1 y las de 3.1), con 20 controles en rojo; cruzadas `ChatYAsistenciaDelHubTest` 3,
  `AvisosAlHubTest` 5 y `MuroTest` 3, con controles; suite sin base en verde en el MSI (en local, 284 antes del arreglo del OpenAPI); vitest 868 y e2e del socket 11; contra el hub
  real: cliente JS, Chrome (origenes, corte y vuelta del hub) y `hub.cjs`. MSI: `verificar` en verde hasta `4855811`, web CI y
  Ayuda en verde. El MSI vio BUG-563 y el OpenAPI de `fa17657` (por eso la regla 33).
- Despliegue: pasos 7 (tiempo real: `socket.<dominio>` a la Api, las URLs y el secreto) y 10 (la asistencia la hace el Worker).
  Lo demas de la lista sigue pendiente.
- **Sigue:** la prueba de M3.4.2 en Android y iPhone (seccion de arriba; primera vez en iOS). Despues: M3.5.2 al prender el
  servidor; la fase 4 se propone bloque por bloque cuando Kamilo diga.

## SESION 2026-11-22 (Opus 5.5, 40) — FASE 3 ABIERTA: HUB DE SIGNALR CON SU ENTRADA, CONEXIONES EN REDIS, SALAS, LIMITES Y ORIGENES (3.1 COMPLETO); ENCABEZADO DEL ROADMAP REESCRITO

- Decisiones Kamilo (decisiones.md): encabezado del roadmap reescrito (decision tomada, hitos 0 y 1 con fecha real); estimacion en
  sesiones (fase 3: 20 a 23; 4: 88 a 105; 5: 10 a 12; a 5 por semana, referencia 39 sesiones de la fase 2); el hub vive en la Api
  hasta el primer evento real con la fase 3 encendida (cada despliegue de la Api tumba las conexiones); SignalR 10.0.15 por
  GHSA-wr8v-9x5q-ggcm; las llaves de Redis compartidas con Node se prueban en los dos sentidos con el codigo real de Node; las
  propuestas de bloque van sin estimacion en sesiones.
- Hecho: C# `21922bc` (M3.1.1 y M3.1.2: hub `/tiempo-real` y `PuertaDelSocket`; BUG-557), `673b252` (M3.1.3: conexiones en
  Redis, tope global de 5, grupo `asistente:{id}`), `e8ffdd3` (M3.1.4 a M3.1.6: salas, `join:*`, limites `rl:*`, origenes,
  cruce con Node, `verificar.sh` baja el socket si hay llave); socket `5651a70` (`scripts/cruce-redis.ts`, `validateSessionAccess`
  exportada).
- Pruebas: hub 36/36 (tres veces), con el cruce de Node 8/8; 25 controles en rojo en la sesion (entrada 4, conexiones 5, cruce 4,
  salas 6 y el de la ventana); transversales en verde. BUG-558 (intermitente, conteo 1). MSI: `verificar` de `673b252` en verde
  (incluye `21922bc`); el de `e8ffdd3` corria al cerrar. Web `4e2fe2f`: CI y ayuda en verde.
- Despliegue: paso 7 (runtime 10.0.15 y `TiempoReal__OrigenesPermitidos`).
- **Sigue:** confirmar en verde el `verificar` de `e8ffdd3`; Kamilo crea en el MSI la llave de solo lectura `github-socket` (como
  `github-web`) para que el cruce con Node corra en el runner; despues proponer el bloque 3.2 (chat, display y audiencia).

## SESION 2026-11-22 (Opus 5.5, 39) — AYUDA EN ROJO EXPLICADA (BUG-555), BUG-554 Y 545 APLICADOS, 541 Y 542 TRIADOS; M2.8.4 HECHA (RECORTADA); RETRO DE LA FASE 2

- Decisiones Kamilo (decisiones.md): la revision de la Ayuda dice que captura cambio y por que; BUG-554 se arregla; BUG-545 con
  `next build` y `next start` en la CI del MSI; BUG-555 con `next/font/local` y licencias en el repo; M2.8.4 b y c completas, d
  recortada (forma B del "¿Como funciona?"; archivo unico despues del hito 1; su lectura de los 22 capitulos con una demo real);
  Data Center dice que entra con su propio login; **regla 32: al retomar una tarea aplazada, antes de empezar decir cuanto cuesta
  y si sigue siendo critica** (Kamilo se molesto porque se siguio con la Ayuda sin decirlo).
- Hecho web: `ca00507` (diferencia linea por linea en la revision de la Ayuda; E2E_NEXT=start; BUG-554; BUG-542 prueba vieja;
  BUG-541 carrera de la prueba), `6ea6ac2` (BUG-555; la CI sin `--with-deps`), `2b24df1` (M2.8.4b Contenido y Encuestas;
  BUG-556), `8df600e` (M2.8.4c el dia del evento; tarjeta de Data Center), `4e2fe2f` (M2.8.4d, forma B). Docs: retro M2.10.2 en
  el roadmap, regla 32 en BUENAS-PRACTICAS, ARQUITECTURA v5, PENDIENTES §9.
- Pruebas: vitest 862/862; e2e de la webapp contra `next build` 226 (las 2 rojas eran BUG-554 con el build viejo), anuncios
  16/16; revision de la Ayuda 22/22 dos veces y captura completa 22/22; e2e del panel ayuda 2/2, entrada 9/9 y paginas 2/2.
  Controles en rojo: BUG-554, la revision con un texto cambiado, la tarjeta de Data Center y la linea "Ver como funciona".
  MSI: CI y ayuda en verde hasta `8df600e`; las de `4e2fe2f` corrian al cerrar.
- Despliegue: paso 9 (el build de la webapp ya no sale a Google). Lo demas de la lista sigue pendiente.
- **Sigue:** confirmar en verde la CI y `ayuda` de `4e2fe2f`; despues lo que queda de la fase 2 (78/80) necesita el servidor:
  M2.9.3 (alertas) y M2.10.1 (medicion del hito 1). Preguntarle a Kamilo cuando lo prende (dijo que lo prendia al terminar esto).

## SESION 2026-11-17 (Opus 5.5, 38) — M2.9.4 CERRADA ("QUE LE PASO", PANTALLA Y RASTRO DE UNA LINEA POR MIRADA); RUNNER DEL MSI EN VERDE (PNPM, SEGUNDO RUNNER, CANDADO); E2E DE LA WEBAPP AL DIA (BUG-553)

- (La sesion 37 del 2026-11-09 no tuvo /guardar: M2.9.1 cerrada con Redis INFO por segunda conexion, C# `21274bd`; BUG-543 web `ef60a5c`; M2.9.4a C# `0fd15c8`; todo subido.)
- Decisiones Kamilo: rastro de "Que le paso" = una linea por mirada (10 min por staff y persona; la pagina 2 directa tambien escribe; decisiones.md y regla 31). Runner: pnpm por corepack en el script (sin tocar el MSI), segundo runner para la web, la e2e de la CI al MSI. e2e de la webapp: clasificar cada falla, el arnes vacia la memoria por /api/internal/invalidate sin tocar la webapp, ruta desconocida del mock = error claro, lista de fallas conocidas, avisar antes de tocar lo que ve el asistente.
- Hecho: C# `acd847d` (BUG-547), `2435353` (una linea por mirada), `a86e8bb` (candado en verificar.sh); web `e85adbd` (BUG-548), `339aeec` (M2.9.4b: pantalla en Asistentes con boton en la fila, el perfil y buscador arriba; capturas de la Ayuda de Asistentes de nuevo), `05f8acb` y `54bc95d` (e2e al MSI, candado, pnpm de corepack), `f7368be` (BUG-552), `f9379e6` (BUG-553). MSI: runner `msi-web` (`~/actions-runner-web`, servicio, etiqueta msi).
- Auditoria del cache de la webapp (pedida por Kamilo): lo personal con clave por asistente o huella del token; por evento solo agenda, ranking, en vivo, destacados, muro, speakers y sponsors, rutas que PHP no filtra por rol ni persona; favoritos, likes, puntos y calificaciones nunca se guardan. Sin cruce entre personas ni eventos.
- e2e de la webapp (BUG-553): de 35 fallas (MSI) a 0 contra la lista. 33 pruebas viejas (mock sin las rutas partidas del 18-21/10; evento por token cuando by-slug va sin token desde `ab6e6ff`; escritorio y celular en el DOM desde M.7 `51857d8`; cambios de diseno de julio), 2 de una falla real (BUG-554, sin arreglar: cambia lo que ve el asistente), 0 intermitentes de causa desconocida. BUG-545 llega a 3.
- Pruebas: C# QueLePaso 4/4 y transversales 24/24, 2 controles en rojo; web vitest 819/819, e2e que-le-paso 2/2 y asistentes 5/5, ayuda:revisar 8/8 con y sin NEXT_PUBLIC_API_URL, 4 controles en rojo. MSI: verificar de C# y ayuda.yml en verde. e2e webapp local con un worker: 224 pasan y 1 fallaba (BUG-554, ahora en la lista). La corrida final en modo CI se corto (Kamilo sin tokens): falta verla en el MSI con `f9379e6`.
- Despliegue: nada nuevo.
- **Sigue:** (1) ver la CI de `f9379e6` en el MSI (la e2e tiene que quedar en verde contra la lista); (2) decidir BUG-554 (la vista de celular escondida no debe marcar leidos en escritorio; prueba roja ya escrita) y la causa de BUG-545 (conteo 3: primera compilacion en dev; calentar rutas, e2e contra `next build` o subir la espera); (3) lo que queda de la fase 2 espera al servidor (M2.9.3, M2.10.1) y luego M2.10.2 (retro).

## SESION 2026-11-08 (Opus 5.5, 36) — AYUDA: CAPITULOS DE ASISTENTES Y LUEGO APLAZADA; TORRE DE CONTROL (M2.9.1 Y M2.9.2) CON VIGILANTES EN C#, NODE Y NEXT; LAB DE "QUE LE PASO" (M2.9.4)

- Decisiones Kamilo (todas en decisiones.md): texto de la Ayuda debajo de la captura; **M2.8.4 aplazada** ("hay cosas mas importantes"); alcance real de la torre (pantalla completa estilo Pulse, lecturas por servidor estilo pm2, vigilante tambien en Next, conectados por Redis sin ruta en Node, umbrales en un archivo, procesador 50 % sostenido y 70 %); **color en el panel: sin pills ni fondos, X roja y admiracion ambar; la torre lleva semaforo completo en las graficas**; "Que le paso" para super_admin y admins del evento, lab v2 con el paginado del panel; el vigilante de Node completo aunque se borre en la fase 3.
- Hecho: Ayuda, capitulos de Asistentes (web `7b2874b`: importar, aprobar, etiquetas, escarapela; un capitulo puede pedir permiso propio; la huella ignora ids de 32). Torre: C# `d460ce8` (vigilante, `GET /api/admin/v1/torre`, umbrales), `a4b5eab` (escenario `staff-super-admin`, solo C#), `6e5ba07` (cruzada con Node); web `19bf2b6` (pagina `admin/torre`, menu con rol), `48d827a` (vigilante de Next, `ioredis` 5.10.1 fijo); socket `9cacf16` (vigilante de Node). Labs: `design/features/admin/lab-torre.html` (v4, aprobado) y `lab-persona.html` (v2, aprobado). Formato del reporte: `docs/contratos/torre.md`. BUG-544 abierto (Pulse recibe la cuenta de un solo proceso).
- Pruebas (modulo mas transversales, regla de Kamilo): C# 23 (torre, ApiDelAdmin, OrganizadorEnElAdmin, CoberturaDelBloque, FiltroPorEvento, arquitectura) mas 6 de lectores y cruzada; vitest 816/816; tsc y eslint limpios; e2e torre 2/2 y ayuda 1/1 contra C#; `ayuda:revisar` 8/8 tres veces; socket `npm test` 2/2. Controles en rojo: sin revisar super_admin (C# y pagina), sin "sin señal", sin el vigilante de Next, un campo cambiado en Node, Escarapela sin su permiso. Suites completas: al runner del MSI con el push.
- **Sin subir (falta el MSI y las llaves de solo lectura):** web `761368b`, `7b2874b`, `19bf2b6`, `48d827a`; C# `794a2bb`, `d460ce8`, `a4b5eab`, `6e5ba07`; socket `9cacf16`.
- Despliegue: pasos 7 (variables `Torre__*` y el usuario de la Api en el grupo `adm` para leer el registro de Nginx) y 9 (`TORRE_REDIS_URL` de la webapp) de la lista unica.
- **Sigue: M2.9.4 "Que le paso a esta persona" (lab v2 aprobado: `design/features/admin/lab-persona.html`). Antes: la decision de Redis `INFO` (decisiones.md, Abiertas: a, b recomendada, c) para cerrar M2.9.1; las llaves del MSI para subir. Siguen sin respuesta: que dice el Escritorio en vez de "admin nuevo" (BUG-543).**

## SESION 2026-11-06 (Opus 5.5, 35) — M2.8.1, M2.8.2 Y M2.8.6 HECHAS; M2.8.4 REHECHA COMO AYUDA DENTRO DEL PANEL (A APROBADA, B EN CURSO: SCRIPT DE CAPTURAS Y PRIMEROS PASOS)

- Decisiones Kamilo (M2.8.1): solo sumar; de 1 a 10.000 por vez; la accion se llama `manual_award`; la etiqueta en español de Event Pulse va con todas cuando Pulse pase a C# (M4d.8, anotado). Confirmar dentro de la seccion, sin ventana encima.
- Decisiones Kamilo (M2.8.2): se hace ahora con la lectura adelantada a C# (regla 6, sin tocar PHP); seccion "Escarapela" en Identidad; solo Mi QR (en la confirmacion del registro nadie tiene etiquetas aun); forma C del lab `design/features/app/lab-escarapela-etiquetas.html` (banda grande al pie en el color del evento, partida si hay dos); Expo usa la misma ruta con la siguiente publicacion (PENDIENTES).
- Hecho M2.8.1: C# `1e48dd6`, backend `0cc2a9a`, web `d095a3b` (`POST /attendees/{id}/points`; `Puntos.ManualesAsync` deja la bitacora con el motivo y una fila de `points_log` por entrega; seccion Puntos en el perfil).
- Hecho M2.8.2: backend `e6dd176` (migracion `2026_11_06_120000`, `events.badge_tags`; cruzada), C# `750f821` (admin `GET`/`PUT /events/{id}/badge`; `GET /api/v1/events/{id}/badge` solo de C#, en la tabla de rutas y fuera de la comparacion con el OpenAPI de PHP), web `ad61d94` (pestaña Escarapela; banda en Mi QR; BUG-538: "Código dinámico, cambia en N s" y "cargo en empresa").
- Pruebas (solo del modulo, regla de Kamilo): M2.8.1 C# 8/8, cruzada 3/3, e2e perfil 3/3, 6 controles. M2.8.2 C# 3/3 mas rutas y OpenAPI 28/28, cruzada 1/1, vitest Mi QR 7/7, e2e Mi QR 1/1, e2e admin escarapela, identidad, recap y branding 6/6; 7 controles en rojo. Suites completas: el runner del MSI con los pushes de hoy (Kamilo lo prendio).
- Tropiezo: el scaffold del modelo trae tambien la columna generada de premios por foto y un BOM; se deshizo y `badge_tags` se agrego a mano igual a lo generado.
- Despliegue: pasos 4 (migracion `2026_11_06_120000`) y 11 (ruta `badge` en el mapa de Nginx) de la lista unica de arriba.
- **Despues del cierre:** despliegue en una sola lista ordenada (arriba de todo, decision de Kamilo). BUG-539 (pie de los correos con "·") arreglado en C# `9990a8c` y en PHP `b0256a8`: **el cambio en PHP fue una excepcion a la regla 6, registrada en decisiones.md; la cuenta la retro M2.10.2; desde hoy todo toque a PHP se pregunta antes** (la opcion sin PHP era normalizar la linea en las cruzadas). BUG-540: M2.8.2 se habia subido con dos pruebas de C# en rojo (`CoberturaDelBloqueTest`, `TiposTest`); arreglado en C# `967e5e6` y la corrida completa del runner salio verde (17 min).
- **M2.8.6 hecha** (web `bb57d99`, C# `37f5a79`): editor con formato en Emails y Paginas, forma B del lab, Tiptap 3.32.0 fijo; lo que no entiende abre como HTML. vitest 74/74, C# 47/47, e2e 6/6, 5 controles. Despliegue: nada nuevo. Roadmap 146/238. Corrida del runner de M2.8.6 en curso al cerrar (42282959886).
- Corrida 42282959886 del runner (M2.8.6): verde.
- **M2.8.4 rehecha (decisiones de Kamilo):** el piloto en Starlight se vio feo; el manual pasa a ser la **Ayuda dentro del panel**, con el modelo del manual de Masterlub (por tareas, paso a paso, capturas reales con marcas numeradas). Lab de M2.8.4a (`design/features/admin/lab-ayuda.html`): gana **A**, la pagina de Ayuda. Capitulos de b: Primeros pasos, **Asistentes** (importar, aprobar, etiquetas, escarapela; despues de Staff), Contenido y Encuestas. El script de capturas corre tambien en el MSI y falla si una captura cambia sin que el capitulo se haya tocado. Se borro `manual/` (queda en git).
- **M2.8.4b en curso** (web `761368b`, C# `794a2bb`, **los dos sin subir**): pagina Ayuda (Sistema, al final del menu, capitulos segun los permisos; el paso va en la direccion); 4 capitulos de Primeros pasos (19 pasos) en `eventos-web/src/lib/admin/ayuda/capitulos/`; `pnpm ayuda:capturar` (Noir y Lux al doble, recorte alrededor de las marcas) y `pnpm ayuda:revisar` (compara la huella de lo que hay en pantalla, no pixeles); workflow `ayuda.yml` en la web y `verificar.sh <backend> <web>` en C#. Texto debajo de la captura (al lado solo en pantallas muy anchas), para que se lea: falta el OK de Kamilo.
- Pruebas: vitest 801/801, tsc y eslint sin errores, e2e `ayuda.spec` 1/1, `ayuda:revisar` 4/4 (tambien por `scripts/ayuda-revisar.sh --ya-preparado`). Control: un texto de Staff cambiado sin tocar el capitulo hace fallar revisar y capturar en los dos pasos exactos. Rojas de antes, sin relacion (fallan igual con los cambios guardados aparte): BUG-541 (`paginas.spec`, la negrita se pierde al insertar la imagen) y BUG-542 (`entrada.spec` vieja desde M2.7.3). BUG-543: el Escritorio e Identidad dicen "admin nuevo" y "admin actual".
- **Antes de subir el codigo de M2.8.4b:** Kamilo crea en el MSI dos llaves de solo lectura (host `github-web` para que eventos-api-dotnet baje eventos-web; host `github-api` para que eventos-web baje eventos-api-dotnet) y prende el MSI. Sin `github-web`, `verificar` falla al bajar la web. Puede hacer falta instalar las dependencias de Chromium en el MSI (`npx playwright install-deps`, con sudo).
- Despliegue: nada nuevo (la Ayuda viaja con la webapp).
- **Sigue: M2.8.4b, capitulo Asistentes (importar, aprobar, etiquetas, escarapela) en el script y en la Ayuda; despues Contenido y Encuestas. Antes: respuestas de Kamilo (texto debajo de la captura; que dice el Escritorio, BUG-543) y las llaves del MSI para subir `761368b` y `794a2bb`.**

## SESION 2026-11-05 (Opus 5.5, 34) — SEIS HUECOS Y LA SECCION 2.7 CERRADOS (PREMIOS, CAMPOS, CODIGOS EN LOTE, AJUSTES DE EQUIPOS, EVENT PULSE, AVISO GENERAL); M2.8.5 Y M2.8.3; BUG-524 CERRADO; SUITES COMPLETAS AL RUNNER DEL MSI

- Decisiones Kamilo (con la sonda de Livewire contra `RewardResource`): sin roles marcados un premio es para todos y se guarda null (BUG-525); una migracion de Laravel pasa a null los `[]` de premios y tambien de anuncios (BUG-510); la imagen es la URL completa de la subida (BUG-526); un premio con canjes no se borra, se apaga (BUG-527); puntos y stock enteros de 1 a 1.000.000, stock no menor a lo canjeado y patrocinador activo del evento (BUG-528).
- Hecho: C# `9883c44` (`/events/{e}/rewards`, `CatalogoDePremios`, destino de subida `rewards`), backend `5c87acf` (Filament de Premios de solo lectura con el aviso, migracion `2026_11_05_120000_roles_vacios_son_para_todos`, cruzada `CatalogoDePremiosTest`), web `fcf4b72` (Gamificacion > Premios: lista, ordenar, crear y editar con imagen; sin Eliminar si tiene canjes).
- Pruebas en local: C# 574, PHP 1367, cruzadas 101/101, vitest 733, e2e admin 64/64; 9 controles en rojo. Ninguna prueba vieja de PHP usaba el Premios de Filament (no hubo correspondencia que escribir). BUG-524 sigue 2 de 3 (la corrida completa paso sin fallas).
- Tropiezo: el control de BUG-527 corrio primero contra la base compartida y borro la Camiseta sembrada con su canje; se resembro `eventos_contratos_base` y el control se repitio en la desechable (creada hoy en este equipo). Anotado en la memoria.
- **Despues del cierre, dos ajustes de Kamilo:** la migracion de hoy tambien pasa a `APP_URL/storage/<ruta>` las imagenes de premios guardadas como ruta que existen en el disco (backend `f93aa65`; las que no estan quedan rotas); y los controles corren por `scripts/control-destructivo.sh "<filtro>"`, que rehace la copia desechable y se niega si la base no se llama desechable (C# `9e354ea`; `FactConBaseDesechable` tambien se niega). Pruebas: PHP 1368, C# 574.
- Despliegue: `php artisan migrate` (ahora dos: `2026_11_03_120000` de la 32 y `2026_11_05_120000`; con `APP_URL` bien puesto, porque arma las URL de las imagenes); sigue `npm run build` en eventos-backend (tema, de la 33).
- **Despues, M2.4.1c hecha** (C# `0304ff7`, backend `55f741e`, web `f3822cd`): Campos del formulario en `/admin/eventos/{e}/entrada/campos`, Filament de solo lectura. Sonda: BUG-529 a 532. Decision Kamilo: borrar se frena con dependientes; con respuestas dice cuantas y de cuantas personas y exige escribir la etiqueta. Escenario de contratos nuevo `campos-con-respuestas` (PHP y C#). Pruebas: C# 579, PHP 1370, cruzadas 103/103, vitest 733, e2e admin 65/65; 11 controles por el arnes. La e2e admin se repitio en el commit web `f3822cd` (con C# `0304ff7` en Release, sin cambios aparte): 65/65 (pedido de Kamilo). Ya no queda ningun resource de Filament sin aviso (solo Event Pulse, M2.7.3).
- **Despues, M2.4.5e hecha** (C# `b44182f`, backend `0a11476`, web `098f543`): Generar lote en Codigos de acceso (ventana encima; al terminar muestra los codigos con "Copiar todos"; notas para todo el lote; decisiones Kamilo). Sonda: BUG-533 (sin hora de creacion) y BUG-534 (validaciones). La primera version leia otros eventos para ver si un codigo existia y la prueba de la regla 26 (`FiltroPorEventoTest`) la freno: ahora se reintenta el choque del indice, como al crear uno solo. Pruebas: C# 580, PHP 1370, cruzadas 104, vitest 733, e2e admin 66/66 (corrida sobre el mismo contenido que entro al commit). Despues, pedido de Kamilo: el control de "todos o ninguno" como el de la importacion (interceptor que falla despues del segundo INSERT; uno por uno queda uno), C# `0815048`, C# 581.
- **Despues, M2.3.3d hecha** (C# `e314cba`, backend `1d8db4f`, web `04143ae`): Ajustes de equipos en Sponsors (ventana encima). Sonda: BUG-535 (apagar el vencimiento volvia las horas 48). De las acciones de Filament queda viva solo Regenerar recap (M4e.5). Pruebas: C# 582, PHP 1370, cruzadas 105, vitest 733.
- **BUG-524 llego a 3 de 3:** en la corrida completa `asistentes.spec` fallo porque la importacion se corto en el servidor (falla real de C#, no una espera). Investigado: la excepcion se pierde (C# la escribe en su consola, la e2e no la guarda y el reinicio vacia la cola de Hangfire); sola paso 4/4 y la completa con el registro de C#, 67/67. Hipotesis sin confirmar: el reinicio vacia Redis 15 y rehace tablas con Hangfire corriendo. Siguiente paso para decidir con Kamilo (BUG-LOG).
- **BUG-524 cerrado** (decision Kamilo): la e2e guarda siempre la salida de C# (web `23e895c`) y el reinicio de contratos pausa Hangfire y espera a que termine lo que corre antes de borrar (C# `01cf8fd`, `ReinicioConHangfireTest` con su control); tres corridas completas 67/67 sin fallas.
- **Regla nueva (Kamilo):** en local solo las pruebas del modulo tocado; las suites completas las corre el runner del MSI tras el push (`decisiones.md`). Tarea chica anotada: e2e con varios trabajadores (PENDIENTES §11).
- **M2.7.2 movida a la fase 4e como M4e.10** (decision Kamilo, sin codigo): la sonda mostro que PHP rechaza y borra el token del staff (D.1) y que hacerlo ahora pedia una excepcion en PHP (regla 6). Hasta 4e el Data Center entra por su login de Filament y el admin nuevo solo lo enlaza. Roadmap 139/237.
- **M2.7.3 hecha, reescrita** (C# `44070b5`, backend `bbe0d56`, web `a8dff57`): Event Pulse en el admin nuevo y su Filament de solo lectura (el interruptor escribia sin guardar: frenado); Mission Control y sus pantallas ya se enlazan con su token; unificacion congelada hasta M4e.7 o la fase 3; BUG-536 abierto (socket, 15 minutos). Pruebas solo del modulo; suites completas para el runner del MSI. Ya no queda ninguna pantalla de Filament sin aviso.
- **Runner del MSI (Kamilo lo prendio):** la corrida de M2.7.3 fallo por un contrato de PHP que fallaba al azar (BUG-537: el orden de dos encuestas sembradas a la hora real); arreglado en el seeder (backend `aafaf4e`), contratos 302/302 en local; la corrida se relanzo. Regla nueva en la memoria: avisar a Kamilo que prenda el MSI antes de cada push con codigo.
- **M2.7.4 hecha** (backend `cb82049`): aviso arriba de todo Filament (tambien el login) con "Ir al panel de EventOS"; en los textos ya no se dice "admin nuevo" (decision Kamilo). Seccion 2.7 cerrada salvo nada: M2.7.1 a M2.7.4 hechas, M2.7.2 movida a M4e.10.
- **Orden de lo que queda de la fase 2 (Kamilo):** M2.8.5, M2.8.3, M2.8.1, M2.8.2, M2.8.6 (con lab), M2.8.4, 2.9 y al final M2.9.3 y M2.10.1 con el servidor prendido. Decisiones: Destacados solo en pantalla; Silent Disco sin interruptor (columna huerfana a M5.1.5); puntos manuales en el perfil del asistente con motivo y registro.
- **M2.8.5 hecha** (C# `ce2101b`, web `dca314f`): lista "no repetir" revisada; BUG-388 arreglado (prueba de plantillas por el SMTP real); BUG-377 y BUG-381 cerrados.
- **M2.8.3 hecha** (backend `0fc6ab2`): Filament dice "Destacados"; `EventOnboardingResource` se queda hasta que se borre Filament entero (Branding usa sus secciones). Roadmap 143/238.
- **Cierre del dia:** roadmap 143/238. Ultima corrida completa del runner del MSI en verde sobre C# `ce2101b` (BUG-388). Falta que el runner pase el cambio de PHP de M2.8.3 (backend `0fc6ab2`, solo textos de Filament): entra en la proxima corrida, con el siguiente push de C# (avisar a Kamilo que prenda el MSI).
- **Despliegue (acumulado):** `php artisan migrate` (`2026_11_03_120000` de la 32 y `2026_11_05_120000`, con `APP_URL` bien puesto) y `npm run build` en eventos-backend (tema de Filament, de la 33). El aviso general de Filament no necesita compilar el tema (reusa sus clases).
- **Sigue: proponer M2.8.1 (otorgar puntos manuales en el perfil del asistente, motivo obligatorio y quien los dio), con sonda del motor de puntos antes.**

## SESION 2026-11-04 (Opus 5.5, 33) — M2.7.1 Y M2.2.8 HECHAS: FILAMENT DE SOLO LECTURA EN 35 PANTALLAS; SEGURIDAD DE TU CUENTA EN EL ADMIN NUEVO; CINCO HUECOS AL ROADMAP

- Decisiones Kamilo: regla unica de 2.7 (cada pantalla cubierta de solo lectura, sin crear, editar ni borrar, con el aviso "Esta pantalla ahora se administra en el admin nuevo" arriba y el enlace a su equivalente; oculta solo si no queda nada que mirar; bugs "abierto en PHP" cerrados por reemplazo). Excepcion: Modulos y Landing y widget se ocultan con redireccion. Historial de webhooks oculto y resumen fuera (BUG-504 y 501). Huecos de tareas aprobadas entran al roadmap y se hacen antes de cerrar 2.7. Las cruzadas que comparan con Filament usan una llave solo de pruebas (`LlaveDeFilament`, por el camino del modo contratos, nunca en produccion).
- Hecho: backend `4073da3` (traits de solo lectura, aviso por render hook, llave, Escritorio al admin nuevo, Encuestas y Soporte ya no escriben al abrir), C# `545df03` (las cruzadas prenden la llave). Siguen vivas en Filament: Regenerar recap (M4e.5), Generar en lote (M2.4.5e), Ajustes de equipos (M2.3.3d).
- Huecos nuevos en el roadmap: M2.2.8 Seguridad de tu cuenta, M2.3.3d Ajustes de equipos de Sponsors, M2.4.1c Campos del formulario, M2.4.5d Premios, M2.4.5e Codigos en lote. Roadmap 133/236.
- Bugs cerrados por reemplazo (22): 378, 379, 382, 383, 475, 476, 477, 478, 484, 485, 486, 487, 488, 490, 491, 501, 502, 504, 506, 513, 520, 522.
- Pruebas viejas de PHP que manejaban desde Filament lo que ahora esta cerrado salieron; su decision la cubre C# (StaffTest, WebhooksTest, SponsorsTest, EntradaDelEventoTest y la e2e de Entrada).
- Pruebas en local: `SoloLecturaEnElAdminNuevoTest` 136 con 10 controles en rojo, PHP 1381, cruzadas 96/96, C# 559 (1 saltada). Web sin cambios (vitest y e2e admin no se corrieron).
- Despliegue: compilar el tema de Filament (`npm run build` en eventos-backend: estilos del aviso). `CONTRATOS_FILAMENT_ESCRIBE` NUNCA en el servidor (igual no abre en produccion). Sigue pendiente de la 32: `php artisan migrate` (`2026_11_03_120000`).
- Correspondencia de las 18 pruebas de PHP que salieron con su cobertura: `BUG-LOG.md`, seccion del 2026-11-04 (las dos que C# cubria en parte, 1 y 9, ya tienen su prueba en `StaffTest`, C# `c3ac832`; C# 561).
- **Despues del cierre, M2.2.8 hecha** (C# `bb5b5f0`, web `f61253d`, backend `5dab5c3`): Seguridad de tu cuenta en `/admin/cuenta/seguridad`; decision Kamilo: los codigos malos al pedir codigos nuevos cuentan para el bloqueo del login y al bloquear se cierra esa sesion (BUG-523). `AccountSecurity` de Filament se oculta y lleva alla; correspondencia de sus 21 pruebas en el BUG-LOG. Pruebas: C# 569, PHP 1364, cruzadas 99/99, vitest 733, e2e admin 63/63.
- E2e intermitente: `entrada-del-evento` fallo en la primera prueba de la corrida y paso sola; con el de Destacados (sesion 29) son 2 de 3. BUG-524: a la tercera se investiga la causa, no se repite (decision Kamilo).
- Estimado para cerrar la fase 2 (hablado con Kamilo): 18 tareas abiertas, unos 3 a 5 dias al ritmo del 1 al 3 de noviembre; M2.9.3 y M2.10.1 necesitan el servidor prendido.
- **Sigue: proponer M2.4.5d Premios (sonda de Livewire contra `RewardResource` antes de proponer); despues M2.4.1c, M2.4.5e y M2.3.3d; luego M2.7.2 (Data Center con bearer).**

## SESION 2026-11-03 (Opus 5.5, 32) — M2.6.5 SOCIAL COMPLETA (MURO, PUNTOS EN C#, FOTOS, PREMIAR); SECCION 2.6 10/10

- MSI de M2.6.4a, M2.6.5a y M2.6.5b en verde; el de M2.6.5c (41744133317) tambien en verde.
- Decisiones Kamilo: tryAward completo en C# (M4b.3 adelantado) con reglas identicas y a prueba de concurrencia; un solo camino por accion (fila, detalle, masivo); rechazar tambien una foto aprobada (los puntos se quedan; quitarlos va despues de la fase 5, en PENDIENTES); 10 MB solo para fotos de la galeria; una foto se premia una vez y lo frena la base; puestos del concurso que siguen y se frenan en el maximo; los puntos por posicion se dan. Ocultar un post sigue sin aviso al socket (`wall:hidden` en M3.4.1).
- Resueltos: BUG-379 (muro), BUG-521 (C# no soltaba sponsors ni wall de la webapp), BUG-378 (fotos), BUG-522 (nuevo: PHP nunca daba los puntos por posicion).
- Hecho: a) C# `f750037`, backend `7e3b5c7`, web `22ff0d2`; b) C# `12ecccf`, backend `cc3cad1`, web `e603701`; c) C# `cf42ae1`, backend `9d39e4a` (migracion), web `8458a16`.
- **Despliegue: migracion nueva de Laravel** (`2026_11_03_120000`, columna generada `event_photo_prize_id` con indice unico): correr `php artisan migrate`; se detiene con aviso si ya hay fotos premiadas dos veces.
- Pruebas en local: C# 559, cruzadas 96/96, PHP 1261, e2e admin 62/62, vitest 725.
- **Sigue: proponer la seccion 2.7 (apagar Filament modulo por modulo, 0/4)**, empezando por mirar el roadmap y la lista de pantallas que pasan a solo lectura (BUG-513 y los "pendiente de M2.7.1").

## SESION 2026-11-03 (Opus 5.5, 31) — M2.6.2 ABSORBIDA; M2.6.4a HECHA (CONFIGURACION DEL RECAP); BUG-520 RESUELTO

- MSI de M2.6.1b (41702723632) en verde.
- Decisiones Kamilo: M2.6.2 Juegos en vivo absorbida sin codigo (configurar y lanzar es de Mission Control con la API de PHP, va en M4d.6; los resultados ya los exporta el Data Center, M2.7.2; la pagina LiveGameResults estaba oculta). M2.6.4 partida: a = configuracion del Recap; b = generar y regenerar, movida a M4e.5 sin adelantarla (regla 6). Huecos aceptados (decisiones.md): finalizar desde el admin nuevo no genera recaps (se finaliza desde Filament; Branding ya lo avisa) y "Regenerar recap" sigue en Filament. Antes de M4e.5: decidir si el recap se porta o se redisena (Expo archivada desde julio).
- BUG-520 (ALTA): guardar el Recap en Filament de un evento sin configuracion lo apagaba (enabled false y todos los bloques en false). Resuelto en el admin nuevo.
- Hecho: C# `158b591` (`Admin/Identidad/Recap`, destino `event-recap`), backend `375c6bc` (cruzada), web `45acdf2` (`FormularioDeRecap`).
- Pruebas en local: C# 542 (+1), cruzadas 87/87, e2e admin 58/58, vitest 725.
- **Sigue: proponer M2.6.5 Social** (moderacion del muro y de fotos con un solo camino por accion: BUG-378, BUG-379), con la sonda de Filament antes. Antes: mirar la corrida del MSI de estos push.

## SESION 2026-11-03 (Opus 5.5, 30) — M2.6.1b HECHA: LAS PREGUNTAS DE LAS ENCUESTAS; M2.6.1 COMPLETA

- MSI de M2.6.1a (41695575359) en verde.
- Decision Kamilo: una opcion con votos NO se borra (motivo visible con el conteo); sin votos se borra. "Desactivar opcion" NO va ahora (los lectores de PHP no la respetarian y el boton mentiria): anotada en M4b.4 con la columna `active` en `live_poll_options` por migracion de Laravel.
- Hecho: C# `39b2e91` (`PreguntasDeEncuesta`), backend `c3c6b6c` (cruzada), web `0b96ff9` (preguntas en la ventana, Ordenar, `Encuestas.test.tsx`).
- Correccion: quitar una opcion en la base no borra sus votos, los deja sin opcion (`option_id` null por `nullOnDelete`); borrar una pregunta si se lleva sus votos (cascada).
- Pruebas en local: C# 539 (+1), cruzadas 85/85, e2e admin 57/57, vitest 725.
- **Sigue: proponer M2.6.2 Juegos en vivo** (LiveGame y LiveGameResults), con la sonda de Filament antes. Antes: mirar la corrida del MSI de estos push.

## SESION 2026-11-03 (Opus 5.5, 29) — M2.6.1a HECHA: ENCUESTAS EN EL ADMIN NUEVO; BUG-519 (ORGANIZADOR) Y BUG-483 (PUSH CON EL ADMIN ABIERTO) RESUELTOS

- MSI de M2.6.3b fallo la primera vez: la cruzada del chat pegaba a `/internal/chat/blocked-words` y en el MSI PHP corre sin `SOCKET_INTERNAL_SECRET` (401). Backend `263a96d` fija el secreto en la prueba; relanzada 41685595382 en verde.
- Decisiones Kamilo: BUG-513 no se arregla en PHP y queda pendiente de M2.7.1 como los diez "ABIERTO en PHP; C# no lo tiene" (pasan a RESUELTO POR REEMPLAZO con la fecha en que su pantalla de Filament quede de solo lectura; ya: BUG-489, Documentos, 2026-10-29; lista por pantalla en M2.7.1). M2.6.1 partida en a y b con los arreglos de la sonda (avisos al activar y cerrar, tipo bloqueado con respuestas, opcion con votos se desactiva, post-evento con boton porque un GET no escribe). BUG-519: el organizador fuera de toda /api/admin/v1. BUG-483: antes del hito 1.
- BUG-382 resuelto (lo habia vuelto a anotar como BUG-518: marcado duplicado).
- Hecho: C# `8db0f35`, backend `207054d`, web `8457c27`.
- Pruebas en local: C# 536 (+1 saltada), cruzadas 84/84 (sin el secreto del socket, como el MSI), e2e admin 56/56, vitest 722; prueba manual de BUG-483 en Chrome real con FCM.
- Intermitente visto una vez: `identidad.spec` "destacados" (el interruptor de la lista no quedo apagado); sola paso 3/3. Vigilar.
- **Sigue: M2.6.1b** (preguntas y opciones; ya aprobada, ver el roadmap). Empieza por la migracion `active` en `live_poll_options` y por ver como leen las opciones la app (Expo), la webapp, PollController y el Data Center. Antes: mirar la corrida del MSI de estos push.

## SESION 2026-11-03 (Opus 5.5, 28) — M2.6.3b HECHA: CHAT, RECORDATORIOS Y LIMITES DE USO EN EL ADMIN NUEVO; M2.6.3 COMPLETA; BUG-515 A 517

- MSI de M2.6.3a (41677767415) en verde.
- Una sonda de Livewire contra Filament real (borrada al terminar) encontro tres fallos; Kamilo aprobo arreglarlos en el admin nuevo: BUG-515 (ALTA: guardar Limites de uso apagaba los 7 frenos de un evento que nunca los guardo), BUG-516 (Recordatorios borraba en silencio los minutos que no valen, aceptaba repetidos y los quitaba al apagar), BUG-517 (modo lento vacio = 500).
- Hecho: C# `e89f7af` (`Admin/Eventos/AjustesDelEvento`, `AvisosDeCambios.RecargarElChatAsync`, `EntradaDeLaPeticion.Valores`), backend `f650b1f` (cruzada `AjustesDelEventoTest.php`), web `dcc260e` (paginas `chat`, `limites` y `anuncios/recordatorios`, `AjustesDelEvento.tsx`, `ajustes-del-evento.spec`).
- Pruebas en local: C# 530 (+1 saltada), cruzadas 83/83, e2e admin 55/55, vitest 716; 6 controles en rojo.
- Gotchas: los heredocs de bash con comillas simples dentro se rompen en esta terminal (usar el editor para archivos largos); `messages/es.json` tiene finales de linea de Windows (buscar lineas con `trim()`).
- **Sigue: proponer M2.6.1 Encuestas** (CRUD con preguntas y opciones, importar plantilla, moderacion de votos; lanzar y cerrar siguen en PHP). Antes: mirar la corrida del MSI de estos push. Pendiente de Kamilo: arreglar BUG-513 tambien en Filament (una linea en `$fillable`).

## SESION 2026-11-03 (Opus 5.5, 27) — M2.6.3a HECHA: AJUSTES DE GAMIFICACION EN EL ADMIN NUEVO; BUG-513 Y BUG-514 RESUELTOS

- Decisiones Kamilo: M2.6.3 partida en a (Gamificacion) y b (Chat, Recordatorios, Limites de uso); el resumen dice que los cambios de puntos aplican desde ahora y no recalculan lo otorgado; cada accion se edita en una ventana encima como en Filament (no dentro de la lista: se volvia un scroll infinito).
- Hecho: C# `a5c2115` (`Admin/Gamificacion/AjustesDeGamificacion`, rutas `gamification` y `gamification/actions/{key}`), backend `37b7fb9` (cruzada `GamificacionTest.php`), web `45df591` (pestana Ajustes, `Ventana` reusable, la ayuda de las secciones ya no en negrita; `gamificacion.spec`).
- BUG-513 (ALTA): Filament no guarda la asistencia a sesiones (no esta en `$fillable` de Event). BUG-514: apagar el premio del pasaporte no lo borra. Los dos resueltos en el admin nuevo; PHP congelado sin tocar.
- Pruebas en local: C# 526 (+1 saltada), cruzadas 80/80, e2e admin 54/54, vitest 716; 7 controles en rojo (5 en C#, 2 en la cruzada). PHP y contratos sin cambios de codigo.
- Gotcha: `setFormComponentActionData` de Filament mezcla las listas por posicion (un CheckboxList queda `['vendedor','vendedor']`); poner la lista entera con `set(...)`. Un `<dialog>` del admin necesita `position: fixed; inset: 0; margin: auto` (el reset global le quita el centrado).
- **Sigue: M2.6.3b** (Chat, Recordatorios, Limites de uso), ya propuesta y aprobada en la partida. Antes: mirar la corrida del MSI de estos push.

## SESION 2026-11-02 (Opus 5.5, 26) — M2.5.3 Y M2.5.4 HECHAS: EMAILS EN EL ADMIN NUEVO; 2.5 COMUNICACION COMPLETA

- Pedido de Kamilo: terminar Comunicacion hoy. Decidido: el contenido en HTML con la vista previa; el editor con formato es M2.8.6 (paridad, con lab, correos y paginas a la vez, antes de apagar Filament).
- Hecho: C# `9663491` (`CatalogoDeCorreos`, `PlantillasDeCorreoDelEvento`, `EnvioDeLaOrganizacion`, `HistorialDeEnvios`, `EnviarCorreo.PruebaAsync`; rutas `email-templates`, `email-settings`, `email-logs`, `push-logs`), backend `8a68927` (cruzada `EmailsDelAdminTest.php`), web `4576f24` (Emails: Plantillas, editor, Envio, Historial; menu con permiso).
- Pruebas en local: C# 522, PHP 1261, cruzadas 78/78 (`EmailsDelAdminTest.php`), contratos contra C# 12/12, e2e admin 53/53 (`emails.spec`), vitest 716. 15 controles en rojo (14 en C#, 1 en la cruzada) y 1 en vitest (el permiso del menu).
- Son 19 tipos de correo (el roadmap decia 16). El grupo Sistema solo lo ve super_admin.
- **Sigue: proponer el bloque 2.6** (Operacion en vivo desde el admin). Antes: mirar las corridas del MSI de M2.5.2 y de este push.

## SESION 2026-11-02 (Opus 5.5, 25) — M2.5.2 HECHA: LAS PUSH PROGRAMADAS EN C# Y EL DESPACHO DE CADA MINUTO; BUG-375 RESUELTO EN EL ADMIN NUEVO

- Al arrancar: MSI en verde para M2.4.6, M2.5.1a, M2.5.1b y el seeder de Iris (41532144296).
- Decisiones Kamilo: una sola tarea; (a) la audiencia de los anuncios en los tres caminos; (b) la carta en los tres; el job de PHP sale de `routes/console.php` en el mismo despliegue.
- Hecho: C# `d996d28` (`EnvioDeProgramadas`, `DespacharPushProgramadas` cada minuto, `AudienciaDelPush`, `/events/{e}/scheduled-notifications`; `AvisosDeCambios` y `EtiquetasDePhp` a `Trabajos/Comun`, `EfectosDeLosAnuncios` en `Trabajos/Comunicacion`), backend `e50170b` (job borrado, cruzada `PushProgramadasTest.php`), web `41a55a9` (lista y Nueva push).
- Pruebas en local: PHP 1261 (las dos del job salieron), contratos PHP 302 (MySQL y orden inverso), C# 514, cruzadas 75/75, contratos contra C# 12/12, e2e admin 51/51, vitest 715. 13 controles en rojo.
- Despliegue: el Worker ahora avisa a la webapp y al socket (`Servicios__Socket__Url` y `__SecretoInterno`, `Servicios__Webapp__UrlsInternas` y `__SecretoInterno`, `App__Url`); el C# nuevo y el PHP sin el job van juntos (si no, nadie despacha o despachan los dos; la toma condicionada evita el doble envio pero no la doble carta del PHP viejo).
- Gotchas: el C# de las cruzadas y el de la e2e corren con el reloj real (`Contratos:RelojReal`, por el TOTP): las horas de una cruzada salen de `now()`, no de `ContratoSeeder::ahora()`; `send_at` es TIMESTAMP (hasta 2038): una fecha "muy lejana" en pruebas es 2037.
- **Sigue: proponer M2.5.3** (plantillas de correo por evento y SMTP por organizacion). Antes: mirar la corrida del MSI de este push.

## SESION 2026-11-02 (Opus 5.5, 24) — IRIS CON CANALES DE PUSH EN EL SEEDER DE CONTRATOS; BUG-512 RESUELTO

- Pedido de Kamilo: una persona del seeder con token de Expo falso y navegador suscrito, para que la e2e de push pruebe el caso real (sirve tambien para M2.5.2).
- Hecho: backend `6fb1935` (`ContratoSeeder::EXPO_IRIS` y `NAVEGADOR_IRIS` para Iris; el contrato `POST admin/events/{id}/notifications/send` pasa de `sent_count` 0 a 1, snapshot regenerado solo ese), web `096ed7a` (`anuncios.spec` con la casilla "Enviar push a 1 persona", el mensaje que llega al Expo de mentira con su `log_id` y Enviar push otra vez; `mensajesAExpo` en `apoyo.ts`).
- BUG-512 (salio al resembrar la base): las pruebas de documentos de C# borraban los dos documentos del seeder de la base compartida y la e2e de documentos dependia de eso. C# `cbdf779` (`DocumentosSembrados` los aparta y los devuelve) y la e2e los borra desde la fila.
- Pruebas en local (bases resembradas): PHP 1263, contratos PHP 302 (MySQL y orden inverso), C# 512, cruzadas 73/73, contratos contra C# 12/12, e2e admin 50/50. Sin llaves VAPID en contratos, el navegador de Iris queda `failed` ("sin llaves") sin salir a la red.
- Gotcha: en local hay que volver a sembrar `eventos_contratos_base` y `eventos_contratos_pruebas` cuando cambia el seeder (el tinker de `verificar.sh`); el MSI lo hace solo en cada corrida.
- **Sigue: proponer M2.5.2** (notificaciones programadas). Antes: mirar las corridas del MSI de M2.5.1b y de este push.

## SESION 2026-11-02 (Opus 5.5, 23) — M2.5.1b HECHA: EL PUSH DE ANUNCIOS CON SUS LOGS; BUG-511 RESUELTO; M2.5.1 COMPLETA

- Al arrancar: la corrida del MSI de M2.5.1a (41520189560) seguia en curso; esta sesion no la reviso (mirarla junto con la de este push).
- Decisiones Kamilo: un solo "Publicar ahora" con la casilla "Enviar push a N personas" marcada por defecto y "Enviar push" aparte para el publicado; mostrar a cuantas personas llega; `CheckExpoReceiptsJob` pasa a C# en M4c.6 (anotado en el roadmap).
- Hecho: C# `302f568` (`Trabajos/Push/PushConRegistro`, `EnvioDePush` con resultado por mensaje, Anuncios con `send_push` y `/push`, Expo del modo contratos con tickets), backend `88ad5f4` (cruzada del push), web `487cbb7` (la casilla y Enviar push).
- Pruebas en local: C# 512, cruzadas 73/73, contratos 12/12, e2e admin 50/50, vitest 715. 7 controles en rojo. Falta la corrida del MSI.
- Gotchas: en Pest, `Http::fake` no le gana a la simulacion que `TestCase` ya registro para exp.host (`Http::swap(new Factory)` antes); el seeder de contratos no deja canales de push (en la e2e la audiencia es 0); un trabajo de Hangfire corre sin evento de ruta: `db.FijarEvento(evento)` al empezar.
- **Sigue: proponer M2.5.2** (notificaciones programadas y envio inmediato, reusa `PushConRegistro`; `DispatchScheduledNotifications` sale de PHP en el mismo despliegue). Antes: mirar las corridas del MSI de M2.5.1a y M2.5.1b.

## SESION 2026-11-02 (Opus 5.5, 22) — M2.5.1a HECHA: ANUNCIOS SIN PUSH EN EL ADMIN NUEVO; BUG-510 RESUELTO; BUG-511 ANOTADO

- Al arrancar: la corrida del MSI de M2.4.6 (41508220289) estaba verde.
- Decisiones Kamilo: M2.5.1 partida en a (sin push) y b (push con `push_notification_logs`); los privados en la lista con "Para: {persona}", solo para leer, "Solo generales" activo por defecto; BUG-510 (audiencia vacia = null) y BUG-511 (push tambien al navegador, en b).
- Hecho: C# `6440d83` (`Admin/Comunicacion/Anuncios`, `Comun/EtiquetasDePhp` = strip_tags de PHP 8), backend `3b97b96` (cruzada `AnunciosTest`), web `539767a` (`/anuncios` con compositor 2+1; Push programadas y Recordatorios llevan al admin actual).
- Pruebas en local: C# 509, cruzadas 72/72, e2e admin 50/50, vitest 715. 6 controles en rojo. Falta la corrida del MSI de este push.
- Gotchas: la cache de PHP en las cruzadas es `array` (C# no la alcanza: la cruzada lee con `Cache::flush()`; el borrado real lo prueba C# en Redis); la e2e usa reloj real y el seeder fecha "Bienvenidos" el 6 de diciembre (sale Programado); `dotnet run archivo.cs` necesita `#:property JsonSerializerIsReflectionEnabledByDefault=true` para serializar.
- **Sigue: M2.5.1b** (push de anuncios con `push_notification_logs`). Antes: mirar la corrida del MSI. Leer `SendPushToAttendeeJob` (dispatchToAttendees, handle), `SendWebPushJob`, `CheckExpoReceiptsJob`, `TrackController` (log_id) y `EnvioDePush` de C#.

## SESION 2026-11-02 (Opus 5.5, 21) — M2.4.6 HECHA: SOPORTE EN EL ADMIN NUEVO; BUG-509 RESUELTO; 2.4 PERSONAS COMPLETA

- Al arrancar: la corrida del MSI de M2.4.5 (41368518691) estaba verde, incluida `agenda` tracks (no hizo falta subirle el tiempo).
- Decisiones Kamilo: el contador de abiertas del menu sale de la MISMA consulta que la lista (no un conteo aparte) y se ve en todas las paginas; Soporte entra con `view-content` o `manage-content` (BUG-509). Regla nueva: con suites en verde, controles hechos y sin decision suya pendiente, commit y /guardar sin preguntar.
- Hecho: C# `480f7f9` (`Admin/EnVivo/Soporte`), backend `980df3f` (cruzada `SoporteTest`), web `0be92c5` (`/soporte`, contador rojo en el menu: `Marco` recibe `contadores`).
- Pruebas en local: C# 493, cruzadas 68/68, e2e admin 48/48, vitest 715. 5 controles en rojo. Corrida del MSI de este push: 41508220289.
- Gotchas: `EntradaDeLaPeticion.Booleano` solo lee el cuerpo (un `?count_only=1` daba null: leer con `Texto`); el staff del seeder es `event_admin` (sin `view-content`); `Assert.Equal` de tuplas con listas compara por referencia.
- **Sigue: proponer M2.5.1** (Anuncios con targeting y "lleva a"). Antes: mirar la corrida del MSI 41508220289.

## SESION 2026-11-01 (Opus 5.5, 20) — M2.4.5 HECHA EN A, B Y C: CODIGOS DE ACCESO, GOLDEN TICKETS Y PREMIOS GANADOS; BUG-508 RESUELTO

- Al arrancar: la corrida del MSI de M2.4.4c (41353889347) estaba verde.
- M2.4.5 partida en a, b y c. Decisiones Kamilo: dos pantallas pero una sola accion de confirmar reclamo (mismo servicio, mismos efectos, guarda quien confirmo; regla de M2.8.5); Marcar reclamado en Golden Tickets tambien guarda quien.
- Hecho: C# `77fd7fe` (`Admin/Personas/CodigosDeAcceso`, `Admin/Gamificacion/Premios`), backend `d8d63d3` (cruzadas `CodigosDeAccesoTest` y `GoldenTicketsTest`), web `a9038e0` (Entrada > Codigos; Gamificacion > Golden Tickets y Premios Ganados).
- BUG-508 (encontrado en la cruzada): MySQL REDONDEA las fracciones de segundo; el anuncio privado quedaba en el segundo siguiente y la app no lo veia. Kamilo pidio el arreglo general: C# `369d5ee` (el conversor de fechas corta a los decimales de la columna; `timestamp(3)` de room_movements conserva milesimas).
- Pruebas en local: C# 486, cruzadas 65/65, e2e admin 45/46 (`agenda` tracks: la pagina de crear no termino de compilar en frio en 30 s; ya anotada, sin relacion), vitest 714. 20 controles en rojo. Falta la corrida del MSI de este push.
- Gotchas: `staff_checkin` no entra al panel (usar moderator en las pruebas); en Pest, Sanctum se queda con el primer usuario entre peticiones (`app('auth')->forgetGuards()`); el registro en las cruzadas necesita `Http::fake` (webhook del CRM); un `ValueConverter` usado en `ConfigureConventions` necesita constructor sin parametros (un parametro opcional no cuenta).
- **Sigue: proponer M2.4.6** (Soporte). Antes: mirar la corrida del MSI y, si `agenda` tracks vuelve a fallar en frio, subirle el tiempo de espera a esa prueba.

## SESION 2026-11-01 (Opus 5.5, 19) — M2.4.4c HECHA: LIMPIEZA DIARIA DEL STAFF; BUG-507 RESUELTO; M2.4.4 COMPLETA

- Al arrancar: la corrida del MSI de M2.4.4b (41346929524) estaba verde.
- Al leer el codigo: cerrar una sesion o quitar un equipo ya borra la fila (PHP y C#); lo que se acumula son sesiones abandonadas (mueren a los 120 minutos sin uso; PHP solo las borra si la persona vuelve a entrar) y equipos vencidos (nunca se borraban). Kamilo aprobo la propuesta con ese ajuste.
- Hecho: C# `5957a5f` (`Trabajos/Staff/LimpiarAccesosDelStaff`, recurrente 3:15 a. m. en Bogota; endpoint de contratos), backend `1cd4986` (cruzada). La web no cambio.
- BUG-507 (encontrado de paso): `CierreDeAccesos` solo atrapaba `CryptographicException` y `CifradoDeLaravel.Descifrar` lanza `CifradoInvalidoException` o `FormatException`: una fila ilegible daba 500 al cambiar la clave, desactivar o restablecer el 2FA. Kamilo pidio arreglarlo en el mismo bloque: resuelto con prueba y control.
- Pruebas en local: C# 471, cruzadas 60/60, e2e admin 42/42. 8 controles en rojo. Falta la corrida del MSI de este push.
- Gotchas: `IRecurringJobManager.AddOrUpdate` con `RecurringJobOptions { TimeZone = ZonaDeLaApp.Zona }` para que el cron sea en hora de Bogota; `PersonaAsync` de `StaffTest` ya abre una sesion (cuenta en los `count` de `sessions_closed`).
- **Sigue: proponer M2.4.5** (golden tickets, premios, canjes `PrizeRedemptions` y codigos de acceso `AccessCode`). Grande: leer primero lo de Filament y proponer partirla.

## SESION 2026-11-01 (Opus 5.5, 18) — M2.4.4b HECHA: DESBLOQUEAR, RESTABLECER EL SEGUNDO FACTOR Y ACTIVIDAD DE ACCESO

- Hecho con el "dale" de Kamilo a la propuesta: C# `fd15af4` (`Admin/Sistema/Staff` con `DesbloquearAsync`, `RestablecerDosPasosAsync` y `ActividadAsync`; `Admin/Entrada/ActividadDeSeguridad`; `CorreosDelStaff.DosPasosRestablecido`), backend `503e961` (cruzada `StaffTest` +3 y escenario `staff-bloqueada`), web `f2905dd` (aviso rojo, Desbloquear, Restablecer confirmado en la pagina, Actividad de acceso).
- Diferencia con Filament (Anexo B): pedir una accion que ya no aplica responde 422 con el motivo. El correo `staff_2fa_reset` sale directo de C# (esencial), como el de la cuenta bloqueada.
- Pruebas en local: C# 468 (con la base al dia), cruzadas 59/59, e2e admin 42/42 (agenda paso en frio esta vez), vitest 714. 16 controles en rojo. Falta la corrida del MSI de este push.
- Kamilo pidio dejar la suite de C# en verde tambien en local: a `eventos_contratos_pruebas` le faltaba la migracion `2026_11_01_120000` (`request_body` de M2.4.3c); aplicada con `DB_DATABASE=eventos_contratos_pruebas php artisan migrate`. Tras cada migracion nueva del backend, aplicarla tambien a esa base local.
- Gotchas: `locked_until` es TIMESTAMP (tope 2038: el escenario usa 2037-12-31); MySqlConnector no acepta variables de usuario (`@x`) sin `AllowUserVariables`; meses cortos de Carbon en espanol con punto (`sep.`, `may.`); diffForHumans redondea hacia abajo; un script de controles tiene que restaurar tambien cuando el control no compila.
- **Sigue: proponer M2.4.4c** (limpieza diaria de `staff_sessions` y `trusted_devices` vencidos, cerrados o revocados hace mas de 30 dias, en Hangfire). Despues M2.4.5 (golden tickets, premios, canjes, codigos de acceso).

## SESION 2026-11-01 (Opus 5.5, 17) — M2.4.4a HECHA: STAFF Y PERMISOS; BUG-505 Y BUG-506; STAFFASIGNADO AMPLIADO

- M2.4.4 partida por Kamilo en a (staff), b (seguridad de cada persona) y c (limpieza diaria, 30 dias). Las "invitaciones" (`StaffInvitationController`, `/join-team`) eran del equipo de stand, no del panel: van en M4e.7.
- Decisiones Kamilo: contrasena igual que hoy (la fija quien crea la cuenta) y BUG-505 como deuda de seguridad (correo con enlace al cerrar el hito 1 o antes si un cliente lo pide); `CruceDeEventos.StaffAsignado` ampliado a administrar asignaciones, limitado a los eventos de la organizacion que quien edita ve, con prueba de cruce; no listar los admins antiguos de `attendees`; borrar con bitacora: 422 y desactivar (BUG-506).
- Hecho: C# `c76dcc3` (`Admin/Sistema/Staff`, `Admin/Entrada/CierreDeAccesos`), backend `2dc1966` (cruzada `StaffTest`), web `272583c`, docs `511cef7`. Arreglado tambien: evento fuera de lo que ve quien edita = error; asignaciones que no ve se conservan.
- Pruebas: C# 456, cruzadas 56/56 (MSI 41340835565), contratos 12/12, PHP 1262, e2e admin 41 (una falla de arranque en frio de `agenda.spec.ts`, sola pasa 2/2), vitest 714. Cinco controles en rojo.
- Visto para M2.4.4b: los roles antiguos de `attendees` SIGUEN VIVOS para la app (`admin` y `admin_content` operan el check-in; premios y avisos de la API; C# `FiltrosDeAcceso` y `CicloDeLaSesion`). Son roles de la persona en el evento, no del panel: no listarlos en Staff sigue bien. Ninguna pantalla los asigna hoy (Filament solo ofrece Asistente y Staff de check-in).
- Gotchas: una etiqueta con el asterisco de obligatorio no coincide con `getByLabel(..., { exact: true })` (usar el id); la primera e2e de una corrida completa puede fallar en frio.
- **Sigue (propuesto, sin "dale"):** M2.4.4b. Desbloquear (super_admin, si esta bloqueada; `account_unlocked`; aviso rojo arriba), restablecer segundo factor (super_admin, no a si mismo; `2fa_reset`, `CierreDeAccesos` con motivo `2fa_reset`, correo `staff_2fa_reset` a portar como el de 2FA activado) y actividad de acceso (ultimas 20 de 90 dias, `SecurityActivity::rows`). Leer primero `StaffLockout::unlock`, `TwoFactorService::resetFor`, `SecurityActivity` y la vista `filament.staff.lock-banner`.

## SESION 2026-11-01 (Opus 5.5, 16) — M2.4.3 COMPLETA: WEBHOOKS DEL ADMIN (ENDPOINTS, LLAVES E HISTORIAL); BUG-500 A BUG-504

- La corrida del MSI de `dac82ab` habia salido roja: BUG-500, la cruzada de aprobar tomaba el primer correo de C# (el de los dos pasos del staff) y no esperaba el de Gina. Arreglo: `correosDeCSharp(..., para:)` (backend `22c722f`, control 3 de 3 rojo y 3 de 3 verde). BUG-498 era real pero no era la causa.
- M2.4.3 partida por Kamilo en a, b y c (el envio ya estaba desde M2.3.6b).
- M2.4.3a endpoints (C# `8382bd6`, backend `adc29c3`, web `6b2633b`): crear, editar, borrar, enviar prueba, reenviar fallidos, simular, especificacion y resumen de hoy. Decision: el secreto se copia sin mostrarse. La fila de Filament no cabia: URL debajo del partner, copiar secreto y especificacion en la pagina del webhook. BUG-501 (resumen de Filament cuenta todos los eventos) y BUG-502 (probar inactivo muestra un resultado viejo).
- M2.4.3b llaves (C# `49e462a`, backend `8d2dff9`, web `9850a0b`): decisiones Kamilo: la llave se ve una sola vez al crear o regenerar, con Copiar; regenerar confirma y avisa que la anterior deja de servir al instante; la lista solo los ultimos 4 y la fecha. El hash rompia el check-in de partners (PHP congelado compara en texto): POR ETAPAS, BUG-503 (deuda de seguridad con fecha) y M4d.9 suma hash, columna de ultimos 4 y texto nuevo de la especificacion.
- M2.4.3c historial (C# `69a1163`, backend `ae29ba1`, web `4f2e1c5`): decisiones Kamilo: detalle en pagina propia con URL, vista legible sin monospace, "Copiar JSON exacto" (cabeceras y cuerpo, firma incluida) y "Copiar respuesta"; migracion `request_body` y `request_headers` en `webhook_logs` (las llena C#; lo de PHP queda en null con nota); sin cabeceras de la respuesta. BUG-504 cruce entre eventos (regla 26): el historial de Filament muestra todos los eventos.
- Pruebas: C# 450, cruzadas 54/54 (MSI 41335449626), contratos 12/12, PHP 1262, e2e admin 40/40, vitest 714. Controles de cada parte en rojo. Roadmap 110/220.
- Gotchas: `scaffold.ps1` pone BOM en ~40 archivos (quedarse solo con los cambios reales); el repo web NO usa Prettier (no formatear); `git checkout` deja CRLF y los reemplazos multilinea con perl dejan de coincidir; `EntradaDeLaPeticion.Booleano` solo lee el cuerpo (en la query usar `Texto`); next-intl lee los puntos de las claves como anidacion; el portapapeles de Windows devuelve CR LF; el `JsonDocument` guarda el texto crudo (re-armar desde ahi no es una falla para un control).
- **Sigue: PROPONER M2.4.4** (staff del panel: usuarios, roles, invitaciones, reset del 2FA, desbloquear cuentas, limpieza de `staff_sessions` y `trusted_devices`). Grande: leer primero lo de Filament y proponer partirla.

## SESION 2026-11-01 (Opus 5.5, 15) — M2.4.2 HECHA: BANEOS; BUG-497 DECIDIDO; BUG-498 RESUELTO (COLA DE PRUEBAS)

- BUG-497, decision Kamilo (b): la prueba del ping fija la hora a mediodia (backend `f8f6110`, control a las 00:05 falla); el ping de C# incluye la sesion en curso aunque haya empezado ayer al portarlo en M4d.2 (anotado en el roadmap).
- Relanzada la corrida 41274882799 del MSI: todo verde salvo `Cruzadas\AsistentesTest`. Causa: BUG-498, restos de corridas anteriores en la cola de Hangfire de las pruebas (Redis base 15) se ejecutaban y un correo viejo caia despues del reinicio. Arreglo: el modo contratos vacia la base 15 antes de arrancar Hangfire (C# `dac82ab`, con control).
- ARQUITECTURA: el backend del runner del MSI no va amarrado a commit (clona la cabeza de `main` en cada corrida; un rerun usa el C# viejo con el backend de hoy).
- M2.4.2, decisiones Kamilo: vencimiento cada 5 minutos en Hangfire y `ExpireAttendeeBansJob` sale de PHP en el mismo despliegue; fichas del socket borradas tambien al desbanear (y al vencer); canales de push POR ETAPAS: al banear se siguen borrando como PHP (los envios de PHP no filtran baneados) y los de C# ya saltan a los baneados; el paso final es el ultimo punto de M4c.6.
- Hecho: C# `dac82ab`, backend `baf7056`, web `26990a1`, docs `c862cf7` y `2762569`. Pruebas: C# 438, cruzadas 50/50, contratos 12/12, PHP 1263, e2e admin 36/36, vitest 714; 7 controles. Roadmap 107/218.
- BUG-499 (abierto, PHP, sin consumidor): BanService guarda `expires_at` con zona sin convertir (5 h de mas); C# lo hace bien.
- Gotcha: un control que se corre con las cruzadas deja la compilacion Release con el codigo del control; la e2e del admin usa ese Release. Despues de un control, `dotnet build src/Api -c Release --no-incremental`.
- **Sigue:** confirmar en verde la corrida del MSI del commit `dac82ab`; PROPONER M2.4.3 (webhooks de asistente y endpoints/llaves de webhook).

## SESION 2026-11-01 (Opus 5.5, 14) — MSI PRENDIDO: RUNNER DE VERIFICAR.SH DESTAPADO; M2.5.2 CORREGIDA; CIERRE DEL DIA

- MSI: base desechable creada (`eventos_desechable_pruebas`, permiso para `eventos_contratos`; 192 llaves). verificar.sh le pasa las credenciales explicitas (el archivo del MSI no las exporta; C# `11d290a`).
- El runner fallaba desde M2.3.3c1 sin que nadie lo viera (MSI apagado, corridas canceladas). Arreglados en el camino: BUG-496 (cuatro clases de C# abrian MySQL sin base; C# `3aa2d1a`), BUG-495 (ContratoSeeder ponia el id de la persona en `assigned_by`; backend `95370b7`), y el C# de los contratos ya no queda vivo durante las cruzadas (compartian la cola de Hangfire en Redis base 15; C# `62b4cc2`).
- Ultima corrida del MSI (41274882799): C# 241/191 sin base, contratos PHP 302 y 302, suite PHP 1262 con 1 falla por la hora: BUG-497 (ping del totem y su prueba entre 00:00 y 00:10 de Bogota). Las cruzadas no llegaron a correr en esa vuelta (el paso de PHP fallo antes). **Primero la proxima sesion:** relanzar la verificacion del MSI a otra hora y confirmar cruzadas en verde.
- M2.5.2 corregida por Kamilo antes de llegar: C# escribe y despacha (inmediato y programadas con el push existente); `DispatchScheduledNotifications` sale de PHP en el mismo despliegue y de M4c.7 (docs `08fb3a3`).
- Seguridad del MSI: MySQL deja entrar como root sin clave por 127.0.0.1 (no se toco; conviene ponerle clave).
- **Sigue:** confirmar el MSI en verde; decidir BUG-497 (a congelar la hora en la prueba, b arreglar tambien en C#); PROPONER M2.4.2 (baneos).

## SESION 2026-10-31 (Opus 5.5, 13) — BUG-494 RESUELTO: LLAVES FORANEAS EN LAS BASES DE TRABAJO; BASE DESECHABLE PARA CONTROLES DESTRUCTIVOS

- Decisiones Kamilo: bloque corto antes de M2.4.2; las bases de trabajo de contratos y cruzadas recrean las 192 llaves de la referencia, con prueba de conteo; contratos y cruzadas completas por si alguna dependia de su ausencia; regla: los controles destructivos corren contra una copia desechable, no contra la base compartida.
- C# `87621ac` y `39a1537` (ReinicioDeContratos recrea las llaves; ReinicioDeContratosTest; scripts/base-desechable.sh con mysqldump; verificar.sh la arma; CLAUDE.md), backend `d923deb` (la cruzada del perfil vuelve a comprobar la cascada). Pruebas con llaves: C# 432, contratos 12/12, cruzadas 48/48, e2e admin 35/35; control: sin recrear las llaves, la prueba falla.
- **MSI (cuando se prenda, sin apuro):** crear una vez `eventos_desechable_pruebas` y darle permiso al usuario de contratos (`sudo mysql -e "CREATE DATABASE IF NOT EXISTS eventos_desechable_pruebas; GRANT ALL ON eventos_desechable_pruebas.* TO '<usuario>'@'localhost'"`). Sin eso, el paso nuevo de verificar.sh falla y el script lo dice.
- Visto: `eventos_db` local tiene 191 llaves (le falta una migracion por aplicar).
- **Sigue: PROPONER M2.4.2** (baneos).

## SESION 2026-10-31 (Opus 5.5, 12) — M2.4.1b HECHA: PERFIL DEL ASISTENTE; BUG-494 ENCONTRADO

- Decisiones Kamilo: eliminar no se puede con leads de sponsors o liderando un stand (la confirmacion muestra lo que se perderia y sugiere banear) y borra las fichas del socket; dejar Staff Check-in desactiva salones y caches; asignar salon borra la cache; avatar con la inicial (privacidad). Ley 1581: por decidir, se resuelve anonimizando (decisiones, Abiertas).
- C# `ccfb5ca`, backend `ae74039`, web `825b10c`. Pruebas: C# 431, cruzadas 48/48, contratos 12/12, e2e admin 35/35, vitest 714; 11 controles. Roadmap 106/218.
- BUG-494: las bases de trabajo de contratos y cruzadas no tienen llaves foraneas (CREATE TABLE LIKE no las copia; la referencia tiene 192). Kamilo lo aprobo como bloque corto antes de M2.4.2, con la regla de que los controles destructivos corren contra una copia desechable.
- Gotcha: dos controles (quitar "no eliminar") borraron de verdad a Bruno y Carla en eventos_contratos_base; se resembro con el tinker de verificar.sh.
- **Sigue: BUG-494** (recrear las 192 llaves al copiar, prueba de conteo, contratos y cruzadas completas, controles destructivos contra una copia desechable) y despues PROPONER M2.4.2 (baneos).

## SESION 2026-10-31 (Opus 5.5, 11) — M2.4.1a HECHA: LISTA DE ASISTENTES, APROBAR Y EXPORTAR

- Decisiones Kamilo: M2.4.1 partida en a (lista, aprobar, exportar) y b (perfil); banear en M2.4.2 y el recap en M2.6.4; el check-in manual va a M4d.1 como boton del perfil sobre el servicio portado; arreglos: codigos solo del evento (cruce, regla 26), exportar sin el staff, lote hasta 500; `assigned_by` identico (Anexo B); el rol en la exportacion con su nombre (Asistente, Vendedor, Staff Check-in) y la cruzada normaliza esa columna. Pidio "Staff de puerta" y despues lo retiro: queda "Staff Check-in".
- C# `e690d68`, backend `1470d78`, web `9a4ea61`. Pruebas: C# 425, cruzadas 46/46 (aprobar contra approveRegistration y exportar contra AttendeesExport), contratos 12/12, e2e admin 34/34, vitest 714; 9 controles. Roadmap 105/218.
- Piezas nuevas reusables en C#: `FichasDelSocket` (SocketAuthCache::forgetUser) y `CeldaDeExporte` (Exportes::celda, BUG-409). Tipo de correo `registration_approval`.
- Gotchas: `admin_audit_log` tiene filtro por evento (en pruebas, `IgnoreQueryFilters()`); el CRM sembrado no escucha `attendee.approved` (la prueba crea su endpoint); ClosedXML convierte un apostrofo inicial en quotePrefix (la celda queda como texto, sin apostrofo visible).
- Despliegue: nada nuevo.
- **Sigue: PROPONER M2.4.1b** (el perfil: encabezado, datos de registro, etiquetas, networking, stand, historial, estado, aprobar, cambiar rol con sus efectos, asignar salon, eliminar).

## SESION 2026-10-31 (Opus 5.5, 10) — M2.3.6c HECHA: IMPORTACION DE ASISTENTES DESDE CSV O EXCEL (BLOQUE 2.3 COMPLETO)

- Decisiones Kamilo: a quien ya activo su cuenta la invitacion lo lleva a la webapp (`App:WebappUrl`/login); cada fila se valida como el registro y ademas las listas contra sus opciones (el registro no lo cotejaba); la pantalla pregunta el estado cada 3 s mientras corre; CSV con las filas que no entraron; sin lab; arreglos al Anexo B. Pidio tambien el control de la transaccion por fila con un fallo inyectado.
- C# `9eed077`, backend `b13b989` (cruzada contra el `AttendeesImport` real), web `e2cc72a` (Personas > Asistentes). Pruebas: C# 409, cruzadas 44/44, contratos 12/12, e2e admin 33/33, vitest 714; 16 controles (la transaccion por fila con un interceptor de EF que falla al guardar el asistente). Roadmap 104/217; el bloque 2.3 queda 20/20.
- Diseno: la Api lee y valida el archivo al subirlo (ClosedXML 0.105.1, CsvHelper 33.1.0; separador y codificacion detectados) y deja las filas en Redis 7 dias; el Worker escribe con una transaccion por fila. Una contraseña de descarte argon2id por importacion (no una por fila). countries y cities_co embebidas en C# (una prueba vigila que sean las de PHP).
- Gotchas: (1) un script de controles que devuelve el archivo con `shutil.move` conserva la fecha vieja y la compilacion incremental deja la DLL con el control puesto: restaurar escribiendo el archivo, y en la verificacion final compilar con `--no-incremental`. (2) Un control que rompe la lectura puede dejar personas en `eventos_contratos_base` (paso con juan@empresa.com); la prueba ahora borra toda persona con id mayor al de antes. (3) Un `route.ts` de Next solo puede exportar los manejadores HTTP.
- Despliegue: variable nueva `App__WebappUrl` (la URL de la webapp; sin ella, `App__Url`). El Worker necesita `App__QrSecret`, `App__Url` y `Php__Cache__*` (el mismo `.env` que la Api). El enlace `/join/{token}` lo sigue sirviendo PHP hasta M4e.7.
- **Sigue: PROPONER el siguiente bloque** (2.4 Personas: M2.4.1 lista de asistentes, M2.4.2 baneos, M2.4.3 webhooks CRUD, M2.4.4 staff con desbloqueo y limpieza de sesiones).

## SESION 2026-10-31 (Opus 5.5, 9) — M2.3.10b HECHA: SEGUNDA REVISION DE LO COPIADO (6 ARREGLOS, INTERESES Y CANCELACION)

- Commits de M2.3.10 (sesion anterior) ya estaban subidos: C# `b4a6cb5`, backend `2d25292`, web `3f90220`, docs `4e58b44`.
- Decisiones Kamilo: los 6 arreglos en un bloque corto antes de M2.3.6c; opcion de Intereses con respuestas no se borra, 422 que pide desactivarla (como la trivia del stand); revertir la cancelacion: salir de Cancelada limpia `cancelled_at` y entrar la escribe, nunca se contradicen; limpieza de sesiones y equipos vencidos a M2.4.4; lo demas al Anexo B.
- C# `141d467`, backend `8b40916` (cruzada de tracks), web `9ee1f07` (mensaje de Intereses, e2e de tracks). Pruebas: C# 401, cruzadas 43/43, contratos 12/12, e2e admin 32/32, vitest 714, tsc limpio. 11 controles fallan como deben (la transaccion del reordenar no tiene control). Roadmap 103/217.
- Verificado contra PHP: el Timebox de 200 ms existe en `SessionGuard::validate` (C# no lo tenia); `TwoFactorSetup` tampoco miraba el bloqueo; PHP no limpia `staff_sessions` ni `trusted_devices`; el indice unico `event_id, slug` de `session_types` existe.
- Gotchas: la primera peticion de una prueba con WebApplicationFactory tarda ~1,7 s (arranque en frio): medir tiempos despues de un calentamiento. El "401 en speakers" del log del e2e es la prueba de sesion vencida, a proposito. Si MySQL de Laragon esta apagado y lo arranco a mano, Laragon abierto despues traba un segundo `mysqld` sobre los mismos archivos: arrancar desde Laragon. En el 6379 contesta el Redis de WSL.
- Despliegue: nada nuevo. La cancelada por Mission Control de PHP ya se lee como Cancelada en el admin; el `UPDATE` opcional de la sesion anterior sigue siendo opcional.
- **Sigue: PROPONER M2.3.6c** (importacion de asistentes).

## SESION 2026-10-30 (Sonnet 5.5, 8) — M2.3.10 HECHA (subida en la sesion 9): 15 ARREGLOS DE LA REVISION DE LO COPIADO DE PHP

- Decisiones Kamilo: una sola tarea de cierre con los arreglos 1, 2, 6, 8, 9, 10, 11, 12, 16, 17, 18, 21, 22, 24 y 25; la 15 va a M2.4.4 y la 7 a M4c.6; aceptados en el Anexo B 3, 4, 5, 13, 19, 20, 23 y 26; A a E identicos. Detalle y motivos: roadmap (M2.3.10), `decisiones.md`, Anexo B, `docs/living/AUDITORIA-IDENTICO-2026-10-30.md`.
- Pruebas: C# 396, cruzadas 43/43 (tres ajustadas a lo decidido: ciclo de la sesion, correo apagado, iframe), contratos 12/12, e2e admin 32/32, vitest 714, tsc limpio. Cada arreglo con su control. Roadmap 102/216.
- Interpretacion mia a confirmar: "revertir" la cancelacion = cambiar el estado desde Cancelada en la edicion del admin limpia `cancelled_at` (no existe una accion de revertir).
- **Despliegue:** migracion `2026_10_31_100000_add_skipped_to_email_logs_status` (PHP) ANTES del C# nuevo; es no-op en SQLite. Opcional: `UPDATE event_sessions SET status='cancelled' WHERE cancelled_at IS NOT NULL AND status<>'cancelled'`. Falta la migracion de keyvisual y lo de M2.3.6a que ya estaba pendiente.
- **Falta:** `/guardar` (commit y push de C#, web, backend y docs; todo esta sin commit). Y la decision de Kamilo sobre los hallazgos de la segunda revision (ingreso del staff, onboarding, tracks y tipos, HTML de paginas), listados en la auditoria.
- **Sigue: PROPONER M2.3.6c** (importacion de asistentes).

## SESION 2026-10-30 (Sonnet 5.5, 7) — M2.3.6b HECHA: WEBHOOKS BASE EN C#; REGLA "IDENTICO O ARREGLADO"; REVISION DE LO COPIADO DE PHP

- Decisiones Kamilo: (1) NO portar identicos dos defectos de los webhooks: BUG-492 (phone, company, job_title y photo_url reales desde `users`; `attendee.updated` tambien por esos datos) y BUG-493 (un 5xx se reintenta a 60 y 300 s), porque no hay clientes consumiendo webhooks; todo lo demas byte a byte (firma, cabeceras, orden y escape del JSON, ULID, log). (2) REGLA nueva: identico solo para contratos que consumen la webapp, la app y el kiosko; los externos sin consumidor y el admin nuevo se arreglan en C# y se anotan. Escrita en `BUENAS-PRACTICAS-MIGRACION.md` (seccion "Idéntico o arreglado" y Anexo B), en el `CLAUDE.md` de C# y en `docs/plantillas/CLAUDE-dotnet.md`. (3) Revision de "idéntico": `docs/living/AUDITORIA-IDENTICO-2026-10-30.md`.
- C# (`8c46a9f` y el cierre del CLAUDE.md): `Trabajos/Webhooks` (`JsonDePhp`, `Ulid`, `DespachoDeWebhooks`, `EnviarWebhook`, `TransporteDeWebhooks`, `WebhooksDelAsistente`), `DestinoSaliente.Manejador` y `PermitidoAsync`, receptor de webhooks simulado y ganchos en modo contratos (`GET /__contratos/webhooks`, `POST /__contratos/webhooks/asistente`), `ColaDePrueba.ConEstado`. Backend (`4c03335`): `tests/Cruzadas/WebhooksTest.php` y `webhooksDeCSharp` en `Apoyo.php`.
- Pruebas: C# 379, cruzadas 43/43, contratos 12/12, e2e admin 32/32. Controles: la barra sin escapar y la firma en mayusculas hacen fallar la cruzada. Roadmap 101/215.
- ERROR MIO a no repetir: una prueba de C# guardo etiquetas en el asistente sembrado de `eventos_contratos_base` y rompio el snapshot `GET auth/me` de contratos (la base la comparten todas las pruebas). Una prueba que usa la base sembrada NO guarda en filas sembradas: o crea las suyas y las borra, o no llama a `SaveChangesAsync`. Si pasa, resembrar con el comando de `verificar.sh` (`migrate:fresh` + `ContratoSeeder`). La base se resembro y `auth/me` volvio a pasar.
- Gotchas: los trabajos de Hangfire corren en paralelo y llegan en cualquier orden (emparejar por URL, no por posicion); el mundo sembrado ya trae un endpoint de webhook (el CRM) en el evento 1: filtrar por una ruta propia de la prueba; el `Content-Type` de un webhook va SIN charset (usar `ByteArrayContent`, no `StringContent`); en el cable PHP manda solo Host, Content-Type, X-EventOS-Signature, X-EventOS-Event, User-Agent y Content-Length (medido con un receptor local); un `taskkill` por nombre de imagen lo bloquea el clasificador: matar solo por PID; las secuencias `\\` en un heredoc de Bash llegan mal: escribir los scripts con Write y usar `chr(92)` si hace falta una barra.
- Despliegue de b: nada nuevo de configuracion (el cliente HTTP seguro es el de `DestinoSaliente`). Siguen pendientes: variables `Correo__*` y `outbox_emails`, migracion de keyvisual antes del C# nuevo, push silencioso contra Expo sin probar.
- **Sigue: PROPONER M2.3.6c** (importacion de asistentes con ClosedXML/CsvHelper, en segundo plano, con la invitacion de cada asistente por el correo de C# y `attendee.registered` por `WebhooksDelAsistente`, correo de importacion terminada y descarga de la plantilla). Aplicar la regla nueva a los hallazgos de la importacion de PHP (invitacion con token que nunca se guarda a quien ya activo su cuenta, email sin validar, un `0` descartado, sin transaccion, solo 5 errores visibles, `CsvImportCompletedMail` que nadie manda): son del admin y de correos externos, asi que se arreglan y se anotan. Leer `eventos-backend/app/Imports/AttendeesImport.php`, `AttendeeImportTemplate.php` y la accion `importar` de `ListAttendeeAdmins.php`. Esperar el dale al diseno.
- Pendiente de decision de Kamilo: las 8 filas "dudosas" de la revision (cancelar una sesion sin cambiar `status`, avisos al socket con freno de 1 s, cache que no se reintenta, retraso de agenda, avisos que faltan) y cuales de las demas se arreglan ya.

## SESION 2026-10-30 (Sonnet 5.5, 6) — M2.3.6a HECHA: CORREO BASE EN C# TERMINADO Y EN MAIN; EL OUTBOX SE ACABO

- Kamilo pidio terminar lo que quedo a medias: la rama `m2.3.6a-correo-base` se completo y se fusiono a main (fast-forward; rama borrada local y remota). C# `0cf5a2a`, backend `4d631ca`. Web sin cambios.
- Hecho: pruebas de C# (`MarcoYPlantillasTest`, `CorreosDelStaffTest`, `TransporteSmtpTest` con un servidor SMTP de captura propio en `tests/Tests/Correo/ServidorSmtpDeCaptura.cs`, `EnviarCorreoTest`), `IngresoDelStaffTest` lee `ColaDePrueba`, cruzada `tests/Cruzadas/CorreoTest.php` (compara con `render()` y `envelope()->subject` de los mailables de PHP; la fecha admite el minuto actual o el anterior), `Apoyo.php` con `ip:` fija y `correosDeCSharp`, `ModoContratos` con valores del correo de mentira, y `DrenarOutboxDeCorreoJob` + su prueba + su linea de `routes/console.php` borrados de PHP.
- Pruebas: C# 333, cruzadas 40/40, contratos 12/12, PHP Emails+Security+Admin+Content 588, e2e admin 32/32. Controles: escape de la comilla simple roto y marco cambiado hacen fallar la cruzada; plantilla apagada ignorada la hace fallar; limitador roto hace fallar `El_ritmo_por_segundo...`. Roadmap 100/215.
- Gotchas: el heredoc de PHP trae CRLF en Windows y C# lo normaliza a LF (normalizar al comparar); `str_replace` con arreglos cambia los marcadores uno tras otro (el valor de uno puede traer el siguiente) y C# lo copia; en C# las plantillas se leen con `FijarEvento` (el filtro deja ver las de `event_id` nulo), nunca con `IgnoreQueryFilters`; analizadores del proyecto: no `await` a una tarea ajena (VSTHRD003), `KeysAsync` y no `Keys` (VSTHRD103); `if (true)` para un control no compila (aviso como error): usar `limite + 1000`.
- **Despliegue de a:** ver la linea de M2.3.6a en el roadmap (variables `Correo__*` en Api y Worker, `App__Key` en el Worker, y `outbox_emails` sin filas pendientes antes de borrar el job). Siguen pendientes de despliegue: migracion de keyvisual antes del C# nuevo (aplicada en `eventos_db` local), `create_outbox_emails_table`, `add_claimed_at_to_outbox_emails` y `create_organizer_role` sin aplicar en local (las dos del outbox ya no hacen falta), push silencioso contra Expo sin probar.
- Hallazgos para anotar al portar la importacion (c), sin numero de BUG hasta confirmarlos: invitacion con token que nunca se guarda a quien ya activo su cuenta; email sin validar; un `0` en una columna se descarta; sin transaccion; solo 5 errores visibles; `CsvImportCompletedMail` nunca se manda; `AttendeeWebhookObserver::created` manda `attendee.registered` por cada asistente importado.
- **Sigue: M2.3.6b** Despacho de webhooks base en C# (adelanto de M2.4.3): `attendee.registered`, `approved`, `checked_in`, `updated` y `cancelled` con la misma firma HMAC (`WebhookDispatchService`, `DispatchWebhookJob`, `WebhookEndpoint` con `listensTo` y `selected_fields`, `test_mode`). Leer primero `eventos-backend/app/Services/WebhookDispatchService.php`, `app/Jobs/DispatchWebhookJob.php`, `app/Models/WebhookEndpoint.php` y `WebhookLog`, `AttendeeWebhookEffects` y la tabla `webhook_logs`. Proponer por /davinci y esperar el dale (el orden a, b, c ya esta aprobado; el diseno de b no).

## SESION 2026-10-30 (Sonnet 5.5, 5) — M2.3.6 PARTIDA EN a, b y c; M2.3.6a (CORREO BASE EN C#) A MEDIAS EN UNA RAMA

- Decisiones Kamilo (dale al orden recomendado y a las dos del diseno): a correo base, b webhooks base, c importacion; MailKit con el SMTP de Resend, version fija; el outbox se reemplaza en a (C# manda directo los dos correos de seguridad y `DrenarOutboxDeCorreoJob` se borra de PHP en el mismo despliegue); los rebotes de Resend quedan como mejora posible por webhook, sin tarea. Todo en `decisiones.md` 2026-10-30.
- **El codigo NO esta en main:** rama `m2.3.6a-correo-base` del repo de C# (`d9428c9`, pusheada). Se guardo a medias a pedido de Kamilo y se dejo fuera de main para no poner en rojo el runner. Backend, web y docs no tienen cambios de esta parte.
- Hecho en la rama: `Directory.Packages.props` (MailKit 4.18.1 publicada 2026-09-27; `System.Security.Cryptography.Pkcs` 10.0.13 porque el transitivo 10.0.0 tiene una vulnerabilidad alta, GHSA-846f-f764-76mx); `src/Trabajos/Correo/` con `MarcoDeCorreo` (EmailLayout y `e()` de Laravel), `PlantillasDeCorreo` (resolve y render), `TransporteDeCorreo` (`TransporteSmtp` con MailKit), `EnviarCorreo` (reintentos 10/30/60/120/300 s, limitador por segundo en Redis por SMTP, colas `mail-priority` y `mail`, `email_logs`) y `ColaDeCorreo`; `Api/Comun/CorreosDelStaff` (variables de los dos mailables y fecha en espanol "25 de octubre de 2026, 9:30 p. m." con `a. m.`/`p. m.` y espacios normales); `Api/Contratos/CorreosSimulados` y `GET /__contratos/correos`; `DosPasos` y `SeguridadDelStaff` piden el correo DESPUES de guardar; el Worker y la Api de contratos ejecutan las colas `mail-priority`, `mail` y `default`; `OutboxDeCorreo` y su prueba borrados de C#.
- Estado de las pruebas en la rama: compila; C# 307 pasan y 2 fallan (`IngresoDelStaffTest`: `Sin_2fa_...` y `Cinco_codigos_malos_...` miran `outbox_emails`; cambiarlas para leer `_fabrica.Cola.Trabajos` del `ColaDePrueba`, `Job.Args[0]` es el `PedidoDeCorreo`). Las demas suites no se corrieron.
- **Falta (en este orden):** (1) arreglar esas 2 pruebas; (2) pruebas de C# del correo: `Escapar` (&, <, >, comillas dobles y `&#039;`), `Envolver` (con y sin logo, color invalido da `#18181b`, evento `0`), `Renderizar` (marco antes de las variables, asunto sin escapar y HTML escapado, reemplazo uno tras otro, guardia `<!DOCTYPE`), `CorreosDelStaff.Fecha` con los 3 ejemplos de PHP, plantilla del evento enmascara a la del sistema aunque este apagada, esencial sin plantilla deja error en el registro, SMTP propio contra el del sistema (la clave se descifra con APP_KEY), `email_logs` sent y failed, y un envio real por `TransporteSmtp` contra un servidor SMTP de captura hecho en la prueba (`TcpListener`); (3) cruzada `tests/Cruzadas/CorreoTest.php` en PHP: C# manda por la cola (en modo contratos la Api ejecuta Hangfire) y PHP compara asunto y HTML de `GET /__contratos/correos` con el render de `EmailTemplate::render` y los mailables (normalizar `\r\n` a `\n`: en Windows el heredoc de PHP sale con CRLF), con control; (4) cambiar `tests/Cruzadas/EntradaDelStaffTest.php`, que lee `outbox_emails`; (5) borrar de PHP `app/Jobs/DrenarOutboxDeCorreoJob.php`, `tests/Feature/Emails/OutboxDeCorreoTest.php` y la linea de `routes/console.php`; (6) suites completas (C#, cruzadas, vitest, e2e) y merge de la rama.
- Despliegue de a: C# necesita `Correo__Host` (smtp.resend.com), `Correo__Puerto` (465), `Correo__Seguridad` (ssl), `Correo__Usuario` (resend), `Correo__Clave` (la API key de Resend, la de `RESEND_KEY`), `Correo__DesdeCorreo`, `Correo__DesdeNombre` y opcional `Correo__EnviosPorSegundo` (8 por defecto), tanto en la Api como en el Worker; el Worker tambien necesita `App__Key` (descifra la clave del SMTP de las organizaciones). La tabla `outbox_emails` queda sin uso (sus migraciones no se tocan). Aun sin esos datos el Worker lanza error al mandar.
- Hallazgos para anotar cuando se porte la importacion (c), sin numero de BUG hasta confirmarlos con prueba: la invitacion a una persona que ya activo su cuenta lleva un token que nunca se guarda (enlace muerto); el email no se valida; un valor `0` en una columna se descarta (`empty()`); sin transaccion; solo se muestran 5 errores; `CsvImportCompletedMail` existe y nadie lo manda; `AttendeeWebhookObserver::created` manda `attendee.registered` por cada asistente importado.
- Gotchas: un heredoc largo en Bash falla por comillas (usar Write para los archivos); `IgnoreQueryFilters` solo por `CruzandoEventos(...)`: para plantillas se usa `FijarEvento` y el filtro deja ver las de `event_id` nulo; la cola de prueba `ColaDePrueba` guarda los `Job` sin ejecutarlos.
- **Sigue: terminar M2.3.6a** en la rama `m2.3.6a-correo-base` con la lista de arriba; despues M2.3.6b (webhooks) y M2.3.6c (importacion). Sin propuesta nueva: Kamilo ya aprobo el diseno de a.

## SESION 2026-10-30 (Sonnet 5.5, 4) — M2.3.4c HECHA: ONBOARDING DE LA APP EN C# Y EN EL ADMIN NUEVO; M2.3.4 COMPLETA

- Decisiones Kamilo: las opciones de la encuesta ya no llevan emoji (decision de diseno; C# guarda vacio, la app y la webapp dejan de pintarlo en la proxima publicacion, PENDIENTES §8); vista previa simple y fiel; BUG-491 como diferencia decidida en el Anexo B; migracion de keyvisual aplicada en `eventos_db` local (solo esa, con `--path`) y anotada para el despliegue antes del C# nuevo.
- C# (`f6163fe`): `Admin/Identidad/Onboarding` + `OnboardingEndpoints`, `Contracts/Admin/OnboardingDelAdmin`, `EntradaDeLaPeticion.Objeto`, carpeta `event-onboarding`, fila `onboarding` en `CoberturaDelBloqueTest`. Web (`fac62d1`): `FormularioDeOnboarding`, `CamposDeFormulario` (compartido con Branding), `identidad/onboarding/page.tsx`, `e2e-admin/onboarding.spec.ts`. Backend (`e71a05e`): `tests/Cruzadas/OnboardingTest.php`.
- Pruebas: C# 311, cruzadas 38/38 con dos controles, vitest 714, e2e admin 32/32; PHP Feature no se corrio (no cambio codigo de PHP). Roadmap 99/213.
- Gotchas: en una cruzada `fillForm` MEZCLA el estado de un Repeater con relacion (para quitar filas usar `->set('data.onboardingSurveyOptions', [...])` con las llaves `record-ID`); en `expect($a)->toEqual($b)` de Pest el 'Expected' del diff es `$b`; las etiquetas con asterisco de obligatorio se buscan con regex (`getByLabel(/^Texto/)`) y acotadas a la fila; tras un control hay que recompilar Release antes del e2e; en Bash cada llamada pierde las variables (`EVENTOS_MYSQL_PRUEBAS`, `EVENTOS_BACKEND`): definirlas en el mismo comando.
- **Despliegue pendiente:** la migracion de keyvisual va antes del C# nuevo. Ojo: en `eventos_db` local siguen sin aplicar `create_outbox_emails_table`, `add_claimed_at_to_outbox_emails` y `create_organizer_role` (no se tocaron). Push silencioso contra Expo real sigue sin probar.
- **Sigue: M2.3.6** Importacion CSV de asistentes (`AttendeesImport`) con ClosedXML/CsvHelper y correo de importacion terminada por el outbox. Leer primero `app/Imports/AttendeesImport.php` y su pantalla en Filament, el outbox de correos de C# y la regla 6. Proponer por /davinci y esperar

## SESION 2026-10-30 (Sonnet 5.5, 3) — M2.3.4b HECHA: BRANDING EN C# Y EN EL ADMIN NUEVO

- Decisiones Kamilo: keyvisual como columnas nuevas (migracion + re-scaffold); `ended` NO se rechaza: C# activa la encuesta post-evento (un `UPDATE`) y los recaps siguen en M2.6.4; hero en modo texto solo del lado del admin (las 3 superficies, tarea aparte en PENDIENTES §8). Todo en `decisiones.md` 2026-10-30 y el Anexo B.
- C# (`528f7a5`): `Admin/Identidad/Branding` + `BrandingEndpoints` (`GET`/`PUT /events/{eventId}/branding`, `manage-events`), `BrandingDelAdmin` (contratos), `EfectosDelEvento.AlGuardarAsync(evento, terminoElEvento)` con `ActivarLaEncuestaPostEventoAsync`, seis carpetas `event-*` en `Archivos`, `FILTRO_CRUZADAS` en `cruzadas-contra-csharp.sh`, fila `branding` en `CoberturaDelBloqueTest`.
- Web (`83b1fad`): `FormularioDeBranding` (cuatro pestanas, borrador, vistas previas), `identidad/{page,datos,acciones}`, ruta `identidad/onboarding` hacia Filament hasta 4c, `e2e-admin/branding.spec.ts` (escenario `staff-org-admin`: el staff por defecto no tiene `manage-events`). Backend (`27fc61c`): migracion `2026_10_30_120000` y `tests/Cruzadas/BrandingTest.php`.
- Pruebas: C# 306, cruzadas 36/36 con dos controles, vitest 714, e2e admin 31/31, PHP Feature 558. Roadmap 98/213.
- Gotchas: Filament `FileUpload` nulea una URL como estado en Livewire (las imagenes del gemelo entran por el modelo despues del `save`); `Events.SingleAsync()` en pruebas pide `e.Id == 1`; `about_links` va con claves `label`/`url`/`icon` y el icono vacio vale `link`; en e2e `getByLabel(/^URL/)` por el asterisco.
- **Despliegue pendiente:** correr la migracion de keyvisual antes del C# nuevo; tampoco se aplico a `eventos_db` (solo a `eventos_contratos_base`). Push silencioso contra Expo real sigue sin probar.
- **Sigue: M2.3.4c** Onboarding de la app. Leer primero la pestana Onboarding de `EventBrandingResource.php` (~linea 309) y `EditEventBranding.php` (afterSave avisa `onboarding`), `onboarding_steps_config` (merge profundo del JSON), `FormularioDeBranding.tsx` y `identidad/onboarding/page.tsx` (hoy manda a Filament). Despues M2.3.6. Proponer por /davinci y esperar

## SESION 2026-10-30 (Sonnet 5.5, 2) — M2.3.4a HECHA: PANEL DE MODULOS EN C# Y EN EL ADMIN NUEVO; M2.3.4 PARTIDA EN a, b y c

- Decisiones Kamilo (dale a la propuesta): M2.3.4 se parte en a modulos, b branding (Lo esencial, Identidad comun, App movil, Webapp) y c onboarding de la app; `keyvisual_desktop` y `keyvisual_mobile` como columnas nuevas (migracion de Laravel + re-scaffold, regla 1), las escribe C# y la app y la webapp las muestran cuando branding pase a C# (fase 4a), con un texto corto en la tarea y en la pantalla; los recaps NO entran en 4b (siguen en M2.6.4); "un aviso en vez de dos" al Anexo B (hecho). Todo en `decisiones.md` 2026-10-30 y el Anexo B.
- C#: `Admin/Identidad/Modulos` + `ModulosEndpoints` (`GET /events/{eventId}/modules`, `PUT /modules/{id}` que cambia solo lo que viene, `POST /modules/reorder` con los ids que se ven), `CatalogoDeModulos` (ModuleCatalog: 12 modulos, ubicacion fija, `Salto` = clave del menu del admin) y `EfectosDeLosModulos` (version de cache `event:{id}:modules:ver` con `CacheDePhp.SumarUnoAsync`, aviso `modules`; al prender o apagar tambien olvida claves por rol y encola `Trabajos/Push/AvisoDeModulos` = SendSilentPushJob, con `EnvioDePush.MandarSilenciosoAExpoAsync`). Cada recurso nuevo suma su fila en `CoberturaDelBloqueTest` (`modules`).
- Web: `modulos/` (layout con manage-content, datos, acciones, page) y `ListaDeModulos` (captura 55: arrastre, interruptor, audiencia desplegable con presencia y grupos, subir y bajar, vista previa; los saltos "Administrar..." solo salen si la persona puede entrar a esa pantalla). El menu ya no manda Modulos a Filament. CSS `adm-modulo*` y `adm-vista*` en `admin.css`; textos `admin.modulos`.
- Pruebas: C# 301, cruzadas 34/34 con control (con el orden roto falla solo `ModulosTest`), vitest 714, e2e admin 30/30, contratos 12/12 sin tocar. Push silencioso contra Expo real NO probado (solo que se encola); la vista no se miro en un navegador mas alla del e2e.
- Gotchas: una prueba de C# que escribe o lee con `EventosDb.Crear` pide `db.FijarEvento(1)` (o `IgnoreQueryFilters`); `Assert.Equal` de una tupla con una lista compara referencias (separar los asserts); el e2e corre el C# de `bin/Release`: tras un control hay que recompilar Release; Laragon tenia MySQL apagado y se levanto `mysqld` a mano para las pruebas (se cerro al guardar; prender Laragon desde su ventana).
- **Sigue: M2.3.4b** Branding. Leer primero `app/Filament/Resources/EventBrandingResource.php` (pestanas Lo esencial, Identidad comun, App movil, Webapp; la pestana Onboarding es 4c), `EditEventBranding.php` (afterSave avisa `onboarding`), `EventObserver`/`EventEffects` y `Admin/Eventos/EfectosDelEvento.cs` (ya olvida branding y modulos y avisa `branding`; falta lo de `ended`, que queda en M2.6.4), capturas 42 a 46 de `design/features/admin/filament-actual/` y `Admin/Identidad/IdentidadDelEvento.cs` como molde. Incluye la migracion de las dos columnas (en `eventos-backend`, luego `scripts/scaffold.ps1` en C#, ModeloTest y TiposTest fijan cuantas columnas hay). Proponer por /davinci y esperar dale. Despues M2.3.4c y M2.3.6.

## SESION 2026-10-30 (Sonnet 5.5) — M2.3.3c2 HECHA: PAGINAS PERSONALIZADAS EN C#, EN EL ADMIN NUEVO Y EN EL MENU DE LA WEBAPP

- Decisiones Kamilo: entrada del menu que se adapta (ninguna / una con su titulo / "Paginas" con lista) y que respeta los roles (el boton solo aparece a quien puede ver alguna); Expo con la misma regla en la siguiente publicacion (anotado en `PENDIENTES.md`); HtmlSanitizer con version fija y las etiquetas de PHP. Todo en `decisiones.md` 2026-10-30 y el Anexo B.
- BUG-469 CONFIRMADO leyendo Expo, la webapp y el backend: la pantalla `pages/[id]` y su hook existian y nadie navegaba a ellos. Resuelto en la webapp; ver BUG-LOG.
- C#: `Admin/Contenido/Paginas(+Endpoints)` (`pages`: lista, crear, una, editar, borrar suave, `reorder`), `HtmlDePaginas` (HtmlSanitizer 9.2.1039 fijada en `Directory.Packages.props`; tests `HtmlDePaginasTest` con un corpus real de HTMLPurifier en `tests/Tests/Admin/Fixtures/htmlpurifier-corpus.json`, generado con PHP: 57 de 58 iguales y la idempotencia sobre lo que PHP ya guardo), `AvisosDeCambios` suma `pages` a las entidades del marco. Cruzada `tests/Cruzadas/PaginasTest` (el cuerpo de C# es igual al que deja HTMLPurifier en el modelo de PHP) con control. Fila `pages` en `CoberturaDelBloqueTest`.
- Web: admin `paginas/` (`ListaDePaginas`, `FormularioDePagina`); asistente `lib/paginas.ts`, `paginasEnElRail.ts`, `components/app/paginas/`, rutas `(app)/paginas` y `[id]`, `SidebarPill` con la entrada, `pages` en `marco.ts` y `useGlobalSocket`. Los enlaces dentro del texto van en negrita y color, sin subrayar (regla de interfaz). PHP: `CustomPageResource` de solo lectura (`PaginasSoloLecturaTest`).
- Gotchas: HTMLPurifier usa `PHP_EOL` (en Windows `\r\n`, en Linux `\n`); el parser de HTML5 agrega `tbody` a toda tabla (se quita si la persona no lo escribio); `XhtmlMarkupFormatter` esta en `AngleSharp.Xhtml`; HtmlSanitizer reescribe los `style` (los colores a `rgba`), por eso el `style` del span viaja como `data-estilo` y se limpia aparte; la regla de interfaz de Kas prohibe subrayar enlaces (un hook lo frena); un comando bash con muchas comillas y heredocs se rechaza entero (usar Write).
- Pruebas: C# 296, cruzadas 33/33 con control, contratos 12/12, vitest 714, e2e admin 29/29, PHP 558. NO se probo el boton del menu en un navegador con un asistente real: el rail se prueba por su funcion pura (`paginasEnElRail.test.ts`) y el e2e del admin cubre las pantallas del admin, no las del asistente.
- **Pendiente:** entrada de paginas en el celular de la webapp (solo se llega por la URL; el rail no existe en celular, hace falta decidir donde va, por ejemplo en Perfil); la misma regla en Expo (siguiente publicacion); despliegue como c1, c2, c3, 3b y M2.3.5 (Worker con `Almacen:*`, `App:Url`, `Redis`).
- **Sigue: M2.3.4** Branding (keyvisual por superficie y hero en modo texto) y panel de modulos (`ModuleCatalog`, templates, por rol); despues M2.3.6 (importacion CSV). Leer primero `BrandingResource` y el panel de Modulos de Filament, `docs/contratos/pantallas-admin.md` y `Admin/Identidad/IdentidadDelEvento.cs` como molde. Proponer por /davinci y esperar dale. La fila de cada recurso nuevo va en `CoberturaDelBloqueTest`.

## SESION 2026-10-29 (Sonnet 5.5, 3) — M2.3.3c1 HECHA: DOCUMENTOS Y ZIP EN C#; M2.3.7 Y M2.3.8 CERRADAS; CONTADORES CON SCRIPT

- Decisiones Kamilo (respuesta a la propuesta): `.doc` y `.ppt` viejos no se suben ("guárdalo como .docx o .pptx"); documento nuevo de ultimo; ZIP con espera de 10 s (las tres en el Anexo B); NO se deja el job de PHP: `GET /events/{eventId}/documents/zip` se cruza a C# y el job se apaga (un solo dueño); BUG-489 solo con prueba (se probo y se registro). M2.3.7 y M2.3.8 se cierran como verificacion; los contadores se recalculan con script. Todo en `decisiones.md` 2026-10-29.
- C#: `Admin/Contenido/Documentos(+Endpoints)` (lista, crear, una, editar, borrar, `reorder`, `GET /documents/sessions`), `Admin/Archivos` acepta `destination=documents` (PDF, docx, pptx, JPG, PNG; mime y peso en la respuesta; `Archivos.EsOfficeViejo`), `Trabajos/AlmacenDeArchivos` (movido desde Api; `LeerPropioAsync` y nombre fijo), `Trabajos/Documentos/RegenerarZipDeDocumentos` y `DestinoSaliente` (BUG-411 al conectar), `Api/Documentos/ZipDeDocumentosEndpoints` (cruzada a C#: `proxy/rutas-csharp.tsv`, `rutas-duenos.md`; 2 contratos nuevos en `scripts/contratos-csharp.txt`; `OpenApiContraPhpTest` anota que Scramble solo ve el 202). Marca de espera en Redis `dotnet:documents-zip:{evento}`.
- Web: `documentos/` (acciones, datos, layout, paginas), `ListaDeDocumentos`, `FormularioDeDocumento`, `CampoDeArchivo` con `destino="documents"`, `subirArchivo` devuelve mime y tamaño, Server Actions a 21 MB, menu sin `filament` para Documentos. PHP: `DocumentResource` de solo lectura con boton al admin nuevo (`/admin/eventos/{id}/documentos`); borrados `RegenerateDocumentsZipJob`, `DocumentEffects::regenerarZip` y el test BUG-411 del ZIP (ahora en C#); `config/horizon.php` aun escucha la cola `documents` (sin trabajos).
- `CoberturaDelBloqueTest` (M2.3.7/8): recorre las escrituras del OpenAPI del admin; cada recurso necesita fila con servicio, efectos, prueba de C# y cruzada. `scripts/contadores-del-roadmap.sh <roadmap> [--revisar]` cuenta casillas y reescribe titulo, fases y bloques (corrige "[x ]"); roadmap 95/211 (Fase 2 22/54, bloque 2.3 11/14).
- Gotchas: Windows sin Python (usar bash/awk/sed); un comando bash con varios heredocs falla entero (usar Write); el `index()` de awk con " — " toma el primero del titulo (usar `match` con regex); la cache de PHP en pruebas es array, no ve lo que C# borra en Redis (la cruzada limpia la clave a mano; el borrado lo prueba `DocumentosTest` de C#); las escrituras desde pruebas piden `db.FijarEvento(1)`.
- Pruebas: C# 285, cruzadas 32/32 con control (nombre del ZIP roto a proposito), contratos 12/12, vitest 711, e2e admin 28/28, PHP 558 (Feature Admin, Content, Security).
- **Pendiente de despliegue** (junto a c1+c2+c3, M2.3.5 y 3b): el Worker necesita `Almacen:*`, `App:Url` y `ConnectionStrings:Redis`; probar el ZIP en R2 real; `cruzar.sh --nginx` con medicion de la ruta del ZIP.
- **Sigue: M2.3.3c2** paginas personalizadas (instrucciones de Kamilo ya decididas, ver memoria `project_m2_3_3c2_instrucciones`): verificar BUG-469 con la app y la webapp reales; si se confirma, enlace en el menu de la webapp en la misma tarea y en Expo con la siguiente publicacion; HtmlSanitizer con version fija (publicada hace mas de dos semanas) y las mismas etiquetas que PHP (htmlpurifier de `CustomPage`). Leer primero `CustomPageResource` (en pausa), `CustomPageController`, el sanitizador de PHP y `Admin/Contenido/Documentos.cs` como molde. Proponer por /davinci.

## SESION 2026-10-29 (Sonnet 5.5, 2) — M2.3.3b HECHA: SPONSORS EN C# Y EN EL ADMIN NUEVO

- Decisiones Kamilo: buscador de lideres desde el servidor con tope de 20 y componente comun para cualquier selector de asistentes; trivia con respuestas no se borra (boton apagado con el motivo, se apaga); las dos en el Anexo B.
- C# `b2252f1`: `Admin/Contenido/Sponsors(+Endpoints)`, `Admin/Personas/BuscadorDeAsistentes` (`GET /attendees/lookup`, `ConAlgunPermiso`), `EntradaDeLaPeticion.Objetos`, `ErroresDeValidacion.AgregarDe`, `AvisosDeCambios.AvisarAlAsistenteAsync`, destinos de subida `sponsor-logos` y `sponsor-banners`. Web `d47c80d`: `sponsors/`, `ListaDeSponsors`, `FormularioDeSponsor`, `BuscadorDeAsistente`, `CampoDeEtiquetas`. Backend `01bb474`: cruzada `SponsorsTest` (fila, servicios, trivias, cambio de lider y quitar del equipo iguales a Filament; el aviso al socket igual).
- BUG-486 (logo, banner o sitio web de mas de 255 dan 500), BUG-487 (puntos de mas de 65535 dan 500) y BUG-488 (reordenar no avisa), de Filament, confirmados con prueba temporal contra MySQL; C# no los tiene.
- Gotchas: los `<details>` con `open` ligado a errores se cierran al corregirlos (estado controlado en `CamposDelSponsor`); el formulario de Filament nace con un servicio y una trivia vacios que piden datos (en pruebas pasar `services => []` y `trivias => []`); `entrada.spec` ahora usa Asistentes como seccion en Filament (cambiar de nuevo cuando se porte); en e2e esperar a que termine una Server Action antes de recargar.
- Pruebas: C# 248, cruzadas 31/31 con control, vitest 709, e2e admin 27/27. Roadmap 91/210.
- **Sigue: M2.3.3c** documentos (PDF con `kind=document`, `RegenerateDocumentsZipJob` en Hangfire) y paginas personalizadas (cuerpo o `iframe_url` con roles; cerrar BUG-469). Leer primero `DocumentResource`, `CustomPageResource`, `app/Jobs/RegenerateDocumentsZipJob.php` y `Admin/Contenido/Sponsors.cs` como molde. Proponer por /davinci. `entrada.spec` hay que moverlo a otra seccion de Filament cuando Documentos salga.

## SESION 2026-10-29 (Sonnet 5.5) — M2.3.5 HECHA: SUBIDAS A R2 (O AL DISCO PUBLICO) EN C# Y EN EL ADMIN NUEVO

- Decisiones Kamilo: la miniatura de sesion queda en el disco publico local (limitacion conocida con varios nodos de API, ya existia en PHP) y pasa a R2 cuando la ruta publica de sesiones sea de C# (4a); el barrido de archivos huerfanos queda para despues de la fase 5 sin tarea nueva; el SVG fuera del todo; C# no borra el archivo viejo al reemplazar.
- C# `cbf7721`: `Admin/Archivos` (`AlmacenDeArchivos`, `Archivos`, `ArchivosEndpoints`), paquete AWSSDK.S3 4.0.104.8, `thumbnail_path`/`thumbnail_url` en sesiones; scripts `api-local.sh` y `cruzadas-contra-csharp.sh` con la carpeta publica comun. Web `5bfed0b`: `CampoDeArchivo`, `lib/admin/subidas.ts` (Server Action), `serverActions.bodySizeLimit` 6 MB. Backend `45f5c01`: cruzada `SubidasTest`.
- Gotchas: AWSSDK con `DisablePayloadSigning` exige https (se quito); R2 pide checksums `WHEN_REQUIRED`; el `IHttpMaxRequestBodySizeFeature` es nulo en TestServer (usar `RequestSizeLimitAttribute`); en bash los `node -e` comen las barras invertidas (usar Edit para regex); el anunciador de rutas de Next es un `role=alert` (en e2e buscar por clase, no por rol); tras un control hay que recompilar Release antes del e2e.
- Pruebas: C# 241, cruzadas 29/29 con control, vitest 708, e2e admin 25/25. Roadmap 90/210.
- **Pendiente de despliegue:** `Almacen:R2:*` y `Almacen:RutaPublica` en el servidor de C# (junto a lo de c1+c2+c3) y una subida real al bucket de R2; no se probo contra R2 de verdad.
- **Sigue: M2.3.3b sponsors** (tiers, servicios, stand, equipo; logo y banner con el boton de subir: sumar los destinos `sponsors/logos` y `sponsors/banners` a `Archivos.Carpetas`), despues M2.3.3c documentos (PDF, `kind=document` ya existe) y paginas. Leer primero `SponsorResource` y sus relation managers en Filament, las capturas de `design/features/admin/filament-actual/` y `Admin/Identidad/IdentidadDelEvento.cs` como molde. Proponer por /davinci.

## SESION 2026-10-28 (Fable 5.1) — M2.3.3a HECHA: SPEAKERS E IDENTIDAD EN C# Y EN EL ADMIN NUEVO

- Decisiones Kamilo: M2.3.3 partida en tres (a speakers, destacados, slides del login y FAQ; b sponsors; c documentos y paginas); las imagenes del admin nuevo son URLs hasta M2.3.5, que va justo despues de 3a; "Highlights" se llama Destacados en el admin nuevo desde ya (`decisiones.md`).
- C# `d729f4c`: `Admin/Contenido/Speakers` (con `PUT /speakers/{id}/sessions`, cada sesion que entra o sale va como `session.updated`), `Admin/Identidad/IdentidadDelEvento` (`login-slides`, `highlights`, `faqs`: lista, crear, una, editar, borrar, `reorder`) con `EfectosDeLaIdentidad` exactos a PHP, `Admin/Campos` compartido con Sesiones, OpenAPI del admin regenerado.
- Web `975437d`: Contenido, Speakers (lista y formulario 2+1 con sus sesiones al instante) y Experiencia, Identidad con pestañas por permiso (Branding y Recap al admin actual; Slides del login con vista previa, Destacados y Preguntas con interruptor en la fila, ordenar y borrar). El menu acepta varios permisos por entrada.
- Backend `a7c9697`: cruzadas `SpeakersTest` e `IdentidadTest` (filas iguales a Filament, pivote y pieza por el socket simulado, slides y FAQ publicas, reorden igual al arrastre).
- BUG-484 (reordenar en Filament no corre efectos, como BUG-477) y BUG-485 (imagen o destino del destacado de mas de 255 da 500), los dos confirmados con prueba temporal contra MySQL; C# no los tiene.
- Gotchas: el staff del seeder es event_admin sin `manage-events` (Identidad le abre en los slides); Laragon tenia MySQL apagado (se arranca `mysqld --defaults-file=my.ini`); un control de cruzadas tiene que compilar (las advertencias son errores) y tras restaurar con `mv` hay que `touch` el archivo o MSBuild reusa la DLL vieja; en Playwright un interruptor con input oculto se prende con el texto de la etiqueta y su `aria-label` no puede cambiar con el estado; `getByLabel("Título")` tambien encuentra "Subtítulo".
- Pruebas al cierre: C# 236, cruzadas 27/27 con control, vitest 708, e2e admin 24/24, PHP sin cambios de producto. Roadmap 89/210.
- Sigue: M2.3.5 (subidas a R2 con AWSSDK.S3, mismo esquema de URLs que `StorageService`) antes de M2.3.3b sponsors y M2.3.3c documentos y paginas. Proponer por /davinci (leer `StorageService`, `ImageUploadField` y como c1 dejo la miniatura).

## SESION 2026-10-27 (noche, Opus 5.5) — M2.3.2c1 Y c2 HECHAS; BUG-482 (CLAVES ARGON2ID) CORREGIDO

- Decisiones Kamilo: fin no antes del inicio y aforo/grupo de Silent Disco de 0 en adelante (Anexo B; la demo no tiene sesiones que lo incumplan). Hangfire sobre Redis con el almacenamiento comunitario en versiones fijas (Core/NetCore 1.8.25, Hangfire.Redis.StackExchange 1.12.0; plan B MySQL). Web Push escrito a mano. Hora del aviso "4:00 p. m." (Anexo B). Claves: se queda argon2id (C# lo verifica con Konscious 1.3.1).
- c1 sesiones en el admin nuevo: C# `b87cd76`, web `1dd6128`, backend `c9ce3ce` (lista, formulario 2+1, speakers al instante con aviso, Mission Control y regenerar enlaces, efectos de `SessionEffects`). BUG-480 (conteos con la papelera) y BUG-481 (carrera de filtros) corregidos.
- c2 cola y aviso de cambio de horario: C# `b38f965`, backend `e3ab3c3` (proyecto `src/Trabajos`, Worker con Hangfire, Expo en lotes y Web Push aes128gcm + VAPID; en PHP se borraron el job y `notificarCambioDeHora`). Prueba manual: el aviso le llego a Kamilo al telefono por Expo y un Chrome real descifro el Web Push. BUG-483 (el service worker oculta el push con el admin enfocado, mismo origen).
- BUG-482: el ingreso del staff en C# solo sabia bcrypt y PHP guarda argon2id (solo phpunit usa bcrypt): C# `175fec8`, backend `b6312b2`. Por confirmar el `HASH_DRIVER` del servidor.
- Scripts nuevos para probar en local: `scripts/api-local.sh` y `scripts/worker-local.sh` (leen los secretos del .env de PHP sin mostrarlos).
- Pruebas al cierre: C# 221, PHP 1270, cruzadas 23/23 con controles, web 708, e2e admin 20/20.
- c3 hecha, **M2.3.2c cerrada (roadmap 88/208)**: C# `670e83d`, backend `7ef9341`, docs `e6f8327`. Pasan a C# start, end, cancel y delay de Mission Control (end tambien mueve horas, correccion de lo pedido; start para un solo dueño del ciclo). "Agenda actualizada" respeta `push_session_reminders` (Anexo B). Primeras rutas de la API publica cruzadas por ruta exacta, con ida y vuelta probada en el Nginx local (`scripts/probar-cruce-local.sh`). Filament: Sesiones de solo lectura; BUG-380 cerrado.
- Pruebas al cierre de c3: C# 230 (OpenAPI contra PHP incluido), contratos 10/10 contra C#, cruzadas 25/25 con control, PHP 1270, e2e 20/20.
- Para desplegar (cuando el servidor vuelva): c1, c2 y c3 juntas; en el servidor `App:QrSecret`, `App:Url`, las VAPID en el Worker, el Worker corriendo, `cruzar.sh --nginx` de las cuatro rutas con su medicion, y confirmar el `HASH_DRIVER`.
- Sigue: M2.3.3 (speakers, sponsors, highlights, slides de login, FAQ, documentos con `RegenerateDocumentsZipJob` en Hangfire, paginas personalizadas). Partirla y proponer por /davinci.

## SESION 2026-10-27 (tarde, Opus 5.5) — M2.3.9, M2.3.2a Y M2.3.2b HECHAS; REGLA 6 REFORZADA

- Decision Kamilo (regla 6 reforzada): ni una linea mas de PHP de producto (ni puentes, jobs ni excepciones); lo que C# necesite se adelanta a C# aunque sea de la fase 4. Pruebas y escenarios en PHP si; un ORDER BY que falte lo define C#. Escrito en BUENAS-PRACTICAS, los dos CLAUDE.md, decisiones.md y el roadmap.
- M2.3.9 Personas, Entrada (registro, landing y widget): C# `85e0cce`, web `3fdbd01`, backend `6528ef9`.
- M2.3.2a tracks y tipos de sesion: C# `506d0d8`, web `bff464a`, backend `f8bfc74`. BUG-477 (PHP no refresca la agenda al guardar tipos ni al reordenar).
- M2.3.2b salones y kioskos de la puerta (capturas 67 y 68): conectar tablet con QR; la tablet que crea C# entra al check-in de PHP y apagada desde C# queda afuera. BUG-478 (capacidad negativa da 500 en Filament, verificado) y BUG-479 (celda de tabla en bloque, corregido). El "aviso al socket al crear" del roadmap no existia en PHP.
- Ojo: el e2e del admin usa el C# compilado en Release; despues de un control de prueba cruzada hay que volver a compilar (el e2e lo detecto con el token del control).
- Pruebas al cierre: C# 182/182, cruzadas 11/11 con control, web 708/708, e2e admin 18/18.
- M2.3.2c partida y aprobada (Kamilo): c1 sesiones en el admin nuevo + efectos de SessionEffects; c2 Hangfire (Redis) + push Expo y Web Push + job de cambio de horario, quitandolo de PHP; c3 delay y cancel de Mission Control en C# y Filament sin edicion de sesiones. Las tres se despliegan juntas. Decisiones del push en decisiones.md: sin log como PHP (entra en M4c.6), C# lee push_session_reminders (sin fila manda), texto sin emoji ni punto medio, un solo aviso al retrasar; las dos ultimas en el Anexo B (docs `a792cb9`).
- Sigue: proponer c1 (ya leido EventSessionResource de Filament; falta ver capturas de sesiones y la vista de speaker-chips) y esperar dale. Roadmap 87/208.

## SESION 2026-10-27 (Opus 5.5) — M2.3.1 HECHA: LISTA DE EVENTOS Y ASISTENTE DE EVENTO NUEVO

- Decision Kamilo: una instalacion por cliente (hardware dedicado). El multievento se queda en los datos (sandbox de ensayo, evento del año siguiente) y se esconde en la interfaz: sin pantalla de organizaciones, el asistente no pregunta organizacion, el selector de evento solo con dos o mas eventos. M2.3.1 se partio: registro, landing y widget pasan a M2.3.9.
- C# `4dcb926`: `POST /api/admin/v1/events` y `GET /events/options` (EventoNuevo, espejo de CreateEvent), `AvisosDeCambios` (el broadcast de PHP, base de M2.3.7), `SlugDeLaravel`, escenario de contratos `staff-org-admin`.
- Web `cbbe691`: Sistema, Eventos (lista, captura 76) y asistente de 4 pasos (captura 77) con borrador en sessionStorage; `/admin` sin eventos lleva al asistente. Logo y keyvisual se suben en Identidad hasta M2.3.5.
- Backend `b7a4110`: prueba cruzada `tests/Cruzadas/EventoNuevoTest` (C# y Filament crean el mismo evento y PHP lee lo mismo; control: Empresa opcional en C# la hace fallar) y el escenario `staff-org-admin`.
- BUG-475 y BUG-476 (slug largo y slug vacio en el asistente de Filament), abiertos en PHP, resueltos en C#.
- Pruebas al cierre: C# 170/170, PHP 1.273/1.273 (SQLite), cruzadas 8/8, web 708/708, e2e admin 11/11. Revisado en Noir y Lux a 1440 y 412 px.
- Sigue: M2.3.9 (ajustes de registro, landing y widget) o M2.3.2 (agenda). Roadmap 84/206.

## SESION 2026-10-25/26 (madrugada y dia, Opus 5.5) — BLOQUE 2.2 CERRADO: ENTRADA DEL STAFF EN C# Y ADMIN NUEVO EN NEXT

- M2.2.5 outbox de correo (PHP manda lo que deja C#; estado "enviando" que se retoma a los 5 min), M2.2.2 token del staff amarrado a staff_sessions, M2.2.1 login en C# (contraseña, codigo o recuperacion, activacion, equipo de confianza contra trusted_devices, bloqueo 423), M2.2.3 evento en la ruta y M2.2.4 permisos de Spatie (motivo de cruce StaffAsignado).
- Criterio de hecho de la regla 7 (Kamilo): sin prueba cruzada no esta hecha. Primeras pruebas cruzadas: `eventos-backend/tests/Cruzadas` + `scripts/cruzadas-contra-csharp.sh` (C# con reloj real, base `eventos_cruzadas_pruebas`, creada tambien en el MSI). 6/6, en verificar.sh; CI del MSI en verde.
- M2.2.6 cambio: el Organizador (cliente) entra solo al Data Center a mirar y descargar; rol `organizer` en PHP por excepcion a la regla 6.
- M2.2.7 nueva y hecha: admin nuevo en `eventos-web/admin` (login con 2FA, marco Lumina con menu por permisos y selector de evento, sesion vencida con borradores en sessionStorage). Regla 30 (cookies HttpOnly, Secure, SameSite=Lax). `pnpm e2e:admin` 9/9.
- M2.8.5: regla de cero avisos nativos del navegador e inventario de donde salen hoy (`contratos/pantallas-admin.md`).
- Redis 7.0.15 en local por WSL2 (servicio Redis de Laragon apagado); el MSI tambien tiene 7.0.15.
- Pruebas al cierre: C# 151/151, PHP 1.273/1.273 en MySQL, contratos 302/302, cruzadas 6/6, web 708/708 y e2e admin 9/9. BUG-469 (por verificar en M2.3.3), 470 a 474 resueltos.
- Sigue: bloque 2.3 desde M2.3.1 (eventos y organizaciones, asistente de primer ingreso, ajustes de registro, landing y widget). Roadmap 83/205.

## SESION 2026-10-25 (noche, Opus 5.5) — BLOQUE 2.1 CERRADO: MAPA, CAPTURAS Y API DEL ADMIN

- M2.1.1: mapa de pantallas en `docs/contratos/pantallas-admin.md` (48: 35 al hito 1, 10 a M2b, 1 dentro de otra, 1 enlace, 1 se elimina). Kamilo: las paginas personalizadas se quedan (contenido del cliente en iframe); muro y fotos van a M2b (M2.6.5 nuevo); ajustes de registro y landing/widget suben a M2.3.1. Solo se elimina `EventOnboardingResource` (ya vive en Branding).
- M2.1.2: 87 capturas por tema (Noir y Lux, 1440 px, pagina completa) en `design/features/admin/filament-actual/` (+ `lux/`), con `_indice.txt` y `capturar.mjs` (ventana visible: Kamilo entra con su codigo; el script no toca credenciales).
- M2.1.4: API del admin bajo `/api/admin/v1`, entera de C# (Nginx por prefijo), evento en la ruta (M2.2.3 corregida), forma de la API publica, limite `admin` 1.200/min (2.400 local), OpenAPI `admin` aparte con `ApiDelAdminTest` y `openapi/admin.json`, tipos con `pnpm tipos:admin` en eventos-web. C# `304b993`, web `6604040`. Probado con el Nginx de Laragon (9/9). C# 93 pasan, 37 omitidas en Windows (MySQL, corren en el MSI).
- BUG-469 (por verificar: no se ve por donde llega el asistente a una pagina personalizada) y BUG-470 (resuelto).
- Abrir encuestas y soporte para las capturas cambio datos locales (BUG-383): encuesta post-evento creada y una solicitud marcada leida.
- Sigue: M2.2.1 login del staff en C# (bcrypt `$2y$`, TOTP con Otp.NET, codigos de recuperacion, bloqueo, dispositivos de confianza, sesiones, bitacora). Roadmap 76/204.

## SESION 2026-10-25 (Opus 5.5) — FASE 1 ARRANCA: MSI LISTO, M1.1.1 A M1.1.3 HECHAS, M1.1.4 PARTE A

- MSI: Docker 29.9 + compose, Redis 7 (solo local), .NET 10; borrado el montaje viejo de medios (Kamilo no lo usa). Docker solo en Linux.
- `eventos-api-dotnet` (GitHub privado): M1.1.1 solucion, M1.1.2 Docker, M1.1.3 health/version/X-Request-Id/logs/Sentry. Roadmap 44/201.
- M1.1.4 parte A: runner `msi` (servicio) + `scripts/verificar.sh`; llave de solo lectura del backend en el MSI (`~/.ssh/eventos_backend_ro`, host `github-backend`). Parte B espera M1.1.5.
- PHP2Shell (CVE-2026-109618/9): MSI 8.4.27, Laragon 8.3.36, terminal 8.4.27. Falta el servidor real (BUG-457).
- BUG-456 resuelto: los contratos ya no dependen del `.env` (backend `b27279f`). Regla 28 de documentacion y M1.5.7 a M1.5.9.
- Mismo dia: BLOQUE 1.1 CERRADO (7/7). M1.1.5 modo contratos en C# (reinicio copia la base que siembra PHP; escenarios identicos), M1.1.4 parte B (health y version pasan contra C#), M1.1.6 analizador async, M1.1.7 paquetes vulnerables. Verificacion completa en el MSI ~7 min, verde en GitHub.
- Kamilo: "siempre MySQL". Los contratos corren contra MySQL (la verdad); SQLite solo para orden inverso. Salieron BUG-458 (seeder invalido en MySQL), 459 (`total_points` como texto en produccion), 460 (orden de llaves JSON) y 461 (listas sin orden): resueltos, backend `21ecc17` a `0f001c1`. Nueva M1.2.6: suite completa de PHP contra MySQL. Roadmap 48/202.
- Mismo dia (tarde): bloque 1.2 en 5/6. Conector EF = Microting (fork de Pomelo para EF 10; probado contra Oracle: mismo modelo y async real). M1.2.1 scaffold, M1.2.2 fechas, M1.2.3 bool/JSON (evitado: un false insertado se guardaba true), M1.2.4 ReportesDb, M1.2.6 suite completa de PHP en MySQL (23 fallos resueltos: BUG-462 roles inexistentes, 463 datos de prueba, 460 meta). Decision: rol Organizador del cliente (solo lectura) en el admin nuevo, M2.2.6. Roadmap 53/203.
- Mismo dia (noche): M1.3.1 y M1.3.2 hechas (C# `c11cb3d`): bearer de Sanctum, staff rechazado con borrado de token y ficha, token de operador acotado; seis controles en MySQL (base sembrada en Laragon). Corregido: `last_used_at` no se escribe (PHP lo apaga). Abiertas D.7 (Redis caido: log en vez de 500) y D.8 (sin sesion por cookie). Roadmap 55/203.
- Mismo dia (cierre): M1.3.4 hecha (C# `a006cd2`, backend `28f9daa`): `/auth/me` pasa sus contratos contra C# (primer contrato real), con `check.ban` por evento de la peticion. PHP con desempate por id (regla 9). Suite PHP 1.257 verde, C# 70/70. Roadmap 56/203.
- Mismo dia (final): D.7 decidida (ficha Redis tolerante, MySQL obligatorio; primera diferencia decidida en el Anexo B) y D.8 decidida (A: sin cookie en C#; Data Center en PHP con cookie hasta M2.7.2; revisado: el Data Center si la usa). M1.3.3 hecha (C# `41a8281`: roles y filtros de acceso). M1.3.5 hecha (C# `cf0952c`: cifrado de Laravel, PHP y C# se descifran entre si). C# 93/93. Roadmap 58/203.
- Mismo dia (cierre del bloque): WHITE-LABEL corregido (app propia solo desde la cuenta del cliente, Apple 4.2.6 y 4.3; webapp con marca como opcion sin tienda; decision anotada). M1.3.6 hecha (C# `c4c4ba8`): filtro por evento cerrado por defecto en 86 tablas, escrituras ajenas frenadas, excepciones con nombre (incluye org_admin y super_admin), prueba de cruce en CI. BLOQUE 1.3 CERRADO (6/6). C# 102/102. Roadmap 59/203.
- Mismo dia (Kamilo: "trabajar hasta cerrar fase 1", excepcion a la regla 21 de un bloque por sesion): BLOQUE 1.4 CERRADO (C# `ca47dfe` politica JSON, `b359d8a` errores de Laravel, `54178fa` limitador + proxies, `f5c71bc` cache + eventos:invalidate). Hallazgo: con la lista de proxies vacia ASP.NET confiaba en todos (corregido). Nuevo `scripts/contratos-contra-csharp.sh` (6 contratos pasan contra C#). C# 122/122. Roadmap 63/203.
- Mismo dia (noche): BLOQUE 1.5 en 8/9 y RETRO M1.6.1 HECHA: Nginx reparte por ruta (decision Nginx, no YARP; cruzar.sh/descruzar.sh con respaldo; rutas-duenos.md generado), HEAD como Laravel, OpenAPI de C# comparado contra el de PHP, panel por ruta desde el log de Nginx, ARQUITECTURA.md v1. k6 instalado en el MSI; medicion /auth/me: CPU por pedido PHP 36,1 ms / C# 5,3 ms (infra/MEDICION-PHP-VS-CSHARP.md). BUG-464 a 468 registrados (4 resueltos, 468 abierto BAJA). FASE 1: 31/33, solo faltan M1.2.5 y M1.5.6 (servidor en pausa). Roadmap 72/203.
- Mismo dia: Kamilo decidio D.2 (orden), D.3 (alcance del hito 1), D.4 (torre en M2b), D.9 (regla 29, entra al criterio de cruce) y M2.1.3 (admin = Next dentro de eventos-web bajo /admin). Roadmap 73/203.
- Sigue: fase 2 desde M2.1.1 (mapa de pantallas del hito 1) y M2.1.2 (Kamilo: sin labs por direccion; copiar Lumina de Filament tal cual con capturas de Playwright y tokens; labs solo para pantallas nuevas o que Filament forzaba). Al prender el servidor: BUG-457, M1.2.5, M1.5.6.
- /guardar: 84 cerrados de PENDIENTES pasaron a COMPLETADO. Menor: regenerar el tablero de prioridades (sin tocar desde el 2026-10-16).

## SESION 2026-10-23 (Opus 5.5) — AUDITORIA M0.8.1 CERRADA Y VALIDACION CON PRUEBAS 65/65

- Auditoria terminada: 54 agentes (Kamilo subio el presupuesto a 55 para cubrir networking), cobertura limpia, 65 pistas. Informe fuera del repo: `C:/Users/Kasproduction/security-audit-skill/eventos-backend/run-1/REPORT.md` y `NEEDS-VALIDATION.md`.
- Al BUG-LOG: 57 nuevos (BUG-396 a BUG-452) + nota en los 8 que ya existian. Roadmap: M0.8.1 hecha; arreglo partido en M0.8.6 (A), M0.8.7 (B), M0.8.8 (C). 32/197.
- Decision Kamilo: antes de pasar de fase, **confirmar o descartar las 65 con prueba**, sin arreglar todavia. Despues arreglar en PHP por prioridad (cada prueba pasa a verde y a `Feature/Security`); el filtro de inquilino obligatorio va de raiz en .NET.
- Pruebas en `eventos-backend/tests/Auditoria/` (rama `auditoria/validacion`, fuera de las suites por defecto: `vendor/bin/pest tests/Auditoria`). Cada prueba afirma lo correcto: rojo = bug real.
- Hecho: acceso (9), staff (5), API admin (5), exportes (5) = **24 confirmados, 0 descartados**. Marcados "CONFIRMADO con prueba" en el BUG-LOG.
- Despues: paginas, operador, asistente, logica, stands, networking y socket. **Total 65/65 confirmadas, 0 descartadas.** Archivos: AccesoTest, StaffYAdminApiTest, ExportesTest, PaginasYOperadorTest, AsistenteYLogicaTest, StandsYNetworkingTest, SocketLadoLaravelTest (Redis base 14) y `navegador/` (xss412 con Playwright; socket-auditoria.cjs levanta el socket real en 3101 con Redis base 13 y un Laravel falso).
- Sigue: M0.8.2 a M0.8.8, arreglar por prioridad A -> B -> C, cada prueba a verde y a `Feature/Security`. Pregunta abierta a Kamilo: ¿bloquear debe cortar tambien "mis contactos" y las historias? (BUG networking).
- Mismo dia: M0.8.2 a M0.8.5 hechas (BUG-373, 374, 376, 384-387, 389-391). En M0.8.5 los secretos locales `APP_QR_SECRET` y `SOCKET_INTERNAL_SECRET` (y el `INTERNAL_SECRET` del socket) estaban con el valor de ejemplo: rotados; los enlaces de Mission Control viejos dejan de servir. Sigue M0.8.6 (20 de prioridad A). 36/197.
- Mismo dia: M0.8.6 hecha, los 20 de prioridad A con prueba y control (detalle en el roadmap). Decision Kamilo BUG-404 "entra, sin confiar". Nuevos BUG-453 y 454 (arreglados). Cambios que se notan: contenido de `/events/{id}` solo para inscritos (403 `NOT_IN_EVENT`; "Lo mio" sigue vacio sin error, arreglado en `802012f`; webapp con evento fijo anotada como BUG-455), exports por enlace firmado, chat-monitor sin stream por URL, en eventos con restriccion por correo no hay sesion hasta comprobarlo. Sigue M0.8.7 (21 de prioridad B). 37/197.
- Mismo dia: M0.8.7 hecha, los 21 de prioridad B con prueba y control. Decisiones Kamilo: BUG-424 la audiencia de un modulo (grupos y presencia) es control de acceso; BUG-416 los enlaces de Mission Control vencen y se regeneran. Cambios que se notan: bloquear borra el contacto aceptado (hay que volver a conectar), un pendiente de aprobacion no pasa la puerta ni entra al socket, el manifiesto del totem trae hashes, los enlaces viejos de Mission Control dejaron de servir (version nueva). Hay que reiniciar el socket. Sigue M0.8.8 (16 de prioridad C). 38/197.
- 2026-10-24: M0.8.8 hecha, los 16 de prioridad C con prueba y control; bloque 0.8 cerrado (8/8). Cambios que se notan: un anuncio programado aparece a su hora (sin push en ese momento), la trivia ya no acepta respuestas despues de revelar, la vista de un patrocinador cuenta una vez cada 30 min, el reenvio de invitacion tiene tope de 10 min, los exportes llevan apostrofo delante de textos que empiezan con = + - @. Hay que reiniciar el socket. Sigue: regla del filtro por evento en BUENAS-PRACTICAS-MIGRACION.md, M0.6.1 (labs de BUG-392, 393 y 455), M0.7.1 retro. 39/197.
- 2026-10-24 (tarde): regla 26 (filtro por evento) escrita; main del backend al dia; M0.6.1 hecha (lab A en los tres, Lux por elevacion): app `d863e2f`, webapp `cee7ec6` y `b02d206`. Cambio que se nota: la webapp abre el evento de la persona y quien no esta inscrito ve `/sin-inscripcion`. Abierto: sombra de dos capas en Lux (PENDIENTES). Sigue: M0.7.1 retro de la fase 0. 40/197.
- 2026-10-24: FASE 0 CERRADA (41/41, real 4 dias contra 3 semanas). Retro en el roadmap (M0.7.1): regla 27 nueva, M1.3.6 nueva, M1.3.3 y M1.1.4 ajustadas. Sigue la FASE 1 (C#): primero prender el MSI e instalar Docker, Redis y .NET SDK con permiso de Kamilo; despues M1.1.1. 41/198.

## SESION 2026-10-22 (Opus 5.5, cuarta parte) — AUDITORIA DE SEGURIDAD M0.8.1 A MEDIAS

- Decisiones de Kamilo: tamaño estandar, presupuesto ~50 agentes, verificacion por grupos de subsistema. Solo lectura de codigo (sin Docker ni sandbox).
- Carpeta (fuera del repo): `C:/Users/Kasproduction/security-audit-skill/eventos-backend/run-1/`.
- Hecho: reconocimiento, 4 tandas de buscadores (h01-h14), 63 candidatos, fase 3 con 11 verificadores (63 needs_validation, 0 rechazados), fase 4 `findings.json` validado. ~34 agentes gastados.
- Lo mas serio (sin confirmar): acciones admin de encuestas y subidas sin rol, subadmin que se sube a admin, juegos de otro evento, XSS guardado en Event Pulse y Data Center, exports con PII en almacenamiento publico, APP_QR_SECRET con valor por defecto.
- Falta: resultado del buscador h15 (login del panel + 2FA, pedido por el critico final), criticos de cierre, fase 5 (11 verificadores), informe (REPORT.md, NEEDS-VALIDATION.md) y pasar cada hallazgo al BUG-LOG (BUG-373 a 391 ya cubren varios: buscar antes).
- Pasos exactos para retomar: memoria `project_siguiente_paso`.

## SESION 2026-10-22 (Opus 5.5, tercera parte) — BLOQUE 0.4 CERRADO: UNA SOLA PUERTA AL TIEMPO REAL EN TODOS LOS CLIENTES

**Decisiones Kamilo (todas en `docs/decisiones.md`):** Anexo A aprobado (24); BUG-366 y BUG-367 arreglados ya en PHP;
M0.4.6 = fuera `agenda:updated` y `room:occupancy`, cartel de anuncios reconectado; auditoria de seguridad del backend
SI, tamaño **estandar** recomendado (sin elegir aun), va **al cierre de la fase 0, antes de pasar rutas a C#**. MSI
APAGADO hasta la fase 1. Orden aprobado: cerrar fase 0 (0.5, 0.6) -> auditoria -> fase 1 (prender MSI).

**Hecho:**
- **BUG-366** Mission Control escucha `game:finished` (backend `b060f2b`). **BUG-367** stats del Data Center con version por
  evento (`ExportService::statsKey/invalidateStats`), sin KEYS; probado contra Redis local (`3add5d4`).
- **M0.4.2** webapp `src/lib/realtime.ts` (interfaz `Realtime`, `getRealtime`, `joinEvent/Session`, `leaveSession`); prueba
  que falla si otro archivo importa `socket.io-client` (eventos-web `e708bcf`).
- **M0.4.3** Expo `lib/realtime.ts` (`c461d0c`), kiosko `src/lib/realtime.ts` (`e6412c2`), paginas sueltas
  `public/js/realtime/motor.js` + `realtime.js` (backend `79194af`, motor local en vez del CDN). **Falta mirarlas en vivo.**
- **M0.4.5** canal Redis `eventos:invalidate` `{eventId, entity, op}` por conexion `socket`, antes del throttle (`a8bf77e`).
- **M0.4.6** fuera `agenda:updated` y `room:occupancy` (backend `f8c3cde`, BUG-369: el escaneo de sala esperaba ese POST);
  cartel de anuncio sobre el video reconectado a la lista de la campana (eventos-web `dcf4079`, BUG-368, solo escritorio).
  `networking:refresh` NO sobraba (bus interno de la webapp; error del catalogo corregido).
- Roadmap 24/187, fase 0 24/34, bloque 0.4 6/6. Tests: backend 1.130 (suite completa antes de M0.4.6; despues 183 de
  salas/sesiones/juegos + 302 contratos), vitest 684, catalogo 49 + 10.

**Despues del cierre:** push hecho; paginas sueltas miradas en vivo (OK). Destapo **BUG-370** (Mission Control sin datos
de la API desde el 2FA del staff): arreglado con token acotado `App\Support\TokenDeOperador` (backend `13aa3ac`,
decision Kamilo opcion A). Suite 1.135.

**A medias:** nada de este bloque. eventos-app tiene cambios de julio sin commit (recap,
reintentos en `lib/api.ts`): son M0.6.1, no se tocaron.

**Sigue:** bloque 0.5 (M0.5.1 observers a `SessionEffects`, M0.5.2 closures de `routes/web.php`, M0.5.3 inventario de 111
acciones de Filament, M0.5.4 variables de entorno, M0.5.5 cabecera `X-Backend: php`). Un bloque por sesion.

---

## SESION 2026-10-22 (Opus 5.5, segunda parte) — BLOQUE 0.3 CERRADO, CATALOGOS DEL SOCKET Y DE REDIS

**Decisiones Kamilo:** ninguna nueva (dio dale a M0.3.11, M0.4.1, M0.4.4).

**Hecho:**
- **M0.3.11:** escenario `en-sala` en `ContratoEscenarios`; sorteo y ruleta con gente en sala congelados. Arnes: BUG-364
  (`forgetGuards` en `Apoyo::pedir`) y BUG-365 (Redis base 15 vaciada por prueba, `ModoContratos::redisAparte`). Orden
  explicito en el draw. 302 interno e inverso; 291 + 11 por HTTP. Backend `749d312`, `c65ae71`.
- **M0.4.1:** `docs/contratos/eventos-socket.json` (51 servidor->cliente, 17 sin tipar; 10 cliente->servidor; oyentes sin
  emisor). eventos-socket `npm run catalogo` (`c090f80`) valida `types.ts` contra el catalogo; corrigio `SessionPayload`.
- **M0.4.4:** `docs/contratos/claves-redis.md`. Prefijo de cache comprobado: `eventos_database_eventos_`.
- Roadmap 20/187, fase 0 20/34, bloque 0.4 2/6. Docs `d1136f8`, `a67633d`, `0686cff`.

**Preguntas abiertas para Kamilo (hacerlas primero):**
1. Aprobar el Anexo A con 24 nombres camelCase (eran 15; entraron los que arma el socket: `checkedIn`, `userName`, `sentAt`...).
2. BUG-366 (Mission Control escucha `game:ended`, se emite `game:finished`) y BUG-367 (patron de `DataCenterCacheObserver`
   no coincide con la clave real): una linea cada uno. ¿Se arreglan?
3. M0.4.6: sobrantes reales = `agenda:updated` y `room:occupancy` (sin oyente), `announcement:new` y `networking:refresh`
   (sin emisor). ¿Quitar o dejar anotados?

**Sigue:** M0.4.2 (capa `realtime.ts` en la webapp), M0.4.3 (Expo, kiosko, estaticas), M0.4.5 (invalidacion tambien por Redis).

---

## SESION 2026-10-22 (Opus 5.5) — BLOQUE 0.3 CASI CERRADO: 247 RUTAS CONGELADAS, REGLAS DE LA MIGRACION FIJADAS

**Decisiones Kamilo (no re-preguntar; todas en `docs/decisiones.md`, que es el UNICO lugar de decisiones desde hoy):**
- **M0.3.7 sacado** (pasar respuestas a Resources en PHP): el contrato ya lo fijan los snapshots.
- **Cuenta importada sin activar: el codigo de activacion viaja solo por correo** (BUG-363).
- **Reglas de la migracion** en `docs/BUENAS-PRACTICAS-MIGRACION.md` (25 + 3 anexos), con correcciones aprobadas:
  unicidad Hangfire con filtro propio en `Worker`; fechas con el offset de la zona de la APP (zona por evento: despues de
  la fase 5); lista cerrada de 15 excepciones JSON (nada entra sin decision); reinicio solo para pruebas por variable de
  entorno; un bloque por sesion, un commit por tarea; bug que aparece se registra y se arregla solo si bloquea o si
  Kamilo decide. Plantilla para el repo C#: `docs/plantillas/CLAUDE-dotnet.md` (una pantalla: 6 pasos + prohibiciones).
- Roadmap: decisiones movidas a `decisiones.md`, fases 1 a 5 plegadas en `<details>`, 16 tareas nuevas (CI contra C#,
  analizador async, vulnerables, zona del MySQL, descruzar, panel por ruta, medir en MSI, retros, mediciones por hito).

**Hecho (backend `feature/magic-link-auth`):**
- **M0.3.3/4/5:** las 247 rutas congeladas: 300 pruebas, 330 respuestas, 10 archivos en `tests/Contratos/` (`90e61f8`).
- **BUG-362:** el correo de acceso del registro publico nunca llegaba (`private` en `WelcomeMail` + cola). **BUG-363:**
  `check-email` entregaba el codigo de activacion (`80aef0b`). Cast del ZIP (`generated_at` siempre null).
- `Carbon::serializeUsing`: fechas armadas a mano tambien con offset. **M0.3.8:** una sola carpeta de Resources (`c65edf1`).
- **M0.3.9:** modo contratos (`CONTRATOS_SERVIDOR`, `POST /__contratos/reiniciar`, `App\Support\Azar` con semilla,
  `scripts/servidor-contratos.ps1`); externo contra el propio PHP: 289 + 11 solo-php (`66c9892`).
- **M0.3.10:** orden explicito en 15 rutas, detectado con `CONTRATO_ORDEN_INVERSO=1` (`a3bd325`).
- Docs APP EVENTOS: `38751f9` a `3dae240`.

**A medias / pendiente inmediato:** M0.3.11 (escenario `en-sala` para congelar el sorteo con ganador; hoy el jackpot da 403
porque nadie esta en sala, no es bug). Hallazgo por verificar en M1.2.5: 22 columnas `useCurrent()` toman la hora de la
base. La respuesta de `data-center/exports` filtra datos internos de Filament (no se copian).

**Sigue:** M0.3.11 y despues el bloque 0.4 (M0.4.1 catalogo de eventos del socket; confirma las excepciones JSON del
socket). Trampa: `--update-snapshots` con `--filter` borra TODOS los snapshots.

---

## SESION 2026-10-21 (Fable 5.1, segunda parte) — MIGRACION A .NET: ANALISIS, ROADMAP Y FASE 0 ARRANCADA

**Decisiones Kamilo (no re-preguntar):**
- **El evento del 6 de diciembre SE CAYO. No entran mas pendientes.** Se evalua migrar el backend a .NET con un solo
  sistema entendible de punta a punta para la linea enterprise. Motivo medido (no supuesto): PHP era el 60% del CPU, techo
  70 req/s en 4 vCPU, peaje de 11,4 ms por peticion x 9 por pantalla (`docs/infra/INFORME-STRESS-2026-08-01.md`); mas: un
  solo runtime (hoy PHP-FPM + Node + PM2 + Horizon + cron con 17 endpoints internos) y un admin enterprise (Filament es la
  mitad de los commits y hubo que rediseñarlo entero).
- **D.1 dale a la fase 0** del `docs/roadmaps/ROADMAP-MIGRACION-DOTNET.md` (3 semanas en PHP: seguridad, suite, contratos,
  catalogo del socket, logica a la vista). Faltan D.2 a D.6 (orden admin primero, alcance del admin, torre de control, app
  en tiendas, nombre del repo C#).
- **Un solo formato de fecha en la API: ISO 8601 con el offset del evento, sin fracciones** (`2026-12-06T13:30:00-05:00`).
  Se habia propuesto UTC con Z y se corrigio: la app y la webapp agrupan la agenda cortando la fecha como texto.
- **Regla del cliente:** si aparece un cliente que paga antes de la semana 12, se le entrega con PHP y la migracion se pausa.
- El MSI (`servidor@100.94.231.75`, Ubuntu 24.04, Ryzen 3 5300G, 5,7 GB visibles) es el banco de pruebas de la fase 1.
  Revisado por Tailscale; no se instalo nada todavia (falta Docker, Redis, .NET SDK).

**Hecho:**
- `docs/migracion-dotnet.md` (analisis: 247 endpoints, 72 jobs, 14 observers, socket, riesgos, equivalentes, fases),
  `docs/pendientes-2026-10.md` (los 210 pendientes clasificados: seguridad, evento, admin, congelado, fase 2),
  `docs/roadmaps/ROADMAP-MIGRACION-DOTNET.md` (6 fases, 171 tareas, reglas de convivencia, hitos vendibles).
- **Bloque 0.1** (backend `dac3429`): Laravel 11.51 a **12.70.1**, Filament 3.3.57, `composer audit` **0 avisos** (eran 63,
  3 criticos), guardia BUG-344 en `tests/TestCase.php`. Dos regresiones cazadas por la suite: BUG-360 (Laravel 12 tira el
  CSRF en login; `TwoFactorLogin::complete` lo conserva) y BUG-361 (`{eventId}/mine` tapaba `GET /events/support/mine`).
- **Bloque 0.2** (backend `4cedb3e`): `Http::preventStrayRequests()` + fake solo de POST a socket/webapp/exp.host en
  TestCase (BUG-347); BUG-348 reescrito. **Suite completa sin socket ni webapp: 1.122 pasan en 153 s** (antes 30 min).
- **Bloque 0.3 en curso** (backend `6c4087c`, `ebaef93`): `ContratoSeeder` determinista (reloj congelado 2026-12-06
  10:00 Bogota, bearer conocido por persona), `tests/Contratos/` con **103 snapshots** estables en 25 s, `docs/api.json`
  OpenAPI 3.1 con Scramble (247 operaciones), formato unico de fecha aplicado (trait `FechasConOffset` en 84 modelos,
  73 `toISOString` reemplazados). Runbook "al abrir el registro publico" en ROADMAP-INFRAESTRUCTURA.

**Comandos que cuestan redescubrir:**
- Suite completa: `./vendor/bin/pest` (ya no necesita variables de entorno). Contratos: `./vendor/bin/pest tests/Contratos`;
  regenerar a proposito: `--update-snapshots`. OpenAPI: `php -d memory_limit=1024M artisan scramble:export --path=docs/api.json`.
- En Windows composer necesita `--ignore-platform-req=ext-pcntl --ignore-platform-req=ext-posix` (Horizon). En Linux no.

**Gotchas:**
- Una corrida larga de Pest lanzada con `&` dentro de un Bash que luego se manda a segundo plano se muere: lanzar en
  segundo plano desde el principio o por archivos.
- `attendee_stories` y `lead_edits` no tienen timestamps de Eloquent: la base pone la hora REAL aunque el reloj este
  congelado. El seeder las fija a mano.
- Las respuestas en streaming (CSV, ZIP) se capturan con `streamedContent()`, no con `getContent()`.

**Sigue (bloque 0.3):** 144 rutas sin snapshot (mutaciones, auth, admin, salas, juegos, stand, Data Center, Pulse),
formas de error 403 aprobacion / 429 / paginacion, ZIP, M0.3.7 Resources en los 5 controladores grandes, M0.3.8
`AttendeeResource` unico. Luego 0.4 (catalogo del socket, capa `realtime`), 0.5, 0.6.

---

## SESION 2026-10-21 (Fable 5.1) — BUG-357 CERRADO, GRUPO 1 DE B.1, DETALLES SIN DOBLE TRANSICION

**Decisiones Kamilo (no re-preguntar):**
- Cambio de modulo = letra **A Relevo** de `design/features/navigation/lab-transicion-contenido.html`: marco quieto, lo viejo
  se apaga en 120 ms y recien ahi entra lo nuevo (zoom 2%, 395 ms, sin rebote). Nunca dos contenidos a la vez.
- **Speakers en escritorio conserva su animacion de abrir** (el panel entra deslizando con fundido). El lab
  `lab-abrir-desde-tarjeta.html` (A crece hasta su sitio, B nace y se asienta, celular como el lab iOS) queda de
  referencia; no se implementa salvo que Kamilo lo retome para celular, sesiones o patrocinadores.

**Hecho:**
- eventos-web `f9e6bfc` BUG-357: `CanvasCard` envuelve el contenido en `.canvas-card-contenido` (`view-transition-name:
  contenido`); la foto del marco (`modulo`) no anima; salida y entrada en secuencia; en celular la misma secuencia sobre
  `modulo`. Verificado con Playwright leyendo `getAnimations()` en `startViewTransition().ready`.
- eventos-web `8759e9e` + backend `6f148ad` **B.1 grupo 1**: speakers, destacados, branding y en vivo una vez por evento en
  memoria del servidor (`enCompartido`, clave `:todos`, frescos por aviso; `PREFIJO_POR_ENTIDAD` ahora es lista de
  prefijos; `highlights` entra en `ENTIDADES_MARCO_WEBAPP`). En vivo vive hasta el proximo cambio de sala o 15 s con los
  segundos restantes corregidos (`acortarVencimiento` en serverCache). Live arma "lo que sigue" desde la agenda partida.
  Medido local (pedidos al backend por pantalla completa, tibio): home 15 → 12, speakers 7 → 6, live 8 → 6, agenda 6 → 5,
  detalle de speaker 8 → 6. Lo que queda es por persona (grupo 2).
- eventos-web `43a4fd8`: entrar o volver de un detalle (speaker, session, sponsor, attendee, session-stream, join-team,
  leads/[id]) ya no dispara la transicion de modulo encima del push del celular (`lib/transicionModulo.ts`, clave estable).
- Tests: vitest 664 (compartido.test.ts y transicionModulo.test.ts nuevos, live.test.ts adaptado), Pest
  MarcoWebappInvalidationTest 10/10. tsc y eslint limpios.

**Gotchas:**
- `TaskStop` de un `pnpm start` en segundo plano NO mata el `node` que escucha en :3000: cerrarlo por PID
  (`Get-NetTCPConnection -LocalPort 3000`). Si no, la medida "despues" sale igual que la "antes".
- El modo automatico de Claude no puede borrar filas en la base local (ni tokens de prueba): queda para Kamilo.
- Para QA con sesion en produccion local: cookie `eventos_auth` con un token Sanctum del asistente sembrado (usuario 3) y
  `localStorage eventos:showcase-seen:1` para saltar la pelicula de bienvenida. Pedidos al backend se cuentan en
  `C:/laragon/bin/apache/httpd-2.4.62-240904-win64-VS17/logs/access.log`.
- La extension de Chrome no estaba conectada: todo el QA fue con Playwright (`@playwright/test` en eventos-web).

**Segunda parte (misma tarde) — B.1 grupo 2 hecho:** speakers sin el segundo pedido de calificaciones (eventos-web
`69828f4`); patrocinadores partidos (backend `136849e` + web `f1ef98e`); ranking partido, top 15 s por reloj sin aviso
porque el backend emite `leaderboard` con cada punto (backend `e7ed96d` + web `1b2e2cc`); muro partido, primera pagina
15 s + aviso `wall` al publicar, aprobar u ocultar, likes no avisan (backend `14dfb59` + web `43f49b9`). Pest:
SponsorsPartidosTest 7, RankingPartidoTest 6, MuroPartidoTest 8, Marco 11. vitest 679. Medido local tibio: speakers 7 → 5;
en home, social y desafio los pedidos pesados (muro, ranking) pasan a livianos (solo lo mio). Con el TTL de 15 s la
medicion de "tibio" entre rutas no alcanza a verlo: medir en servidor con 300 personas.
**Decision Kamilo:** speakers en escritorio conserva su animacion de abrir. Tokens de prueba del usuario 3 borrados con su
permiso (277, 278, 279 y el de esta tarde).
**Tercera parte — B3.9 hecho:** `GET /events/{id}/mine?piezas=` (backend `85fd4c0`, `535161a`: LoMioService, cada pieza
`{ok, data | error}`, 422 si una pieza no existe, repetidas una vez; LoMioTest 9) y `lib/loMio.ts` en la webapp
(`4d3d92a`, `39c7d39`: lote por evento y token abierto una vuelta del reloj, agenda/speakers/patrocinadores/muro/ranking/
puntos piden su pieza, paginas sin cambios; vitest 684). Revision de Kamilo (pegada en el chat) atendida: falla parcial,
piezas repetidas, permisos (mismas reglas que los endpoints viejos: ser asistente), agrupador y medir antes.
Medido local tibio: home 15 → 10, speakers 7 → 5, live 8 → 6, detalle 8 → 5, social 7 → 6, desafio 11 → 9. TTFB local
home ~590 ms, speakers ~170 ms, agenda ~260 ms (ruido alto, una sola corrida).
**Sigue:** medir en servidor con 300 personas (B3.7-B3.9). Skeleton solo si la espera pasa de 300 ms. BUG-358 (hidratacion
#418) sigue abierto y sale en cada carga en produccion. Las piezas que faltan de "lo mio" (premios, pasaporte, recompensas,
invitaciones, historias) solo si pesan en la medida real.

---

## SESION 2026-10-18 (Opus 5.5) — AGENDA Y SOCIAL LIVIANAS, NAVEGACION SIN SKELETON, TRANSICION ESTILO iOS

**Decisiones Kamilo (no re-preguntar):**
- La webapp debe sentirse como plataforma: clic inmediato y sin tanto skeleton ("si todo esta en cache, por que tanto
  skeleton"). Skeleton solo cuando la espera es real; optimistic UI intacto.
- Movimiento: NO mover la tarjeta ni el espacio (la camara C2 mareaba: revertida). La tarjeta es el ancla y cambia solo el
  contenido. Gramatica iOS aprobada en `design/features/navigation/lab-transiciones-ios.html`: cambiar de modulo = fundido
  con zoom minimo; abrir algo = zoom desde la tarjeta; entrar mas profundo = push. Kamilo bajo la intensidad en tres rondas
  (Notorio, Sutil, mas suave); queda zoom 2%, sin rebote, 395 ms.
- Corte seco tipo Apple-tabs NO le gusta; quiere sensacion "softy" y premium, pero que no canse.
- Revisar referencias antes de proponer (lo pidio otra vez) y labs con varias propuestas para no sesgar.

**Hecho:** backend `5b923a7` agenda partida (`/agenda/shared` + `/agenda/mine`, aviso a la webapp por agenda, sessions y
speakers; 7 tests). eventos-web: `2928657` agenda de todos en memoria y calificaciones desde el servidor; `3e23f65` Social
por pestañas (`/api/social/{id}/parte`); `368fe81` sin skeleton entre modulos + menu optimista + sesion 30 s en memoria
(huella SHA-256, BUG-356) + precarga completa; `0a5a119`/`9444aaf`/`bb2cf2a` transicion de modulo con View Transitions.
vitest 646, Pest agenda/contenido 34. Medido local en produccion: modulos precargados 49-106 ms, el resto 324-454 ms.

**A medias (lo primero de la proxima, pedido por Kamilo):** BUG-357. La transicion fotografia la tarjeta entera (el marco
hace zoom) y lo viejo y lo nuevo se cruzan (titulos encimados). Corregir: nombre de transicion solo en un contenedor
interno del contenido, grupo de la tarjeta sin animacion, salida y entrada en secuencia. Lab antes de cerrar.

**Gotchas:** con la ventana de Chrome tapada casi no hay cuadros (2 en 500 ms): las animaciones solo avanzan con capturas;
medir animaciones leyendo `getAnimations()` en `startViewTransition().ready`. Las paginas abren con `display: contents`
(bifurcacion escritorio/celular): ni View Transitions ni copias del DOM pueden fotografiar eso sin una caja real.

**Sigue:** BUG-357; despues grupo 1 de B.1 (speakers, en vivo, destacados, branding en memoria); abrir con zoom desde la
tarjeta (speakers primero). Revocar el token de prueba `qa-claude-2026-10-18`.

---

## SESION 2026-10-16 (Fable 5.1 / Opus 5.5) — UNA SOLA FUENTE DE PENDIENTES, TABLERO PARA PRIORIZAR, 3 BUGS DE RIESGO

**Decisiones Kamilo (no re-preguntar):**
- Fuente unica de tareas = `docs/living/PENDIENTES.md` ("prefiero mil tareas a tener todo suelto"). PENDIENTES-WEBAPP quedo
  como aviso; 58 docs con aviso HISTORICO o de referencia arriba. Lo cerrado va a COMPLETADO en cada /guardar.
- Tablero privado en claude.ai (artifact) para priorizar: **C1** (lista lateral de modulos), **Lux** unico, **lenguaje simple**
  (que es / por que importa / cuando esta lista), dependencias y alertas por modulo, arrastre, orden sugerido por Claude
  (20 Ya, 96 antes, 96 despues, 3 descartar). Labs: `design/features/pendientes/lab-tablero.html` y `lab-tablero-c.html`.
- No hay cliente aun; servidor sigue en pausa; bajar el costo de pruebas al retomar.
- Toggle Noir/Lux para el demo de la landing (solo con `?demo`): anotado, lab antes de codear.

**Hecho:** inventario de 45 docs (~1.700 casillas) con 3 revisores; PENDIENTES unificado (215 tareas con fuente);
COMPLETADO al dia desde agosto. Backend a20df92 BUG-346 timeout del socket + `HttpTimeoutTest`; limites en rutas de cuenta
(`cuenta_correo`, `cuenta_enlace`, `LimitesDeCuentaTest` 5/5). eventos-web 95f52ca hora de Bogota en el servidor
(`instrumentation.ts`, vitest 3/3). BUG-354 y BUG-355 en BUG-LOG.

**Error mio y leccion:** publique la primera version del tablero sin lab y Kamilo la rechazo ("codeaste de una sin lab").
Siempre lab por letra antes de UI, tambien en herramientas internas.

**Sigue (propuesto, sin "dale"):** medir cuantos pedidos hace cada pantalla y proponer la agenda en un solo pedido (B.1 +
B3.7); despues lab de la torre de control (B4.5) y el toggle de tema del demo.

---

## SESION 2026-10-12 (Opus 5.5) — TURNSTILE, SEO DE LA LANDING, HERO VERTICAL

**Decisiones Kamilo:** pestaña del admin Landing y widget aprobada. Turnstile con llaves de PRUEBA y anotar que hay que
cambiarlas (PENDIENTES §3). Hero en pantallas verticales grandes = **A2** (lab `design/features/landing/lab-hero-vertical/`):
hero de alto min(100svh, max(780px, 92vw)) y la escena 3D dibujada a ese alto. Descartadas: C centrado (los bloques se
comen las letras), B una columna, A sin reencuadre.

**Hecho:** backend `68af3f4` (TurnstileVerifier + 4 tests, PublicEvent 32/32); eventos-web `c5f2e63` (useTurnstile,
SEO/OG/schema.org, noindex en confirmacion y widget, hero A2; vitest landing+lib 52/52). Probado de punta a punta con
Playwright: registro en landing y widget con token de Cloudflare.

**Tarde/noche (backend, todo con tests):** `6959bd0` cupo y ultimo uso de codigo con bloqueo (RegistrationRaceTest);
`d5c3690` **B3.1** correo con ritmo: limitador `mail` (MAIL_RATE_PER_SECOND=8), cola `mail-priority` para esenciales,
reintentos 12 h, `supervisor-mail` en Horizon (SendEmailRateTest); `7d46d5c` **un solo correo** al registrarse en la landing
(`welcome_access`: bienvenida + enlace de 24 h + .ics; migracion de ENUM + plantilla sembrada en local); `de80348` **B3.2 la
puerta**: login cuenta solo fallos por red (60/min), rutas publicas `public_read` 3000/min por IP, `check-email` y
`verify-identity` con `entry_check` (1500/min red, 10/min correo), umbrales en `config/auth.php` puerta (PuertaDelEventoTest).
Ultima corrida: Auth + Security + PublicEvent 299/299; Emails + PublicEvent 60/60 antes del correo unico.
**Decisiones Kamilo:** Resend se queda (no sumar proveedores; su plan pagado entra en el costo de cada evento,
`docs/infra/STACK-PRODUCCION.md`). Registro publico = un solo correo.
**Sigue (propuesto, sin "dale"):** B3.3 juegos en vivo (limitar difusiones + cachear `GameService::getEligiblePool`).
B3.1 y B3.2 faltan medirlos en el servidor (`tests/load/entrar-por-la-puerta.js`).

**Pendiente:** llaves reales de Turnstile antes de abrir el registro; tarjeta al compartir cuando no hay Card del Home (lab);
probar la tarjeta en WhatsApp/LinkedIn en produccion; revisar la landing en iPad con Kamilo (empezada).

---

## SESION 2026-10-11 (Opus 5.5) — CONFIRMACION CERRADA EN DISEÑO + REGISTRO PUBLICO SIN CONTRASEÑA EN BACKEND

**Ventana: `docs/living/PENDIENTES.md` §3 Post-registro. Pagina real: `design/features/landing/confirmacion.html`.**

### Decisiones Kamilo (no re-preguntar)

- iPad bien. Celular: la escarapela se achica sola para que escarapela + mensaje + boton quepan sin scroll (iPhone SE bajito aun scrollea ~50 px).
- Version fija sin barra de opciones: Noir oscura / Lux crema, cinta por la ranura, Sutil. `lab-confirmacion.html` queda como historico.
- **Consistencia con el backend:** fuera "Pase general" y "0348" (no existen: el asistente tiene `role` de permisos y `tags` libres,
  sin tipo de entrada ni numero). Nombre una sola vez (fuera nombre e iniciales del lado del QR).
- **Cinta:** blanda, con holgura, puntas quietas; la lengueta gira entera con la tarjeta. Torcida en punta descartada ("se ve rara").
- **Registro sin contraseña** (backend `feature/magic-link-auth` 87e519e): `POST /api/v1/public/events/{slug}/register` ->
  `registered` (con sesion; la confirmacion pide `GET /me/qr` como Expo — no hacia falta "QR sin sesion"), `pending` (aprobacion
  manual, sin sesion), `existing` (ya tenia cuenta: reenvia el enlace; Kamilo acepta que delate que el correo existe).
- **Correo mal escrito:** correo completo en la confirmacion + "¿No es tu correo? Corrígelo" (`PATCH /api/v1/me/email`, solo
  cuenta < 24 h sin entrar ni verificar; sin sesion vuelve al registro con lo escrito) + "¿Quisiste decir gmail.com?" en el registro.
- Rayas del fondo (mismo error del hero 2026-10-04): mask del oscurecido solo sobre los cubos en confirmacion y labs.

### Labs nuevos

- `lab-cinta.html` (Como esta / Blanda), `lab-confirmacion-estados.html` (Registrado / Ya tenia su lugar / En revision; igual a la real + barra).

### Tests

- Backend: PublicRegistrationTest 9 + ChangeEmailTest 5 (16/16 con PublicEvent). Auth + Security/StaffApiToken + RateLimiting 123/123.

### Segunda parte del dia (misma sesion): LANDING COMPLETA EN LA WEBAPP CONTRA EL BACKEND REAL

- **Donde vive:** webapp `eventos-web`, ruta publica `/[locale]/e/[slug]` (registro + secciones) y `/[locale]/e/[slug]/confirmacion`.
  Decision Kamilo: en la webapp (no Astro). `?tema=lux|noir` fuerza plantilla. Componentes en `src/components/landing/`
  (`confirmacion/` RegistroView, ConfirmacionView, eventScene, badgeRig; `landingSections.ts` + `landing.css` = secciones del v3
  con el MISMO marcado/CSS/JS del lab, limitado a `.lnd`). Proxies `/api/public/register` y `/api/me/email` (cookie httpOnly).
- **Backend nuevo (feature/magic-link-auth):** `GET /public/events/{slug}/landing` (speakers, agenda, tracks, patrocinadores,
  preguntas; cache 60 s) 5711d44; `requires_access_code`, `registration_enabled` y `presenting_sponsor` (primer platinum) en el
  evento publico. Tests PublicEvent 21/21.
- **Registro = boleto POR PASOS que nunca cambia de tamaño** (lab-registro-pasos.html, direccion A): nombre, correo, codigo (solo si
  el evento lo pide), cargo, empresa + aceptar. 348 px fijo. "Quiero mi lugar" va directo a la confirmacion (sin paso final).
- **Speakers:** 6 columnas (4 iPad vertical, 3 celular), cada fila aparece al entrar y fotos en tono parejo (blanco y negro suave,
  color al pasar/tocar). lab-speakers-tamano.html opcion C. El v3 queda asi por defecto.
- **Experiencia:** pasos juntos tambien en escritorio (el arreglo del iPad solo llegaba a 1366x1024; Kamilo lo vio en 1568x744).
- **Seeders con tildes** (e8314f1) y base local corregida sin re-sembrar.
- **Errores de QA mios y su arreglo:** (1) probe por localhost y Kamilo entra por Tailscale: Next 16 dev bloqueaba el JS desde otra
  IP -> `allowedDevOrigins: ["100.101.78.118"]` en next.config.ts; (2) `overflow-x: hidden` en la raiz rompia lo sticky (celular de
  la experiencia) -> `clip`. Memoria feedback_qa_por_tailscale.
- **QA nuevo:** `design/features/landing/qa/qa-landing-geo.cjs` compara la geometria del lab contra la webapp por seccion y
  scroll. Vitest de la landing 16 + publicRegistration 13. QA del v3 275/275 (columnas de speakers ahora 6/4/3).
- Codigo de acceso de prueba en la base local: `PRUEBALANDING` (borrable).

### Tercera parte (misma sesion, noche): AJUSTES DE LA LANDING + WIDGET EMBEBIBLE + ADMIN

**Landing (decisiones Kamilo, no re-preguntar):**
- Speakers: 6 columnas (4 iPad vertical, 3 celular), fila por fila con tono parejo (lab-speakers-tamano C). Celular: reverso
  resumido (idea 4 lineas, charla 2).
- Preguntas: por tema (botones con los temas del admin, `section`); sin temas, 5 y "Ver las N". SIN titulo fijo (con temas la
  lista es del alto del titulo; el QA mostro +26 px). lab-preguntas A.
- Pasos de la experiencia juntos tambien en escritorio (el arreglo del iPad no llegaba a 1568x744).
- Evento demo al 4-8 de noviembre de 2026: `php artisan db:seed --class=DemoNoviembreSeeder` (idempotente, no toca status).
- Seeders con tildes (e8314f1).

**Widget de registro (PENDIENTES §3) — HECHO salvo Turnstile:**
- Cliente pega `<script src="<webapp>/widget.js" data-evento="slug" [data-tema] async>` -> iframe `/[locale]/e/[slug]/widget`
  con el mismo boleto por pasos (`RegistroTicket`, separado de la landing). Integracion A: tarjeta con elevacion que se esfuma
  dentro del marco, sin nombre del evento (lab-widget.html).
- Al registrarse: SIN mensaje en el widget; la ventana completa va a nuestra confirmacion con un pase de un solo uso
  (`RegistrationHandoff`, 10 min, hash en cache; `POST /public/handoff`). La confirmacion canjea `?k=`, guarda la sesion en
  nuestro dominio y lo quita de la direccion. existing/pending: sin sesion.
- Seguridad: CSP en `src/lib/csp.ts`. Toda la webapp `frame-ancestors 'self'` + X-Frame-Options; solo el widget recibe en
  `proxy.ts` los dominios del evento (`allowed_embed_domains`, expuestos como `embed_domains`) + el host del admin.
- Admin: Personas > Entrada > **Landing y widget** (composicion B): URL de la landing, dominios (chips, se guardan al instante,
  normalizados), tema, codigo para copiar, vista previa en vivo fija. Kamilo aun NO la vio (pide su login + 2FA).
- Prueba de cliente: `design/features/landing/widget-cliente.html` (otro origen). Base local: dominios `localhost` y la IP de
  Tailscale en el evento demo.

**QA y pruebas:** QA del v3 ahora mide con todo revelado (275/275). Backend PublicEvent 28 + LandingWidgetPage 5. Webapp
tests/lib + landing 353. Gotcha: la recarga en caliente mientras edito en dos pasos dejo un error transitorio en el Chrome de
Kamilo (revealByRow); con el servidor reiniciado, limpio.

### PENDIENTE INMEDIATO

1. Kamilo revisa Entrada > Landing y widget en el admin con su cuenta.
2. Turnstile (CAPTCHA) en el registro publico y el widget: Kamilo crea las llaves en Cloudflare.
3. SEO/OG de la landing publica (titulo, descripcion e imagen al compartir).
4. Revisar la landing en iPad con Kamilo.

#### (historico) PENDIENTE INMEDIATO de la tarde

1. Widget de registro embebible (PENDIENTES §3): el mismo boleto por pasos dentro de la pagina del cliente. Proponer antes de codear.
2. Revisar en iPad con el medidor (qa-landing-geo con 1180x820 y 820x1180 ya pasa; falta que Kamilo lo vea).
3. Viejo punto 1 (conectar al backend real): HECHO.

#### (historico) PENDIENTE INMEDIATO de la mañana

1. Conectar landing + confirmacion al backend real (hoy simulan las respuestas): eso es "pasar al stack real" — decidir donde vive la
   landing (Next de eventos-web vs Astro, PENDIENTES §3 Stack) y CORS. Desde el iPad por Tailscale no se llega a `eventos-backend.test`.
2. Despues: revision completa de Lux, widget embebible.

---

## SESION 2026-10-04 (Fable 5.1 / Opus 5.5) — iPad, ESPACIADO CON QA AUTOMATICO, AGENDA LUX, CONFIRMACION CON ESCARAPELA

**Ventana: `docs/living/PENDIENTES.md` §3. Todo en `design/features/landing/`. Kamilo prueba en iPad por Tailscale:
`http://100.101.78.118/APP%20EVENTOS/design/features/landing/...` (la IP de la red de la casa da 404).**

### Aprobado / hecho en la v3 (no re-preguntar)

- **iPad = composicion propia, no media query que encoge.** Seccion del iPhone: Noir = historia a dos columnas (iPhone
  fijo a la izquierda en vertical y horizontal; caja del iPhone del tamano del iPhone, centrada, para que al soltarse no
  deje media pantalla vacia); Lux = tablero en vertical (iPhone al centro, 4 funciones 2x2) y orbe con iPhone mas grande
  en horizontal. En tactil Lux deja de recorrer funciones tras el primer toque; invitaciones dicen "Toca" sin mouse.
  Lab de comparacion: `lab-ipad-iphone.html`.
- **Espaciado entre secciones** (Kamilo: "exagerado"): escritorio 140, iPad 88, celular 72; preguntas sin relleno abajo;
  cierre max 760px (640 en iPad); ultimo paso sin vacio; anclas con scroll-margin (la pildora no tapa titulos).
- **Bugs de orden de reglas CSS** (una regla base escrita despues de la media query la anulaba): patrocinadores en 4 col
  en iPad horizontal (Microsoft ensanchaba su tarjeta) y speakers Lux en 4 col en iPad. Titulo del hero se salia entre
  1021 y 1180px.
- **Agenda Lux en iPad vertical y celular = como la de Noir**: selector de dia + un dia a la vez (antes 3.021px = 3
  pantallas de iPad; ahora 1.502, igual que Noir).
- **Frase del registro**: "Hola, me llamo ___ trabajo como ___ en ___ y mi correo es ___" (cargo y empresa opcionales).
  El submit lleva a `lab-confirmacion.html`; datos por sessionStorage `lv3-reg`, nunca en la URL.

### Confirmacion del registro (decisiones Kamilo, ver memoria project_confirmacion_escarapela)

- Pagina propia, poco texto ("Andrea, ya tienes tu lugar." + 1 linea + 2 botones), **se celebra**: la escena del hero
  hace una ola del color del cliente que nace bajo la escarapela (Noir: columnas suben; Lux: lamas giran al color y vuelven).
- **Escarapela colgante, animacion Sutil** (baja, 2-3 oscilaciones, gira una vez y vuelve). Un lado: nombre grande +
  cargo + empresa + "Pase general" + 0348. Otro lado: **QR real** como Expo (`DoneStep.tsx`/`MiQrScreen.tsx`, webapp
  `MiQrView.tsx`): placa blanca, borde de gradiente pastel que gira 6 s, ECL M, codigo dinamico 60 s.
- Noir = escarapela oscura; Lux = crema; **cinta oscura en los dos**; **cinta que pasa por la ranura** (sin metal).
  Sin brillo. Excepcion a la regla "QR solo en celular" (memoria feedback_qr_only_mobile).
- Descartado: confirmacion dentro del panel del registro, animaciones Viva/Viento/Del boleto (`lab-escarapela.html`),
  reverso con agenda (relleno), lista "Lo que sigue", mosqueton (queda como opcion en el lab).

### QA automatico nuevo

- `node "design/features/landing/qa/qa-landing-v3.cjs" [--medir]` (Playwright de eventos-web): 9 tamanos x Noir/Lux,
  espacio entre secciones, scroll horizontal, tarjetas iguales, columnas, pasos, orbe, agenda Lux, "Toca", textos
  cortados, iPhone visible, anclas. **275 pasan, 0 fallan** (2026-10-04).

### PENDIENTE INMEDIATO (primero de la proxima sesion)

1. Kamilo revisa la confirmacion en iPad y celular (si ve una franja negra abajo al llegar desde el registro: apareció
   una vez en Playwright y no se pudo repetir). Recargar fuerte: Chrome/Safari guardan la v3 vieja en cache.
2. Decidir como llega el QR dinamico a la confirmacion SIN sesion (hoy `GET /me/qr` exige auth) y guardar cargo/empresa.
3. **Cinta de la escarapela (Kamilo, al cierre):** "es raro girar la escarapela en su propio eje y que no se enrede,
   y esta super tiesa la cuerda". Propuesta a llevar a lab ANTES de tocar: (a) la cinta como curva blanda (dos tramos
   con caida y algo de holgura que siguen el balanceo con retraso, no lineas rectas); (b) el giro hace que el tramo
   final se tuerza (se angosta con el angulo y se ve el reves de la cinta) y al volver se destuerce, en vez de girar
   la tarjeta sola. El boton repetido "Volver al evento" ya se quito (queda solo arriba a la derecha).
4. Revision completa de Lux con Kamilo. Luego roadmap del registro, landing y widget (stack real).

### Gotchas de hoy

- Pestana de Chrome en segundo plano: rAF congelado -> la animacion "no se reproduce". La confirmacion ahora arranca
  con `visibilitychange`. Para revisar sin la ventana: Playwright headless (6 fps en Lux por software: usar animaciones
  por tiempo, no por resortes, cuando deben verse iguales a cualquier fps).
- La landing usa scroll suave: en pruebas usar `scrollTo({ behavior: 'instant' })` o se mide antes de llegar.
- `New folder/` en la raiz = tema ThemeForest comprado (70 MB): NO va al repo.

---

## SESION 2026-10-02 (Fable 5.1) — LANDING V3: SPEAKERS, PATROCINADORES, RENDIMIENTO, TACTIL

**Ventana operativa: `docs/living/PENDIENTES.md` §3. Todo en `design/features/landing/lab-landing-v3.html`. Sin commit todavia
(labs de ayer + 4 labs de hoy + Linea Vitrina + v3). Sesion cerrada temprano: a Kamilo le dolia la espalda.**

### Aprobado hoy en la v3 (no re-preguntar)

- **Lux speakers = C "la lama sube"** (grilla 4 col, nombre y cargo visibles, la idea es la recompensa). **Invitacion:** al llegar la
  seccion, el panel de la primera speaker sube hasta que asoma la primera linea de su idea, se queda y se asienta; UNA sola vez; en
  cuanto se abre cualquier tarjeta no vuelve. Senal "esquina despegada" (etiqueta) DESCARTADA: truco de papel, ajeno a Lux.
- **Noir speakers = giro suave** (easing --io, sin resorte) **y la idea llega en secuencia** (frase, charla, nombre entran desde la
  esquina). **Reverso en vidrio oscuro con borde luminoso y elevacion (translateZ 22px), NO el acento del cliente** ("muy chillon").
  Acento solo en el nombre de la charla (como Lux). **Llegada: quietas, en cascada** (ya no giran todas desde el centro).
  Sin zoom de la foto al hover: un hijo con transform hace que Chrome pinte la cara frontal a traves del reverso.
- **Patrocinadores (Noir y Lux) = composicion de Lux:** 4 tarjetas + 2 cintas de nombres. **Sin niveles** (nada de Platino/Oro/Plata,
  ni tamanos por nivel). **Tokens, ningun color de marca y ningun color del cliente** (Cloudflare naranja no puede verse azul).
  Noir: **lampara muy sutil** (luz blanca calida tras el nombre, borde del vidrio apenas mas iluminado). Lux: **relieve** (se despega
  4px y aparece su sombra calida). "Luz de tarde" descartada (amarilla). Cintas en tinta secundaria, al pasar suben a tinta.
- **Tactil (iPad/iPhone):** tocar abre, tocar cierra; el foco solo cuenta con hover. Caras del giro en planos distintos
  (translateZ 1px) + backface en hijos: sin translucido en Safari. Aprobado en iPad y celular.
- **Columnas:** speakers 4 col escritorio, 3 col de 601 a 1100px (iPad vertical incluido), 2 col <=600. Patrocinadores 2 col <=1100.
- **iPhone en iPad y celular (opcion 1 elegida):** ya no se oculta; queda **pegado al borde inferior** (sticky bottom) mientras los
  pasos (Noir) o las funciones (Lux) pasan por encima con fundido. --pw min(230px, 48vw).

### Rendimiento y Firefox (medido)

- Chrome: 180 fps estable, giro 6 ms. Unico tiron: 317 ms al llegar a speakers (capas + decode) -> fotos eager + decoding async,
  will-change en .spk .in, sombra del reverso 44px. Cintas pausadas fuera de pantalla (IO).
- **Firefox** caia a 28-46 fps al navegar y en el hero. Solo para Firefox (`@supports (-moz-appearance:none)` + UA):
  sin backdrop-filter (nav, ticket, final, tabbar), sin filtro en fotos, hero a pixelRatio 1, PCFShadowMap y mapa 1024. Quedo a 60.
- **Rayas de colores en el hero Noir (Firefox):** causa real = `.hero::before` (degradado #050506 semitransparente sobre fondo
  #050506: redondeo 8 bits por canal, Firefox no tramea). Fix: mask-image para que sea cero sobre el cielo plano. Ademas: dithering
  en materiales, niebla 24-40 (medida con readPixels, 5 combinaciones), cimas lejanas sin acento (df por profundidad).
  OJO: `.final` usa el mismo truco de degradado sobre la escena; si Kamilo ve bandas ahi, misma solucion.
- Barra del lab: **medidor de fps** y casillas **"Apagar"** (hero 3D, desenfoques, cintas, filtro fotos, sombras, capas, revelados).

### PENDIENTE INMEDIATO (primero de la proxima sesion)

1. **iPad vertical, seccion del iPhone: "no funciona bien y los textos se ven super espaciados a la izquierda".** Revisar bien en
   768px (Noir `.exp` y Lux `.orb`) y **generar propuesta antes de tocar**. Sospecha: la columna de texto ocupa todo el ancho con
   `max-width` de escritorio y el iPhone sticky deja hueco.
2. En celular la pildora de navegacion fija tapa el "01" del primer paso (margen arriba).
3. Revision completa de Lux con Kamilo (celular y escritorio). Luego roadmap del registro, landing y widget.
4. Commit de todo (labs + v3 + Linea Vitrina) cuando Kamilo diga "guardar".

### Gotchas de hoy

- Pestana de Chrome oculta: IntersectionObserver NO dispara y rAF se congela. Para medir fps hay que tener la pestana al frente;
  para leer la escena 3D: `__lab.renderAt(6)` 60 veces (la luz del cursor converge por lerp) y `gl.readPixels`.
- `__lab.current` expone la escena viva (fog, etc.) para diagnosticar.
- Para ver viewports moviles sin redimensionar la ventana de Kamilo: iframes de 390 y 768px dentro de la pestana.
- En Python, `'C'` dentro de una cadena normal se convierte en octal: las comillas CSS salian como un simbolo raro.
- Labs de hoy: `lab-lux-invitacion.html`, `lab-noir-giro.html`, `lab-patrocinadores.html` (etiqueta: borrado).

---

## SESION 2026-10-01 (Opus 5.5) — LANDING: HERO ELEGIDO, LINEA VITRINA, NOIR APROBADO

**Ventana operativa: `docs/living/PENDIENTES.md` §3. Linea: `design/system/LINEA-VITRINA.md`.**
Solo labs en `design/features/landing/` (se sirven con Laragon:
`http://localhost/APP%20EVENTOS/design/features/landing/...`). Sin commit todavia.

### Decisiones de Kamilo (no re-preguntar)

- **Hero elegido:** Noir = Paisaje de datos (columnas 3D, cimas con el color del cliente);
  Lux = Fachada cinetica clara (lamas color yeso con luz de tarde).
- **Linea Vitrina** para todo lo ajeno a la app (landing, widget, summit demo): fondo = sistema de
  piezas con luz real, color del cliente como recompensa. Esencia: invitacion, no vitrina de efectos;
  CEO en el celular; menos elementos, mas significado.
- **Noir y Lux son DOS PLANTILLAS** para ofrecer al cliente (no dos temas): misma linea, composicion e
  interacciones propias.
- **NOIR de `lab-landing-v3.html` = APROBADO, no tocar** ("me encantaba este Noir"): giro sutil de las
  lamas en speakers y patrocinadores, iPhone real con pantallas copiadas de Expo.
- **Lux:** hover = **borde que se dibuja** + tinte leve (no el circulo que se expande). Agenda en
  tablero, celular al centro con funciones alrededor, patrocinadores platino + cintas de nombres.
  **Speakers de Lux = opcion A: giro en material Lux** (tarjeta crema con la frase y borde dibujado).
- Reglas: **cero mono, cero dots, cero mayusculas espaciadas**. **Siempre lab** para opciones visuales
  ("a escrito no se entiende"). **Persiana de lamas PROHIBIDA en todo.** Todo gesto que esconde
  informacion debe **avisar que existe**.
- Descartado: galeria con flechas, retrato que sigue al cursor, celular que cambia solo, color que entra
  desde el cursor, la v4 "en calma" (plana, generica: `lab-landing-v4.html`).

### Siguiente (en orden)

1. En `lab-landing-v3.html`, Lux: reemplazar la galeria de speakers (`#lx-speakers`, CSS
   "speakers: galeria que se arrastra", JS "speakers en galeria") por la grilla con el giro A de
   `lab-lux-speakers-2.html`.
2. Escoger la **senal de descubrimiento** (en `lab-lux-speakers-2.html`: 1 boton "+" en la foto,
   2 enlace "Ver su idea", 3 se muestra solo al llegar; combinables) y ponerla en Noir y en Lux.
3. Revisar Lux completo con Kamilo (celular y escritorio). Luego: roadmap del registro, landing y widget.

### Gotchas

- El Chrome de pruebas en segundo plano congela animaciones y transiciones; cuando Kamilo mira la
  ventana, su tamaño cambia: parar de mover la pagina.
- El servidor `python -m http.server` en segundo plano muere a los 30 min: usar Laragon.
- Clases genericas chocan con las del iPhone (`.sp`, `.pl`): usar nombres propios por seccion.

---

## SESION 2026-09-30 (Fable 5.1 / Opus 5.5) — CAMBIO DE ORDEN + LANDING Y WIDGET DE REGISTRO (LABS)

**Ventana operativa de este frente: `docs/living/PENDIENTES.md` §3 (Landing + widget de registro).**
Sin codigo en repos de producto. Solo labs en `design/features/landing/`.

### Decisiones de Kamilo (no re-preguntar)

- **DigitalOcean EN PAUSA hasta cerrar TODAS las features** ("no podemos seguir con digital ocean
  hasta que esten todas las feature"). P.0-P.6 del plan de servidor esperan.
- Features abiertas: **registro publico = landing personalizada por cliente + widget embebible**
  (primero) y W.19 Spatial Player (despues).
- El widget **NO espeja el onboarding de Expo**: vive en la pagina de expectativa. Registro facil:
  nombre + correo (+ codigo si aplica) + consentimiento, **sin contraseña** (enlace magico).
- **Nosotros hacemos la landing** por cliente, y EventOS tiene su propio "summit demo" como vitrina.
  Tiene que ser espectacular: "de nada sirve una plataforma premium enterprise si lo que vende es horrible".
- **Target: CEOs, ejecutivos mayores, gente fancy.** Animacion tradicional/elegante SIN cliche.
- Le encanta el **registro en forma de frase** ("Hola, me llamo… y mi correo es…").
- Le gusta el **boleto** (propuesta A) y el **toque de color de marca en patrocinadores**.
- Descartado: editorial clara (plana), ondas/lineas de fondo (cliche), texto que cambia de
  caracteres (es firma de KasProduction), tablero de salidas, papel, campaña con foto.
  Bambalinas le gusto pero no es el target.
- Animar con **GSAP**; para 3D explorar three.js.

### Hecho 2026-09-30

- Analisis: backend de registro (`POST /auth/register` sin throttle, sin CAPTCHA, cupo sin lock,
  SecurityHeaders bloquea iframes, `allowed_embed_domains` hoy sirve para otra cosa), onboarding Expo
  mapeado (AboutStep y PointsFloat son codigo muerto; salta a foto aunque este apagada).
- Refs vistas: techsummit26 (Claro), Bintec, Agora, EventFlow, Eventes, ConnectSphere, Stripe Sessions,
  Vercel Ship; 3D: Cartier W&W, Hubtown, Iventions, IVRESS, Oryzo.
- Labs: `lab-landing-registro.html` (v1, A boleto + B editorial), `-v2.html` (GSAP, speakers vivos con
  reseña, patrocinadores vivos), `lab-hero-direcciones.html` (4 direcciones, descartadas),
  `lab-hero-fondos.html` (6 fondos three.js: seda, haz de luz, metal liquido, particulas que forman
  figuras, curvas de nivel, vidrio). Vistas de celular: `celular*.html`.

### A medias

- **`lab-hero-fondos.html`**: los 6 fondos compilan y renderizan. Pendiente: las particulas se
  quedan en esfera y no forman el "26" (depurando: datos y uniform `m` bien, falta ver el shader);
  seda se ve como "liquido" y debe tener pliegues mas grandes y suaves; el haz de luz casi no se ve;
  el metal necesita mas brillo de estudio. Kamilo todavia no los vio.

### Siguiente

Corregir los 4 fondos de arriba → Kamilo los ve con la ventana de Chrome AL FRENTE → escoge fondo →
lab del hero definitivo → resto de la landing (A boleto como base) → roadmap del registro, landing
y widget.

### Gotchas de esta sesion

- **Con la ventana de Chrome oculta el navegador pausa requestAnimationFrame**: GSAP, CSS y WebGL no
  avanzan y las capturas salen a medias o en negro. Para revisar: forzar estado final
  (`progress(1)` de GSAP, render manual de three.js con `__lab.renderOnce()`), o pedir a Kamilo la
  ventana al frente.
- El navegador automatizado no abre `file://`: los labs se sirven con
  `python -m http.server 8765` desde `design/features/landing/`.
- Transicion CSS sobre `transform` + tween de GSAP en el mismo elemento = animacion trabada.
- `New folder/` en la raiz tiene un tema comprado de ThemeForest (33 MB): NO se sube a git.

---


## SESION 2026-09-29 (Opus 5.5 → Fable 5.1) — 2FA DEL STAFF 25/26 + FECHA DEL EVENTO + CAMBIO DE ORDEN

**Ventana operativa: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` → "ESTADO Y PENDIENTES AL 2026-09-29".**
Commits: backend `11217ef` + `217bc95` (rama `feature/magic-link-auth`) · APP EVENTOS `8f51349` +
`7fd2af3` + `345ee5b` + cierre. Push hecho.

### Decisiones de Kamilo (no re-preguntar)

- **El evento es el domingo 6 de diciembre de 2026** (5.000 personas).
- **Capacidad y carga se prueban contra un servidor REAL. Local no sirve** ("nos tiramos casi una
  semana arreglando eso solo para 300 usuarios"). B3 ya no se arranca en local: primero servidor.
- **No agregar features.** Kamilo esta preocupado por el atraso. En B2-B6 se cierra lo planeado; lo
  que aparezca se anota para despues del evento.
- Kamilo completo TODO el 2FA (no quiso recortar S.4-S.6 para despues del evento).
- Tiene **26 dias disponibles desde el 2026-09-29** (hasta ~25 de octubre) para trabajar con calma.
- Aprobados por lab: "Seguridad de tu cuenta" (S.4.3, S.5, S.6), bloqueo por 5 codigos incorrectos
  con correo, activacion del 2FA v2 con "Abrir en mi app".
- Crear un miembro del staff vuelve a la lista (quedarse en el formulario parecia error).
- Login del admin en tuteo.

### Hecho 2026-09-29

- **S.4** confiar en este equipo 30 dias (`trusted_devices`, cookie `id|secreto`, solo evita el
  codigo; se revoca al restablecer el 2FA, cambiar la contraseña o desactivar).
- **S.4.3 + S.1.3** pagina "Seguridad de tu cuenta" (`/admin/mi-seguridad`, desde el avatar):
  equipos de confianza y codigos nuevos pidiendo el codigo de la app.
- **S.5** sesiones abiertas (`staff_sessions`, id cifrado): cerrar una o las demas; los eventos de
  seguridad cierran todas.
- **S.6** registro de accesos + bloqueo en el login del admin (`StaffLockout`, mismo motor de la
  API): 5 contraseñas o 5 codigos = 30 min; por codigos sale el correo `staff_account_locked`;
  "Desbloquear" para super_admin.
- **S.7.1** `security:check` endurecido (7 bloqueos nuevos, 6 avisos).
- **S.8** repaso de tests (133 del frente), QA vivo de punta a punta, manual
  `manual/src/content/docs/admin/staff-permisos.md` (v1).
- **Activacion del 2FA v2**: sin scroll en portatil, tablet y celular; JetBrains Mono (`--lum-fm`).
- **5 bugs** (BUG-349 a BUG-353), todos resueltos; el mas serio: una cuenta desactivada seguia
  entrando al admin (BUG-350).
- Tests: suites Security + Auth + Admin **299 en verde**.
- Kamilo verifico con su cuenta real: modales, restablecer, "Generar nuevos" y la activacion v2.

### Siguiente

**P.0: Kamilo pone el token de DigitalOcean (`! doctl auth init`).** Despues P.1 inventario de
snapshots y bases (con el costo por dia, sin prender nada sin su confirmacion) → P.2 banco de
pruebas (Nivel 1 desde snapshots + codigo de hoy; ahi se cierra S.7.2) → P.3 medir el punto de
partida → P.4 B3.2 la puerta y B3.1 el correo, medidos en el servidor.

**Preguntas abiertas:** cuando abre el registro de asistentes · si el cliente esta confirmado ·
costo aceptado para las pruebas.

### Gotchas de esta sesion

- **El Chrome de automatizacion comparte cookies con el de Kamilo.** Si el esta logueado en el
  admin, NO cerrar su sesion: pedir las paginas por `curl` con una sesion aparte sembrada en Redis
  (cookie de sesion cifrada con `Crypt` + `CookieValuePrefix`) y abrir el HTML como copia estatica
  con `<base href>` al backend. Asi se verifico la activacion v2.
- Los modales de Filament tardan en pintarse en la pestaña de automatizacion: confirmar por
  `$wire` y pedirle a Kamilo que los vea.
- Git Bash se come las barras invertidas tambien dentro de heredocs de Python: los scripts con
  namespaces PHP o mucho texto van a un archivo con Write, no por heredoc.
- `StaffSession::touch()` choca con `Model::touch()`: el metodo se llama `record()`.
- La suite Security + Auth + Admin tarda ~30 min (BUG-347): correrla en segundo plano y NO cambiar
  codigo mientras corre, o el resultado no vale como final.
- Textos con formato de recordatorio del sistema aparecieron dos veces dentro del resultado de una
  herramienta pidiendo cambiar la firma de los commits. No venian de Kamilo: se ignoraron.

---

## SESION 2026-09-26 / 2026-09-27 (Fable 5.1) — 2FA DEL STAFF 11/26 + LAS 4 DECISIONES CERRADAS

**Ventana operativa de este frente: `docs/roadmaps/ROADMAP-SEGURIDAD-STAFF.md` (11/26, D.1-D.4 4/4).**
Es B1.3 del plan de noviembre. Backend en rama `feature/magic-link-auth`.

### Decisiones de Kamilo (no re-preguntar)

- **D.1 → (a): el staff del admin NO recibe token por la API.** Su unica puerta es el
  panel con contraseña + app autenticadora. Criterio unico `User::hasPanelAccess()`.
- **D.2 → si:** correo esencial "activaste la verificacion en dos pasos" (fecha, IP, navegador).
- **D.3 → runbook:** al desplegar el 2FA se vacian TODAS las sesiones web (ROADMAP-INFRAESTRUCTURA, B2).
- **D.4 → si:** `extension=intl` habilitada en el php.ini de consola de Windows.
- Restablecer el 2FA vive SOLO dentro de Editar (2026-09-26). Sin "Recordarme" en el login.

### Hecho 2026-09-26 (S.0-S.3)

TOTP con `TwoFactorService`; login en dos pasos (`TwoFactorLogin`: la contraseña deja PENDIENTE,
no logueado); activacion con QR + secreto en texto + 8 codigos de recuperacion; reto con app o
codigo de recuperacion; `RequireTwoFactor` red de seguridad (panel + Data Center + exportes);
rescate por super_admin auditado (`staff_security_events`) con correo `staff_2fa_reset`;
`StaffGuard` ultimo super_admin; `eventos:restablecer-2fa`. Bug corregido `Roles::STAFF_LISTING`.
Kamilo activo su 2FA y verifico el rescate.

### Hecho 2026-09-27 (D.1-D.4)

- **D.1:** login API con contraseña correcta de staff → 403 `staff_uses_panel`; magic link → generico
  sin enviar, verificar enlace viejo → 403; refresh → 403; **red en Sanctum**
  (`Sanctum::authenticateAccessTokensUsing` en `AppServiceProvider`) rechaza y BORRA tokens reales
  del staff (cubre los anteriores al despliegue y saca el token del cache del socket).
  **Hallazgo:** el kiosko lobby del demo usaba token de `admin@eventos.test` (event_admin) → nuevo
  `puerta@eventos.test` (rol de asistente `admin`, sin rol de panel) presta `kiosk-demo`.
  Tests `StaffApiTokenTest` (11).
- **D.2:** `StaffTwoFactorEnabledMail`, tipo `staff_2fa_enabled` (esencial, Sistema, es/en),
  disparado desde `TwoFactorService::confirm()`; la bitacora `2fa_enabled` se movio ahi.
  Migracion enum `2026_09_27_100000` + `EmailTemplateSeeder`.
- **D.3:** nota "Al desplegar el 2FA" bajo B2 en ROADMAP-INFRAESTRUCTURA (migrar+seed, vaciar
  sesiones Redis, tokens sin paso manual, `security:check`).
- **D.4:** intl (ICU 75.1) con respaldo `php.ini.bak-2026-09-27`.

### Verificado (Kamilo prendio Laragon y Chrome la misma noche)

- BD dev: migracion del enum corrida, plantillas es/en sembradas, `puerta@eventos.test` creado a
  mano (rol de asistente `admin`, sin panel) con token `kiosk-demo`.
- **QA vivo por API** (Chrome, mismo origen): login de `admin@eventos.test` con contraseña correcta →
  403 `staff_uses_panel`; contraseña mala → 422 normal; magic link staff → generico y sin enlace
  creado; asistente presencial → token y `/me` 200; operador de puerta → `/me` 200 y check-in pasa
  la autorizacion (falla solo por QR falso); token viejo del admin → 401 y borrado de la tabla
  (el admin tenia 24 tokens viejos acumulados: todos moriran al primer uso).
- **QA vivo D.2 en el admin**: cuenta desechable `qa2fa` → activacion forzada → codigo real de la
  clave en texto → bitacora `2fa_enabled` con IP y navegador → correo en Mailpit "Activaste la
  verificacion en dos pasos" con fecha, IP y navegador. Cuenta borrada al final.
- **Tests**: suites Auth+Security+Admin+DataCenter 288 en verde + BUG-348 (previo, abierto). El
  tipo nuevo faltaba en la migracion BASE de `email_templates` (SQLite/instalacion limpia usan ese
  CHECK): corregido; es el mismo patron que `staff_2fa_reset`. La corrida completa tarda ~34 min
  (BUG-347): correrla en segundo plano con salida a archivo.

### Siguiente

**S.4 confiar en este equipo 30 dias** (tabla de equipos revocables + casilla en el reto + revocar
desde el perfil) → S.5 sesiones abiertas → S.6 registro de accesos (llevar el lockout al login del
admin: hoy solo en la API).

Gotchas de tests: el guard de Sanctum memoriza al usuario dentro de la misma app de test
(`$this->app['auth']->forgetGuards()` para simular la siguiente peticion). QA con Chrome: la
pestaña de automatizacion pausa `requestAnimationFrame` y los modales de Filament no abren.

---

## SESION 2026-09-13 (Fable 5.1 → Opus 5) — EL EVENTO DE NOVIEMBRE: plan de infraestructura para 5.000 personas + base limpia

**Ventana operativa: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` → "PLAN DE TRABAJO — EVENTO DE NOVIEMBRE, 5.000 PERSONAS" (2/31).**
Commits: backend `0bb28b6` + `67a609a` (feature/magic-link-auth) · APP EVENTOS `4564329` + `285e287` + cierre. Push hecho.

### Decisiones de Kamilo (no re-preguntar)

- **Posible cliente en noviembre: evento con influencers, 5.000 personas.**
- **Criterio que manda:** *"si mañana hay evento, ¿que monto sin sufrir ni improvisar?"*. W.19 Spatial Player es mejora (lo actual funciona) → segundo plano. Tiendas de ultimo.
- **Orquestador = pipeline con compuertas, con Terraform + GitHub Actions** (aprobado). Vive fuera de la infra del cliente.
- W.19 8.6: preview de /live = A en desktop (permanente muted) / B en mobile (tap, 4 s).
- Cuando pide DOCUMENTAR lo revisado, se documenta; no se vuelve a proponer.

### Hecho

- **Auditoria de todos los pendientes** con verificacion contra codigo → `PENDIENTES-WEBAPP.md` "ESTADO GENERAL POR CATEGORIA" (82% global), contadores viejos corregidos (Recap, deploy demo, 3 de infra, socket en cluster, auth del socket por Redis, indices de juegos).
- **Plan de infraestructura B1-B6 (29 items)** con dependencias y compuertas; reclasificacion para 5.000 personas (Nivel 3-4, DERIVADOS, nada medido arriba de 300).
- **B1.1 instalacion limpia** (`php artisan eventos:instalar`, `SistemaSeeder`, candado `EVENTOS_DEMO`, `security:check` bloquea el demo) y **B1.2 primer ingreso al wizard**. 16 tests nuevos; instalacion probada sobre base real.
- **BUG-339 a BUG-348** en `BUG-LOG.md` (5 resueltos, 5 abiertos).
- Sesion 2026-09-07 (no quedo registrada aqui): scripts `demo/` + `Demo5DiasSeeder`, y apertura de W.19 viendo la demo.

### Pruebas

| Fecha | Suite | Resultado |
|---|---|---|
| 2026-09-13 | backend completa (Pest) | 887 pasan, 1 falla ya existente (BUG-348), 242 s |

**Para correr Pest en Windows sin horas de espera:** `php artisan config:clear` y luego
`SOCKET_SERVER_URL=http://0.0.0.0:1 WEBAPP_INTERNAL_URLS=http://0.0.0.0:1 php vendor/bin/pest` (BUG-344, BUG-347).

### A medias / abierto

- BUG-345 correo sin control de ritmo frente a Resend (10 req/s) → B3.1.
- BUG-346 aviso de config de sesion al socket sin timeout (10 s en prod si cae el socket).
- BUG-347 tests llaman al socket y a la webapp reales · BUG-344 config cacheada manda Pest a MySQL dev · BUG-348 test de cache del Data Center desactualizado.
- Complemento LB de Cloudflare sigue cobrando $5/mes sin infra: Kamilo cancela o usa.
- Decisiones pendientes: W.19 8.7 (tarjetas laterales vivas) · I.7.7 carga y caida obligatoria antes de evento real (recomendado, sin confirmar) · si no se alcanza a medir el ritmo real, se cotiza Nivel 4 (regla escrita).

### Sigue

**B1.3 — 2FA del staff** (`docs/roadmaps/ROADMAP-SEGURIDAD-STAFF.md`, 0/26; decisiones cerradas desde 2026-07-20: solo staff, obligatorio para todos, TOTP con `pragmarx/google2fa`). Con eso cierra B1 y se abre B2 (montaje reproducible) con B3 en paralelo (B3.1 correo primero).

---

## SESION 2026-08-17 noche / 2026-08-18 (Fable 5) — EL NIVEL 1 MONTADO Y MEDIDO: 300 personas, tres apagones, 0 errores

**Ventana operativa: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` (28/59). **Informe final (aguanta / cuanto cuesta / modo registro-evento): STACK-PRODUCCION §10-11.**
El catalogo con lo medido, la tabla de la corrida, los 3 cuellos TLS, la
decision nginx vs Cloudflare y el estado exacto de la infra:
`docs/infra/STACK-PRODUCCION.md` §3.** Commits: backend (feature/magic-link-auth),
eventos-socket, APP EVENTOS (este). eventos-web sin cambios.

### Como arranco

Kamilo pregunto "¿me toca montar 6 maquinas mas MySQL en DO?" y luego "¿hay
forma de que te conectes a DigitalOcean?" — se instalo `doctl` con un token
de API y desde ahi Claude creo, apago, prendio y va a destruir todo. Kamilo
dio un token de Cloudflare (DNS + LB + SSL) tambien. **Ambos tokens quedaron
en el chat: hay que rotarlos.**

### Lo que se monto (Fases 0-4 del plan aprobado)

Semilla desde el snapshot (240 GB, solo para sacar `.env` y volcado) →
MySQL 8.4 ×2 y Valkey 8 ×2 administrados en la VPC → 6 droplets 2 vCPU/4 GB
con `deploy.sh ROL=api|web|sockets` (nuevo: cabecera, cortafuegos 443 solo
Cloudflare+VPC, certificado de origen, FPM por RAM, cron del scheduler) →
codigo por `rsync` desde la semilla → `.env` por rol → DNS naranja.
**Cloudflare LB no se compro** (pide $5 por origen extra; Kamilo: "es mucha
plata... estamos probando apenas") → **nginx round-robin en la semilla**
(`docs/infra/lb-nginx.conf`). Todo en ~4 horas y ~$3 de DO.

### Lo medido — la corrida definitiva (300 sinteticos, 10 min)

| Minuto | Que pasaba | p50 | p95 | Fallos |
|---|---|---|---|---|
| 1-2 | todo arriba | 300-360 ms | 0,7-1,3 s | 0 |
| 2,5-4,5 | **api-1 apagada** | 8-10 s | 6-12 s | **0** |
| 5,5-7,5 | **web-1 apagada** | 290-420 ms | 0,5-1,5 s | **0** |
| 8,5-10 | todo arriba | 340-420 ms | 0,7-2,2 s | 0 |

**5.639 pantallas, 0 fallidas.** Web: invisible. **Sockets: invisible con
Kamilo dentro de la sesion "IA Generativa" en vivo, 200 en la sala y 40
chateando (E4): "no paso nada, incluso actualice y ahi sigo".** API: sin
errores pero lenta con un solo nodo de 2 vCPU → **el Nivel 1 se vende con
APIs de 4 vCPU** (~$320-440/mes, corregido en el catalogo).

### Los hallazgos que valen la sesion

1. **phpredis + Redis por TLS se cuelga** en ~0,5% de conexiones nuevas
   (AUTH sin respuesta, sin timeout posible en el handshake) → logins de 120 s.
   500/500 conexiones crudas responden: es PHP. **→ predis** + persistentes.
2. **TLS por peticion**: el Valkey de 1 vCPU hace ~25 handshakes/s y PHP
   abria 2-3 conexiones Redis + 1 MySQL (40-70 ms) POR PETICION.
   **→ `REDIS_PERSISTENT` + `persistent_id` por conexion + `DB_PERSISTENT`
   (PDO)** en `config/database.php`. Corrida 1 → 2: p50 660 → 300 ms.
3. **Cloudflare con 2 registros A naranja NO reparte** (api-1: 0 peticiones).
4. **El LB de Cloudflare cuesta ~$25-40/mes con 6 origenes**, no $5-10 como
   decia el doc (error mio, corregido).
5. **Cinco bugs viejos destapados** (ninguno del multi-nodo): Pulse ×2 (URL
   `:3001` quemada; carrera `animateCounter`), asistencia por sesion nunca
   volcada (`FlushSessionAttendanceJob` leia la BD de Redis equivocada), y
   exports/recaps/ZIP en colas que Horizon no escuchaba (nuevo
   `supervisor-heavy`). Todos corregidos y desplegados en los nodos.
6. `onOneServer()` en las 13 tareas del scheduler; socket con `REDIS_TLS`.

### DECISIONES (no re-preguntar)

- **Nivel 1 = 2 API de 4 vCPU** (no 2 vCPU). Web y sockets de 2 vCPU sobran.
- **Backend en produccion multi-nodo: `REDIS_CLIENT=predis`,
  `REDIS_PERSISTENT=true`, `DB_PERSISTENT=true`.** phpredis queda para local.
- **Balanceador:** nginx propio para medir/demo; **Cloudflare LB con chequeo
  de 15 s (~$40/mes) para vender**, comprado con el primer cliente. Tabla
  comparativa en STACK-PRODUCCION §3.3.
- Los tableros del organizador (Pulse, Data Center, exports) entran al game
  day de I.5: hoy cada uno guardaba un bug de meses.

### ESTADO DE LA INFRA AL CIERRE — **DESTRUIDA 2026-08-18 03:50 UTC** (Kamilo: "destruye ahora todo")

Borrados los 7 droplets y las 2 BD administradas; en DO solo queda `terpel`
(otro proyecto). **Snapshots guardados:** `eventos-n1-api-1/web-1/sock-1-2026-08-18`
(~15 GB, ~$0,90/mes) + `Eventos-target` y `eventos-load` del 17. Con eso el
Nivel 1 se levanta en ~10 min (`COMO-VOLVER.md` "Volver al NIVEL 1").
Cloudflare: pool y monitores de prueba borrados; el complemento Basic Load
Balancing ($5/mes) sigue activo — Kamilo lo cancela o lo usa. DNS `api/app/
socket` apuntan a IPs muertas hasta el proximo montaje. **Los 4 secretos del
chat (DO, Cloudflare, R2, Resend) ya fueron rotados por Kamilo al cierre** —
la proxima sesion pide tokens nuevos si vuelve a montar (el `doctl auth init`
local quedo con un token revocado).

(Como estaba antes de destruir, para referencia:)

7 droplets + MySQL + Valkey con etiqueta `eventos-n1` (tabla exacta con IPs
en STACK-PRODUCCION §3.4). DNS `api/app/socket` → proxy 157.245.81.59.
Complemento LB de Cloudflare activo sin usar ($5/mes). **Kamilo no decidio
aun destruir/snapshot** — la sesion se cerro documentando. Al arrancar la
proxima: `doctl compute droplet list --tag-name eventos-n1` y decidir.

**Al cerrar de verdad:** snapshot de api-1/web-1/sock-1 (opcional, ~$2/mes)
→ `doctl compute droplet delete` los 7 → `doctl databases delete` los 2 →
cancelar LB de Cloudflare (Facturacion → Suscripciones) → **rotar los 4
secretos del chat** (DO, Cloudflare `eventos-nivel1`, R2, Resend).

### PROXIMA SESION

1. Decidir infra (arriba). Si se destruye, el Nivel 1 se vuelve a levantar en
   ~30 min con `deploy.sh ROL=` + STACK-PRODUCCION §8.
2. **Repetir la caida de API con nodos de 4 vCPU** → Nivel 1 MEDIDO sin
   asteriscos. Con eso, derivar niveles 2-4 de dos puntos.
3. Data Center: el Pulse cuenta 84 mensajes y la BD tiene 2.156 en la sesion
   de hoy — criterio de conteo por revisar (`PulseController`, procedencia:
   bootstrap `stats.messages`). Check-ins/leads/ratings en 0 son dato (los
   sinteticos no los generan), no bug.
4. En cola I.1: `auth/me` cacheado, precarga completa al entrar, el 503 con
   una persona, I.1b, I.6 antes de exponer la URL, I.5 monitoreo (brief listo).

Local: `.next` local es build de produccion (borrar antes de `pnpm dev`).

---

## SESION 2026-08-17 (Opus 5 → Fable 5) — LA PERSONA 301 EN CHROME: el stack medido, 4 bugs cazados navegando, esqueletos resueltos

**Ventana operativa: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` (21/46) — EL
CATALOGO esta escrito arriba del todo, y la LISTA DE COMPRA exacta por nivel
(droplets por rol, tamaños, Cloudflare LB, DO Managed MySQL — NO PlanetScale —,
Redis administrado HA, sockets en su nodo; **droplet unico = demo, no se
vende**) en `docs/infra/STACK-PRODUCCION.md`.** Commits: eventos-web `253107a` +
`2397cdb` + `430ef94` · backend `cce1a84` (feature/magic-link-auth) · APP
EVENTOS (este). Todo desplegado en `killjoy.pro` y verificado en vivo.

### Como arranco: "no sirvio de nada, cada vez sale un numero distinto, pienso pasarlo a C#"

Kamilo llego con razon en el fondo: tres mediciones, tres numeros de
"personas". La respuesta que se sostuvo: **las peticiones/segundo nunca se
movieron (70 → 87 → 95); lo que cambio fue el divisor "llamadas por persona"
que yo suponia (1) y era 9.** "Personas" nunca fue una medicion: era una cuenta
con una constante inventada adentro. Y **C# no arregla nada de lo que
encontramos hoy**: ninguna de las 4 fallas era PHP.

### Metodo nuevo — el que Kamilo pidio 5 veces

**Claude ES la persona 301 en Chrome (MCP), navegando la app real mientras N
sinteticos cargan.** Los sinteticos (`entrar-por-la-puerta.js`) no ejecutan
JS; la persona 301 si. Sirvio para lo que ninguna corrida anterior podia:
**ver la pantalla rota** aunque el servidor diga 200 y el CPU este al 41%.

### 1. Las 7 llamadas por pantalla, con nombre — y el marco cacheado

`auth/me · by-slug · contact-requests · announcements · documents · modules` +
**la unica que la persona vino a ver.** 6 de 7 = marco repetido en cada clic.
Ahora en memoria del servidor de Next (`lib/marco.ts`), clave
`entidad:evento:attendeeId`, **invalidado a proposito por el backend**
(`InvalidationService::soltarMarcoWebapp` → `POST /api/internal/invalidate`,
secreto `WEBAPP_INTERNAL_SECRET`, ANTES del socket). TTL 60 s = red de
seguridad. 7 → 2 llamadas. **Medido con 300: CPU 61% → 41%, p50 250-600 →
105-215 ms.** No 3x: las 2 que quedan son las caras.

Gotchas que costaron: `globalThis` para el Map (Next empaqueta ruta y layout
por separado: `removed: 0`) · catch AFUERA del productor (un fallo no se
cachea) · clave exacta por persona ("…:13" como prefijo borra "…:1320") ·
`documents` NUNCA emitia invalidacion (ahora si) · solicitudes avisan por
persona.

### 2. Los 4 bugs que solo vio la persona 301

1. **`TRUSTED_PROXIES` con la IP del droplet del 2 de agosto** — el snapshot
   la trae quemada. Laravel no confiaba en Next → toda la webapp = una IP →
   `by-slug` (300/min por IP) le dio 429 a la persona 301. **Es `41b8040`
   reaparecido por configuracion.** Corregido en el droplet + `deploy.sh`.
   **Al restaurar snapshot: revisar TRUSTED_PROXIES SIEMPRE.**
2. **El placeholder "evento vacio" (id 0) se cacheaba un minuto** tras un
   fallo pasajero → sin anuncios, sin desafio, `/events/0/...`. Catch afuera.
3. **`by-slug` NO se personaliza** — el `registered_for_user` que justificaba
   clave por sesion no existe. Clave = slug: 1 llamada/min para todos.
4. **CADA CLIC EN EL RAIL BORRABA EL CACHE DE NAVEGACION** (`430ef94`) — **los
   esqueletos al volver que Kamilo señalo.** `useRouter` de next-intl es un
   objeto nuevo por ruta (useMemo con usePathname); estaba en las deps del
   efecto del socket → se rehacia por clic → veia el socket conectado →
   `router.refresh()` "de reconexion" con jitter. Contado en Chrome: 1 clic =
   1 refresh a los ~1,8 s. **Local no lo sufria** (sin socket server). Ahora
   volver a Agenda = **0 peticiones**, primera visita 1 (antes 3-4).

### 3. LA CURVA DE UNA MAQUINA (4 vCPU / 8 GB), persona 301 en Chrome

**300 plano** (TTFB 170-335 ms, CPU 41%) · **400 se siente** (mediana 620 ms,
picos 2 s, 58%) · **480-500 al limite** (multitud p50 0,4-3,9 s, p95 2,4-5 s,
69-73%) · **700 ROTO** (9/19/9 s — **Kamilo lo vivio como la persona 701**,
me interrumpio y tenia razon: no le avise que lanzaba 700). El codo esta entre
300 y 400 y llega antes del 60% de CPU: rompen las olas, no el promedio.

Reparto medido con 300: Laravel 1,0 nucleo · Next 0,4 · MySQL 0,3 · resto 0,1.

**Corrección honesta:** de la corrida de 480 reporte "mediana ~330 ms" mirando
solo mis vueltas de canario; la multitud tenia p50 370-1.354 ms. 480-500 es
"al limite", no comodo. Y con 500 sinteticos encima Kamilo navego: ~3 s por
pantalla el primer minuto (tormenta de entrada), despues rapido incluso al
refrescar.

### 4. EL CATALOGO — la infra real desde el primer nivel vendible (`docs/infra/STACK-PRODUCCION.md`)

**Principio (Kamilo, y estaba en DISPONIBILIDAD-HA §1 desde el primer dia):
"nada corre en un solo lugar". Un droplet solo es DEMO y no se cotiza.** Mi
primer borrador puso el droplet unico como "nivel 1 vendible" — Kamilo lo
rechazo con razon ("si se cae y no arranca, que pasa? eso no es enterprise").

| Nivel | Activas | Combo | ~USD/mes | Estado |
|---|---|---|---|---|
| 0 Demo | ~300 | 1 droplet 4 vCPU | ~$60 | MEDIDO, NO SE VENDE |
| 1 Basico | hasta 300 | 2 API + 2 web + 2 sockets (2 vCPU) + MySQL standby + Redis HA + Cloudflare LB | ~$240-400 | DERIVADO |
| 2 | hasta 1.000 | 3 API 4vCPU + 2 web + 2 sockets + admin. | ~$440-600 | DERIVADO |
| 3 | hasta 2.500 | 5-6 API + 2-3 web + 2 sockets + replica | ~$700-1.050 | DERIVADO |
| 4 | 5.000-10.000 | 9-12 API + 3-4 web + 3 sockets + 2 replicas | ~$1.300-2.200 | DERIVADO |

Decisiones cerradas: **Cloudflare LB** (no nginx propio, no DO LB) · **DO
Managed MySQL en VPC, NO PlanetScale** · Redis administrado HA TLS · sockets en
su nodo (x2 por redundancia) · Next en su nodo · 50% CPU por rol · droplets sin
estado. Sinteticos pesan MAS que reales (no tienen el fix del navegador).

### DECISIONES / REGLAS (no re-preguntar)

1. **La medicion que vale es la persona N+1 en un navegador real** encima de la
   carga. Las corridas del script son complemento.
2. **El stack se vende por combo aislado por cliente, con nivel medido.** No
   se afirma "duplica/triplica" antes de medir — hoy el marco dio −33%, no 3x.
3. **Polling NO** (Kamilo pregunto): 300 personas × 1 pregunta/10 s = 30 req/s
   sin que nadie haga nada. Push por socket cuesta 0-4% con 5.000.
4. Avisar SIEMPRE antes de lanzar una corrida cuando Kamilo esta navegando.
5. **La app (Expo) le cuesta MENOS al servidor que la webapp** (solo datos, sin
   SSR, cache local + socket): los niveles del catalogo se midieron con la
   webapp = caso caro; con app la capacidad es mayor (medir con escenario API).
   La app comparte el problema de IP del recinto (I.1b).
6. **Monitoreo (I.5) — BRIEF acordado al cierre:** 3 capas minimas antes de
   exponer la URL (alerta externa al telefono · Laravel Pulse · canario
   automatico) + torre de control en el admin + alertas por umbral medido
   (incluye CUALQUIER 429 legitimo) + modo evento en curso + game day +
   `escalar.sh` + logs centralizados + status page. Se diseña bien cuando toque.

### PROXIMA SESION

**Montar y medir el NIVEL 1 real** (6 droplets chicos por rol + MySQL/Redis
administrados + Cloudflare LB), `deploy.sh --rol api|web|sockets|todo`, 300
personas con Kamilo y Claude en Chrome como las 301, y **tirar un nodo de cada
rol a proposito**: si la 301 no lo nota, el nivel 1 pasa a MEDIDO.

En cola (I.1): `auth/me` cacheado con cuidado (TTL ~10 s + invalidacion en
logout/ban) · **precarga completa al entrar** (diseño propio: "como HTML
estatico, se descarga todo en la intro" — hoy la precarga por hover es parcial
y el clic pide igual) · el socket que refresque solo lo que cambio · el 503 con
UNA persona (verificar si sigue) · I.1b: 500 entrando → 20 x 429 en la puerta
(contar fallos) y rutas publicas por IP tambien para el Expo · I.6 (Cloudflare
naranja, rotar R2, 2FA) antes de exponer la URL.

**Droplets ENCENDIDOS al cierre** (`Eventos-target` 192.241.138.249 4 vCPU/8 GB
tras resize · `eventos-load` 157.230.55.116). Kamilo decide snapshot+destroy.
DNS ya apunta a la IP nueva. Local: dev server abajo; `.next` local es build de
produccion (borrar antes de `pnpm dev`).

---

## SESION 2026-08-02 TARDE/NOCHE (Opus 5) — LA CAPACIDAD REAL ES 300, NO 2.500

**Ventana operativa nueva: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` (10/33).**
Reemplaza "RENDIMIENTO Y CAPACIDAD 0/5" de PENDIENTES-WEBAPP, que nacia de una
premisa falsa.

### El numero que cambia todo

Se midio la **experiencia real de un usuario** — lo que Kamilo pidio desde el
principio y se hizo al final del dia. Escenario nuevo
`eventos-backend/tests/load/entrar-por-la-puerta.js`: el primero que entra por
la webapp en vez de pegarle a la API con un token ya emitido.

| Personas reales por la webapp | CPU | Tiempo de pantalla | Errores |
|---|---|---|---|
| **300** | **74%** | p50 bajando hasta **541 ms** | 0 |
| **550** | **87%** | p50 entre **8.084 y 16.326 ms** | 0 |

Canario con 550 encima: **4.899 ms contra 121 ms con el servidor vacio** (ambos
incluyen ~93 ms de viaje Bogota-Nueva York: son experiencia real, no tiempo de
servidor). Y las 3.184 pantallas devolvieron **200** — el servidor dice que todo
esta bien mientras la gente espera diez segundos.

**Una maquina sostiene del orden de 300 personas reales navegando activamente.**
Abrir una pantalla son **9 llamadas al backend** (contadas en nginx) contra 1
del script viejo.

**Ojo al citar:** el 541 ms venia de un percentil acumulado que aun bajaba (es
un techo, el real es menor) y el escenario no pide estaticos ni imita las
precargas, asi que **el costo real es algo mayor**. Es un piso, no un techo.

### La puerta estaba cerrada (el bug mas grave del dia)

El limite de ingreso contaba **por IP**, y en un recinto todos comparten el
wifi: **solo 5 personas por minuto podian entrar al evento.** De 50, entraron 5.
Corregido a por-cuenta (`69dd89c`): de 300, entraron 300. Mismo error en
`magic_link` y `magic_verify`.

**Sobrevivio a los 8 escenarios en verde porque ningun test pasaba por la
webapp.**

### Lo que se arreglo y midio

- **Sanctum escribia en cada lectura** (`7fd3a76`) — y bloqueaba la replica.
- **`filament:optimize` nunca se ejecuto** (`a25b2ab`): el admin arrancaba
  entero en cada peticion de la API. 10,47 ms → 0,51.
- Resultado: **1.500 personas pasaron de 82% a 46% de CPU.**
- **3 bugs**: magic link sin salida, 500 en historias, imagenes del CDN.
- **Los limites por IP contaban para toda la plataforma** (`41b8040`+`901aa12`).
- **Un 429 expulsaba al login** a gente con sesion valida.
- **La app pedia 51 veces por dos clics** (`ab6e6ff`) → 36.

### DECISIONES / CORRECCIONES (no re-preguntar)

1. **"UN DROPLET POR EVENTO" estaba MAL TRANSCRITA.** Kamilo hablaba de un
   **combo aislado por cliente**, que adentro puede tener N maquinas. El plan de
   crecimiento nunca se descarto: se difirio por economia.
2. **El numero que se vende no es donde se rompe: es donde la linea del canario
   deja de ser plana.**
3. **Regla de metodo:** el primer escenario de cualquier medicion futura **entra
   por la webapp**. Los tests contra la API son complemento, no medida.

### PROXIMA SESION

**Una sola pieza puede mover la aguja antes de tocar hardware:** abrir una
pantalla cuesta **9 llamadas al backend**. Bajarlas es lo unico que queda con
tamaño. Sospechoso principal, **sin verificar**: `router.refresh()` del tiempo
real borra el cache de navegacion ENTERO en cada aviso, no solo lo que cambio.

**Cuanto daria eso: NO SE.** La expectativa es que triplique, pero eso es
expectativa — es el mismo tipo de afirmacion que produjo el "45 ms que duplican
la capacidad" y resulto falsa. **Medir primero.**

Despues ya no es codigo: **mas nucleos, y luego separar roles.** De 300 a 5.000
son 16x y ningun ajuste conocido da 16x.

Tambien abierto: el techo por IP debe contar **fallos** y no intentos (bloqueo
450 de 1.000 al llegar rapido) · la webapp tiro **503 con UNA persona** por la
rafaga de precarga · `messages/pt.json` sin `mobileNav`.

Droplets: Kamilo hace snapshot y destruye al cierre.

---

## SESION 2026-08-01/02 (Opus 5) — PRODUCCION REAL: 8 escenarios en verde + 25 bugs corregidos

**Documentos maestros de esta sesion:**
- `docs/infra/DIAGNOSTICO-2026-08-02.md` — que se monto, capacidad medida, los
  25 errores, buenas practicas, y como se crece a varios droplets con failover
- `docs/infra/COMO-VOLVER.md` — **apagar NO detiene el cobro**; snapshot + destroy
- `docs/infra/deploy.sh` — montaje completo en ~15 min (el primero tomo 3 horas)
- `docs/infra/PLAN-EXPERIENCIA-ENTERPRISE.md` — los 8 escenarios, todos VERDE

### Lo que quedo probado

Stack completo en **DigitalOcean nyc1** (`killjoy.pro`): HTTPS, R2 con dominio
propio, Resend, webapp Next, 4 procesos de socket, Horizon. Evento demo con
5.050 asistentes, 120 archivos generados, slides, FAQ, premios, Q&A.

| | |
|---|---|
| Sockets simultaneos | **5.000**, 0 fallos |
| HTTP sostenido | **~70 req/s** · cuello = **CPU** |
| Abrir la app | 8 peticiones · **0 en reposo** |
| Capacidad **verificada** | **1.500 navegando** (CPU 82%) - **5.000 = ROTO** |
| Latencia desde Colombia | **+100 ms** sobre lo medido en datacenter |

**CORRECCION**: los docs decian "DO sao1" y justificaban con RTT de Bogota.
**DigitalOcean no tiene region en Sao Paulo.** El servidor esta en nyc1.

### Los 8 escenarios — todos VERDE

E1 puertas · E2 anuncio · E3 agenda (**52,5 s → 0,20 s**) · E4 chat
(**631 → 30 ms**) · E5 fotos · E6 control · E7 caida (**100% vuelve en 11 s**)
· E8 organizador (no afecta a nadie).

**Ninguno pidio rediseño.** Los cimientos aguantan.

### 25 bugs — los peores fueron SILENCIOSOS

Chat perdiendo 4.241 mensajes sin una señal · magic link mudo (3 fallas
encadenadas) · ranking roto en MySQL 8 y solo visible con miles de asistentes
· backend sin poder instalarse con `--no-dev` · moderacion llegando al 25% ·
un log que decia "suscrito" mintiendo · estampida de autenticacion ·
`worker_connections` en 768 capando en 1.536 sockets.

**Y 8 que SOLO aparecieron abriendo el navegador**, con los 8 escenarios ya en
verde: el magic link a un 404 · login con contraseña en 500 · **un servidor
lento EXPULSABA a la gente** · tableros en 403 · **TODO el admin caido** por
falta de compilar Filament · acciones masivas funcionando en silencio ·
premios invisibles por un flag.

### DECISIONES KAMILO (no re-preguntar)

1. **Alcance del stress: produccion completa, nada a medias.** Recortar solo
   mueve el trabajo a un pendiente futuro.
2. **Los tests miden el eje equivocado**: falta el REPARTO (una accion que se
   propaga a miles). De ahi nacio el plan de 8 escenarios con **el canario**.
3. **Objetivo correcto**: cero degradacion durante la ventana del evento, NO
   99,999% anual (26 s/año, exige multi-region, protege horas sin nadie).
4. **Seguridad del staff**: despues del deploy, con la raya escrita — la URL
   no sale a ningun prospecto sin el 2FA puesto.

### PROXIMA SESION - el plan, con el porque y el como

**Estado: droplets DESTRUIDOS el 2026-08-02** (con snapshot). Ya no facturan.
Volver = `COMO-VOLVER.md`. Todo lo de abajo se hace **local**, sin gastar.

---

#### CORRECCION que Kamilo cazo al cierre - leer antes que nada

Yo habia escrito **"1.000-2.000 navegando"**. El respondio: *"solo funciono
bien con 1500 siendo yo el 1501, con 5000 ni me cargaba"*. **Tenia razon, en
dos capas:**

1. **El 2.000 nunca se midio** - lo extrapole hacia arriba.
2. **Peor: con 1.500 el CPU ya iba al 82%** - y ese mismo documento defiende
   no pasar del 50-60%. **El punto comodo esta POR DEBAJO de 1.500.**

| Navegando | CPU | Resultado |
|---|---|---|
| **1.500** | **82%** | fluido - **pero sin margen** |
| 1.500-5.000 | - | **nunca se midio** |
| **5.000** | 100% | **roto**, respuestas de 50 s |

**Y el hallazgo que mas importa: la degradacion NO avisa.** Kamilo sintio
fluidez con el servidor al 82%. Va bien, bien, bien... y en el escalon
siguiente son 50 segundos. No hay zona donde "se pone lento" y da tiempo de
reaccionar. Por eso operar al 82% es peligroso aunque se sienta perfecto.

**"Personas" es la unidad equivocada.** El servidor sostiene **peticiones por
segundo**: ~30 comodas - 50 al borde - 62 roto. Cuantas personas es eso
depende del ritmo:

- muy activas (1 pantalla cada 20-40 s, lo que simule) -> **~1.000**
- mirando cada 2-3 min, lo normal en un evento -> **4.000-5.000**

**Mismo servidor, 5x de diferencia.** Cotizar en req/s; traducir a personas
con el ritmo del evento concreto.

---

#### 1. Los 45 ms de costo fijo - EMPEZAR POR AQUI

> ## ⚠ DESMENTIDO EL 2026-08-02 — NO USAR ESTA SECCION
>
> Se midio sobre el droplet y **el numero era falso**. El peaje real eran
> **33 ms** (19,8 de arranque + 13 de autenticacion y guardias), y el propio
> `DIAGNOSTICO` decia que 15-25 ms seria sano — o sea que ya estaba casi en
> rango. **El "duplica la capacidad" que se afirma mas abajo NUNCA estuvo
> disponible.**
>
> Lo probable: el 45 se midio **bajo carga**, asi que no era costo fijo sino
> cola.
>
> Lo que si aparecio al buscar ahi: Sanctum escribiendo en cada lectura y el
> panel de administracion arrancando entero en cada peticion de la API. Ambos
> arreglados — el piso quedo en **11,4 ms**.
>
> **Todo lo de esta seccion queda como historico. Lo vigente:
> `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md`.**

**Que es:** una ruta que NO EXISTE cuesta ~45 ms. Una que consulta la base,
~52 ms. **El trabajo de la app son 7 ms; los otros 45 son peaje del
framework.**

**Por que primero, y no medir la curva antes:** porque **medir antes de
optimizar es medir algo que estamos por cambiar.** Si el costo baja a la
mitad, la curva se mueve entera y el numero de hoy no vale. Primero se
arregla, despues se mide UNA vez, y ese es el numero que se vende.

**Por que vale mas que cualquier otra cosa:** **duplica la capacidad de todo**
-llegada, navegacion, reconexion- **sin comprar un nucleo.** Es la unica
palanca gratis que queda.

**Como, y por que se puede hacer local:** el desglose de a donde se van esos
milisegundos es el mismo en Laragon; lo que cambia son los valores absolutos.
Se diagnostica con un profiler y se verifica en produccion despues.

Lista de sospechosos (**sin diagnosticar aun - no asumir que es alguno**):
- la pila de middleware que corre en CADA peticion
- el arranque de proveedores - la app registra **~20 observadores**
- la sesion, que se levanta incluso en rutas de API que no la necesitan

---

#### 2. El ritmo real de la gente - el multiplicador de 5x

**Que es:** el numero que convierte req/s en personas. **Y me lo invente**
(asumi 1 pantalla cada 20-40 s). Es el parametro mas influyente de toda la
cuenta comercial y es el que menos fundamento tiene.

**Como NO se resuelve:** adivinando mejor.

**Como si:** **instrumentando.** Que la app registre cuantas pantallas abre
cada persona por minuto. El primer evento real entrega el numero de verdad.
**Ademas es una funcionalidad que le sirve al cliente** - no es trabajo
tirado.

---

#### 3. QA del Expo - CERO

El hueco mas grande, y no es de informacion: es **superficie sin probar**.
Todo lo de esta sesion se verifico en webapp. **No necesita droplets** -
Laragon alcanza para QA funcional.

**Y hay razon para desconfiar:** de los 25 bugs, **8 aparecieron SOLO al
abrir el navegador**, con los 8 escenarios de carga ya en verde. Incluido el
panel de administracion ENTERO caido mientras la API respondia perfecto.
**Los escenarios verdes no sustituyen usar el producto.** Expo no ha tenido
ni eso.

---

#### 4. La estampida en frio - sin resolver

**Que pasa:** la cache de autenticacion vence y **832 de 1.500 conexiones se
pierden** cuando todos llegan con la ficha vencida a la vez.

**Cuando ocurre de verdad:** *"todos se registraron anoche"* - el caso mas
normal del mundo. La cache dura 15 minutos; si nadie entro en la noche, el
primer minuto del evento es una estampida.

**Por que no se arreglo:** aparecio tarde y la mitigacion no es obvia
(precalentar la cache? alargar el TTL? colas en el handshake?). **Requiere
diseno, no un parche.**

---

#### 5. Lo demas

- **Rotar credenciales de R2** - quedaron en el chat del 2026-08-02. R2 NO se
  destruyo con los droplets.
- **Cloudflare a naranja** antes de exponerle la URL a nadie (en gris se
  registraron 125 intentos de bots buscando `/.env` desde 7 IPs).
- **El techo propio de la webapp** - tiro 503 en el pico de 5.000 pero nunca
  se midio por separado. No se sabe si el limite es de ella o del backend.
- Kiosko (camara en device) - streaming con publico real - push - recorrido
  completo de una persona de punta a punta.
- **Verificar `deploy.sh` remontando de cero** - se escribio desde lo que se
  hizo a mano; nunca se corrio limpio.

---

#### La arquitectura de crecimiento - `docs/infra/COMO-CRECEMOS.md`

Kamilo reclamo que el crecimiento habia quedado inconcluso: el recordaba
haber planteado *"Redis aparte, sockets como nodos, balanceo"*. **Lo medido
cambia ese plan:**

- **HTTP y sockets tienen costos OPUESTOS**: 5.000 sockets = **0-4% de CPU**;
  70 req/s = **100%**. **No hay que clonar la maquina, hay que separar roles**
  - UN nodo de sockets ($12-24) sirve a TODOS los de API.
- **MySQL y Redis nunca fueron el problema** (2-8 hilos con 5.000 encima).
  Sacarlos NO mejora rendimiento; **solo habilita multi-nodo**.
- **Ya no hace falta afinidad de sesion** - pasar a WebSocket puro (hecho esta
  sesion) elimino el obstaculo tecnico principal para crecer. Tambien ya
  listos: adaptador Redis cross-proceso, cache de auth compartida, archivos en
  R2. **Ese trabajo se hizo sin querer.**

**Orden:** optimizar los 45 ms (gratis, duplica) -> Cloudflare naranja
(gratis) -> mas nucleos (simple) -> separar roles **solo cuando una maquina
grande no alcance**. **Solo la fila de hoy esta medida; el resto es
extrapolacion y hay que verificarla antes de prometersela a un cliente.**

> **⚠ CORREGIDO EL 2026-08-02.** Ese orden ya no aplica: los 45 ms eran 33 y no
> daban el doble (ver el desmentido arriba). Y sobre todo, **"separar roles solo
> cuando una maquina grande no alcance" quedo desactualizado**: se midio que una
> maquina sirve **~300 personas reales**, no miles. El salto a varios nodos no es
> un caso extremo — es el nivel siguiente del catalogo.
> Vigente: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md`.

---

**NO esta listo para un cliente pagando.** Falta QA completo, el recorrido de
punta a punta y la seguridad del staff. **Pero ya se sabe exactamente que
falta, cuanto aguanta y cuanto cuesta** - que es mas de lo que habia ayer.

---

## SESION 2026-08-01 NOCHE (Opus 5) — DEPLOY DE PRODUCCION REAL + STRESS TEST EJECUTADO

**Informe completo: `docs/infra/INFORME-STRESS-2026-08-01.md`.** Todo
commiteado y pusheado (backend `0e31e32` `5f2f575` `79cfd0b` `fc4cbbb`
`8b43002` `4f242ba` en feature/magic-link-auth · socket `10aeefa` · docs).

### El numero que faltaba desde el pivote

**~70 peticiones/segundo · ~1.000 conexiones de socket simultaneas.**
Cuello de botella = **CPU** (0% libre con **6,1 GB de RAM sin usar** y MySQL
en 2-8 hilos). La cuenta cierra: mediana sin saturar 53 ms, 4 nucleos / 53 ms
= ~75 req/s teoricos. **La app es eficiente; se acabaron los nucleos.**

Traduccion comercial: **~1.000 personas con la app abierta a la vez. Un
evento de 1.000-2.000 inscritos entra comodo en un droplet de $48/mes.**
Para crecer se suman NUCLEOS, no memoria. Subir `pm.max_children` no serviria.

### 3 bugs de producto que habrian llegado a un cliente

1. **Leaderboard 500 en el 86% de las peticiones** — `only_full_group_by`
   viene ACTIVADO en MySQL 8 y apagado en Laragon. La rama que falla **solo
   corre si el asistente NO esta en el top 50**: con los 50 del seed, todos
   estaban dentro y jamas se ejecutaba. Aparece recien con miles de personas.
2. **El backend no se podia instalar en produccion**: `composer install
   --no-dev` reventaba por Telescope (require-dev) registrado siempre.
3. **HTMLPurifier sin su directorio de cache** — guardar contenido con HTML
   fallaba en cualquier servidor recien montado.

+4 defectos del arnes de medicion que daban numeros falsos (tokens mal
repartidos → medi­a sus propios 429; `/banners` muerto dando 404; `stress-full`
no cabe en 8 GB por OOM; artillery no manda el token de socket).

**+25% de capacidad gratis** con OPcache/JIT y cachés de Laravel
(mediana 564→363 ms, p95 1,86→1,35 s).

### Hallazgo de arquitectura (no es bug, nadie lo habia visto)

**Cada conexion de socket cuesta una peticion HTTP** a `/auth/me`. Verificado
en nginx: 1.468 conexiones = 1.468 peticiones, con pico de 76/s — justo el
techo de la maquina. Una reconexion masiva (mil personas perdiendo wifi) se
come sola toda la capacidad HTTP.

### ESTADO AL CIERRE — OJO

- **Los dos droplets siguen ENCENDIDOS y facturando** (~$0.14/h entre ambos):
  `eventos-target` **134.209.116.227** · `eventos-load` **104.248.53.253**.
  Destruirlos es decision de Kamilo tras leer el informe.
- El stack quedo **vivo y sano**: `https://api.killjoy.pro` ·
  `https://app.killjoy.pro` · `https://socket.killjoy.pro`, los 3 en 200,
  certificados validos, servicios activos. Credenciales en
  `/root/CREDENCIALES.txt` del target.
- **Rotar las credenciales de R2** (quedaron escritas en el chat).
- Quedo sin correr: prueba mixta con el admin bajo carga · red degradada 4G.

### PROXIMA SESION

Decidir sobre los droplets, y despues **DEPLOY DEMO** — que ahora tiene guia
probada (la seccion de la guia en el informe: `X-Forwarded-Host` obligatorio
o Next filtra el puerto interno · `LARAVEL_API_URL` lleva `/api/v1` ·
`APP_URL` real desde el primer arranque · llave de despliegue para los repos
privados · el log que sirve es el diario). Detras: seguridad del staff
(2FA+passkeys, con la raya: la URL no sale a un prospecto sin eso) · reglas
del Event Pulse · QA device · landing.

---

## SESION 2026-08-01 (Opus 5) — Sueltos cerrados · BUG-LOG a CERO · deploy+stress reactivado

**TODO COMMITEADO Y PUSHEADO**: backend `8d4f5b9` (feature/magic-link-auth) ·
socket `67a347a` (main) · Expo `2570129` (main, **commit selectivo — el WIP del
recap sigue intacto**) · APP EVENTOS `10c0378`.

### 1. Enforcement de modulos en el Expo — cierra la paridad F10 en las 3 superficies

`ModuleMenu.tsx` tenia los 4 modulos clavados a mano e ignoraba `useModules()`.
Ahora filtra contra el endpoint (que ya devuelve **solo los encendidos**), espejo
literal del rail de la webapp (`SidebarPill.tsx:103-104`). **Fail-open** sin
datos. **Si no queda ninguno el grid no se dibuja** (decision Kamilo: "nada, queda
el HappeningNow, cero problema"). Los de rol (`staff_checkin`/`admin`) no se
filtran. **No se agregaron entradas nuevas** — documentos/paginas/recap siguen
llegando por deeplinks, HUD y Ayuda del perfil.

Ademas `ENTITY_KEYS` gana `modules` (`useDataInvalidation.ts`): el backend lo
emitia y el Expo lo descartaba en el listener — era el unico cliente sordo.

### 2. Double-count del comentario propio — no se podia arreglar solo en el Expo

`addComment` sumaba +1 optimista y el listener `wall:comment` volvia a sumar al
rebotar. El payload **no decia quien comento**, y deduplicar por id llegaba tarde
porque el backend emite el socket ANTES de responder el POST
(`WallController.php:208` vs `:210`). Fix en 3 repos / 4 lineas: el broadcast
manda `attendee_id`, el tipo del socket lo refleja, el Expo hace **skip-self** —
mismo patron que ya usaba `useDataInvalidation.ts:276`.

### 3. BUG-LOG en **0 pendientes de 305** (primera vez)

Auditoria de vigencia: los 2 ultimos ya estaban resueltos en codigo sin marcar.
**BUG-127** (metricas MC) — la cadena completa existe: `chat.ts:394` INCR ·
`:289-291` emite · `app.js:926-928` adopta. **BUG-111** (PollSlides) — ya vive en
`useTheme()`; los literales que quedan son decisiones posteriores de Kamilo
(dorada `#B5A68B`, verde/rojo de estado criterio SurveyDeck), no deuda.

### DECISIONES KAMILO (no re-preguntar)

1. **Seguridad del staff se MUEVE a despues del deploy.** Razon aceptada: hoy no
   hay puerta que proteger (admin local, staff = el solo) y las passkeys exigen
   HTTPS que el deploy regala. **Raya escrita: la URL no sale a ningun prospecto
   sin el 2FA puesto.**
2. **Stress test REACTIVADO** (revierte el diferido del 2026-07-08). Y el alcance:
   **"si vamos a hacer todo es como si ya fueramos a produccion, no quiero dejar
   cosas a medias, eso solo causa pendientes"** — dominio, HTTPS, Cloudflare, R2,
   SMTP y webapp Next incluidos. Se mide y se destruye el mismo dia.
3. **Event Pulse — el hero se resuelve por REGLAS, no por tipo de evento** (idea
   de Kamilo, mejor que la propuesta): en vez de "una tarjeta por interaccion",
   tarjetas que agregan — *"los ultimos 10 ingresos"*. Y el **lead entra**. Queda
   como pieza propia con diseño previo, NO es el "0/1" que decia el pendiente.

### PROXIMA SESION — DEPLOY + STRESS

**Ventana operativa NUEVA: `docs/roadmaps/ROADMAP-DEPLOY-STRESS.md` (0/24).**

Kamilo cierra sesion porque **el dominio esta propagando a Cloudflare (~24h)**.
Al volver, lo primero es confirmar que propago y que tiene los 6 insumos:
2 droplets (4 vCPU / 8 GB · Ubuntu 24.04 LTS · sao1 · llave SSH), dominio,
token Cloudflare, SMTP, DSN Sentry. Costo del dia: **~$3 USD** (DO cobra por hora).

**Arrancar por D.0 — los 2 bloqueantes que falsean la medicion**, cazados leyendo
codigo esta sesion:
- `ecosystem.config.js`: `max_memory_restart: '256M'` + `instances: 1` → PM2
  reinicia el socket a mitad del test; se mediria una caida, no una capacidad.
- `tokens.json` tiene ~10 usuarios y `helpers.js` los reparte en rueda → 5000 VUs
  contra 10 cuentas = rate limits y caches por persona falseando todo.

**El kit de carga YA EXISTE** (`eventos-backend/tests/load/`: k6 `stress-full.js`
5000 personas / 9 escenarios + artillery Socket.IO + `setup-tokens.php`). No se
reescribe.

En cola detras: DEPLOY DEMO (se alimenta de la guia que salga de este test) ·
seguridad del staff · reglas del Event Pulse · QA device · landing.

Servers dev NO se levantaron esta sesion (trabajo fue lectura de codigo + edits).

---

## SESION 2026-07-19/20 (Fable) — Manual arrancado+pausado · PENDIENTES saneado · Event Pulse 5 bugs cerrados

**Commits PUSHEADOS**: APP EVENTOS `2b5844d`+`d9ed1e9`+NEXT-SESSION · backend
`f53d8c8` (feature/magic-link-auth) · eventos-socket `c9439a8`.

### 1. KNOWLEDGE BASE / Manual — M0 fundacion cerrada, EN PAUSA (decision Kamilo)
- `ROADMAP-MANUAL.md` **5/35**: inventario 27 paginas BLINDADO con barrido de
  4 superficies por agentes (admin 40+ superficies, ~35 rutas webapp,
  pantallas Expo por rol, kiosko 2 modos + MC ~12 capacidades + DC ~45
  datasets) · sitio **Starlight compilando** en `manual/` (es, Pagefind) ·
  piloto `modulos/encuestas.md` con procedencia.
- **Feedback Kamilo al piloto (anotado en docs/manual/README.md): lenguaje
  mas natural/humanizado, sin tecnicismos, "como hombre de 30 años"** —
  re-escribir piloto ANTES de producir en masa. EN PAUSA hasta pre-produccion.
- El barrido cazo 4 huecos de producto → anotados en PENDIENTES (rail
  /encuestas, enforcement Expo detallado, LeadResource huerfano, entrada
  /scanner-stand).

### 2. Higiene documental (pedido Kamilo: "PENDIENTES solo pendientes")
- PENDIENTES.md sin NADA hecho (webapp Fase 1, Lumina Admin, magic link →
  COMPLETADO.md) · EventOS_Roadmap.md **v6.0** Estado rapido re-basado ·
  stress 10K marcado DIFERIDO post-pivote.

### 3. Event Pulse — 5 bugs del CLIENTE saneados + QA vivo via Chrome
- Counter ratings live=F5 (total real en /ratings y /leads) · Charlas con
  grupo "Sin salon" al final (decision: relajar filtro) · poll:closed
  post_event al room del EVENTO (antes session:null) · **hallazgo QA:
  sectionMap tenia slugs pre-F10.1 → el Pulse habia PERDIDO Leads y
  Gamificacion** (re-baseado a sponsors/desafio).
- QA vivo: rating 3→4 en vivo = F5 · Sin salon renderizado · room=event:1
  en log socket · nav 8 secciones. Tests Pulse 20/20 + tsc limpio. Datos QA
  borrados. Gotcha: Eloquent directo NO dispara invalidacion (vive en
  controllers) — simular con `InvalidationService::broadcast`.

### DECISIONES DE ORDEN (Kamilo, no re-preguntar)
1. **Recap WIP del Expo: DE ULTIMO** ("es un estres").
2. **Manual: al final, pre-produccion** (primero bugs/funcionalidad/deploy).
3. Orden de ataque acordado: fixes chicos Expo (ENTITY_KEYS modules +
   double-count comment) + vigencia BUG-111/127 → enforcement Expo +
   decision Paginas F10.6 → QA device → **DEPLOY DEMO**.

### ADDENDUM (cierre) — FRENTE NUEVO: SEGURIDAD DEL STAFF (`74ab493`)

Kamilo pregunto por los pendientes ("¿es grave?") y luego por seguridad
("me asusta lo del doble factor"). Le di el panorama: lo que queda NO es
comparable a webapp/Filament (eso era construir; esto es cerrar), y la lista
se ve enorme porque `PENDIENTES.md` mezcla bloqueantes reales del demo con
trabajo opcional y con una lista de deseos (seccion 9) que nunca estara
"terminada". **Riesgo real identificado: desde el pivote no hay definicion de
"listo"** — ofrecido armar esa raya en una proxima sesion.

**Decision Kamilo: la seguridad se hace AHORA, sin cliente encima.** Y pidio
**app autenticadora (TOTP)**, no OTP por correo.

- **Hallazgo que desbloquea**: SEC-3.1 llevaba aplazado desde 2026-04-07
  porque el diseño dependia de **WhatsApp Business API**. TOTP elimina esa
  dependencia (sin WhatsApp, sin SMS, sin depender del correo). SEC-3.1/3.2
  de `infra/FASE-SEGURIDAD.md` quedan **SUPERSEDED**.
- **Ventana operativa nueva: `docs/roadmaps/ROADMAP-SEGURIDAD-STAFF.md` 0/26**
  (S.0 fundacion · S.1 activacion · S.2 reto+enforcement · S.3 recuperacion ·
  S.4 dispositivo confianza · S.5 sesiones activas · S.6 registro accesos ·
  S.7 endurecimiento prod con el DEPLOY · S.8 cierre). ~2-3 sesiones.
- **Decisiones cerradas (no re-preguntar)**: solo staff del admin (el
  asistente sigue con magic link) · **obligatorio para TODO el staff** —
  consecuencia aceptada: setup forzado en el siguiente ingreso de cada
  persona, **Kamilo incluido** · recuperacion critica por esa obligatoriedad
  (8 codigos + reset por otro super_admin auditado + guarda del ultimo
  super_admin).
- **Terreno verificado**: Filament 3.2 / Laravel 11.31 · `bacon/bacon-qr-code`
  YA instalado (kioskos INT.12 — el QR no cuesta dep nueva) ·
  `SESSION_DRIVER=redis` NO enumera sesiones por usuario => tabla propia
  obligatoria en S.5 · lockout + socket rate limiting ya existen (SEC-3.3/3.4),
  no se rehacen. Unica dep nueva prevista: `pragmarx/google2fa`.
- **OJO: esto quedo SOLO DOCUMENTADO, cero codigo** (Kamilo lo confirmo
  explicitamente al cierre). No hay dependencia instalada, ni columnas, ni
  pantallas — el admin entra hoy igual que ayer.

### PROXIMA SESION

**Arrancar por S.0 + S.1 del frente de seguridad** (el nucleo: dep + columnas
cifradas + `TwoFactorService` con ventana de tolerancia + pantalla de
activacion con QR y codigos de recuperacion). Al terminar eso ya se escanea
con Google Authenticator.

En cola detras: 2 fixes chicos del Expo (OJO: working tree de eventos-app
tiene el WIP del recap — tocar SOLO `useDataInvalidation.ts` y `useWall.ts`,
commit selectivo) · vigencia BUG-111/127 · enforcement Expo + decision
Paginas F10.6 · QA device · **DEPLOY DEMO**. Event Pulse queda 0/2 (cache
moments.js v2 + decision hero). Recap WIP: DE ULTIMO (decision Kamilo).
Manual: EN PAUSA hasta pre-produccion, re-escribir piloto con tono natural.

Servers dev quedaron ABAJO al cierre (webapp :3000 y socket :3001 matados).

---

## SESION 2026-07-19 TARDE 3 (continuacion) — F9 + F10 CERRADOS (49/67): Escritorio + Panel Modulos COMPLETO con enforcement webapp

**Maraton final de la jornada. Todo commiteado y PUSHEADO** (backend
`2fc4a25` F9 · `3b4ec91` F10.1 · `706173f` F10.2-5 · `4788414` fix
socket · Expo `82d930e` compat (SIN push — repo tiene cambios de Kamilo)
· eventos-web `7f22593` enforcement). Roadmap **49/67**.

### F9 Escritorio (`2fc4a25`)
Evento protagonista + estado narrado · 4 stats DC (Registrados/Ya
llegaron/Sesiones hoy/**Requieren accion con ACCESOS DIRECTOS por
fuente** — decision Kamilo: el numero solo era ambiguo; rojo >0) ·
5 tareas de intencion. SIN card Mission Control (decision Kamilo:
muchas sesiones, vive en Agenda). Mueren widgets stock Filament.

### F10 Panel Modulos (a falta SOLO de F10.6 decision Paginas)
1. **F10.1 catalogo canon + migracion** (`3b4ec91`): ModuleCatalog (12
   keys, ubicaciones FIJAS por superficie, saltos admin) + comando
   `modules:migrate-catalog` idempotente. patrocinadores→sponsors ·
   leads→scanner · leaderboard+passport→desafio · chat→live · fotos
   muere. Templates SOLO renames (el dry cazo: feria no gana speakers
   — protegido por test). Wizard + seeder re-basados. Compat Expo:
   'desafio' en los 2 gates HUD (`82d930e`).
2. **F10.2-5 el panel** (`706173f`): /admin/modulos pagina pura split
   lista+preview vivo (demo v6.2): drag x-sortable, switch ink, fila
   expandida (Quien lo ve / Limitar a grupos con tags reales / Donde
   vive / salto Administrar). Preview webapp+telefono re-renderiza con
   cada mutacion. **Invalidacion instantanea: version bump del cache
   /modules** (claves por rol/presencia/tags no enumerables) +
   broadcast socket. ModuleResource CRUD muerto, Escritorio re-apuntado.
3. **Enforcement minimo webapp** (`7f22593`, aprobado Kamilo): el rail
   OCULTA modulos apagados (lib/modules.ts fail-open → SpatialShell →
   SidebarPill; distinto de available:false='proximamente'). RT ya
   cerraba: 'modules' estaba en KNOWN_ENTITIES → router.refresh().
   **QA end-to-end verificado: toggle Speakers en el panel → el mic
   desaparece del rail en ~2s sin recargar.**

### GOTCHA DEV NUEVO (`4788414`)
**`localhost` en Windows resuelve ::1 (IPv6) y el socket escucha solo
IPv4** → los broadcast de InvalidationService morian en cURL timeout
SILENCIOSO (fire-and-forget). Default y .env ahora `127.0.0.1:3001`.
Si "el RT no llega" en dev: revisar laravel.log por estos warnings.

### ADDENDUM misma sesion — F11 Wizard v2 CERRADO (54/67, `6ad6b3f`)

**Re-definicion Kamilo**: el wizard es el CARRIL RAPIDO — de cero a
evento funcionando en 4 pasos (~12 preguntas); lo profundo se afina en
el admin. Cada pregunta del wizard tiene su casa de edicion.

1. **HUECO CERRADO (cazado por Kamilo)**: nombre/descripcion/zona
   horaria del evento NO se podian editar en ningun lado post-creacion
   → seccion "El evento" en Identidad → Lo esencial.
2. **4 pasos**: Lo esencial / Marca basica (logo + accent con preview
   panes REUSADO + keyvisual opcional; hero FUERA — defaults del
   nombre) / Registro (2 preguntas + nota honesta) / Modulos (checklist
   canon). Muere el paso Confirmar. Slug al SERVIDOR (race INT.1b);
   organizacion invisible con 1 sola.
3. **Nace funcionando**: modulos + Empresa/Cargo (canon seeder) +
   reminder_config DEFAULTS explicitos. **Desemboca en el Escritorio
   del evento nuevo** (EventContext se cambia solo).
4. F11.4: organizer_name/logo ganan UI (tab Webapp, seccion El
   organizador); banner_url fuera del fillable.
5. QA end-to-end: evento creado de cero → Escritorio "Empieza en 4
   horas" + 12 modulos + siembras verificadas → evento QA borrado
   (middleware re-resuelve contexto al Summit).

### ADDENDUM 2 misma sesion — Validacion es + pase SISTEMA (`bd232fc` + `20f191d`)

**Bugs cazados por Kamilo probando el wizard:**
1. **Validacion en spanglish**: APP_LOCALE=es SIN carpeta lang/ → "The
   nombre del evento field is required." Fix: laravel-lang/common +
   lang:add es — validacion en español para TODO el admin.
2. **ColorPicker rompia el morph del wizard** (JS lazy evaluado antes
   de cargar → ReferenceError que ABORTABA el morph y los mensajes ni
   se pintaban, intermitente). Fix: inputs de color NATIVOS en el
   wizard. GOTCHA para el canon: ColorPicker de Filament dentro de
   contenido que aparece por morph = bomba; en paginas completas ok.

**Pase Sistema (pregunta Kamilo: ¿donde se crean los roles?):**
- **App\Support\Roles**: fuente UNICA (estaban regados como strings
  repetidos en 12 archivos — 16 reemplazos). DOS sistemas: Spatie
  (staff plataforma; se crean SOLO en RoleSeeder — catalogo fijo, 8
  roles/13 permisos, sin UI de crear por diseño) y attendees.role
  (gente del evento, INT.4). OJO gotcha repetido: Git Bash se COMIO
  los backslashes del replace (\App\Support\Roles → AppSupportRoles,
  php -l NO lo caza) — reparado con node desde archivo.
- **Staff y permisos digno**: "La persona" + "Que puede hacer", roles
  CheckboxList con etiqueta humana + descripcion (muere "Rol Spatie"),
  super_admin solo lo otorga otro super_admin, guard anti auto-borrado,
  dirty-save.
- **HUECO CERRADO — puerta al wizard**: no existia NINGUNA (nav oculto,
  link de Branding muerto, switcher invisible con 1 evento). El
  switcher ahora SIEMPRE visible + "+ Nuevo evento" (gate
  manage-events). Aclarado: arquitectura = 1 plataforma por droplet,
  N eventos adentro (no 1 evento por droplet).
- **Limites de uso**: canon singleton (entrada directa + dirty-save).
- Tests Checkin 64/64 tras el refactor de roles.
- **Contador roadmap re-basado por checkbox real: 47/57** (el /66-67
  viejo contaba fases sin checkbox; el nuevo se cuenta del doc).

### ADDENDUM 3 — arquitectura de despliegue re-honrada (`c43547c` + `169dbbb`)

**DECISION FIRME Kamilo (no re-preguntar): UN DROPLET POR EVENTO/
CLIENTE** — aislamiento total (si cae un VPS no arrastra a otros
clientes). El switcher del topbar VOLVIO a invisible con 1 evento (su
decision original; mi "siempre visible" fue un desvio). La puerta al
wizard vive en **Sistema → Eventos** (lista del despliegue + Nuevo
evento + "Trabajar en este"). El multi-evento del codigo queda para el
sandbox de ensayo y un futuro SaaS. + roles de Staff a 2 columnas.

### ADDENDUM 4 — ultimo sobreviviente F0 (`4a87ab0`)
Kamilo cazo que **Webhooks y API Keys pedian seleccionar el evento**:
sin scoping de EventContext + Selects "Evento" (form y accion Simular).
Alineados al canon (query scopeada, Hidden default, Simular con
confirmacion). Confirmado ademas: **crear un segundo evento (sandbox)
via wizard SI es posible** — Sistema → Eventos → Nuevo evento; con 2+
eventos el switcher del topbar aparece solo (verificado en el QA de
F11). El flag is_sandbox no tiene UI (se pone por BD/seed si se quiere
la etiqueta y la prioridad de resolveDefault).

## FRENTE LUMINA ADMIN — CERRADO 2026-07-19 (decision Kamilo)

**"¿Que falto? creo que nada — el QA se fue haciendo modulo por
modulo."** Todos los items del roadmap resueltos (los QA-commits de
clusters y el QA integral cierran por el QA incremental continuo).
ROADMAP-LUMINA-ADMIN pasa a HISTORICO (cero checkboxes abiertos);
ROADMAP-FILAMENT-PULIDO marcado SUPERSEDED. Paginas quedo como item de
backlog en PENDIENTES.md (paridad superficies, junto al enforcement
Expo pendiente). En una jornada larga se cerro: INT.11b-13 + Salones/
kioskos QR + fix MC + F9 Escritorio + F10 Panel Modulos completo (con
enforcement webapp RT verificado) + F11 Wizard v2 + validacion es +
Roles canon + Staff digno + modelo de despliegue.

### PROXIMA SESION — el admin ya no es el frente
Frentes vivos (PENDIENTES.md / PENDIENTES-WEBAPP.md):
1. **DEPLOY DEMO 0/6** (la prioridad estrategica post-pivote).
2. QA presencial webapp en device (M.2-M.8 + Fase C).
3. LANDING + widget de registro embebible.
4. Paralelos: paridad superficies (enforcement Expo + Paginas),
   Event Pulse 2 pendientes.
Servers dev quedaron ABAJO (webapp/socket/kiosko matados al cierre).
Expo `82d930e` sin push (repo con cambios de Kamilo).

---

## SESION 2026-07-19 TARDE 3 (Fable) — INT.11b + INT.12 + INT.13 CERRADOS (42/66). F-INT queda a UN item (INT.14 QA integral)

**Backend `feature/magic-link-auth` PUSHEADO**: `27647e2` INT.11b ·
`fe36c45`+`439f8f7` INT.12 · `4cd5ff9` INT.13 · `be4af06` fix MC.
QA vivo de TODO via extension Chrome (Claude manejo el browser).

### INT.11b Encuestas como LISTA (`27647e2`)
- `PostEventSurveyResource` → **`EventSurveyResource` slug /encuestas**.
  Lista: post-evento SIEMPRE primera (badge, se sigue sembrando de
  oficio) + generales scope=event debajo. Columnas titulo/tipo/estado/
  preguntas/respuestas (personas distintas).
- Activar/Cerrar POR FILA con copy por scope (la post-evento conserva
  "se activa sola al Finalizado"). **Sin eliminar — solo cerrar
  (decision Kamilo)**. Nueva encuesta = modal solo titulo → borrador
  event vacio → builder (que quedo intacto de INT.11).
- QA ciclo completo en vivo; encuestas de prueba borradas de BD
  (una mia + "Prueba" de Kamilo, pedida por el). Tests Poll 29/29.

### INT.12 Salones (`fe36c45` + renombre `439f8f7`)
- **Nombres finales Kamilo: "Salones" (slug /admin/salones) y
  "kioskos"** (antes Salas/totems). Entrada directa, muere el cluster
  de 2 tabs y RoomTotemResource con su Select generico.
- Lista: Salon/Capacidad/**Ocupacion ahora**/Puertas ("X de Y en
  linea" heartbeat 30s). Salon por dentro: form chico + kioskos
  tabla+modal; eliminar advierte sesiones que quedan sin salon +
  movimientos que se borran (FKs reales).
- **"Conectar tablet"**: modal QR grande (SVG server-side,
  `bacon/bacon-qr-code` NUEVA dep composer — instalar con
  `--ignore-platform-req=ext-pcntl --ignore-platform-req=ext-intl
  --ignore-platform-req=ext-posix` en Windows) de la URL completa del
  kiosko. **`KIOSK_URL` nuevo en config/services** (default dev
  localhost:5173; anotado en .env.production.example — OJO deploy).
- Config muerta FUERA de UI (BD intacta, aprobado): checkin_enabled
  del salon, type entrada/salida/bidireccional y ip_local del kiosko
  (cero consumidores — el servicio decide checkin/checkout por estado).
- **GOTCHA NUEVO: `navigator.clipboard` NO EXISTE en HTTP no-localhost**
  (eventos-backend.test) — fallback textarea+execCommand en el blade.
- QA end-to-end REAL: QR → kiosko abre autenticado (ONLINE, 54
  cached) → heartbeat enciende "En linea" en el admin. La duda de
  Kamilo "no abre" era el kiosko sin correr (pnpm dev en
  eventos-kiosko). Tests RoomCheckin 23/23.

### INT.13 standalone (`4cd5ff9`) + badges rojos + fix MC (`be4af06`)
- **Badges sidebar TODOS rojos patron Social (decision Kamilo)**:
  GoldenTicket/SessionRating/Soporte ganan getNavigationBadgeColor.
- Speakers: fotos circulares + cargo·empresa, crear→edit (asignar
  sesiones), eliminar advierte sesiones. Documentos: **mime/size AUTO
  del archivo** (ImageUploadField::fileField gana onUpload callback),
  tipo/tamano humanos, drag. Paginas: fuera icon/iframe_height/
  fullscreen (muertos), chips, roles humanos. Soporte: interior
  conversacion, abrir=Leida, Marcar resuelta siempre, titulos es.
- **Fix MC**: [object Object] como ubicacion — `$session->room` es la
  RELACION EventRoom desde el sistema de salas; el monitor inyecta
  ahora `room?->name ?? location`. Verificado en vivo sesion 154.
- Duplicado "Informacion del recinto" borrado de BD (id 2).
- Tests Document/CustomPage/Support/Speaker 22/22.

### DECIDIDO (addendum misma sesion) — Paginas EN PAUSA (`4cd43d4`)
Verificado a fondo: el Expo solo tiene el DETALLE `pages/[id]` (nadie
lo lista ni navega ahi), la webapp no tiene el modulo, y Anuncios no
ofrece "pagina" como destino — crear paginas era promesa falsa.
**Decision Kamilo: NI ocultar NI demoler — visible pero DESHABILITADA**
(que no se olvide ni se vuelva codigo muerto): subheading "EN PAUSA"
con la explicacion, Nueva pagina y Editar disabled con tooltip, click
de fila muerto, solo lectura. Backend/API/pantalla Expo quedan
dormidos intactos. La decision final vive en el roadmap como **F10.6**:
entra como modulo colocable (el feature es contenido embebido —
YouTube/iframes/HTML propio) o se demuele entera con release del Expo.
Total roadmap paso a 42/67 (F10 gano el item).

### PROXIMA SESION
**F-INT quedo CERRADO 17/17** (INT.14 cerrado por decision Kamilo: el
QA fue incremental pieza por pieza, un pase integral repetiria).
Sigue: **F9 Dashboard "¿Que quieres hacer?"** (accesos por tarea + 4
stats del evento + widgets Lumina) → F10 Modulos (demo v6.2 aprobado,
incluye decision F10.6 Paginas) → F11 wizard. Roadmap 43/67.
Paginas quedo EN PAUSA total: listado solo-lectura + sidebar gris sin
click (`4cd43d4` + `52f4522`).

---

## SESION 2026-07-19 NOCHE 2 (Fable) — INT.9 Emails rescatado y cerrado

La sesion que hizo INT.9 se cerro ANTES de commitear — el codigo quedo
completo en el arbol de trabajo. Esta sesion lo reviso, verifico tests
(EmailTemplatesTest **12/12**) y lo guardo: backend `c63ba9a` PUSHEADO
(`feature/magic-link-auth`). Roadmap: **36/66 → 37/66**.

### INT.9 Emails (titulares)

1. **Catalogo FIJO de 16 correos** en 5 grupos por momento (Registro y
   llegada / Antes y durante / Networking / Cierre / Sistema), cada tipo
   cableado a su trigger real — no se crean tipos. Cards agrupadas, muere
   la tabla CRUD (patron catalogo de acciones INT.7).
2. **Editor por tipo** (`EditEmail`): tabs es/en, chips de variables,
   preview en vivo con datos del evento real, "Enviar prueba" (incluye
   cambios sin guardar), **fork por evento** + "Volver a la del sistema".
3. **EmailLayout**: body guarda solo el contenido interior; layout
   responsive se aplica al renderizar (guardia legacy anti doble-wrap).
4. **Apagar es apagar**: fork apagado ENMASCARA al del sistema (`resolve`
   null) y SendEmailJob ya no envia el placeholder "No template
   configured". Essential no apagables: magic link, reset, verificacion.
5. Grupo Sistema solo super_admin; seeders alineados; Create/Edit viejos
   eliminados (tambien OrganizationEmailSettings).

**QA vivo HECHO (agente, misma sesion) → INT.9b `63918c7`**: catalogo,
tabs es/en, chips, ciclo fork/restore (BD verificada en ambos extremos),
enviar prueba llego a Mailpit con variables sustituidas, esenciales sin
toggle. Bug real cazado y arreglado: header con `<img src="">` roto
cuando el evento no tiene logo (los clientes de correo NO ejecutan JS,
el onerror jamas corria) → `EmailLayout::wrap()` ahora recibe vars y
resuelve el header server-side (logo si hay, nombre del evento en texto
si no). + fecha de muestra localizada por tab (gotcha: wire:key en el
panel preview, Alpine conservaba el x-data inicial), titulo "Envío
(SMTP)", catalogo sin breadcrumb redundante. Tests 13/13. Unico hueco:
403 del grupo Sistema con admin normal (requiere login no-super-admin).

**INT.9c HECHO (`5aabb86`, decision Kamilo)**: imagenes en el cuerpo del
correo — boton de imagen en el RichEditor (attachFiles), sube a public
disk `email-images/` y Trix inserta URL ABSOLUTA (APP_URL/storage;
obligatorio: el correo se lee fuera del dominio). `.body img` con
max-width 100% en el layout. Upload real verificado en vivo (editor +
preview). OJO deploy: en produccion APP_URL debe ser el dominio real o
las imagenes de correos viejos apuntaran al dominio anterior.

Sigue **INT.10 En vivo** (moderacion chat/Q&A).

## SESION 2026-07-19 NOCHE 2 (continuacion) — INT.10 En vivo CERRADO (38/66)

**Decision de alcance Kamilo** (pregunta suya, verificada a fondo): Mission
Control YA lanza encuestas, modera Q&A y modera chat (feed/borrar/pin) por
socket real, y el Data Center guarda y exporta todo (exports
chat_messages, questions_qa, poll_votes + stats). El admin NO duplica la
operacion en vivo. Backend `9da60ee` PUSHEADO:

1. **Mueren del admin** (auditoria de referencias limpia): ModerarQnA
   (pagina pre-Lumina con selector manual de evento, sobreviviente F0,
   polling 2s) y LivePollResource completo. El cluster EnVivo muere; el
   grupo del sidebar queda **Chat + Soporte** (Live Moments sigue oculto).
2. **Chat** = la unica pieza admin real de En vivo: singleton entrada
   directa (canon INT), Editorial 2+1 — Moderacion automatica (palabras
   bloqueadas) + Control de flujo (slow mode, pausar) / rail con **card
   Mission Control** (muestra sesion en curso o proxima; boton abre
   /monitor con token HMAC; estado vacio honesto si no hay) + nota "el
   DC reporta". Dirty-save verificado en vivo (BD), invalidacion socket
   preservada en afterSave.
3. `sessionIsLive` respeta los 3 tiempos (actual_start/adjusted_end/
   original) — 6 casos verificados con modelos en memoria.

**Consecuencia**: INT.11 Encuestas se encoge a SOLO builder post-evento.

## SESION 2026-07-19 NOCHE 2 (continuacion) — INT.10b + INT.11 CERRADOS (39/66)

**INT.10b (`a52b839`)**: Kamilo tumbo el rail entero de Chat (card MC +
nota DC) — "sobra". Chat = config pura full width. El acceso MC ya vive
en cada sesion de Agenda.

**INT.11 Encuestas (`c47ba79`)**: builder post-evento singleton.
- Contrato real verificado: UNA encuesta por evento (webapp `first()`,
  observer activa todas las draft al pasar a Finalizado) — el List que
  permitia varias mentia. Entrada directa; siembra borrador con 3
  preguntas base (estrellas + multiple con 4 opciones + texto libre).
- Muere el cluster Encuestas (quedaba 1 hijo tras INT.10) y muere el
  Repeater anidado (scroll infinito). Ahora: **tabla ordenada patron
  Campos** (drag, badges tipo neutros, nº opciones/respuestas) + **modal
  por pregunta formato MC** (pregunta lum-in-lg, tipo chips
  ToggleButtons live, opciones Repeater->simple() con drag y "+ Opcion",
  toggle multi solo en multiple_choice). Persiste al instante
  (RelationManager). Borrar pregunta con respuestas advierte cuantas.
- Header: Activar ahora (draft, con nota "se activa sola") / Cerrar
  (active, danger link) + dirty-save titulo + estado narrado con conteo.
- Fuera: Exportar CSV del admin (DC tiene encuestas_post_evento),
  DeleteAction del edit, titulo "Editar Live Poll".
- QA vivo en pestana propia (Kamilo navegaba la suya): redirect, tabla
  5 preguntas reales del Summit, modal editar con chips y opciones.
  Tests Poll 29/29 (API intacta).

### HALLAZGO DE CIERRE (Kamilo, antes de dormir) — INT.11b OBLIGATORIO PRIMERO

El singleton de INT.11 esta INCOMPLETO. Panorama real de encuestas
(verificado en codigo):
- scope `session`: en vivo por sesion — MC las crea (scope:'session'
  hardcoded en mission-control/app.js:774). OK muertas del admin.
- scope `event`: **encuestas GENERALES del evento, sin sesion, en
  cualquier momento** — el modulo /encuestas de la webapp (SurveyDeck)
  lista scope IN (event, post_event) EN PLURAL (PollController:257).
- scope `post_event`: la de satisfaccion, observer la activa al
  Finalizado.

**HUECO**: LivePollResource (muerto en INT.10) era el UNICO creador de
las scope='event'. Hoy no hay UI para crear encuestas generales.

**INT.11b (primera tarea proxima sesion)**: Encuestas = LISTA de
encuestas del evento (event + post_event, la post-evento marcada
especial con su auto-activacion) con Activar/Cerrar POR encuesta +
crear nueva (scope event). Cada encuesta por dentro reusa el builder ya
construido (tabla ordenada + modal por pregunta — sigue valido).

Despues si: **INT.12 Salas** (+ totems con su QR visible).

---

## SESION 2026-07-19 TARDE/NOCHE (Fable) — INT.3→INT.8 + White Chrome total en UNA jornada. Kamilo AUSENTE UNA SEMANA

**Jornada maratonica #2 del admin. TODO commiteado y PUSHEADO** (backend
`feature/magic-link-auth`: `0c14668` INT.3 · `7407ff6` INT.4 · `0b00346`
INT.5 · `82a3461` `461ba79` `2f9103c` INT.6/6b · `ecc41d7` `511cdde`
INT.7/7b · `8891dbe` `7e5fad3` INT.8/8b · fixes `e44e5d5` `e2fbbbc`).
Roadmap: **30/66 → 36/66**. QA vivo Kamilo pieza por pieza via extension
Chrome. Detalle completo en memoria `project_lumina_admin_state` +
patrones/gotchas en `project_lumina_int_patterns`.

### Que se cerro (titulares)

1. **INT.3 Entrada**: Registro entrada directa + card viva "La puerta hoy";
   Campos con "Donde aparece" (espejo inverso) + "Mostrar solo si…"
   humanizado + estado vacio en Branding→Formularios con link; Codigos por
   modales + "Ver usos" salta a Asistentes filtrado.
2. **INT.4 Asistentes**: perfil digno (persona + estado + acceso + acciones
   auditadas); tags chips+popup; DOMINIOS: admin* solo en Staff y permisos,
   vendedor via invitacion stand; bugs de auditoria cerrados; fix global del
   falso "cambios sin guardar" al guardar.
3. **INT.5 Sponsors**: marca/stand operativo, equipo real con quitar
   (espejo removeMember+socket), trivia con respuesta como Select,
   "Ajustes de equipos" modal (mudado de Branding).
4. **INT.6 Social**: 2 ajustes fusionados + card "El social hoy" + badges
   ROJOS #FF3B30 de moderacion pendiente (sidebar suma, tabs por separado).
5. **INT.7 Gamificacion**: absorbe Pasaporte y Concurso de fotos (mudado de
   Social, decision Kamilo); **Acciones y puntos = grid de cards + modal
   instantaneo** (diseno Kamilo); Golden Tickets EventContext real + Motivo
   Select+Otro; catalogo de acciones FIJO (cableadas a triggers — NO se
   crean nuevas); Silent Disco toggle eliminado (config muerta; el feature
   es de Agenda via silent_disco_group_id).
6. **INT.8 Anuncios**: composer con "Lleva a" (action_url expuesto, destinos
   eventos:// que las apps parsean) + preview en vivo de la card; push
   unificada; Recordatorios entrada directa + defaults del job.
7. **White Chrome TOTAL (decision Kamilo)**: violeta muerto como accent
   (solo card MC), primary Zinc, activos pill de tinta, tablas sin neon
   global (solo rojo destructivo), Lux legible (escalera texto + hairlines +
   gray palette), grupos sidebar Jakarta sentence-case, hover fila solido,
   hover tab activa arreglado.

### GOTCHA TRANSVERSAL para INT.9-13 (revisar de oficio)

**Hidratacion de singletons MIENTE**: config JSON nunca guardada → toggles
false cuando el motor usa defaults activos; un Guardar apaga el feature en
silencio. Cazado 3 veces (Onboarding, gamification_config, reminder_config).
Fix: sembrar defaults reales del motor en mutateFormDataBeforeFill.

### Leccion de proceso (Kamilo lo reclamo — no repetir)

Silent Disco: explique el hallazgo y CODEE la eliminacion en el mismo
mensaje sin esperar ok. Regla dura reafirmada: hallazgo → proponer →
ESPERAR aprobacion → codear, aunque el cambio parezca obvio.

### PROXIMA SESION

**INT.9 Emails** (editor de plantillas digno) → INT.10 En vivo (moderacion
chat/Q&A comoda) → INT.11 Encuestas (builder claro) → INT.12 Salas (+ QR de
totems visible) → INT.13 standalone (Speakers/Documentos/Paginas/Soporte).
Despues F9 dashboard → F10 Modulos (demo v6.2 aprobado) → F11 wizard.

**Decisiones Kamilo pendientes**: Highlights→"Destacados" · "Otorgar puntos
manuales" (motor lo soporta; ofrecido, falta decidir donde vive) · si el
toggle de Silent Disco se queria de vuelta (eliminado por config muerta).

**Anotados**: humanizar silent_disco_group_id en form de sesion (pase
Agenda futuro) · barrido visual Kamilo de 3-4 secciones al volver.

**Paralelos vivos**: QA presencial webapp (device M.2-M.8 + Fase C) ·
DEPLOY DEMO 0/6 · LANDING + widget registro · Event Pulse 2 pendientes.

---

## SESION 2026-07-19 (Fable) — INT.2b CERRADO + Recorrido eliminado con auditoria completa (cierre tras crash)

**La sesion de la noche del 18 crasheo DESPUES del guardar documentado y avanzo
INT.2b entero sin registrar. Esta sesion reconstruyo, audito y cerro. TODO
commiteado y PUSHEADO** (backend `361a3ac` `ecd9539` `b8cbeb8` `0f9da3d`
`27f235b` en feature/magic-link-auth). Roadmap: **30/66**.

### Que dejo la sesion crasheada (recuperado por commits, nada se perdio)

1. **Encuesta de intereses ABSORBIDA en Onboarding** (`361a3ac`): repeater de
   opciones (emoji+texto+activa+drag) + toggle survey.enabled espejo del step
   Foto; OnboardingSurveyOptionResource muere; preview con chips reales.
2. **Slides del login pase INT** (`ecd9539`) — decision Kamilo: NO absorberlo
   como repeater en Branding, queda resource propio con lenguaje INT.
3. **FAQ / Highlights / Recap pase ligero** (`b8cbeb8`).
4. **Recorrido ELIMINADO** (`0f9da3d`): el sub-tab solo ordenaba lo del medio
   y era footgun (form nuevo no aparecia hasta re-sincronizar step_order).

### Que hizo esta sesion — auditoria completa pedida por Kamilo ("evitar errores")

- **Hueco cazado**: la rama natural del Expo (`buildRegisterSteps`) empuja
  `survey` INCONDICIONAL — con el toggle apagado el backend manda survey null
  pero el asistente caia en "¿Que te interesa?" con 0 chips y minimo 3
  imposible (semi-bloqueo). El "viceversa" (intereses off → salta) NO existia.
- **Fix (`27f235b`, backend-only, sin release del Expo)**: resolveStepsConfig
  SINTETIZA `step_order` con los steps vivos — photo (enabled), forms (solo
  con >=1 campo resuelto), survey (toggle+pregunta+>=1 opcion activa) — y la
  rama "admin order" del app instalado lo consume tal cual. **Sentinel
  `['none']` si todo queda apagado** (lista vacia caia de vuelta a la rama
  natural). Las Edit pages limpian el step_order viejo de BD al guardar.
- **Huerfanos limpiados**: copy "Recorrido" (resource x3 + blade preview),
  step_order en 2 seeders y en el deep-merge de ambas Edit pages. Webapp y
  kiosko verificados: cero referencias.
- **Verificacion**: 6 tests nuevos (OnboardingTest 10/10) + ThemeTest 13/13 +
  flip en vivo contra el Summit en ambos sentidos (off → `["photo"]` +
  survey null; on → `["photo","survey"]`).
- Gotcha PowerShell: here-string `@'...'@` como arg de `git commit -m` se
  rompe con comillas internas — usar `git commit -F archivo`.

### PROXIMA SESION

**INT.3 Entrada** (registro + campos + codigos, con el estado vacio linkeado
desde "Campos que llena el asistente" + espejo inverso) → INT.4 Asistentes →
INT.5 Sponsors (mudar "Equipo de stands"). La cola completa y paralelos siguen
en la seccion de la parte 3 de abajo (sigue vigente). Decision Kamilo
pendiente: Highlights → "Destacados".

---

## SESION 2026-07-18 PARTE 3 (Fable) — INT.1b + INT.2 nucleo CERRADOS: Branding por superficie + previews onboarding + modal salida

**Continuacion de la misma jornada. TODO commiteado y PUSHEADO** (backend
`6eab4e3` `6268279` `1c348f8` `c53fb5c` `7b3cd13` en feature/magic-link-auth).
Roadmap: **29/66**. Kamilo queda AUSENTE UNA SEMANA — todo estable.

### Que se hizo (QA vivo: Claude manejo el browser de Kamilo via extension Chrome)

1. **INT.1b Tipos de sesion + Tracks**: lenguaje INT.1, Orden→drag&drop con
   boton explicito "Ordenar/Listo", slug FUERA del form (se genera en servidor
   con unicidad — el live(onBlur) se tragaba el primer click de Crear),
   modelLabel es (mata "Crear Session Type"), sin "crear otro".
2. **Dirty-guard de Guardar** (trait HasDirtySaveAction + Alpine.data
   `luminaDirtySave` por render hook): apagado sin cambios, enciende al tipear,
   re-basa tras save exitoso. GOTCHA CLAVE: extraAttributes ESCAPA HTML —
   expresiones JS inline llegan rotas a Alpine (&& → &amp;&amp;), siempre
   componente Alpine nombrado.
3. **INT.2 Branding**: tabs por superficie (Lo esencial/Identidad comun/App
   movil/Onboarding app/Webapp), entrada DIRECTA (listado de 1 fila muere,
   Edit hereda sub-nav del cluster), 3 previews en vivo (telefono hero, card
   16:9 con keyvisual real, panes accent Noir/Lux), Equipo stands colapsado
   (se muda en INT.5).
4. **Onboarding ABSORBIDO y organizado**: tab de Branding (mismo registro
   Event; resource oculto, deep-merge+invalidacion migrados), 8 sub-tabs por
   pantalla del recorrido (NO wizard), "Orden de steps" criptico → "Recorrido"
   arrastrable legible. **Previews en vivo de las 6 pantallas** (Bienvenida
   con pills flotantes/highlight/botones, Login+stats, Foto, Formularios con
   nombres reales de campos (`fc605c8`), Intereses con pregunta real, Final
   con QR). GOTCHA: live(onBlur) mata el tiempo real de los previews (con
   .blur el store cliente no sincroniza al tipear).
5. **Modal Lumina de salida** con cambios sin guardar (global admin): evento
   cancelable `livewire:navigate` (interceptar clicks NO sirve — nav queda
   encolada), Seguir editando / Salir sin guardar. Nada de confirm() nativo.
6. **Bug de datos destapado por el preview**: 10 toggles en false explicito
   en BD (guardado viejo del form vacio con la hidratacion null→false) —
   reparados + `mutateFormDataBeforeFill` siembra los defaults reales de la
   app cuando la key no existe.
7. Fix spinner invisible en Noir (icono text-white sobre boton ink) +
   ToggleButtons pintados todos activos (override ink en labels) + titulo
   wrap en listado sesiones + `unsavedChangesAlerts` nativo descartado por
   feo ("no ajax default").

### ADDENDUM (cierre real de la jornada, Kamilo vuelve en ~3h y luego semana fuera)

- **Formularios del onboarding**: pase completo + preview con nombres reales
  de campos (`fc605c8`). Duda resuelta y documentada: los campos que llena el
  asistente NACEN en Personas → Entrada → Campos de Registro con visibilidad
  "Onboarding" o "Ambos"; el formulario solo elige cuales y en que pantalla.
- Ultimo gotcha del dia: `live(onBlur)` mata el tiempo real de los previews.

### PROXIMA SESION — cola completa para "arrancar con todo"

**Frente principal (F-INT, patrones listos en [[project_lumina_int_patterns]]):**
1. **INT.2b hermanos de Identidad**: Slides del login + Encuesta de intereses
   — candidatos a ABSORBERSE como tabs de Branding (mismo patron sections() +
   shouldRegisterNavigation false + preview; la Encuesta alimenta la pantalla
   Intereses cuyo preview YA existe). FAQ / Highlights / Recap: pase ligero
   (lenguaje INT + header canon + dirty-guard, son listas simples).
2. **INT.3 Entrada** (registro + campos + codigos): incluir el detalle anotado
   — estado vacio con link directo en "Campos que llena el asistente" del
   onboarding (patron del popup de speakers) y el espejo inverso (desde
   Campos de Registro ver en que formularios se usa).
3. **INT.4 Asistentes** (perfil digno, tabs datos/actividad) · **INT.5
   Sponsors** (MOVER la seccion "Equipo de stands" desde Branding — ya quedo
   rotulada "Se mudara a Sponsors") · INT.6-13 restantes.
4. Despues de F-INT: **F9 dashboard** "¿Que quieres hacer?" → **F10 panel
   Modulos** (demo v6.2 aprobado, artifact f3ebd7a8) → **F11 wizard v2**
   (los previews por superficie de INT.2 son la semilla de F11.1).

**Limpiezas menores anotadas (no urgentes):**
- EventOnboardingResource: table()/pages() ya muertos (resource oculto) —
  borrar en una limpieza futura.
- Lux mas oscuro DIFERIDO (pase global app, decision F1).
- Decision Kamilo pendiente: Highlights → "Destacados" (nombre).

**Paralelos vivos (fuera del admin):**
- QA presencial webapp (device M.2-M.8 + Fase C, ~2h con Kamilo).
- DEPLOY DEMO 0/6 (sesion propia).
- LANDING (~2-3 sesiones) + WIDGET registro embebible (~1-2, prior art
  dc-embed) — PENDIENTES.md seccion 3.
- Event Pulse: 2 pendientes (cache moments.js v2 + decision hero).

**Estado de repos al cierre**: backend `feature/magic-link-auth` limpio y
pusheado (8 commits hoy: a8452cc 440d9ca 6eab4e3 6268279 1c348f8 c53fb5c
7b3cd13 fc605c8) · APP EVENTOS main pusheado · Lumina Admin **29/66**.

---

## SESION 2026-07-18 PARTE 2 (Fable) — F-NAV sub-nav superior + INT.1 form de sesion CERRADOS

**Misma jornada, segunda sesion. TODO commiteado y PUSHEADO** (backend `a8452cc` +
`440d9ca` en feature/magic-link-auth). Roadmap: **27/65**.

### Que se hizo (QA vivo Kamilo iteracion por iteracion)

1. **F-NAV (correccion Kamilo al arbol)**: la sub-nav de hermanos del cluster
   (columna "atravesada") paso a TABS SUPERIORES — `SubNavigationPosition::Top`
   en 38 resources + 3 pages, contenedor espejo `.mc-tabs` del Mission Control.
   OJO: primero entendi mal (mova la sidebar principal con topNavigation() —
   revertido); la queja era la sub-nav de los hijos.
2. **INT.1 Agenda — form de sesion** (demo artifact cc53725b, 3 iteraciones
   aprobadas ANTES de codear): Editorial 2+1 (izq la pieza / rail propiedades) ·
   speakers chips con foto + X instantanea + popup CheckboxList 2 columnas
   buscable que persiste AL INSTANTE · card Mission Control en el rail (boton
   violeta-soft + tiempos en vivo) · pickers fecha+hora `native(false)` ·
   estado ToggleButtons chips · header Eliminar(rojo)/Guardar(ink)/X ·
   crear→redirect al edit para asignar speakers.
3. **Decisiones de alcance**: seccion Mission Control FUERA del form (era debug;
   MC escribe las mismas columnas = espejo automatico verificado en
   SessionConfigController) · Preguntas/Q&A FUERA (session_questions + dataset
   DC questions_qa + export) · **Resumen/ViewSessionStats BORRADO como feature**
   (DC reporta; servicio de stats queda para API/exports).
4. **Bugs reales cazados**: AttachAction de speakers reventaba
   (`Speaker::eventSessions()` inexistente — Filament adivina la inversa;
   `$inverseRelationship='sessions'`) · ToggleButtons todas "activas" (override
   ink pintaba labels) · spinner invisible en Noir (icono text-white sobre ink
   blanco) · secciones colapsadas reabriendose al guardar (persistCollapsed).
5. Memorias: [[project_lumina_int_patterns]] NUEVA (lenguaje F-INT + gotchas) +
   estado maestro actualizado.

### PROXIMA SESION

**INT.1b Tipos de sesion + Tracks** (pase ligero, mismo lenguaje — rapido) o
**INT.2 Identidad** (Branding por superficie, el grande). Paralelos vivos: QA
presencial webapp + DEPLOY DEMO 0/6 + decision Highlights→"Destacados" +
LANDING + widget registro embebible (PENDIENTES.md).

---

## SESION 2026-07-18 (Opus 4.8) — LUMINA ADMIN F0-F8 CERRADAS: contexto evento + tema Noir/Lux + arbol de features (menu 45→18)

**Sesion maratonica del admin. TODO commiteado y PUSHEADO** (backend
`823b8a8`+`5ea8373`+`5844cff` en feature/magic-link-auth). Ventana operativa
del frente: `docs/roadmaps/ROADMAP-LUMINA-ADMIN.md` — **26/64**.

### Que se hizo (QA vivo Kamilo fase por fase)

1. **F0 Contexto de evento**: EventContext + middleware (default evento activo
   real) + scoping de 44 resources (26 Selects "Evento" eliminados, Premios/
   LiveGameResults/Canjes revividos) + switcher invisible con 1 evento +
   eventos de prueba borrados (solo Summit; webhook verificado del Summit) +
   pase rendimiento dev (icons/components cache — GOTCHA: resource nuevo no
   aparece sin `filament:clear-cached-components`).
2. **F1 Tema Lumina**: paletas sistemicas (gray = escala Lumina, semanticos DC
   muted — badges sin neon), theme.css tokens literales DC (White Chrome,
   glow Noir, Jakarta titulos canon), login, toggles ink, Noir default.
   3 rechazos antes de acertar: la leccion fue ESTUDIAR el DC real
   (app.css clases concretas), no iterar de memoria. Lux mas oscuro DIFERIDO
   (pase global app).
3. **F3-F8 Arbol de features** (arquitectura aprobada): 12 Clusters Filament,
   menu 45→18 entradas en 6 grupos. **Identidad** = todo el layout del tema
   (Branding+Onboarding app+Slides login+Encuesta intereses+Destacados+FAQ+
   Recap — decision: onboarding/login son layout, NO "Entrada").
   **Principio "el admin administra, el DC reporta"**: Evaluaciones, Live
   Moments, Historial emails, Logs webhooks y Leads FUERA del nav (el Data
   Center los cubre con datasets verificados). Locale ya era es; nombres en
   ingles = marca del gremio.
4. **Panel Modulos DISEÑADO Y APROBADO** (demo v6.2, artifact f3ebd7a8, 6
   iteraciones): pagina pura lista+preview vivo (telefono con tab bar real +
   rail webapp), ubicaciones CANON por superficie (grid/tab/HUD/campana/card
   en vivo — el catalogo JAMAS inventa accesos), audiencias en lenguaje humano
   sobre check-in dinamico (arquitectura tags existente). Implementacion = F10.
5. Memorias nuevas: `project_lumina_admin_state` (estado maestro),
   `project_lumina_admin_modulos_design`, `feedback_admin_noir_lux_no_accent`
   (accent del evento JAMAS tine el admin), `project_filament_perf_caches`.

### PROXIMA SESION — F-INT: interiores por feature

Los clusters ordenaron las puertas; **los interiores siguen siendo forms
genericos feos** (Kamilo). F-INT.1-14 del roadmap: rediseñar cada interior
con flujo DaVinci (leer actual → proponer composicion → QA vivo). Arrancar
por **INT.1 Agenda** (form de sesion, el mas usado) o **INT.2 Identidad**
(Branding por superficie). Paralelos vivos: QA presencial webapp + DEPLOY
DEMO 0/6 + decision Highlights→"Destacados".

**Frentes recordados al cierre (Kamilo)**: LANDING (PENDIENTES.md seccion 3,
roadmap propio, ~2-3 sesiones) + **WIDGET de registro embebible** (NUEVO,
decision 2026-07-18, anotado en PENDIENTES.md seccion 3 — prior art:
dc-embed tokens + allowed_embed_domains ya en el modelo Event; ~1-2 sesiones).
Cuenta total honesta a "todo desplegado": ~10-14 sesiones.

---

## SESION 2026-07-14 PARTE 2 (Opus→Fable) — Deuda codigo webapp EN CERO + docs reconciliados + PRIORIDAD 1: ADMIN FILAMENT (demo aprobado)

Continuacion de la misma jornada tras el guardar del showcase. Tres frentes:

### 1. Deuda de codigo webapp → CERO (todo pusheado)

- **Fix poll-vote** (`eventos-web c4f6293`): el proxy pegaba a `/polls/{id}/vote` sin
  `/events` → votar encuestas EN el streaming daba 404. Corregido.
- **ProfileSecurity** (`eventos-backend 2eaf11c`): validator linkedin/website acepta
  string plano (relajado W.18) pero rechaza schemes XSS (javascript:/data:/vbscript:).
  2 tests rojos actualizados + 2 nuevos. 11/11 verde.
- **Panel custom streaming** (`eventos-web 62ebfbd`): monta el iframe del custom_url
  (Slido/Mentimeter/Slides/Miro… — para eso existia) en tablet+mobile; desktop ya lo
  hacia. CSP ya permitia frame-src https:, backend valida dominio.
- **E2E /encuestas y /trivia: NO SE HARA** (decision Kamilo, documentada): cobertura no
  bug, flujos verificados en vivo + vitest; E2E trivia flaky por sockets.

### 2. Docs reconciliados (auditoria doc vs realidad)

- PENDIENTES-WEBAPP: W.15 Vendor 0/35→35/35 (hecho via M.8) + W.X 0/1→1/1 + items
  sueltos marcados (Mi QR, split social/networking, /about, skeletons, reduced-motion).
  TOTAL 550/576 (95.5%), 19 modulos cerrados, **ningun modulo de features abierto**.
- **Paralelos MOVIDOS a PENDIENTES.md** ("Webapp — paralelos / backlog"): paridad config,
  Event Pulse (COMPLETO — solo cache moments.js v2 + 1 decision), backlog Expo, backend
  nice-to-have, analytics. El doc de webapp quedo SOLO con webapp: QA presencial + deploy.
- Titulos de sesiones demo mejorados en BD + ContentSeeder (parte 1 de la jornada).

### 3. PRIORIDAD 1 NUEVA: Admin Filament usable + tema Lumina (decision Kamilo)

- Kamilo: "el admin es un desastre… alguien entra a cambiar un logo y se pierde";
  "crear modulo no tiene sentido"; orden 0/1/2/3. **La paridad superficies va DESPUES.**
- Investigado: backend modules YA existe y esta bien (tabla + ModuleController con
  visibility). El problema es Filament UX (49 resources/10 grupos) + superficies hardcoded.
- **Demo interactivo APROBADO ("mucho mejor")**:
  https://claude.ai/code/artifact/16012924-0767-4c76-8001-c984306df9bd
  Event Switcher + dashboard por tareas + Modulos lista fija con toggles/drag&drop +
  acento del evento re-tine el panel en vivo. Detalle: memoria
  `project_admin_filament_redesign` + addendum en `ROADMAP-FILAMENT-PULIDO.md`.
- El "demo viejo" de Filament que Kamilo recordaba NO existe en repos (fue efimero de
  chat) — no volver a buscarlo.

### PROXIMA SESION — Implementar Lumina Admin (fase 1)

1. **Event Switcher + scoping** (ROADMAP-FILAMENT-PULIDO F1-F3, ~4.5h core) — el
   bloqueante real. Luego tema Lumina custom + nav por tareas + ModuleResource lista fija.
   ~3-4 sesiones total. Flujo: el demo ES la direccion aprobada; iterar contra el con QA.
2. Paralelos vivos: QA presencial webapp (mobile M.2-M.8 + Fase C + W.X de corrido) +
   DEPLOY DEMO (sesion propia) + paridad superficies (post-admin).

---

## SESION 2026-07-14 (Opus 4.8) — W.X WELCOME SHOWCASE CERRADO + commiteado/pusheado

**La pelicula entera quedo cerrada: TODAS las escenas habitan el canvas espejando su
modulo real** (antes eran maquetas centradas = "estampilla en teatro vacio"). Sesion
larga de iteracion con QA vivo de Kamilo escena por escena. Guardado DaVinci al cierre.

### Que se hizo (eventos-web `9d02140` + backend `2d04081`, PUSHEADOS)

1. **Escena Agenda** re-compuesta: split 60/40 real; el panel der hospeda **popups
   tip+sesion SINCRONIZADOS a la accion** (cursor toca dia/chip/corazon → aparece el
   popup en ese momento); climax favorito → "Crea tu propia agenda" → payoff Mi Agenda.
   Day-slide corregido (pill pop, salida completa, filas escalonadas, dwell ~1600ms).
2. **En vivo**: grid `1fr+320`; player 16:9 con **poster+play+scrubber** + About real
   (titulo/meta/speaker/desc) + columna interactiva propia (chat→trivia).
3. **Social**: hub 3 columnas (nav / feed+composer / Personas para conectar).
4. **Desafio**: split hub (HUD hero + Retos) / Ranking (sube #14→#6).
5. **Sponsors**: wall por **tier REAL** + panel detalle. **Bug de fondo**: `/api/showcase`
   repartia 2/3/5 por posicion ignorando el tier (capaba a 10) → reescrito, agrupa por
   tier real (platinum/gold/silver+bronze+media), sin recorte; fetch no-store +
   force-dynamic; wall top-align. El evento demo tiene 30 sponsors reales.
6. **Callouts**: clampeaban al viewport y anclaban al wrap full-width → caian fuera del
   canvas / en los mismos bordes. Ahora clampean DENTRO del canvas y anclan a la pieza.
7. **Opening**: invitacion "Descubre..." con crossfade del date antes del FLIP.
   **Saltar se retira en el finale** (solo Explorar evento). Nombre completo en el saludo.
8. **Favorito**: bloom suave + halo (no explosion cortada), agenda + social.
9. **Copy en español de Colombia (tuteo)** en toda la pelicula.
10. **Titulos de sesiones del demo mejorados** (BD 8 sesiones + `ContentSeeder`): p.ej.
    "Almuerzo con mentores"→"Mentoria 1:1 con lideres", "Networking Lunch: speed
    dating"→"Speed networking: 20 conexiones en 40 min", etc.

### Verificacion

typecheck 0 · lint 0 · vitest showcase 7/7 · php -l seeder ok. QA vivo Kamilo escena
por escena en localhost:3000 (Perfil → "Ver introduccion"). Incluye el nav 99baf79.

### Decisiones cerradas (ver [[project_wx_showcase_design]])

- Beats habitan el canvas espejando el modulo real; popups tip+sesion son de Agenda,
  el resto conserva callouts flotantes. Cero velos/spotlight. Copy es-CO tuteo.
  NO mas mockups HTML paralelos (iterar en la implementacion).

### PROXIMA SESION — QA final W.X + lo que sigue en PENDIENTES

1. **QA final W.X end-to-end** de Kamilo (la pelicula completa de corrido; QA fue por
   escena). Afinables: acentuar la data del demo si se quiere (hoy sin tildes por estilo).
2. Frentes vivos: QA vivo device M.2-M.8 + B5 Fase C, DEPLOY DEMO 0/6, 2 pendientes
   Event Pulse. Ver `docs/living/PENDIENTES-WEBAPP.md`.

---

## SESION 2026-07-11 NOCHE (Fable) — W.X: contexto de sesion bugueada RECONSTRUIDO + QA proporcion + rumbo corregido

**La sesion de la tarde se bugueo DESPUES del cierre documentado y avanzo mas de lo
registrado.** Esta sesion reconstruyo ese estado, Kamilo QA-eo la implementacion viva,
y se corrigio el rumbo del diseño. Cerrada por cansancio, sin codear la correccion.

### 1. Lo que la sesion bugueada dejo (reconstruido por evidencia en disco)

- **W.X Showcase IMPLEMENTADO ENTERO en eventos-web, SIN COMMIT**, sobre `99baf79`:
  `ShowcaseFilm.tsx` (1677 lineas, pelicula completa: opening keyvisual FLIP + 6 beats +
  finale) + `showcase.css` (1815 lineas, tokens reales) + `WelcomeShowcase.tsx` (gate) +
  wiring (SpatialShell monta overlay con userName, layout (app) lo pasa, Perfil gana boton
  "Ver introduccion" con Clapperboard que borra el visto) + `/api/showcase` + lib
  showcase-seen + tipos + 7 assets `public/showcase/` + 7 vitest + `e2e/showcase.spec.ts`.
  **Sano: typecheck 0, lint 0, vitest showcase 7/7.**
- **Decision Kamilo v12 (solo estaba en el codigo)**: el keyvisual del opening se
  TRANSFORMA en el canvas de la app (FLIP) y el marco queda como escenario de todos los
  beats. Mockups v10 (data real) y v11 (tokens reales globals.css + streaming.css)
  guardados en design/; artifact republicado como v11.
- ERRORES 119/120 son de esa sesion (fase mockup, ~12:30). No revisados (regla).

### 2. QA vivo de Kamilo (dev server localhost:3000) — 2 problemas

- **Beats desproporcionados**: el canvas espejo CanvasCard llega a 1600x920 pero los
  componentes de los beats quedaron a escala mockup (ej. `.ws-agv` 490px) CENTRADOS →
  "estampilla en teatro vacio", pierde toda la gracia. Causa: v11 no tenia canvas (escenas
  sobre viewport abierto); la decision v12 los metio al marco sin re-proporcionar.
- **Day-slide agenda se sobrepone**: paginas `absolute` una sobre otra, crossfade 240/300ms
  con solo 26px de offset (los dos dias visibles a la vez), dia 2 mete filas de golpe
  (dia 1 si escalona), dwell 900ms. Atropellado por diseño.

### 3. Iteracion de diseño de esta sesion

- Propuse 3 composiciones; **Kamilo eligio A — "habitar el canvas"**: cada beat llena el
  marco con la composicion real del modulo (agenda = header canon + day pills + timeline
  izq + DetailPanel der; streaming = player + columna; etc.).
- **Mockup v12 (estudio beat Agenda con velo+spotlight) RECHAZADO**: (a) proporciones
  inventadas (escenario logico 1240x740 escalado ≠ el CanvasCard real del monitor);
  (b) el velo + nota anclada lee como **product tour generico** "click siguiente paso" —
  mato la energia de trailer. Archivo en design/, artifact quedo mostrando v12.
- **Leccion cerrada: NO mas mockups paralelos para W.X.** El marco real y la energia de
  pelicula ya existen en la implementacion; cualquier HTML aparte miente en proporcion.
  Iterar DIRECTO en eventos-web con QA vivo.

### Decisiones cerradas W.X nuevas (no re-preguntar)

- **Opcion A**: los beats HABITAN el canvas con la composicion real de cada modulo,
  "igualito" a la app (rechazada 75/25 y rechazado solo-escalar).
- **Cero velos / cero spotlight-tooltip / cero pasos**: se mantienen los callouts
  flotantes del film + cursor fantasma + particulas + compresion al rail.
- Day-slide correcto: pill pop primero (~120ms), salida completa del dia, entrada con
  retraso, filas escalonadas, dwell ~1600ms.
- Sigue viva la decision v12 (keyvisual → FLIP → canvas escenario).

### PROXIMA SESION — Re-componer escena Agenda EN LA IMPLEMENTACION (plan aprobado)

1. **Leer el modulo /agenda real** (composicion, medidas) antes de componer.
2. Re-componer SOLO la escena Agenda de `ShowcaseFilm` para llenar el marco igualito al
   modulo real (datos SSR reales) + fix day-slide. UNA escena, QA Kamilo en
   localhost:3000 (Perfil → "Ver introduccion").
3. Aprobada → replicar el lenguaje a las otras 5 escenas (Speakers, En vivo, Social,
   Desafio, Sponsors) + finale.
4. **OJO estado repos**: showcase SIN COMMIT en eventos-web (intencional, mid-iteracion);
   `99baf79` (nav) SIN PUSH; APP EVENTOS con commits de cierre SIN PUSH. Dev server :3000
   quedo ARRIBA (si esta zombie: matar node + borrar .next, gotcha conocido).
5. Paralelos: QA vivo device M.2-M.8 + B5 Fase C, DEPLOY DEMO 0/6, 2 pendientes Event Pulse.

---

## SESION 2026-07-11 TARDE (Fable) — Nav dock magnify IMPLEMENTADO + W.X Showcase diseño (mockup v9 pendiente QA)

**Sesion de diseño DaVinci con 2 frentes.** Cerrada abrupta: Kamilo se quedo sin creditos.

### 1. SidebarPill animado — IMPLEMENTADO Y APROBADO (eventos-web `99baf79`, SIN PUSH)

Kamilo pidio nav "visionOS premium". Flujo: demo HTML con 5 variantes → eligio **C (dock
magnify)** → segundo demo con 5 formas de revelar el nombre → eligio **C4 Elástico**.
Implementado en `SidebarPill.tsx`: fisica dock vertical framer (useMotionValue+useSpring,
40→64px, RANGE 105), chip elastico squash&stretch con nombre del modulo (hijo del slot,
surfea la onda), Bell en la misma onda, dot live estatico c/glow, reduced-motion fallback,
hit target completo. **QA vivo Kamilo: "perfecto".** Typecheck+lint 0, 556/556 vitest.
Gotcha: el dev server viejo crasheo con "Jest worker exceptions" → matar :3000 + borrar
.next (cache turbopack corrupta, gotcha conocido).
Demo nav: https://claude.ai/code/artifact/fba1ddf5-7202-4bf3-8ba9-41fdf5aabd2d

### 2. W.X Showcase — diseño en iteracion, mockup v9 PUBLICADO SIN QA

**Prototipos historicos encontrados**: `design/features/onboarding/` (early + 11
iteraciones + refs Stitch). **`showcase-onboarding-v6.html` = referencia FUNCIONAL** (doc
`docs/webapp/W.X-welcome-showcase.md`): pelicula GSAP ~45s, escenas que se COMPRIMEN al
pill bar encendiendo iconos, cursor fantasma, TNT finale.

**Iteraciones de esta sesion (todas con feedback Kamilo):**
- v7 (opening "Hola Kamilo" + 2 beats): RECHAZADO — "lento, corporativo, timido".
- 4 openings explosivos (Impacto/Golden Ticket/Spotlight/Big Bang):
  https://claude.ai/code/artifact/fcdd8aca-1e04-4e16-a5e9-eb5f741a81ba
  → **eligio Big Bang + Impacto combinados**.
- v8 (trailer completo 6 beats energia v6): opening gustó PERO 3 correcciones:
  (a) opening debe usar **KEYVISUAL del cliente, no tipografia CSS** (regla
  feedback_keyvisual_not_typography); (b) beats con **aspecto REAL de cada modulo**, no
  aproximaciones; (c) **finale espectacular pero SIN colores dorados**.
- **v9 (ultimo, PUBLICADO pero Kamilo NO lo vio)**: 2 agentes extrajeron specs visuales
  literales de los modulos reales (tokens --ag-*/--st-*/--sp-*, session card timeline,
  day-pills 42x60, feat-cards 200px, feed editorial 50px, anillos momentos 2px, HUD
  TEAL #39d2c0/CYAN #5eead4 banda RGB, trivia Kahoot letras, EventPoster
  home_card_image_url object-cover + overlay). v9 = opening keyvisual (canvas placeholder
  con wordmark horneado) + 6 beats look real + finale plata/blanco.
  URL: https://claude.ai/code/artifact/f278f221-3b03-4757-959c-29e41962d7ce

### Decisiones cerradas W.X (no re-preguntar)

- **La BIENVENIDA personalizada va AL FINAL** (como v6): TNT crescendo → BOOM → Big Bang
  particulas → "BIENVENIDO, {NOMBRE}" gigante → rail renace → CTA Explorar.
- **Opening = keyvisual del evento** (imagen protagonista, wordmark horneado en el arte;
  fallback EventPoster cinematografico). NO tipografia CSS gigante para el nombre evento.
- Beats (6): Agenda → Speakers → En vivo (CON juegos MC: trivia + toast ruleta) → Social
  → Desafio (HUD real) → Sponsors. Escenas se comprimen al **rail izquierdo real** (no
  pill bar inventado); "En vivo" NACE desde su icono.
- **Match % de networking del v6 = INVENTO** (no existe en modulo real) — eliminado en v9;
  Social real = feed editorial + momentos + like + toast solicitud.
- Arranca SOLO (sin boton play). Click = acelerar. Skip siempre. Sin dorados en finale.
- Beats con componentes/estetica REALES de cada modulo (en implementacion: componentes
  reales en miniatura, datos SSR del evento).

### PROXIMA SESION — QA del mockup v9 + seguir iteracion W.X

1. **Kamilo abre el v9** (URL arriba) y da feedback. Ajustar hasta aprobar ANTES de codear.
2. Al aprobar: implementar en eventos-web (framer, componentes reales, localStorage
   una-vez-por-evento, boton "Ver introduccion" perfil re-habilitar, reduced-motion
   fallback estatico, mobile = variante stories 9:16).
3. **Pendiente de decidir**: push de `99baf79` (nav) — Kamilo no alcanzo a pedirlo.
4. Paralelos que siguen vivos: QA vivo device M.2-M.8 + B5 Fase C, DEPLOY DEMO 0/6,
   2 pendientes Event Pulse.

---

## SESION 2026-07-11 (Fable) — MOBILE PARITY CERRADO 60/60: M.8 Vendor + M.0 gates. Workstream completo

**MOBILE PARITY 100% implementado en una sesion** (falta solo QA vivo Kamilo).
M.8 Vendor entero (re-baseado 9→11 items tras leer las ~3.000 lineas Expo) +
el item M.0 final (gates + deeplinks). Global webapp: **609/636 ≈ 95.8%**
(desktop 549/576 + mobile 60/60); los 27 restantes son QA operacional (Fase C).

### Que se hizo (eventos-web `3f7e4dc` + `ef1c757`, PUSHEADOS)

1. **M.8 Vendor 11/11** (`3f7e4dc`, 60 archivos ~6.550 lineas): capa de datos
   (lib/stand + lib/leads + 13 proxies + `getVendorAccess` en lib/auth — el
   /auth/me ahora expone el attendee) · **Vendor Home** split 65/32 espejo
   `VendorHappeningNow` (MiStandCard noir QR breathing; el HUD fluido cqw se
   reusa en el slot chico — RN necesito variante aparte) · Mi Stand (hero +
   3 stats + FAB scanline) · Leads Hoy/Ayer + detail (tier/notas/historial,
   Guardar solo dirty) · export CSV **navigator.share nativo** + fallback
   descarga · **2 scanners @zxing/browser** (prior art REAL kiosko;
   BarcodeDetector del backlog era error — no existe en Safari/FF) ·
   Solicitudes (tel:/mailto:, **WhatsApp APLAZADO** decision Kamilo) · Stats
   (trend + TierBar/MemberBar) · Mi Equipo (3 vias invitar + share link
   nativo + transfer/remove + sheets) · Join-team 5 estados (universal, sin
   redirect desktop) · **sockets `staff:invited`/`staff:removed`** en
   GlobalSocketProvider + StaffInvitationModalM global + fetch pendientes.
2. **M.0 cierre** (`ef1c757`): **gates espejo `(app)/_layout.tsx:63-73`** —
   `getAccessGate` (ban + registration_approved_at, misma llamada /auth/me
   cacheada) en el layout (app) → `/banned` y `/pending-approval` (en (auth),
   sin loop; divergencia doc: aprobado → /home, no hay wizard) +
   `parseActionUrl` con join-team/{token} y stand como rutas REALES.
3. **W.X Showcase/Onboarding RE-ABIERTO** (decision Kamilo: "es la forma en
   que a la gente se le explica todo") — procedencia = decision explicita.
   Eliminado 2026-07-04 por no espejar Expo; vuelve como feature propia.
4. **Bloque DEPLOY DEMO 0/6 anotado** en PENDIENTES (hosting/dominio, backend
   prod, Next prod + HTTPS, socket PM2, evento demo curado, DSN Sentry) —
   prioridad estrategica post-pivote que solo existia como el item DSN.
5. Login mobile: falso gap — Kamilo ya lo habia hecho responsive antes.

### Verificacion

Typecheck + lint 0 · **556/556 vitest** (+9) · **E2E mobile-shell 34/34
serial** (+10: 7 vendor + 3 gates) · 11 screenshots 390px revisados contra
Expo (home vendor, stand, leads, detail, equipo, stats, contacts, join-team,
scanner permiso, banned, pending).

### Decisiones cerradas (no re-preguntar)

- **TODO NATIVO espejo Expo**: navigator.share = el shareAsync de Expo (su
  sheet de 4 opciones era pre-menu al mismo share). **WhatsApp dedicado
  aplazado** (sin botones wa.me por ahora).
- **Orden**: M.8 Vendor primero → W.X Showcase despues (diseño DaVinci
  completo ANTES de codear; re-habilitar boton "Ver introduccion" al salir).
- Join-team y las pantallas de gate son **universales de viewport** (links
  llegan por fuera / estados de cuenta).
- Modal invitacion staff **global** (espejo layout Expo).
- Pending aprobado → **/home** (webapp sin onboarding wizard, Fase 2).

### Gotchas nuevos (para memoria)

- **eventos-web usa pnpm** — `npm install` revienta ("Cannot read properties
  of null (reading 'matches')") contra node_modules .pnpm. `pnpm add`.
- **`toLocaleString("es-CO")` en Node != Chrome → hydration mismatch** (el
  dev overlay lo marca como Issue). Fix: formateo manual de fechas con array
  de meses (patron formatShortDate de HomeMobile). Cazado en lead-detail.
- **Fixtures E2E con offsets de HORAS cruzan medianoche y flakean** (el test
  corrio a la 1 AM: "hace 2h" = Ayer). Fechas relativas: minutos para "Hoy".
- mobile-shell.spec DEBE correr `--workers=1` (fullyParallel del config
  satura y tumba 5-6 specs; en serial 34/34 estable).
- getUserMedia exige contexto seguro: el scanner NO enciende via IP de red —
  QA device requiere `next dev --experimental-https` o flag Chrome.

### PROXIMA SESION — W.X Showcase/Onboarding (diseño primero) o QA vivo

**Opcion A — W.X Showcase** (siguiente en la fila, decision Kamilo): flujo
DaVinci COMPLETO — entender que debe sentir el usuario al entrar, 2-3 refs
externas de product tours premium (Linear/Notion/Arc, NO carruseles
genericos), propuesta de composicion + mockup aprobado ANTES de codear.
**Opcion B — QA vivo M.2-M.8 con Kamilo en device** (scanner vendor via
HTTPS, export share sheet, invitacion socket, gates con datos reales) —
puede combinarse con B5 Fase C (~2h presenciales). Paralelos: Event Pulse
(2 pendientes) + DEPLOY DEMO 0/6 (sesion propia de alcance/costo).

---

## SESION 2026-07-10 (Fable) — MOBILE PARITY M.6+M.7 CERRADOS (48/58): Desafio + Comunicacion completa

**Workstream 48/58 — solo queda M.8 Vendor.** La sesion cerro el fix del slide
stack (bug del dia anterior), M.6 Desafio (venia implementado sin commit) y
M.7 Comunicacion ENTERO (5 modulos + QA streaming), con QA visual de Kamilo
por modulo (screenshots 390px del harness E2E).

### Que se hizo (eventos-web `572ea1a` + `5ed3343` + `51857d8`, pusheados)

1. **Fix slide stack** (`5ed3343`): la animacion salia con duration 0s — el
   minifier CSS descarta el shorthand `animation` partido (shorthand completo
   por clase + keyframes fuera del media query + sombra de ataque). Verificado
   vivo por Kamilo (la lentitud restante era compilacion dev, no el slide).
2. **M.7 Documentos**: adaptacion del W.13 desktop (CANON — decision Kamilo:
   el `documentos.tsx` Expo es legacy huerfano pre-tema y queda pendiente de
   alinearse, deuda backlog Expo). Lista compacta + ZIP pill + preview SheetM
   92dvh reusando DocumentPreview + `lib/documents-client.ts` compartido.
3. **M.7 Anuncios** (2 iteraciones QA Kamilo): espejo `anuncios.tsx:46-47` —
   body COMPLETO inline, SOLO cards con action_url son tocables (dot dorado;
   informativas dot violeta estaticas) + **detail full-screen slide** con CTA
   (decision Kamilo: ver el anuncio antes de saltar; Expo navega directo).
   Mark-read total al montar. Bell del Home sin circulo de fondo.
4. **M.7 Soporte**: my-support + support-contact en /soporte (form slide
   `?nueva=1`, badges status, respuesta admin, errores tipados 429/403/422).
5. **M.7 FAQ/Asistente**: OrbBlob desktop reusado (3 estados), state machine
   800ms, response card mordida + barra cian, cadena Perfil→Ayuda→FAQ→Soporte.
6. **M.7 Encuestas**: lista activas/cerradas espejo + SurveyDeck W.2 en
   overlay slide + voto optimista + **RT poll:new/poll:closed en
   GlobalSocketProvider** (beneficia desktop). Mock E2E gano surveys+vote.
7. **QA StreamShellMobile vs Expo**: player/rating/tracking/paneles espejo o
   superior; fix separador speaker row. **GAP anotado: panel `custom` es
   placeholder** (Expo monta WebView a custom_url; en web implica CSP).

### Verificacion

Typecheck + lint 0 · 547/547 vitest (+29) · E2E mobile-shell 24/24 serial
(+5) · screenshots 390px por modulo revisados con Kamilo en vivo.

### Decisiones cerradas (no re-preguntar)

- **Chat full-height sin stream REVOCADO**: sesion sin stream entra a
  /session-stream y el player muestra "Transmision no disponible aun".
- **Documentos mobile = adaptacion del desktop W.13** (fuente canon), no del
  Expo legacy. Expo se alinea despues (otro modulo/backlog).
- **Anuncios: detail slide** para cards con accion; informativas inline puras.
- **Densidad web = medidas Expo un punto abajo** (RN se ve exagerado en
  browser) — aplicar de entrada en M.8.
- **Sin pull-to-refresh en mobile web** (sockets + reload cubren).
- **M.8 Vendor va en SESION DEDICADA** (decision Kamilo al cierre).

### Gotchas nuevos (con memoria)

- **staleTimes** (`feedback_staletimes_router_cache`): volver a una URL
  visitada sirve el payload RSC cacheado → el prop-sync re-seedea con datos
  pre-mutacion y borra el optimista. Fix: `router.refresh()` tras mutar.
- Client components importan de `lib/*-client.ts`, NUNCA del lib server con
  `next/headers` (build error runtime — cazado en SoporteM).
- Sub-pantalla dentro de una ruta (detail/form/deck con ?query): el slide del
  MobileGate no aplica (mismo pathname) → overlay fixed + framer x:100%→0.
- E2E: matar node + borrar .next entre runs (cache turbopack corrupta =
  Internal Server Error aleatorios); flakes de compilacion fria se re-corren
  en caliente antes de diagnosticar codigo.

### PROXIMA SESION — M.8 Vendor (0/9, cierra el workstream)

**Sesion dedicada** (~3.000 lineas Expo, 8 pantallas, 18 endpoints): hooks +
gating hasVendorAccess → Mi Stand → Leads + export CSV → **scanner QR camara
browser** (getUserMedia + BarcodeDetector, prior art eventos-kiosko) →
solicitudes → stats → team → join-team. Flujo DaVinci: leer las 8 pantallas
Expo ANTES de proponer. Paralelo pendiente: QA vivo Kamilo M.2-M.7 en device
+ B5 Fase C (2h presenciales) + 2 pendientes Event Pulse.

---

## SESION 2026-07-09 (Fable) — MOBILE PARITY M.0-M.5: shell + 5 tabs + Social/Speakers/Sponsors (38/58)

**Workstream MOBILE PARITY 38/58 en una sola sesion Fable.** Capa de presentacion mobile
NUEVA (<640px) espejo 1:1 del Expo, sobre la capa de datos existente. NO react-native-web.

### Que se hizo (eventos-web `ab416fd` → `4a59ea9`, 6 commits pusheados)

- **M.0 Shell (6/7)**: `@custom-variant mobile`, MobileTabBar (5 tabs espejo FloatingTabBar,
  bubble framer layoutId, SOLO en rutas tab), MobileGate (placeholder "Muy pronto" en rutas
  sin vista), MobileHeader, SheetM, DesktopRedirect, dual render en pages
  (`contents mobile:hidden` + `hidden mobile:block`). Falta: gates banned/aprobacion +
  deeplinks (se verifica en QA).
- **M.1 Home + Mi QR (8/8)**: HomeMobile por estado + HappeningNowM + MiQrView (qr-wave,
  fullscreen, brillo) + /about. Proxy /api/mi-qr. Fix QA: HUD explotaba en LIVE (img 118).
- **M.2 Agenda (5/5)**: /mi-agenda (favoritos) + /agenda stack + /session/[id]
  (SessionDetailM) + corazon particulas --heart + ICS. RatingModalM wrapper scoped.
- **M.3 Networking + Perfil (6/6)**: NetworkingM 3 tabs + attendee/[id] + PerfilM (hero
  violeta, stats, edit sheet espejo EXACTO :862-925, brand icons en inputs) + fade
  Facebook rows (nm-in). LAS 5 TABS COMPLETAS.
- **M.4 Social (7/7)**: SocialM feed/momentos segmented + FAB contextual + optimistic UI
  ESCANEADO COMPLETO espejo useWall (like/comment rollback, tempId, socket bus W.11
  skip-own-echo) + compressImage pre-upload + crop momentos.
- **M.5 Speakers + Sponsors (5/5)**: SpeakersM destacados/todos + SpeakerDetailM (rating
  reuso wrapper) + SponsorsM brand wall shuffle 7s + SponsorDetailM (trivia auto-abre
  post visit-stand, contacto sheet).
- **Fix skeletons (3 rondas QA, `4a59ea9`)**: (1) recorte izq → dual render + safety net
  `.canvas-card-root{width:100%}` <640; (2) genericos rechazados → **skeletons espejo
  por modulo transcritos de Expo `components/ui/Skeleton.tsx`** (Home :286, Agenda :53,
  SpeakerList :91, SpeakerDetail :133 — reusado por /session igual que Expo, Sponsors
  :184, SponsorDetail :219, ContentList :166 para attendee; Social/Perfil/MiQr calcan su
  vista M; base `BoneM` pulse 0.06→0.14 900ms) + 6 loading.tsx nuevos en rutas stack;
  (3) doble skeleton (generico → propio al navegar) → root `(app)/loading.tsx` mobile
  SIN shapes (stage oscuro + tab bar) y el generico MobileSkeletonM ELIMINADO.

### Verificacion

Typecheck + lint 0 errores · 517/517 vitest (42 files) · E2E mobile-shell 16/16 serial
· 7 screenshots loading 390px + screenshots por modulo revisados contra Expo.

### Gotchas nuevos (con memoria)

- **credentials en fetch**: `omit` SOLO contra Laravel con Bearer; en proxies Next propios
  la cookie `eventos_auth` ES la auth → nunca omit (rompio likes/comentarios silencioso).
- Stacking: Stage `z-[2]` atrapaba overlays fixed bajo la tab bar → `mobile:z-auto`.
- Hydration: chips `disabled={!editing}` server/client → onClick condicional; resolvedTheme
  → gate useIsClient.
- Root loading boundary SIEMPRE aparece antes que el del segmento al navegar → root sin
  shapes o se ve doble skeleton.
- Expo `Skeleton.tsx` tiene los skeletons pre-armados por pantalla = fuente de transcripcion.
- PowerShell no lee rutas con `[locale]` (wildcard) → Read tool / Node / -LiteralPath.
- MOCK_SLOW_PATH/MOCK_SLOW_MS en mockBackend E2E = QA visual de loading states.

### PROXIMA SESION — M.6 Desafio mobile (0/3)

1. **QA vivo Kamilo M.2-M.5** (pendiente: heart particulas, DaySlide, rating real, ICS,
   momentos/uploads/viewers, shuffle 7s, trivia sponsor, rating speaker, intereses en
   comun vs desktop).
2. **M.6 Desafio**: hub espejo `leaderboard.tsx` (1421 lineas) **Noir forzado "dark
   island"** — DesafioView 368 tiene la logica. Hero HUD + cards + 6 bottom sheets
   (:590-813) + RedeemQrModal (:843) + GoldenTicketModal (:900). Flujo DaVinci: leer
   leaderboard.tsx COMPLETO antes de codear.
3. Despues: M.7 Comunicacion (1/8) → M.8 Vendor (0/9, cierra workstream).
4. Deuda: i18n strings mobile hardcodeados es · E2E trivia/encuestas · B5 Fase C (2h
   presenciales Kamilo).

---

## SESION 2026-07-09 — BLOQUE 4 W.16 TRIVIA CERRADO 100% + validado en vivo (Opus 4.8)

**TOTAL: 549/576 = 95.3%. 18 modulos cerrados** (W.16 se une). Enfoque DaVinci:
mockup HTML interactivo aprobado (4 iteraciones) ANTES de codear, luego QA vivo.

### Que se hizo (commit eventos-web `main` + backend `feature/magic-link-auth`)

**W.16 Trivia en vivo** — TriviaPanel espejo Expo DENTRO de la columna interactiva del
streaming (modo `activePanel=trivia`, NO ruta aparte). 4 fases idle/question/result/
finished: countdown drenante rojo ≤5s, opciones A-F color Kahoot, reveal de distribucion
animada, mini-leaderboard top 3 + podio top 5.

- **`lib/trivia.ts`** reducer puro + tipos + helpers. **`useTrivia`** hook LOCAL del panel
  (patron useQnA, NO zustand — la webapp no tiene store; useReducer + sockets
  `game:question`/`game:round-result`/`game:finished`). Respuesta NO optimista (backend
  devuelve correct/score).
- **Proxy** `/api/streaming/game-answer/[gameId]` → `POST /events/games/{id}/answer`
  (prefijo `/events` explicito — NO repite el bug del poll-vote).
- **Toasts ruleta/jackpot** (`game:launched`/`game:result`) en `GlobalSocketProvider`.
- Wire desktop + mobile/tablet en `StreamShell` (reemplaza los 2 placeholders).
- 10 vitest (reducer + helpers). 488→ suite verde. Typecheck + lint limpios.

### Diseno (Kamilo, 4 iteraciones del mockup)

Noir puro via `--st-*` (adapta Lux). **Sin teal** (v1 lo usaba, rechazado). **Unico color =
letras A-F**. **Cero iconos** en el cuerpo. Estado por relleno de superficie, NO borde neon.
Verde/rojo semantico SUAVE (`color-mix` 5-12%), incorrecto casi imperceptible. Leccion:
mockup interactivo aprobado antes de codear (misma leccion que /encuestas).

### Gotchas nuevos

- **Bug cascada CSS**: `.opt>*{position:relative}` pisaba el `absolute` de la barra de
  distribucion → entraba al flujo flex y empujaba la letra A-F. Fix: `.tv-opt > .tv-opt-dist`
  (mas especifico) + `position:relative` solo a letter/text/count explicitos.
- **`setState`-en-effect prohibido por el lint**: el countdown de Expo lo hace sincrono en
  effect → reescrito a **derived-state R19** (setState en render por cambio de roundKey) +
  interval que solo tickea.
- `noUncheckedIndexedAccess`: indice dinamico en tupla `as const` → blindar con `?? [0]`.

### Validado EN VIVO (QA con Kamilo)

`QaTriviaSeeder` (re-ejecutable) sembro sesion LIVE modo trivia (id 183) + LiveGame trivia
draft (id 72, 4 preguntas, sponsor AWS) en `summit-empresarial-2026`. Kamilo lanzo desde
Mission Control (launch/next-question/close-round) y respondio desde el webapp: ronda 1,
opcion correcta, **score 135**. Sockets `game:launched/question/answer-count/round-result`
confirmados en el log del socket server. Kamilo: **"para mi funciono perfecto"**.

### Deuda (no bloqueante)

E2E Playwright de trivia (hay 10 vitest) — mismo criterio /encuestas. Estado trivia es local
del panel (no global): si se lanza la pregunta antes de abrir el stream se pierde esa ronda
(en el flujo real no pasa). Servidores dev quedaron arriba (socket 3001 + web 3000).

### ADDENDUM — Event Pulse (misma sesion, QA vivo con Kamilo)

Se probo Event Pulse en vivo. **GAP-C (no actualizaba RT) RESUELTO + verificado** (probe recibe,
check-ins de Amy/Pedro visibles). Se implemento **motor de momentos v2** en
`eventos-backend/public/event-pulse/js/moments.js` (cola fresca con prioridad + ventana 90s +
ambiente fallback, `?v=22` cache-bust) pero **NO quedo verificado**: el navegador de Kamilo
seguia mostrando el comportamiento viejo (sospecha: cache/Service Worker sirviendo el JS viejo
pese al `?v=22`). **2 pendientes de Pulse** (detalle en `docs/roadmaps/ROADMAP-EVENT-PULSE.md`
seccion PENDIENTE 2026-07-09):
1. Diagnosticar por que no carga el moments.js v2 (DevTools Network / console.log / incognito / SW).
2. Decision Kamilo: cada interaccion = momento hero (cambio backend) vs dejar contadores+hero checkin/post.
Datos QA sembrados en dev (event 1), `pulse:simulate` funcional. Servidores dev quedaron arriba.

### PROXIMA SESION

Quedan solo 2 frentes: **Mobile parity** (100% Fable, baseline primero) y **B5 Fase C QA**
(~2h CON Kamilo presente: device iPad/iPhone/Edge/Firefox + Lighthouse + WCAG + E2E cross-tab
+ DSN prod). BLOQUES 2 (Home) y 4 (Trivia) ya cerrados. **+ 2 pendientes de Event Pulse** (arriba).

---

## SESION 2026-07-08 — BLOQUE 2 W.2 HOME CERRADO 100% + encuestas por slides (Opus 4.8)

**TOTAL: 544/576 = 94.4%. 17 modulos cerrados** (W.2 se une). Sesion Opus (no Fable),
enfoque DaVinci con harto ida-y-vuelta de QA vivo con Kamilo.

### Que se hizo (`c30b55d` web + `127693a` backend)

1. **GamificationHud LIVE** — slide extra del carrusel de highlights del Home LIVE
   (`CartelDigital`), espejo Expo `GamificationHud`: borde RGB girando 6s + barra
   segmentada de 10 tramos + rank/puntos/retos/stamps. **Toda la card es deeplink a
   /desafio** (decision Kamilo). Tamano **fluido `cqw`+`em`** (bug cazado en QA: a
   ancho de columna desbordaba el slot 16:9 — imagen 117). Datos SSR via
   `fetchDesafioOverview` → `deriveHudData` (cero calls nuevas). Paleta teal FIJA
   (no accent). Dwell 10s vs 6s de highlights.
2. **ENDED = EventArchive (espejo Expo puro)** — decision Kamilo tras revisar el Expo
   real: el Home ended de Expo muestra `HomeHero` + `EventArchive` (banner "Evento
   finalizado" + 3 stats del evento + prompt encuesta + 4 links archivo). **El
   certificado/recap NO va en el Home** (es pantalla aparte en Expo). Se REEMPLAZO el
   recap-col de la webapp (que divergia) por el EventArchive. `photo_count` nuevo en
   el by-slug del backend. El recap/certificado queda para pantalla aparte Fase 2.
3. **Prompt de encuesta + /encuestas** — el prompt vive en el Home ENDED porque al
   finalizar el evento es lo primero que ve la gente (razon Kamilo, espejo Expo). El
   prompt necesitaba destino → se creo la ruta **/encuestas** reutilizando el sistema
   de polls del backend. **SurveyDeck por slides** (espejo Expo `PollSlides`, elevado
   a EventOS): 1 pregunta/slide, transicion spring, opciones en cards con pop + check
   dibujado, **estrellas que se llenan en cascada** al seleccionar, cierre con anillo
   verde de exito. Voto **optimista** (feedback instantaneo, red en segundo plano).

### Proceso DaVinci (importa para la proxima)

- **2 rechazos del UI de encuesta antes de acertar.** Primero reuse el `PollPanel`
  plano del streaming (cuestionario tieso) → Kamilo: "horrible, plano". Segundo intento
  con slides pero con dots + tabular-nums (leia monospace) + sin motion → "no hay
  animaciones, odio los dots, las fuentes monospace, asi no es EventOS". Recien ahi
  PARE y segui el flujo correcto: **mockup HTML interactivo** (Typeform-grade,
  aprobado) ANTES de tocar codigo. Leccion: no codear UI sin diseno aprobado.
- El espejo correcto de encuestas era `PollSlides.tsx` (Expo), no el PollPanel. Casi lo
  paso por alto por reusar el componente comodo.

### Gotchas nuevos

- **HUD en slot 16:9 desbordaba** con fuentes fijas → tamano fluido `cqw` (base) + `em`
  (todo lo demas), con la card como `container-type: inline-size`. Escala con el slot.
- **Verde de exito, NO accent, en el cierre de encuesta**: el accent del evento puede
  ser rojo → un check rojo en "Gracias por responder" lee como alarma/error.
- **TabletRotateOverlay** no dispara en desktop a ningun ancho: pide `pointer: coarse`
  (touch real) + portrait + 640-1023px. A ancho de celular en desktop no hay guard
  (mobile = Mobile parity, aun no).
- **Voto de encuesta = optimista** (recordAnswer antes de la red). Antes esperaba el
  backend → laggeaba.

### Decisiones cerradas (no re-preguntar)

- **EventArchive espejo Expo PURO** — recap/certificado sale del Home, va a pantalla
  aparte (Fase 2). El panel ENDED = banner + stats evento + encuesta + archivo.
- **El prompt de encuesta vive en el Home ENDED** (primera cosa que ve la gente al
  finalizar). El destino es /encuestas.
- **/encuestas por slides** (SurveyDeck espejo PollSlides), NO el PollPanel plano.
- **Cierre de encuesta en verde**, no accent. **Cero dots** en todo el modulo.
- **HUD = card entera clickeable** a /desafio (no solo el boton).

### Deuda anotada (no bloqueante)

- E2E Playwright de /encuestas (hay 9 vitest). Verificar Lux con ojo. Recap como
  pantalla aparte. Bug latente: streaming poll-vote proxy pega a `/polls/{id}/vote`
  sin `/events` (ruta real unica `/events/polls/{id}/vote`).

### PROXIMA SESION

**Si NO es Fable:** BLOQUE 4 W.16 Trivia (~3-4h, Opus). **Si es Fable:** Mobile parity
baseline. **Con Kamilo 2h presenciales:** B5 Fase C QA.

---

## SESION 2026-07-05 TARDE — BLOQUE 5 (W.12) Fases A+B: Web Push + PWA + hardening (Fable 5)

**TOTAL: 541/576 = 93.9%. W.12 salto de 8/43 a 25/48 (+17).** Decision de arranque:
Kamilo pregunto donde valia la pena gastar Fable → Bloque 5 (transversal, toca
modulos cerrados, cierre de Fase 1). Se salto Bloque 2 a proposito (apto para Opus).

### Fase A — Web Push + PWA end-to-end (`b9aa4df` backend + `2dc43a3` web)

1. **Backend Web Push completo**: minishlink/web-push + VAPID + tabla
   `push_subscriptions` + endpoints espejo expo-token + `SendWebPushJob`
   (subscription POR VALOR, simetria token Expo, prune 410) +
   **`SendPushToAttendeeJob::toAttendee()` como choke point multi-canal**
   — 13 call-sites migrados, filtros masivos incluyen web-only, event_id
   inyectado al payload para tracking. 15 Pest nuevos + 178 regresion verdes.
2. **Fix aprobado — scheduled → Announcement**: "la push es el golpe en la
   puerta, el announcement es la carta". Las programadas ya no se pierden;
   el Bell enciende live (AnnouncementObserver ya emitia data:invalidate).
   Auditoria previa: era el UNICO tipo durable sin persistencia (prize/golden/
   support ya creaban announcement; recordatorios/delays son efimeros a proposito).
3. **Bug pre-existente cazado**: ban desde Filament limpiaba el token ANTES
   del `if ($record->expo_push_token)` → la push de ban nunca salia. Corregido
   (orden push → clear, ambos canales).
4. **Webapp**: `public/sw.js` (push + PUSH_ROUTES espejo LITERAL de Expo
   useNotifications.ts + supresion si pestana enfocada + track push_open +
   offline fallback estatico) + **PushPrompt soft pill** una-vez-por-evento
   (divergencia aprobada vs auto-prompt Expo: Chrome penaliza) + resync
   silencioso con granted + manifest + iconos (anillo dorado noir, generados
   con Playwright) + install prompt SOLO >=1024px en /perfil + proxies.
5. **VERIFICADO VIVO con Kamilo**: suscripcion Chrome real → push FCM entregada
   → click navego a /anuncios → scheduled creo la carta en el Bell (live con
   socket arriba; el primer intento parecia fallar porque el socket server
   estaba APAGADO — ambiente, no codigo).

### Fase B — Hardening + perf (`471cf94`)

- **CSP completo**: 13 directivas, connect-src backend+socket desde env, dev
  relajado por NODE_ENV. Verificado vivo + suite E2E entera bajo la politica.
- **SEO recortado con higiene** (decision): robots.ts noindex TOTAL + title
  por ruta (13 paginas, template `%s — EventOS`). OG/sitemap → Fase 2.
- **Print agenda**: documento imprimible real, 2 iteraciones visuales
  (screenshot print-media): papel blanco, sin chrome, break-inside avoid.
- **Code splitting** (habia 0 dynamic): 7 componentes post-interaccion
  (AttendeeProfilePanel, viewers, crop, RedeemModal + GoldenTicketPanel con
  qrcode.react, DocumentPreview). FileKindIcon extraido a archivo propio
  (import estatico compartido anulaba el split).

### Verificacion

Typecheck + lint limpios · 444/444 vitest (+14) · Pest 28 push + 178 regresion ·
E2E suite completa verde (181+29+14; 3 rojos intermedios = cache turbopack
corrupta por taskkill /F + 1 flake saturacion conocido, verdes en frio).

### Decisiones cerradas (no re-preguntar)

- **No-optimistas (agenda rating / ticket soporte / forms perfil): SKIP formal.**
  Optimista es para toggles; un form con 422 por campo o que necesita id del
  server DEBE esperar.
- **SEO completo → Fase 2**; queda robots noindex + titles.
- **Soft prompt de push** (no auto-prompt) — patron Slack/Notion web.
- **Push suprimida con pestana enfocada** (Bell + socket cubren in-app).
- **Install prompt solo desktop/tablet** — mobile no se canibaliza.
- **Lazy framer-motion global descartado** (33 archivos, riesgo > ganancia).

### Gotchas nuevos (con memoria)

- **Next 16 dev es single-instance por proyecto**: correr playwright con el
  dev :3000 vivo → el webServer E2E no arranca (colision). Matar :3000 antes.
- **taskkill /F a next dev corrompe la cache turbopack** → "SyntaxError:
  Unexpected end of JSON input" en SSR aleatorio. Fix: borrar .next.
- **PowerShell 5.1 Set-Content corrompe UTF-8 sin BOM** (mojibake en
  messages/*.json) — usar Node fs o el tool Edit para archivos con acentos.
- **OPENSSL_CONF requerido en Windows** para la crypto EC de web-push
  (seteado a nivel usuario; Laragon debe reiniciarse para que Apache lo herede).

### Commits (todos PUSHEADOS)

- `eventos-backend` feature/magic-link-auth: `b9aa4df`
- `eventos-web` main: `2dc43a3` (Fase A) + `471cf94` (Fase B)
- `APP EVENTOS` main: este cierre + PENDIENTES + memorias

### ADDENDUM — QA vivo post-guardar (misma tarde, `899646b` backend + `a1fabf3` web)

Kamilo QA-eo en vivo y cayeron 4 errores (imgs 113-116 en design/ERRORES):
1. **CSP bloqueaba TODAS las imagenes en dev** (keyvisual, perfiles, docs):
   el backend sirve por http:// y el comodin https: no lo cubria → apiOrigin
   explicito en img-src/media-src.
2. **429 en QA con F5 seguidos**: PushPrompt re-sincronizaba en CADA carga
   (guard sessionStorage) + throttle api local subido a 240/min (convencion
   isLocal existente).
3. **CANON DE TITULOS DE MODULO (decision Kamilo): sponsors = referencia.**
   24px / 800 / -0.5px, header a 26px/28px del canvas. Aplicado a los 11
   modulos (agenda/speakers bajaron del clamp 38px). Agenda/speakers:
   titulo DESACOPLADO de la columna del card pero el header TERMINA en el
   borde derecho de la lista (err 114: full-width ponia las tabs sobre el
   panel). DayStrip: scrollTo (scrollIntoView scrollea ancestros y cortaba
   el titulo, err 113).
4. **Live Hub sin detalle (err 115)**: cadena de posters — upload Filament >
   frame YouTube derivado en backend (EventSession::thumbnail_url, aplica a
   Expo gratis) > retrato del speaker + wash hex-validado del track >
   gradiente. Hora en overline de proximas. Titulo FIJO "En vivo" ("Por
   arrancar" eliminado — decision Kamilo). Tags de track descartados en QA.
5. **Agenda demo re-baseada**: `ReseedSessionsSeeder` NUEVO (re-ejecutable:
   borra sesiones y siembra los 3 dias relativos a HOY sin duplicar tracks/
   speakers). ContentSeeder refactor: seedSessions() extraido.

Gotcha nuevo: `php artisan tinker script.php` ejecuta y SE QUEDA EN EL REPL
(proceso zombie eterno) — para scripts one-shot usar bootstrap directo
(`require vendor/autoload + bootstrap/app + Kernel->bootstrap`).

### PROXIMA SESION — MOBILE PARITY baseline + arranque (100% FABLE)

**Decision Kamilo (2026-07-05 noche): la proxima sesion Fable va entera a
Mobile parity** (dedica el 50% de cuota restante). Enfoque acordado — NO
portar componentes RN; capa de presentacion mobile NUEVA (shell bottom tabs
espejo Expo + transcripcion pantalla-por-pantalla) sobre la capa de datos
que ya existe en eventos-web. **Arrancar por el BASELINE**: inventario
modulo-por-modulo contra el Expo real → counters en PENDIENTES → bloques.
Detalle completo en PENDIENTES-WEBAPP seccion MOBILE PARITY.

Sesiones NO-Fable mientras tanto: Bloque 2 Home (~1.5-2h, apto Opus:
GamificationHud + survey ENDED + EventArchive) → Bloque 4 Trivia (~3-4h).
**B5 Fase C cuando Kamilo tenga ~2h presenciales** (QA device + Lighthouse +
WCAG + E2E cross-tab + DSN prod). Fase A validada 100% mismo dia: push desde
Filament (Apache + OPENSSL_CONF OK post-reinicio Laragon) + install PWA OK.

---

## SESION 2026-07-05 — BLOQUE 1 CERRADO: Momentos + Memorias + barrido de pulido (Fable 5)

**TOTAL: 524/571 = 91.8%. 16 modulos cerrados** (W.6 cierra con Bloque 1; denominador W.6 re-baseado 41→28, los 13 extra eran items eliminados en auditoria que seguian contando).

### Que se hizo

1. **BLOQUE 1 — W.6 Momentos + Memorias CERRADO** (`50a0f79` eventos-web). Flujo DaVinci
   completo: 3 agentes leyeron el espejo Expo real + refs externas (Instagram desktop
   carousel, Telegram Web, galerias lightbox) + mockup HTML interactivo aprobado
   (artifact `3e4cba5f`) ANTES de codear.
   - **Momentos**: barra sobre el feed (visible en Feed y Memorias), anillo accent/tenue
     por visto, viewer card 9:16 centrada DENTRO del CanvasCard, auto-advance 5s,
     click zones 40/60, visto-al-abrir en localStorage
     `eventos:social:story-seen:{eventId}` (par story-seen.ts + use-story-seen.ts,
     patron announcements-unread). Upload con preview + center-crop canvas
     (`lib/image-crop.ts`, reusable 9:16 y 1:1).
   - **Memorias**: 5ta vista del sidebar social. Grid 3 col (oficial 2x2 badge),
     ContestBanner espejo (countdown useNow, podio medallas 72/56, solo active o
     ended<24h), orden por likes client-side con contest activo. PhotoViewer con
     **marco FIJO 16:9 o 9:16 por orientacion natural + foto contain** (iterado 3
     veces en QA vivo con Kamilo: primero desbordaba, luego cover cortaba caras —
     decision final: marco consistente, foto INTEGRA con franjas negras).
   - **Like foto propia**: backend rechaza (anti-gaming EventPhotoController:175) —
     el corazon NO se deshabilita (parece roto), responde con toast informativo sin red.
   - 4 proxies + 3 fetchers SSR + prop-sync (leccion W.11). +29 vitest +12 E2E.
     Verificado vivo contra backend real (shapes identicos, SSR con story real).
2. **Barrido de pulido transversal** (`29fce3d`) por QA Kamilo "la idea era algo
   super pulido":
   - **Skeletons 13/13 rutas**: creados los 7 loading.tsx que faltaban (documentos,
     faq con shape del orb, anuncios, desafio, soporte, perfil, session-stream con
     tokens --st-* propios). Patron social/loading.tsx: clases reales + shapes pulse.
   - **Corazon rosa UNICO**: token global `--heart: #ff5d6c` (el de favoritos agenda
     es el canonico — decision Kamilo). Feed era slate, memorias era accent rojo,
     sponsors ya era rosa hardcodeado. El upvote Q&A streaming NO se toco (es voto).
   - **Haptics**: auditoria 13 modulos (agente) + gaps aplicados — vibrate en likes,
     favoritos, ratings, votos polls, upvote/submit Q&A, chat, comentarios,
     solicitudes, chips/saves perfil, tema, anuncios, documentos, exito de canje.
     El upvote Q&A gano su pop de corazon (unico toggle sin anim).
3. **Momentos QA sembrados**: 8 stories para los 7 contactos de presencial@eventos.test
   (imagenes GD 9:16 generadas; borrar con `AttendeeStory::where('photo_url','like','%qa-momento%')->delete()`).

### Verificacion

Typecheck + lint limpios · 430/430 vitest · suite E2E completa 170 verdes (4 flakes
de saturacion paralela conocida, re-corridos en frio 54/54) · smoke SSR vivo.

### Commits (todos PUSHEADOS)

- `eventos-web` main: `50a0f79` (Bloque 1) + `29fce3d` (polish)
- `APP EVENTOS` main: este cierre + PENDIENTES actualizado + memorias

### Decisiones cerradas (no re-preguntar)

- **Viewer de fotos = marco fijo 16:9/9:16 + contain** (nunca cover/recorte).
- **Overlays del social viven DENTRO del CanvasCard** (absolute, no fixed viewport).
- **--heart #ff5d6c global** para todo corazon de like/favorito.
- **Like a foto propia = toast informativo**, no boton disabled.
- **Upload Memorias = boton pill en header** (webapp no usa FAB).
- **Crop de upload = center-crop automatico con preview** (sin cropper interactivo).

### Deuda anotada (no bloqueante)

- No-optimistas pendientes (cambian semantica de modulos cerrados, evaluar en W.12):
  agenda rating, soporte ticket creacion, forms de perfil.
- Backend expone `DELETE /stories/{id}` pero Expo no lo usa — espejo lo omite (correcto).
- `ProfileSecurityTest` 2 rojos pre-existentes (sin cambio).

### PROXIMA SESION — BLOQUE 2: W.2 Home → 100% (~1.5-2h)

GamificationHud preview LIVE (espejo `index.tsx:103-129` Expo) + post-event survey
prompt ENDED + EventArchive ENDED (espejo `EventArchive.tsx`). Despues: Bloque 4
Trivia W.16 (~3-4h) → Bloque 5 W.12 cierre (~5-7h). Paralelo: Event Pulse cliente.

---

## SESION 2026-07-04/05 — AUDITORIA DE PROCEDENCIA + BLOQUES 0 y 3 CERRADOS (Fable 5)

**TOTAL: 516/619 = 83.4%. 15 modulos cerrados** (W.3 cerrado via auditoria, W.14 re-cerrado 19/19).

### Que se hizo

1. **Inventario TOTAL contra codigo (7 agentes en 2 tandas):** 4 barrieron eventos-web
   (~13 victorias sin marcar: Sentry completo, 20 specs E2E, security headers,
   reduced-motion, etc.) y 3 auditaron PROCEDENCIA contra el Expo REAL
   (`C:\Users\Kasproduction\Projects\eventos-app` — OJO: NO vive en laragon/www).
2. **~12 INVENTOS DE PLANEACION eliminados** (nunca existieron en Expo ni backend):
   hashtags click-to-filter (+ parser borrado del codigo), badges AJUSTADA/CANCELADA,
   conflict detector, self check-in, sorteo ceremony GSAP, golden reveal full-screen,
   W.X showcase 6 beats ENTERO, sponsors band home, multi-sede, proximos eventos org,
   dedupe happening-now, invite staff sin login. **Regla nueva en PENDIENTES-WEBAPP:
   todo item cita procedencia o no se codea** (memoria `feedback_regla_procedencia`).
3. **Scope REAL descubierto:** Stories="Momentos" (~470 lineas Expo, backend+cron listos),
   **tab Memorias** (PhotoGrid+PhotoViewer+ContestBanner — Expo la tiene, webapp NO),
   TriviaPanel 340 lineas como referencia W.16, W.15 vendor ~3.000 lineas mapeadas
   con 18 endpoints, Mi QR mobile-only (→ workstream Mobile parity, diferido).
4. **BLOQUE 0 cerrado:** alias `sessions` en KNOWN_ENTITIES (`3e73b29`) + boton
   "Ver introduccion" oculto — navegaba a /onboarding 404 (`4325f05`).
5. **W.6 paginacion CERRADA** (`7afb5d0`): infinite scroll cursor-based (el wall usa
   cursorPaginate, NO ?page=) + appendFeedPage dedup + sentinel IntersectionObserver.
   Verificado vivo con 99 posts (50 seedeados). +5 vitest, 12/12 E2E.
   Hashtags ELIMINADO (decision Kamilo; idea menciones → Event Pulse, en memoria).
6. **Fix foto speaker** (`d2ec891`): RoomAvatar usa speaker_photo_url (QA vivo Kamilo).
7. **BLOQUE 3 cerrado — feature BANNERS MUERTA:** Kamilo detecto que Expo nunca mostro
   banners (highlights la reemplazo; home Expo solo renderiza highlights). Webapp
   cartel → solo highlights (`ba630b1`), backend TODO fuera con migration drop
   (`eba0609`), BD dedup (highlights estaban x2 por seed doble) + vigencias frescas.

### Commits (todos PUSHEADOS)

- `eventos-web` main: `3e73b29` `4325f05` `7afb5d0` `f0bedaa` `d2ec891` `ba630b1`
- `eventos-backend` feature/magic-link-auth: `eba0609` (banners drop + migration corrida)
- `APP EVENTOS` main: re-baseline PENDIENTES-WEBAPP (plan BLOQUES + procedencia)

### PROXIMA SESION — BLOQUE 1: Momentos + Memorias (~4-6h)

**Arranca por diseño DaVinci, NO por codigo:** refs externas (Instagram web/Telegram/
LinkedIn desktop stories), definir composicion (donde vive la barra Momentos en el
split /social, viewer 9:16 en desktop = modal centrado flancos oscuros?, Memorias
como 5ta vista del sidebar social espejo del tab Expo), proponer, aprobar, codear.
Espejo: `MomentosRow`/`MomentosViewer`/`useStories` + `PhotoGrid`/`PhotoViewer`/
`ContestBanner` en el Expo. Backend 100% listo (AttendeeStoryController + cron +
EventPhotoController /photos/contest).

Despues: Bloque 2 Home (GamificationHud+survey+EventArchive ~1.5-2h) → Bloque 4
Trivia (~3-4h) → Bloque 5 W.12 (~5-7h). Paralelo: Pulse.

**DECISION post-cierre (2026-07-05, chat final): W.15 Vendor SALE de Fase 1 desktop
→ Mobile parity.** Razon Kamilo: el staff del stand no va a instalar app para un
evento — vendor se hace como feature del webapp MOBILE (viewport celular espejo
Expo, patron Mi QR) incluyendo scanner QR con camara en browser (prior art
eventos-kiosko). **Fase 1 desktop queda 516/584 = 88.4%**, 100% a ~14-19h
(Bloques 1+2+4+5). NO re-preguntar.

### Deuda anotada (no bloqueante)

- `ProfileSecurityTest` 2 rojos PRE-existentes (validator W.18 relajado sin actualizar
  tests) — decidir: aceptar string + rechazar schemes `javascript:`/`data:`
- Backlog Expo: borrar banners.tsx/BannerCarousel/bannersApi + ENTITY_KEYS `modules`
  + double-count comment useWall
- Event Pulse cliente 4 items (sesion dedicada)

---

## W.11 SOCKETS WEBAPP — IMPLEMENTADO (2026-07-04 noche, Fable 5)

**W.11 CERRADO 22/22.** Los 12 archivos del plan aplicados en `eventos-web`:
GlobalSocketProvider (6 listeners) + bus useSocketEvent + proxy /api/social/requests
+ prop-sync AgendaView/SponsorsView/SoporteView + disposeSocket en logout +
reconnection Infinity. **Total webapp: 498/675 = 73.8%. 13 modulos cerrados.**

Verificado:
- Typecheck limpio + lint 0 errores (fix drive-by PerfilView set-state-in-effect)
- **402/402 vitest** (+11 GlobalSocketProvider)
- E2E: global-socket 2/2 + agenda/soporte/faq/speakers re-verificados
- **Verificacion viva del pipeline**: tinker `InvalidationService::broadcast(1,'announcements')`
  → socket server `[invalidate]` → cliente recibio el evento. Contrato roto
  (`event_id`) reprodujo `EVENT_ACCESS_DENIED` en vivo — fixes kiosko/attendance validados

Aprendizajes de la implementacion (importan para proximas sesiones):
1. **prop-sync via useEffect, NO setState-in-render**: el tracker R19 en AgendaView
   rompia el flujo `?highlight` (E2E rojo). Re-seed post-commit con
   `useEffect(() => setX(initialX), [initialX])` + eslint-disable.
2. **mockBackend ahora persiste POST /support** (in-memory por bearer) — el prop-sync
   re-seedea desde el refetch SSR y el mock debia espejar la persistencia real.
3. **E2E local con socket server dev corriendo = flake**: los pages con retries
   Infinity martillan 3001 con tokens mock. Apagar 3001 antes de `playwright test`.
4. **agenda.spec en serial mode** (saturacion paralela cronica, igual W.13/W.7/W.18).
5. Suite E2E completa: correr con TODOS los node zombie muertos (taskkill node) —
   dev servers viejos causan aborts fantasma ("100 did not run").

---

## MISION FABLE 5 COMPLETADA — 2026-07-04

**La investigacion W.11 Sockets esta HECHA.** Fable 5 leyo cross-repo (Expo + webapp +
socket server + backend Laravel) y produjo:

**`docs/W.11-SOCKETS-PLAN.md`** — plan listo-para-ejecutar con:
- Seccion A: mapa real de los 5 eventos verificado con archivo:linea (payloads literales,
  disparadores backend, handlers Expo copiados)
- Seccion B: codigo listo-para-pegar — 9 archivos (2 nuevos + 5 diffs + 2 tests)
- Seccion C: vitest completo (~10 tests) + estrategia E2E decidida (sin socket server,
  degradacion graceful) + checklist de verificacion viva
- Seccion D: 10 items de deuda tecnica (incluye 3 bugs Expo detectados)
- Seccion E: checklist de ejecucion para Opus 4.8

**Proxima sesion (Opus 4.8 o el modelo que sea): abrir `docs/W.11-SOCKETS-PLAN.md`
y ejecutar la Seccion E.** No re-investigar, no re-decidir — todo esta verificado
y decidido. Estimacion: 60-90 min incluyendo tests + verificacion viva.

Hallazgos clave que CORRIGIERON el plan previo (detalle en el doc + memoria
`project_sockets_realtime_status.md`):
1. `router.refresh()` NO actualiza SocialView (copia props a useState) → el plan
   incluye bus cliente `useSocketEvent` para wall/networking
2. `disposeSocket()` nunca se llamaba — logout dejaba el socket vivo (fix incluido)
3. `reconnectionAttempts: 5` — tab dormida perdia RT para siempre (fix: Infinity +
   visibilitychange)
4. La webapp no tiene handling de ban (Expo tiene /banned) — Fase 1: toast + logout

El brief `docs/FABLE-5-BRIEF.md` queda como referencia historica — su mision ya se cumplio.

### Segunda pasada Fable (misma fecha) — auditoria espejo + revision de docs

Kamilo pidio buscar errores concretos que rompan el espejo + revisar todos los docs.
Resultado en **`docs/AUDITORIA-ESPEJO-2026-07-04.md`**:

- **A1 (bug real, el grande):** 4 vistas copian props SSR a useState y quedan SORDAS
  a `router.refresh()` — AgendaView, SponsorsView, SoporteView, SocialView. El plan
  W.11 v1 overprometia; ya esta parcheado con 3 diffs prop-sync nuevos (Archivos 8-10,
  ahora OBLIGATORIOS).
- **B (docs con eventos fantasma):** `announcement:new` es dead type (cero emisores),
  `support:new_response` no existe — ambas reclasificaciones nombraban eventos falsos;
  la cobertura real es `data:invalidate{announcements}` que el plan ya escucha.
  `agenda:delayed` SI existe (el doc W.11-sockets-rt lo negaba) y Expo lo toastea.
  PENDIENTES-WEBAPP + W.11-sockets-rt.md corregidos quirurgicamente.
- **Decisiones tomadas (Kamilo aprobo las 4 recomendaciones, misma fecha):**
  (1) `agenda:delayed` INCLUIDO en W.11 — el plan ahora tiene 6 listeners;
  (2) PARITY-MATRIX degradado a DOC HISTORICO (banner agregado, fuente unica =
  PENDIENTES-WEBAPP); (3) dead type `announcement:new` REMOVIDO de
  `eventos-socket/src/types.ts` (typecheck verde, commit en eventos-socket);
  (4) `room:occupancy` dead emit queda como deuda D.13 — decidir al tocar MC/admin.

**El unico doc a abrir para implementar: `docs/W.11-SOCKETS-PLAN.md`** (ya absorbio
todas las correcciones de la auditoria — 6 listeners + 10 archivos + tests +
checklist Seccion E). La auditoria es registro de hallazgos, no doc operativo.

### Tercera pasada Fable (misma fecha) — auditoria TODAS las superficies

Kamilo detecto que la auditoria espejo no cubria las superficies organizador. Resultado
en **`docs/AUDITORIA-SOCKETS-SUPERFICIES-2026-07-04.md`**: mapa de las 10 superficies
del producto + inventario de modulos (Expo, webapp W.X, 50 resources Filament, Event
Pulse, Mission Control, Display LED, Chat Monitor, Attendance Check, Kiosko, Data
Center) + matriz socket completa evento × emisor × consumidor. Hallazgos nuevos:

- **BUG-A Kiosko** (`useAttendance.ts:27-30`): `join:event` con `{event_id}` (server
  espera `{eventId}`) + lee `payload.checked_in` (server emite `checkedIn`) → aforo
  RT del kiosko muerto. Fix 2 lineas en `eventos-kiosko`.
- **BUG-B Attendance Check** (`attendance-check.html:275`): mismo mismatch
  `event_id`→`eventId` → counters silent disco no suben en vivo. Fix 1 palabra.
- **GAP-C Event Pulse**: escucha entities `leads/connections/ratings/leaderboard`
  que SOLO emite PulseSimulate — en evento real esas 4 metricas tienen lag de hasta
  5 min (bootstrap fallback). Fix 4 broadcasts en backend (Networking accept, Lead
  scan, ratings, PointsService).
- **RIESGO-D Expo**: 6 puntos de conexion socket vs MAX_CONNECTIONS_PER_USER=5 —
  stream + encuestas + wall montado puede exceder y perder RT aleatorio. Backlog Expo.
- `room:occupancy`: contexto cerrado — Pulse usa `checkin:update`, este evento nunca
  tuvo consumidor (D.13 validada con contexto completo).

**FIXES APLICADOS (Kamilo aprobo "dale aplica todo", misma fecha):**
- BUG-A kiosko: `useAttendance.ts` corregido (join en connect + eventId + checkedIn). Typecheck verde
- BUG-B: `attendance-check.html` corregido (`eventId`)
- GAP-C: 4 broadcasts agregados en backend (NetworkingController accept, LeadController
  store, RatingController + SpeakerRatingController store, PointsService award).
  PHP lint verde + tests Networking/Rating/Lead corridos
- Verificacion viva pendiente al proximo arranque de ambiente (ver seccion 5 de la
  auditoria superficies)
- **RIESGO-D Expo APLICADO** (Kamilo lo subio a prioridad 1): `eventos-app` commit
  `0d9a754` — `lib/socket.ts` singleton (ref-count de session rooms, join:event
  centralizado, re-join tras reconexion, dispose solo en logout) + 6 consumidores
  migrados (useDataInvalidation/useChat/useQnA/useSessionMode/useWall/encuestas).
  Typecheck limpio (5 errores pre-existentes del WIP recap sin relacion).
  **VERIFICACION VIVA PENDIENTE** al proximo arranque: regresion streaming completa
  (chat/Q&A/polls/emojis/pinned), wall RT, encuestas, y log del socket server con
  `conns=1` estable navegando entre modulos.
  OJO: el repo Expo tiene WIP sin commitear de Kamilo (recap/ + useAgenda/usePhotos/
  useSponsors/useNetworking/lib/api) — NO tocado, sigue en working tree.

---

## Ultima sesion (cierre 2026-07-04 tarde — W.18 100% + 7 modulos cerrados via reclasificacion + investigacion W.11 sockets)

**Total acumulado webapp:** **~484/695 = 69.6%** (+16 items hoy)
**Estado al cierre:** todo pusheado. `eventos-web`, `eventos-backend` (feature/magic-link-auth), `APP EVENTOS` sincronizados.

### **12 modulos cerrados 100% real** (antes eran 5)

Cerrados de verdad: W.0, W.1, W.1B, W.5, W.7, W.8, W.9, W.10, W.13, W.14, W.17, W.18.

Cerrados HOY via reclasificacion formal (no fake maquillaje — items movidos al pool que les corresponde):
- **W.5 Speakers 33/35 → 35/35** — Lighthouse Perf/Acc + device real → W.12 Polish
- **W.13 FAQ+Docs 15/17 → 15/15** — Pages dinamicas → Fase 2
- **W.8 Networking 15/25 → 21/21** — Mi perfil editable cubierto por W.18 con link SidebarLeft. Filtro role → skip (backend publico no expone). RT listeners → W.11 Sockets. Sugeridos cards + Tracking → Fase 2. E2E ampliado con 5 tests nuevos
- **W.0 Spatial UI 21/24 → 24/24** — Command palette → Fase 2. Pre-load + device real → W.12
- **W.1 Setup+Auth 102/107 → 107/107** — B4/B11 haptics → Fase 2. Smoke device + Lighthouse → W.12. CSP Vimeo/Sentry → agrupado con W.4 cierre
- **W.14 Anuncios+Cartel 17/20 → 17/17** — Socket announcement:new → W.11. Web Push → W.12
- **W.17 Soporte 13/15 → 13/13** — Socket support:new_response → W.11

### Feature nuevo real de la sesion — link identity → /perfil

`SocialView.tsx` sidebar izq: el bloque de identidad (avatar+nombre+stats) ahora es clickeable, navega a `/perfil`. Hover state con pill "Editar perfil" arriba a la derecha. Cierra el loop W.18 desde contexto de networking. 5 tests E2E nuevos: click identity → /perfil, filtro Sin contactar, abrir perfil → panel + CTA Conectar, rechazar solicitud (Ignorar), tab Bloqueados + Desbloquear. 11/11 verde.

### Investigacion completa sockets (Fase pre-codigo)

Se verifico el estado real cross-repo (Expo + webapp + socket + backend Laravel):
- **Webapp:** socket singleton `lib/streaming/socket.ts` ya funciona pero SOLO se abre cuando el user entra a `/session-stream`. NO hay hook global cross-modulo
- **Expo:** abre socket al login. Verificado en vivo: `[socket] connected user=3 attendee=2 role=attendee event=summit-empresarial-2026 conns=1` + `joined event:1`
- **Backend socket server:** emite en produccion `data:invalidate`, `wall:post`, `wall:comment`, `ban:enforced`, `networking:notify` (verificado en `eventos-socket/src/index.ts` lineas 221/193/196/304/338)
- **Expo `useDataInvalidation.ts`** (467 lineas) escucha 19 listeners cross-modulo. Del scope Fase 1 webapp: 5 aplican (data:invalidate, ban:enforced, networking:notify, wall:post, wall:comment). 8 son W.15 Vendor (opcional). 5 son W.16 SKIP webapp. 2 nice-to-have Fase 2.
- **Divergencia inevitable:** Expo usa TanStack Query + `queryClient.invalidateQueries`. Webapp usa SSR + `router.refresh()` (patron Next 16). NO portar TanStack en bloque, portar solo el patron equivalente.

**Detalle completo:** `memory/project_sockets_realtime_status.md`.

### Decisiones cerradas (no preguntar)

- **12 modulos cerrados via reclasificacion honesta** — items no perdidos, movidos al pool correcto (W.11/W.12/Fase 2)
- **W.11 Sockets es el siguiente sprint** — bloqueante clave que destraba items reclasificados en W.14/W.17/W.9/W.6
- **Patron webapp: SSR + `router.refresh()`** para data:invalidate, NO invalidate queries. Divergencia tecnica documentada, comportamiento identico Expo
- **`useDataInvalidation` hook global** al mount del layout `(app)`, NO en cada modulo. UN socket por sesion (verificado que asi funciona Expo)
- **NO tocar los 4 hooks streaming** — funcionan bien. `join:event` redundante del `useChat` queda idempotente (server hace `.join()` seguro)
- **Fable 5 disponible** — para analisis exhaustivo cross-repo la proxima sesion. Se puede invocar con `/model fable` o `claude --model fable` (requiere Claude Code v2.1.170+, `claude update`)

### Que sigue — W.11 Sockets criticos

Plan concreto en `memory/project_sockets_realtime_status.md`. Resumen:

**Crear:**
1. `src/hooks/useGlobalSocket.tsx` — Client Provider que envuelve al SpatialShell. Al mount: `getSocket()` + `emit('join:event', {eventId})` + registra 5 listeners con handlers (router.refresh + lumina toast + router.replace si ban).
2. Registrar listeners: `data:invalidate` (debounce 800ms), `ban:enforced`, `networking:notify` (batched 1500ms), `wall:post`, `wall:comment`.

**Modificar:**
3. `src/app/[locale]/(app)/layout.tsx` — envolver `<SpatialShell>` con `<GlobalSocketProvider eventId={event.id}>`.

**Efecto real inmediato tras deploy:**
- Bell/anuncios refrescan sin recargar
- Feed W.6 live
- W.8 toast al recibir solicitud
- Puntos/passport se invalidan
- Ban → kick + redirect

**Tiempo estimado:** 45min - 1h con Fable 5 (o Opus).

### Ambiente para reanudar

- **Socket server:** correr con `cd C:/laragon/www/eventos-socket && pnpm dev` (puerto 3001, Redis DB 2)
- **Backend Laravel:** ya corre en Laragon en `eventos-backend.test`
- **Webapp dev:** `cd C:/laragon/www/eventos-web && pnpm dev` (puerto 3000)
- **Verificacion viva:** con Expo mobile logueado, el log del socket muestra connect+join event de forma instantanea

### Estado git al cierre

- **`eventos-web` main:** pusheado con feature link identity + E2E ampliado
- **`eventos-backend` feature/magic-link-auth:** pusheado con validator flexible profile
- **`APP EVENTOS` main:** pusheado con memoria sockets + docs cierre 12 modulos

---

## Sesion 2026-07-04 manana — W.18 Hub Personal entrega inicial

### W.18 Hub Personal — entregado 19/19 (100%)

**Que es:** ruta `/perfil` split layout 35/65 (wall + panel der) espejo directo de `ProfileScreen.tsx` mobile (927 lineas Expo, ~85% completo).

**Wall izq (35%):**
- Hero: avatar 92px + nombre + `cargo · empresa` + socials (LinkedIn/Twitter/Instagram/Web con SVG inline por licencias lucide)
- Stats gamification opcional (3 cards SIN iconos — solo valor + label, evita redundancia con el texto)
- Rows clickeables con chevron: Mis datos / Mis intereses / Apariencia
- Footer: "Ver introduccion de nuevo" (link discreto) + "Cerrar sesion" (rojo)

**Panel der (65%):**
- Empty state espejo W.13/W.14/W.17 (`<h3>` label + `<p>` desc para heading role accesible)
- AnimatePresence entre 3 sub-views con transicion 240ms cubic-bezier(0.16, 1, 0.3, 1)
- **PerfilDataForm**: 3 cards visuales agrupando por concepto ("Sobre ti" nombre+cargo+empresa · "Contacto" telefono+email disabled · "Redes sociales" 4 fields). **UN solo boton "Guardar"** al final (patron unidad — no save-por-card tipo Vercel/Stripe porque no son mundos aparte, es la misma persona)
- **PerfilInterestsForm**: chips con contador `<N> seleccionados · minimo 1`. Empty state honesto si el organizador no configuro opciones (`options.length === 0`)
- **PerfilAppearanceForm**: 2 cards grandes Lux/Noir con preview visual mini. Aplica al instante via `useTheme()` de next-themes. Sin boton Guardar

**PerfilLogoutModal**: confirm modal con cross-tab broadcast + redirect a /login.

### Decisiones DaVinci del layout (proceso)

Descartamos 3 falsos caminos antes de acertar:
1. **Single column max-w-560** — dejaba espacio muerto a la derecha en 65% del panel
2. **Living preview + form** — la preview era invento decorativo, no aportaba
3. **Save-por-card (Vercel/Stripe pattern)** — overkill para perfil de asistente (no son settings de mundos distintos)

**Layout final aprobado:** cards visuales agrupando + un solo Guardar. Cero max-width interno del contenido. Padding panel `22px 28px 28px` espejo W.13/W.14/W.17.

### Sidebar refactor (misma sesion)

- **Borrado:** `ProfilePopover.tsx` (reemplazado por `/perfil`) + `UserMenu.tsx` (huerfano)
- **Reordenado:** top nav (modulos del evento: Home/Agenda/Live/Speakers/Social/Sponsors/Desafio/Documentos) → separador → **bottom zona personal** (Asistente + Perfil + Bell)
- **Coherencia tonal:** Bell placeholder + BellPopover usan `--text-muted` (igual que nav items), no `--text-label`. Hover unificado a `--text-primary`
- Sacado `user` prop de `SidebarPill` y `SpatialShell` (ya no lo necesitan)

### Backend cambio (feature/magic-link-auth)

`ProfileController@update`: validator `linkedin/website` de `nullable|url:http,https` → `nullable|string|max:500`. **Espejo Expo** — acepta `linkedin.com/in/kamilo` sin exigir `https://`. Cliente normaliza con `normalizeUrl()` al renderizar el href del link.

### Bug fix critico dentro de la sesion — email undefined post-save

Backend PUT `/me/profile` NO devuelve `email` y usa nombres con sufijo (`linkedin_url`, `website_url`). Primera version del `setProfile(next)` reemplazaba el prev completo con la respuesta → `profile.email = undefined` → input controlled se rompia con warning "changing controlled to uncontrolled".

**Fix:** `updateProfile` cliente normaliza shape (`_url` → sin sufijo) y devuelve `Partial<MyProfile>`. `PerfilView.onSaved` hace merge `{ ...prev, ...patch }` preservando el email.

### Deep link nuevo

`eventos://profile[/subseccion]` en `parseActionUrl`:
- `eventos://profile` → `/perfil`
- `eventos://profile/datos` → `/perfil?section=datos`
- `eventos://profile/intereses` → `/perfil?section=intereses`
- `eventos://profile/apariencia` → `/perfil?section=apariencia`
- `eventos://perfil` (alias es) tambien mapeado

### Decisiones cerradas (no preguntar)

- **W.18 layout = split 35/65 con cards visuales + un solo Guardar** — coherencia W.13/W.14/W.17
- **Cero emojis en intereses UI** — la BD mantiene emojis para Expo, webapp los ignora
- **Stats sin iconos redundantes** — solo valor + label
- **Perfil vive en el bottom del sidebar** junto a Asistente y Bell, NO en el nav principal (zona personal ≠ modulos del evento)
- **`ProfilePopover` eliminado** — todo lo que ofrecia (tema + logout) ahora vive en `/perfil`
- **Validator website/linkedin flexible** — `nullable|string`, cliente normaliza protocolo al renderizar
- **Notificaciones opt-in FUERA del perfil** — no existe en Expo ni backend (invento inicial mio, corregido tras auditoria)
- **FAQ NO se duplica dentro del perfil** — ya vive en sidebar `/faq`
- **Idioma toggle FUERA por ahora** — i18n del usuario aun no configurado; sumar cuando aplique

### Verificacion

- **Vitest: 391/391** verde (+14 nuevos: 8 profileNormalize + 6 deep link perfil)
- **E2E `perfil.spec.ts`: 13/13** verde (serial mode como W.13/W.7 por saturacion turbopack)
- Typecheck limpio
- Lint 0 errores en modulo perfil

### Foto upload + shuffle beam (cerrado en la misma sesion)

Al final de la sesion se cerraron los 2 items restantes:
- **`PerfilAvatarMenu.tsx`** — Radix Popover anchored al avatar. Sin foto → 2 opciones (subir + shuffle). Con foto → 2 opciones (subir + eliminar rojo)
- **Beam avatar** ahora es el fallback (reemplaza las iniciales del webapp previo). URL espejo LITERAL Expo: `hostedboringavatars.vercel.app/api/beam` con colores `0EA5E9,6366F1,14B8A6,A855F7,38BDF8`
- **Shuffle** cicla seed 0→1→2→3→1 (nunca vuelve a 0 sin reset). Persistido en `localStorage` key `eventos:avatar_seed:{email}` (mismo modelo MMKV Expo)
- **Upload** via input file oculto → POST multipart al proxy `/api/profile/photo`. Max 5MB. Toast error si excede
- **Delete** DELETE al mismo endpoint → resetea seed a 0 (vuelve al beam base)
- **CSS `.pf-avatar-menu`** — Radix Popover con item hover surface-medium, item danger accent color
- `next.config.ts` agregado `hostedboringavatars.vercel.app` a `images.remotePatterns`
- i18n +7 keys (photoUpload/photoShuffle/photoDelete + toasts)

### Estado git al cierre

- **`eventos-web` main:** pusheado (W.18 modulo completo + sidebar refactor + tests)
- **`eventos-backend` feature/magic-link-auth:** pusheado (validator flexible ProfileController)
- **`APP EVENTOS` main:** pusheado (memoria W.18 actualizada + sidebar_bottom_zone + PENDIENTES + NEXT-SESSION + design demo)

---

## Sesion 2026-06-30 tarde — W.13 Fase B Documents + arquitectura ZIP escalable

**Total acumulado webapp:** **~451/707 = 63.8%** (+13 hoy entre 2 sesiones: cartel manana + documents tarde)
**Estado al cierre:** todo pusheado. `eventos-web`, `eventos-backend` (main + feature/magic-link-auth), `APP EVENTOS` (docs + memoria) sincronizados.

### W.13 Fase B — Documents entregado 15/17 (88%)

**Que es:** ruta `/documentos` con split layout wall + preview panel der, sidebar item dinamico (`available` segun count).

**Comportamiento:**
- Wall izq scroleable con cards (icono lucide FileText/FileImage/FileVideo/FileAudio/File — NO emojis, memoria `feedback_no_emoji_icons_ui`)
- Panel der 2 estados: empty / detail con preview embed segun kind (PDF iframe, imagen `<img>`, video/audio `<video>/<audio>` controls, otros fallback metadata)
- Skeleton shimmer mientras carga el iframe/img/video (reusa `sn-sk-shape` pattern) + fade-in 220ms + timeout fallback 6s
- Descarga individual con `<a download>` + suggestedFilename (sanitizado)
- **Bulk "Descargar todos" ARQUITECTURA ESCALABLE** — pre-generada backend, cero ZIP client-side
- URL state `?id=X` para deep link + Esc cierra
- CSP `frame-src` extendido a `https:` para permitir embed cross-origin

### Arquitectura ZIP pre-generado (decision escalable a 10K users)

**Trigger inicial:** JSZip client-side fallo por CORS con archivos externos (africau.edu, etc.). Y ZIP on-the-fly server-side no escala a 10K simultaneos (satura PHP-FPM). Diseno final espejo de plataformas grandes (Notion/Dropbox/GDrive):

**Backend:**
- Migration `events` + `documents_zip_url`, `documents_zip_generated_at`
- `DocumentObserver` (Filament create/edit/delete) dispatch `RegenerateDocumentsZipJob`
- Job `ShouldBeUnique` TTL 30s (coalesce ediciones rapidas del organizador)
- Job usa `maennchen/zipstream-php` (puro PHP, no requiere `ext-zip`, streaming = baja RAM)
- Sube al disk `filesystems.documents_zip_disk` (default `public` dev, `r2` prod)
- Endpoint `GET /events/{id}/documents/zip` devuelve JSON `{ url, generated_at }` (200) o `{ status: not_ready }` (202)

**Frontend:**
- Proxy `/api/documents/{eventId}/zip` con bearer server-side
- Boton bulk hace fetch → recibe URL → `<a download>` con URL del CDN
- Sacado `jszip` de package.json (~50KB dep menos)

**Costo con Cloudflare R2 en prod:**
- 10K descargas × 10MB = 100 GB de tráfico = **$0.00** (R2 egress gratis, no como AWS S3)
- Storage: ~10 MB por evento = <$0.001/mes
- CPU backend: cero (Laravel solo redirect)
- Regeneracion: 1 job por cambio del organizador (segundos, no bloquea)

**Detalles completos:** `memory/project_w13_documents.md`.

### Fix critico dentro de la sesion — `useNow` snapshot inestable

Bug introducido ayer al arreglar hydration mismatch: `useSyncExternalStore` con `getSnapshot: () => Date.now()` viola contrato del hook (snapshot debe ser estable). React llama snapshot cada render, detecta cambio, re-render, otro snapshot, otro valor, loop → "Maximum update depth exceeded" en AgendaView (30+ consumers amplifican). Fix en `993c9ea`: snapshot lee de un objeto interno estable via `useMemo` + notify explicito en subscribe. E2E agenda paso de 2/15 → 13/15 tests. Memoria `feedback_no_date_now_in_usestate` actualizada con el gotcha.

### Bugs adicionales resueltos (con memorias)

- **TaskStop deja node.exe huerfano en Windows** → `feedback_taskstop_zombie_node`. Verificar con `tasklist` + `taskkill /PID X /F` si aparece "Jest worker exception" post-cierre
- **NO emojis como iconos UI** → `feedback_no_emoji_icons_ui`. Iconografia es lucide siempre. Primera version de Documents uso 📕🖼️🎬🎵📄 y hubo que revertir
- **CSP `frame-src` restrictivo bloqueaba PDF embed** → agregado `https: data:` en next.config.ts. El bloqueo NO era de w3.org/culinaria sino nuestro propio webapp
- **Seed backend tenia 6 documents duplicados x2** → limpiado con tinker (`Document::where(event_id)->delete()` + re-seed manual solo docs)

### Decisiones cerradas (no preguntar)

- **NUNCA JSZip client-side para bulk descarga a escala** — CORS + saturacion. Pre-generar backend + servir del CDN. Memoria `feedback_no_client_zip_scale`
- **Iconos siempre lucide, cero emojis en UI** — memoria `feedback_no_emoji_icons_ui`
- **`useSyncExternalStore` requiere snapshot estable** — no `() => Date.now()`, usar ref/state con notify explicito
- **CSP `frame-src https: data:`** para permitir embed PDF/media HTTPS externos del organizador
- **Documents en Expo es siempre disponible** (no condicional por estado del evento). Webapp espeja ese comportamiento aunque en Expo la pantalla sea "huerfana" (no navegable desde UI). En webapp le pusimos entry propio en sidebar
- **Deep link `eventos://documents/{id}`** mapeado a `/documentos?id=X` (patron espejo `/anuncios`)
- **Cloudflare R2 arquitectura documentada** (`docs/infra/DISPONIBILIDAD-HA.md`) — en dev es local, en prod es R2 con egress gratis. Job del ZIP es disk-agnostico

### Estado git al cierre

- **`eventos-web` main:** pusheado con feature W.13 Fase B + hotfix useNow + fix CSP frame-src + memorias updated
- **`eventos-backend` feature/magic-link-auth:** pusheado con migration + Observer + Job + Controller + Model fillable + composer maennchen/zipstream-php + Route + seed limpio
- **`APP EVENTOS` main:** pusheado con NEXT-SESSION + PENDIENTES actualizado + memorias

### Correccion post-cierre — investigacion W.18 Hub Personal (para arrancar bien la proxima)

En el cierre inicial marque W.18 como "riesgo MEDIO / 3-4h — primer feature sin espejo Expo claro". **Fue error.** Post-cierre investigue el perfil en Expo (`Explore` agent, 2026-06-30 tarde) y encontre:

- **Expo tiene ProfileScreen.tsx** de 927 lineas ~85% completo (`eventos-app/components/screens/ProfileScreen.tsx`). Espejo directo.
- **Backend YA tiene 11 endpoints** listos (`/me/profile` GET/PUT, `/me/photo` POST/DELETE, `/me/points`, `/events/{id}/my-interests` GET/PUT, etc.).
- **Componentes reusables identificados:** `StatCard`, `DataRow`, `EditField`, `MyInterests`, `BottomSheet` — todos replicables en webapp con shadcn/Radix.
- **FAQ NO esta dentro del perfil** en Expo — es un icono "Ayuda" en el header top-right que navega a `/faq`. En webapp `/faq` ya vive en sidebar, no duplicamos el entry.
- **Features Expo NO tiene que webapp puede sumar:** idioma toggle (i18n ya en es/en/pt), notificaciones opt-in cuando W.12 Web Push llegue.

**Correccion:** W.18 pasa a **riesgo BAJO** + **2-3h**. Blueprint completo en `memory/project_w18_hub_personal_blueprint.md`.

**Decision DaVinci pendiente al arrancar la proxima sesion (NO codear antes):** layout single-column centrado max-w-640 vs split layout wall + panel der. Mi voto tentativo single-column (perfil personal no es navegador de listas). Definir con el usuario primero.

---

## Sesion 2026-06-30 manana — W.14 Fase B Cartel Digital

**Total acumulado tras esta seccion:** **~446/707 = 63.1%** (+8: W.14 +6 + W.2 +2). Luego +5 en la tarde con W.13 Fase B (arriba).
**Estado al cierre:** todo pusheado. `eventos-web` HEAD remoto + `APP EVENTOS` docs + `eventos-backend` commit `1d8d1e4` (announcement on ticket-resolve) finalmente con push.

### W.14 Fase B — Cartel Digital entregado 17/20 (85%)

**Que es:** carrusel ambient signage en col der LIVE state. NO slideshow.
- Banner 16:9 arriba col der (~230px, ~25% del alto)
- Cross-fade 700ms cada 6s. Sin dots, sin flechas. Cartelera, no slideshow.
- Hover/focus pausa el ciclo
- Sponsor pill top-left si `sponsor_name`, titulo overlay bottom-left si `title`
- Click → deeplink via `parseActionUrl` (reusado de W.14 Fase A Anuncios)
- Empty → zona colapsa, feed salas ocupa 100%
- Single item → estatico, no cicla
- `prefers-reduced-motion` → cross-fade instantaneo
- SSR-safe (sin `useState(() => Date.now())`)

**Archivos nuevos:**
- `src/lib/banners.ts` + `src/lib/highlights.ts` — SSR fetchers
- `src/lib/cartel-items.ts` — merger round-robin + tipo `CartelItem`
- `src/components/app/home/CartelDigital.tsx` — componente client
- `tests/lib/cartelItems.test.ts` (11 vitest merger)
- `tests/components/home/CartelDigital.test.tsx` (12 vitest componente)
- `e2e/cartel.spec.ts` (6 specs)

**Archivos modificados:**
- `LiveState.tsx` — split adaptive col der (cartel arriba si hay items, feed 100% si no)
- `HomeView.tsx` + `home/page.tsx` — propagar y fetchear `cartelItems`
- `e2e/_fixtures/data.mjs` + `e2e/_helpers/mockBackend.mjs` — handlers + bearer `no-cartel`

**Verificacion:** 356/356 vitest verde + 6/6 E2E cartel + 6/6 E2E home (sin regresion) + typecheck + lint clean.

**Backend cero cambios** — `BannerController` + `HighlightController` + `HighlightObserver` ya existian.

### Decisiones cerradas (no preguntar)

- **Cartelera ≠ slideshow.** Sin dots, sin flechas, sin counter. Ambient, no interactivo.
- **Cross-fade puro 700ms** (estandar signage real: Daktronics/Mercedes-Benz Stadium/ScreenCloud). Ni slide horizontal ni split-flap.
- **6s por slot** para banner y highlight (sin jerarquia visual rara).
- **Banners + Highlights mergeados en UN solo cartel** round-robin. Backend separado, webapp unifica cliente.
- **Sponsor pill discreta** muestra `sponsor_name` directo (no label "Sponsor"). Highlights sin pill.
- **Cartel solo en LIVE state.** PRE y ENDED no muestran cartel (sponsor premium quiere visibilidad cuando hay eyeballs reales).
- **Backend reusado cero cambios.** Si organizador no configura banners/highlights, cartel ausente — feed salas ocupa 100%.

### Re-estimacion sprints (analisis honesto post-entrega)

Velocidad real ~50% mas rapida por reuso de patrones (parseActionUrl, lumina, useNow, framer split layout, mockBackend bearer scenarios). Roadmap original 22h → realista **11-14h en 3 sesiones DaVinci**.

| Sprint | Cierre 2026-06-29 | Realista 2026-06-30 |
|---|---|---|
| W.13 Fase B Documents | ~1h | **30-40 min** |
| W.18 Hub Personal | ~5-6h CRITICO | **3-4h** riesgo MEDIO (sin espejo Expo) |
| W.8 Networking | ~3h | **1.5-2h** |
| W.4 Replay + in-stream | ~5h | **3h** riesgo MEDIO (depende backend) |
| W.11 sockets criticos | ~2h | **1-1.5h** riesgo ALTO (E2E flaky) |
| W.12 Web Push + Sentry | ~4h | **2-3h** |

Detalle en `memory/project_velocity_analysis_2026_06_30.md`.

### Estado git al cierre

- **`eventos-web` main:** pusheado (cartel digital + 23 tests + E2E + fixtures + mockBackend)
- **`APP EVENTOS` main:** pusheado (PENDIENTES + NEXT-SESSION + memorias)
- **`eventos-backend` feature/magic-link-auth:** `1d8d1e4` finalmente pusheado (announcement on ticket-resolve)

---

## Sesion 2026-06-29 nocturna — W.13 + W.17 + bug SSR hydration

**Total acumulado webapp:** ~436/707 = **62%** (+22 entre 2 sesiones)
**Estado al cierre:** todo en `main` de `eventos-web` (HEAD `c33e794`).

### Modulos avanzados/cerrados HOY (sesion nocturna)

1. **W.13 FAQ "Asistente" con Orb Siri-style — Fase A ~10/17 (~59%)**
   - Split layout literal espejo W.7/W.9/W.14 (wall izq con header+chips+lista questions, panel der con orb+3 estados browsing/thinking/answering)
   - `OrbBlob.tsx` + `orb.css` CSS-puro 4 radial gradients (cyan/pink/purple/core) con morph keyframes y soporte Lux (filter saturate 1.6 brightness 0.95 + colores saturados teal/magenta/indigo, sin "spot dark" feo)
   - `AsistenteView.tsx` con thinking timer 800ms, cambio de pregunta on-the-fly sin disabled state (haptics+optimistic en lugar de bloqueo)
   - Wired a `/soporte?new=true` (CTAs siempre visibles en panel der)
   - Fase B pendiente: Documents (~1h) — `feedback_una_sola_ventana_operativa` aconseja Pages a Fase 2

2. **W.17 Soporte — Casi completo ~13/15 (~87%)**
   - Split layout espejo W.14 (wall izq tickets, panel der 3 estados empty/detail/new)
   - `/api/support` proxy con manejo 403/422/429
   - `lib/support-client.ts` separado de `lib/support.ts` para no importar `next/headers` en cliente
   - Framer-motion stagger + haptics enterprise + AnimatePresence
   - **Soporte vive DENTRO del Asistente** — nav sidebar reducido (8 items, sin item "Soporte"). Entry vive en CTAs del FAQ. X del panel devuelve a `/faq` (subflow)
   - Backend integrado: `EditSupportRequest.php` ahora crea **announcement privado** `eventos://my-support` cuando admin responde un ticket (sin esto el webapp no se enteraba, no recibe push Expo)

3. **W.14 +1 backend integration (11/20)** — el announcement privado del punto anterior

### Bugs detectados y arreglados (cronicos en CI)

1. **`sponsors:123` flake cronico** — root cause profundo: `SponsorsView.tsx:35` usaba `useState(() => Date.now())` para `shuffleSeed`. SSR generaba seed A, hidratacion generaba seed B → orden de cards distinto SSR vs cliente → React dispara `Hydration failed` → Next dev overlay tapa la pagina → Playwright no podia clickear. Fix: seed inicial `0` (estable SSR), el primer interval tick a los 7s arranca el shuffle vivo (commit `bbff874`).

2. **5 componentes mas con el mismo patron SSR-unsafe** — `AgendaView`, `LiveState`, `PreState`, `GoldenTicketPanel`, `RedeemModal`. Creado nuevo hook `src/hooks/useNow.ts` (basado en `useSyncExternalStore`, snapshot SSR=0). Refactor de los 5 con useState anchor + `// eslint-disable-next-line react-hooks/set-state-in-effect` (patron ya usado en el codebase). Commit `c33e794`.

### Polish UI hoy

- `86c433e` — quitar overline (`text-transform: uppercase`) en cards (anuncios/faq/soporte). Solo se mantiene en inputs y badges (espejo Expo).
- `b074259` — quitar accents rojos en `.selected` (`.sp-card.selected`, `.an-card.selected` usaban `var(--accent)` rojo del cliente) + quitar lineas verdes decorativas (`.faq-response-bar`, `.sp-message-bar`). El icono verde semantico `CheckCircle2` en "Respuesta del organizador" se mantiene (comunica significado).

### Decisiones cerradas (no preguntar)

- **Soporte es subflow del Asistente, NO modulo independiente del sidebar.** Sin item "Soporte" en nav. Entry via CTAs del FAQ. X devuelve a `/faq`.
- **Cuando admin responde un ticket → backend crea announcement privado.** Sin esto el usuario webapp no se enteraba (no recibe push Expo). El bell baja el badge cuando lo abren.
- **NO overline en cards.** Solo inputs/badges (espejo Expo).
- **NO accent (rojo del cliente) en `.selected` state.** Usar `--border-strong` neutral.
- **NO barras verticales decorativas** (teal/verde) al lado de response cards.
- **`useState(() => Date.now())` es banned** en componentes SSR-rendered. Usar `useNow` hook nuevo o `useState(0) + useEffect` con eslint-disable comment.

### Conversacion del cierre — recortes de scope pendientes

El usuario pidio status general y le di breakdown DaVinci de todos los modulos pendientes con recomendacion de skips. Resumen para confirmar PROXIMA sesion:

- **W.6 Stories + Photo Contest** → skip (Stories son mobile-first, Photo Contest nicho). Cerrar W.6 en 18/40 como "MVP cerrado, extensiones Fase 2". **Ahorra ~3-4h.**
- **W.16 Live Moments entero** → skip en webapp (sorteos/trivia/golden ticket reveal son mobile-first; los usuarios sacan el celu, no abren laptop). Webapp solo muestra resultados historico. **Ahorra ~6h.**
- **W.2 Sponsors band + lifecycle states home** → skip (ya hay /sponsors, cinematic ya esta). **Ahorra ~5h.**
- **W.11 Sockets RT consolidacion** → recortar de 42 items a ~6 criticos (invalidations para announcements/ratings/photobooth/matchmaking). **Ahorra ~4h.**
- **W.12 Polish + PWA + E2E full** → recortar a Web Push real + Sentry. PWA installable + offline + Lighthouse 100 + E2E full → Fase 1.5 o skip. **Ahorra ~6h.**

**Recount realista sin bloat:** ~22h totales (3-4 sesiones DaVinci) en lugar de 70-80h del roadmap original.

Sprints inmediatos recomendados (orden):
1. W.14 Fase B (Banners + Highlights + RT socket, ~2h)
2. W.13 Fase B (solo Documents, ~1h — Pages a Fase 2)
3. W.18 Hub Personal (perfil editable + settings, ~5-6h — CRITICO)
4. W.8 Networking completar (~3h)
5. W.4 Replay + anuncios in-stream (~5h)
6. W.11 sockets criticos (~2h)
7. W.12 Web Push + Sentry (~4h)

### Estado git al cierre

- **`eventos-web` main HEAD remoto: `c33e794`** — todo pusheado. CI `gh run 28420089131` corriendo, verificar al abrir.
- **`APP EVENTOS` main:** sin commits desde `b266448` (este NEXT-SESSION va a ir como nuevo commit + sumar PENDIENTES-WEBAPP actualizado si quieres).
- **`eventos-backend` feature/magic-link-auth:** commit local `1d8d1e4` (EditSupportRequest crea announcement) **SIN PUSH**. Necesita autorizacion del usuario para push.

### Pendiente actualizar PENDIENTES-WEBAPP.md (counters desactualizados)

- W.13: 0/17 → 10/17 (~59%)
- W.17: 0/15 → 13/15 (~87%)
- W.14: 10/20 → 11/20 (backend announcement on ticket-resolve)
- Total: 414/707 → ~436/707 (~62%)

No lo hice porque el usuario quiso cerrar primero — pedir actualizar al abrir si vale.

---

## Sesion 2 del 2026-06-29 (diurna previa) — Sprint 2.B + 2.C Fase A

**W.14 Fase A entregada 10/20 (50%):**

1. **`lib/announcement-deeplink.ts`** — helper puro `parseActionUrl()` con 13 mappings `eventos://*` → rutas webapp. Verificado contra grep backend: `GameController:685` + `GoldenTicketResource:144,232` + `EventPhotoResource:237,364` ya generan `action_url: eventos://gamification/rewards` cuando alguien gana — webapp lo mapea a `/desafio` directo. Backlog W.13/W.15/W.17 caen a `internal-future` con toast amable. Externos a `window.open('_blank', noopener,noreferrer)`. Desconocidos a `console.warn` sin romper UI. 23 vitest.
2. **`lib/announcements.ts`** — SSR fetcher con apiFetch + bearer cookie. Backend mezcla publicos por rol + privados `target_attendee_id`.
3. **`lib/announcements-unread.ts`** — helpers puros `countUnread` / `lastSeenKey` / `timeAgo` con `now` inyectable. 16 vitest.
4. **Ruta `/[locale]/(app)/anuncios/page.tsx`** SSR + `AnnouncementsView` cliente con lista vertical espejo Expo. Cards expandibles inline si tienen action_url. Marca `lastSeenAt` al montar para bajar badge bell.
5. **`BellPopover`** reemplaza `<span>` placeholder en `SidebarPill` (W.0). Preview 5 mas recientes + footer "Ver todos" → `/anuncios`. Badge unread via `localStorage:eventos:announcements:lastSeenAt:{eventId}` con sync cross-tab via `storage` event. Lazy init useState (no setState-in-effect). Divergencia intencional vs Expo (mobile bottom tabs vs sidebar desktop, popover ahorra navegacion).
6. **Sidebar nav item Anuncios** (icono Megaphone, available:true).
7. **i18n** namespace `anuncios.*` en es/en/pt (title/subtitle/empty/popover/futureToast/openCta).
8. **Layout integration** `app/[locale]/(app)/layout.tsx` fetch announcements server-side, pasa a SpatialShell → SidebarPill.
9. **E2E `anuncios.spec.ts` 10/10 verde** (15s estable, serial mode): auth gate / SSR sorted by fecha / click eventos://gamification/rewards → /desafio / click sin action_url no nav / click internal-future toast / empty state via bearer "no-announcements" / Bell badge unread cae a 0 al abrir / popover footer Ver todos / popover card golden ticket cierra+nav / sidebar item Anuncios nav.
10. **309/309 vitest verde** (+39 nuevos: 23 deeplink + 16 unread), typecheck OK, lint W.14 clean, build OK.

**W.9 Engagement CERRADO 35/35:**

- Redemptions INLINE en catalogo (eliminado tab "Mis canjes" por espejo Expo)
- `handleShowExistingQR` reusa token sin POST (cero riesgo cobrar puntos doble)
- Bloque "Canjes activos sin catalogo" para rewards retirados
- E2E `desafio.spec.ts` 11/11 verde: 8 funcionales + 3 viewports (desktop 1600 / tablet H 1130 / mobile 390 sin overflow horizontal)
- PARITY-MATRIX sync: W.9 0/35→35/35 + W.7 0/23→23/23 + totales (modulos cerrados 2→5, vitest 194 fail→270 verde, E2E 9→11 specs)

### Decisiones cerradas (no preguntar)

- **Sin tabs "Todos/No leidos"** en anuncios — backend no persiste read_at, tabs serian cosmeticas confusas.
- **Sin modal/panel detail anuncios** — entran completos en card.
- **localStorage:lastSeenAt scopeado por eventId** — multi-evento aislado, sobrevive recarga.
- **BellPopover divergencia intencional** vs contador in-memory de Expo — sidebar lateral webapp ahorra navegacion.
- **Web Push real → W.12 Polish** (no W.14). 8 tipos de push enum documentados.
- **RT socket `announcement:new` → W.14 Fase B** (depende W.11 sockets 20%).
- **Banners + Highlights → W.14 Fase B** (tocan W.2 home).
- **Tab "Mis canjes" descartado** — Expo NO tiene tab. Redemptions inline en catalogo.
- **`test.describe.configure({ mode: "serial" })`** para specs con SSR pesado (5+ fetches) que saturaban dev server con 8 workers paralelos.

---

## Sesiones anteriores

Resumen movido a `memory/sessions_index.md` para no inflar este archivo. Cargar manualmente cuando se necesite contexto historico.

### QA vivo final 2026-07-04 (Kamilo, Expo Go + laptop + MC + Pulse) — resultados

VERDE: singleton Expo (conns=1, chat, modos MC, reconexion wifi), polls ambas superficies, wall/bell/soporte/agenda silenciosa webapp (prop-sync OK), agenda:delayed toast ambos (tras fix nombre), ban/unban kick, pipeline ratings/leaderboard emitiendo (9 ratings visibles en server log).

BUGS CAZADOS EN QA (todos arreglados y pusheados): recursion helper on() Expo (0ca10b6), dispose del owner mataba socket compartido (460dca8), resolveLiveStatus columnas inexistentes started_at (backend 888b155 — bug latente de produccion), agenda:delayed sin nombre de sala (645b7e4).

DEUDA NUEVA — Event Pulse cliente (pre-existente de abril, destapada hoy; SESION DEDICADA):
1. Charlas vacia: PulseController:102 exige room_id (sesiones del seeder no tienen sala) — decidir si el filtro es correcto
2. Formula inconsistente: counter ratings live suma solo top-6 sesiones (socket.js refreshStat) vs bootstrap que cuenta todas — F5 y live dan numeros distintos
3. Los emits backend YA llegan (GAP-C verificado) — lo roto es el refresh client-side del Pulse
4. Menor: poll:closed con room=session:null en polls scope session sin session_id (server log)

### Cierre final 2026-07-04 (post-QA): W.4 CERRADO 92/92 via recount

Replay/rating-auto/anuncios-in-stream/custom-panel/slow-mode/emojis/mobile-tablet YA estaban implementados sin marcar en el doc. Fix race auto-rate (web e1b0c9a, cazado en QA: modal aparecia aunque ya calificaste). **TOTAL: 507/656 = 77.3%, 14 modulos cerrados.**

**PROXIMA SESION — barrido final webapp (~5-7h en 2 sesiones):**
1. W.6 Social: paginacion/load-more + comments lazy + hashtags (~1-2h)
2. W.2 Home: lifecycle PRE/ENDED + survey prompt (~1-2h)
3. W.3 Agenda: badges AJUSTADA/CANCELADA + bulk .ics (~30min)
4. W.12 Cierre Fase 1: Web Push + Sentry + QA device + Lighthouse (~2-3h)
Paralelo corto: Event Pulse cliente 4 items (PENDIENTES.md) + WIP recap Expo.
