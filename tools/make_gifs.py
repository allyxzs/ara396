#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) da demo real.

Estilo: tear de tecelagem artesanal — linho cru, urdidura vertical nas
bordas, trama em índigo/garança/açafrão/musgo, madeira. Sem gradientes,
sem vidro, sem brilho.
"""
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARG, ALT = 820, 460
LINHO = (241, 231, 208)
PAPEL = (251, 246, 234)
TINTA = (58, 44, 28)
MADEIRA = (107, 74, 47)
INDIGO = (47, 72, 88)
GARACA = (156, 61, 46)
ACAFRAO = (201, 138, 45)
MUSGO = (90, 107, 72)
FIOS = [INDIGO, GARACA, ACAFRAO, MUSGO]


def fonte(tamanho, negrito=False):
    nomes = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf" if negrito
        else "/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    for nome in nomes:
        try:
            return ImageFont.truetype(nome, tamanho)
        except OSError:
            continue
    return ImageFont.load_default()


def quadro(linhas, destaque=None):
    img = Image.new("RGB", (LARG, ALT), LINHO)
    d = ImageDraw.Draw(img)
    # urdidura: fios verticais nas duas bordas
    for x in range(18, 58, 8):
        d.line([x, 14, x, ALT - 15], fill=(138, 109, 75), width=2)
    for x in range(LARG - 58, LARG - 18, 8):
        d.line([x, 14, x, ALT - 15], fill=(138, 109, 75), width=2)
    # trama tecida no topo e na base (xadrez simples)
    for i, x in enumerate(range(66, LARG - 66, 16)):
        d.rectangle([x, 14, x + 15, 25], fill=FIOS[i % 4])
        d.rectangle([x, 26, x + 15, 37], fill=FIOS[(i + 2) % 4])
        d.rectangle([x, ALT - 38, x + 15, ALT - 27], fill=FIOS[(i + 1) % 4])
        d.rectangle([x, ALT - 26, x + 15, ALT - 15], fill=FIOS[(i + 3) % 4])
    # pano central
    d.rectangle([64, 46, LARG - 65, ALT - 47], fill=PAPEL,
                outline=MADEIRA, width=2)
    d.text((LARG // 2, 66), "TEAR · ARA 396 · ANÁLISE HARMÔNICA E WAVELETS",
           font=fonte(14), fill=GARACA, anchor="mm")
    d.line([92, 84, LARG - 92, 84], fill=MADEIRA, width=1)
    y = 100
    for i, linha in enumerate(linhas):
        cor = GARACA if i == destaque else TINTA
        f = fonte(14, negrito=linha.startswith("Fio"))
        d.text((88, y), linha, font=f, fill=cor)
        y += 22
        if y > ALT - 70:
            break
    d.text((LARG // 2, ALT - 58), "ARA 396 · O sinal, fio a fio",
           font=fonte(13), fill=MADEIRA, anchor="mm")
    return img


def main():
    demo = subprocess.run([str(RAIZ / "bin" / "ara396"), "demo"],
                          capture_output=True, text=True, check=True).stdout
    linhas = [l for l in demo.splitlines() if l.strip()]
    # print.png: primeiro pano da demo
    quadro(linhas[:13]).save(RAIZ / "assets" / "print.png")
    # demo.gif: panos revelando os fios, ~15 s no total
    paginas = [linhas[i:i + 12] for i in range(0, len(linhas), 12)]
    quadros = []
    for pagina in paginas:
        for corte in range(2, len(pagina) + 1, 2):
            quadros.append(quadro(pagina[:corte], destaque=corte - 1))
        quadros.append(quadro(pagina))
    duracao = max(300, 15000 // len(quadros))
    quadros[0].save(RAIZ / "assets" / "demo.gif", save_all=True,
                    append_images=quadros[1:], duration=duracao, loop=0)
    print(f"{len(quadros)} quadros, {duracao} ms cada, "
          f"total {len(quadros) * duracao / 1000:.1f} s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
