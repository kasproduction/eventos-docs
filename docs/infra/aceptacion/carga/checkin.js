// Prueba 10 de ACEPTACION-5000: 4 puertas, cada una con su staff, escanean el QR de las personas. Primero cada persona pide su
// QR (lo que muestra la app); despues las puertas escanean al ritmo de TRAMOS ("por_segundo:segundos,..." entre las 4).
// Al final re-escanea 100 ya ingresadas para comprobar que no entran dos veces. Escribe /root/t-checkin.jsonl ("fin_ms,ms,codigo").
// Uso: API_URL=https://api.killjoy.pro/api/v1 STAFF=t1,t2,t3,t4 USERS=2000 TRAMOS=1.4:300,4:120 node checkin.js
const fs = require('fs');
const API = process.env.API_URL || 'https://api.killjoy.pro/api/v1';
const STAFF = (process.env.STAFF || '').split(',').filter(Boolean);
const N = Number(process.env.USERS || 2000), SALTO = Number(process.env.SALTO || 200);
const TRAMOS = (process.env.TRAMOS || '1.4:300,4:120').split(',').map((t) => t.split(':').map(Number));
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const J = (t) => ({ Authorization: `Bearer ${t}`, 'Content-Type': 'application/json', Accept: 'application/json' });
const salida = [];
async function escanear(puerta, qr) {
  const t0 = Date.now(); let c;
  try {
    const r = await fetch(`${API}/checkin`, { method: 'POST', headers: J(STAFF[puerta % STAFF.length]), body: JSON.stringify({ qr_token: qr, event_id: 1 }), signal: AbortSignal.timeout(30000) });
    await r.text(); c = r.status;
  } catch { c = 'red'; }
  salida.push(`${Date.now()},${Date.now() - t0},${c}`);
  return c;
}
// El QR cambia cada minuto (IngresoAlEvento.SegundosDeLaVentana): la persona lo pide justo antes de llegar a la puerta.
async function qrDe(i) {
  try {
    const r = await fetch(`${API}/me/qr?event_id=1`, { headers: J(tokens[(i + SALTO) % tokens.length].token), signal: AbortSignal.timeout(30000) });
    const d = await r.json(); return (d.data || d).token || null;
  } catch { return null; }
}
(async () => {
  const qrs = [];
  let k = 0; const todas = [];
  for (const [ritmo, segundos] of TRAMOS) {
    const fin = Date.now() + segundos * 1000;
    while (Date.now() < fin && k < N) {
      const i = k++;
      todas.push(qrDe(i).then((q) => { qrs[i] = q; return q ? escanear(i % 4, q) : null; }));
      await sleep(1000 / ritmo);
    }
  }
  await Promise.all(todas);
  for (let j = 0; j < Math.min(100, k); j++) qrs[j] = await qrDe(j);
  const repetidos = {};
  for (let j = 0; j < Math.min(100, k); j++) { const c = await escanear(j % 4, qrs[j]); repetidos[c] = (repetidos[c] || 0) + 1; }
  fs.writeFileSync('/root/t-checkin.jsonl', salida.slice(0, k).join('\n') + '\n');
  fs.writeFileSync('/root/t-checkin-fin.json', JSON.stringify({ escaneados: k, re_escaneo: repetidos }));
  process.exit(0);
})();
