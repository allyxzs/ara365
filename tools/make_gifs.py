#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png do ARA 365.

O texto exibido é a saída REAL de `./bin/ara365 demo`, capturada na
hora; a moldura é uma carta náutica antiga desenhada com PIL
(pergaminho, azul-marinho, rosa dos ventos, linhas de rumo e
sondagens), no padrão da família ARA: 820x460.
Requer Octave via $OCTAVE, ~/octave-ara365 ou PATH (pelo lançador).
"""

import math
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
CABECALHO = 44
MARGEM = 26
FONTE = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_NEGRITO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf"
SERIF_ITALICO = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Italic.ttf"

PERGAMINHO = (243, 234, 211)
MARINHO = (20, 48, 79)
VERMELHO = (140, 47, 38)
FRACA = (185, 168, 136)
TINTA = (34, 44, 58)


def capturar_demo():
    resultado = subprocess.run(
        [os.path.join(RAIZ, "bin", "ara365"), "demo"],
        cwd=RAIZ,
        env=os.environ.copy(),
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    if resultado.returncode != 0:
        sys.stderr.write(resultado.stderr)
        raise SystemExit("Erro ao executar ./bin/ara365 demo")
    return resultado.stdout.rstrip("\n").split("\n")


def rosa(desenho, cx, cy, raio):
    for k in range(16):
        ang = k * math.pi / 8
        desenho.line(
            [cx, cy, cx + (raio + 26) * math.cos(ang),
             cy + (raio + 26) * math.sin(ang)],
            fill=FRACA, width=1)
    desenho.ellipse([cx - raio, cy - raio, cx + raio, cy + raio],
                    outline=MARINHO, width=1)
    for k in range(8):
        ang = k * math.pi / 4 - math.pi / 2
        r = raio if k % 2 == 0 else raio * 0.62
        cor = MARINHO if k % 2 == 0 else VERMELHO
        desenho.polygon(
            [(cx + r * math.cos(ang), cy + r * math.sin(ang)),
             (cx + 5 * math.cos(ang + 0.25), cy + 5 * math.sin(ang + 0.25)),
             (cx + 5 * math.cos(ang - 0.25), cy + 5 * math.sin(ang - 0.25))],
            fill=cor)
    desenho.ellipse([cx - 3, cy - 3, cx + 3, cy + 3],
                    fill=PERGAMINHO, outline=MARINHO)


def desenhar(linhas, fonte, fonte_negrito, altura_linha, visiveis):
    imagem = Image.new("RGB", (LARGURA, ALTURA), PERGAMINHO)
    desenho = ImageDraw.Draw(imagem)
    # Moldura dupla de carta e grade de lat/long ao fundo.
    desenho.rectangle([8, 8, LARGURA - 9, ALTURA - 9], outline=MARINHO, width=2)
    desenho.rectangle([13, 13, LARGURA - 14, ALTURA - 14], outline=MARINHO, width=1)
    for x in range(110, LARGURA - 20, 100):
        desenho.line([x, 14, x, ALTURA - 14], fill=(226, 214, 184), width=1)
    for y in range(90, ALTURA - 20, 80):
        desenho.line([14, y, LARGURA - 14, y], fill=(226, 214, 184), width=1)
    rosa(desenho, LARGURA - 62, 66, 30)
    titulo = ImageFont.truetype(SERIF, 17)
    desenho.text((MARGEM, 18), "CARTA Nº 365 — sondagens de curvatura",
                 font=titulo, fill=MARINHO)
    desenho.line([MARGEM, CABECALHO, LARGURA - MARGEM, CABECALHO],
                 fill=MARINHO, width=1)
    desenho.line([MARGEM, CABECALHO + 3, LARGURA - MARGEM, CABECALHO + 3],
                 fill=MARINHO, width=1)
    y = CABECALHO + 14
    for linha in linhas[:visiveis]:
        if linha.startswith("$"):
            cor, usada = VERMELHO, fonte_negrito
        elif linha.startswith("=="):
            cor, usada = MARINHO, fonte_negrito
        elif linha.startswith("ARA 365"):
            cor, usada = MARINHO, fonte_negrito
        else:
            cor, usada = TINTA, fonte
        desenho.text((MARGEM, y), linha, font=usada, fill=cor)
        y += altura_linha
    rodape = ImageFont.truetype(SERIF_ITALICO, 12)
    desenho.text((MARGEM, ALTURA - 30),
                 "23°33′S · 46°38′W — a curvatura manda no caminho",
                 font=rodape, fill=MARINHO)
    desenho.text((LARGURA - MARGEM, ALTURA - 30), "escala 1:365",
                 font=rodape, fill=MARINHO, anchor="ra")
    return imagem


def main():
    linhas_demo = capturar_demo()
    todas = ["$ ./bin/ara365 demo"] + linhas_demo

    tamanho = 14
    fonte = ImageFont.truetype(FONTE, tamanho)
    while tamanho > 10 and max(
        fonte.getlength(linha) for linha in todas
    ) > LARGURA - 2 * MARGEM:
        tamanho -= 1
        fonte = ImageFont.truetype(FONTE, tamanho)
    fonte_negrito = ImageFont.truetype(FONTE_NEGRITO, tamanho)
    altura_linha = tamanho + 5
    visiveis = (ALTURA - CABECALHO - 52) // altura_linha

    print_png = desenhar(todas, fonte, fonte_negrito, altura_linha, visiveis)
    caminho_print = os.path.join(RAIZ, "assets", "print.png")
    print_png.save(caminho_print)

    quadros = []
    total = len(todas)
    for fim in range(min(visiveis, 8), total + 1):
        inicio = max(0, fim - visiveis)
        quadros.append(
            desenhar(todas[inicio:fim], fonte, fonte_negrito,
                     altura_linha, visiveis))
    caminho_gif = os.path.join(RAIZ, "assets", "demo.gif")
    duracoes = [420] * len(quadros)
    duracoes[-1] = 2600
    quadros = [
        quadro.quantize(colors=16, method=Image.MEDIANCUT, dither=Image.NONE)
        for quadro in quadros
    ]
    quadros[0].save(
        caminho_gif,
        save_all=True,
        append_images=quadros[1:],
        duration=duracoes,
        loop=0,
        optimize=True,
    )
    print("assets/print.png e assets/demo.gif gerados (%d quadros, %.1fs)."
          % (len(quadros), sum(duracoes) / 1000))


if __name__ == "__main__":
    main()
