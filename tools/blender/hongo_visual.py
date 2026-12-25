# -*- coding: utf-8 -*-
"""
HONGO, do bando do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_hongo_ref.glb

    blender -b -P tools/blender/hongo_visual.py

Conferido em https://daddyjim.com/one-piece/character/Hongo (texto): magro; cabelo loiro sujo preso num rabo de cavalo curto; cicatriz costurada no lado
esquerdo da testa; casaco aberto com o peito à mostra; sabre e arma de haste; 12 anos antes era quase igual, com um par de dentes faltando.
Cores do casaco, da calça e da faixa, botas, curativos no braço e levar só o sabre (sem a haste) são interpretação nossa.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "dfa678", "Pele sombra": "ae7650", "Pele luz": "eebc90", "Olho": "fff9ec", "Íris": "56705a", "Pupila": "14110f", "Boca": "5e2424", "Dente": "fbf3da",
    "Cabelo": "c2a052", "Cabelo luz": "dcbf78", "Cabelo sombra": "947433", "Cicatriz": "9c4638", "Ponto": "4a2320",
    "Casaco": "7a2f3a", "Casaco luz": "a04a52", "Casaco sombra": "561f29", "Forro": "d9b876", "Faixa": "2f7d86", "Faixa luz": "52a6ac",
    "Calça": "d3c39c", "Calça luz": "e8dbb8", "Calça sombra": "ab9a72", "Bota": "33303c", "Bota luz": "524d5e", "Sola": "18161c", "Atadura": "f0eadb", "Atadura sombra": "c9c0aa",
    "Ouro": ("e6ad38", 0.5, 0.35), "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "3d2a20", "Cabo": "2f7d86",
}
c = Chefe("hongo", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça larga presa no tornozelo
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (37, 23, 14))
cx(q, "Faixa", (0, 0, 106), (38.5, 24.5, 9), 1.0)
for k in range(3):
    cx(q, "Faixa luz", (0, -12.4, 103.2 + k * 2.9), (36, 1.2, 0.9), 0, (0, (2, -3, 1)[k], 0))
cx(q, "Faixa luz", (-11, -13.6, 105), (7.6, 4, 8), 0.9)
cx(q, "Faixa", (-14, -13.4, 91), (7.6, 2.4, 24), 0.7, (0, 6, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.4, 0, 96), q)
    cx(p, "Calça", (s * 12, 0, 69), (20.5, 23, 53), 1.4, topo=(0.94, 0.98))
    cx(p, "Calça", (s * 12.2, 0, 34), (22.5, 25, 22), 2.2, topo=(0.98, 0.98))
    cx(p, "Calça sombra", (s * 12, 0, 22), (18, 20, 3.4), 0.6)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 12 + k * 5, -12.2, 56), (1.4, 1.2, 34), 0, (0, k * 6, 0))
    cx(p, "Calça luz", (s * 12.2, -12.8, 30), (14, 1.2, 1.4), 0, (0, s * 8, 0))
    cx(p, "Bota", (s * 12, 0.4, 15), (15.5, 17.5, 14), 1.0)
    cx(p, "Bota luz", (s * 12, 0.4, 19), (17, 19, 3), 0.5)
    cx(p, "Bota", (s * 12, -4, 7), (17, 28.5, 8.6), 1.2, topo=(0.93, 0.82), desl=(0, 2.2))
    cx(p, "Bota luz", (s * 12, -19, 6), (14, 8, 6.2), 1.0, topo=(0.8, 0.7), desl=(0, 1))
    for k in range(2):
        bastao(p, "Atadura", (s * 12 - 4, -10.6 - k * 3, 12.4 - k), (s * 12 + 4, -10.6 - k * 3, 12.4 - k), 1.2, 0)
    cx(p, "Sola", (s * 12, -4.6, 1.6), (18, 34, 3.2), 0.4)

# ------------------------------------------------------------------ tronco magro, casaco comprido aberto
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (30, 18, 28))
cx(t, "Pele", (0, 0, 143), (42, 20, 23), 1.4)
cx(t, "Pele", (0, 1, 159), (15, 14, 12), 1.0)
cx(t, "Pele sombra", (0, -10.2, 130), (1.3, 1.0, 34), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 6.2, -10.0, 143.5), (10.6, 2.0, 9), 0.8)
    cx(t, "Pele sombra", (s * 6.2, -10.8, 138.2), (9.6, 1.0, 1.2), 0, (0, s * -6, 0))
    for z in (129, 121.5, 114):
        cx(t, "Pele luz", (s * 4.4, -9.2, z), (6.6, 1.4, 5.4), 0.5)
    bastao(t, "Pele sombra", (s * 3, -10.8, 154), (s * 11, -10.6, 155.4), 1.4, 0)     # clavícula
    cx(t, "Casaco", (s * 17.4, -11.0, 128), (10.5, 4, 56), 0.9, (0, s * 4, 0))
    cx(t, "Forro", (s * 11.9, -11.6, 128), (1.6, 3.8, 54), 0, (0, s * 4, 0))
    cx(t, "Casaco luz", (s * 13.6, -13.4, 145), (7, 2.2, 21), 0.6, (0, s * 13, 0), topo=(1.5, 1))
    cx(t, "Casaco", (s * 20.6, -10.6, 82), (12, 4, 44), 0.9, (0, s * -5, 0))            # aba da frente
    cx(t, "Forro", (s * 15.4, -10.8, 82), (1.4, 3.6, 43), 0, (0, s * -5, 0))
    cx(t, "Casaco", (s * 24.4, 0.5, 107), (4.6, 24, 95), 0.9, desl=(s * -2.4, 0))
    cx(t, "Casaco", (s * 16, 0.6, 156), (17, 23, 5), 1.0, (0, s * 13, 0))
    cx(t, "Casaco luz", (s * 10.4, 4, 161.5), (4, 15, 9), 0.8, (0, s * 16, 0))
    cx(t, "Casaco sombra", (s * 21, -13.0, 88), (9, 1.2, 2.6), 0)
    for z in (113, 122, 131):
        cx(t, "Ouro", (s * 17.6, -13.4, z), (2.6, 1.4, 2.6), 0.4)
cx(t, "Casaco", (0, 12.6, 107), (49, 4, 95), 0.9, topo=(0.93, 1), desl=(0, -1.6))
cx(t, "Forro", (0, 10.4, 80), (45, 1.0, 40), 0)
cx(t, "Casaco luz", (0, 11, 161.5), (23, 4, 9), 0.8)
cx(t, "Casaco sombra", (0, 15.0, 84), (1.6, 1.0, 46), 0)
cx(t, "Casaco sombra", (0, 14.6, 110), (30, 1.4, 4), 0.4)
for s in (-1, 1):
    cx(t, "Ouro", (s * 12.5, 15.6, 110), (2.6, 1.2, 2.6), 0.4)
cx(t, "Forro", (0, 14.8, 63), (48, 1.4, 2.4), 0)

# ------------------------------------------------------------------ braços: manga arregaçada, atadura no antebraço direito
for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 149), t)
    cx(b, "Casaco", (s * 34.6, 0, 137), (16, 19, 31), 1.3, topo=(1.06, 1.06))
    cx(b, "Casaco luz", (s * 34.8, 0, 120.6), (17.6, 20.4, 5.6), 0.8)
    cx(b, "Casaco sombra", (s * 42.8, 0, 137), (0.9, 12, 1.3), 0, (14, 0, 0))
    cx(b, "Pele", (s * 34.8, 0, 106), (12, 14, 26), 1.0, topo=(1.08, 1.08))
    if s == -1:
        for k in range(5):
            cx(b, "Atadura" if k % 2 else "Atadura sombra", (-34.8, 0, 98 + k * 3.8), (13.4 + k * 0.2, 15.4 + k * 0.2, 4), 0.4, (0, 4 if k % 2 else -4, 0))
    else:
        cx(b, "Pele luz", (34.8, -7.2, 107), (6, 1.4, 16), 0.4)
        cx(b, "Ouro", (34.8, 0, 97.4), (13.6, 15.6, 2.8), 0.5)
    c.mao(b, s, "Pele", (34.8, 93), "Pele luz")

# ------------------------------------------------------------------ cabeça: testa com a costura, dois dentes a menos, rabo de cavalo curto
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-3)
cx(h, "Boca", (0, -14.9, 170.2), (15, 1.2, 5), 0, (0, 4, 0))
cx(h, "Boca", (-8.4, -14.8, 171.9), (2.2, 1.2, 3), 0, (0, 24, 0))
for k in range(5):
    if k not in (1, 2):
        cx(h, "Dente", ((k - 2) * 2.9, -15.5, 171.4 - (k - 2) * 0.2), (2.7, 0.9, 2.4), 0, (0, 4, 0))
for k in range(4):                                                             # os de baixo
    cx(h, "Dente", ((k - 1.5) * 2.8, -15.5, 168.4 - (k - 1.5) * 0.2), (2.6, 0.9, 1.3), 0, (0, 4, 0))
cx(h, "Cabelo sombra", (0, -15.0, 165.4), (4, 1.4, 3.6), 0.3)
bastao(h, "Cicatriz", (3.6, -15.2, 194.6), (12.6, -15.2, 187.6), 1.5, 0)             # corte costurado
for k in range(4):
    x, z = 4.8 + k * 2.3, 193.6 - k * 1.8
    bastao(h, "Ponto", (x - 1.3, -15.7, z - 1.8), (x + 1.3, -15.7, z + 1.8), 0.8, 0)
cx(h, "Cabelo", (0, 2.6, 197.6), (31.5, 27.5, 5.4), 1.4, topo=(0.9, 0.9))
cx(h, "Cabelo", (0, 14.6, 184), (30.8, 4.8, 25), 1.2)
u = c.rng.uniform
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.5, 5.6, 188), (2.8, 18, 16), 0.9)
    cx(h, "Cabelo sombra", (s * 15.4, -6.2, 186), (2.4, 4, 13), 0.5)
for i in range(6):                                                             # puxado para trás, com fios soltos
    x = (i - 2.5) * 5
    bastao(h, ("Cabelo luz", "Cabelo", "Cabelo sombra")[i % 3], (x, -12.8, 197.4), (x * 0.7, 14.5, 200.8), 3.4, 0.6)
for x, dx, z in ((-10, -4, 186), (-5, -3, 189)):
    bastao(h, "Cabelo luz", (x, -14.6, 198), (x + dx, -17.0, z), 2.8, 0.6)
cx(h, "Faixa", (0, 18.6, 193), (8.6, 4.6, 7), 0.8)
for k in range(5):                                                             # rabo curto e arrepiado
    a = (k - 2) * 15
    cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[k % 3], ((k - 2) * 2.4, 23.5 + abs(k - 2) * -0.8, 187.5 + u(-1, 1)), (5, 5, 16), 0.9, (152, a, 0), topo=(0.4, 0.5))

# ------------------------------------------------------------------ sabre na cintura: a bainha fica, a lâmina vai para a mão
ONDE, GIRO = Vector((28.5, -15, 106)), (50, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 9.6, ONDE + v * 80, 5.4, 0.6)
for a, b in ((9.4, 13), (76, 82)):
    bastao(t, "Ouro", ONDE + v * a, ONDE + v * b, 6.2, 0.5)
bastao(t, "Faixa", ONDE + v * 22, ONDE + v * 25, 6.4, 0.4)
bastao(g, "Cabo", (0, 9, 0), (0, -6, 0), 4.0, 0.6)
for k in range(4):
    cx(g, "Atadura", (0, 7 - k * 3.8, 0), (4.5, 0.9, 4.5), 0, (0, 0, 20))
cx(g, "Ouro", (0, 10.6, 0), (5, 3, 5), 0.7)
cx(g, "Ouro", (0, -7.4, 0), (8, 2.4, 11), 0.8)
cx(g, "Aço", (0, -41, 0), (1.8, 65, 4.4), 0.4)
cx(g, "Aço luz", (0, -41, -2.1), (0.8, 64, 1.0), 0)
cx(g, "Aço", (0, -75.4, 0.8), (1.5, 6, 2.8), 0.3)

c.gerar()
