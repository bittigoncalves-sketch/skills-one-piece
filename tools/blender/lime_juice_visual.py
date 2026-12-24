# -*- coding: utf-8 -*-
"""
LIME JUICE, do bando do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_lime_juice_ref.glb

    blender -b -P tools/blender/lime_juice_visual.py

Conferido em https://daddyjim.com/one-piece/character/Limejuice (texto): magro e musculoso, loiro; na época da vila Foosha, cabelo mais curto e quase sempre
sorrindo, já com o chapéu em forma de porca (de parafuso) com a caveira e as luvas brancas; luta com um bastão eletrificado. Colete, calça, botas, faixa,
todas as cores e deixar de fora os óculos e o casaco (descritos só para hoje) são interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "e8b084", "Pele sombra": "bb7f57", "Pele luz": "f5c69c", "Olho": "fff9ec", "Íris": "3d7a5a", "Pupila": "14110f", "Boca": "6a2426", "Dente": "fffbee",
    "Cabelo": "eccb62", "Cabelo luz": "fbe392", "Cabelo sombra": "c49a35", "Chapéu": "4a5a2c", "Chapéu luz": "6f8440", "Chapéu sombra": "33401e", "Caveira": "f7f3e4",
    "Colete": "7da035", "Colete luz": "a4c653", "Colete sombra": "587322", "Forro": "e9dfb8", "Faixa": "d98a2c", "Faixa luz": "f2ad52",
    "Calça": "4b4660", "Calça luz": "655f7e", "Calça sombra": "35314a", "Bota": "5b3a25", "Bota luz": "80563a", "Sola": "241812", "Luva": "fbfaf4", "Luva sombra": "d6d4c8",
    "Ouro": ("e6ad38", 0.5, 0.35), "Bastão": ("59606e", 0.55, 0.35), "Couro": "6b4226", "Raio": ("8fe6ff", 0.0, 0.4, 2.2),
}
CAVEIRA = [".#####.", "#######", "#..#..#", "#######", ".##.##.", ".#####."]
c = Chefe("lime_juice", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça justa por dentro da bota de cano dobrado
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (38, 23, 14))
cx(q, "Faixa", (0, 0, 106), (40, 25, 10), 1.0)
for k in range(3):
    cx(q, "Faixa luz", (0, -12.7, 102.8 + k * 3.2), (38, 1.2, 0.9), 0, (0, (3, -2, 2)[k], 0))
cx(q, "Faixa luz", (13, -13.8, 105), (8, 4, 8.6), 0.9)
cx(q, "Faixa", (16.5, -13.6, 89), (8, 2.6, 28), 0.7, (0, -7, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (9.5, -13.4, 93), (6.6, 2.4, 20), 0.7, (0, 7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.4, 0, 96), q)
    cx(p, "Calça", (s * 11.6, 0, 68), (18.5, 20.5, 55), 1.2, topo=(1.06, 1.08))
    cx(p, "Calça luz", (s * 20.6, 0, 68), (1.4, 3, 50), 0)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 11.6 + k * 4.6, -10.6, 60), (1.3, 1.2, 26), 0, (0, k * 7, 0))
    cx(p, "Bota", (s * 11.6, 0.4, 24), (17.5, 19.5, 32), 1.1, topo=(1.1, 1.08))
    cx(p, "Bota luz", (s * 11.6, 0.4, 39.6), (21.5, 23.5, 7), 1.0, topo=(1.08, 1.08))     # cano dobrado
    cx(p, "Bota luz", (s * 11.6, 0.2, 15), (18.6, 20.8, 3), 0.4)
    cx(p, "Ouro", (s * 11.6, -10.8, 15), (5, 1.4, 4.6), 0.4)
    cx(p, "Bota", (s * 11.6, -4, 7.4), (18, 29, 9), 1.2, topo=(0.93, 0.82), desl=(0, 2.2))
    cx(p, "Bota luz", (s * 11.6, -19.4, 6.2), (14.6, 8, 6.4), 1.0, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Sola", (s * 11.6, -4.6, 1.6), (19, 35, 3.2), 0.4)

# ------------------------------------------------------------------ tronco nu e definido sob o colete verde-limão
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (33, 19, 28))
cx(t, "Pele", (0, 0, 143), (45, 22, 23), 1.4)
cx(t, "Pele", (0, 1, 159), (16, 15, 12), 1.0)
cx(t, "Pele sombra", (0, -11.3, 130), (1.3, 1.0, 36), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 6.6, -11.2, 143.5), (11.4, 2.4, 10), 0.9)
    cx(t, "Pele sombra", (s * 6.6, -11.8, 137.8), (10.4, 1.0, 1.3), 0, (0, s * -6, 0))
    for z in (129.5, 122, 114.5):
        cx(t, "Pele luz", (s * 4.8, -9.9, z), (7.2, 1.8, 5.6), 0.6)
    cx(t, "Colete", (s * 17.4, -11.4, 131), (10, 4, 50), 0.9, (0, s * 5, 0))
    cx(t, "Colete luz", (s * 12.6, -13.4, 143), (5, 2.2, 23), 0.6, (0, s * 11, 0), topo=(1.5, 1))
    cx(t, "Colete", (s * 21.6, 0, 131), (4.6, 23, 50), 0.9, topo=(1, 1.06))
    cx(t, "Colete", (s * 15, 0.6, 156), (15, 23, 5), 1.0, (0, s * 14, 0))
    cx(t, "Colete sombra", (s * 18.6, -13.6, 114.5), (7.4, 1.2, 2.2), 0)
    for z in (121, 129):
        cx(t, "Ouro", (s * 15, -13.8, z), (2.8, 1.4, 2.8), 0.4)
    cx(t, "Colete luz", (s * 10.5, 4, 161), (4, 15, 8), 0.8, (0, s * 16, 0))
cx(t, "Colete", (0, 11.2, 131), (44, 4, 50), 0.9)
cx(t, "Colete luz", (0, 11.2, 161), (23, 4, 8), 0.8)
cx(t, "Colete sombra", (0, 13.4, 127), (1.4, 1.0, 42), 0)
c.desenho(t, "Forro", CAVEIRA, (0, 13.6, 139), 2.5, 1.0)
for d in (-1, 1):
    bastao(t, "Forro", (-10, 13.8, 131 - d * 5.5), (10, 13.8, 131 + d * 5.5), 2.2, 0)
bastao(t, "Couro", (-20, -14.6, 152), (18, -13.8, 112), 3.8, 0.5)                    # correia do bastão
bastao(t, "Couro", (-20, 15.4, 152), (18, 15.0, 112), 3.8, 0.5)

# ------------------------------------------------------------------ braços nus, luvas brancas de punho largo
for s in (-1, 1):
    b = c.grupo("Braço", (s * 30.5, 0, 149), t)
    cx(b, "Pele", (s * 34.6, 0, 145), (15.6, 18.6, 15), 1.7)
    cx(b, "Pele", (s * 34.8, 0, 128), (13.6, 15.6, 24), 1.1)
    cx(b, "Pele luz", (s * 35, -7.8, 130), (9, 2.6, 12), 0.9)
    cx(b, "Pele", (s * 35, 0, 109), (12.6, 14.6, 20), 1.0, topo=(1.06, 1.06))
    cx(b, "Couro", (s * 35, 0, 137), (15, 17, 3.4), 0.5)
    cx(b, "Luva", (s * 35.2, 0, 99.6), (16.4, 18.4, 9), 1.0, topo=(1.12, 1.12))
    cx(b, "Luva sombra", (s * 35.2, 0, 95.4), (15, 17, 2), 0)
    m = c.mao(b, s, "Luva", (35.2, 93))
    for k in range(3):
        cx(m, "Luva sombra", (s * 41.9, -4.6 + k * 4.4, 84.5), (0.8, 1.2, 9), 0)

# ------------------------------------------------------------------ cabeça: sorriso aberto, cabelo loiro curto, chapéu sextavado com a caveira
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=3, sobe=0.4)
cx(h, "Boca", (0, -14.9, 170.2), (16, 1.2, 5.2), 0)
for s in (-1, 1):
    cx(h, "Boca", (s * 8.8, -14.8, 172.4), (2.4, 1.2, 3), 0, (0, s * 24, 0))
    cx(h, "Pele sombra", (s * 11.6, -14.7, 172.4), (1.0, 0.8, 6), 0, (0, s * -16, 0))
cx(h, "Dente", (0, -15.5, 171.3), (14.6, 0.9, 2.6), 0)
for k in range(4):
    cx(h, "Boca", ((k - 1.5) * 3.4, -16.0, 171.3), (0.5, 0.3, 2.6), 0)
cx(h, "Cabelo", (0, 14.6, 181), (30.5, 4.8, 24), 1.2)
u = c.rng.uniform
CORES = ["Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra"]
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.6, 6.5, 184), (3, 15, 18), 0.9)
    for k in range(4):                                                         # pontas para fora
        cx(h, CORES[k], (s * 17.0, -8.6 + k * 6.6, 179.5 - k * 2.4), (4.6, 6.4, 13), 0.8, (180, s * (10 + u(-4, 4)), 0), topo=(0.4, 0.6))
    cx(h, "Cabelo luz", (s * 9.5, -16.0, 190.6), (7.4, 3.6, 8), 0.8, (180, s * 20, 0), topo=(0.4, 0.6))
    cx(h, "Cabelo", (s * 3.4, -16.0, 191.6), (6.4, 3.4, 6), 0.8, (180, s * 14, 0), topo=(0.4, 0.6))
for i in range(5):
    cx(h, CORES[i % 4], ((i - 2) * 6.2, 17.6, 171 - (i % 2) * 2.4), (6.2, 4, 13), 0.8, (168, (i - 2) * 6, 0), topo=(0.4, 0.6))
A = -3
for g, cor, alt, z, r in (("a", "Chapéu", 15, 202.5, 1.0), ("b", "Chapéu sombra", 3, 195.6, 1.05), ("c", "Chapéu luz", 2.6, 210.6, 0.96)):     # sextavado: três caixas giradas
    for giro in (30, 90, 150):
        cx(h, cor, (0, 0.6, z), (40 * r, 23.1 * r, alt), 0.6 if g == "a" else 0.3, (0, 0, giro))
cx(h, "Chapéu sombra", (0, 0.6, 212.0), (19, 19, 1.2), 0.3)                        # o furo da porca
cx(h, "Chapéu luz", (0, 0.6, 212.2), (12, 12, 1.4), 0.3, (0, 0, 45))
c.desenho(h, "Caveira", CAVEIRA, (0, -19.8, 203.4), 1.55, 1.2, False)
for d in (-1, 1):
    bastao(h, "Caveira", (-8, -19.9, 203 - d * 4), (-5.8, -19.9, 203 - d * 2.8), 1.8, 0)
    bastao(h, "Caveira", (8, -19.9, 203 - d * 4), (5.8, -19.9, 203 - d * 2.8), 1.8, 0)

# ------------------------------------------------------------------ bastão elétrico às costas (empunhadura na origem)
f = c.guardada((-7, 18.6, 126), (-90, 44, 0), 0)
bastao(f, "Bastão", (0, 44, 0), (0, -62, 0), 3.8, 0.6)
bastao(f, "Couro", (0, 9, 0), (0, -9, 0), 4.6, 0.5)
for y, d in ((44, 1), (-62, -1)):
    cx(f, "Ouro", (0, y, 0), (6.4, 5, 6.4), 0.9)
    cx(f, "Raio", (0, y + d * 6, 0), (4.4, 8, 4.4), 1.0)
    cx(f, "Ouro", (0, y + d * 11, 0), (5.6, 2.6, 5.6), 0.6)
    for a in (-1, 1):
        bastao(f, "Raio", (a * 3.6, y + d * 3, 0), (a * 4.4, y + d * 9.5, a * 1.6), 1.0, 0)
for y in (24, -30):
    cx(f, "Ouro", (0, y, 0), (4.8, 2, 4.8), 0.4)

c.gerar()
