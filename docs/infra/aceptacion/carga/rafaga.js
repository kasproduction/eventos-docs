// Prueba 5 de ACEPTACION-5000: USERS personas (con OFFSET) hacen el mismo pedido repartido en SEGUNDOS (0 = todas a la vez).
// CUERPO es JSON con $I (la persona) que se reemplaza. Escribe /root/t-rafaga.jsonl: "fin_ms,ms,codigo".
// Uso: API_URL=https://api.killjoy.pro/api/v1 RUTA=/events/polls/7/vote CUERPO='{"question_id":9,"option_ids":[21]}' \
//      USERS=1667 OFFSET=0 SEGUNDOS=10 node rafaga.js
const fs = require('fs');
const API = process.env.API_URL || 'https://api.killjoy.pro/api/v1';
const RUTA = process.env.RUTA, CUERPO = process.env.CUERPO || '{}', METODO = process.env.METODO || 'POST';
const N = Number(process.env.USERS || 1000), OFFSET = Number(process.env.OFFSET || 0), S = Number(process.env.SEGUNDOS || 0);
const SALTO = Number(process.env.SALTO || 100);
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const salida = [];
async function uno(i) {
  const t0 = Date.now(); let c;
  try {
    const r = await fetch(API + RUTA, {
      method: METODO, signal: AbortSignal.timeout(30000),
      headers: { Authorization: `Bearer ${tokens[(i + OFFSET + SALTO) % tokens.length].token}`, 'Content-Type': 'application/json', Accept: 'application/json' },
      body: METODO === 'GET' ? undefined : CUERPO.replace(/\$I/g, String((i + OFFSET) % 3)),
    });
    await r.text(); c = r.status;
  } catch { c = 'red'; }
  salida.push(`${Date.now()},${Date.now() - t0},${c}`);
}
(async () => {
  const todas = [];
  for (let i = 0; i < N; i++) {
    if (S > 0) todas.push(new Promise((r) => setTimeout(() => uno(i).then(r), (i * S * 1000) / N)));
    else todas.push(uno(i));
  }
  await Promise.all(todas);
  fs.writeFileSync('/root/t-rafaga.jsonl', salida.join('\n') + '\n');
  process.exit(0);
})();
