#!/usr/bin/env python3
"""Texturas de peças interativas 32x32; requer Pillow e não sobrescreve PNGs."""
from pathlib import Path
from random import Random

from PIL import Image, ImageDraw

DESTINO = Path(__file__).resolve().parents[3] / "assets/textures/vila_inicial"


def madeira(base, seed):
    rng = Random(seed)
    im = Image.new("RGB", (32, 32))
    for y in range(32):
        for x in range(32):
            junta = x % 8
            ajuste = (-38 if junta == 0 else 20 if junta == 1 else
                      -9 if junta in (4, 6) and (y // 5 + x) % 3 else 0)
            ajuste += rng.choice((-3, 0, 0, 2))
            im.putpixel((x, y), tuple(max(0, min(255, c + ajuste)) for c in base))
    return im


def porta():
    im = madeira((151, 94, 48), 111)
    d = ImageDraw.Draw(im)
    for y in (6, 24):
        d.rectangle((0, y, 31, y + 3), fill=(91, 55, 33))
        d.line((0, y, 31, y), fill=(135, 87, 49))
        d.line((0, y + 3, 31, y + 3), fill=(66, 42, 28))
        for x in (4, 12, 20, 28):
            d.point((x, y + 2), fill=(166, 141, 106))
    return im


def veneziana():
    im = Image.new("RGB", (32, 32), (75, 47, 29))
    d = ImageDraw.Draw(im)
    for y in range(0, 32, 4):
        d.line((0, y, 31, y), fill=(159, 106, 62))
        d.rectangle((0, y + 1, 31, y + 2), fill=(110, 69, 40))
        d.line((0, y + 3, 31, y + 3), fill=(54, 35, 25))
        for x in (3, 13, 23):
            d.line((x + (y // 4) % 2, y + 2, x + 2 + (y // 4) % 2, y + 2), fill=(125, 79, 45))
    return im


def bau():
    im = madeira((137, 83, 42), 222)
    d = ImageDraw.Draw(im)
    for x in (5, 24):
        d.rectangle((x, 0, x + 2, 31), fill=(68, 69, 67))
        d.line((x, 0, x, 31), fill=(125, 124, 113))
        d.line((x + 2, 0, x + 2, 31), fill=(44, 46, 45))
        for y in (4, 12, 20, 28):
            d.point((x + 1, y), fill=(173, 169, 151))
    return im


if __name__ == "__main__":
    DESTINO.mkdir(parents=True, exist_ok=True)
    arquivos = (("porta_madeira.png", porta), ("veneziana.png", veneziana), ("bau_tampa.png", bau))
    existentes = [str(DESTINO / nome) for nome, _ in arquivos if (DESTINO / nome).exists()]
    if existentes:
        raise FileExistsError("Não sobrescrevendo: " + ", ".join(existentes))
    for nome, criar in arquivos:
        criar().save(DESTINO / nome)
        print(DESTINO / nome)
