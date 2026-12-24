# -*- coding: utf-8 -*-
"""
WAPOL (Drum), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_wapol_ref.glb

    blender -b -P tools/blender/wapol_visual.py

Conferido em https://daddyjim.com/one-piece/character/Wapol (texto): queixo de placas de lata com dobradiça, cabelo violeta escuro, corpo largo e pesado,
capa de capuz feita de pele de White Walkie, armadura de lata, luvas grossas, calção de lã, cinto e botas curtas, 2,07 m.
Dentes serrilhados, coroa pequena e as cores da armadura: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "efc4a0", "Pele sombra": "c68f6c", "Olho": "fffaf0", "Íris": "5a3a7a", "Pupila": "15110f", "Boca": "3a1218", "Língua": "c94a58",
    "Cabelo": "46296b", "Cabelo luz": "6a4596", "Lata": ("a9b1bd", 0.55, 0.35), "Lata luz": ("d5dbe4", 0.5, 0.3), "Lata sombra": ("6c7482", 0.5, 0.45),
    "Rebite": ("e8ab32", 0.45, 0.35), "Pelo": "f7f4ec", "Pelo sombra": "d5d2ca", "Pelo cinza": "bcbdc2", "Garra": "3a3338", "Forro": "7a2440",
    "Luva": "7c4a2c", "Luva luz": "9c6440", "Lã": "4a7a52", "Lã luz": "6a9c70", "Bota": "5a3626", "Sola": "24181a", "Ouro": ("f2b834", 0.45, 0.3), "Rubi": "c9283c",
}
PELOS = ["Pelo", "Pelo", "Pelo sombra", "Pelo cinza"]
c = Chefe("wapol", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril e pernas curtas de aparência: calção bufante de lã
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Lã", (0, -1, 96), (54, 38, 16), 1.6)
cx(q, "Luva", (0, -2, 105), (62, 47, 8), 1.0)
cx(q, "Ouro", (0, -26.4, 105), (15, 2.4, 11), 0.8)
cx(q, "Rubi", (0, -28.0, 105), (6, 1.4, 5), 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 14, 0, 96), q)
    cx(p, "Lã", (s * 15.5, 0, 74), (28, 32, 42), 2.4, topo=(0.96, 1.0))
    for k in range(4):                                                         # canelado da lã
        cx(p, "Lã luz", (s * 15.5 - 10 + k * 6.6, -16.2, 74), (2.2, 1.6, 36), 0.4)
        cx(p, "Lã luz", (s * 15.5 - 10 + k * 6.6, 16.2, 74), (2.2, 1.6, 36), 0.4)
    cx(p, "Lã luz", (s * 15.5, 0, 53), (26, 30, 5), 0.9)
    cx(p, "Pele", (s * 15.5, 0, 43), (18, 20, 18), 1.0)
    cx(p, "Bota", (s * 15.5, 0, 24), (22, 24, 27), 1.3, topo=(1.06, 1.06))
    pelo(p, PELOS, [(s * 15.5 - 11, -12, 38), (s * 15.5 + 11, -12, 38), (s * 15.5 + 11, 12, 38), (s * 15.5 - 11, 12, 38), (s * 15.5 - 11, -12, 38)], (6.5, 6.5, 6.5), 5.2, 0.2)
    cx(p, "Bota", (s * 15.5, -6, 8.5), (23, 35, 11), 1.5, topo=(0.92, 0.8), desl=(0, 3))
    cx(p, "Lata", (s * 15.5, -21, 7.6), (21, 9, 9), 1.2, topo=(0.85, 0.75), desl=(0, 1))
    cx(p, "Sola", (s * 15.5, -7, 1.6), (24, 40, 3.2), 0.4)

# ------------------------------------------------------------------ tronco: barriga blindada de lata, capa de pele com capuz
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Lata sombra", (0, -1, 124), (60, 44, 36), 2.4)
cx(t, "Lata", (0, -4, 122), (50, 44, 28), 2.4)
cx(t, "Lata", (0, 0, 145), (60, 34, 18), 2.0)
cx(t, "Pele", (0, 0, 158), (24, 21, 10), 1.2)
for z, l, y in ((112, 52, -25.4), (122, 54, -27.0), (132, 52, -26.0)):          # cintas da barriga, com rebites
    cx(t, "Lata luz", (0, y, z), (l - 6, 2.4, 3), 0.4)
    for k in range(5):
        cx(t, "Rebite", ((k - 2) * 10, y - 1.6, z), (2.6, 1.4, 2.6), 0.4)
cx(t, "Lata sombra", (0, -26.4, 122), (1.6, 1.8, 24), 0)
for s in (-1, 1):
    cx(t, "Lata luz", (s * 13.5, -17.6, 146), (24, 4, 14), 1.2)
    cx(t, "Rebite", (s * 21, -20.0, 149.5), (3, 1.6, 3), 0.4)
    cx(t, "Forro", (s * 33, 6, 112), (3, 30, 82), 0.6)
    cx(t, "Pelo", (s * 36.5, 8, 110), (6, 34, 88), 1.4, desl=(s * -3, 0))
    cx(t, "Pelo", (s * 27, 3, 157), (30, 34, 8), 1.8, (0, s * 12, 0))
    bastao(t, "Garra", (s * 12, -21, 154), (s * 9, -23, 144), 3.0, 0.4)          # garras da pele prendendo a capa
    bastao(t, "Garra", (s * 7, -21, 154), (s * 6, -23, 146), 2.6, 0.4)
cx(t, "Pelo", (0, 23, 108), (76, 7, 92), 1.6, topo=(0.86, 1), desl=(0, -3))
cx(t, "Pelo sombra", (0, 27, 122), (22, 2.4, 40), 0.8, topo=(0.4, 1))             # dorso cinza do bicho
cx(t, "Pelo cinza", (0, 27.4, 100), (13, 2.4, 30), 0.8, topo=(1.4, 1))
cx(t, "Pelo", (0, 21, 160), (36, 13, 17), 2.0)                                 # capuz caído, com as orelhas
for s in (-1, 1):
    cx(t, "Pelo", (s * 14, 24, 170), (9, 7, 9), 1.4)
    cx(t, "Pelo sombra", (s * 14, 27.4, 170), (5, 1.4, 5), 0.5)
    cx(t, "Garra", (s * 7, 27.8, 160), (3, 1.4, 3.4), 0.3)
cx(t, "Garra", (0, 28, 154), (6, 2, 4), 0.6)
pelo(t, PELOS, [(-33, -12, 154), (-37, 4, 157), (-30, 18, 160), (0, 20, 163), (30, 18, 160), (37, 4, 157), (33, -12, 154)], (9.5, 9.5, 9.5), 5.4, 0.24)
pelo(t, PELOS, [(-39, -6, 67), (-38, 23, 66), (0, 24.5, 64), (38, 23, 66), (39, -6, 67)], (9, 8, 9), 6.4, 0.2)

# ------------------------------------------------------------------ braços grossos: ombreira de lata e luvas
for s in (-1, 1):
    b = c.grupo("Braço", (s * 38, 0, 149), t)
    cx(b, "Lata", (s * 47, 0, 147), (25, 28, 17), 2.4)
    cx(b, "Lata luz", (s * 47, 0, 139), (26, 29, 3), 0.6)
    for y in (-8, 0, 8):
        cx(b, "Rebite", (s * 59.8, y, 147), (1.6, 3, 3), 0.4)
    cx(b, "Pele", (s * 46.4, 0, 126), (18.5, 20.5, 26), 1.3)
    cx(b, "Pele sombra", (s * 46.4, 0, 115), (19, 21, 1.4), 0)
    cx(b, "Luva", (s * 46.4, 0, 104), (21.5, 23.5, 20), 1.4, topo=(1.1, 1.1))
    pelo(b, PELOS, [(s * 46.4 - 11, -12, 114), (s * 46.4 + 11, -12, 114), (s * 46.4 + 11, 12, 114), (s * 46.4 - 11, 12, 114), (s * 46.4 - 11, -12, 114)], (6, 6, 6), 5.0, 0.2)
    m = c.grupo("Mão", (s * 46.4, 0, 94), b)
    cx(m, "Luva", (s * 46.4, -0.5, 84), (18, 22, 16), 1.6)
    for k in range(4):
        cx(m, "Luva luz", (s * 46.4, -8.4 + k * 5.4, 74), (16, 5.0, 10), 1.0)
    cx(m, "Luva luz", (s * 36.6, -8, 82), (5.6, 7, 13), 1.1, (0, s * -10, 0))

# ------------------------------------------------------------------ cabeça: o queixo de lata que come tudo
h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 184), (33, 30, 24), 1.6)
cx(h, "Pele", (0, -16.4, 183), (7, 5, 7), 1.2)                                  # nariz batata
for s in (-1, 1):
    cx(h, "Pele", (s * 17.6, 2, 184), (3.4, 6.5, 8.5), 0.8)
    cx(h, "Olho", (s * 7.6, -15.0, 187), (8.0, 1.2, 4.8), 0)
    cx(h, "Íris", (s * 6.6, -15.5, 187), (3.4, 1.0, 4.0), 0)
    cx(h, "Pupila", (s * 6.5, -15.9, 187), (1.8, 0.8, 2.4), 0)
    cx(h, "Pele sombra", (s * 7.6, -15.6, 189.8), (9.6, 2.0, 1.8), 0, (0, s * -8, 0))
    cx(h, "Cabelo", (s * 8.4, -15.9, 192.6), (11.5, 2.6, 3.4), 0.6, (0, s * -14, 0))
cx(h, "Boca", (0, -13.8, 171.5), (32, 5, 6), 0)
cx(h, "Língua", (0, -15.2, 169.4), (15, 4, 2.4), 0.5)
cx(h, "Lata", (0, -1.6, 164), (40, 35, 11), 1.8, topo=(1.04, 1.04))               # mandíbula de lata, mais larga que o crânio
cx(h, "Lata luz", (0, -19.6, 163.6), (30, 2.2, 5), 0.5)
cx(h, "Lata sombra", (0, -20.6, 163.6), (1.4, 1.2, 9), 0)
for k in range(7):                                                             # dentes serrilhados de lata e os de cima
    cx(h, "Lata luz", ((k - 3) * 5.1, -17.4, 171.6), (4.6, 3.4, 5.2), 0, topo=(0.2, 0.7))
    if k < 6:
        cx(h, "Olho", ((k - 2.5) * 5.1, -15.6, 173.6), (4.4, 2.4, 4.4), 0, (180, 0, 0), topo=(0.3, 0.8))
for s in (-1, 1):
    cx(h, "Lata", (s * 19.6, 3, 174), (3.4, 11, 13), 0.9)
    cx(h, "Rebite", (s * 21.8, 3, 177), (2, 5, 5), 0.8)                            # dobradiça
    for y in (-12, -3, 8):
        cx(h, "Rebite", (s * 20.9, y, 163.5), (1.4, 2.6, 2.6), 0.4)
    cx(h, "Rebite", (s * 11, -20.9, 163.6), (3, 1.4, 3), 0.4)
    cx(h, "Cabelo", (s * 17.2, 7, 191), (3.4, 18, 14), 0.9)
    cx(h, "Cabelo luz", (s * 18.4, 14, 183), (6, 8, 17), 1.0, (0, s * -12, 0))
cx(h, "Cabelo", (0, 1.5, 197.6), (34.5, 31, 5), 1.2)
cx(h, "Cabelo", (0, 15.6, 183), (34, 5, 30), 1.2)
for i in range(6):
    x = (i - 2.5) * 5.8
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 0, 200.4), (5.4, 30, 3), 0.7)
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 18.6, 181 - (i % 2) * 3), (5.4, 3, 30), 0.7)
cx(h, "Ouro", (0, 0, 203.4), (15, 15, 4), 0.6)                                  # coroinha
for x in (-1, 1):
    for y in (-1, 1):
        cx(h, "Ouro", (x * 5.6, y * 5.6, 207.6), (3.8, 3.8, 6), 0, topo=(0.2, 0.2))
cx(h, "Rubi", (0, -7.8, 203.6), (3, 1.4, 2.6), 0.4)

c.gerar()
