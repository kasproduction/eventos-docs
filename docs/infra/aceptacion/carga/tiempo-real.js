// Pruebas 2, 3, 5, 6 y 12 de ACEPTACION-5000: N personas conectadas al hub dentro del evento y de la sesion. Anota cada aviso
// que recibe en /root/t-rt.jsonl ("evento,epoch_ms,persona") y cada 1 s cuantas estan conectadas en /root/t-rt-con.log
// ("epoch_ms conectadas"), para medir la reconexion. Con WRITERS > 0, esas personas escriben en el chat a RITMO_CHAT mensajes
// por segundo entre todas (de esta maquina); cada mensaje lleva su hora y la persona 0 anota cuando le llega cada uno en
// /root/t-chat.jsonl ("enviado_ms,recibido_ms").
// Uso: SOCKET_URL=https://socket.killjoy.pro USERS=1667 OFFSET=0 MINUTOS=10 node tiempo-real.js
const fs = require('fs');
const { io } = require('./hub.cjs');
const URL = process.env.SOCKET_URL || 'https://socket.killjoy.pro';
const N = Number(process.env.USERS || 1000), OFFSET = Number(process.env.OFFSET || 0);
const MIN = Number(process.env.MINUTOS || 10), SES = Number(process.env.SESSION_ID || 1), EV = Number(process.env.EVENT_ID || 1);
const W = Number(process.env.WRITERS || 0), RITMO = Number(process.env.RITMO_CHAT || 0);
const SALTO = Number(process.env.SALTO || 100); // los 100 primeros tokens son del canario y del operador
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const EVENTOS = ['game:launched', 'game:question', 'game:round-result', 'game:finished', 'poll:new', 'poll:closed', 'poll:updated',
  'question:approved', 'question:upvoted', 'chat:pinned', 'chat:deleted', 'session:config_updated', 'announcement:new',
  'session:started', 'session:ended', 'data:invalidate', 'data:sync', 'checkin:update', 'wall:post'];
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let buf = [], chat = [], conectadas = 0, rebotados = 0;
for (const f of ['/root/t-rt.jsonl', '/root/t-chat.jsonl', '/root/t-rt-con.log']) fs.writeFileSync(f, '');
setInterval(() => {
  if (buf.length) { fs.appendFileSync('/root/t-rt.jsonl', buf.join('\n') + '\n'); buf = []; }
  if (chat.length) { fs.appendFileSync('/root/t-chat.jsonl', chat.join('\n') + '\n'); chat = []; }
  fs.appendFileSync('/root/t-rt-con.log', `${Date.now()} ${conectadas}\n`);
}, 1000);

const lista = [];
function cliente(i) {
  const t = tokens[(i + OFFSET + SALTO) % tokens.length].token;
  const s = io(URL, { auth: { token: t }, transports: ['websocket'], reconnection: true });
  s.on('connect', () => { conectadas++; s.emit('join:event', { eventId: EV }); s.emit('join:session', { sessionId: SES }); });
  s.on('disconnect', () => { conectadas--; });
  for (const ev of EVENTOS) s.on(ev, (m) => {
    const nombre = (ev === 'data:invalidate' || ev === 'data:sync') && m && m.entity ? `${ev} ${m.entity}` : ev;
    buf.push(`${nombre},${Date.now()},${i + OFFSET}`);
  });
  if (i === 0) s.on('chat:message', (m) => {
    const txt = (m && (m.message || m.body || (m.data && m.data.message))) || '';
    const k = /aceptacion (\d{13})/.exec(txt);
    if (k) chat.push(`${k[1]},${Date.now()}`);
  });
  s.on('error', (e) => { if (String(e).includes('RATE')) rebotados++; });
  lista.push(s);
  return s;
}
(async () => {
  for (let i = 0; i < N; i += 100) { for (let j = i; j < Math.min(N, i + 100); j++) cliente(j); await sleep(1000); }
  if (W > 0 && RITMO > 0) {
    let k = 0;
    setInterval(() => {
      const s = lista[1 + (k++ % Math.min(W, lista.length - 1))];
      if (s && s.connected) s.emit('chat:send', { sessionId: SES, message: `aceptacion ${Date.now()}` });
    }, 1000 / RITMO);
  }
  await sleep(MIN * 60000);
  fs.writeFileSync('/root/t-rt-fin.json', JSON.stringify({ rebotados }));
  await sleep(1500);
  process.exit(0);
})();
