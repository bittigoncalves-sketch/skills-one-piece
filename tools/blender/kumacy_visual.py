# -*- coding: utf-8 -*-
"""
KUMACY (Kumashi), o urso zumbi da Perona, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_kumacy_ref.glb (malha comum; o jogo a leva aos 3 m da ficha)

    blender -b -P tools/blender/kumacy_visual.py

Conferido em https://daddyjim.com/one-piece/character/Kumashi (texto): urso de pelúcia enorme, costurado com pano branco, azul-claro e laranja, bandagens nos braços, nas
pernas e na parte de baixo, boné azul e branco grande demais, máscara cirúrgica na boca, olhos injetados sem pálpebra, zíper nas costas.
Interpretação nossa: qual retalho leva cada cor, os pontos de costura e as almofadas das patas.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import redondo  # noqa: E402

PALETA = {
    "Branco": "f3efe6", "Branco sombra": "cfc8ba", "Azul": "a9d3ea", "Azul sombra": "7fb0cd", "Laranja": "f09a45", "Laranja sombra": "c57428", "Linha": "3a2f38",
    "Bandagem": "e6dcc4", "Bandagem sombra": "bfb294", "Boné": "3c6fb8", "Boné luz": "5f92d8", "Máscara": "dff0ee", "Máscara sombra": "b3cfcb", "Olho": "fff8ee", "Veia": "d8342f",
    "Pupila": "17110f", "Nariz": "3b2a2e", "Almofada": "e89a9a", "Zíper": ("b9c1cc", 0.6, 0.3), "Zíper escuro": ("6b7380", 0.55, 0.4),
}
c = Chefe("kumacy", PALETA)
cx, bastao = c.caixa, c.bastao


def pontos(g, a, b, n=5, lado="y"):
    """Costura: linha e pontos atravessados."""
    bastao(g, "Linha", a, b, 1.1, 0)
    for k in range(n):
        f = (k + 0.5) / n
        p = [a[i] + (b[i] - a[i]) * f for i in range(3)]
        deitada = abs(b[2] - a[2]) < 6
        cx(g, "Linha", p, ((1.1, 1.4, 6) if deitada else (6, 1.4, 1.1)) if lado == "y" else ((1.4, 1.1, 6) if deitada else (1.4, 6, 1.1)), 0)


def faixas(g, x, z0, z1, w, d):
    n = max(2, round((z1 - z0) / 5.4))
    for k in range(n):
        cx(g, "Bandagem" if k % 2 == 0 else "Bandagem sombra", (x, 0, z0 + (k + 0.5) * (z1 - z0) / n), (w, d, (z1 - z0) / n + 0.6), 0.6, (0, 4 if k % 2 else -4, 0))


q = c.grupo("Quadril", (0, 0, 72))
redondo(c, q, "Branco", 74, 18, 36, 29, 2)
for k in range(4):
    redondo(c, q, "Bandagem" if k % 2 == 0 else "Bandagem sombra", 68 + k * 5, 5.2, 37, 30, 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 18, 0, 72), q)
    cx(p, "Azul" if s > 0 else "Branco", (s * 19, 0, 55), (33, 36, 34), 4.0)
    faixas(p, s * 19, 14, 35, 30, 33)
    cx(p, "Laranja" if s > 0 else "Azul", (s * 19, -4, 8), (33, 42, 16), 4.0)
    cx(p, "Almofada", (s * 19, -25.4, 8), (13, 1.6, 8), 0.5)
    for k in (-1, 0, 1):
        cx(p, "Almofada", (s * 19 + k * 8, -25.2, 14), (4.6, 1.4, 3), 0)
    pontos(p, (s * 19, -18.6, 68), (s * 19, -18.6, 40), 4)

t = c.grupo("Tronco", (0, 0, 80))
for z, alt, w, d in ((90, 16, 41, 33), (106, 16, 43, 35), (121, 14, 40, 32), (133, 10, 34, 26)):      # barriga de pelúcia
    redondo(c, t, "Branco", z, alt, w, d, 2)
cx(t, "Azul", (-20, -32.6, 112), (27, 8, 31), 2.4)
cx(t, "Laranja", (22, -33.4, 98), (24, 6, 20), 2.0)
cx(t, "Laranja", (-24, 32.6, 98), (24, 6, 26), 2.0)
cx(t, "Azul", (24, 31.4, 118), (24, 7, 24), 2.0)
pontos(t, (-6, -37.4, 126), (-6, -37.4, 98), 5)
pontos(t, (-33, -37.4, 96.4), (-7, -37.4, 96.4), 5)
pontos(t, (10.6, -36.8, 108.6), (33, -36.8, 108.6), 4)
pontos(t, (4, -35.6, 126), (4, -35.6, 86), 6)
cx(t, "Zíper escuro", (0, 35.4, 110), (7, 2, 60), 0.4)                                     # zíper das costas
for k in range(14):
    cx(t, "Zíper", ((-1.2, 1.2)[k % 2], 36.8, 83 + k * 4.2), (4, 1.2, 1.9), 0)
cx(t, "Zíper", (0, 37.6, 139), (5, 2, 6), 0.6)
cx(t, "Zíper", (0, 38, 132.6), (3, 1.4, 8), 0.4)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 38, 0, 128), t)
    cx(b, "Laranja" if s < 0 else "Branco", (s * 46, 0, 121), (29, 32, 30), 4.0)
    faixas(b, s * 47, 78, 103, 27, 30)
    pontos(b, (s * 46, -16.6, 134), (s * 46, -16.6, 110), 4)
    m = c.grupo("Mão", (s * 47, 0, 76), b)
    cx(m, "Azul" if s < 0 else "Laranja", (s * 47, 0, 63), (30, 33, 26), 4.4)
    cx(m, "Almofada", (s * 47, 0, 49.8), (13, 14, 1.8), 0.5)
    for k in range(3):
        cx(m, "Linha", (s * 47 + (k - 1) * 7, -17, 55), (1.4, 1.2, 8), 0)

h = c.grupo("Cabeça", (0, 0, 138), t)
cx(h, "Branco", (0, 0, 163), (56, 46, 45), 6.0)
cx(h, "Azul", (15.4, -1, 171), (27.6, 47.4, 28), 4.6)                                       # retalho no lado esquerdo do rosto
pontos(h, (1.4, -24.8, 184), (1.4, -24.8, 158), 4)
cx(h, "Branco", (0, -25, 154), (31, 12, 21), 3.6)
cx(h, "Máscara", (0, -30.4, 152), (33, 6, 18), 2.2)                                         # máscara cirúrgica
for k in range(3):
    cx(h, "Máscara sombra", (0, -33.8, 147 + k * 5), (29, 1, 1), 0)
cx(h, "Nariz", (0, -31, 163.6), (12, 5, 7), 1.6)
for s in (-1, 1):
    bastao(h, "Máscara sombra", (s * 16, -29, 158), (s * 28.6, -4, 166), 1.6, 0)
    bastao(h, "Máscara sombra", (s * 16, -29, 146), (s * 27.6, -4, 150), 1.6, 0)
    for w, a in ((15, 9), (11, 12.4), (7, 14.6)):                                            # olho redondo, sem pálpebra
        cx(h, "Olho", (s * 13.4, -24.6, 172), (w, 2.4, a), 0)
    for w, a in ((5, 3), (3, 5)):
        cx(h, "Pupila", (s * 12.6, -26.4, 172), (w, 1.4, a), 0)
    for dx, dz, a in ((-5, 4, 40), (5, 4, -40), (-5, -4, -40), (5, -4, 40)):
        cx(h, "Veia", (s * 13.4 + dx, -26.2, 172 + dz), (4.6, 0.6, 0.9), 0, (0, a, 0))
    cx(h, "Laranja" if s < 0 else "Branco", (s * 27, 3, 185), (17, 11, 17), 4.4, (0, s * 14, 0))      # orelhas
    cx(h, "Almofada", (s * 27.4, -3, 185), (9, 1.6, 9), 1.0, (0, s * 14, 0))
# boné grande demais, de gomos azuis e brancos
cx(h, "Boné", (0, 2, 187.4), (44, 42, 7), 1.6)
for k in range(5):
    cx(h, "Boné" if k % 2 == 0 else "Branco", ((k - 2) * 8.4, 2, 194), (8.8, 38 - abs(k - 2) * 4, 12 - abs(k - 2) * 1.6), 1.6)
cx(h, "Boné luz", (0, -24, 186), (34, 18, 3), 1.0, (8, 0, 0))
cx(h, "Boné luz", (0, 2, 200.6), (6, 6, 3), 0.8)
c.gerar()
