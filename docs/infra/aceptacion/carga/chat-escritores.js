// Prueba 6 de ACEPTACION-5000: W personas escriben en el chat de la sesion subiendo el ritmo por tramos (RITMOS, mensajes por
// segundo entre todas, TRAMO segundos cada uno). Cada mensaje lleva "aceptacion <hora>" para que quien escucha (tiempo-real.js)
// mida cuanto tardo. Escribe /root/t-chat-env.jsonl ("tramo,enviado_ms") y /root/t-chat-rebote.log (avisos de limite).
// Uso: SOCKET_URL=https://socket.killjoy.pro WRITERS=1500 RITMOS=25,50,100,200 TRAMO=90 node chat-escritores.js
const fs = require('fs');
const { io } = require('./hub.cjs');
const URL = process.env.SOCKET_URL || 'https://socket.killjoy.pro';
const W = Number(process.env.WRITERS || 1500), SES = Number(process.env.SESSION_ID || 1), EV = Number(process.env.EVENT_ID || 1);
const RITMOS = (process.env.RITMOS || '25,50,100,200').split(',').map(Number), TRAMO = Number(process.env.TRAMO || 90);
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
fs.writeFileSync('/root/t-chat-env.jsonl', ''); fs.writeFileSync('/root/t-chat-rebote.log', '');
const lista = [];
let tramo = 0, rebotes = 0, env = [];
setInterval(() => { if (env.length) { fs.appendFileSync('/root/t-chat-env.jsonl', env.join('\n') + '\n'); env = []; } }, 1000);
(async () => {
  for (let i = 0; i < W; i++) {
    const s = io(URL, { auth: { token: tokens[i % tokens.length].token }, transports: ['websocket'], reconnection: true });
    s.on('connect', () => { s.emit('join:event', { eventId: EV }); s.emit('join:session', { sessionId: SES }); });
    s.on('error', (e) => { rebotes++; fs.appendFileSync('/root/t-chat-rebote.log', `${Date.now()} ${tramo} ${String(e).slice(0, 80)}\n`); });
    lista.push(s);
    if (i % 100 === 99) await sleep(1000);
  }
  await sleep(10000);
  let k = 0;
  for (const r of RITMOS) {
    tramo = r;
    const fin = Date.now() + TRAMO * 1000;
    while (Date.now() < fin) {
      const s = lista[k++ % lista.length];
      if (s.connected) { const t = Date.now(); s.emit('chat:send', { sessionId: SES, message: `aceptacion ${t}` }); env.push(`${r},${t}`); }
      await sleep(1000 / r);
    }
  }
  await sleep(30000);
  fs.writeFileSync('/root/t-chat-fin.json', JSON.stringify({ rebotes }));
  process.exit(0);
})();
