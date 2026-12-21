"""Receptor de Web Push de prueba (ACEPTACION-5000, prueba 9). En la maquina de carga 1, puerto 443 con el certificado de origen, solo red privada.
Las 5.000 suscripciones de prueba apuntan a https://push-prueba.<dominio>/push/<n> (los nodos de sockets la resuelven a la carga 1). Anota "n epoch_ms" en /root/t-push.log y responde 201.
"""
import threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
LOCK = threading.Lock()
class Push(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self):
        n = self.path.rsplit('/', 1)[-1]
        self.rfile.read(int(self.headers.get('Content-Length', 0) or 0))
        with LOCK:
            open('/root/t-push.log', 'a').write(f"{n} {int(time.time()*1000)}\n")
        self.send_response(201); self.end_headers()
import ssl
ThreadingHTTPServer.request_queue_size = 4096
s = ThreadingHTTPServer(('0.0.0.0', 443), Push)
c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain('/root/origin.pem', '/root/origin.key')
s.socket = c.wrap_socket(s.socket, server_side=True)
s.serve_forever()
