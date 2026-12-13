#!/usr/bin/env python3
"""Despachante web do ARA 365 (só 127.0.0.1).

O Octave não traz servidor HTTP, então este arquivo mínimo só valida
parâmetros e entrega respostas: página, gráfico e API JSON são
calculados pelo núcleo Octave (bin/ara365). Nenhuma conta matemática
vive aqui.
"""
import os
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# rota -> (comando no núcleo, [(parâmetro, padrão, mínimo, máximo)], tipo)
ROTAS = {
    "/": ("pagina", [], "text/html; charset=utf-8"),
    "/api/grafico.svg": ("grafico", [], "image/svg+xml; charset=utf-8"),
    "/api/esfera": ("api-esfera",
                    [("R", 2, 0.001, 1e6), ("theta", 60, 0, 180)],
                    "application/json; charset=utf-8"),
    "/api/toro": ("api-toro",
                  [("R", 3, 0.001, 1e6), ("r", 1, 0.001, 1e6),
                   ("theta", 180, 0, 360)],
                  "application/json; charset=utf-8"),
    "/api/distancia": ("api-distancia",
                       [("R", 6371, 0.001, 1e9),
                        ("lat1", -23.55, -90, 90), ("lon1", -46.63, -180, 180),
                        ("lat2", -22.91, -90, 90), ("lon2", -43.17, -180, 180)],
                       "application/json; charset=utf-8"),
    "/api/exponencial": ("api-exponencial",
                         [("R", 1, 0.001, 1e9), ("lat", 0, -90, 90),
                          ("lon", 0, -180, 180), ("rumo", 90, 0, 360),
                          ("distancia", 1.047198, 0, 1e9)],
                         "application/json; charset=utf-8"),
}


def nucleo(*args):
    r = subprocess.run([os.path.join(RAIZ, "bin", "ara365"), *args],
                       capture_output=True, text=True, encoding="utf-8")
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip() or "erro no núcleo Octave")
    return r.stdout


class Carta(BaseHTTPRequestHandler):
    def responder(self, codigo, tipo, corpo):
        dados = corpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(dados)))
        self.end_headers()
        self.wfile.write(dados)

    def erro(self, codigo, mensagem):
        self.responder(codigo, "application/json; charset=utf-8",
                       '{"erro":"%s"}\n' % mensagem)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path not in ROTAS:
            return self.erro(404, "rota não encontrada: " + url.path)
        comando, params, tipo = ROTAS[url.path]
        qs = parse_qs(url.query)
        args = []
        valores = {}
        for nome, padrao, minimo, maximo in params:
            bruto = qs.get(nome, [None])[0]
            try:
                valor = padrao if bruto is None else float(bruto)
            except ValueError:
                valor = None
            if valor is None or not (minimo <= valor <= maximo):
                return self.erro(
                    400, "parâmetro %s fora do intervalo [%s, %s]"
                    % (nome, minimo, maximo))
            valores[nome] = valor
            args.append(repr(valor))
        # Regra geométrica que os intervalos sozinhos não expressam.
        if url.path == "/api/toro" and valores["r"] >= valores["R"]:
            return self.erro(400, "no toro é preciso r < R")
        try:
            corpo = nucleo(comando, *args)
        except RuntimeError as exc:
            return self.erro(400, str(exc))
        self.responder(200, tipo, corpo)

    def nao_get(self):
        self.erro(405, "método não permitido")

    do_POST = do_PUT = do_DELETE = do_PATCH = nao_get

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3650
    print("ARA 365 ouvindo em http://127.0.0.1:%d/ (Ctrl+C para parar)" % porta)
    HTTPServer(("127.0.0.1", porta), Carta).serve_forever()
