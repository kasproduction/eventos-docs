# Correcciones para pasar la aceptacion de 5.000 (primera vuelta, 2026-12-21)

Cada una: que ve la persona, causa probable, tamaño (corta: horas; media: un dia; larga: varios dias) y si bloquea vender un
evento de 5.000. Se llena con cada prueba de la bateria. Las de configuracion ya hechas en el montaje van al final y a `deploy.sh`.

## Producto

| # | Que ve la persona | Causa probable | Tamaño | Bloquea vender |
|---|---|---|---|---|
| C1 | Con 5.000 en la webapp, cada pantalla tarda mas de 10 s o no carga ("Gateway time-out"). Medido: 130 pantallas por segundo, casi todas cortadas a los 10 s (prueba 1, dos veces); en la conjunta, p95 cerca de 10 s y mas de la mitad fallan (prueba 12) | MySQL de 2 vCPU al 88-96 % y las API al 90 %. Cada pedido a la API hace ~5 consultas solo para saber quien es (token, persona, roles, evento, si esta activo): mas de un millon de cada una en la base. Sin cache por token | media: guardar la identidad del token 30-60 s en memoria o Valkey, y medir de nuevo | si |
| C2 | El ranking de Desafio tarda y carga la base | El ranking (`points_log` agrupado por persona) se calcula de cero en cada visita: 38-84 ms y miles de filas por consulta | corta: guardarlo unos segundos o mantenerlo al sumar puntos | si (es parte de C1) |
| C3 | Encuesta con miles votando a la vez: la mayoria ve un error y su voto no cuenta. Medido: 5.000 en 10 s, entraron 1.760 (prueba 5) | deadlocks de MySQL al votar (BUG-666) y la base saturada (C1) | media | si |
| C13 | Chat de una sala de 5.000: los mensajes llegan con decenas de segundos a minutos de atraso (25 msg/s: p95 36 s; 50 msg/s: 72 s; 100 msg/s: mas de 3 min) y quien escribe no recibe ningun aviso de espera (prueba 6) | el envio a 5.000 por mensaje en el hub y la base al guardar cada mensaje; sin tope ni aviso cuando se encola | media-larga: tope por sala con aviso de espera, y medir de nuevo despues de C1 | si |
| C14 | Votar una pregunta y calificar con 5.000 en 10 s: entran 3.507 y 2.509; el resto ve error (prueba 5) | la base saturada (C1) y las API sin responder a tiempo (502) | se mide de nuevo despues de C1 | si |
| C4 | Registrarse desde la landing falla con rafagas: 500 a la vez, 357 errores; mas de 5 por segundo empieza a fallar. En un droplet de 2 vCPU, 1,7 por segundo ya falla un 25 % (prueba 13, CPU al 100 %, la base chica al 11 %) | la contraseña al azar se calcula con argon2id (0,8 s de CPU) dentro de la transaccion (BUG-672) | corta | si para la fase de registro |
| C5 | La landing se pone lenta con mas de 100 visitas por segundo; en un droplet de 2 vCPU, 5 por segundo con registros a la vez da p50 18 s y un tercio de errores (prueba 13) | la pagina se arma en cada visita (BUG-673) | corta | si para la fase de registro en un solo droplet |
| C6 | Aprobar 500 posts del muro en bloque tarda 102 s | se publican y avisan de a uno (BUG-670) | corta | no |
| C7 | La pantalla de la sesion abierta no cambia el nombre ni la hora, y el color del evento no cambia sin navegar | no escuchan el aviso que ya les llega (BUG-669) | corta | no |
| C8 | La tarjeta de la encuesta en Mission Control parpadea con cada voto | un aviso por voto y el ranking invalidado para todos (BUG-667) | corta | no |
| C9 | Mission Control dice "Socket.IO" | texto viejo (BUG-674) | corta | no |
| C10 | Todo un auditorio en el mismo Wi-Fi: despues de las primeras 600 personas, nadie mas recibe su enlace de entrada ("429"). Medido: de 3.161, entraron 599 y 2.562 quedaron afuera (prueba 4) | limite de 600 enlaces por hora por red (`magic_link` en `Limitador.cs`, copiado de PHP); igual para registro (600) y verificacion (600) | corta: limitar por correo y subir mucho el de red, o una lista de redes del evento sin limite | si |
| C12 | El staff de puerta (rol `staff_checkin`) no puede escanear: la API le responde 403 | `/api/v1/checkin` solo deja a `admin`, `admin_content` y `vendedor` (`IngresoEndpoints.Operadores`); la noche del 20 el staff de prueba tampoco pudo hasta pasarlo a admin | corta (confirmar contra PHP y la app) | si, si la puerta la manejan personas con ese rol |
| C15 | En la conjunta, encuesta y trivia dieron 0 aceptados (en la 5 la trivia si entraba) | sin aclarar: la sobrecarga o el lanzamiento de la trivia en el script | corta (investigar en la segunda vuelta) | a confirmar |
| C11 | 2 de 5.000 conexiones al tiempo real nunca entraron (pruebas 2 y 3) | **resuelto 2026-12-22 (BUG-675, C# `a8e0146`):** el aviso de audiencia fallaba al cancelar una espera ya cerrada cuando muchas entraban a la vez; en el MSI fueron 7 de 5.000 | corta (investigar) | no |

## Configuracion (hecha en el montaje; pasar a `deploy.sh`)

| # | Que se vio | Arreglo | Ya en deploy.sh |
|---|---|---|---|
| K1 | Con 5.000, el balanceador de 2 vCPU al 87 % y sin conexiones libres ("16384 worker_connections are not enough"); Cloudflare daba 525 y 504 | balanceador `s-4vcpu-8gb`, `worker_connections 65535`, `worker_rlimit_nofile 262144`, `multi_accept on`, `LimitNOFILE=262144` | no |
| K2 | Rafagas de conexiones nuevas cortadas | `listen 443 ssl http2 backlog=65535` (BUG-671) | si, en lb-nginx.conf |
| K3 | La webapp le pedia los datos a la API saliendo a internet y volviendo por Cloudflare (sin `/etc/hosts` en los nodos web): cada pantalla de 5.000 personas pasaba por Cloudflare y llenaba el balanceador | en los nodos web, `api.dominio` a la IP privada del balanceador en `/etc/hosts` y la webapp arrancada con `NODE_EXTRA_CA_CERTS` del certificado de origen (pm2 se mata y se arranca con la variable; si no, los procesos no la heredan) | no |
| K4 | Las API y los Workers llaman al tiempo real por `https://socket.dominio`, tambien por Cloudflare | lo mismo que K3 en los nodos de API y sockets, con el certificado de origen en el almacen del sistema (`update-ca-certificates`) | no |
| K5 | El correo del sistema con `Correo__Seguridad=tls` se toma como TLS implicito | documentar los valores validos (`ssl`, `starttls`, `none`) en deploy.sh | no |

## Lo que no es codigo y tambien bloquea vender

| # | Que | Por que bloquea |
|---|---|---|
| N1 | Ritmo de correo de Resend: el sistema manda a 2 por segundo (`Correo__EnviosPorSegundo=2`, el tope del plan) | 5.000 enlaces de entrada tardan 42 min; hace falta un plan con mas ritmo o acordarlo con Resend |
| N2 | El balanceador: hoy es un nginx unico | si se cae, se cae todo; el balanceador de Cloudflare con chequeo de salud lo evita |
| N3 | La app en iPhone | nunca se probo |
