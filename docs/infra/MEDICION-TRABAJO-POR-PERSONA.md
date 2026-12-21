# Trabajo por persona: pedidos, consultas y procesador por pantalla (medido en local, 2026-12-21)

Paso 1 del cambio de enfoque (Kamilo, 2026-12-21): bajar el trabajo por persona en todo el sistema, no "pasar 5.000". Esto es
la medida de partida. No se corrigio nada.

## Como se midio

- **C# en Release y como en produccion** (`Connection Reset=false`, como `deploy.sh`), contra la base local (`eventos_db`, el
  evento de demo con 74 personas). La webapp compilada para produccion (`pnpm build` y `pnpm start`).
- **Pedidos por pantalla:** un registrador entre la webapp y la Api anota cada pedido. Playwright abre cada pantalla con una
  persona distinta y sin nada guardado de ella (como con 5.000 personas), en un telefono de 390 px, y espera 6 s para contar lo
  que se pide al montar y la precarga en reposo. La app: los pedidos de cada pantalla salen del codigo (agente sobre
  `eventos-app`, con archivo y linea) y su costo de los mismos pedidos medidos.
- **Costo por pedido:** cada pedido distinto, 20 o 30 veces de a uno, rotando 30 personas (por el limite de 60 por minuto).
  Consultas reales a MySQL (`performance_schema`, solo las conexiones de la Api, sin las sentencias de conexion), tiempo de la
  base y procesador del proceso de la Api; se resta lo que la Api gasta sola en reposo.
- **Lo que vale y lo que no:** los pedidos y las consultas no dependen de la maquina (5 consultas aqui son 5 en el servidor).
  El procesador y el tiempo de la base son de este equipo y con 74 personas: sirven para comparar pantallas entre si, no
  como cifra del servidor. Lo que recorre muchas filas (ranking, conteos) pesa mas con miles: eso se mide en el MSI.
- "Identidad y permisos" = las consultas que se repiten en cada pedido para saber quien es y si puede entrar: el token, la
  persona, sus roles, su registro y baneo, que el evento exista, que este inscrita, el modulo, su rol y etiquetas, su id.
- "Del total" = su parte de la suma de todas las pantallas abiertas una vez (las escrituras van aparte).
- Datos y scripts: `mediciones/trabajo-por-persona-2026-12-21/` (`analiza.cjs` arma esta tabla).

## Lo que muestra

1. **El 74 % de todas las consultas es identidad y permisos** (2.898 de 3.914). Lo que la persona vino a ver es la cuarta parte.
   En speakers, documentos y sponsors de la app el dato ya viene de la cache y las 9 consultas son todas de identidad.
2. **Una pantalla de la webapp, abierta por alguien sin nada guardado, hace 10 a 22 pedidos y unas 111 consultas**; en la app,
   3 pedidos y 30 consultas. Por eso la webapp le cuesta a la API varias veces lo que la app.
3. **La misma persona en su segunda pantalla de la webapp hace 4 a 6 pedidos** (home 22, agenda 5, speakers 4, social 5,
   perfil 6): la webapp guarda por persona 30-60 s. Pero guarda en la memoria de cada proceso, con un tope de 5.000 entradas
   y unas 7 por persona. Con el balanceador repartiendo a cada persona entre todos los procesos, cada uno necesitaria ~35.000
   entradas para 5.000 personas: por cuenta (no medido con carga), con miles de personas casi toda pantalla sale "en frio".
   Es la explicacion mas probable de la prueba 1.
4. **Home es la pantalla mas cara** (22 pedidos, 194 consultas, 117 ms de procesador): todo lo de la pantalla, el marco
   comun (sesion, evento, anuncios, documentos, solicitudes, modulos, paginas) y la precarga de agenda, social y speakers.
5. **Registrarse cuesta 280 ms de procesador** (la clave), 6 veces lo que cualquier pantalla; votar una encuesta 45 ms y 32
   consultas, con dos transacciones y un bloqueo de fila.
6. **Lo que se repite solo:** la app con la pestaña Mi QR montada pide el QR cada 50 s aunque no se vea (72 pedidos por hora
   por persona: con 5.000, ~100 pedidos por segundo constantes); Social pide sus 4 listas en cada enfoque; al volver al frente
   la app pide 8 cosas; cada reconexion del tiempo real, 4. El panel pide `/me` 2 a 4 veces por pantalla.

## La tabla, de la mas cara a la mas barata

| # | Pantalla | Donde | Pedidos a la API | Consultas a la base | De esas, identidad y permisos | Procesador de la Api (ms) | Tiempo de la base (ms) | Del total |
|---|---|---|---|---|---|---|---|---|
| 1 | /es/home | webapp | 22 | 194 | 150 (77 %) | 117 | 30 | 5.0 % |
| 2 | /es/session-stream/240 | webapp | 16 | 138 | 104 (75 %) | 64 | 19 | 3.5 % |
|  | falta costo: /api/v1/sessions/240/poll/active |||||||
| 3 | /es/attendee/1 | webapp | 15 | 138 | 102 (74 %) | 68 | 20 | 3.5 % |
| 4 | /es/networking | webapp | 15 | 134 | 102 (76 %) | 70 | 20 | 3.4 % |
| 5 | /es/desafio | webapp | 15 | 132 | 102 (77 %) | 72 | 19 | 3.4 % |
| 6 | /es/sponsor/1 | webapp | 16 | 124 | 94 (76 %) | 62 | 17 | 3.2 % |
|  | falta costo: /api/v1/events/1/sponsors/1/view, /api/v1/events/1/visit-stand/1 |||||||
| 7 | Mission Control (abrir) | mission control | 11 | 120 | 82 (68 %) | 49 | 17 | 3.1 % |
| 8 | Arranque de la app (en frio) | app | 13 | 119 | 92 (77 %) | 112 | 20 | 3.0 % |
| 9 | /es/sponsors | webapp | 13 | 117 | 96 (82 %) | 66 | 17 | 3.0 % |
| 10 | /es/perfil | webapp | 13 | 113 | 90 (80 %) | 66 | 16 | 2.9 % |
| 11 | /es/mi-agenda | webapp | 12 | 109 | 85 (78 %) | 56 | 15 | 2.8 % |
| 12 | /es/paginas/1 | webapp | 12 | 109 | 88 (81 %) | 56 | 14 | 2.8 % |
| 13 | /es/live | webapp | 12 | 108 | 87 (81 %) | 58 | 15 | 2.8 % |
| 14 | /es/faq | webapp | 12 | 103 | 87 (84 %) | 53 | 14 | 2.6 % |
| 15 | /es/speakers | webapp | 11 | 100 | 80 (80 %) | 53 | 13 | 2.6 % |
| 16 | /es/about | webapp | 11 | 100 | 77 (77 %) | 58 | 13 | 2.6 % |
| 17 | /es/agenda | webapp | 11 | 98 | 75 (77 %) | 53 | 13 | 2.5 % |
| 18 | /es/social | webapp | 11 | 98 | 75 (77 %) | 53 | 13 | 2.5 % |
| 19 | /es/mi-qr | webapp | 12 | 98 | 80 (82 %) | 61 | 15 | 2.5 % |
| 20 | /es/paginas | webapp | 11 | 98 | 78 (80 %) | 53 | 13 | 2.5 % |
| 21 | /es/soporte | webapp | 11 | 96 | 76 (79 %) | 51 | 13 | 2.5 % |
| 22 | /es/speaker/19 | webapp | 11 | 95 | 70 (74 %) | 52 | 13 | 2.4 % |
| 23 | /es/encuestas | webapp | 10 | 92 | 75 (82 %) | 54 | 13 | 2.4 % |
| 24 | /es/session/240 | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 25 | /es/anuncios | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 26 | /es/documentos | webapp | 10 | 89 | 70 (79 %) | 50 | 12 | 2.3 % |
| 27 | Volver la app al frente (lo que vencio) | app | 8 | 70 | 54 (77 %) | 72 | 12 | 1.8 % |
| 28 | /admin | panel | 7 | 50 | 24 (48 %) | 23 | 6 | 1.3 % |
| 29 | Desafio / ranking | app | 6 | 48 | 36 (75 %) | 38 | 9 | 1.2 % |
| 30 | /admin/eventos/1/agenda | panel | 6 | 44 | 22 (50 %) | 19 | 5 | 1.1 % |
| 31 | Reconexion del tiempo real | app | 4 | 42 | 35 (83 %) | 35 | 7 | 1.1 % |
| 32 | Networking | app | 5 | 42 | 28 (67 %) | 22 | 8 | 1.1 % |
| 33 | /admin/eventos/1/asistentes | panel | 6 | 41 | 22 (54 %) | 16 | 5 | 1.0 % |
| 34 | /admin/eventos/1/sponsors | panel | 6 | 40 | 22 (55 %) | 15 | 5 | 1.0 % |
| 35 | Sesion en vivo | app | 4 | 40 | 29 (73 %) | 12 | 5 | 1.0 % |
| 36 | Perfil | app | 5 | 39 | 31 (79 %) | 25 | 6 | 1.0 % |
| 37 | /admin/eventos/1 | panel | 5 | 38 | 18 (47 %) | 17 | 4 | 1.0 % |
| 38 | /admin/eventos/1/identidad | panel | 6 | 38 | 21 (55 %) | 15 | 4 | 1.0 % |
| 39 | Social (cada vez que se enfoca) | app | 4 | 37 | 30 (81 %) | 13 | 5 | 0.9 % |
|  | falta costo: /api/v1/events/1/photos/contest |||||||
| 40 | /admin/eventos/1/social | panel | 5 | 35 | 18 (51 %) | 16 | 4 | 0.9 % |
| 41 | /admin/eventos/1/modulos | panel | 5 | 34 | 18 (53 %) | 15 | 4 | 0.9 % |
| 42 | /admin/eventos/1/anuncios | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 43 | /admin/eventos/1/gamificacion | panel | 5 | 33 | 18 (55 %) | 16 | 4 | 0.8 % |
| 44 | /admin/eventos/1/speakers | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 45 | /admin/eventos/1/entrada | panel | 5 | 33 | 18 (55 %) | 15 | 4 | 0.8 % |
| 46 | /admin/eventos/1/encuestas | panel | 5 | 33 | 18 (55 %) | 12 | 4 | 0.8 % |
| 47 | /admin/eventos/1/soporte | panel | 5 | 33 | 18 (55 %) | 16 | 4 | 0.8 % |
| 48 | /admin/eventos/1/staff | panel | 5 | 33 | 19 (58 %) | 15 | 4 | 0.8 % |
| 49 | Votar una encuesta | escritura | 1 | 32 | 5 (16 %) | 45 | 11 | aparte |
| 50 | Registrarse en la landing | escritura | 1 | 31 | 1 (3 %) | 280 | 11 | aparte |
| 51 | Mi agenda (cada vez que se enfoca) | app | 2 | 20 | 17 (85 %) | 14 | 4 | 0.5 % |
| 52 | Mi QR (abrir) | app | 3 | 19 | 15 (79 %) | 14 | 4 | 0.5 % |
| 53 | Speaker | app | 2 | 18 | 16 (89 %) | 6 | 6 | 0.5 % |
| 54 | FAQ | app | 2 | 13 | 12 (92 %) | 2 | 2 | 0.3 % |
| 55 | Encuestas | app | 1 | 13 | 10 (77 %) | 6 | 2 | 0.3 % |
| 56 | Perfil de otra persona | app | 1 | 13 | 4 (31 %) | 2 | 2 | 0.3 % |
| 57 | Sponsors | app | 1 | 11 | 9 (82 %) | 6 | 2 | 0.3 % |
| 58 | Speakers | app | 1 | 9 | 9 (100 %) | 8 | 1 | 0.2 % |
| 59 | Documentos | app | 1 | 9 | 9 (100 %) | 6 | 1 | 0.2 % |
| 60 | /es/e/summit-empresarial-2026 | webapp publica | 2 | 7 | 0 (0 %) | 5 | 1 | 0.2 % |
| 61 | Mi QR (cada 50 s, montada aunque no se vea) | app | 1 | 7 | 5 (71 %) | 7 | 2 | 0.2 % |
| 62 | Onboarding (antes de entrar) | app | 2 | 5 | 0 (0 %) | 6 | 1 | 0.1 % |
| 63 | /es/login | webapp publica | 1 | 1 | 0 (0 %) | 2 | 0 | 0.0 % |

Sin costo medido (aparecen en la tabla como "falta costo"): `poll/active` de la webapp (404 con esta sesion), las dos
escrituras de abrir un sponsor y el concurso de fotos (modulo apagado en el demo). Las pantallas de la app con el mismo
pedido de la webapp usan la sesion 240.

---

## Despues de las correcciones 1 a 4 (2026-12-21, medido en local)

Misma medicion que arriba (mismas pantallas, mismas personas de prueba, C# en Release como en produccion), con:

1. **Identidad guardada en la Api** (`IdentidadGuardada`, 30 s, borrado al instante por Valkey; C# `d0ff97c`, prueba guardiana
   `96e8b09`).
2. **Memoria compartida de la webapp en Valkey** (`lib/memoriaCompartida.ts`: sesion, marco y modulo abierto por la huella del
   token, con el mismo aviso de identidad).
3. **Pedidos que se repetian solos** (app): el QR solo con la pestana a la vista, Social y Mi agenda solo lo vencido al volver,
   las salas del staff solo con Inicio a la vista.
4. **Inicio y Sesion en vivo**: Inicio en una sola tanda y "lo mio" con una ventana de 10 ms (Inicio y Sesion en vivo pasan de 3 a
   2 pedidos de `/mine`); Sesion en vivo toma el asistente y el rol de la sesion ya guardada.

Datos y scripts: `mediciones/trabajo-por-persona-2026-12-21/despues-correcciones-1-a-4/` (`comparacion.md` es la tabla entera).

### Lo que cambio

| | Antes | Ahora |
|---|---|---|
| Consultas a la base, todas las pantallas abiertas una vez | 3.914 | **1.548** (-60 %) |
| De esas, identidad y permisos | 2.898 (74 %) | **606** (39 %; el panel y Mission Control son 342: su acceso no se toco) |
| Identidad por pedido del asistente | 7 a 9 | **0,36** (lo que queda: la primera vez de cada token cada 30 s y 3 ayudantes) |
| Consultas por pantalla de la webapp (en frio) | 111 | **30** |
| Consultas por pantalla de la app | 30 | **9** |
| Pedidos por pantalla de la webapp (en frio) | 12,6 | **11,4** |
| Inicio en frio | 22 pedidos, 194 consultas | **16 pedidos, 43 consultas** |
| Segunda pantalla con la persona saltando entre dos procesos | 11,3 pedidos (control sin la memoria compartida) | **5,8** |
| El QR de la app con la pestana montada y otra a la vista | 72 pedidos por hora por persona | **0** |
| Valkey con 6 personas recorriendo (base 3) | — | 120 claves, 2,9 MB en total de la base |

Lo que no cambio y por que: el **panel** (37 consultas por pantalla) usa otro acceso (`TokenDelStaff`) y no se toco; **Mission
Control** se midio con el costo de antes en sus rutas del operador; las **escrituras** (votar 32 consultas y 45 ms, registrarse
31 y 280 ms) son las correcciones 5 y 6. Las variaciones de 1 a 3 pedidos en algunas pantallas (ficha del evento, agenda y
speakers compartidos) son de lo guardado por evento en cada proceso (vence cada 60 s), no de las correcciones.

### Las 15 mas caras, antes y ahora

| # | Pantalla | Donde | Pedidos antes | Pedidos ahora | Consultas antes | Consultas ahora | Identidad antes | Identidad ahora | Del total antes | Del total ahora |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Mission Control (abrir) | mission control | 11 | 11 | 120 | 95 | 82 | 56 | 3.1 % | 6.1 % |
| 2 | /es/session-stream/240 | webapp | 16 | 18 | 138 | 54 | 104 | 18 | 3.5 % | 3.5 % |
| 3 | /admin | panel | 7 | 7 | 50 | 50 | 24 | 24 | 1.3 % | 3.2 % |
| 4 | /admin/eventos/1/agenda | panel | 6 | 6 | 44 | 44 | 22 | 22 | 1.1 % | 2.8 % |
| 5 | /es/home | webapp | 22 | 16 | 194 | 43 | 150 | 13 | 5.0 % | 2.8 % |
| 6 | /admin/eventos/1/asistentes | panel | 6 | 6 | 41 | 41 | 22 | 22 | 1.0 % | 2.6 % |
| 7 | Arranque de la app (en frio) | app | 13 | 13 | 119 | 40 | 92 | 10 | 3.0 % | 2.6 % |
| 8 | /admin/eventos/1/sponsors | panel | 6 | 6 | 40 | 40 | 22 | 22 | 1.0 % | 2.6 % |
| 9 | /es/attendee/1 | webapp | 15 | 13 | 138 | 38 | 102 | 8 | 3.5 % | 2.5 % |
| 10 | /admin/eventos/1 | panel | 5 | 5 | 38 | 38 | 18 | 18 | 1.0 % | 2.5 % |
| 11 | /admin/eventos/1/identidad | panel | 6 | 6 | 38 | 38 | 21 | 21 | 1.0 % | 2.5 % |
| 12 | /es/desafio | webapp | 15 | 15 | 132 | 37 | 102 | 9 | 3.4 % | 2.4 % |
| 13 | /es/networking | webapp | 15 | 13 | 134 | 35 | 102 | 8 | 3.4 % | 2.3 % |
| 14 | /admin/eventos/1/social | panel | 5 | 5 | 35 | 35 | 18 | 18 | 0.9 % | 2.3 % |
| 15 | /admin/eventos/1/modulos | panel | 5 | 5 | 34 | 34 | 18 | 18 | 0.9 % | 2.2 % |
| aparte | Votar una encuesta | escritura | 1 | 1 | 32 | 32 | 5 | 5 | — | — |
| aparte | Registrarse en la landing | escritura | 1 | 1 | 31 | 31 | 1 | 1 | — | — |
| | **Total (todas las pantallas una vez)** | | 463 | 434 | **3914** | **1548** | **2898** | **606** | | |

### Identidad a 5 minutos y memoria de Valkey (2026-12-21, medido en local)

- **Recorrido realista de 10 minutos** (30 personas, una pantalla de la app cada 20 a 40 s, 2.234 pedidos): identidad por pedido
  **2,25 con 30 s y 0,61 con 5 minutos** (-73 %); consultas por pedido 4,75 a 2,77. El 0,36 de arriba salio de una medicion
  densa (cada persona repetia en segundos) y no es comparable. Con 5 minutos, si un proceso pierde Valkey vacia lo guardado y no
  guarda nada hasta reconectar (`IdentidadSinValkeyTest`).
- **Valkey:** 10 personas recien recorridas, 100 claves y 104.487 bytes (suma de `MEMORY USAGE`): **~10,4 KB por persona**, ~52 MB
  para 5.000 y ~209 MB para 20.000. El 2,9 MB que se dio antes era el `used_memory` de todo Valkey (todas las bases), no de esta
  memoria. Con `noeviction`, al llenarse fallan tambien las escrituras sin vencimiento; con `volatile-lru` se bota primero esta
  memoria. El tiempo real (`PUBLISH`) funciona en los dos casos.
