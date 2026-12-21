// Costo por pedido: para cada pedido de la lista, N repeticiones de a una; consultas y tiempo de MySQL de las conexiones
// de la Api (MySqlConnector, performance_schema) y procesador del proceso de la Api. Resta lo que la Api gasta sola en reposo.
// Uso: node costo.mjs <lista.json> <salida.json> [N]
import { execFileSync } from "node:child_process";
import fs from "node:fs";

const MYSQL = "C:/laragon/bin/mysql/mysql-8.4.3-winx64/bin/mysql.exe";
const [lista, salida, nTexto] = process.argv.slice(2);
const N = Number(nTexto ?? 30);
const tokens = fs.readFileSync(new URL("./tokens.txt", import.meta.url), "utf8").trim().split(/\r?\n/);
let turno = 0;
let contador = 0;
const BASE = "http://127.0.0.1:5230";

function sql(q) {
  return execFileSync(MYSQL, ["-uroot", "-N", "-B", "-e", q], { encoding: "utf8" }).trim();
}
const HILOS = `select t.THREAD_ID from performance_schema.threads t join performance_schema.session_connect_attrs a
  on a.PROCESSLIST_ID=t.PROCESSLIST_ID and a.ATTR_NAME='_client_name' and a.ATTR_VALUE='MySqlConnector'`;
function foto() {
  const r = sql(`select ifnull(sum(COUNT_STAR),0), ifnull(sum(SUM_TIMER_WAIT),0) from
    performance_schema.events_statements_summary_by_thread_by_event_name where EVENT_NAME in
    ('statement/sql/select','statement/sql/insert','statement/sql/update','statement/sql/delete','statement/sql/insert_select',
    'statement/sql/replace','statement/sql/begin','statement/sql/commit') and THREAD_ID in (${HILOS})`).split("\t");
  return { consultas: Number(r[0]), tiempoPs: Number(r[1]) };
}
function digests() {
  const filas = sql(`select DIGEST, COUNT_STAR, left(replace(replace(DIGEST_TEXT,'\\n',' '),'\\t',' '),160)
    from performance_schema.events_statements_summary_by_digest where SCHEMA_NAME='eventos_db'
    and DIGEST_TEXT not like '%performance_schema%' and DIGEST_TEXT not like 'SET NAMES%'`).split("\n").filter(Boolean);
  return new Map(filas.map((f) => { const [d, c, t] = f.split("\t"); return [d, { c: Number(c), t }]; }));
}
const PID = Number(execFileSync("powershell", ["-NoProfile", "-Command",
  "(Get-NetTCPConnection -State Listen -LocalPort 5230 | Select-Object -First 1).OwningProcess"], { encoding: "utf8" }).trim());
function cpuMs() {
  return Number(execFileSync("powershell", ["-NoProfile", "-Command",
    `(Get-Process -Id ${PID}).TotalProcessorTime.TotalMilliseconds`], { encoding: "utf8" }).trim().replace(",", "."));
}
async function pedir(p) {
  const t = performance.now();
  const r = await fetch(BASE + p.ruta, {
    method: p.metodo ?? "GET",
    headers: { Authorization: `Bearer ${p.token ?? tokens[turno++ % tokens.length]}`, Accept: "application/json", "Content-Type": "application/json" },
    body: p.cuerpo ? JSON.stringify(p.cuerpo).replaceAll("{n}", String(Date.now()) + String(contador++)) : undefined,
  });
  await r.arrayBuffer();
  return { s: r.status, ms: performance.now() - t };
}

// Reposo: lo que la Api consulta sola (vigilante, hub) por segundo.
const r0 = foto(), c0 = cpuMs(), t0 = Date.now();
await new Promise((ok) => setTimeout(ok, 15000));
const r1 = foto(), c1 = cpuMs(), dt0 = (Date.now() - t0) / 1000;
const reposo = { consultasPorS: (r1.consultas - r0.consultas) / dt0, cpuMsPorS: (c1 - c0) / dt0 };
console.log("reposo", reposo);

const pedidos = JSON.parse(fs.readFileSync(lista, "utf8"));
const resultados = [];
for (const p of pedidos) {
  for (let i = 0; i < 3; i++) await pedir(p); // calentar
  const d0 = digests(), a = foto(), ca = cpuMs(), ta = Date.now();
  const tiempos = []; let estado = 0;
  for (let i = 0; i < N; i++) { const r = await pedir(p); tiempos.push(r.ms); estado = r.s; }
  const b = foto(), cb = cpuMs(), d1 = digests(), dt = (Date.now() - ta) / 1000;
  tiempos.sort((x, y) => x - y);
  const consultas = (b.consultas - a.consultas - reposo.consultasPorS * dt) / N;
  const cpu = (cb - ca - reposo.cpuMsPorS * dt) / N;
  const detalle = [];
  for (const [d, v] of d1) { const antes = d0.get(d)?.c ?? 0; const x = (v.c - antes) / N; if (x >= 0.5) detalle.push({ veces: Math.round(x * 10) / 10, sql: v.t }); }
  detalle.sort((x, y) => y.veces - x.veces);
  const fila = { nombre: p.nombre ?? p.ruta, ruta: p.ruta, estado, consultas: Math.round(consultas * 10) / 10,
    msBase: Math.round(((b.tiempoPs - a.tiempoPs) / 1e9 / N) * 100) / 100, cpuMs: Math.round(cpu * 10) / 10,
    p50: Math.round(tiempos[Math.floor(N / 2)]), detalle: detalle.slice(0, 12) };
  console.log(fila.estado, fila.consultas, fila.msBase, fila.cpuMs, fila.p50, fila.nombre);
  resultados.push(fila);
}
fs.writeFileSync(salida, JSON.stringify({ reposo, N, resultados }, null, 1));
