// Prueba 9 de ACEPTACION-5000: USERS personas registran una suscripcion de Web Push que apunta al receptor de prueba
// (receptor-push.py), con llaves validas. Uso: API_URL=https://api.killjoy.pro/api/v1 RECEPTOR=http://10.116.0.21:2700 USERS=5000 node suscribir.js
const crypto = require('crypto'); const fs = require('fs');
const API = process.env.API_URL || 'https://api.killjoy.pro/api/v1', REC = process.env.RECEPTOR;
const N = Number(process.env.USERS || 5000), OFFSET = Number(process.env.OFFSET || 0), SALTO = Number(process.env.SALTO || 100);
const tokens = JSON.parse(fs.readFileSync(__dirname + '/tokens.json', 'utf8')).tokens;
const ecdh = crypto.createECDH('prime256v1'); ecdh.generateKeys();
const keys = { p256dh: ecdh.getPublicKey().toString('base64url'), auth: crypto.randomBytes(16).toString('base64url') };
(async () => {
  const c = {};
  for (let i = 0; i < N; i += 50) {
    await Promise.all(Array.from({ length: Math.min(50, N - i) }, async (_, k) => {
      const n = i + k + OFFSET;
      try {
        const r = await fetch(`${API}/auth/web-push-subscription`, { method: 'POST',
          headers: { Authorization: `Bearer ${tokens[(n + SALTO) % tokens.length].token}`, 'Content-Type': 'application/json', Accept: 'application/json' },
          body: JSON.stringify({ event_id: 1, endpoint: `${REC}/push/${n}`, keys }) });
        await r.text(); c[r.status] = (c[r.status] || 0) + 1;
      } catch { c.red = (c.red || 0) + 1; }
    }));
  }
  console.log(JSON.stringify(c));
})();
