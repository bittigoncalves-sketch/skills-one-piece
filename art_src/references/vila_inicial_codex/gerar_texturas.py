#!/usr/bin/env python3
"""Cria cinco texturas pixel-art 32x32 para a vila inicial, sem sobrescrever."""
from pathlib import Path
import random

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
DEST = ROOT / "assets/textures/vila_inicial"
SIZE = 32


def variacao(cor, valor):
    return tuple(max(0, min(255, c + valor)) for c in cor)


def textura(nome, func):
    rng = random.Random(nome)
    imagem = Image.new("RGB", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            imagem.putpixel((x, y), func(x, y, rng))
    arquivo = DEST / (nome + ".png")
    if arquivo.exists():
        raise FileExistsError(f"Não sobrescrevendo {arquivo}")
    imagem.save(arquivo)
    print(arquivo)


def madeira(x, y, rng):
    # Tábuas verticais: juntas e fibras se repetem nos limites do ladrilho.
    local = x % 8
    base = (151, 94, 48)
    if local == 0:
        return (98, 57, 29)
    if local == 1:
        return (189, 127, 67)
    fibra = -13 if local in (3, 6) and (y // 4 + x) % 3 != 0 else 0
    return variacao(base, fibra + rng.choice((-4, 0, 0, 3)))


def pedra(x, y, rng):
    # Fiadas alternadas, deslocamento periódico e juntas visíveis.
    linha = y // 8
    local_x = (x + (8 if linha % 2 else 0)) % 16
    if y % 8 == 0 or local_x == 0:
        return (91, 85, 80)
    if y % 8 == 1 or local_x == 1:
        return (166, 155, 142)
    return variacao((135, 127, 118), rng.choice((-8, -3, 0, 0, 4, 8)))


def telha(x, y, rng):
    linha = y // 8
    local_x = (x + (4 if linha % 2 else 0)) % 8
    if y % 8 == 0:
        return (125, 55, 32)
    if local_x == 0:
        return (151, 62, 36)
    if y % 8 == 1:
        return (226, 122, 69)
    return variacao((197, 83, 46), rng.choice((-7, -3, 0, 0, 4, 8)))


def reboco_claro(x, y, rng):
    return variacao((226, 207, 173), rng.choice((-8, -4, 0, 0, 0, 2, 5)))


def piso_de_tabua(x, y, rng):
    linha = y // 8
    local_x = (x + (8 if linha % 2 else 0)) % 16
    if y % 8 == 0 or local_x == 0:
        return (105, 65, 37)
    if y % 8 == 1:
        return (197, 144, 91)
    fibra = -9 if y % 8 in (4, 6) and x % 7 < 5 else 0
    return variacao((166, 111, 65), fibra + rng.choice((-4, 0, 0, 4)))


if __name__ == "__main__":
    DEST.mkdir(parents=True, exist_ok=True)
    for nome, func in (("madeira", madeira), ("pedra", pedra), ("telha", telha),
                       ("reboco_claro", reboco_claro), ("piso_de_tabua", piso_de_tabua)):
        textura(nome, func)
