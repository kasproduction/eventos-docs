# Resume una corrida de chat-msi-remoto.sh por tramo (ritmo): cuantos se mandaron, cuantos le llegaron a la primera persona y con
# que atraso, cuantos envios por segundo hizo el hub a toda la sala y cuanto procesador gasto la Api.
import glob, os, sys
R, sala = sys.argv[1], int(sys.argv[2])
env = [l.strip().split(',') for l in open(os.path.join(R, 't-chat-env.jsonl')) if l.strip()]          # tramo, enviado_ms
rec = dict(l.strip().split(',') for l in open(os.path.join(R, 'chat-recibidos.jsonl')) if l.strip())  # enviado_ms -> recibido_ms
seg = {}                                                                                               # segundo -> [envios, mensajes] (a los oyentes)
for f in glob.glob(os.path.join(R, 'oyentes-*.log')):
    for l in open(f):
        t, _, e, m = l.split(); s = int(t) // 1000
        a = seg.setdefault(s, [0, 0]); a[0] += int(e); a[1] += int(m)
cpu = [tuple(map(float, l.split())) for l in open(os.path.join(R, 'cpu-api.log')) if len(l.split()) == 2]
def cpu_entre(a, b):
    d = [c for c in cpu if a <= c[0] <= b]
    return 100 * (d[-1][1] - d[0][1]) / ((d[-1][0] - d[0][0]) / 1000) if len(d) > 1 and d[-1][0] > d[0][0] else 0
tramos = []
for r, t in env:
    if not tramos or tramos[-1][0] != r: tramos.append([r, []])
    tramos[-1][1].append(int(t))
for r, ts in tramos:
    a, b = ts[0], ts[-1]
    at = sorted(int(rec[str(t)]) - t for t in ts if str(t) in rec)
    env_s = sum(v[0] for s, v in seg.items() if a // 1000 <= s <= b // 1000) / max(1, (b - a) / 1000)
    p = lambda q: at[min(len(at) - 1, int(len(at) * q))] if at else -1
    print(f"{r} msg/s: mandados {len(ts)}, le llegaron a la primera persona {len(at)} ({len(ts) - len(at)} sin llegar al corte); "
          f"atraso p50 {p(.5)} ms, p95 {p(.95)} ms, max {at[-1] if at else -1} ms; envios del hub a los oyentes {env_s:,.0f} por segundo; "
          f"procesador de la Api {cpu_entre(a, b):.0f} % de un nucleo")
