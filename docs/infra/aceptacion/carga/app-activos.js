// Prueba 12 de ACEPTACION-5000: USERS personas usan la APP (pide los datos a la API con su token), una pantalla cada 20-40 s,
// con las mismas pantallas y pesos de evento-en-vivo.js. Escribe /root/t-app.jsonl ("fin_ms,ms,ok"), como web-activos.js.
// Uso: API_URL=https://api.killjoy.pro/api/v1 USERS=1000 OFFSET=0 MINUTOS=15 node app-activos.js
const fs = require('fs');
const API = process.env.API_URL || 'https://api.killjoy.pro/api/v1';
const N = Number(process.env.USERS || 1000), OFFSET = Number(process.env.OFFSET || 0), MIN = Number(process.env.MINUTOS || 15);
const SALTO = Number(process.env.SALTO || 100), EV = Number(process.env.EVENT_ID || 1);
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const PANTALLAS = [['agenda', 30], ['wall', 20], ['speakers', 15], ['sponsors', 10], ['leaderboard', 10], ['announcements', 8], ['my-passport', 4], ['attendees', 3]];
const TOTAL = PANTALLAS.reduce((a, p) => a + p[1], 0);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let buf = [], vivo = true;
fs.writeFileSync('/root/t-app.jsonl', '');
setInterval(() => { if (buf.length) { fs.appendFileSync('/root/t-app.jsonl', buf.join('\n') + '\n'); buf = []; } }, 2000);
function ruta() { let n = Math.random() * TOTAL; for (const [r, p] of PANTALLAS) { n -= p; if (n <= 0) return r; } return 'agenda'; }
async function persona(i) {
  const t = tokens[(i + OFFSET + SALTO) % tokens.length].token;
  await sleep(Math.random() * 30000);
  while (vivo) {
    const t0 = Date.now(); let ok = 0;
    try {
      const r = await fetch(`${API}/events/${EV}/${ruta()}`, { headers: { Authorization: `Bearer ${t}`, Accept: 'application/json' }, signal: AbortSignal.timeout(10000) });
      await r.text(); ok = r.status === 200 ? 1 : 0;
    } catch { ok = 0; }
    buf.push(`${Date.now()},${Date.now() - t0},${ok}`);
    await sleep(20000 + Math.random() * 20000);
  }
}
(async () => {
  for (let i = 0; i < N; i++) persona(i);
  await sleep(MIN * 60000); vivo = false; await sleep(11000);
  fs.appendFileSync('/root/t-app.jsonl', buf.join('\n') + (buf.length ? '\n' : ''));
  process.exit(0);
})();
