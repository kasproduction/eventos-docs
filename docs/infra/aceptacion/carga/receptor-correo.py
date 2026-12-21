"""Receptor de correo de prueba (ACEPTACION-5000, prueba 4). Va en los nodos de sockets, donde corren los Workers, en el lugar
de Resend: Correo__Host=127.0.0.1, Correo__Puerto=2599, Correo__Seguridad=tls (sin STARTTLS ofrecido). Ningun correo sale.

SMTP en 127.0.0.1:2599 (acepta AUTH PLAIN o LOGIN con cualquier clave). Guarda por destinatario la hora de llegada y el token
del enlace magico (verify?token=<64 hex>). HTTP en 0.0.0.0:2600, solo para la red privada:
  GET /token?email=<correo>   -> {"token": "...", "llego_ms": ...} o 404
  GET /stats                  -> {"correos": N, "con_token": M}
"""
import base64
import email
import json
import re
import socketserver
import threading
import time
import urllib.parse
from email import policy
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TOKENS = {}
CONTADOR = {'correos': 0, 'con_token': 0}
LOCK = threading.Lock()
PATRON = re.compile(r'token=([0-9a-f]{64})')


def guardar(destinos, crudo):
    msg = email.message_from_bytes(crudo, policy=policy.default)
    texto = ''
    for parte in msg.walk():
        if parte.get_content_maintype() == 'text':
            try:
                texto += parte.get_content()
            except Exception:
                texto += parte.get_payload(decode=True).decode('utf-8', 'ignore')
    m = PATRON.search(texto.replace('=\r\n', '').replace('&amp;', '&'))
    with LOCK:
        CONTADOR['correos'] += 1
        for d in destinos:
            if m:
                TOKENS[d.lower()] = {'token': m.group(1), 'llego_ms': int(time.time() * 1000)}
        if m:
            CONTADOR['con_token'] += 1


class Smtp(socketserver.StreamRequestHandler):
    def responder(self, linea):
        self.wfile.write((linea + '\r\n').encode())

    def handle(self):
        self.responder('220 receptor-de-prueba ESMTP')
        destinos = []
        while True:
            linea = self.rfile.readline()
            if not linea:
                return
            cmd = linea.decode('utf-8', 'ignore').strip()
            u = cmd.upper()
            if u.startswith('EHLO'):
                self.wfile.write(b'250-receptor-de-prueba\r\n250-AUTH PLAIN LOGIN\r\n250-8BITMIME\r\n250 SIZE 52428800\r\n')
            elif u.startswith('HELO'):
                self.responder('250 receptor-de-prueba')
            elif u.startswith('AUTH PLAIN'):
                if len(cmd.split()) == 2:
                    self.responder('334 ')
                    self.rfile.readline()
                self.responder('235 2.7.0 ok')
            elif u.startswith('AUTH LOGIN'):
                self.responder('334 VXNlcm5hbWU6')
                self.rfile.readline()
                self.responder('334 UGFzc3dvcmQ6')
                self.rfile.readline()
                self.responder('235 2.7.0 ok')
            elif u.startswith('MAIL FROM'):
                destinos = []
                self.responder('250 ok')
            elif u.startswith('RCPT TO'):
                destinos.append(re.sub(r'.*<([^>]*)>.*', r'\1', cmd))
                self.responder('250 ok')
            elif u == 'DATA':
                self.responder('354 fin con <CRLF>.<CRLF>')
                lineas = []
                while True:
                    l = self.rfile.readline()
                    if not l or l in (b'.\r\n', b'.\n'):
                        break
                    lineas.append(l[1:] if l.startswith(b'..') else l)
                guardar(destinos, b''.join(lineas))
                self.responder('250 ok')
            elif u == 'RSET':
                destinos = []
                self.responder('250 ok')
            elif u == 'NOOP':
                self.responder('250 ok')
            elif u == 'QUIT':
                self.responder('221 adios')
                return
            else:
                self.responder('250 ok')


class Http(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def do_GET(self):
        url = urllib.parse.urlparse(self.path)
        if url.path == '/stats':
            cuerpo, estado = json.dumps(CONTADOR), 200
        elif url.path == '/token':
            correo = urllib.parse.parse_qs(url.query).get('email', [''])[0].lower()
            with LOCK:
                t = TOKENS.get(correo)
            cuerpo, estado = (json.dumps(t), 200) if t else ('{}', 404)
        else:
            cuerpo, estado = '{}', 404
        self.send_response(estado)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(cuerpo.encode())


class SmtpServidor(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == '__main__':
    threading.Thread(target=SmtpServidor(('127.0.0.1', 2599), Smtp).serve_forever, daemon=True).start()
    ThreadingHTTPServer(('0.0.0.0', 2600), Http).serve_forever()
