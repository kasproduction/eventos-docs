// Abre cada pantalla de la webapp con una persona distinta (sin nada guardado de ella) y cuenta los pedidos que llegan a
// la Api por el registrador (5231). Uso (desde eventos-web): node tmp-pantallas.mjs <grupo> <salida.json>
import { chromium } from "@playwright/test";
import fs from "node:fs";

const DIR = "C:/Users/Kasproduction/AppData/Local/Temp/claude/s/734907130758/scratchpad/medir/";
const [grupo, salida] = process.argv.slice(2);
const tokens = fs.readFileSync(DIR + "tokens.txt", "utf8").trim().split(/\r?\n/);
const staff = fs.readFileSync(DIR + "token-staff.txt", "utf8").trim();
const LOG = DIR + "pedidos.jsonl";
const W = "http://localhost:3000";
const E = "/admin/eventos/1";

const RUTAS = {
  asistente: ["/es/home", "/es/agenda", "/es/mi-agenda", "/es/session/240", "/es/session-stream/240", "/es/live",
    "/es/anuncios", "/es/documentos", "/es/speakers", "/es/speaker/19", "/es/sponsors", "/es/sponsor/1", "/es/social",
    "/es/networking", "/es/attendee/1", "/es/desafio", "/es/encuestas", "/es/faq", "/es/soporte", "/es/about", "/es/perfil",
    "/es/mi-qr", "/es/paginas", "/es/paginas/1"],
  publico: ["/es/e/summit-empresarial-2026", "/es/login"],
  panel: ["/admin", E, `${E}/agenda`, `${E}/asistentes`, `${E}/anuncios`, `${E}/modulos`, `${E}/social`, `${E}/gamificacion`,
    `${E}/speakers`, `${E}/sponsors`, `${E}/entrada`, `${E}/identidad`, `${E}/encuestas`, `${E}/soporte`, `${E}/staff`],
};

const lineas = () => fs.existsSync(LOG) ? fs.readFileSync(LOG, "utf8").split("\n").filter(Boolean).length : 0;
const leer = (desde) => fs.readFileSync(LOG, "utf8").split("\n").filter(Boolean).slice(desde).map((l) => JSON.parse(l));

const navegador = await chromium.launch();
const resultados = [];
let i = 0;
for (const ruta of RUTAS[grupo]) {
  const ctx = await navegador.newContext({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  if (grupo === "asistente") {
    await ctx.addCookies([{ name: "eventos_auth", value: tokens[i++ % tokens.length], domain: "localhost", path: "/", httpOnly: true }]);
  } else if (grupo === "panel") {
    await ctx.addCookies([{ name: "eventos_admin", value: staff, domain: "localhost", path: "/", httpOnly: true }]);
  }
  await ctx.addInitScript(() => localStorage.setItem("eventos:showcase-seen:1", new Date().toISOString()));
  const pagina = await ctx.newPage();
  const desde = lineas();
  const t = Date.now();
  let estado = 0;
  try {
    const r = await pagina.goto(W + ruta, { waitUntil: "load", timeout: 30000 });
    estado = r?.status() ?? 0;
  } catch (e) { estado = "error"; }
  const carga = Date.now() - t;
  await pagina.waitForTimeout(6000); // lo que pide el cliente al montar y la precarga en reposo
  const final = pagina.url().replace(W, "");
  const pedidos = leer(desde);
  await ctx.close();
  const porRuta = {};
  for (const p of pedidos) { const k = `${p.m} ${p.p.split("?")[0]}`; porRuta[k] = (porRuta[k] ?? 0) + 1; }
  const fila = { ruta, final, estado, carga, pedidos: pedidos.length, msApi: Math.round(pedidos.reduce((s, p) => s + p.ms, 0)), porRuta };
  console.log(estado, pedidos.length, carga, ruta, final !== ruta ? "-> " + final : "");
  resultados.push(fila);
}
await navegador.close();
fs.writeFileSync(salida, JSON.stringify(resultados, null, 1));
