# -*- coding: utf-8 -*-
"""
BUILDING SNAKE, do bando do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_building_snake_ref.glb

    blender -b -P tools/blender/building_snake_visual.py

Conferido em https://daddyjim.com/one-piece/character/Building_Snake (texto): alto; 12 anos antes, mais magro, cabelo castanho-claro mais curto e óculos escuros
de lente laranja, já com o dragão pequeno tatuado no antebraço direito; luta com duas lâminas. O casaco branco e a faixa azul-céu são descritos para hoje:
usá-los nessa época, com o peito nu sem o dragão grande, a calça, as botas e o desenho das lâminas, é interpretação nossa.
Uma lâmina vai para a mão direita nos clipes de arma; a outra fica embainhada na cintura.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "d6976a", "Pele sombra": "a56d47", "Pele luz": "e8ae82", "Olho": "fff9ec", "Íris": "3a2a20", "Pupila": "14100e", "Boca": "5c2424", "Dente": "fffbee",
    "Cabelo": "a8794a", "Cabelo luz": "c99a66", "Cabelo sombra": "7d5732", "Armação": "24222a", "Lente": ("f0802a", 0.25, 0.2), "Reflexo": ("ffd9a0", 0.1, 0.25),
    "Casaco": "f3f1ea", "Casaco luz": "ffffff", "Casaco sombra": "cbc9c4", "Forro": "3d6f9e", "Faixa": "6cc3ea", "Faixa luz": "a2dcf5", "Faixa sombra": "459cc6",
    "Calça": "35323e", "Calça luz": "504c5c", "Calça sombra": "242129", "Bota": "6a4328", "Bota luz": "8e5d39", "Sola": "261810", "Tatuagem": "1f4a48",
    "Ouro": ("e6ad38", 0.5, 0.35), "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "23303e", "Cabo": "459cc6",
}
DRAGAO = [".##.....", "####.#..", ".######.", "..##.#..", "...##...", "....##..", "..#..##.", ".##..##.", "..####..", ".##.....", "##...#..", ".#####.."]
c = Chefe("building_snake", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas compridas: calça escura justa, bota de fivela
q = c.grupo("Quadril", (0, 0, 98))
cx(q, "Calça", (0, 0, 98), (38, 23, 14))
cx(q, "Faixa", (0, 0, 107), (40, 25, 11), 1.0)
for k in range(3):
    cx(q, "Faixa luz" if k % 2 else "Faixa sombra", (0, -12.7, 103.6 + k * 3.4), (38, 1.2, 0.9), 0, (0, (2, -3, 2)[k], 0))
cx(q, "Faixa luz", (-12, -14.0, 106), (8.4, 4.4, 9.4), 0.9)
cx(q, "Faixa", (-15.5, -13.8, 86), (8.6, 2.6, 34), 0.7, (0, 6, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (-8, -13.6, 89), (7, 2.4, 27), 0.7, (0, -7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.6, 0, 97), q)
    cx(p, "Calça", (s * 11.8, 0, 68), (18.6, 20.6, 57), 1.2, topo=(1.06, 1.08))
    cx(p, "Calça luz", (s * 21.0, 0, 70), (1.2, 2.6, 52), 0)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 11.8 + k * 4.6, -10.7, 62), (1.3, 1.2, 28), 0, (0, k * 6, 0))
    cx(p, "Bota", (s * 11.8, 0.4, 24), (17, 19, 30), 1.1, topo=(1.14, 1.12))
    cx(p, "Bota luz", (s * 11.8, 0.4, 38.4), (21.4, 23.4, 4.4), 0.7)
    for z in (15, 28):
        cx(p, "Bota luz", (s * 11.8, 0.2, z), (18.8 + (z - 15) * 0.07, 20.8 + (z - 15) * 0.07, 2.8), 0.4)
        cx(p, "Ouro", (s * 14.0, -11.0 - (z - 15) * 0.03, z), (4.6, 1.4, 4.4), 0.4)
    cx(p, "Bota", (s * 11.8, -4, 7.4), (17.6, 29, 9), 1.2, topo=(0.92, 0.82), desl=(0, 2.2))
    cx(p, "Bota luz", (s * 11.8, -19.4, 6.2), (14.4, 8, 6.4), 1.0, topo=(0.78, 0.7), desl=(0, 1))
    cx(p, "Sola", (s * 11.8, -4.6, 1.6), (18.6, 35, 3.2), 0.4)

# ------------------------------------------------------------------ tronco nu sob o casaco branco aberto; a aba de trás abre para a perna passar
t = c.grupo("Tronco", (0, 0, 105))
cx(t, "Pele", (0, 0, 121), (33, 19, 28))
cx(t, "Pele", (0, 0, 143), (45, 22, 23), 1.4)
cx(t, "Pele", (0, 1, 159), (16, 15, 12), 1.0)
cx(t, "Pele sombra", (0, -11.3, 131), (1.3, 1.0, 36), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 6.6, -11.2, 143.5), (11.4, 2.4, 10), 0.9)
    cx(t, "Pele sombra", (s * 6.6, -11.8, 137.8), (10.4, 1.0, 1.3), 0, (0, s * -6, 0))
    for z in (130, 122.5, 115.5):
        cx(t, "Pele luz", (s * 4.8, -9.9, z), (7.2, 1.8, 5.6), 0.6)
    cx(t, "Casaco", (s * 18.6, -11.8, 130), (10, 4, 52), 0.9, (0, s * 4, 0))
    cx(t, "Forro", (s * 13.4, -12.2, 130), (1.4, 3.8, 50), 0, (0, s * 4, 0))
    cx(t, "Casaco luz", (s * 15, -14.4, 147), (8, 2.4, 19), 0.7, (0, s * 16, 0), topo=(1.5, 1))
    cx(t, "Casaco", (s * 23.4, 0.4, 130), (4.6, 24, 52), 0.9)
    cx(t, "Casaco", (s * 23.8, 7, 91), (4.4, 22, 30), 0.9, (0, 0, 0), topo=(1, 0.8), desl=(0, -5))
    cx(t, "Casaco", (s * 15.6, 0.6, 156), (17, 24, 5), 1.0, (0, s * 13, 0))
    cx(t, "Casaco luz", (s * 11, 4, 162.5), (4.2, 16, 11), 0.9, (0, s * 18, 0))
    cx(t, "Casaco sombra", (s * 19.4, -14.0, 116), (7.6, 1.2, 2.4), 0)
    for z in (122, 131):
        cx(t, "Ouro", (s * 17.4, -14.2, z), (2.8, 1.4, 2.8), 0.4)
cx(t, "Casaco", (0, 12.0, 130), (49, 4, 52), 0.9)
for s in (-1, 1):                                                              # duas abas, com o corte no meio
    cx(t, "Casaco", (s * 12.6, 18, 91), (24, 4, 30), 0.9, topo=(0.98, 1), desl=(0, -6))
    cx(t, "Forro", (s * 12.6, 15.4, 91), (21.6, 1.0, 28), 0, desl=(0, -6))
    cx(t, "Casaco sombra", (s * 12, 14.4, 110), (2.8, 1.4, 2.8), 0.3)
cx(t, "Casaco luz", (0, 11.6, 162.5), (24, 4.2, 11), 0.9)
cx(t, "Casaco sombra", (0, 14.2, 132), (1.4, 1.0, 44), 0)
cx(t, "Casaco sombra", (0, 14.2, 110), (28, 1.2, 4), 0.3)
for k in range(5):                                                             # corrente
    cx(t, "Ouro", ((k - 2) * 3.4, -12.6, 150.4 + abs(k - 2) * 2.2), (2.6, 1.6, 2.6), 0.4)

# ------------------------------------------------------------------ braços: manga dobrada no cotovelo, o dragão no antebraço direito
for s in (-1, 1):
    b = c.grupo("Braço", (s * 31, 0, 149), t)
    cx(b, "Casaco", (s * 35.4, 0, 138), (16.6, 19.6, 30), 1.4, topo=(1.06, 1.06))
    cx(b, "Forro", (s * 35.6, 0, 122.4), (18, 21, 5.6), 0.8)
    cx(b, "Casaco sombra", (s * 43.9, 0, 138), (0.9, 12, 1.3), 0, (14, 0, 0))
    cx(b, "Pele", (s * 35.6, 0, 107), (13.4, 15.4, 27), 1.0, topo=(1.08, 1.08))
    cx(b, "Pele luz", (s * 35.6, -7.8, 108), (6, 1.4, 18), 0.4)
    if s == -1:
        for y, linha in enumerate(DRAGAO):
            for x, ponto in enumerate(linha):
                if ponto == "#":
                    cx(b, "Tatuagem", (-42.6, (3.5 - x) * 1.5, 116.5 - y * 1.6), (0.9, 1.52, 1.62), 0)
    else:
        for z in (97.6, 100.8):
            cx(b, "Ouro", (35.6, 0, z), (14.6, 16.6, 1.8), 0.4)
    c.mao(b, s, "Pele", (35.6, 93), "Pele luz")

# ------------------------------------------------------------------ cabeça comprida: óculos laranja, meio sorriso, cabelo até a nuca
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-6, sobe=0.8)
cx(h, "Boca", (1.0, -14.9, 170.0), (11.5, 1.2, 2.8), 0, (0, -7, 0))
cx(h, "Dente", (1.0, -15.4, 170.4), (10, 0.9, 1.5), 0, (0, -7, 0))
cx(h, "Pele sombra", (9.6, -14.7, 172), (1.1, 0.8, 6), 0, (0, -16, 0))
cx(h, "Cabelo sombra", (0, -15.0, 165.0), (3.4, 1.4, 4.4), 0.3)
cx(h, "Armação", (0, -16.6, 185.2), (31.4, 2.2, 2.2), 0.4)
for s in (-1, 1):
    cx(h, "Armação", (s * 8.0, -16.6, 182.4), (13.6, 2.2, 8.0), 0.8, topo=(1.08, 1))
    cx(h, "Lente", (s * 8.0, -17.8, 182.3), (11.4, 0.9, 6.0), 0.3, topo=(1.08, 1))
    cx(h, "Reflexo", (s * 8.0 - 2.6, -18.4, 183), (1.5, 0.5, 4.4), 0, (0, 28, 0))
    cx(h, "Armação", (s * 15.9, -6, 184.4), (1.8, 20, 2.2), 0)
u = c.rng.uniform
CORES = ["Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra"]
cx(h, "Cabelo", (0, 1.6, 197.6), (32, 29, 6), 1.6, topo=(0.9, 0.9))
cx(h, "Cabelo", (0, 14.8, 180), (31, 5, 30), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 16.0, 6.5, 183), (3.4, 15, 26), 0.9)
    for k in range(3):                                                         # pontas até a gola
        cx(h, CORES[k + 1], (s * 16.8, 1 + k * 6, 167.5 - k * 1.4), (4.6, 6.4, 13), 0.8, (178, s * (8 + u(-3, 3)), 0), topo=(0.45, 0.6))
    cx(h, "Cabelo sombra", (s * 15.6, -6.4, 187), (2.6, 5, 13), 0.5)
for i in range(5):
    cx(h, CORES[i % 4], ((i - 2) * 6.2, 17.6, 163.5 + (i % 2) * 2), (6.4, 4, 14), 0.8, (172, (i - 2) * 4, 0), topo=(0.45, 0.6))
for i in range(6):                                                             # franja penteada para a esquerda dele
    x = -12 + i * 4.9
    cx(h, CORES[i % 4], (x + 1.5, -15.4, 194.6 - (i % 2) * 0.8), (6, 4.4, 10), 0.8, (176, -34 + i * 3, 0), topo=(0.4, 0.5))
    bastao(h, CORES[(i + 1) % 4], (x, -12.5, 199.5), (x * 0.8, 13.5, 201), 4.2, 0.8)

# ------------------------------------------------------------------ duas lâminas curvas: a da esquerda sai para a mão, a da direita fica
def cabo_e_guarda(g, p, v):
    """Empunhadura de uma lâmina: `p` é a origem e `v` a direção da ponta."""
    bastao(g, "Cabo", p - v * 9, p + v * 6, 4.0, 0.6)
    for k in range(3):
        bastao(g, "Ouro", p - v * (6 - k * 4.2), p - v * (5 - k * 4.2), 4.6, 0)
    bastao(g, "Ouro", p - v * 12, p - v * 8.4, 5.4, 0.8)
    bastao(g, "Ouro", p + v * 6, p + v * 8.6, 9.0, 0.8)


ONDE, GIRO = Vector((28.5, -15, 107)), (50, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
outra, w = Vector((-ONDE.x, ONDE.y, ONDE.z)), Vector((-v.x, v.y, v.z))
for p, d in ((ONDE, v), (outra, w)):
    bastao(t, "Bainha", p + d * 9.6, p + d * 78, 5.8, 0.6)
    for a, b in ((9.4, 13), (40, 43), (74, 80)):
        bastao(t, "Ouro", p + d * a, p + d * b, 6.6, 0.5)
cabo_e_guarda(t, outra, w)
cabo_e_guarda(g, Vector((0, 0, 0)), Vector((0, -1, 0)))
cx(g, "Aço", (0, -30, 0), (1.8, 44, 4.8), 0.4)
cx(g, "Aço luz", (0, -30, -2.3), (0.8, 43, 1.0), 0)
cx(g, "Aço", (0, -60, 1.0), (1.8, 20, 5.4), 0.4, (-6, 0, 0))                          # a ponta alarga e curva
cx(g, "Aço", (0, -72.4, 2.8), (1.6, 7, 3.4), 0.3, (-16, 0, 0))

c.gerar()
