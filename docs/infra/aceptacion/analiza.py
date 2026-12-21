"""Une lo que midieron las maquinas de carga y calcula por ventana (ACEPTACION-5000).

python analiza.py web <carpeta> <ventanas.json>
  Lee todos los t-web*.jsonl de la carpeta ("fin_ms,ms,ok") y, por ventana {nombre, desde_ms, hasta_ms}, da pantallas,
  p50, p95, fallos (ok=0) y fallos por mas de 10 s.

python analiza.py cpu <carpeta> <desde_ms> <hasta_ms> [excluir_desde-excluir_hasta ...]
  Lee cpu-<nodo>.log ("epoch_ms porcentaje") y cpu-db.log ("epoch_ms mysql valkey"); da el maximo por rol en la ventana,
  sin los tramos excluidos (los apagones), para la columna "margen".
"""
import glob
import json
import os
import sys


def pct(v, p):
    if not v:
        return 0
    v = sorted(v)
    return v[min(len(v) - 1, int(len(v) * p))]


def web(carpeta, ventanas):
    filas = []
    for f in glob.glob(os.path.join(carpeta, 't-web*.jsonl')):
        for l in open(f, encoding='utf-8'):
            p = l.strip().split(',')
            if len(p) == 3:
                filas.append((int(p[0]), int(p[1]), int(p[2])))
    out = []
    for v in ventanas:
        en = [x for x in filas if v['desde_ms'] <= x[0] < v['hasta_ms']]
        ms = [x[1] for x in en]
        out.append({
            'ventana': v['nombre'], 'pantallas': len(en), 'por_segundo': round(len(en) / max(1, (v['hasta_ms'] - v['desde_ms']) / 1000), 1),
            'p50': pct(ms, 0.5), 'p95': pct(ms, 0.95), 'fallos': sum(1 for x in en if x[2] == 0),
        })
    return out


def rol(nodo):
    n = nodo.replace('eventos-n1-', '')
    return n.rsplit('-', 1)[0] if n[-1].isdigit() and '-' in n else n


def cpu(carpeta, desde, hasta, excluir):
    def dentro(t):
        return desde <= t < hasta and not any(a <= t < b for a, b in excluir)
    maximos = {}
    for f in glob.glob(os.path.join(carpeta, 'cpu-*.log')):
        nodo = os.path.basename(f)[4:-4]
        if nodo == 'db':
            for l in open(f, encoding='utf-8'):
                p = l.split()
                if len(p) == 3 and p[1].isdigit() and dentro(int(p[0])):
                    maximos['mysql'] = max(maximos.get('mysql', 0), int(p[1]))
                    if p[2].isdigit():
                        maximos['valkey'] = max(maximos.get('valkey', 0), int(p[2]))
            continue
        r = rol(nodo)
        for l in open(f, encoding='utf-8'):
            p = l.split()
            if len(p) == 2 and dentro(int(p[0])):
                maximos[r] = max(maximos.get(r, 0), int(p[1]))
    return dict(sorted(maximos.items()))


def avisos(carpeta, lanzados, esperadas):
    """lanzados: [{nombre, evento, desde_ms}]. Por cada uno: personas distintas que lo recibieron en los 20 s siguientes."""
    filas = []
    for f in glob.glob(os.path.join(carpeta, 't-rt*.jsonl')):
        for l in open(f, encoding='utf-8'):
            p = l.strip().rsplit(',', 2)
            if len(p) == 3:
                filas.append((p[0], int(p[1]), p[2]))
    out = []
    for a in lanzados:
        en = [x for x in filas if x[0] == a['evento'] and a['desde_ms'] - 1500 <= x[1] < a['desde_ms'] + 12000]
        quienes = {}
        for x in en:
            quienes.setdefault(x[2], x[1])
        t = sorted(quienes.values())
        out.append({'aviso': a['nombre'], 'recibieron': len(t), 'de': esperadas,
                    'primera_ms': (t[0] - a['desde_ms']) if t else None, 'ultima_ms': (t[-1] - a['desde_ms']) if t else None,
                    'primera_a_ultima_ms': (t[-1] - t[0]) if t else None})
    return out


def reconexion(carpeta, apagon_ms, total):
    """Suma por segundo las conectadas de todas las maquinas; da cuantos segundos tardan en volver a total tras el apagon."""
    por_maquina = []
    for f in glob.glob(os.path.join(carpeta, 't-rt-con*.log')):
        d = {}
        for l in open(f, encoding='utf-8'):
            p = l.split()
            if len(p) == 2:
                d[int(p[0]) // 1000] = int(p[1])
        por_maquina.append(d)
    segs = sorted(set().union(*[set(d) for d in por_maquina]))
    def suma(s):
        return sum(max([v for k, v in d.items() if k <= s] or [0]) if s not in d else d[s] for d in por_maquina)
    ap = apagon_ms // 1000
    if not total:
        total = suma(ap - 1)  # la meta es volver a las que habia antes de la caida
    minimo = min([suma(s) for s in segs if ap <= s <= ap + 60] or [0])
    vuelta = next((s - ap for s in segs if s > ap and suma(s) >= total and any(suma(x) < total for x in segs if ap <= x <= s)), None)
    return {'meta': total, 'antes': suma(ap - 1), 'minimo': minimo, 'segundos_hasta_volver': vuelta, 'al_final': suma(segs[-1]) if segs else 0}


def chat(carpeta, ventanas):
    filas = []
    for f in glob.glob(os.path.join(carpeta, 't-chat*.jsonl')):
        for l in open(f, encoding='utf-8'):
            p = l.strip().split(',')
            if len(p) == 2:
                filas.append((int(p[0]), int(p[1])))
    out = []
    for v in ventanas:
        en = [b - a for a, b in filas if v['desde_ms'] <= a < v['hasta_ms']]
        out.append({'ventana': v['nombre'], 'mensajes_vistos': len(en), 'p50': pct(en, 0.5), 'p95': pct(en, 0.95), 'max': max(en) if en else 0})
    return out


def chat_texto(d):
    c = json.load(open(os.path.join(d, 'chat-resultado.json'), encoding='utf-8'))
    w = {x['ventana']: x for x in json.load(open(os.path.join(d, 'web-resultado.json'), encoding='utf-8'))}
    env = {}
    for l in open(os.path.join(d, 'enviados.jsonl'), encoding='utf-8'):
        r = l.split(',')[0]
        env[r] = env.get(r, 0) + 1
    reb = sum(1 for _ in open(os.path.join(d, 'rebotes.log'), encoding='utf-8'))
    o, maximo = [], None
    for x in c:
        r = x['ventana'].split()[0]
        n = len(glob.glob(os.path.join(d, 't-chat*.jsonl'))) or 1
        o.append(f"{x['ventana']}: enviados {env.get(r, 0)}, vistos {x['mensajes_vistos'] // n} por persona, entrega p50 {x['p50']} ms, "
                 f"p95 {x['p95']} ms, max {x['max']} ms; webapp p50 {w.get(x['ventana'], {}).get('p50')} ms")
        if x['p95'] < 2000:
            maximo = x['ventana']
    o.append(f"maximo con p95 < 2 s: {maximo or 'ninguno'}; avisos de limite a quien escribe: {reb}")
    return '; '.join(o)


def chat_pasa(d):
    c = {x['ventana']: x for x in json.load(open(os.path.join(d, 'chat-resultado.json'), encoding='utf-8'))}
    w = json.load(open(os.path.join(d, 'web-resultado.json'), encoding='utf-8'))
    ok = c['50 msg/s']['p95'] < 2000 and all(x['max'] < 10000 for x in c.values()) and all(x['p50'] < 500 for x in w)
    return 'si' if ok else 'no'


def _checkin(d):
    f = os.path.join(d, 't-checkin.jsonl')
    if not os.path.exists(f):
        return None
    x = [l.strip().split(',') for l in open(f, encoding='utf-8') if l.strip()]
    ms = sorted(int(y[1]) for y in x)
    return {'escaneos': len(x), 'ok': sum(1 for y in x if y[2] in ('200', '201')), 'p95': pct(ms, 0.95)}


def conjunta(d, rv, gv, rt, gt):
    p = json.load(open(os.path.join(d, 'pantallas-resultado.json'), encoding='utf-8'))
    r = json.load(open(os.path.join(d, 'reconexion.json'), encoding='utf-8'))
    av = json.load(open(os.path.join(d, 'avisos-resultado.json'), encoding='utf-8'))
    ch = json.load(open(os.path.join(d, 'chat-resultado.json'), encoding='utf-8'))[0]
    for a in av:
        a['de'] = r['antes']
    return p, r, av, ch, json.loads(rv), int(gv or 0), json.loads(rt), int(gt or 0), _checkin(d)


def conjunta_texto(d, rv, gv, rt, gt, dc):
    p, r, av, ch, rv, gv, rt, gt, ck = conjunta(d, rv, gv, rt, gt)
    o = [f"{x['ventana']}: {x['pantallas']} pantallas web y app ({x['por_segundo']}/s), p50 {x['p50']} ms, p95 {x['p95']} ms, {x['fallos']} fallos" for x in p]
    o += [f"aviso {a['aviso']}: {a['recibieron']} de {a['de']}, de la primera a la ultima {a['primera_a_ultima_ms']} ms" for a in av]
    o.append(f"reconexion: de {r['antes']} a {r['minimo']}, de vuelta a los {r['segundos_hasta_volver']} s")
    o.append(f"encuesta: {rv['aceptados']} aceptados de {rv['pedidos']}, {gv} guardados, p95 {rv['p95']} ms; trivia: {rt['aceptados']} de {rt['pedidos']}, {gt} guardadas, p95 {rt['p95']} ms")
    o.append(f"chat a 50 msg/s: p95 {ch['p95']} ms, max {ch['max']} ms")
    if ck:
        o.append(f"check-in: {ck['ok']} de {ck['escaneos']}, p95 {ck['p95']} ms")
    o.append(f"Descargar todo: {dc}")
    return '; '.join(o)


def conjunta_pasa(d, rv, gv, rt, gt):
    p, r, av, ch, rv, gv, rt, gt, ck = conjunta(d, rv, gv, rt, gt)
    ok = all(x['p50'] < 500 and x['p95'] < (3000 if 'caid' in x['ventana'] else 2000) and x['fallos'] == 0 for x in p)
    ok &= all(a['recibieron'] >= a['de'] and (a['primera_a_ultima_ms'] or 99999) < 2000 for a in av)
    ok &= r['segundos_hasta_volver'] is not None and r['segundos_hasta_volver'] < 15
    ok &= rv['aceptados'] == rv['pedidos'] == gv and rt['aceptados'] == rt['pedidos'] == gt and rv['p95'] < 5000 and rt['p95'] < 5000
    ok &= ch['p95'] < 2000
    ok &= ck is None or (ck['ok'] == ck['escaneos'] and ck['p95'] < 1000)
    return 'si' if ok else 'no'


if __name__ == '__main__':
    if sys.argv[1] == 'conjunta-texto':
        print(conjunta_texto(*sys.argv[2:8]))
        sys.exit()
    if sys.argv[1] == 'conjunta-pasa':
        print(conjunta_pasa(*sys.argv[2:7]))
        sys.exit()
    if sys.argv[1] == 'chat-texto':
        print(chat_texto(sys.argv[2]))
        sys.exit()
    if sys.argv[1] == 'chat-pasa':
        print(chat_pasa(sys.argv[2]))
        sys.exit()
    if sys.argv[1] == 'avisos':
        print(json.dumps(avisos(sys.argv[2], json.load(open(sys.argv[3], encoding='utf-8')), int(sys.argv[4])), ensure_ascii=False))
        sys.exit()
    if sys.argv[1] == 'reconexion':
        print(json.dumps(reconexion(sys.argv[2], int(sys.argv[3]), int(sys.argv[4])), ensure_ascii=False))
        sys.exit()
    if sys.argv[1] == 'chat':
        print(json.dumps(chat(sys.argv[2], json.load(open(sys.argv[3], encoding='utf-8'))), ensure_ascii=False))
        sys.exit()
    if sys.argv[1] == 'web':
        print(json.dumps(web(sys.argv[2], json.load(open(sys.argv[3], encoding='utf-8'))), ensure_ascii=False))
    else:
        exc = [tuple(int(x) for x in e.split('-')) for e in sys.argv[5:]]
        print(json.dumps(cpu(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), exc), ensure_ascii=False))
