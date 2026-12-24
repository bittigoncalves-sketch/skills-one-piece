# -*- coding: utf-8 -*-
"""
SÃO CHARLOS, Nobre Mundial, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_charlos_ref.glb

    blender -b -P tools/blender/charlos_visual.py

Conferido em https://daddyjim.ai/one-piece/group/Rosward-Family (texto): só quem ele é — Nobre Mundial, filho de São Rosward, o que atirou no Hatchan em Sabaody.
NENHUMA fonte de texto aberta que achamos descreve o visual. Tudo aqui é de memória da obra, sem conferência: gordo, cabelo preso num rolo alto, nariz
escorrendo, bigode ralo, traje branco grosso de gola dura, capa curta, medalhão. A bolha de resina da cabeça ficou de fora: opaca, esconderia o rosto; em
arame, entraria na altura e o encolheria. A pistola de ouro fica na cintura, como enfeite.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import redondo  # noqa: E402

PALETA = {
    "Pele": "f3c6a2", "Pele sombra": "c98f6c", "Pele luz": "fcdcc0", "Corado": "ee9a86", "Olho": "fffaf0", "Íris": "3a2a22", "Pupila": "140e0c", "Boca": "6e2c30", "Dente": "fff8e4",
    "Ranho": "cfe6c4", "Cabelo": "6d4a34", "Cabelo luz": "8f6548", "Cabelo sombra": "4c3223", "Traje": "f6f4ef", "Traje sombra": "cdc8c0", "Costura": "b2aca4",
    "Ouro": ("efb93a", 0.55, 0.3), "Ouro luz": ("ffdf80", 0.5, 0.25), "Capa": "b9333f", "Capa luz": "d95560", "Capa sombra": "8a212c", "Joia": ("3f8fe0", 0.2, 0.25),
    "Luva": "e6e1d6", "Bota": "e9b64a", "Sola": "6a4a2c", "Preto": "26232a",
}
c = Chefe("charlos", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 88))
redondo(c, q, "Traje", 89, 17, 31, 24, 2)
redondo(c, q, "Ouro", 99, 6, 35.6, 28, 0.6)
cx(q, "Ouro luz", (0, -29.4, 99), (12, 2.6, 9), 1.0)
cx(q, "Joia", (0, -31, 99), (6, 1.4, 5), 0.8)
bastao(q, "Ouro", (31, -20, 101), (33, -18, 90), 5, 0.6)                                    # pistola na cintura
bastao(q, "Ouro luz", (32, -16, 99), (32, -38, 95), 3.6, 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 15, 0, 87), q)
    cx(p, "Traje", (s * 15.6, 0, 69), (29, 34, 36), 3.0)                                     # traje em gomos grossos
    cx(p, "Costura", (s * 15.6, 0, 51.6), (27, 32, 2), 0)
    cx(p, "Traje", (s * 15.6, 0, 37), (26, 30, 26), 2.6)
    cx(p, "Costura", (s * 15.6, 0, 60), (30, 35, 1.2), 0)
    cx(p, "Costura", (s * 15.6, 0, 37), (27, 31, 1.2), 0)
    cx(p, "Ouro", (s * 15.6, 0, 22.6), (27.4, 31.4, 4), 0.8)
    cx(p, "Bota", (s * 15.6, 0, 13), (23, 26, 16), 1.8)
    cx(p, "Bota", (s * 15.6, -10, 7), (22, 30, 11), 2.0, topo=(0.86, 0.74), desl=(0, 3))
    cx(p, "Sola", (s * 15.6, -5, 1.7), (24, 41, 3.4), 0.5)

t = c.grupo("Tronco", (0, 0, 98))
for z, alt, w, d in ((107, 13, 36, 30), (119, 13, 38, 32), (131, 13, 37, 30), (142, 11, 34, 25), (151, 8, 29, 20)):
    redondo(c, t, "Traje", z, alt, w, d, 1.6)
for z, w, d in ((113, 37.6, 31.6), (125, 38, 32), (137, 36.4, 28.6)):
    redondo(c, t, "Costura", z, 1.4, w, d, 0)
cx(t, "Ouro", (0, -32.6, 124), (4, 1.6, 40), 0.4)
for z in (110, 119, 128, 137):
    cx(t, "Ouro luz", (0, -33.6, z), (6, 1.6, 4), 0.8)
for k in range(9):                                                                   # corrente e medalhão
    a = (k - 4) / 4
    cx(t, "Ouro", (a * 19, -32.4 + abs(a) ** 2 * 9, 136 + abs(a) ** 1.7 * 16), (4.6, 2.4, 4.6), 0.7)
cx(t, "Ouro luz", (0, -34.6, 131), (12, 2.4, 12), 1.6, (0, 45, 0))
cx(t, "Joia", (0, -36, 131), (5.6, 1.6, 5.6), 0.8, (0, 45, 0))
cx(t, "Pele", (0, 0, 157), (28, 25, 8), 1.6)
for s in (-1, 1):
    cx(t, "Traje", (s * 17, 1, 160), (5, 29, 12), 1.2, (0, s * 18, 0))                         # gola dura
    cx(t, "Ouro", (s * 19, 1, 166), (5.4, 29.6, 2), 0.4, (0, s * 18, 0))
    cx(t, "Capa", (s * 26, 1, 154), (25, 42, 7), 1.8, (0, s * 17, 0))                          # capa curta
    cx(t, "Ouro", (s * 21, -20.6, 152), (7, 3, 7), 1.0)
cx(t, "Traje", (0, 15, 160), (33, 5, 12), 1.2)
cx(t, "Capa", (0, 36, 119), (68, 5.4, 74), 1.6, topo=(0.84, 1), desl=(0, -8))
for x in (-20, -7, 7, 20):
    cx(t, "Capa luz" if x in (-20, 7) else "Capa sombra", (x, 39.2, 116), (3, 1.8, 66), 0, desl=(0, -7))
cx(t, "Ouro", (0, 39.6, 83.4), (69, 6, 3), 0.5)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 37, 0, 145), t)
    cx(b, "Traje", (s * 44, 0, 137), (23, 27, 28), 3.0)
    cx(b, "Costura", (s * 44, 0, 138), (24, 28, 1.2), 0)
    cx(b, "Traje", (s * 45, 0, 109), (21, 24, 25), 2.4)
    cx(b, "Costura", (s * 45, 0, 110), (22, 25, 1.2), 0)
    cx(b, "Ouro", (s * 45, 0, 96.6), (22, 25, 4), 0.8)
    c.mao(b, s, "Luva", (45, 94))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 179), (34, 31, 29), 3.0)
cx(h, "Pele", (0, -1.4, 168), (41, 33, 15), 3.8)                                            # bochechas e papada
cx(h, "Pele luz", (0, -18, 179), (10, 7, 8), 2.0)
for s in (-1, 1):
    cx(h, "Pele", (s * 18.4, 2, 179), (3.6, 7, 10), 0.8)
    cx(h, "Olho", (s * 8.4, -15.8, 184), (8.4, 1.4, 5), 0)
    cx(h, "Íris", (s * 7.2, -16.5, 183.4), (3, 0.9, 3), 0)
    cx(h, "Pele sombra", (s * 8.4, -16.2, 186.8), (10, 2.4, 2.4), 0, (0, s * 9, 0))              # pálpebra caída
    cx(h, "Cabelo", (s * 8.6, -16.2, 191), (9, 2, 2), 0, (0, s * 14, 0))
    cx(h, "Corado", (s * 13.6, -17.6, 172.6), (6, 1, 3), 0)
    cx(h, "Cabelo", (s * 6.4, -18.4, 173.6), (8, 1.2, 1.4), 0, (0, s * 16, 0))                   # bigode ralo
    cx(h, "Cabelo", (s * 17, 5, 186), (4, 21, 17), 1.0)
cx(h, "Ranho", (2.4, -20.4, 172.6), (2.4, 1.6, 8), 0.4, topo=(1.4, 1))
cx(h, "Ranho", (2.4, -20.6, 168), (3.2, 2, 3), 0.7)
cx(h, "Boca", (-1, -18.2, 167.6), (13, 1.4, 5), 0)
cx(h, "Dente", (-3, -19, 169), (3.4, 0.9, 2.4), 0)
cx(h, "Dente", (1.4, -19, 169), (3.4, 0.9, 2.4), 0)
cx(h, "Pele sombra", (0, -17.6, 162.4), (12, 1.2, 1.2), 0)
# cabelo puxado para cima num rolo alto
cx(h, "Cabelo", (0, 2, 196), (36, 31, 7), 2.0)
cx(h, "Cabelo", (0, 16, 182), (35, 5, 28), 1.2)
for k in range(5):
    cx(h, "Cabelo luz" if k % 2 else "Cabelo sombra", ((k - 2) * 6.6, -14.4, 196.4), (2, 1.6, 6), 0)
cx(h, "Ouro", (0, 2, 200.6), (17, 17, 4), 0.8)
cx(h, "Cabelo", (0, 2, 206), (15, 15, 8), 1.6, topo=(1.5, 1.4))
cx(h, "Cabelo", (0, 2, 214), (25, 21, 9), 3.0)
cx(h, "Cabelo luz", (0, 2, 219), (15, 12, 3), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo sombra", (s * 6, -8.8, 214), (1.4, 1.4, 7), 0)
c.gerar()
