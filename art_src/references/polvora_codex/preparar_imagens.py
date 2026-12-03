#!/usr/bin/env python3
"""Prepara ícones transparentes e texturas sem sobrescrever arquivos."""
from pathlib import Path
from random import Random

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
TEXTURAS = ROOT / "assets/textures/polvora"


def salvar(imagem, arquivo):
    if arquivo.exists():
        raise FileExistsError(f"Não sobrescrevendo {arquivo}")
    imagem.save(arquivo)
    print(arquivo)


def icone(nome):
    origem = Image.open(HERE / "originais_icones" / f"{nome}.png").convert("RGBA")
    alfa = origem.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    origem.putalpha(alfa)
    limites = alfa.getbbox()
    if limites is None:
        raise ValueError(f"Imagem vazia: {nome}")
    origem = origem.crop(limites)
    origem.thumbnail((60, 60), Image.Resampling.NEAREST)
    saida = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    saida.paste(origem, ((64 - origem.width) // 2, (64 - origem.height) // 2))
    salvar(saida, HERE / "icones" / f"{nome}.png")


def tom(cor, valor):
    return tuple(max(0, min(255, c + valor)) for c in cor)


def gerar_textura(nome, base):
    rng = Random(nome)
    imagem = Image.new("RGB", (32, 32))
    for y in range(32):
        for x in range(32):
            ruido = rng.choice((-5, -2, 0, 0, 2, 5))
            if nome == "madeira_coronha":
                ruido += -11 if x % 8 in (1, 5) and (y // 4 + x) % 3 else 0
                ruido += 7 if x % 8 == 3 else 0
            elif nome == "ferro":
                ruido += 4 if (x // 8 + y // 8) % 2 else -3
            elif nome == "couro":
                ruido += -5 if (x + 2 * y) % 19 == 0 else 0
            elif nome == "papel":
                ruido += -4 if (x + y * 3) % 23 == 0 else 0
            imagem.putpixel((x, y), tom(base, ruido))
    salvar(imagem, TEXTURAS / f"{nome}.png")


if __name__ == "__main__":
    TEXTURAS.mkdir(parents=True, exist_ok=True)
    for nome in ("mosquete", "polvora", "bala", "cartucho"):
        icone(nome)
    for nome, cor in (("madeira_coronha", (139, 73, 40)),
                      ("ferro", (90, 88, 87)),
                      ("couro", (138, 86, 49)),
                      ("papel", (225, 205, 168))):
        gerar_textura(nome, cor)
