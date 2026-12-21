// Correccion 2, medida 5: la misma persona salta entre dos procesos de la webapp (3000 y 3001) en cada pantalla.
import { chromium } from "@playwright/test";
import fs from "node:fs";
const DIR = "C:/Users/Kasproduction/AppData/Local/Temp/claude/s/734907130758/scratchpad/medir/";
const tokens = fs.readFileSync(DIR + "tokens.txt", "utf8").trim().split(/\r?\n/).slice(Number(process.env.DESDE ?? 20), Number(process.env.DESDE ?? 20) + 6);
const LOG = DIR + "pedidos.jsonl";
const n = () => fs.readFileSync(LOG, "utf8").split("\n").filter(Boolean).length;
const RUTA = [["/es/home", 3000], ["/es/agenda", 3001], ["/es/speakers", 3000], ["/es/social", 3001], ["/es/perfil", 3000], ["/es/anuncios", 3001]];
const b = await chromium.launch();
const filas = [];
for (const t of tokens) {
  const c = await b.newContext({ viewport: { width: 390, height: 844 }, isMobile: true });
  for (const p of [3000, 3001]) await c.addCookies([{ name: "eventos_auth", value: t, domain: "localhost", path: "/", httpOnly: true }]);
  const fila = [];
  for (const [ruta, puerto] of RUTA) {
    const pg = await c.newPage(); const d = n();
    await pg.goto(`http://localhost:${puerto}${ruta}`, { waitUntil: "load" }); await pg.waitForTimeout(2500);
    fila.push(n() - d); await pg.close();
  }
  filas.push(fila); await c.close();
}
await b.close();
const prom = RUTA.map((_, i) => filas.reduce((s, f) => s + f[i], 0) / filas.length);
console.log(JSON.stringify({ rutas: RUTA.map((r) => `${r[0]}@${r[1]}`), filas, promedio: prom }));
fs.writeFileSync(DIR + "despues/" + (process.env.SALIDA ?? "salto.json"), JSON.stringify({ rutas: RUTA, filas, promedio: prom }, null, 1));
