# -*- coding: utf-8 -*-
"""
FOXY, a Raposa Prateada, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_foxy_ref.glb

    blender -b -P tools/blender/foxy_visual.py

Conferido em https://daddyjim.com/one-piece/character/Foxy (texto): pernas e braços finos num corpo gorducho, cabelo em duas pontas para cima,
sobrancelhas em triângulo grosso, sorriso de lábio partido, nariz comprido e vermelho; calça amarelo-alaranjada de suspensório dentro de botas pretas e
brancas, espada de madeira enfiada na calça, colar de medalhas redondas com uma cabeça de raposa no meio, casaco roxo (anime) de gola de pelo.
Interpretação nossa: camisa listrada clara, tamanho do casaco (até o meio da coxa) e cores do pelo. A espada de madeira é enfeite: ele luta de mãos vazias.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna, redondo  # noqa: E402

PALETA = {
    "Pele": "eebb92", "Pele sombra": "bd835c", "Pele luz": "f8d0ab", "Nariz": "d84a3c", "Nariz luz": "ee7a62", "Olho": "fffaf0", "Íris": "3a2a22", "Pupila": "120d0b", "Boca": "5c1c22", "Dente": "fffdf2",
    "Cabelo": "2a2630", "Cabelo luz": "48424f", "Casaco": "7b3f9c", "Casaco luz": "9b5dbd", "Casaco sombra": "57296f", "Pelo": "f0ece4", "Pelo sombra": "cbc4ba",
    "Camisa": "f4efe2", "Listra": "b9b1d2", "Calça": "f0a22c", "Calça sombra": "c47c18", "Alça": "6a3a22", "Bota": "24222a", "Branco": "f3f0e8", "Sola": "120f14",
    "Ouro": ("efb93a", 0.5, 0.33), "Ouro sombra": ("b8841f", 0.45, 0.4), "Madeira": "a86d38", "Madeira luz": "cc9355",
}
c = Chefe("foxy", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

q = c.grupo("Quadril", (0, 0, 97))
redondo(c, q, "Calça", 97, 15, 25, 18)
redondo(c, q, "Alça", 105.5, 3.6, 27, 20, 0.5)
cx(q, "Ouro", (0, -21, 105.5), (8, 2, 5.6), 0.5)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 15.5, 36, 12)              # perna fina
    cx(p, "Bota", (s * 12, 0, 24), (17, 19, 30), 1.0, topo=(1.12, 1.12))
    cx(p, "Branco", (s * 12, 0, 37), (21, 23, 6), 1.0)
    cx(p, "Branco", (s * 12, -9.8, 22), (6, 1.6, 22), 0)
    cx(p, "Bota", (s * 12, -9, 6.6), (18, 30, 9.4), 1.6, topo=(0.84, 0.7), desl=(0, 3))
    cx(p, "Branco", (s * 12, -20.5, 6), (13, 8, 6.6), 1.2)
    cx(p, "Sola", (s * 12, -6, 1.4), (19, 37, 2.8), 0)
bastao(q, "Madeira", (19, -21, 118), (27, -19, 74), 4.2, 0.5)                           # espada de madeira na calça
bastao(q, "Madeira luz", (15.6, -22.4, 109), (27, -21, 111), 3, 0)

t = c.grupo("Tronco", (0, 0, 104))
for z, alt, w, d in ((112, 13, 27, 21), (124, 14, 29, 23), (137, 13, 27, 20), (148, 11, 25, 16)):
    redondo(c, t, "Camisa", z, alt, w, d)
for z in (110, 118, 126, 134, 142):
    cx(t, "Listra", (0, -23.2 + abs(z - 124) * 0.12, z), (30, 1.4, 2.6), 0)
cx(t, "Pele", (0, 1, 158), (16, 15, 12), 1.0)
for s in (-1, 1):
    bastao(t, "Alça", (s * 12, -22.6, 107), (s * 13.5, -20.6, 142), 3.6, 0)
    bastao(t, "Alça", (s * 13.5, -20.6, 141), (s * 14, -10, 156), 3.6, 0)
    cx(t, "Ouro", (s * 12, -24.4, 109), (4.6, 1.2, 4.6), 0)
    cx(t, "Casaco", (s * 27.4, -10, 117), (10, 15, 76), 1.2, (0, s * -3, 0))
    cx(t, "Casaco luz", (s * 22.4, -17.6, 117), (3, 2, 74), 0, (0, s * -3, 0))
    cx(t, "Casaco", (s * 30, 8, 117), (6, 32, 78), 1.2, (0, s * -4, 0))
    cx(t, "Casaco", (s * 21, 1, 156), (24, 29, 6), 1.2, (0, s * 12, 0))
cx(t, "Casaco", (0, 25.5, 116), (60, 6, 80), 1.2, topo=(0.9, 1), desl=(0, -4))
for x in (-14, 0, 14):
    cx(t, "Casaco sombra", (x, 29.4, 98), (1.6, 1.6, 42), 0, desl=(0, -2))
P = ["Pelo", "Pelo", "Pelo sombra"]
pelo(t, P, [(-24, -13.5, 145), (-19, -11, 157), (-13, 10, 163), (13, 10, 163), (19, -11, 157), (24, -13.5, 145)], (10, 10, 10), 6.4)
pelo(t, P, [(-31, 26, 77), (31, 26, 77)], (9, 8, 7), 7)
for s in (-1, 1):
    pelo(t, P, [(s * 31, 24, 77), (s * 29, -14, 78)], (8, 9, 7), 7)
for k in range(9):                                                                     # colar de medalhas, cabeça de raposa no meio
    a = (k - 4) / 4
    if k != 4:
        x, z = a * 15, 140 + abs(a) ** 1.8 * 15
        cx(t, "Ouro", (x, -24 + abs(a) * 6, z), (5.4, 2, 5.4), 0.8)
        cx(t, "Ouro sombra", (x, -25.2 + abs(a) * 6, z), (2.6, 0.8, 2.6), 0)
cx(t, "Ouro", (0, -25, 137), (10, 2.4, 8), 0.9, topo=(1.1, 1))
cx(t, "Ouro", (0, -25.4, 132), (5, 2.4, 4), 0.5)
for s in (-1, 1):
    cx(t, "Ouro", (s * 3.9, -25, 143), (4, 2.2, 5.4), 0, topo=(0.3, 1))
    cx(t, "Bota", (s * 2.5, -26.4, 137.6), (1.8, 0.7, 1.4), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 33, 0, 149), t)
    cx(b, "Casaco", (s * 36.6, 0, 139), (15.5, 18, 28), 1.4, topo=(1.12, 1.12))
    cx(b, "Casaco", (s * 37, 0, 112), (14.5, 16.5, 25), 1.2)
    cx(b, "Casaco luz", (s * 44.4, 0, 126), (1, 9, 42), 0)
    pelo(b, P, [(s * 37 + a * 6.4, d * 7.4, 100) for a, d in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))], (7.4, 7.4, 7.4), 5)
    c.mao(b, s, "Pele", (37, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=-10)
cx(h, "Pele", (0, -1, 171), (34, 30, 12), 2.2)                                         # bochechas
for y, w, z, cor in ((-19.5, 7.6, 177.4, "Nariz"), (-25.6, 6.6, 177.8, "Nariz"), (-31, 5.4, 178.4, "Nariz luz")):       # nariz comprido e vermelho
    cx(h, cor, (0, y, z), (w, 7, w), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 8.6, -15.8, 189.6), (12, 2.6, 7), 0, (0, s * -12, 0), topo=(0.3, 1), desl=(s * 2.5, 0))      # triângulo grosso
    cx(h, "Boca", (s * 6, -16.2, 170.6), (12, 1.4, 4.6), 0, (0, s * -12, 0))
    for k in range(3):
        cx(h, "Dente", (s * (2.4 + k * 3.6), -16.9, 171.4 + k * 0.8), (3.1, 0.8, 2.6), 0)
    cx(h, "Pele sombra", (s * 13.4, -15.6, 173.6), (1.4, 1.2, 6), 0, (0, s * 22, 0))
    # cabelo repartido em duas pontas para cima, como orelhas
    cx(h, "Cabelo", (s * 8.4, 1, 199), (16, 27, 9), 1.6, (0, s * -6, 0))
    cx(h, "Cabelo", (s * 11, 0, 208), (13, 18, 13), 1.4, (0, s * 14, 0), topo=(0.6, 0.6), desl=(s * 1, 0))
    cx(h, "Cabelo luz", (s * 13.6, 0, 217.6), (7.6, 10.6, 11), 0.8, (0, s * 18, 0), topo=(0.3, 0.3))
    cx(h, "Cabelo", (s * 15.6, 4, 188), (3.4, 18, 16), 0.8)
cx(h, "Pele sombra", (0, -16.4, 173.4), (1.3, 1.2, 3.4), 0)                              # lábio partido
cx(h, "Cabelo", (0, 13.8, 184), (31, 5, 25), 1.0)
c.gerar()
