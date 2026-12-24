# -*- coding: utf-8 -*-
"""
MONT BLANC NOLAND, o explorador de Lvneel, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mont_blanc_noland_ref.glb

    blender -b -P tools/blender/mont_blanc_noland_visual.py

Conferido em https://daddyjim.com/one-piece/character/Mont-Blanc-Noland (texto): alto e forte (2,20 m), pele bronzeada, nariz redondo, cabelo castanho com um
tufo em forma de castanha em cima, casaco escuro de gola alta fechado por cinto, lenço laranja, calça listrada azul e branca, sapato comum, faixa laranja com
medalhas, espada na cintura esquerda.
Interpretação nossa: tom do casaco (verde-azulado escuro), a faixa por cima dele (na obra fica por baixo, sem aparecer), as luvas e o comprimento do casaco.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import cabelo_curto, perna  # noqa: E402

PALETA = {
    "Pele": "cf9465", "Pele sombra": "9d683f", "Pele luz": "e0aa7c", "Olho": "fffaf0", "Íris": "3b2416", "Pupila": "140c08", "Boca": "74392c",
    "Cabelo": "7a4424", "Cabelo luz": "a0622f", "Cabelo sombra": "553018", "Castanha": "8c4f26", "Castanha luz": "b87636", "Castanha base": "d9b478",
    "Casaco": "27434f", "Casaco luz": "3a6070", "Casaco sombra": "1a2f39", "Laranja": "ea8a2e", "Laranja luz": "f8ac56", "Laranja sombra": "bd6618",
    "Branco": "f3f1ea", "Azul": "3f68b0", "Couro": "5c3820", "Sapato": "33231b", "Sola": "17100c", "Ouro": ("efb93a", 0.55, 0.3), "Fita": "c0342e",
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "2a2230", "Cabo": "ece4d2",
}
c = Chefe("mont_blanc_noland", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Branco", (0, 0, 97), (40, 24, 14), 1.0)
for s in (-1, 1):
    p = perna(c, q, s, "Branco", "Azul", "Sapato", "Sola", 20, 12)
    for k in (-1, 0, 1):                                                              # listras azuis da calça
        for z, a in ((74, 43), (33, 38)):
            cx(p, "Azul", (s * 12.4 + k * 7, -11.9, z), (3, 1, a), 0)
            cx(p, "Azul", (s * 12.4 + k * 7, 11.9, z), (3, 1, a), 0)
            cx(p, "Azul", (s * 23, k * 7, z), (1, 3, a), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Casaco", (0, 0, 121), (43, 26, 34), 1.4)
cx(t, "Casaco", (0, 0, 144), (54, 28, 24), 2.0)
cx(t, "Pele", (0, 1, 160), (19, 17, 12), 1.0)
cx(t, "Couro", (0, 0, 108), (45, 28, 7), 0.8)                                           # cinto que fecha o casaco
cx(t, "Ouro", (0, -14.8, 108), (10, 1.8, 7.6), 0.6)
cx(t, "Couro", (0, -15.6, 108), (5, 1, 3.4), 0)
cx(t, "Casaco sombra", (1.4, -14.2, 134), (1.4, 1.2, 46), 0)
for z in (118, 126, 134):
    for s in (-1, 1):
        cx(t, "Ouro", (s * 7, -14.0, z), (3, 1.4, 3), 0.4)
for s in (-1, 1):                                                                    # aba do casaco: abre na frente, até o meio da coxa
    cx(t, "Casaco", (s * 14.6, -10.4, 88), (19, 7, 37), 1.0, (-5, 0, 0))
    cx(t, "Casaco luz", (s * 6, -14.4, 88), (2.4, 1.2, 36), 0, (-5, 0, 0))
    cx(t, "Casaco", (s * 23.6, 1, 88), (4.6, 28, 37), 1.0, (0, s * -5, 0))
    cx(t, "Casaco", (s * 18, 0, 158), (22, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Casaco", (s * 13.4, 2, 164), (4.6, 22, 13), 1.0, (0, s * 12, 0))                    # gola alta
    cx(t, "Casaco luz", (s * 13.8, -10, 163.6), (6, 3, 12), 0.6, (0, s * 14, 0))
cx(t, "Casaco", (0, 15, 88), (46, 5, 37), 1.0, topo=(0.94, 1), desl=(0, -2.6))
cx(t, "Casaco sombra", (0, 17.4, 84), (1.6, 1.4, 28), 0, desl=(0, -2))
cx(t, "Casaco", (0, 12.6, 164), (28, 4.4, 13), 0.9)
cx(t, "Laranja", (0, -8, 159), (23, 12, 9), 1.8)                                         # lenço
cx(t, "Laranja luz", (0, -13.4, 157), (9, 5, 8), 1.2)
cx(t, "Laranja", (-4, -14.8, 147.6), (8, 3, 15), 0.7, (0, 10, 0), topo=(0.8, 1))
cx(t, "Laranja sombra", (4.6, -14.6, 149), (7, 2.6, 12), 0.7, (0, -14, 0), topo=(0.8, 1))
for lado in (-1, 1):                                                                 # faixa com medalhas
    bastao(t, "Laranja", (-22, lado * 14.6, 154), (18, lado * 14.6, 114), 5.4, 0.4)
for k in range(4):
    x, z = -15 + k * 8.6, 147 - k * 8.6
    cx(t, "Fita", (x, -18, z), (3.4, 1, 5), 0)
    cx(t, "Ouro", (x, -18.4, z - 5), (5.4, 1.4, 5.4), 0.8, (0, 45, 0))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 150), t)
    cx(b, "Casaco", (s * 38.4, 0, 140), (19, 22, 28), 1.8, topo=(1.06, 1.06))
    cx(b, "Casaco", (s * 38.6, 0, 113), (17, 19.6, 24), 1.4)
    cx(b, "Casaco luz", (s * 38.6, 0, 102), (19.4, 22, 8), 1.0)
    for y in (-5, 1):
        cx(b, "Ouro", (s * 48.6, y, 102), (1.2, 2.6, 2.6), 0)
    c.mao(b, s, "Pele", (38.6, 96), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-4)
cx(h, "Pele luz", (0, -17.6, 178), (7.6, 6, 7.6), 1.8)                                    # nariz redondo
cx(h, "Boca", (0.6, -14.9, 170), (12, 1.1, 1.8), 0)
for s in (-1, 1):
    cx(h, "Boca", (0.6 + s * 6.4, -14.9, 171.2), (2.4, 1.1, 1.8), 0, (0, s * -34, 0))
    cx(h, "Cabelo", (s * 15, -7.4, 178), (2.8, 6.4, 18), 0.4, topo=(1, 1.2))
cabelo_curto(c, h, "Cabelo", "Cabelo luz")
cx(h, "Cabelo sombra", (0, 16.8, 176), (27, 1.4, 12), 0)
# a castanha: base clara, corpo gordo e ponta
cx(h, "Castanha base", (0, 1, 201.6), (22, 20, 5), 1.4)
cx(h, "Castanha", (0, 1, 208), (27, 24, 11), 3.0)
cx(h, "Castanha", (0, 1, 215.6), (20, 18, 7), 2.0, topo=(0.7, 0.7))
cx(h, "Castanha luz", (0, 1, 221), (8, 8, 7), 0.8, topo=(0.3, 0.3))
cx(h, "Castanha luz", (-6, -11.4, 209), (4, 1.4, 7), 0.4)

# espada na cintura esquerda: bainha fica, lâmina vai para a mão
ONDE, GIRO = Vector((30, -17, 108)), (46, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 9.6, ONDE + v * 86, 5.2, 0.6)
for a, d in ((9.4, 13), (82, 88)):
    bastao(t, "Ouro", ONDE + v * a, ONDE + v * d, 6.0, 0.5)
bastao(t, "Laranja", ONDE + v * 24, ONDE + v * 27, 6.2, 0)
bastao(g, "Cabo", (0, 13, 0), (0, -6, 0), 4.2, 0.6)
for k in range(4):
    cx(g, "Bainha", (0, 10 - k * 4.4, 0), (4.6, 1.4, 4.6), 0, (0, 45, 0))
cx(g, "Ouro", (0, 14.4, 0), (5.2, 3, 5.2), 0.7)
cx(g, "Ouro", (0, -7.4, 0), (9.6, 2.4, 9.6), 1.4)
cx(g, "Aço", (0, -44, 0), (1.7, 71, 4.4), 0.4)
cx(g, "Aço luz", (0, -44, -2.1), (0.8, 70, 1.0), 0)
cx(g, "Aço", (0, -81, 0.7), (1.5, 6, 2.8), 0.3)
c.gerar()
