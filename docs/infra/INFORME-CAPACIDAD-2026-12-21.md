# Informe de capacidad: montaje A y aceptacion de 5.000 (2026-12-20 y 2026-12-21)

Todo lo que se monto, se midio y se rompio en las dos noches, comparado con PHP, y lo que hay que corregir. Escrito el
2026-12-21 desde los registros del repo y los datos crudos. Donde un numero es estimado y no medido, se dice.

Fuentes: `STACK-PRODUCCION.md` 3.5 a 3.9, `ACEPTACION-5000.md`, `mediciones/aceptacion-5000-2026-12-21/aceptacion.md`,
`aceptacion/CORRECCIONES-5000.md`, `living/BUG-LOG.md` (BUG-650 a BUG-674), y para PHP `INFORME-STRESS-2026-08-01.md`,
`DIAGNOSTICO-2026-08-02.md`, `STACK-PRODUCCION.md` 3.1 y `MEDICION-PHP-VS-CSHARP.md`. Datos crudos (1,9 GB) en
`C:\Users\Kasproduction\eventos-mediciones-crudas\aceptacion-5000-2026-12-21\`.

---

## 1. Lo importante en diez lineas

1. **Hasta 2.000 personas navegando a la vez, C# funciona bien** con un combo de ~16 USD por dia. Con 1.000 y un nodo
   apagado a proposito nadie lo nota (p50 190-280 ms).
2. **Con 5.000 navegando por la webapp no funciona**: mas de la mitad de las pantallas no cargan en 10 s. Se probo tres
   veces y las tres fallo.
3. **Agrandar la base no lo arreglo.** MySQL paso de 2 a 8 vCPU: la base bajo del 93 % al 45 %, pero las pantallas siguieron
   cortandose a los 10 s porque el cuello paso a las API (83-92 %). Los fallos bajaron de 100 % a 61 %, no a cero.
4. **El problema es el trabajo por pedido, no el tamaño de las maquinas.** Con 5.000 por la API directa (como la app) las
   mismas 2 API aguantaron ~174 pantallas por segundo con p50 21 ms; por la webapp, ~130 pantallas por segundo las
   saturan. Una pantalla de la webapp le cuesta a la API varias veces lo que una de la app, y cada pedido gasta ~5
   consultas solo en saber quien es la persona.
5. **El tiempo real ya aguanta 5.000**: avisos a 4.998 personas en 0,3 s, un nodo de sockets caido y todos de vuelta en 4 s.
6. **Push a 5.000 en 78 s y check-in en 4 puertas con p95 151 ms**: pasan.
7. **Lo que se rompe con miles a la vez sobre lo mismo**: votar una encuesta (deadlocks), registrarse (0,8 s de CPU por
   persona dentro de una transaccion), el chat de una sala de 5.000 (mensajes con minutos de atraso) y la landing.
8. **Un auditorio en el mismo Wi-Fi se queda afuera** despues de 600 enlaces por hora: es un limite por red copiado de PHP.
9. **Contra PHP:** el mismo combo paso de 300 a 1.000-2.000 activos, una API caida paso de 8-10 s a 170-190 ms, y C# gasta
   ~7 veces menos CPU por pedido. **Pero C# copio de PHP el mismo diseño por pedido** (identidad sin guardar, votos con
   bloqueo, registro con la clave dentro de la transaccion), y eso es lo que rompe con 5.000. El registro es mas lento en C#
   que en PHP.
10. **Sigue:** corregir el trabajo por pedido (C1 y C2 primero), medir en local cuanto baja, y la segunda vuelta con el mismo
    comando.

---

## 2. Que se monto

Todo en DigitalOcean nyc1, todo en C# (ni PHP ni Node), con la carga dentro de la red privada directo al balanceador (salvo la
prueba 11, por Cloudflare). Al final se destruyo todo y el inventario quedo en cero.

| Montaje | Cuando | Web | API | Sockets | Balanceador | MySQL | Valkey | Carga |
|---|---|---|---|---|---|---|---|---|
| A, dia | 2026-12-20 | 2 de 2 vCPU | 2 de 4 vCPU | 2 de 2 vCPU | nginx 2 vCPU | 1 vCPU con standby | 1 vCPU con standby | 1 maquina |
| A, noche | 2026-12-20/21 | 2 de 4 vCPU (antes 2 de 2) | 2 de 4 vCPU | 2 de 2 vCPU | nginx 2 vCPU | **2 vCPU** con standby | 1 vCPU con standby | 1 maquina |
| Aceptacion 5.000 | 2026-12-21 | **6 de 4 vCPU** | 2 de 4 vCPU | **2 de 4 vCPU** | nginx 2 vCPU, luego **4 vCPU** (K1) | 2 vCPU, luego **8 vCPU** | 1 vCPU con standby | 3 de 8 vCPU |

Lo que se cobro en diciembre a las 3:30 UTC del 21, con las dos noches: 38,09 USD. La aceptacion vino despues y no esta en esa
cifra.

---

## 3. Todas las pruebas, noche por noche

### 3.1 Montaje A, dia (2026-12-20)

| Prueba | Resultado | Pasa |
|---|---|---|
| 300 por la webapp, 10 min, 3 apagones (la misma de agosto con PHP) | p50 150-240 ms, p95 0,24-0,55 s; con una API sola 170-190 ms; 5.715 pantallas, 0 fallos | si |
| 1.000 por la webapp, 5 min | p50 285 ms, p95 0,7-1,6 s; 0 fallos; web al 65-71 % (solo despues de BUG-661: con un proceso de Node por nodo daba p50 3,5 s) | si |
| E1: 2.000 entrando en 2 min (API directa) | 2.000 de 2.000, 16.000 pedidos en 200, primera pantalla p95 1,2 s | si |
| E4: 1.000 en una sala, 100 escribiendo (~47 msg/s) | p95 173 ms, 0 errores; sockets al ~46 % | si |
| E4: 300 o 1.000 escribiendo (117-340 msg/s) | el chat se encola: 40 s a 4 min; sockets al 94 %; la navegacion sigue igual | no |
| E5: 90 fotos a R2 | 90 de 90 | si |
| 5.000 a la API, 10 min, MySQL 1 vCPU | 5.000 conectados, 77.579 pantallas, 0 errores, pero promedio 4,5 s: la base de 1 vCPU satura | no |
| auth-security | 5 de 5 | si |

### 3.2 Montaje A, noche (2026-12-20/21)

| Prueba | Resultado | Pasa |
|---|---|---|
| e7: 2.000 en tiempo real, se apaga un nodo de sockets | 1.000 desconectados, de vuelta solos en ~4,5 s, 0 colgados | si |
| e3: 2.000 conectados, cambia la agenda | todos con el dato en 0,14 s, 0 pedidos extra | si |
| Asistente baneado | no se conecta y la API le da 403 (el script esperaba otro codigo: BUG-664) | si |
| stress-full (k6, 2.400 usuarios, MySQL 1 vCPU) | 99,98 % bien, pero p50 4,2 s y p95 10 s: la base | no |
| 1.000 por la webapp con apagones, web de 2 vCPU | con web-1 apagada, p50 16-25 s: un web de 2 vCPU no absorbe a su pareja | no |
| 1.000 por la webapp con apagones, web de 4 vCPU | p50 191 ms, p95 1,8 s; con web-1 apagada p50 190-280 ms; la API caida no se nota | si |
| 1.000 por la webapp, primera pantalla repartida en 60 s | p50 150 ms, p95 246 ms desde el inicio (el medio minuto lento era el script) | si |
| E4 chat, sala de 1.000 | 100 escribiendo (~54 msg/s) p50 224 ms; 300 (~170 msg/s) y 1.000 se encolan 1-3 min; sockets de 2 vCPU al 80-99 % | hasta ~50 msg/s |
| **5.000 a la API, MySQL 2 vCPU** | **104.446 pantallas, p50 21 ms y p95 50-72 ms en el servidor, 0 de mas de 2 s** | si |
| 1.500 por la webapp | p50 160-180 ms, p95 0,3-0,9 s; web al ~53 % | si |
| 1.500 con apagones (web de 4 vCPU) | API caida no se nota; web-1 caida p50 12-19 s por ~3 min (web-2 sola al 98 %) | no: hacen falta 3 web |
| 2.000 por la webapp | p50 180-250 ms, p95 0,7-1,8 s; web al ~73 % (sin margen para una caida) | si, sin apagones |
| **3.000 por la webapp** | **se rompe: p50 8-11 s, p95 hasta 30 s; web al 87 %; techo ~70 pantallas por segundo con 2 web** | no |
| Landing | ~100 visitas por s con p50 0,26 s; 200 por s lenta (p50 17 s); 400 por s 29 % en 502 (BUG-673) | hasta 100/s |
| Registro | ~5 por s con p50 0,8 s; 10 por s al 100 % de CPU y 7 % de errores; 20 por s 30 % de errores; 500 a la vez: 357 errores (BUG-672) | hasta 5/s |
| Social | 498 posts a la vez en 2,4 s; 498 comentarios a un post sin perder ninguno (p95 6,3 s); muro leido por 1.000 a la vez p50 2,7 s; aprobar 500 en bloque 102 s (BUG-670) | si, salvo aprobar en bloque |
| Check-in | ingreso registrado, segundo escaneo rechazado bien; el primero tardo 2,8 s | si |
| Push programada de la webapp | de la programacion a la notificacion en menos de 1 min | si |

**Mission Control con 1.000 conectados y 100 escribiendo (~50 msg/s):** todo lo discreto llega a los 1.000 en menos de 1 s
(encuesta, ruleta, sorteo, trivia, Q&A, anclar y borrar en el chat, iniciar sesion, retrasar la agenda, contenido propio).
Lo lento son las escrituras de 1.000 a la vez sobre lo mismo: 1.000 votos a una encuesta dieron **503 errores por deadlock**
(BUG-666); respuestas de trivia p95 5-8,7 s; 999 votos a una pregunta p95 7 s; 999 calificaciones p95 7,7 s.

**Cambios desde el panel con 1.000 conectados:** nombre y hora de una sesion, anuncio, apagar y prender un modulo, banear,
color del evento y fases: a los 1.000 en 0,1-0,9 s. La pantalla de una sesion abierta no cambia el nombre ni la hora, y el
color no cambia hasta navegar (BUG-669).

### 3.3 Aceptacion de 5.000, primera vuelta (2026-12-21)

Criterios completos en `ACEPTACION-5000.md`. "Fallo" = 5xx, 429, corte o mas de 10 s sin respuesta.

| # | Prueba | Lo que paso | Pasa |
|---|---|---|---|
| 1 | Webapp con 5.000 activos, 10 min, apagones | Tres corridas, las tres con p50 y p95 de 10 s (cortadas) y ~130 pantallas por segundo de las ~170 pedidas. Detalle en la seccion 4 | no |
| 2 | Tiempo real con 5.000, 5 avisos del panel | 4.998 conectadas (2 no entraron, C11); sesion, anuncio, modulo y fase a 4.998 de 4.998 en 286-312 ms | si |
| 3 | Se cae un nodo de sockets con 5.000 | cayeron 1.871, todas de vuelta a los 4 s; el anuncio siguiente a 4.998 en 185 ms | si |
| 4 | Ingreso de 5.000 en 15 min desde una sola red | con el limite por red: de 3.161 entraron 599 y 2.562 recibieron 429 (C10). Sin el limite: 4.888 dentro (las 112 que faltan ya habian pedido 3 enlaces en la hora por corridas repetidas: tope por persona, correcto) | no (si sin el limite) |
| 5 | Interacciones de 5.000 en 10 s | encuesta 1.760 de 5.000 (500 y 502); trivia 4.929 de 5.000 (p95 3,1 s); votar una pregunta 3.507; calificar 2.509 (p95 30 s). "Encuesta cerrada" llego a 1.295 de 5.000 | no |
| 6 | Chat en una sala de 5.000 | 25 msg/s: p95 36 s; 50 msg/s: p95 72 s; 100 msg/s: p95 3,5 min; 200 msg/s: cada persona vio 479 de 14.245. Navegacion p50 2,5-3,2 s mientras tanto. Solo 3 avisos de limite a quien escribe | no |
| 7 | Landing, 200 por s, 2 min (dato) | 24.000 visitas, p50 72 ms, p95 841 ms; web al 98 % en picos | dato |
| 8 | Registro, 20 por s y 500 de golpe (dato) | 20 por s: p50 18 s, 1.116 de 2.400 en 500; 500 a la vez: 264 en 500; API al 100 % | dato |
| 9 | Push a 5.000 | 4.998 suscritas (2 rechazadas con 403, sin acceso), las 4.998 lo recibieron, la ultima a los 78 s | si |
| 10 | Check-in en 4 puertas | 899 escaneos a 1,4 y 4 por s: 899 bien, p50 113 ms, p95 151 ms, 0 dobles; 100 re-escaneos rechazados (409). Solo funciono con el staff pasado a admin (C12) | si |
| 11 | Por Cloudflare, 500 y 500 | 4.004 pantallas, p50 142 ms, p95 229 ms, 0 fallos, 0 bloqueos de Cloudflare; aviso a 500 de 500 en 319 ms | si |
| 12 | Conjunta, 15 min (5.000, chat, encuesta, trivia, check-in, apagones, Descargar todo) | en marcha: 155 pantallas por s, p50 971 ms, p95 9,9 s, 24.541 fallos; con nodos caidos p50 6,8 s; encuesta y trivia 0 aceptados (C15); chat p95 6,5 min; check-in 0 de 899; Descargar todo arranco bien | no |
| 13 | Fase de registro en un droplet de 2 vCPU | landing a 5 por s: p50 18 s, 503 de 1.500 en 404; registro a 1,7 por s: p50 37 s, 127 de 501 en 500; CPU al 100 % y la base chica al 11 % | no |

**Pasan 5 de 13 (2, 3, 9, 10 y 11); la 4 pasa sin el limite por red; 7 y 8 son dato.**

---

## 4. Por que agrandar las maquinas no arregla el problema

### 4.1 La prueba 1 tres veces, con el procesador promedio de la ventana "ya en marcha"

La tabla de `aceptacion.md` da el procesador **maximo de un instante** de cada rol, y los registros de la noche cubren mucho
mas que la prueba (por ejemplo, "web 99 %" en la prueba 2, que no tocaba la webapp, es un pico: el promedio de los web en esa
prueba fue 14-21 %). Recalculado aqui sobre los datos crudos, **solo dentro de los 3 minutos "ya en marcha"** de cada corrida:

| Corrida | MySQL | API (las 2) | Web (las 6) | Balanceador | Pantallas por s | p50 | Fallos |
|---|---|---|---|---|---|---|---|
| 1a: la webapp llamaba a la API por Cloudflare (K3) | 96 % (max) | 98 % (max) | 100 % (max) | 100 % (max) | 129,7 | 10 s | 23.336 de 23.347 |
| 2a: MySQL de 2 vCPU, ya con K3 | **93 %** | 74 % y 84 % | 35-47 % | 27 % | 126,9 | 10 s | 22.854 de 22.854 |
| 3a: **MySQL de 8 vCPU** | **45 %** | **92 % y 83 %** | 49-78 % | 29 % | 135,0 | 10 s | 14.932 de 24.310 |

Lectura:

- Con la base de 2 vCPU, el cuello es la base (93 % sostenido).
- Con 4 veces mas base, la base queda con medio procesador libre y el cuello pasa a las API. Los fallos bajan del 100 % al
  61 %, pero el p50 sigue en 10 s. Mas base sola no alcanza; mas API sola tampoco va a alcanzar, porque cada pedido de mas
  que entra vuelve a cargar la base.
- Los web no estan llenos en promedio (35-78 %), pero estan desparejos: web-2 y web-5 al 73-78 % y los demas al 49-56 %. A
  revisar el reparto del balanceador.

### 4.2 La comparacion que muestra el problema de fondo

| | Por la API directa (como la app) | Por la webapp |
|---|---|---|
| Medido | 5.000 personas, 10 min, la noche anterior | 5.000 personas, 10 min, la aceptacion |
| Pantallas por segundo | ~174 (104.446 en 10 min) | ~130 de ~170 pedidas |
| API | 2 de 4 vCPU, sin saturar | 2 de 4 vCPU, al 83-92 % |
| MySQL | 2 vCPU | 2 vCPU al 93 % / 8 vCPU al 45 % |
| Resultado | p50 21 ms, 0 de mas de 2 s | p50 10 s, 61-100 % fallan |

Las mismas dos API con la misma base atienden mas pantallas de la app que de la webapp, y con 20 ms en vez de 10 s. **Una
pantalla de la webapp le pide a la API mucho mas que una de la app.** Cuantas veces exactamente no esta medido: es lo primero
que hay que contar (seccion 7, paso 1). Lo que si se vio en la base:

- **Identidad por pedido (C1):** cada pedido a la API hace ~5 consultas solo para saber quien es (token, persona, roles,
  evento, si esta activo). En la corrida fueron mas de un millon de cada una. Nada lo guarda entre pedidos.
- **Ranking (C2):** el del Desafio se calcula de cero en cada visita (38-84 ms y miles de filas por consulta).

Por eso agrandar no basta: cada persona de mas multiplica las consultas fijas de cada pedido por las veces que la webapp
llama a la API por pantalla. Guardar la identidad 30-60 s y el ranking unos segundos quita la mayor parte de esas
consultas, en todos los tamaños de combo. Agrandar la base queda como seguro para el dia del evento (lo decidiste el
2026-12-21), no como solucion.

### 4.3 Lo mismo en las demas pruebas que fallaron

| Prueba | Lo que gasta | Agrandar ayuda? | Arreglo de fondo |
|---|---|---|---|
| Votar una encuesta (5, 12) | transaccion con `FOR UPDATE`, borrar e insertar; los votos se bloquean entre si y MySQL mata uno sin reintentarlo (BUG-666) | no: los deadlocks salen igual con una base grande (con 1.000 votos ya salian 503 errores) | reintentar ante deadlock y quitar los bloqueos de rango (C3) |
| Registro (8, 13) | argon2id de 64 MB, ~0,8 s de CPU, calculado **dentro** de la transaccion abierta (BUG-672) | poco: cada vCPU da ~0,6 registros por s | clave fuera de la transaccion, en cola con tope, libreria nativa (C4) |
| Landing (7, 13) | Next arma la pagina en cada visita, igual para todos (BUG-673) | lineal y caro | guardarla 60 s (C5) |
| Chat de 5.000 (6, 12) | cada mensaje se manda a 5.000 conexiones: a 50 msg/s son 250.000 entregas por s; sockets al 98 % | si, mas nodos de sockets ayudan, pero 200 msg/s pide 8 veces mas | tope por sala con aviso de espera, y agrupar mensajes (C13) |
| Avisos por cada voto (Mission Control) | un `poll:updated` por voto y el ranking avisado a todos con cada punto (BUG-667) | no | agrupar a 1-2 por s, ranking solo a Pulse (C8) |
| Ingreso desde un Wi-Fi (4) | limite de 600 por hora por red | no tiene que ver con capacidad | limitar por correo y subir mucho el de red (C10) |

---

## 5. Contra PHP

Las cifras de PHP salen de tres mediciones distintas: un droplet unico de 4 vCPU (2026-08-01 y 02), el Nivel 1 con el mismo
combo que el montaje A (2026-08-17/18) y el MSI con los dos en la misma maquina (2026-10-25). **PHP nunca se midio con 5.000
por la webapp ni con la bateria de aceptacion.** Donde la infraestructura no es la misma, se dice.

### 5.1 Lo que se puede comparar uno a uno

| Que | PHP | C# | Misma infraestructura |
|---|---|---|---|
| 300 por la webapp con 3 apagones | p50 300-420 ms, p95 0,7-2,2 s | p50 150-240 ms, p95 0,24-0,55 s | si (Nivel 1) |
| Una API caida con 300 | p50 8-10 s (la otra API de 2 vCPU a carga 18-25) | p50 170-190 ms | si, salvo que PHP tenia API de 2 vCPU |
| Activos por la webapp con 2 API de 4 vCPU | ~300 | 1.000 con apagones, 2.000 sin apagones | si |
| CPU de la API por pedido (`/auth/me`) | 36,1 ms | 5,3 ms (7 veces menos) | si (MSI) |
| CPU de MySQL por pedido (`/auth/me`) | 8,4 ms | 5,1 ms | si (MSI) |
| 400 pedidos por s sostenidos (`/auth/me`) | p95 6,2 s, 8.103 pedidos sin atender | p95 5,8 ms, todos atendidos | si (MSI) |

### 5.2 Lo que se compara con salvedades

| Que | PHP | C# | Salvedad |
|---|---|---|---|
| Techo de la API | ~70 pedidos por s en un droplet de 4 vCPU con todo adentro | 5.000 personas a ~174 pantallas por s, p50 21 ms, con 2 API de 4 vCPU y la base aparte | PHP en un solo droplet; C# repartido |
| 5.000 navegando | "no": CPU al 100 % y respuestas de 50 s (droplet unico) | por la API, si; por la webapp, no (p50 10 s) | distinta infraestructura |
| Conexiones de tiempo real | 1.000 de 1.000; 2.500 dio 59 %; despues del arreglo, 5.000 sin fallos | 4.998 de 5.000; avisos en 0,3 s | PHP con Node y Socket.IO en un droplet |
| Se cae un nodo de tiempo real | todos de vuelta en ~11 s | todos de vuelta en 4-4,5 s | distinta infraestructura |
| La agenda cambia (e3) | 0,20 s con 1.000 | 0,14 s con 2.000 | — |
| Chat en una sala | 200 en la sala, 40 escribiendo, bien | 1.000 en la sala a ~50 msg/s bien; 5.000 en la sala no (p95 36 s a 25 msg/s) | PHP nunca se probo con 5.000 en una sala |
| Registro | argon2id con la libreria nativa de PHP (~340 ms segun el comentario del codigo, no medido con carga) | ~0,8 s de CPU por registro medido | **C# es mas lento aqui**: la libreria administrada de .NET es mas lenta que la nativa |

### 5.3 Lo que C# heredo de PHP

La regla de la migracion fue "identico a PHP" donde consumen la webapp, la app o el kiosko. Por eso C# trae el mismo diseño
por pedido que PHP, y es ese diseño el que rompe con 5.000:

- La identidad se resuelve consultando la base en cada pedido (Sanctum en PHP hacia lo mismo; no esta medido en PHP con carga).
- El voto de la encuesta con bloqueo de fila y borrar e insertar (el deadlock con 1.000 votos salio en C#; PHP no se midio).
- La contraseña al azar del registro calculada dentro de la transaccion.
- El limite de 600 por hora por red para enlaces, registro y verificacion.
- Un aviso de tiempo real por cada voto y por cada cambio de puntos.
- El ranking calculado de cero en cada visita (en agosto ya fallo con `only_full_group_by` con miles de personas).

C# lo hace todo mas rapido (7 veces menos CPU por pedido), y por eso llega a 2.000 donde PHP llegaba a 300. Con 5.000 el
costo fijo de cada pedido vuelve a mandar. Estos cambios ya no son "identico a PHP": tocan como responde la API bajo carga,
no lo que responde, y no cambian lo que ven la webapp, la app ni el kiosko.

---

## 6. Los problemas que tenemos

### 6.1 De producto (bloquean vender un evento de 5.000)

| # | Que ve la persona | Causa | Tamaño | BUG |
|---|---|---|---|---|
| C1 | Con 5.000 en la webapp las pantallas tardan mas de 10 s o no cargan | ~5 consultas por pedido para saber quien es, sin guardar; la webapp llama varias veces a la API por pantalla | media | (nuevo) |
| C2 | El ranking del Desafio tarda y carga la base | se calcula de cero en cada visita | corta | (nuevo) |
| C3 | Encuesta con miles votando: la mayoria ve un error y su voto no cuenta | deadlocks sin reintento | media | BUG-666 |
| C14 | Votar una pregunta y calificar con 5.000: entran 3.507 y 2.509 | base y API saturadas (C1) | se mide despues de C1 | — |
| C13 | Chat de una sala de 5.000: mensajes con minutos de atraso y sin aviso a quien escribe | envio a 5.000 por mensaje, sin tope por sala | media a larga | — |
| C10 | Un auditorio en el mismo Wi-Fi: despues de 600, nadie mas recibe su enlace (429) | limite por red de `Limitador.cs`, copiado de PHP | corta | — |
| C12 | El staff de puerta no puede escanear (403) | `/api/v1/checkin` solo deja a admin, admin_content y vendedor | corta (confirmar contra PHP y la app) | — |
| C4 | Registrarse falla con rafagas (mas de 5 por s) | argon2id dentro de la transaccion | corta | BUG-672 |
| C5 | La landing se pone lenta con mas de 100 visitas por s | la pagina se arma en cada visita | corta | BUG-673 |
| C15 | En la conjunta, encuesta y trivia dieron 0 aceptados | sin aclarar: la sobrecarga o el script | corta (investigar) | — |

### 6.2 De producto (no bloquean, pero se ven)

| # | Que | BUG |
|---|---|---|
| C6 | Aprobar 500 posts del muro en bloque tarda 102 s | BUG-670 |
| C7 | La sesion abierta no cambia el nombre ni la hora, y el color no cambia sin navegar | BUG-669 |
| C8 | La tarjeta de la encuesta parpadea en Mission Control con cada voto | BUG-667 |
| C9 | Mission Control dice "Socket.IO" | BUG-674 |
| C11 | 2 de 5.000 conexiones al tiempo real nunca entraron | sin investigar |
| — | Custom de Mission Control con la direccion normal de YouTube sale roto | BUG-668 |
| — | Mission Control no abre en un evento sin un asistente admin | BUG-665 |
| — | Con una sesion vencida la webapp dice "Algo salio mal" en vez de pedir iniciar sesion | BUG-663 |
| — | Un asistente baneado ve un error 500 en vez de "acceso suspendido" | BUG-662 |
| — | En la app, la sesion en vivo sin transmision abre "Gracias por responder" | BUG-660 |
| — | Con un token rechazado la app queda en bucle conectando el tiempo real | BUG-657 |
| — | La app muestra pastillas y cifras inventadas en la bienvenida | BUG-655 |

### 6.3 De configuracion (hecho a mano en el montaje, falta en `deploy.sh`)

| # | Que | Estado |
|---|---|---|
| K1 | Balanceador de 4 vCPU, `worker_connections 65535`, `worker_rlimit_nofile 262144`, `multi_accept on` | falta |
| K2 | `listen 443 ssl http2 backlog=65535` (BUG-671) | hecho en `lb-nginx.conf` |
| K3 | En los nodos web, `api.dominio` a la IP privada del balanceador y `NODE_EXTRA_CA_CERTS` (sin esto cada pantalla pasaba por Cloudflare) | falta |
| K4 | Lo mismo en API y sockets para llamar al tiempo real | falta |
| K5 | Documentar los valores validos de `Correo__Seguridad` | falta |
| — | La webapp en 2 procesos por nodo (BUG-661), IP real detras del balanceador (BUG-652), compilar una vez (BUG-653), tope de conexiones de MySQL repartido (BUG-659) | hechos en el montaje; revisar que esten todos en `deploy.sh` |

### 6.4 De la medicion

- La columna "procesador maximo" de `aceptacion.md` es un pico de un instante y los registros cubren mas que la prueba: la
  bateria tiene que dar el promedio de la ventana medida (como la tabla de la seccion 4.1).
- Los scripts de carga corregidos en la maquina de carga (BUG-664) no estan todos en el repo.
- Lo corregido en la noche (finales de linea de Windows, la hora del lanzamiento, el `scope` de la encuesta, el QR que cambia
  cada minuto, la suscripcion de push, ANSI_QUOTES) esta en `ACEPTACION-5000.md`, "Lo que se aprendio".

### 6.5 Lo que no es codigo y tambien bloquea

| # | Que | Por que |
|---|---|---|
| N1 | Ritmo de correo de Resend: 2 por s con el plan actual | 5.000 enlaces de entrada tardan 42 min |
| N2 | El balanceador es un nginx unico | si se cae, se cae todo; el de Cloudflare con chequeo de salud lo evita (~25-40 USD al mes) |
| N3 | La app en iPhone | nunca se probo |

---

## 7. Plan de correcciones

En local primero, cada una con su prueba roja y su control. La segunda vuelta en el servidor solo cuando lo de local muestre
que bajo el trabajo por pedido.

1. **Contar antes de codear.** En local, cuantos pedidos a la API hace cada pantalla de la webapp (inicio, agenda, sesion,
   social, desafio, perfil) y cuantas consultas a la base hace cada pedido. Eso da el numero que tiene que bajar y explica
   la diferencia entre la app y la webapp.
2. **C1:** guardar la identidad del token 30-60 s (en memoria con aviso de borrado por Valkey, para que un baneo o un cambio
   de rol se note al instante). Medir otra vez las consultas por pedido.
3. **C2:** el ranking guardado unos segundos o mantenido al sumar puntos.
4. **Si el paso 1 lo muestra:** que la webapp no repita pedidos por pantalla (por ejemplo `/auth/me` en cada render).
5. **C3:** reintentar el voto ante deadlock y quitar el bloqueo de rango; control: 1.000 votos a la vez en el MSI dan 1.000 en 200.
6. **C10 y C12:** el limite por correo en vez de por red, y el staff de puerta escaneando (confirmar contra PHP y la app).
7. **C4 y C5:** la clave fuera de la transaccion y en cola; la landing guardada 60 s.
8. **C13:** tope por sala con aviso de espera para quien escribe.
9. **C8 (BUG-667):** agrupar los avisos de votos y mandar el ranking solo a Pulse. Ayuda tambien a C13.
10. **K1 a K5 a `deploy.sh`**, y la bateria con el procesador promedio por ventana.
11. **Segunda vuelta** con `bash docs/infra/aceptacion/aceptacion-5000.sh` y la base de 2 vCPU primero: si pasa con la base
    chica, el codigo resolvio el fondo; la de 8 vCPU queda como seguro del dia del evento.

---

## 8. Lo que no sabemos todavia

- Cuantos pedidos a la API hace cada pantalla de la webapp (paso 1 del plan).
- Por que los web quedaron desparejos (49-78 %) con el mismo reparto.
- Por que en la conjunta encuesta y trivia dieron 0 (C15), y por que 2 de 5.000 no entraron al tiempo real (C11).
- El costo real de la aceptacion (la factura de DigitalOcean despues del 21 a las 3:30 UTC).
- PHP con 5.000 por la webapp y con la bateria de aceptacion: no se midio y no se va a medir (PHP no va al servidor).
- El paso de la base y de Valkey a su respaldo (garantia de DigitalOcean, no medido).

---

## 9. Costo

| Fase | Maquinas | Por dia |
|---|---|---|
| Registro (semanas antes) | 1 droplet de 2 vCPU + MySQL 1 vCPU + Valkey 1 GB, sin standby | ~2,40 USD (~70 al mes) |
| Evento de 1.000 activos (medido) | 2 API y 2 web de 4 vCPU, 2 sockets de 2 vCPU, balanceador, MySQL 2 vCPU y Valkey con standby | ~15,70 USD |
| 1.500 con apagones (medido que hace falta) | el de arriba + 1 web | ~17,40 USD |
| 5.000 (estimado antes de la aceptacion) | 6 web, 2 API, 2 sockets de 4 vCPU, balanceador, MySQL 2 vCPU | ~25 USD; **la aceptacion mostro que con este combo no funciona** |

Con las correcciones de la seccion 7 la cifra para 5.000 se mide de nuevo en la segunda vuelta. Agrandar la base a 8 vCPU sube
el costo y por si solo no hizo pasar la prueba.
