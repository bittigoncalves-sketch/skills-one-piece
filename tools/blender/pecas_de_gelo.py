"""PEÇAS DE GELO das ilhas frias (24/12/2026): agulhas de gelo, arco de gelo e bloco rachado. z = 0 no chão; a base desce 0,3 m para não flutuar.
    blender -b --python tools/blender/pecas_de_gelo.py      ->  mapas/modelos/gelo_{agulhas,arco,bloco}.glb
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402


def novo(id_):
    b = D.Bicho(id_, 0.1)
    b.osso("corpo", "root", (0, 0, 0))
    b.mat("gelo", "#8fc7e6", "pelo", "#74b2d8"); b.mat("claro", "#c4e6f5", "pelo", "#a9d6ec"); b.mat("fundo", "#4f8fbf", "pelo", "#3f7cab"); b.mat("neve", "#e3eaf1", "pelo", "#cbd6e2")
    return b


def agulha(b, x, y, alt, larg, r, inclina=(0.0, 0.0)):
    n = max(3, round(alt / 0.75))
    for k in range(n):                                             # afina e entorta em degraus
        f = k / n
        w = larg * (1.0 - 0.82 * f)
        h = alt / n
        b.caixa("corpo", (x + inclina[0] * f, y + inclina[1] * f, h * (k + 0.5) - (0.15 if k == 0 else 0)), (w, w * r.uniform(0.85, 1.1), h + (0.3 if k == 0 else 0.06)), "fundo" if k == 0 else ("gelo" if k < n - 1 else "claro"))


def agulhas():
    b, r = novo("gelo_agulhas"), random.Random(5)
    for x, y, alt, larg in ((0, 0, 5.2, 1.5), (1.1, 0.5, 3.4, 1.1), (-1.0, 0.7, 3.9, 1.15), (0.3, -1.1, 2.6, 0.95), (-1.3, -0.7, 1.9, 0.8), (1.6, -0.8, 1.5, 0.7)):
        agulha(b, x, y, alt, larg, r, (x * 0.45, y * 0.45))
    for x, y, w in ((0.6, 1.3, 1.3), (-0.4, -1.7, 1.2), (1.9, 0.3, 0.9), (-2.0, 0.3, 1.0)):
        b.caixa("corpo", (x, y, 0.02), (w, w * 0.8, 0.44), "neve")
    return b


def arco():
    b, r = novo("gelo_arco"), random.Random(7)
    n = 15
    for k in range(n):
        a = math.pi * k / (n - 1)
        x, z = -math.cos(a) * 4.2, math.sin(a) * 5.4
        e = 2.1 - 0.9 * math.sin(a)
        b.caixa("corpo", (x, r.uniform(-0.12, 0.12), z), (e * 0.95, e, e * 0.8), ("gelo", "claro", "fundo")[k % 3] if k % 5 else "gelo")
        if 3 < k < n - 4:
            b.caixa("corpo", (x, 0, z + e * 0.42), (0.98, e * 0.86, 0.3), "neve")
        if k in (5, 7, 8, 10):                                      # pingentes
            c = r.uniform(0.7, 1.4)
            b.caixa("corpo", (x, r.uniform(-0.25, 0.25), z - e * 0.4 - c / 2), (0.26, 0.26, c), "claro")
    for x in (-4.3, 4.3):
        b.caixa("corpo", (x, 0, 0.12), (3.0, 3.1, 0.84), "neve")
    return b


def bloco():
    b = novo("gelo_bloco")
    for x, y, z, w, d, h, m in ((0, 0, 0.75, 2.6, 2.1, 2.1, "gelo"), (0.9, 0.5, 1.5, 1.4, 1.5, 1.7, "claro"), (-1.1, -0.5, 0.45, 1.3, 1.5, 1.5, "fundo"), (0.1, 0, 1.86, 1.7, 1.5, 0.26, "neve"),
                                (1.0, 0.5, 2.4, 1.1, 1.2, 0.24, "neve"), (-0.2, -1.2, 0.1, 2.2, 0.9, 0.7, "neve")):
        b.caixa("corpo", (x, y, z), (w, d, h), m)
    return b


for faz in (agulhas, arco, bloco):
    D.limpar()
    F.exportar_peca(faz())
