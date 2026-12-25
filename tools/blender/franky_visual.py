# -*- coding: utf-8 -*-
"""
FRANKY, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_franky_ref.glb

    blender -b -P tools/blender/franky_visual.py

Conferido em https://daddyjim.com/one-piece/character/Franky (texto): 2,25 m, cabelo azul, nariz e queixo refeitos em metal, antebraços enormes com
estrelas azuis, camisa havaiana aberta, sunga, corrente grossa de ouro. É a versão de antes dos dois anos. Cor e flores da camisa, óculos na testa, topete,
sobrancelhas e os encaixes de metal: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import no_lado  # noqa: E402

PALETA = {
    "Pele": "d99a68", "Pele sombra": "a86f45", "Pele luz": "eab17e", "Olho": "fffaf0", "Íris": "2a2a34", "Pupila": "0c0b0e", "Boca": "6d2622", "Dente": "fffdf4",
    "Cabelo": "35a8dc", "Cabelo luz": "6fd0f2", "Cabelo sombra": "1f78a8", "Camisa": "e0402f", "Camisa luz": "f06a50", "Camisa sombra": "a82a20", "Flor": "ffe27a", "Folha": "3fa35a",
    "Sunga": "2a59b0", "Sunga luz": "4c80d8", "Ouro": ("efb93a", 0.55, 0.3), "Metal": ("a7b0bc", 0.65, 0.32), "Metal luz": ("dbe1e8", 0.6, 0.25), "Metal escuro": ("5f6875", 0.55, 0.42),
    "Estrela": "2f6fd0", "Lente": ("17181f", 0.2, 0.2), "Lente luz": "6a7a98", "Sapato": "3a2a24", "Sola": "17100d",
}
ESTRELA = [".....#.....", "....###....", "....###....", "###########", ".#########.", "..#######..", "..#######..", ".###...###.", ".#.......#."]
c = Chefe("franky", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 92))
cx(q, "Pele", (0, 0, 99), (38, 23, 10), 1.0)
cx(q, "Sunga", (0, 0, 93), (40, 25, 13), 1.2)
cx(q, "Sunga luz", (0, 0, 98.6), (41, 26, 2.4), 0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.6, 0, 91), q)
    cx(p, "Sunga", (s * 11, 0, 88), (18, 23.4, 7), 0.8, (0, s * -8, 0))
    cx(p, "Pele", (s * 12, 0, 70), (18, 20.5, 40), 1.5, topo=(1.1, 1.1))
    cx(p, "Pele luz", (s * 12, -10.2, 72), (11, 2, 22), 0.6)
    cx(p, "Pele sombra", (s * 12, -9.6, 52), (9, 2, 5), 0.5)
    cx(p, "Pele", (s * 12, 0.6, 33), (15.5, 18, 38), 1.3, topo=(1.06, 1.1))
    cx(p, "Pele luz", (s * 12, 8.6, 38), (10, 3, 16), 0.7)
    cx(p, "Sapato", (s * 12, 0, 13), (17, 19, 8), 0.8)
    cx(p, "Sapato", (s * 12, -8, 6.6), (18.5, 29, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Metal", (s * 12, -20, 5.6), (13, 6, 5), 0.8)
    cx(p, "Sola", (s * 12, -5, 1.4), (19.6, 36, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 100))
cx(t, "Pele", (0, 0, 116), (38, 22, 30), 1.4)
cx(t, "Pele", (0, 0, 142), (60, 30, 28), 2.2)
cx(t, "Pele", (0, 1, 160), (22, 20, 12), 1.4)
cx(t, "Pele sombra", (0, -15.2, 142), (1.4, 1, 22), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 9, -15.4, 144), (17, 3.4, 15), 1.2)
    for z in (127, 118, 109):
        cx(t, "Pele luz", (s * 5.4, -11.8, z), (9.8, 2.4, 7.6), 0.6)
    cx(t, "Camisa", (s * 24, -13.2, 130), (17, 7, 58), 1.2, (0, s * -4, 0))            # camisa havaiana aberta
    cx(t, "Camisa luz", (s * 15.4, -16.4, 130), (2.4, 1.4, 57), 0, (0, s * -5, 0))
    cx(t, "Camisa", (s * 31, 0, 130), (6, 32, 58), 1.2, (0, s * -5, 0))
    cx(t, "Camisa", (s * 21, 0, 158), (26, 31, 6), 1.4, (0, s * 13, 0))
    cx(t, "Camisa luz", (s * 14.4, -12.6, 155), (13, 5, 12), 0.8, (0, s * 34, 0), topo=(1.3, 1))
    for x, z in ((21, 150), (27, 136), (20, 122), (27, 108)):
        cx(t, "Flor", (s * x, -17.2, z), (5.6, 1, 2.2), 0)
        cx(t, "Flor", (s * x, -17.2, z), (2.2, 1, 5.6), 0)
        cx(t, "Folha", (s * (x + 3), -17.0, z - 4), (4, 1, 1.8), 0, (0, s * 30, 0))
cx(t, "Camisa", (0, 14.6, 130), (62, 6, 60), 1.2, topo=(1.0, 1))
cx(t, "Camisa luz", (0, 13, 161), (32, 6, 7), 0.9)
for x, z in ((-20, 148), (0, 140), (20, 149), (-12, 124), (13, 122), (-22, 108), (2, 106), (23, 109)):
    cx(t, "Flor", (x, 18, z), (8, 1.2, 3), 0)
    cx(t, "Flor", (x, 18, z), (3, 1.2, 8), 0)
    cx(t, "Folha", (x + 5, 17.8, z - 5), (6, 1.2, 2.4), 0, (0, 30, 0))
for k in range(11):                                                                # corrente de ouro
    a = (k - 5) / 5
    cx(t, "Ouro", (a * 14, -18.4 + abs(a) ** 4 * 5, 141 + abs(a) ** 1.7 * 16), (4.6, 3.2, 4.6), 0.6)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 38, 0, 150), t)
    cx(b, "Camisa", (s * 43, 0, 143), (21, 25, 21), 1.8, topo=(1.04, 1.04))
    cx(b, "Camisa luz", (s * 43, 0, 133), (22.4, 26.4, 3.4), 0)
    cx(b, "Flor", (s * 54.2, 0, 144), (1.2, 8, 3), 0)
    cx(b, "Flor", (s * 54.2, 0, 144), (1.2, 3, 8), 0)
    cx(b, "Pele", (s * 43, 0, 126), (15, 17, 16), 1.1)
    cx(b, "Metal escuro", (s * 43.4, 0, 118.6), (17, 19, 4), 0.6)
    cx(b, "Pele", (s * 45, 0, 100), (27, 31, 34), 3.0, topo=(0.86, 0.88))               # antebraço enorme
    cx(b, "Metal", (s * 45, 0, 84.6), (28.4, 32.4, 4), 0.8)
    for k in (-1, 1):
        cx(b, "Metal luz", (s * 45 + k * 8, -16.4, 84.6), (2.6, 1.4, 2.6), 0)
    no_lado(c, b, "Estrela", ESTRELA, 58.4, 0, 101, 2.0, s)
    m = c.grupo("Mão", (s * 45, 0, 84), b)
    cx(m, "Pele", (s * 45, -0.5, 75), (22, 27, 16), 1.8)
    for k in range(4):
        cx(m, "Pele", (s * 45, -10.4 + k * 6.6, 63.4), (19, 6.2, 11), 1.0)
        cx(m, "Pele luz", (s * 55.6, -10.4 + k * 6.6, 69), (1.4, 4.6, 3.4), 0)
    cx(m, "Pele", (s * 33, -9, 71), (6.4, 8, 15), 1.1, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-10)
cx(h, "Metal", (0, -17.6, 178.6), (6.4, 5.6, 8.4), 0.9, topo=(0.7, 0.7), desl=(0, 1))     # nariz de ferro
cx(h, "Metal luz", (0, -20.2, 176.8), (3, 1, 2.4), 0)
cx(h, "Metal", (0, -8, 165), (30, 17, 6.6), 1.2, topo=(1, 1))                           # queixo de ferro
cx(h, "Metal escuro", (0, -16.8, 165.4), (1.4, 0.8, 6), 0)
for s in (-1, 1):
    cx(h, "Metal luz", (s * 11, -16.8, 166.4), (2, 1, 2), 0)
    cx(h, "Cabelo sombra", (s * 14.6, -5, 180), (2.6, 7, 17), 0.5, topo=(1, 1.2))        # costeletas
    cx(h, "Lente", (s * 7.4, -16.6, 193.6), (12.6, 2.4, 6.4), 0.7)                        # óculos na testa
    cx(h, "Lente luz", (s * 7.4 - 2.6, -18, 195), (3.4, 0.6, 1.4), 0, (0, 20, 0))
    cx(h, "Lente", (s * 16.4, -4, 194), (1.4, 24, 2), 0)
cx(h, "Lente", (0, -16.6, 194.6), (4, 1.6, 1.8), 0)
cx(h, "Boca", (0.8, -14.9, 171.4), (17, 1.4, 5), 0, (0, -4, 0))
cx(h, "Dente", (0.8, -15.5, 171.6), (15.4, 0.9, 3.4), 0, (0, -4, 0))
cx(h, "Boca", (0.8, -16.0, 171.6), (15.4, 0.5, 0.7), 0, (0, -4, 0))
# cabelo azul: laterais curtas e o topete jogado para a frente e para cima
cx(h, "Cabelo", (0, 1.4, 197), (32, 29.5, 6), 1.2)
cx(h, "Cabelo", (0, 13.8, 184), (31.6, 5, 26), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.6, 5.5, 190), (3.6, 18, 14), 0.8)
cx(h, "Cabelo", (0, -11, 203), (27, 17, 11), 2.4, (-14, 0, 0))
cx(h, "Cabelo luz", (0, -17, 207), (22, 9, 9), 1.8, (-24, 0, 0))
cx(h, "Cabelo", (0, 5, 202.6), (24, 20, 7), 1.6, (12, 0, 0))
for s in (-1, 1):
    cx(h, "Cabelo sombra", (s * 7, -4, 207.4), (1.4, 18, 1.4), 0, (-4, 0, 0))
c.gerar()
