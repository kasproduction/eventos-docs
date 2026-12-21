// Registrador de pedidos: escucha en 5231 y pasa todo a la Api de C# en 5230. Anota cada pedido (JSONL) para contar
// cuantos pedidos hace cada pantalla. Uso: node proxy-registro.mjs <archivo.jsonl>
import http from "node:http";
import fs from "node:fs";

const salida = fs.createWriteStream(process.argv[2] ?? "pedidos.jsonl", { flags: "a" });
const DESTINO = { host: "127.0.0.1", port: 5230 };

const servidor = http.createServer((req, res) => {
  const inicio = process.hrtime.bigint();
  const sub = http.request(
    { ...DESTINO, method: req.method, path: req.url, headers: { ...req.headers, host: "localhost:5230" } },
    (r) => {
      res.writeHead(r.statusCode ?? 502, r.headers);
      r.pipe(res);
      r.on("end", () => {
        const ms = Number(process.hrtime.bigint() - inicio) / 1e6;
        salida.write(JSON.stringify({
          t: Date.now(), m: req.method, p: req.url, s: r.statusCode, ms: Math.round(ms * 10) / 10,
          ua: (req.headers["user-agent"] ?? "").slice(0, 40), marca: req.headers["x-medicion"] ?? null,
        }) + "\n");
      });
    },
  );
  sub.on("error", (e) => { res.writeHead(502); res.end(String(e)); });
  req.pipe(sub);
});
servidor.on("upgrade", (req, socket) => socket.destroy());
servidor.listen(5231, "127.0.0.1", () => console.log("registrador en 5231 -> 5230"));
