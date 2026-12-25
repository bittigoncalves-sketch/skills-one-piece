# -*- coding: utf-8 -*-
"""
GAB, o Uivador, do bando do Ruivo, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_gab_ref.glb

    blender -b -P tools/blender/gab_visual.py

Conferido em https://daddyjim.com/one-piece/character/Gab (texto): grande, pele escura, cabelo castanho-escuro desgrenhado como juba, barba curta, dentes
pontudos, ar de leão; veste marrom parecida com uma capa (Marineford); sem arma, luta com rugidos. A página não diz como ele era 12 anos antes: usar esta
aparência, e a camiseta clara rasgada, a calça, a faixa, as sandálias, o colar e as cores, são interpretação nossa.
"""
import math
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "8a5636", "Pele sombra": "633a22", "Pele luz": "a56c47", "Lábio": "6e3a2c", "Olho": "fff3c8", "Íris": "c98a1e", "Pupila": "100c0a", "Boca": "3d1214",
    "Dente": "fffbee", "Juba": "4a2c1c", "Juba luz": "6b4329", "Juba sombra": "301b11", "Capa": "8f6236", "Capa luz": "b27e49", "Capa sombra": "684524",
    "Pelo": "e2cda0", "Pelo sombra": "bfa676", "Camiseta": "ece6d6", "Camiseta sombra": "c6bea8", "Faixa": "b8452f", "Faixa luz": "d8654a",
    "Calça": "3e5068", "Calça luz": "566c88", "Calça sombra": "2b394c", "Sandália": "5e3a22", "Sola": "2a190f", "Ouro": ("e6ad38", 0.5, 0.35), "Osso": "efe4c6",
}
c = Chefe("gab", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril e pernas grossas: calça rasgada na canela, sandálias
q = c.grupo("Quadril", (0, 0, 95))
cx(q, "Calça", (0, 0, 95), (46, 28, 14))
cx(q, "Faixa", (0, 0, 104.5), (48, 30, 10), 1.0)
for k in range(3):
    cx(q, "Faixa luz", (0, -15.2, 101.4 + k * 3.2), (45, 1.2, 0.9), 0, (0, (-2, 3, -2)[k], 0))
cx(q, "Faixa luz", (-16, -16.4, 104), (9, 4.4, 9.4), 0.9)
cx(q, "Faixa", (-19.5, -16.0, 86), (9.5, 2.6, 30), 0.7, (0, 7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 14, 0, 94), q)
    cx(p, "Calça", (s * 14.4, 0, 69), (25, 27.5, 48), 1.6, topo=(0.97, 1.0))
    cx(p, "Calça", (s * 14.4, 0, 39), (25.5, 28, 15), 1.4)
    for i in range(4):                                                         # barra rasgada
        for y in (-13.2, 13.2):
            cx(p, "Calça" if i % 2 else "Calça sombra", (s * 14.4 + (i - 1.5) * 6.2, y, 30), (5.8, 1.6, 8 - (i % 2) * 3), 0, (180, 0, 0), topo=(0.5, 1))
        cx(p, "Calça sombra", (s * 27.0, (i - 1.5) * 6.6, 30), (1.4, 6, 7 - (i % 2) * 3), 0, (180, 0, 0), topo=(1, 0.5))
    cx(p, "Calça luz", (s * 16, -13.6, 62), (12, 1.4, 11), 0.4, (0, s * 5, 0))        # remendo do joelho
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 14.4 + k * 7, -13.8, 78), (1.5, 1.2, 18), 0, (0, k * 8, 0))
    cx(p, "Pele", (s * 14.4, 0.6, 21), (17.5, 19.5, 28), 1.4, topo=(1.12, 1.12))
    cx(p, "Pele luz", (s * 14.4, -9.4, 22), (7, 1.6, 18), 0.4)
    cx(p, "Pele", (s * 14.4, -4.6, 7), (18.5, 30, 7.4), 1.2, topo=(0.9, 0.74), desl=(0, 3))
    for k in range(4):
        cx(p, "Pele luz", (s * 14.4 + (k - 1.5) * 4.5, -20, 5.6), (4.1, 5.4, 4.4), 0.6)
    cx(p, "Sandália", (s * 14.4, -4.4, 2.4), (21, 36, 2.8), 0.4)
    cx(p, "Sola", (s * 14.4, -4.4, 0.8), (21.4, 36.4, 1.6), 0)
    cx(p, "Sandália", (s * 14.4, -12, 8.8), (20, 5, 5.6), 0.6, (-14, 0, 0))
    cx(p, "Sandália", (s * 14.4, 0.8, 13.4), (20, 22, 3.4), 0.5)

# ------------------------------------------------------------------ tronco de leão: camiseta rasgada, capa marrom curta de gola peluda (aberta para trás: a coxa não a fura)
t = c.grupo("Tronco", (0, 0, 102))
cx(t, "Camiseta", (0, 0, 119), (44, 26, 30), 1.2)
cx(t, "Camiseta", (0, 0, 143), (62, 31, 25), 2.0)
cx(t, "Pele", (0, 1, 159), (22, 21, 12), 1.2)
cx(t, "Pele", (0, -14.2, 151.5), (13, 4, 9), 0.9, topo=(1.7, 1))
cx(t, "Camiseta sombra", (0, 0, 106.6), (45, 27, 4), 0.6)
for s in (-1, 1):
    cx(t, "Camiseta", (s * 12, -15.2, 139.5), (21, 3.4, 13), 1.4)
    cx(t, "Camiseta sombra", (s * 12, -15.6, 132.4), (19, 1.6, 1.6), 0, (0, s * -6, 0))
    cx(t, "Camiseta sombra", (s * 9, -13.4, 118), (1.4, 1.0, 20), 0, (0, s * -5, 0))
    cx(t, "Pele", (s * 14, 1, 157.4), (16, 19, 7), 1.4, (0, s * 20, 0))
for k in range(7):                                                             # colar de presas
    x = (k - 3) * 4.6
    cx(t, "Osso", (x, -17.8, 146 + abs(k - 3) * 2.4), (3, 2, 6.4), 0, (180, x * 1.2, 0), topo=(0.3, 0.6))
cx(t, "Capa", (0, 31, 115), (84, 6, 78), 1.2, topo=(0.84, 1), desl=(0, -14))
cx(t, "Capa sombra", (0, 27.4, 114), (78, 1.2, 74), 0, topo=(0.84, 1), desl=(0, -14))
for k, x in enumerate((-30, -15, 0, 15, 30)):                                   # pregas
    cx(t, "Capa luz" if k % 2 else "Capa sombra", (x, 34.4, 112), (4.4, 2.6, 70), 0.5, topo=(0.7, 1), desl=(-x * 0.13, -12.6))
for i in range(9):                                                             # barra em tiras
    cx(t, "Capa" if i % 2 else "Capa sombra", ((i - 4) * 9.3, 32, 73.5), (8.8, 5, 12 - (i % 3) * 2.6), 0.4, (172, 0, 0), topo=(0.55, 1))
for s in (-1, 1):
    cx(t, "Capa", (s * 42, 20, 115), (5, 25, 78), 1.0, topo=(1, 0.7), desl=(s * -6.4, -9))
    cx(t, "Capa", (s * 32, 1, 157), (29, 33, 7), 1.6, (0, s * 14, 0))
    bastao(t, "Sandália", (s * 24, -16.6, 156), (s * 9, -18.2, 148), 2.6, 0.4)          # cordão que prende a capa
cx(t, "Ouro", (0, -18.6, 146.4), (6, 2, 6), 0.8, (0, 45, 0))
pelo(t, ["Pelo", "Pelo", "Pelo sombra"], [(-26, -15, 157), (-36, -4, 160), (-34, 12, 163), (-14, 18, 166), (14, 18, 166), (34, 12, 163), (36, -4, 160), (26, -15, 157)],
     (10, 10, 10), 6.6, 0.26)

# ------------------------------------------------------------------ braços enormes, munhequeira de pelo
for s in (-1, 1):
    b = c.grupo("Braço", (s * 41, 0, 147), t)
    cx(b, "Camiseta", (s * 46, 0, 142), (23, 26, 19), 2.2)
    for i in range(4):
        cx(b, "Camiseta" if i % 2 else "Camiseta sombra", (s * 46 + (i - 1.5) * 5.6, -12.4, 130.5), (5.2, 1.6, 8 - (i % 2) * 3), 0, (180, 0, 0), topo=(0.4, 1))
        cx(b, "Camiseta sombra" if i % 2 else "Camiseta", (s * 57.2, (i - 1.5) * 6.2, 130.5), (1.6, 5.8, 8 - (i % 2) * 3), 0, (180, 0, 0), topo=(1, 0.4))
    cx(b, "Pele", (s * 46.4, 0, 125), (20.5, 23, 22), 1.6)
    cx(b, "Pele luz", (s * 46.6, -11, 126), (14, 3, 13), 1.2)
    cx(b, "Pele", (s * 47, 0, 105), (19, 21.5, 24), 1.4, topo=(1.06, 1.06))
    cx(b, "Sandália", (s * 47, 0, 98.6), (21, 23.4, 7), 0.8)
    pelo(b, ["Pelo", "Pelo sombra"], [(s * 47 + x, y, 102.5) for x, y in ((-10, -11), (10, -11), (10, 11), (-10, 11), (-10, -11))], (6, 6, 5), 5.0, 0.2)
    m = c.mao(b, s, "Pele", (47, 92), "Pele luz")
    for k in range(4):                                                         # unhas compridas
        cx(m, "Osso", (s * 49, -7.0 + k * 4.4, 68.6), (4, 2.6, 2.6), 0)

# ------------------------------------------------------------------ cabeça: rugido de presas, juba em camadas, barba curta
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Juba sombra", ruga=-12)
cx(h, "Pele", (0, -17.6, 177.2), (9, 5.4, 6), 1.2, topo=(0.7, 0.8))                    # nariz largo
cx(h, "Lábio", (0, -15.2, 169.6), (22, 2.2, 10), 1.0)
cx(h, "Boca", (0, -16.0, 169.6), (19, 1.4, 7.4), 0)
for k in range(6):                                                             # dentes de serra, em cima e embaixo
    a = 1.5 if k in (1, 4) else 1.0
    cx(h, "Dente", ((k - 2.5) * 3.05, -16.9, 173.2 - 1.4 * a), (2.8, 1.1, 2.8 * a), 0, (180, 0, 0), topo=(0.25, 0.8))
    cx(h, "Dente", ((k - 2.5) * 2.9, -16.9, 166.0 + 1.2 * a), (2.6, 1.1, 2.4 * a), 0, topo=(0.25, 0.8))
u = c.rng.uniform
CORES = ["Juba", "Juba luz", "Juba", "Juba sombra"]
for i in range(6):                                                             # barba
    x = (i - 2.5) * 4.6
    cx(h, CORES[i % 4], (x, -14.6, 161.8 + abs(x) * 0.12), (5, 4.4, 8), 0.7, (170, x * 1.4, 0), topo=(0.35, 0.5))
for s in (-1, 1):
    cx(h, "Juba", (s * 14.6, -8, 168), (4, 10, 12), 0.9)
    cx(h, "Pele sombra", (s * 10.6, -14.8, 176.4), (6.4, 0.9, 1.2), 0, (0, s * 24, 0))
cx(h, "Juba sombra", (0, 13, 180), (36, 10, 40), 2.0)
cx(h, "Juba", (0, 1, 198), (34, 30, 7), 1.6)
n = 0
for camada, (z, raio, comp) in enumerate(((199, 13, 15), (190, 17.5, 17), (179, 19.5, 18), (168, 20, 17), (158, 18, 15))):     # juba: mechas que abrem em leque
    for a in range(-168 + (camada % 2) * 12, 181, 24):
        if (camada and abs(a) < 70) or (camada >= 3 and abs(a) < 80):          # o rosto fica livre
            continue
        dx, dy = math.sin(math.radians(a)), -math.cos(math.radians(a))
        tomba = math.radians((34, 74, 112, 136, 152)[camada] + u(-8, 8))
        v = Vector((dx * math.sin(tomba), dy * math.sin(tomba), math.cos(tomba)))
        onde = Vector((dx * raio, dy * raio * 0.9 + 1, z)) + v * comp * 0.35
        giro = [math.degrees(k) for k in v.to_track_quat("Z", "Y").to_euler("XYZ")]
        cx(h, CORES[(n * 3 + camada) % 4], onde, (13.5, 11, comp), 1.4, giro, topo=(0.42, 0.45))
        n += 1

c.gerar()
