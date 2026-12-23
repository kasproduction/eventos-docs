# Pendientes — EventOS (FUENTE UNICA)

> **Este es el UNICO lugar donde viven las tareas abiertas** (decision Kamilo 2026-10-16: "prefiero que aca salgan mil
> tareas a tener todo suelto y estar acordandome manualmente"). Los roadmaps y docs de modulo guardan diseño, contexto
> e historia; si una tarea nace en otro doc, se escribe AQUI con su fuente. Lo cerrado se mueve a `COMPLETADO.md` en
> cada `/guardar`.
> Inventario completo de todos los docs: 2026-10-16 (45 archivos, ~1.700 casillas; las de planes viejos de modulos
> cerrados NO se copiaron: esos docs llevan el aviso "HISTORICO" arriba).
> Actualizado: 2026-11-25 (reconciliado contra el roadmap, COMPLETADO y el BUG-LOG).
> **Vista para priorizar (privada, celular):** https://claude.ai/artifact/UwSGdGXbJCHTeXEb7UpBDL. Kamilo marca
> Ya / Antes del evento / Despues / Descartar y notas; Claude las lee con ArtifactData (coleccion `prioridades`, id = hash
> de la tarea) y pasa el orden a este archivo. Si este archivo cambia, se regenera la pagina.

---

## 0. ESTADO GENERAL AL 2026-11-25

> **No hay cliente para el 6 de diciembre (Kamilo 2026-10-16 y 2026-10-21); el servidor esta en pausa.** El trabajo es la
> migracion del backend a .NET, en local, con el runner del MSI corriendo cada subida (una por sesion, al final). Plan y estado:
> `docs/roadmaps/ROADMAP-MIGRACION-DOTNET.md` (256/284; fase 6 abierta: capacidad y trabajo por persona). Reglas: `docs/BUENAS-PRACTICAS-MIGRACION.md` y, para la fase 4, la regla
> del encabezado de esa fase (que cubren los contratos y que no; el hueco en rojo contra C# antes de portar). Decisiones:
> `docs/decisiones.md`. PHP esta congelado: lo nuevo nace en C# (las pruebas de PHP si se siguen escribiendo).

| Area | Avance | Que falta |
|---|---|---|
| **Migracion a .NET** (roadmap 176/238) | Fase 0 41/41; fase 1 31/33; fase 2 78/80 (el panel de EventOS reemplazo a Filament, que quedo de solo lectura); fase 3 20/21 (tiempo real en el hub de C#, Node descartado); fase 4 6/50 | Fases 1 y 2: lo que pide servidor (M1.2.5, M1.5.6, M2.9.3, M2.10.1). Fase 3: M3.4.2b, la app en iPhone (build por EAS o subir de SDK, §7). Fase 4: M4a.5a hecha (C# y clientes: BUG-583, 586 y 587); sigue M4a.5b (cruzar y medir en el MSI) con su dale; 4a en 5/7 |
| Modulos del asistente (webapp W.0-W.18 + W.X) | 550/585 = **94%** | W.19 Spatial Player (mejora) y QA presencial |
| Registro publico, landing y widget | 27/32 = **84%** | Llaves reales de Turnstile, toggle de tema para el demo, menores (§4) |
| Admin del organizador | Panel de EventOS en C# (fase 2, local hecho 2026-11-22) | 8 de las 14 faltas contra Filament entran, despues de dejar listo el servidor (§8); lo de servidor |
| Seguridad del staff (2FA) | 25/26 = **96%** | S.7.2: correr `security:check` en el servidor real |
| App Expo | Probada en Android (telefono y emulador) con el hub de C# | iPhone sin probar (M3.4.2b, §7), Recap archivado para rediseño, tiendas sin empezar |
| QA presencial con Kamilo | **0%** | §6 |
| Bintec 2026 (B.1-B.6) | 0/6 | Lo compartido ya vive en memoria del servidor; queda medir en servidor |
| **Salida a produccion** (plan B1-B6) | Varias tareas locales ya cerradas por la migracion (B3.4, B4.3, B4.5: ver COMPLETADO 2026-11-25) | §1: lo de servidor |

**Lectura:** el producto esta casi completo y la migracion avanza en local con cada bloque probado contra PHP (contratos,
cruzadas y el runner del MSI). Lo que no esta es correrlo en un servidor: el plan de servidor sigue en pausa por decision de
Kamilo. Lo medido en agosto llega a 300 personas por maquina (Nivel 1); la medicion de 1.000 personas en una sala (M3.5.2) es el
primer paso el dia que se prenda el servidor.

---

## 1. SALIDA A PRODUCCION — plan B1-B6 (31 tareas) + arranque P.0-P.4

> Diseño, mediciones y calendario: `docs/roadmaps/ROADMAP-INFRAESTRUCTURA.md` (las secciones I.0-I.7 son el detalle
> de cada B; ninguna es independiente). Regla Kamilo 2026-09-29: B3 se cierra con medicion en servidor, no en local.
> Etiqueta: **[local]** se hace entera sin servidor · **[local+medir]** codigo local, cierra en servidor · **[servidor]**.

**Arranque del servidor (en pausa hasta cerrar features)**
- [ ] P.0 Token nuevo de DigitalOcean: Kamilo corre `! doctl auth init` (el anterior esta revocado)
- [ ] P.1 Inventario de snapshots y bases administradas + costo por dia. No prender nada sin confirmacion
- [ ] P.2 Banco de pruebas Nivel 1 desde los snapshots de agosto + codigo de hoy. Revisar `TRUSTED_PROXIES` SIEMPRE
      (vino quemado en el snapshot)
- [ ] P.3 Punto de partida medido con `tests/load/entrar-por-la-puerta.js`, antes de arreglar nada
- [ ] P.4 Medir B3.1 y B3.2 en el servidor (codigo hecho 2026-10-12)

**B1 Base limpia y segura — 2/3**
- [ ] B1.3 2FA del staff 25/26: falta S.7.2 `security:check` contra el `.env` real **[servidor]**

**B2 Montaje reproducible — 0/5**
- [ ] B2.1 Paquete por version con GitHub Actions (= I.7.3) **[local]**
- [ ] B2.2 Terraform por nivel 0-4 (= I.7.4) **[local]** escribirlo; aplicarlo es servidor
- [ ] B2.3 Pipeline con compuertas, etapas 1-6 (= I.7.5) **[servidor]**
- [ ] B2.4 Humo funcional automatico, incluye correo de acceso recibido (= I.7.6) **[servidor]**
- [ ] B2.5 Remontar de cero y destruir (= I.4 + I.7.10) **[servidor]**

**B3 Arreglos de codigo que pide 5.000 — 1/8 (2 con codigo; B3.4 en COMPLETADO 2026-11-25)**
- [~] B3.1 Correo con ritmo controlado. Codigo d5c3690, falta medir **[local+medir]**
- [~] B3.2 La puerta (login cuenta fallos por red, rutas publicas por recinto). Codigo de80348, falta medir **[local+medir]**
- [ ] **Publicacion del ganador del jackpot a nombre del evento y aprobada** (Kamilo 2026-12-06, BUG-623 punto 3): el muro no tiene publicaciones del evento (`wall_posts.attendee_id` obligatorio); pide migracion de Laravel, C#, y que la webapp, la app y los lectores de PHP las pinten. Hasta entonces queda pendiente de moderar a nombre del ganador **[local]**
- [~] B3.3 Juegos en vivo: limitar difusiones + cachear `GameService::getEligiblePool`. Codigo en C# (M4d.6, `8bd9ba5`: freno de 1 s y pool de 5 s), falta medir **[local+medir]**
- [ ] B3.5 ROL=admin en `deploy.sh`: admin en `admin.<dominio>` sin trafico de asistentes **[local+medir]**
- [ ] B3.6 El 503 de la webapp con una persona: verificar si sigue y corregir **[local+medir]**
- [~] B3.7 Agenda partida en compartida cacheada + personal. Codigo backend 5b923a7 + webapp 2928657 (2026-10-18): la agenda pasa de 3 pedidos (uno pesado) a 2 livianos. Falta medir con 300 en servidor; luego sponsors, muro y ranking (cruza con B.1) **[local+medir]**
- [~] B3.8 Social pide 10 llamadas por apertura. Codigo webapp 3e23f65 (2026-10-18): cada pestaña pide lo suyo al abrirse; celular de 10 a 3, escritorio 4 + uno por pestaña. Visto en Chrome escritorio y 390 px con la sesion de Kamilo. Falta medir con 300 en servidor (cruza con B.1) **[local+medir]**

**B4 Ver lo que pasa — 2/6 (B4.3 y B4.5 en COMPLETADO 2026-11-25)**
- [ ] B4.1 Alerta externa al telefono (BetterStack/UptimeRobot a health, app y socket) (= I.5 capa 1) **[servidor]**
- [ ] B4.2 Respaldo cifrado a R2 por cron CON restauracion probada (= I.4) **[servidor]**
- [ ] B4.4 Alertas por umbral salidas de lo medido; cualquier 429 a un usuario legitimo suena **[servidor]**
- [ ] B4.6 Escalar con un comando: `escalar.sh --api +1` desde el pipeline **[servidor]**

**B5 Medir para 5.000 — 0/5**
- [ ] B5.1 Ritmo real: registro por persona (pantallas/minuto, rutas). Si no da tiempo, cotizar Nivel 4 (= I.2) **[local]**
- [ ] B5.2 Generador de carga para 5.000: varias maquinas + miles de asistentes sembrados (hoy `tokens.json` tiene 4) **[local]**
- [ ] B5.3 Montar Nivel 3 y medir hasta 5.000: ola de login, red 4G Colombia, admin con carga (D.4.4), export, juegos,
      foto viral E5 (subidas masivas a R2 contra el limite 10/min), canario sin carga E6 **[servidor]**
- [ ] B5.4 Caidas con carga: un nodo por rol + repetir la caida de API con 4 vCPU **[servidor]**
- [ ] B5.5 Decidir Nivel 3 o 4 y escribir la promesa del nivel: aguante, costo, RTO/RPO **[servidor]**

**B6 Entrega y dia del evento — 0/4**
- [ ] B6.1 Pipeline completo con carga, caida y entrega con informe (= I.7.7 + I.7.8) **[servidor]**
- [ ] B6.2 Modo registro / modo evento (`escalar.sh --modo`): barato mientras la gente se registra **[local]**
- [ ] B6.3 Runbook del dia del evento ("si pasa X, haz Y", incluye protocolo de `DISPONIBILIDAD-HA.md:536-546`)
      + modo "evento en curso" (congela despliegues, snapshot al empezar) **[local]** borrador
- [ ] B6.4 Ensayo general una semana antes con el nivel elegido **[servidor]**

**Sueltos de infraestructura**
- [ ] Correo transaccional por cliente: clave Resend, dominio verificado, Mail-Tester > 9/10 (`W.1-backend-magic-link.md:121`)
- [ ] Cloudflare LB cobra $5/mes sin nada detras: cancelar o usar (hallazgo 2026-09-13)
- [ ] Cache de auth fria: si los 5.000 llegan tras 15 min sin uso vuelve la estampida (832 de 1.500 perdidos en la
      prueba); precalentar (`SocketAuthCache.php:45`, `infra/DIAGNOSTICO-2026-08-02.md:267`)
- [ ] Sentry: DSN de produccion y validacion (W.12 Fase C)
- [ ] HTTP connection pool (viejo "Fixes pre-stress", `DISPONIBILIDAD-HA.md` seccion 11)
- [ ] **Montaje A (2026-12-20): pasar a `deploy.sh` y a la lista de despliegue** lo corregido a mano: IP real detras del balanceador (BUG-652), webapp compilada una vez y copiada (BUG-653), `NEXT_PUBLIC_DEFAULT_EVENT_SLUG` (BUG-654), un rol o paso para el Nginx del balanceador (BUG-658), tope de conexiones de MySQL por proceso y `Connection Reset=false` (BUG-659), la webapp en 2 procesos (BUG-661)
- [ ] **App, del montaje A:** no mostrar pastillas ni cifras inventadas (BUG-655), salir al ingreso con un token rechazado (BUG-657), "Unirte ahora" y "Gracias por responder" con una sesion sin transmision (BUG-660)
- [ ] El dominio del producto: se decide con el primer cliente o la publicacion real; hasta entonces todo (los dos montajes y la prueba cerrada de Google Play) va con `killjoy.pro`, que es de pruebas. No frena nada (Kamilo 2026-12-20)

---

## 2. DECISIONES Y PREGUNTAS ABIERTAS DE KAMILO

> Viven en **`docs/decisiones.md`** (unico lugar desde 2026-10-22): tomadas con fecha y por que, y abiertas.

---

## 3. BUGS ABIERTOS (detalle en `BUG-LOG.md`)

> Cerrados 2026-10-21: BUG-344, BUG-347, BUG-348, y los nuevos BUG-360 y BUG-361 (ver COMPLETADO).
> Cerrados 2026-10-22: BUG-362 a BUG-370 y BUG-372.
> Cerrados por el panel de EventOS y la migracion (movidos el 2026-11-25): BUG-375, 377 a 379, 381 a 383, 388, 395 y 483 (ver COMPLETADO).


- [ ] BUG-345 Correo sin ritmo: codigo hecho en B3.1, se cierra al medirlo

**Del 2026-10-27** (sesiones y push en C#, detalle en BUG-LOG):
  - [ ] Confirmar el `HASH_DRIVER` del servidor (BUG-482 ya corregido en C#; solo verificar que sea argon2id)

**Del 2026-10-25** (fase 1 en C#, detalle en BUG-LOG):
  - [ ] BUG-468 El `api.json` de PHP describe `/health` como texto (BAJA; cuando se toque `HealthController`)

**Abiertos el 2026-10-23** (auditoria M0.8.1, **las 65 confirmadas con prueba el mismo dia**; prioridad A en M0.8.6, B en M0.8.7, C en M0.8.8):

**Abiertos el 2026-10-22** (orden de arreglo en `decisiones.md`):
- Solo local:
  - [ ] BUG-371 Con la suite corriendo, un pedido real leyo la config de pruebas (no correr la suite durante QA en vivo)
- [ ] Pulse cuenta 84 mensajes y la BD tiene 2.156: revisar el criterio de `stats.messages` (sin verificar)

---

## 4. REGISTRO PUBLICO, LANDING Y WIDGET — 27/32

> Hecho y decidido: `COMPLETADO.md` seccion 2026-10-16 (landing en la webapp `/[locale]/e/[slug]`, registro por
> pasos sin contraseña, confirmacion con escarapela, widget embebible, Turnstile, SEO/OG, admin Landing y widget).
> Linea visual: `design/system/LINEA-VITRINA.md`. Labs: `design/features/landing/`.

- [ ] **ANTES DE ABRIR EL REGISTRO: cambiar las llaves de PRUEBA de Turnstile por las reales** (Cloudflare > Turnstile).
  Hoy van las de prueba, que aprueban a cualquiera. Backend `.env`: `TURNSTILE_SECRET_KEY`; eventos-web `.env.local`
  (y el del servidor): `NEXT_PUBLIC_TURNSTILE_SITE_KEY`. Agregar el dominio real de la landing en el panel de Turnstile.

- [ ] **Toggle de tema para el demo** (idea Kamilo 2026-10-16): pildora Noir/Lux flotante que cambia `?tema=` en la misma URL,
  visible SOLO con `?demo` (una landing real no deja al asistente cambiar la plantilla del admin); el parametro viaja a la
  confirmacion y al widget. Minilab A (pildora abajo a la derecha) / B (barra fina arriba, con color del cliente como el lab v3)
  antes de codear. Sin backend. Hoy el tema se fuerza con `?tema=lux|noir` (`src/lib/landingEvent.ts:10`).
- [ ] "Ya tenias tu lugar" con varios eventos: hoy sale tambien si el correo tiene cuenta en OTRO evento y no en este
- [ ] Tarjeta al compartir cuando el evento NO tiene "Card del Home": hoy sale sin imagen. Generarla (nombre, fecha, lugar,
  color del evento) necesita lab antes
- [ ] En produccion, probar la tarjeta en WhatsApp, LinkedIn y X con la URL real (en local la imagen no es publica)

---

## 5. WEBAPP

### BINTEC 2026 — lo que sale de la referencia (Kamilo 2026-10-14) — 1/6 (B.4 en COMPLETADO)

> Fuente de todo: `docs/analysis/REFERENCIA-BINTEC-2026.md`. Decision de enfoque (Kamilo):
> menos features nuevas, mas que lo existente cargue liviano y entre sin friccion.
> Orden propuesto: B.1 primero (lo que mas pesa para el 6 de diciembre); B.2 siguiente frente,
> con /davinci (Kamilo dio "dale" a arrancar el analisis, sin codigo).

- [~] **B.1 Menos peticiones por pantalla.** Medir cuantas hace hoy cada pantalla (~9 medidas en
  agosto). Empezar por la agenda: 1 peticion por dia ya armada para pintar (sede → sala → sesiones,
  horas y textos calculados), cache CDN 30-60 s, "en vivo" por socket. Luego el resto de pantallas.
  **2026-10-18:** conteo por codigo (promedio 4,2 pedidos por pantalla); agenda partida (B3.7) y Social por pestañas
  (B3.8) hechas: estimado 2,3. Sigue el "grupo 1", lo que es igual para todos y solo hay que guardar en memoria:
  speakers, en vivo/lo que sigue (home y live), destacados, branding. Despues patrocinadores, muro y ranking partidos.
  **2026-10-21 grupo 1 HECHO** (eventos-web `8759e9e`, backend `6f148ad`): speakers, destacados, branding y en vivo una
  vez por evento en memoria del servidor (frescos por aviso; en vivo hasta el proximo cambio de sala o 15 s, con los
  segundos restantes corregidos); Live arma "lo que sigue" desde la agenda partida. Medido local cargando cada pantalla
  completa con la precarga en reposo incluida (pedidos al backend, tibio): home 15 → 12, speakers 7 → 6, live 8 → 6,
  agenda 6 → 5, detalle de speaker 8 → 6. Lo que queda es por persona (lo mio, calificaciones, muro, historias,
  invitaciones, puntos, premios, pasaporte, ranking, recompensas) = grupo 2: patrocinadores, muro y ranking partidos,
  y `my-speaker-ratings` que se pide dos veces en Speakers.
  **2026-10-21 grupo 2 HECHO** (eventos-web 69828f4, f1ef98e, 1b2e2cc, 43f49b9; backend 136849e, e7ed96d, 14dfb59):
  patrocinadores partidos (`/sponsors/shared` + `/mine`, aviso `sponsors`), ranking partido (`/leaderboard/shared` en
  memoria 15 s por reloj, el aviso por cada punto NO va a la webapp; `/mine` fresco), muro partido (`/wall/shared` primera
  pagina 15 s + aviso `wall` al publicar, aprobar u ocultar; `/mine?ids=` con mis likes), y el segundo pedido de
  calificaciones en Speakers quitado. Medido local tibio: speakers 7 → 5; en home, social y desafio los pedidos pesados
  (muro, ranking) pasan a ser livianos (solo lo mio). Lo que queda por pantalla es todo por persona: lo mio de agenda,
  muro, patrocinadores, ranking, calificaciones, historias, invitaciones, puntos, premios, pasaporte, recompensas.
  **2026-10-21 B3.9 HECHO** (backend 85fd4c0 + 535161a; eventos-web 4d3d92a + 39c7d39): `GET /events/{id}/mine?piezas=`
  junta lo mio de una pantalla (agenda, speakers, patrocinadores, muro, ranking, puntos) en UN pedido; cada pieza con su
  estado (una rota no tumba las demas); pieza desconocida 422; `lib/loMio.ts` agrupa por evento y token en una vuelta del
  reloj sin cambiar las paginas. Medido local tibio (cada pantalla + su precarga en reposo): home 15 → 10, speakers 7 → 5,
  live 8 → 6, detalle de speaker 8 → 5, social 7 → 6, desafio 11 → 9. Por render queda UN pedido de lo mio; lo que se ve
  repetido (`/mine` x3) son las precargas de agenda, social y speakers, una cada una.
  **Siguiente en B.1:** medir en servidor con 300 (B3.7/B3.8/B3.9; desde 2026-10-22 es la tarea M1.5.6 del roadmap de la migracion), y las piezas que faltan del desafio (premios, pasaporte,
  recompensas) e invitaciones/historias de social si pesan en la medida real.

### Navegacion inmediata (Kamilo 2026-10-18) — 8/9
- [ ] Skeleton solo si la espera pasa de ~300 ms (hoy no hay ninguno en modulos; con servidor lento el clic parece
      no hacer nada mas alla del menu)
- [ ] **B.2 Juegos a demanda por QR.** Hueco: nuestra gamificacion es EN VIVO (trivia del streaming,
  momentos, MC); falta la capa que la persona juega cuando quiere en el stand. Un QR = un juego corto
  (trivia, memoria, ahorcado, reflejos), un intento que suma al mismo ranking, repeticiones por
  diversion, recuperar partida si se cae la red, modo vista previa para staff, silenciar sonido.
  Sin socket, 3-4 peticiones por juego. Base a revisar: golden tickets, pasaporte, trivia. Lab antes de codigo.
  **Aplazado (Kamilo 2026-12-02):** despues de la fase 4 de la migracion, salvo que un cliente lo pida. Ya decidido:
  primero trivia de varias preguntas (sale de la trivia de stand) y memoria; ahorcado y reflejos despues; se configura en
  el panel de EventOS (no en Filament); nace en C# con DTO. Labs (juego y configuracion) antes de codigo.
- [ ] **B.3 Cero friccion de entrada.** El QR del stand suma con la sesion que ya existe; nunca otro
  login (Bintec Play no dejo entrar a Kamilo).
- [~] **B.5 Cabeceras de seguridad:** revisadas 2026-10-21 (M0.1.5): la webapp tiene CSP, X-Frame-Options, nosniff,
  Referrer-Policy y HSTS; la API ademas `Permissions-Policy`. Falta `Permissions-Policy` en la webapp (`camera=(self)` por el
  escaner QR, QA en telefono). Cedula como contraseña no aplica: el registro es sin contraseña.
- [ ] **B.6 Respaldo de chat para eventos grandes:** evaluar Ably (o similar) solo si la medicion
  de 5.000 muestra que nuestro socket no aguanta. Decision por evento, no reescritura.

### BLOQUE 8 — W.19 Spatial Player (visionOS): el stream convive con el resto — 0/9 (abierto 2026-09-07)

**Procedencia:** decision Kamilo 2026-09-07, viendo la demo local de 5 dias con stream en vivo.
**Diagnostico contra codigo (2026-09-07):** el player vive DENTRO de la ruta
`session-stream/[id]/page.tsx` → `StreamShell.tsx` (grid desktop/tablet/mobile por pagina);
al cambiar de ruta se desmonta y no queda ni miniatura. No existe ningun mini player ni
PiP en `eventos-web/src` (grep 2026-09-07). En `/live`, `LiveHubView.tsx:53-58` hace
`router.push('/session-stream/{id}')` directo y `LiveHero.tsx:39` pinta un poster estatico
(`livePoster.ts`), no el video. Resultado: "En vivo" es un directorio, no un en vivo.

**Regla de convivencia (la idea de Kamilo, en 3 frases):**
1. Si estoy viendo un stream y abro **Agenda** → la agenda se abre EN LA MISMA pagina,
   al lado del player (split literal izq/der, patron W.13/W.14/W.18), sin salir del stream.
2. Si abro **cualquier otro modulo** (social, sponsors, desafio, speakers, perfil...) →
   el player pasa a **flotante** (mini, esquina, arrastrable, con volver/cerrar; chat y
   paneles se ocultan, el audio sigue).
3. **/live** deja de redirigir a ciegas: muestra **preview** de lo que se esta reproduciendo
   y ahi decido si entro.

- [ ] **8.1 Player persistente a nivel shell.** Sacar `StreamPlayer` de la ruta y montarlo
  en un `StreamProvider` del shell W.0 (junto a `GlobalSocketProvider`) con estado
  `{sessionId, mode: 'full' | 'split' | 'mini' | 'closed'}`. La ruta `session-stream/[id]`
  pasa a ser solo el layout `full`; navegar NO desmonta el iframe (YouTube/Vimeo/HLS).
  Ref: `StreamShell.tsx` (grid por pagina), `detectSource.ts`.
- [ ] **8.2 Modo `split` con Agenda.** Click en Agenda desde el stream → `mode: 'split'`:
  player izq (16:9 con controles) + agenda der en el mismo canvas. Clic en otra sesion
  con stream → cambia la fuente sin salir. Sin stream → DetailPanel normal.
  Ref: `agenda/DetailPanel.tsx`, patron split [[feedback_split_layout_pattern]].
- [ ] **8.3 Modo `mini` (flotante) para el resto.** Cualquier otra ruta → `mode: 'mini'`:
  card 320px esquina inferior derecha (fuera del SidebarPill), arrastrable (framer drag),
  spring al entrar/salir, boton volver (→ `full` con FLIP como W.X) y cerrar.
  Chat/Q&A/polls se ocultan pero su hook sigue vivo (no re-join de rooms,
  [[feedback_no_extra_sockets]]). Toasts de trivia/ruleta siguen llegando por
  `GlobalSocketProvider`.
- [ ] **8.4 Volver al stream.** Desde `mini` o `split`, clic en el player o en "En vivo" del
  rail → `full` restaurando paneles y scroll del chat donde iba (no recargar historial).
- [ ] **8.5 Mobile (espejo YouTube app).** Mismo estado, pero `mini` es una barra sobre la
  `MobileTabBar` (thumbnail + titulo + play/pause + cerrar); `split` no existe en mobile
  (la agenda reemplaza y el player queda en barra). Ref: `shell/mobile/MobileTabBar.tsx`.
- [ ] **8.6 /live con preview real.** `LiveHero` reproduce el stream destacado muted
  (iframe autoplay+mute, YouTube/Vimeo lo permiten) en vez del poster; clic → `full`.
  **DECIDIDO Kamilo 2026-09-13:** A en desktop (preview permanente muted en el hero)
  y B en mobile (tap dispara preview de 4 s y luego entra; el browser bloquea autoplay).
  Ref: `live/LiveHero.tsx:39`, `LiveHubView.tsx:55`.
- [ ] **8.7 Tarjetas laterales del hub con vida.** `LiveSideCard` de las otras salas en
  vivo: miniatura del stream muted o, si son varias, rotacion cada 8 s (1 solo iframe
  extra maximo; 3 iframes de YouTube a la vez pesan). Decision Kamilo pendiente.
- [ ] **8.8 Lifecycle.** Si la sesion del player termina (`session:ended` / hora + buffer),
  el mini muestra "Termino — ver siguiente" con la proxima del mismo salon (ya lo sabe el
  backend, es lo que devuelve `rooms/ping` al kiosko). Cerrar el evento (`ended`) apaga
  el player.
- [ ] **8.9 QA vivo con Kamilo.** Recorrido completo: stream → agenda (split) → social (mini)
  → volver (full) → /live (preview) → otra sala; desktop + tablet + mobile; y con socket
  apagado (degradacion sin errores). Medir que el iframe NO se recargue en ningun paso.

**Prioridad (2026-09-13):** W.19 pasa a SEGUNDO PLANO, etapa 6 de la ruta a noviembre. Kamilo: es una mejora y lo actual
funciona; primero "evento mañana sin improvisar".

**Propuesta de arquitectura (2026-09-13, SIN aprobar; pendiente en `decisiones.md` → Abiertas):**
- Una capa fija de reproduccion en el layout `(app)` y un hueco por pantalla: el iframe nunca se mueve (moverlo lo recarga y
  Safari/iOS no soportan `moveBefore()`). El modo (`full`, `split`, `mini`, `closed`) se deriva de la ruta.
- `useChat` hoy emite `leave:session` al desmontar: el chat, el Q&A y la config suben al provider para no re-unirse a rooms.
- 8.1 y 8.3 se hacen juntos. El mini hace snap a la esquina (leccion de YouTube web); sus controles de play/pausa solo
  para YouTube y Vimeo (por `postMessage`); un embed propio solo tiene volver y cerrar.

**Fuera de scope (por ahora):** PiP nativo del browser (`requestPictureInPicture`) solo
aplica a `<video>`, no a iframes de YouTube/Vimeo — el flotante tiene que ser DOM propio.
Multi-stream simultaneo (dos salas a la vez) → Fase 2.

### W.12 — Polish + E2E + PWA (25/48 — Fases A+B Bloque 5 cerradas 2026-07-05, falta Fase C QA)

**Fase 0 — Audit responsive (0/4)**
- [ ] 3 viewports en device real (laptop / iPad / iPhone)
- [ ] Validar tablet portrait warning overlay
- [ ] Validar Edge corporativo
- [ ] Validar Firefox 115+

**Fase 1 — Skeletons + empty (0/3)**
- [ ] Empty states consistentes
- [ ] Loading transitions

**Fase 2 — Accesibilidad (1/5)**
- [ ] WCAG AA contraste 4.5:1
- [ ] Keyboard nav completa
- [ ] Tab order logico
- [ ] ARIA labels iconos sin texto

**Fase 3 — Performance (2/8)**
- [ ] Bundle <200KB gzipped
- [ ] next/image sizes correcto
- [ ] Lighthouse Performance >=85 desktop (Fase C)
- [ ] Lighthouse Performance >=75 mobile (Fase C)
- [ ] TTI <3s 4G Bogota (Fase C)
- [ ] Migrar SSR → TanStack Query infinite cache (post-W.11)

**Fase 4 — SEO (3/3 — recortado con higiene, decision Kamilo 2026-07-05)**

**Fase 5 — PWA (5/5 — CERRADA 2026-07-05, `2dc43a3`)**

**Fase 6 — Print (2/2 — CERRADA 2026-07-05, `471cf94`)**

**Fase 7 — E2E (2/4)**
- [ ] Streaming + Q&A cross-tab (requiere socket server real en CI)
- [ ] Social conectar cross-tab

**Fase 8 — Sentry validation (1/2)**
- [ ] DSN prod

**Fase 9 — Cierre (3/7)**
- [ ] ~~Bancolombia embed test~~ → N/A (cliente perdido — validar si algun embed test aplica al proximo cliente)
- [ ] Memoria
- [ ] Counter PARITY-MATRIX → N/A (doc historico desde 2026-07-04)

**Fase 10 — Web Push (5/5 — CERRADA 2026-07-05, `b9aa4df` backend + `2dc43a3` web, verificado VIVO)**
> Validado por Kamilo mismo dia: push desde Filament post-reinicio Laragon (Apache + OPENSSL_CONF OK) + install PWA real OK. Todo pusheado.

**Sueltos de modulos cerrados (no bloquean)**
- [ ] W.9: Share rank social (backlog futuro)
- [ ] W.9: Lighthouse autenticado (va con el batch de W.12 Fase C)

### Sueltos de la webapp (inventario 2026-10-16)

- [ ] `--shadow-card` de la webapp (y `shadow.sm` de la app) en una capa; Lux v2 pide dos (`project_lux_v2_design`). Cambiarlo toca todas las tarjetas Lux: decide Kamilo (hallado 2026-10-24)
- [ ] Precarga de modulos vecinos (`RouteWarmer`): se paso a W.12 y nunca quedo listada; no existe (`W.12-polish.md:103`)
- [ ] Sugerencia de typo del correo tambien al editar el email en el paso de contraseña (`W.1-setup-auth.md:437`)
- [ ] Verificar que un modulo apagado no haga peticiones ("paquete minimo"); entra en B.1 (`REFERENCIA-BINTEC-2026.md:104`)
- [ ] UI optimista en rating de agenda, ticket de soporte y forms de perfil (`NEXT-SESSION.md:2808`; ojo: el skip formal
      2026-07-05 decia que los forms con validacion 422 deben esperar, revisar antes)
- [ ] W.9 Share rank social (backlog)
- [ ] Autocompletado de Chrome en los campos de la webapp (`/[locale]`, login y formularios): BUG-566 lo arreglo solo en el panel
      (`.adm-input`); falta revisar si la webapp tiene el mismo azul y, si si, el mismo arreglo con su prueba (2026-11-24, regla 34)
- [ ] Opcional: 3 vitest de `TESTS-PENDIENTES.md` que no existen (fetchers SSR de speakers, SpeakersView, highlight de agenda);
      el E2E ya cubre el flujo

---

## 6. QA PRESENCIAL CON KAMILO (device + tiempo)


- [ ] Mobile parity M.2-M.8 en telefono real: heart, momentos, shuffle, trivia sponsor, desafio, anuncios, soporte,
      orb FAQ, encuestas, vendor (scanner con camara por HTTPS, export, invitacion en vivo, gates ban/pending)
- [ ] W.12 Fase C: 3 viewports en device, Edge, Firefox, **Safari de escritorio**, toques de 44 px, Lighthouse, WCAG
      (`RESPONSIVE-SPEC.md:134`, :276)
- [ ] W.X pelicula de bienvenida de corrido
- [ ] Transiciones de los 4 pasos del login y los 5 estados del home (`QA-MASTER.md:1229`)
- [ ] Red corporativa con WebSocket bloqueado: cae a polling sin errores (`W.11-sockets-rt.md:295`)
- [ ] Login sin red durante el magic link: sale "tu link sigue valido" (`W.1-setup-auth.md:416`)
- [ ] Agenda de la webapp se actualiza sola por socket (`infra/PLAN-EXPERIENCIA-ENTERPRISE.md:380`)
- [ ] Kiosko y attendance-check muestran `joined event:X` y el Pulse se mueve en < 2 s (`AUDITORIA-SOCKETS-SUPERFICIES:221`)
- [ ] Expo: socket singleton en device (streaming chat/Q&A/polls/emojis/pinned + wall + encuestas, log `conns=1`)
- [ ] Landing en iPad con Kamilo (empezada 2026-10-12)
- [ ] iOS + Android con Sentry Performance en 4G Bogota

---

## 7. APP MOVIL (EXPO)

### Recap de la app: archivado, pendiente de rediseño y reparacion (antes "WIP sin commitear", 2026-07-04)

> **2026-10-22, decision Kamilo:** el recap de la app no se commitea como estaba: no funcionaba bien y se veia mal (es
> sobre todo diseño). El working tree se archivo, no se borro: rama LOCAL `archivo/2026-07-recap-haptics-reintentos`
> de eventos-app (`8176acd`, sin push), y `main` de eventos-app quedo limpio.
> En esa rama: `app/(app)/recap/`, `components/recap/`, `hooks/useRecap.ts`, `lib/recapColors.ts` (el recap), mas
> los cambios de julio en `hooks/useAgenda.ts`, `useNetworking.ts`, `usePhotos.ts`, `useSponsors.ts` (vibracion al
> tocar) y `lib/api.ts` (2 reintentos con espera ante caida de red o 502/503/504).
>
> Historia: el 2026-07-20 Kamilo lo puso DE ULTIMO en la cola ("es un estres"). Los 5 errores de typecheck anotados
> aqui en julio quedaron asi el 2026-10-22: `RecapCard.tsx:59` se fue con el recap a la rama de archivo;
> `AttendanceCheckModal.tsx:24` arreglado (BUG-394, eventos-app `3b845dc`); `leaderboard.tsx:1387-1388` (BUG-392) y
> `ContestBanner.tsx:25` (BUG-393) siguen abiertos, son visuales y van con lab de diseño (M0.6.1).

- [ ] **Zona horaria configurable por evento desde el panel** (Kamilo 2026-12-16: "deberia ser configurable desde el administrador").
  **Se decide despues de la fase 4, salvo que llegue un cliente fuera de Colombia (Kamilo). No arrancar.**
  - **Hoy:** el panel YA deja elegir la zona del evento (asistente de creacion e Identidad: Colombia, Mexico, Argentina, Chile...; columna
    `events.timezone`), pero casi nada la respeta: solo el `.ics`, la pagina publica y el correo de bienvenida. Todo lo demas asume
    Bogota: la base guarda las horas en `APP_TIMEZONE` (America/Bogota) y la zona esta fija en C# (`ZonaDeLaApp`, ~60 archivos: el panel
    21, en vivo 6, totems 5, exportes 4, social 4, contenido 4, auth 4...) y en ~17 archivos de la webapp (10 del panel). Elegir "Mexico"
    hoy no cambia la agenda, el panel, los exportes, Mission Control ni el kiosko: **el selector engaña**.
  - **Propuesta:** la base sigue guardando todo en una sola zona (Bogota; cambiarla obliga a migrar todas las fechas guardadas). Cada
    evento MUESTRA y RECIBE las horas en la suya: C# convierte con la zona del evento al armar cada respuesta y al leer cada fecha que
    llega (hoy lo hace con la fija), la webapp y la app pintan con la zona que les dice el evento (no la del telefono) y los correos,
    los exportes, el `.ics` y el recap igual. Los trabajos por hora (recordatorios, salidas automaticas de sala, cierre del dia a las
    23:30, exportes programados) se calculan con la hora del evento.
  - **Costo (alcance, no tiempo):** C# ~60 archivos que hoy usan `ZonaDeLaApp` pasan a pedir la zona del evento; la webapp ~17; la app y
    el kiosko revisar como formatean; las pruebas que fijan la hora (contratos con el reloj de Bogota, cruzadas) suman un evento en otra
    zona; PHP no se toca (se apaga en la fase 5). Riesgo: es transversal; un lugar que quede con la fija muestra una hora corrida sin
    error a la vista. Con un evento de prueba en otra zona en el mundo sembrado se ve cada pantalla.
  - **Mientras tanto (opcion barata, tambien por decidir):** esconder el selector del panel o dejarlo solo en Colombia, para que nadie
    elija una zona que no se respeta.
- [ ] **El `docs/api.json` de PHP esta desactualizado** (visto 2026-12-16): regenerarlo (`scramble:export`) quita 10 rutas ya borradas en M4d.12 y
  cambia 16 operaciones; una de ellas rompe `OpenApiContraPhpTest` (`POST auth/check-email`: PHP dice `email_sent`, C# `invitation_token`).
  Regenerar, revisar las 16 diferencias contra los snapshots y ajustar lo que toque. Hoy se edita a mano al quitar rutas.
- [ ] **Rediseño del recap entero, despues de la fase 4** (Kamilo 2026-12-16): M4e.5 lo porta a C# tal cual; el rediseño (la imagen,
  `my-recap`, la pantalla de la webapp y la archivada de Expo, juntas) va despues. Al rediseñar: el serial separa con "·"
  (`EVENTO·2026·#0421`, regla de interfaz de Kas) y la pagina "no disponible" de `/r/{code}` esta sin tildes.
- [ ] Rediseño y reparacion del recap de la app: lab de diseño aprobado y funcionando contra el backend real (que ya
  existe). Partir de la rama de archivo y de `docs/ROADMAP-RECAP.md`.
- [ ] Revisar aparte, de la misma rama: la vibracion al tocar (4 hooks) y los reintentos de red de `lib/api.ts`.

### Recap compartible — post-evento — IMPLEMENTADO

> Existe en backend (`RecapService.php`, `RecapImageRenderer.php`, `RecapController.php`, `RecapVerifyController.php`)
> y en la app. Plan: `docs/ROADMAP-RECAP.md`.

- [ ] E2E con Chromium en el servidor + validacion visual en dev build
- [ ] ~~Commitear el trabajo del recap del working tree~~ -> archivado 2026-10-22 (ver arriba): rediseño y reparacion

### Pendientes menores app (Kiosk / Silent disco)
- [ ] **Restablecer la clave desde el correo en la app (BUG-637, 2026-12-14):** el enlace manda a `eventos://reset-password`, que la app no tiene como pantalla, y la redireccion automatica pega mal el correo (`&amp;`). Decidir si la app lleva esa pantalla o si se restablece en la webapp; despues se arregla la pagina (ya es de C#, M4e.7a).

- [ ] Kiosko: verificar scan endpoint < 100ms en VPS real (en local Windows ~150ms, Linux produccion estimado ~50ms)
- [ ] Staff app: cola offline MMKV + batch sync (nice-to-have, solo si zonas sin WiFi son problema real)
- [ ] Silent disco push notification — verificar con dev build real (no Expo Go)

### Lux V2 — futuro (bloqueante externo)

- [ ] Tab Bar polish con `@callstack/liquid-glass` cuando la libreria soporte Expo (actualmente solo iOS 26 nativo)

### Tiendas y build
- [ ] **La primera publicacion de la app sale con C13 completo** (Kamilo 2026-12-22): el chat agrupado (`chat:messages`), el tope de
      300 mensajes en pantalla con los anteriores al subir, "Nuevos mensajes" si la persona esta leyendo arriba, el aviso del modo
      lento con el tiempo que falta y sin perder el texto, el modo lento por evento con su contador, y el borrado que quita tambien
      lo cargado del historial. Y con BUG-678 (no reintentar cada segundo ni conectarse sin sesion; app `3dc33d7`). No se publica
      un build anterior a eso: el hub deja de mandar `chat:message`.
- [ ] **M3.4.2b** La app con el hub de C# en iPhone (Kamilo 2026-11-24): los pasos 5 a 11 de "PRUEBA DE M3.4.2" (NEXT-SESSION) en un
      iPhone, con el build de desarrollo o de tiendas por EAS (cuenta de Apple Developer); Expo Go de iOS no abre el SDK 55. Es la primera
      vez de la app en iOS: lo que falle y no sea del tiempo real va como BUG aparte. En Android quedo en verde (emulador, sesion 42).

- [ ] EAS build de produccion Android + iOS, cuentas, envio y revision. **Riesgo:** la revision toma dias o
      semanas; si el cliente pide app en tiendas, dejar margen
- [ ] SHA-1 del keystore de produccion en Firebase + dominio/DNS (`EventOS_Roadmap.md:568`)
- [ ] Alinear `documentos.tsx` (legacy huerfano previo al tema) (`NEXT-SESSION.md:2344`)
- [ ] **Punto medio como separador en la app** (visto 2026-12-18 al arreglar Perfil y Mi QR; regla dura de interfaz y BUG-538): quedan
      unos 29 usos de " · " en 13 archivos (agenda, sesion, speakers, leads, encuestas, networking, onboarding, entre otros). Cambiar
      cada uno por lo que diga la frase ("en", coma o linea aparte), con su prueba donde sea un texto armado. Va con la siguiente
      publicacion.

### Backlog Expo (sesion Expo futura)
- [ ] Borrar `banners.tsx` + `BannerCarousel` + `bannersApi` del Expo (feature legacy muerta)
- [ ] `ModuleMenuCompact.tsx` huerfano: importado en `(tabs)/index.tsx:25` pero nunca
      renderizado (hallazgo 2026-08-01). Borrar componente + import, o darle uso.
- [ ] Portar "click sesion → agenda highlight" del webapp W.5 al Expo
- [ ] Validar si `banners.tsx` Expo es vista dedicada o solo carousel embebido
- [ ] Decidir recap/[eventId] del Expo (→ Fase 2, no mapeado a webapp)
- [ ] Expo Go: al primer armado con la cache vacia sale "Uncaught (in promise) ... ExpoAsset.downloadAsync ... MaterialCommunityIcons.ttf"
      (Metro no entrega la fuente de `@expo/vector-icons`), y Expo avisa 30 paquetes por debajo de lo que espera el SDK 55
      (`expo@55.0.9`, esperado `~55.0.32`). Visto en el emulador el 2026-11-24 (sesion 42); no afecto el tiempo real. Revisar antes
      de la prueba en iPhone: puede ser la misma causa (regla 34)

---

## 8. ADMIN Y MODULOS DEL ORGANIZADOR **[el panel de EventOS ya reemplazo a Filament (fase 2); lo que falta frente a Filament se decide al cerrar la fase 4 (roadmap, 4f)]**

- [ ] **El buscador global del panel** (decisiones 2026-12-18: despues de las faltas frente a Filament, que quedaron hechas el
      2026-12-19, ver COMPLETADO). No entran: la campana de notificaciones y los iconos en las pestañas
- [ ] **La pantalla "No hay eventos activos"** (Kamilo 2026-12-19). Con el servidor limpio (`eventos:instalar`: 0 eventos), lo que ve
      quien abre la webapp o la app sin un evento publicado. Hoy no existe ese texto en la webapp ni en la app. Con lab antes; antes de
      la sesion de servidor, porque es lo primero que se ve ahi
- [ ] **El modo demo** (Kamilo 2026-12-19). Como mostrar EventOS a un posible cliente con el servidor limpio (sin la siembra demo, que
      `security:check` bloquea). Falta decidir que es: un evento de muestra que se crea y se borra, otra instalacion, o el toggle
      `?demo` de §4. Propuesta con su costo antes de codear

> Tambien congelados (lista `pendientes-2026-10.md` §7, C1 a C3): renombrar "Highlights" a "Destacados", donde vive "Otorgar puntos manuales" y el toggle de Silent Disco. Las preguntas estan en `decisiones.md` (Abiertas, Producto) y el trabajo en el roadmap de la migracion (M2.8.1 y M2.8.3).

> Justificacion por item en `docs/pendientes-2026-10.md` seccion 7. Nacen en el admin nuevo (fase 2 del roadmap de migracion).

- [ ] Configuracion canales WhatsApp/SMS desde Filament (email/SMTP ya existe;
      WhatsApp/SMS son nice-to-have seccion 9)
- [ ] Branded QR codes con logo
- [ ] Mission Control: pulir iPad horizontal a 1024 px (`project_mission_control_notes`)

### Paridad config admin ↔ 3 superficies (diseño con Kamilo; toca backend+Filament+Expo+webapp)
- [ ] **Paginas custom: DEFERIDO POST-DEPLOY** (decision Kamilo 2026-07-20:
      "es para el final, no aporta ni detiene, no es dependencia"). El feature
      (iframes/HTML embebido: YouTube, Slido, mapa) tiene backend+API+detalle
      Expo pero NINGUNA superficie lo lista (huerfano ~60% construido); quedo
      EN PAUSA visible+deshabilitado en el admin (`4cd43d4`+`52f4522`). Al
      retomar: construir el acceso (Filament reactivar + lista Expo + modulo
      webapp ~1 sesion) o demoler entero. Costo mapeado, git preserva todo.
- [ ] **Keyvisual por superficie**: `keyvisual_desktop` + `keyvisual_mobile` en branding. Decidido 2026-10-30 (Kamilo): columnas nuevas por migracion de Laravel + re-scaffold (regla 1). **Hecho en M2.3.4b:** migracion `2026_10_30_120000` y C# las escribe; la pantalla del admin nuevo avisa con un texto corto. **Migracion aplicada en `eventos_db` local (2026-10-30, Kamilo).** **Falta:** que la app y la webapp las muestren cuando branding pase a C# (fase 4a), y en el despliegue la migracion va antes del C# nuevo.
- [ ] **Hero modo texto**: contrato unico de branding (type image|text) a escala en las 3 superficies. Decidido 2026-10-30 (Kamilo): el admin nuevo ya guarda `hero_type` text, image o video (M2.3.4b); que la app, la webapp y el kiosco lo pinten igual es tarea aparte.

> `/encuestas` fuera del rail (resuelto: canon 'aviso' + anuncio con targeting) ·

---

## 9. MANUAL DEL ORGANIZADOR — **es la Ayuda dentro del panel de EventOS (M2.8.4, 22 capitulos)**

> 2026-11-22: el manual ya es la Ayuda dentro del panel (M2.8.4 hecha, 22 capitulos). Quedan solo las dos tareas de abajo.
> Se retoma al final, pre-produccion (primero bugs/funcionalidad/deploy).
> `docs/roadmaps/ROADMAP-MANUAL.md` queda como historia (el sitio aparte de Starlight no se hace: el manual vive en el panel, 2026-11-28).

- [ ] Al retomar: re-escribir el piloto de Encuestas con el tono aprobado
      (natural, humanizado, sin tecnicismos — feedback Kamilo) y producir
      M1-M7 contra el inventario blindado
- [ ] Ayuda del panel (M2.8.4b), capitulo Aprobar registros, paso 3 "O a varias a la vez": la captura sale alta y angosta (la
      barra de "Aprobar marcados" arriba y las dos filas marcadas abajo: se ven las 7 filas de la lista). Acortarla, por ejemplo
      marcando las dos primeras filas. Aplazado por Kamilo 2026-11-08: no frena nada.
- [ ] **Despues del hito 1** (Kamilo 2026-11-22, recorte de M2.8.4d): el archivo HTML unico de la Ayuda para mandar por correo
      (portada con el indice, cada capitulo con resumen, pasos y captura marcada; Noir para pantalla, Lux para imprimir; por rol
      o completo; lo arma un comando). Forma ya vista en `design/features/admin/lab-como-funciona.html` (Archivo unico).
- [ ] **Con una demo real** (Kamilo 2026-11-22, fuera de M2.8.4): pase de lectura de Kamilo de los 22 capitulos de la Ayuda.

---

## 10. SEGURIDAD DEL STAFF — 25/26

> 2FA, equipos de confianza, sesiones abiertas, registro de accesos y bloqueo HECHOS (2026-09-29).
> Ventana: `docs/roadmaps/ROADMAP-SEGURIDAD-STAFF.md`. Raya de Kamilo: la URL del admin no sale sin esto.

- [ ] S.7.2 Correr `security:check` contra el `.env` real de produccion (va con el montaje)
- [ ] Passkeys (bloque S.9, ampliacion 2026-08-01) — sin fecha **[congelado hasta admin .NET: toca el login de Filament; en .NET va sobre Identity]**
- [ ] **Auditoria de seguridad del backend** (dale de Kamilo 2026-10-22, `decisiones.md`): que es = revisar a proposito quien
  puede ver o tocar que en cada ruta, inyecciones, limites y datos de mas en las respuestas; por que = las pruebas de
  contrato congelan lo que hay aunque este mal (BUG-363 aparecio de rebote); lista cuando = informe con hallazgos
  verificados, cada uno en BUG-LOG con severidad, y los graves arreglados o con decision de Kamilo.
  Ya vistos de rebote (2026-10-22, M0.5.2): `/display/polls/{id}` publica sin token (resultados y respuestas abiertas de
  cualquier encuesta cambiando el numero); `/dc-embed` manda `X-Frame-Options: ALLOWALL` (valor invalido); confirmar que el
  `SOCKET_INTERNAL_SECRET` de produccion no sea el de ejemplo; `/internal/*` comparaba con `!==` (ya `hash_equals`); 12 variables propias faltan en `.env.example`, entre ellas
  `APP_QR_SECRET` y los secretos internos, que caen al valor por defecto `change_this_secret_in_production`
  (`docs/contratos/variables.md`). Y los 13 hallazgos por verificar del inventario del admin
  (`docs/contratos/acciones-admin.md`, seccion Hallazgos).
  Anotado por Kamilo (2026-12-02, M4c.1): `POST /auth/check-email` dice si un correo existe (`active`/`not_found`/`pending_activation`);
  se porto identico a C# porque cambiarlo es redisenar la entrada de la webapp y la app. Revisar aqui si se cambia y como.

---

## 11. DEUDA TECNICA

- [ ] **Quitar el codigo de convivencia con PHP que quedo sin uso en C#** (Kamilo 2026-12-20, despues de M5.0): `CacheDePhp` (borra
      llaves de la cache de PHP en Redis que ya nadie lee: un pedido de Redis de mas en cada escritura), el suscriptor de
      `eventos:invalidate` (`SuscriptorDeInvalidaciones`: escucha avisos que mandaba PHP), las variables `Php__Cache__*` y lo que
      dependa de eso. Con su prueba de que la cache de C# se sigue invalidando sola. No bloquea el servidor.

- Hecho 2026-11-28: borrada la rama `feature/magic-link-auth` del backend en GitHub y en local (ya estaba unida a main, 0 commits sin unir).

- [ ] **Corrida del MSI mas corta en cada push** (para un hueco, Kamilo 2026-11-25): el orden inverso de los contratos de PHP (SQLite, ~50 s) y la revision de la Ayuda del panel (~3 min) salen de la corrida de cada push de `verificar.sh` y pasan a una corrida diaria, o a correr solo cuando cambia lo suyo (los contratos o el sembrado de PHP para el orden inverso; el panel o la Ayuda para la Ayuda). Tiempos medidos en `NEXT-SESSION.md` (sesion 44). Cuidar que la diaria avise si sale roja (hoy el rojo se ve porque frena el push).

- [ ] **E2e del admin con varios trabajadores** (tarea chica, Kamilo 2026-11-05): hoy `pnpm e2e:admin` corre en serie (~8 min, 67 pruebas) porque todas comparten una base (`eventos_cruzadas_pruebas`), una Api de C# (5092) y la base 15 de Redis. Dar a cada trabajador de Playwright su base, su puerto de C# y su base de Redis propios, reusando el aislamiento de `~/.claude/skills/metodo-kasproduction/scripts/crear-worktree.sh` (bases, puerto y prefijo por copia). Cuidar el registro de C# por trabajador (`REGISTRO_CSHARP`, BUG-524).

- [ ] **Revisión de lo copiado de PHP que parece defecto** (Kamilo 2026-10-30): `docs/living/AUDITORIA-IDENTICO-2026-10-30.md` lista 26 comportamientos con quién los consume y qué hacer. Esperan decisión: las 8 "dudosas" (cancelar una sesión sin cambiar `status`, avisos al socket con freno de 1 s, cache que no se reintenta, retraso de agenda, avisos que faltan) y cuáles de las demás se arreglan ya. Una está en el roadmap: desbloquear cuentas bloqueadas (M2.4.4).

### TODO escritos en el codigo que no estaban en ninguna lista (revisados 2026-10-22)

- [ ] `eventos-backend` `HappeningNowController.php:45` y `:97`: "lo que pasa ahora" elige la sesion destacada sin
  mirar la favorita del asistente; espera un `FavoriteRoom` o `session.is_keynote` que no existen
- [ ] `eventos-app` `ProfileScreen.tsx:769` y `:894`: color morado fijo donde va el accent del evento (deuda de la Fase 3)
- [ ] `eventos-app` `hooks/useTracker.ts:18`: el tracker no manda a ningun proveedor de analitica
- Ramas del backend (revisado 2026-11-25): `feature/magic-link-auth` YA ESTA UNIDA a `main` (0 commits delante, 120 detras; su
  ultimo commit, `a23884a` del 2026-10-22, esta en `main`). Se trabaja y se despliega desde `main`. Borrada en GitHub y en
  local el 2026-11-28 (Kamilo). Las ramas viejas de abril (backend, app, socket) no tienen nada que no este en la rama principal.

### Optimistic UI restantes (~3-4h) — pre-stress polish **[los que tocan el socket, congelados hasta decidir SignalR]**

> Plan completo en `docs/OPTIMISTIC-UI-PLAN.md`. Audit en `docs/OPTIMISTIC-UI-AUDIT.md`.
> Implementar DESPUES de cerrar features de negocio (app + webapp), ANTES del stress test.

- [ ] Chat tempId + ack + estados progresivos (2-3h, cambio mobile + socket server)
- [ ] Emoji skip-self (30min, cambio socket server)
- [ ] Dedup wall:comment con socket broadcast (20min)
- [ ] Q&A upvote anti-parpadeo (15min)

### QA Mission Control + Data Center

- [ ] Tests funcionales para Mission Control (~1.5h) — depende de mock de token HMAC `/monitor/{id}?token=...`
- [ ] Tests E2E flujos criticos: aprobar Q&A, lanzar game, cancelar sesion, scheduled export trigger
- [ ] Revisar la autenticacion del admin: como funciona + cuando expiran los tokens (nota Kamilo; encaja con el frente Seguridad del Staff)

### Unificacion SPAs (~10-12h) **[congelado hasta M4e.7 o la fase 3 (Kamilo 2026-11-05): son paginas servidas por PHP; se reescriben cuando pasen a Next o a C#]**
- [ ] La pagina de la invitacion al stand (`/join-team`, ya de C#, M4e.7b) separa las fechas del lugar con "·": va contra la regla de interfaz (nunca "·" como separador). Se porto identica; cambiarlo cuando se toque la pagina (2026-12-14).

> Cada SPA usa toasts/modales/colores/fetch wrappers diferentes. Crear biblioteca compartida.

- [ ] Crear `public/shared/tokens.css` (variables Noir + Lux unificadas)
- [ ] Crear `public/shared/components.css` con .btn, .modal, .toast, .empty, .card consistentes
- [ ] Crear `public/shared/lib.js` con apiFetch(), toast(type), openModal(), helpers DOM
- [ ] Migrar Chat Monitor (`public/chat-monitor.html`) a Material Symbols + tokens unificados
- [ ] Migrar Attendance Check (`public/attendance-check.html`) — actualmente usa colores propios (#6366f1)
- [ ] Migrar Display Session (`public/display/session.html`) — alinear empty states
- [ ] Migrar Event Pulse (`public/event-pulse/`) — `--ink` → `--t` consistente con Noir/Lux

---

### 11.x Trabajo por persona: lo que quedo fuera de las correcciones 1 a 4 (2026-12-21, `infra/MEDICION-TRABAJO-POR-PERSONA.md`)
- [ ] **BUG-663 (corta):** con la sesion anulada la webapp muestra "Algo salio mal" y no el ingreso. Lo destapo la e2e nueva
  `recorrido-del-asistente.spec.ts` (hoy acepta las dos; al arreglarlo, que pida el ingreso).
- [ ] **Identidad, lo que queda (corta):** tres ayudantes de los endpoints siguen consultando (Contenido `PersonaAsync` con el acceso
  de vendedor, que pide avisar tambien en `Sponsors.cs` y `StandDelPatrocinador.cs`; el de Social; y algunos "existe el evento").
- [ ] **El panel no guarda su identidad (corta a media):** `TokenDelStaff` consulta en cada pedido y el panel pide `/me` 2 a 4 veces
  por pantalla (`quienEntra` sin `React.cache`). 37 consultas por pantalla; pocas personas a la vez.
- [ ] **Premios por rol (corta):** `/events/{id}/rewards` depende del rol; se podria guardar por evento y rol.
- [ ] **Lo guardado por evento en la webapp vive en cada proceso (media):** el aviso del backend (`/api/internal/invalidate`) llega a
  UN proceso; los demas sueltan lo viejo al vencer (15 a 60 s). Con Valkey ya en la webapp, cada proceso puede escuchar
  `eventos:invalidate`.
- [ ] **Batería de 5.000, segunda vuelta (corta, Kamilo 2026-12-21):** que reporte tambien el procesador y la MEMORIA de Valkey
  (`INFO memory` cada 2 s), que ahora lleva tiempo real, avisos de borrado y la memoria compartida de la webapp; y montar los
  nodos web con `WEB_CACHE_REDIS_URL` (deploy.sh).
- [ ] **La suite e2e completa del panel en el runner (media):** hoy corre solo en local (94 de 99, BUG-642); al runner de la Ayuda
  subieron el recorrido del asistente, asistentes y entrada.

## 12. DIFERIDO Y NICE TO HAVE (despues de la migracion, salvo que un cliente lo pida; el evento del 6 de diciembre se cayo)

- [ ] **Rebotes y entregas de Resend por webhook** (mejora posible, sin tarea; Kamilo 2026-10-30): C# manda por el SMTP de Resend y solo sabe si el servidor acepto el correo, no si rebota ni si llega. Un webhook de Resend a C# dejaria el estado de entrega en `email_logs` y avisaria de direcciones que rebotan.

- [ ] **Aforo por sala en vivo** (idea Kamilo 2026-10-22, para el admin nuevo): personas dentro de cada sala en el totem de sala y en el admin. Hoy solo el Event Pulse lo muestra (pide a la API). `room:occupancy` se quito porque nadie lo escuchaba (BUG-369).
- [ ] Cartel de anuncio sobre el video en celular: solo existe en escritorio (BUG-368).

### Webapp — diferidos por decision al cerrar cada modulo

- [ ] Barra de comandos ⌘K (`W.0-spatial-ui.md:447`)
- [ ] StaggerList y gestos de swipe con haptica (`W.1-setup-auth.md:343`, :364)
- [ ] Usuario sin contraseña que intenta entrar con contraseña: avisarle (`W.1-setup-auth.md:417`; pesa mas desde el registro sin contraseña)
- [ ] Indicador de CapsLock y cuenta regresiva para reenviar el link (`W.1-setup-auth.md:431`, :434)
- [ ] Filtros en la URL para compartir, agenda y social (`W.3-agenda.md:195`, `W.6-social-wall.md:179`)
- [ ] Recap y certificado en pantalla aparte de la webapp (`W.2-home.md:207`)
- [ ] Tarjetas grandes de sugeridos en networking (`W.8-networking.md:142`)
- [ ] Paginas dinamicas del organizador en la webapp (`W.13-faq-documentos-pages.md:80-83`)
- [ ] OG y sitemap de la webapp autenticada (`W.12-polish.md:137-141`)
- [ ] Migrar SSR a TanStack Query infinite cache
- [ ] Aviso de choque cuando dos favoritos caen a la misma hora (`project_w3_agenda_react`)
- [ ] Home terminado con los proximos eventos del organizador; ambiente distinto por estado (`project_webapp_home_v2`)
- [ ] Juegos: subasta de puntos, "¿donde esta el sponsor?", speed-dating (`project_gamification_ideas`; agrupar con B.2)

### Backend nice-to-have (NO bloqueante — verificados 2026-07-14 como NO construidos)

- [ ] **Exporte programado del Data Center: mandar el reporte por correo al destinatario** (2026-12-14, M4e.4). La pantalla pide "Email destinatario (opcional)" y lo guarda, pero ni PHP ni C# lo mandan: el reporte queda solo como aviso de quien lo programo. C# lo porto identico (el correo viaja en los filtros como `_email_to` y nadie lo lee). Hacerlo pide plantilla, texto y propuesta propia; mientras tanto, o se quita el campo de la pantalla o se deja.
- [ ] Search server-side params standardizados
- [ ] AttendeeResource unificado
- [ ] Endpoint cancelar solicitud (`DELETE /contacts/request/{id}`)
- [ ] Score numerico match en suggested-contacts
- [ ] Sort server-side wall `?sort=likes_count`
- [ ] Endpoint paginado leaderboard >50
- [ ] Evento socket `points:awarded {amount, action, total}` informativo
- [ ] Idea (de M4c.6, Kamilo 2026-12-03): preferencias de aviso por tipo (`notification_preferences`: anuncios, logistica, marketing, recordatorios del evento). La tabla existe pero PHP nunca tuvo ruta, pantalla ni lector; hoy solo se respeta `push_session_reminders` (C#). Seria una funcion nueva: pantalla en la app y la webapp y que cada envio la lea

### Analytics tracking — Fase 2 (= decision W.8; no existe infra de analytics aun)
- [ ] `social.profile_opened` · `connection_sent` · `connection_message_added` · `contact_method_clicked` · `profile_closed` · views por sponsor/speaker/sesion

### Nice to have general

> Mover a activo solo si un cliente lo pide explicitamente.

#### App movil — cosmetico/incremental

- [ ] Racha de visitas a la app (streak gamification — dia consecutivo = bonus puntos)
- [ ] Orbe FAQ a Skia shader (reemplazar Reanimated+BlurView, solo cosmetic)
- [ ] Venue + Mapa (depende de si el evento tiene plano)
- [ ] react-native-image-crop-picker: crop circular dark

#### Registro & Acceso avanzado

- [ ] Waitlist (cuando max_attendees se llena)
- [ ] Referral tracking
- [ ] Social login (Google)

#### Comunicacion avanzada

- [ ] WhatsApp Business API (ICE360 lo tiene por $850K COP — evaluar si vale la pena)
- [ ] SMS fallback
- [ ] Email builder visual (Fase 2+)

#### Post-evento

- [ ] Networking follow-up ("Conectaste con X personas")
- [ ] Highlight reel (collage automatico fotos)
- [ ] Event replay (grabaciones post-evento)

#### Seguridad avanzada

- [ ] Anomaly detection — alertar admin (Fase 2+)
- [ ] Backup/Restore de evento (snapshot JSON)

#### Platform Health — Dashboard interno

> Absorbido por B4.5 torre de control y §13 (Pulse, canario). Sin casillas aqui para no duplicar.

#### Documentacion

- [ ] Documentar arquitectura socket
- [ ] White-label: migrar app.json → app.config.js + estructura clients/

#### Features opcionales

- [ ] Wallet digital (.pkpass + Google Wallet)
- [ ] Digital signage (pantallas venue)
- [ ] Badge printing fisico
- [ ] Landing builder Filament (Fase 2+) **[congelado hasta admin .NET]**
- [ ] A/B testing emails (Fase 2+) **[congelado hasta admin .NET]**
- [ ] Juegos Unity en stands (requiere dev Unity separado)

#### Showcase / Demo inversor

- [ ] Panels clickeables, responsive 1920x1080, audio, hints, social wall

#### Fase 3 — SaaS + Monetizacion

- [ ] Multi-tenant, Stripe, Data export GDPR, Juegos Unity bridge
- [ ] Multi-location con tracks (Bancolombia: Colombia + Panama)

---

- [ ] **Mejoras de producto de los puntos (despues de la fase 5, decision Kamilo 2026-11-03).** Al portar `PointsService::tryAward` a C# (M2.6.5a) las reglas quedan identicas a PHP; cualquier cambio de producto (que hacer con acciones sin referencia que hoy no se deduplican, topes por semana, devolver puntos al ocultar un post, si rechazar una foto ya aprobada deberia quitar sus puntos (M2.6.5b los deja, decision Kamilo 2026-11-03), etc.) se discute despues de la fase 5. Incluye posiciones, bonos y acciones nuevas.

## 13. INFRAESTRUCTURA DESPUES DE LA MIGRACION (`ROADMAP-INFRAESTRUCTURA.md:260`; el evento del 6 de diciembre se cayo)

- [ ] Cache de `auth/me` en Next · precarga completa · `data:sync` en vez de `data:invalidate` (refrescar solo lo que cambio) **[congelado hasta SignalR: cambia el protocolo del socket]**
- [ ] Consultas duplicadas de auth · COUNT de branding · re-medir el techo publicado por endpoint
- [ ] Laravel Pulse como panel (capa 2) y canario automatico (capa 3) si no entran con la torre **[congelado hasta admin .NET salvo que se use para el evento (camino b de D.4)]**
- [ ] Pagina de estado publica · niveles de 10.000 · montar en otro proveedor con RTO/RPO
- [ ] Stress 10K (TEST 6-9 del plan viejo: 10K 2 h, failover, export aislado, break point)
- [ ] I.7.9 hermanos del pipeline (actualizar, destruir) + I.7.10 prueba de punta a punta
- [ ] Viejo §6 de abril: Docker Compose, CI/CD blue-green, Data Center en VPS-3 worker headless (reemplazado por B1-B6;
      revisar si algo sigue aplicando al cerrar B2)

---

## 14. CONTEXTO (no son tareas)

### EL EVENTO DE NOVIEMBRE ES DE 5.000 PERSONAS (dato Kamilo 2026-09-13)

> **Lo medido llega a 300 activas** (Nivel 1, agosto). 5.000 personas cae en el
> **Nivel 3 (hasta 2.500 activas, ~$700-1.050/mes) o Nivel 4 (5.000-10.000
> activas, ~$1.300-2.200/mes)** del catalogo, y los dos son DERIVADOS, no
> medidos. Cual de los dos depende de cuantas estan activas a la vez, que es
> justo I.2 (sin medir). **Montar para 5.000 sin medir = improvisar.**

**Infraestructura abierta, reclasificada para 5.000 personas:**

| Para que sirve | Items |
|---|---|
| **Imprescindible para noviembre** | I.7.1 instalacion limpia · I.7.2 wizard · 2FA · I.4 respaldo fuera de DO · I.5 capa 1 alerta externa · I.1b limitador por fallos + rutas publicas por recinto · I.2 medir el ritmo real (decide Nivel 3 o 4 y el costo) · montar Nivel 3/4 y medirlo con carga del tamaño real (login en ola, 5K, red 4G Colombia, caida de nodo con carga, export aislado, admin trabajando con carga D.4.4) · replica de lectura + ROL=admin (Nivel 3 la incluye) · correo masivo con ritmo controlado (hallazgo 8) · juegos en vivo: limitar difusiones + cache del grupo elegible · I.7.3-I.7.8 pipeline con humo, carga y entrega · torre de control + alertas por umbral + logs centralizados + escalar con un comando (con 11+ maquinas, entrar por ssh no es viable) · verificar el 503 de la webapp con una persona |
| **Mejora, no bloquea** | Panel en vivo del servidor (Pulse) · canario automatico · que el tiempo real refresque solo lo que cambio · precarga completa · cache de la sesion en Next · modo registro/evento · runbook y game day periodico · consultas duplicadas y conteos del branding |
| **Despues de noviembre** | Niveles de 10.000 · la promesa escrita por nivel · montar en otro proveedor · pagina de estado publica · modo "evento en curso" · re-medir el techo publicado por endpoint · I.7.9-I.7.10 |

**Hallazgo 8 — el correo tiene techo (2026-09-13).** Resend permite **10
peticiones por segundo por equipo** (docs de Resend; ampliable por solicitud) y
`SendEmailJob` no limita su ritmo (solo `tries=3`, `backoff=60`). Con 5.000
invitaciones o una ola de enlaces de acceso al abrir puertas: 600 correos por
minuto como maximo, y los que choquen con el limite se reintentan 3 veces y se
pierden. Hace falta limitar el ritmo en la cola y pedir ampliacion a Resend
antes del evento.

**Pendientes de agosto que ya estaban resueltos (verificado 2026-09-13):** socket
en cluster (`ecosystem.config.js`: `instances: 'max'`, `cluster`, 2G); el socket
ya no le pide `/auth/me` al backend en cada conexion (ficha compartida en Redis,
`eventos-socket/src/auth.ts`); indices de `live_game_participants` creados.

### Documentos de referencia

| Doc                                       | Contenido                                                        |
| ----------------------------------------- | ---------------------------------------------------------------- |
| `EventOS_Roadmap.md`                      | Fases, sesiones, timeline (v5.1)                                 |
| `docs/COMPLETADO.md`                      | Historial completo                                               |
| `docs/BUG-LOG.md`                         | Bugs historicos                                                  |
| `docs/QA-MASTER.md`                       | Barrido endpoints                                                |
| `docs/PLAN-TAGS-MODULOS.md`               | Plan tags + visibilidad modulos                                  |
| `docs/ROADMAP-UIUX-LANDING.md`            | Spec diseno landing + UI                                         |
| `docs/webapp/PLAN.md`                     | Master plan webapp (reemplaza WEB-APP-PLAN.md legacy)            |
| `docs/webapp/DECISIONS.md`                | ADRs webapp (auth, deploy, PWA, i18n, streaming, responsive)     |
| `docs/webapp/AUTH-SPEC.md`                | Auth detallado: magic link + Bearer Sanctum + refresh            |
| `docs/webapp/RESPONSIVE-SPEC.md`          | 3 disenios dedicados por viewport (no responsive automatico)     |
| `docs/webapp/DESIGN-SYSTEM.md`            | Tokens Lumina Noir + Lux portados desde app movil                |
| `docs/webapp/W.0-W.12-*.md`               | 13 roadmaps modulares DaVinci con counter 0/N                    |
| `docs/ANALISIS-COMPETITIVO.md`            | Cotizaciones, gaps, pricing                                      |
| `docs/WHITE-LABEL.md`                     | App config dinamico                                              |
| `docs/FASE-SEGURIDAD.md`                  | Auditoria OWASP                                                  |
| `docs/DISPONIBILIDAD-HA.md`               | Arquitectura HA DO sao1, deploy, RT invalidation                 |
| `docs/PLAN-STRESS-TEST.md`                | Stress test v2.0 (Hetzner, referencia historica)                 |
| `docs/PLAN-STRESS-TESTDO.md`              | Stress test v2.1 (DO sao1 consolidado, plan definitivo)          |
| `docs/ROADMAP-DATA-CENTER.md`             | Data Center analytics modulo (cerrado)                           |
| `docs/ROADMAP-FILAMENT-PULIDO.md`         | Event Switcher global + UI Enterprise Niveles 1-3                |
| `docs/ROADMAP-RECAP.md`                   | Recap post-evento estilo Wrapped — app movil Fase 1              |
| `docs/ROADMAP-EVENT-PULSE.md`             | Dashboard live standalone (cerrado)                              |
| `docs/ROADMAP-KIOSK.md`                   | Kiosko + Staff check-in                                          |
| `docs/ROADMAP-LIGHTMODE.md`               | Light mode Fases 1-8                                             |
| `docs/ROADMAP-LIVE-MOMENTS.md`            | Ruleta + Sorteo + Trivia (cerrado)                               |
| `docs/ROADMAP-LUX-V2.md`                  | Light mode Lux completo                                          |
| `docs/ROADMAP-MISSION-CONTROL.md`         | Mission Control v4 (cerrado)                                     |
| `docs/ROADMAP-WEBHOOKS.md`                | Webhooks partners (cerrado)                                      |
| `docs/CODEBASE-MAP.md`                    | Mapeo completo 3 repos: 150+ endpoints, socket events, observers |
| `docs/OPTIMISTIC-UI-AUDIT.md`             | 30 acciones auditadas, estado optimistic, gaps                   |
| `docs/GAPS-ANALYSIS.md`                   | Gaps detallados, dedup socket, coordinacion REST+socket          |
| `docs/OPTIMISTIC-UI-PLAN.md`              | Plan 3 semanas: 9 PRs, cross-cutting, metricas                   |
| `docs/BRIEF-CLAUDE-CODE-OPTIMISTIC-UI.md` | Brief original del audit optimistic UI                           |
| `docs/MODULOS.md`                         | 15 modulos + 6 sistemas + admin (v1.0)                           |
