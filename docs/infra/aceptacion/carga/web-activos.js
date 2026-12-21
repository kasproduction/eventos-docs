// Prueba 1 y 12 de ACEPTACION-5000: N personas entran por la webapp y navegan (una pantalla cada 20-40 s), repartidas en
// varias maquinas de carga con OFFSET. Cada pantalla se anota en /root/t-web.jsonl ("fin_ms,ms,ok") para que la bateria una
// las maquinas y calcule por ventana. Fallo = no 200, error de red o mas de 10 s.
// La sesion se arma con los tokens sembrados (la cookie de la webapp es eventos_auth = el token de la API): el ingreso con
// contraseña o enlace se mide aparte en la prueba 4. INGRESO=clave usa el login de la webapp (0,8 s de CPU por persona).
// Uso: WEB_URL=https://app.killjoy.pro USERS=1667 OFFSET=0 MINUTOS=10 node web-activos.js
const fs = require('fs');
const WEB_URL = process.env.WEB_URL || 'http://localhost:3000';
const USERS = Number(process.env.USERS || 200);
const OFFSET = Number(process.env.OFFSET || 0);
const MINUTOS = Number(process.env.MINUTOS || 5);
const LOCALE = process.env.LOCALE || 'es';
const CLAVE = process.env.CLAVE || 'CargaWebapp2026';
const DOMINIO = process.env.DOMINIO || 'loadtest.local';
const RITMO_INGRESO = Number(process.env.RITMO_INGRESO || 20);
const SALIDA = process.env.SALIDA || '/root/t-web.jsonl';
const INGRESO = process.env.INGRESO || 'token';
const TOKENS = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const PANTALLAS = [
  { ruta: 'agenda', peso: 30 }, { ruta: 'social', peso: 20 }, { ruta: 'speakers', peso: 15 }, { ruta: 'sponsors', peso: 10 },
  { ruta: 'desafio', peso: 10 }, { ruta: 'anuncios', peso: 8 }, { ruta: 'perfil', peso: 4 }, { ruta: 'home', peso: 3 },
];
const TOTAL = PANTALLAS.reduce((a, p) => a + p.peso, 0);
function pantallaAlAzar() {
  let n = Math.random() * TOTAL;
  for (const p of PANTALLAS) { n -= p.peso; if (n <= 0) return p.ruta; }
  return 'home';
}
function extraerCookie(res) {
  return (res.headers.getSetCookie?.() ?? []).map((c) => c.split(';')[0].trim()).filter(Boolean).join('; ');
}

const ingresos = { ok: 0, error: 0, codigos: {} };
let buffer = [];
fs.writeFileSync(SALIDA, '');
setInterval(() => { if (buffer.length) { fs.appendFileSync(SALIDA, buffer.join('\n') + '\n'); buffer = []; } }, 2000);

async function entrar(i) {
  if (INGRESO === 'token') { ingresos.ok++; return `eventos_auth=${encodeURIComponent(TOKENS[(i + OFFSET) % TOKENS.length].token)}`; }
  const email = `carga${i + 1 + OFFSET}@${DOMINIO}`;
  try {
    const res = await fetch(`${WEB_URL}/api/auth/login`, {
      method: 'POST', headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({ email, password: CLAVE }), signal: AbortSignal.timeout(30000),
    });
    ingresos.codigos[res.status] = (ingresos.codigos[res.status] || 0) + 1;
    await res.text();
    const cookie = res.ok ? extraerCookie(res) : '';
    if (!cookie) { ingresos.error++; return null; }
    ingresos.ok++; return cookie;
  } catch (e) { ingresos.error++; ingresos.codigos.red = (ingresos.codigos.red || 0) + 1; return null; }
}

let navegando = true;
async function verPantalla(cookie) {
  const t0 = Date.now(); let ok = 0;
  try {
    const res = await fetch(`${WEB_URL}/${LOCALE}/${pantallaAlAzar()}`, {
      headers: { Cookie: cookie, Accept: 'text/html' }, redirect: 'manual', signal: AbortSignal.timeout(10000),
    });
    await res.text();
    ok = res.status === 200 ? 1 : 0;
  } catch { ok = 0; }
  const fin = Date.now();
  buffer.push(`${fin},${fin - t0},${ok}`);
}
function persona(cookie) {
  (async () => {
    await sleep(Math.random() * 30000);
    while (navegando) { await verPantalla(cookie); await sleep(20000 + Math.random() * 20000); }
  })();
}

(async () => {
  const cookies = [];
  for (let i = 0; i < USERS; i += (INGRESO === 'token' ? USERS : RITMO_INGRESO)) {
    const lote = [];
    for (let j = i; j < Math.min(i + (INGRESO === 'token' ? USERS : RITMO_INGRESO), USERS); j++) lote.push(entrar(j));
    for (const c of await Promise.all(lote)) if (c) cookies.push(c);
    await sleep(1000);
  }
  fs.writeFileSync(SALIDA.replace('.jsonl', '-ingreso.json'), JSON.stringify({ fin_ingreso_ms: Date.now(), ...ingresos }));
  console.log(`entraron ${ingresos.ok}/${USERS}`, JSON.stringify(ingresos.codigos));
  cookies.forEach(persona);
  await sleep(MINUTOS * 60000);
  navegando = false;
  await sleep(11000);
  fs.appendFileSync(SALIDA, buffer.join('\n') + (buffer.length ? '\n' : ''));
  process.exit(0);
})();
