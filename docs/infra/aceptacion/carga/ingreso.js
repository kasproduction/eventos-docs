// Prueba 4 de ACEPTACION-5000: el ingreso de la mañana desde UNA sola red. N personas, repartidas en MINUTOS, hacen lo que hace
// la app: revisan su correo (check-email), piden el enlace (magic-link), esperan el correo (lo atrapa receptor-correo.py en
// los nodos de sockets) y lo abren (verify-magic-link). Escribe /root/t-ingreso.jsonl, una linea por persona:
// {i, pedido_ms, check, enlace, correo_ms, verificado_ms, verif}. Una persona espera su correo hasta ESPERA_MIN minutos.
// Uso: API_URL=https://api.killjoy.pro/api/v1 RECEPTORES=10.116.0.18,10.116.0.19 USERS=5000 MINUTOS=15 node ingreso.js
const fs = require('fs');
const API = process.env.API_URL || 'https://api.killjoy.pro/api/v1';
const RECEPTORES = (process.env.RECEPTORES || '10.116.0.18,10.116.0.19').split(',');
const N = Number(process.env.USERS || 5000), OFFSET = Number(process.env.OFFSET || 0), MIN = Number(process.env.MINUTOS || 15);
const ESPERA = Number(process.env.ESPERA_MIN || 20) * 60000;
const DOMINIO = process.env.DOMINIO || 'loadtest.local', SLUG = process.env.SLUG || 'summit-kasproduction';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
fs.writeFileSync('/root/t-ingreso.jsonl', '');
const J = { 'Content-Type': 'application/json', Accept: 'application/json' };
async function post(ruta, cuerpo) {
  try {
    const r = await fetch(API + ruta, { method: 'POST', headers: J, body: JSON.stringify(cuerpo), signal: AbortSignal.timeout(30000) });
    const t = await r.text(); let d = null; try { d = JSON.parse(t); } catch {}
    return { c: r.status, d };
  } catch { return { c: 'red', d: null }; }
}
async function tokenDe(correo) {
  for (const h of RECEPTORES) {
    try {
      const r = await fetch(`http://${h}:2600/token?email=${encodeURIComponent(correo)}`, { signal: AbortSignal.timeout(5000) });
      if (r.ok) return await r.json();
    } catch {}
  }
  return null;
}
async function persona(i) {
  const correo = `carga${i + 1 + OFFSET}@${DOMINIO}`;
  const f = { i, pedido_ms: Date.now() };
  f.check = (await post('/auth/check-email', { email: correo, event_slug: SLUG })).c;
  f.enlace = (await post('/auth/magic-link', { email: correo, event_slug: SLUG })).c;
  f.enlace_ms = Date.now();
  if (f.enlace === 200 || f.enlace === 201 || f.enlace === 202) {
    const hasta = Date.now() + ESPERA;
    while (Date.now() < hasta) {
      const t = await tokenDe(correo);
      if (t && t.llego_ms >= f.pedido_ms - 1000) {
        f.correo_ms = t.llego_ms;
        const v = await post('/auth/verify-magic-link', { token: t.token, device_name: 'aceptacion' });
        f.verif = v.c; f.verificado_ms = Date.now();
        break;
      }
      await sleep(3000);
    }
  }
  fs.appendFileSync('/root/t-ingreso.jsonl', JSON.stringify(f) + '\n');
}
(async () => {
  const paso = (MIN * 60000) / N, todas = [];
  for (let i = 0; i < N; i++) { todas.push(persona(i)); await sleep(paso); }
  await Promise.all(todas);
  process.exit(0);
})();
