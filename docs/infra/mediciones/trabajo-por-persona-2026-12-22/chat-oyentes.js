// C13: N personas conectadas al hub dentro de la sesion, solo escuchando el chat. Entienden las dos formas: `chat:message` (uno por
// envio, lo de hoy) y `chat:messages` (una lista por envio, el prototipo). Cada segundo anotan en oyentes-<OFFSET>.log
// "epoch_ms conectadas envios mensajes" (lo que recibieron entre todas en ese segundo). La primera persona del proceso con
// OFFSET=0 anota cada mensaje en chat-recibidos.jsonl ("enviado_ms,recibido_ms"): el atraso.
// Uso: SOCKET_URL=http://127.0.0.1:8085 USERS=1500 OFFSET=0 SALTO=600 MINUTOS=6 DIR=/ruta node chat-oyentes.js
const fs = require('fs');
const { io } = require('./hub.cjs');
const URL = process.env.SOCKET_URL, DIR = process.env.DIR || '.';
const N = Number(process.env.USERS || 1000), OFFSET = Number(process.env.OFFSET || 0), SALTO = Number(process.env.SALTO || 600);
const MIN = Number(process.env.MINUTOS || 6), SES = Number(process.env.SESSION_ID || 1), EV = Number(process.env.EVENT_ID || 1);
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let conectadas = 0, envios = 0, mensajes = 0, atrasos = [];
const registro = `${DIR}/oyentes-${OFFSET}.log`;
fs.writeFileSync(registro, '');
if (OFFSET === 0) fs.writeFileSync(`${DIR}/chat-recibidos.jsonl`, '');
setInterval(() => {
  fs.appendFileSync(registro, `${Date.now()} ${conectadas} ${envios} ${mensajes}\n`); envios = 0; mensajes = 0;
  if (atrasos.length) { fs.appendFileSync(`${DIR}/chat-recibidos.jsonl`, atrasos.join('\n') + '\n'); atrasos = []; }
}, 1000);
function anotar(m, ahora) {
  const k = /aceptacion (\d{13})/.exec((m && m.message) || '');
  if (k) atrasos.push(`${k[1]},${ahora}`);
}
function cliente(i) {
  const s = io(URL, { auth: { token: tokens[(i + OFFSET + SALTO) % tokens.length].token }, transports: ['websocket'], reconnection: true });
  const primera = i === 0 && OFFSET === 0;
  s.on('connect', () => { conectadas++; s.emit('join:event', { eventId: EV }); s.emit('join:session', { sessionId: SES }); });
  s.on('disconnect', () => { conectadas--; });
  s.on('chat:message', (m) => { envios++; mensajes++; if (primera) anotar(m, Date.now()); });
  s.on('chat:messages', (lista) => { envios++; mensajes += lista.length; if (primera) { const ahora = Date.now(); for (const m of lista) anotar(m, ahora); } });
}
(async () => {
  for (let i = 0; i < N; i += 100) { for (let j = i; j < Math.min(N, i + 100); j++) cliente(j); await sleep(1000); }
  await sleep(MIN * 60000);
  process.exit(0);
})();
