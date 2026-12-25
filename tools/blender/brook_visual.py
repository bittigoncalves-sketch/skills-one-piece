# -*- coding: utf-8 -*-
"""
BROOK, o esqueleto músico, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_brook_ref.glb, já com os 2,66 m da ficha.

    blender -b -P tools/blender/brook_visual.py

Conferido em https://daddyjim.com/one-piece/character/Brook (texto): só ossos e o afro preto, rachadura em ômega na testa, terno preto, gravata de renda,
cartola, bengala que esconde a espada, 2,66 m antes dos dois anos. Cor da gravata, forro e calça listrada: interpretação nossa.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Osso": "f3eedd", "Osso sombra": "cbc2a8", "Osso luz": "fffcf0", "Oco": "14121a", "Rachadura": "7c7360", "Afro": "1a181f", "Afro luz": "302d38", "Terno": "23212b", "Terno luz": "3b3846",
    "Forro": "7c3f9a", "Listra": "5a5668", "Camisa": "f6f3ea", "Gravata": "3f8fd0", "Gravata luz": "78bdea", "Ouro": ("e9b43a", 0.5, 0.33), "Cartola": "1d1b24", "Fita": "8a4aa8",
    "Sapato": "2b2228", "Sola": "0f0c10", "Bengala": "5a3a7c", "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2),
}
OMEGA = [".###.", "#...#", "#...#", ".#.#.", "##.##"]
c = Chefe("brook", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 104))
cx(q, "Terno", (0, 0, 104), (28, 17, 11), 0.9)
cx(q, "Ouro", (0, -9, 108), (5, 1.4, 3.6), 0)
for s in (-1, 1):                                                                  # pernas finas e compridas
    p = c.grupo("Coxa", (s * 7.6, 0, 103), q)
    cx(p, "Terno", (s * 8, 0, 80), (12.4, 14, 48), 0.9, topo=(1.06, 1.1))
    cx(p, "Terno", (s * 8, 0, 36), (11.4, 13, 46), 0.9, topo=(1.06, 1.06))
    for k in (-1, 1):
        cx(p, "Listra", (s * 8 + k * 3, -7.2, 58), (0.9, 1, 88), 0)
        cx(p, "Listra", (s * 8 + k * 3, 7.2, 58), (0.9, 1, 88), 0)
    cx(p, "Osso", (s * 8, 0, 12), (6, 7, 6), 0)
    cx(p, "Sapato", (s * 8, -6, 6), (12, 27, 8), 1.2, topo=(0.86, 0.7), desl=(0, 3))
    cx(p, "Sapato", (s * 8, -20.5, 5), (7, 7, 5), 0.6, topo=(0.7, 0.6), desl=(0, 1))
    cx(p, "Sola", (s * 8, -6, 1.2), (12.8, 31, 2.4), 0)

t = c.grupo("Tronco", (0, 0, 110))
cx(t, "Terno", (0, 0, 125), (30, 18, 32), 1.2)
cx(t, "Terno", (0, 0, 147), (40, 21, 20), 1.6)
cx(t, "Osso", (0, 1, 160), (7, 7, 13), 0.6)
for k in range(3):
    cx(t, "Osso sombra", (0, 1, 156 + k * 4), (8.4, 8.4, 1.4), 0)
cx(t, "Camisa", (0, -9.6, 146), (9, 3, 22), 0, topo=(2.0, 1))
for k, (z, larg) in enumerate(((155, 13), (150, 16), (144.6, 13), (139.6, 9))):           # gravata de renda, em babados
    cx(t, "Gravata" if k % 2 else "Gravata luz", (0, -12.4 - (k == 1) * 0.8, z), (larg, 3.4, 6), 0.8, topo=(0.7, 1))
cx(t, "Ouro", (0, -14.8, 155.6), (3.4, 1.6, 3.4), 0.4)
for s in (-1, 1):
    cx(t, "Terno luz", (s * 10, -11.2, 147), (7.4, 2.4, 25), 0.6, (0, s * 17, 0))
    cx(t, "Terno", (s * 13, 0, 157), (17, 20, 5), 1.0, (0, s * 14, 0))
    cx(t, "Terno", (s * 10.6, 5.6, 92), (13, 8, 46), 0.9, (0, s * -3, 0), topo=(1.0, 1.1))    # cauda da casaca
    cx(t, "Forro", (s * 10.6, 1.2, 90), (11, 1, 40), 0, (0, s * -3, 0))
    for k in range(3):
        cx(t, "Ouro", (s * 5, -9.6, 131 - k * 7), (2.4, 1.4, 2.4), 0)
cx(t, "Terno luz", (0, -9.2, 122), (1.2, 1, 26), 0)
cx(t, "Terno luz", (0, 9.4, 134), (1.2, 1, 46), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 24, 0, 153), t)
    cx(b, "Terno", (s * 26.4, 0, 144), (12, 14.4, 24), 1.3, topo=(1.08, 1.08))
    cx(b, "Terno", (s * 26.8, 0, 119), (10.6, 12.6, 30), 0.9)
    cx(b, "Terno luz", (s * 26.8, 0, 105), (12.6, 14.6, 4), 0.5)
    cx(b, "Camisa", (s * 26.8, 0, 101.4), (12, 14, 4), 0.6)                              # punho de babado
    cx(b, "Osso", (s * 26.8, 0, 96), (5, 6, 8), 0)
    m = c.grupo("Mão", (s * 26.8, 0, 94), b)
    cx(m, "Osso", (s * 26.8, -0.5, 87.4), (8, 12, 10), 0.8)
    for k in range(4):
        cx(m, "Osso" if k % 2 else "Osso sombra", (s * 26.8, -5.4 + k * 3.3, 79), (7, 2.3, 8), 0)
    cx(m, "Osso", (s * 21.6, -4.6, 85), (2.6, 3, 8), 0, (0, s * -12, 0))

h = c.grupo("Cabeça", (0, 0, 166), t)
cx(h, "Osso", (0, 0, 183), (28, 27, 22), 2.4)
cx(h, "Osso", (0, -0.6, 170.4), (22, 24, 6), 1.0)
cx(h, "Osso", (0, -1, 164.4), (20, 21, 5.4), 1.0, topo=(1.06, 1.04))                     # mandíbula
cx(h, "Oco", (0, -12.4, 169), (19, 1.6, 8), 0)
for k in range(6):
    x = (k - 2.5) * 3.2
    cx(h, "Osso luz", (x, -13.2, 171.2), (2.7, 1.6, 4), 0)
    cx(h, "Osso luz", (x, -13.0, 166.4), (2.7, 1.6, 3.4), 0)
for s in (-1, 1):
    cx(h, "Oco", (s * 6.6, -13.4, 183), (9.4, 1.8, 9.4), 1.0)                              # órbitas
    cx(h, "Osso sombra", (s * 6.6, -13.8, 188.8), (11, 1.8, 2), 0, (0, s * 7, 0))
    cx(h, "Oco", (s * 1.5, -13.6, 176.6), (1.9, 1.4, 4), 0, (0, s * 14, 0))
    cx(h, "Osso sombra", (s * 11.8, -11.4, 176), (6, 4, 3), 0.5)
    cx(h, "Oco", (s * 14.0, -2, 178), (0.9, 7, 5), 0)
c.desenho(h, "Rachadura", OMEGA, (-5.6, -13.9, 191.8), 0.95, 0.8, nas_costas=False)
# afro: três camadas de blocos, com tufos na borda
cx(h, "Afro", (0, 3, 204), (50, 46, 22), 6.0)
cx(h, "Afro", (0, 5, 196), (56, 44, 20), 5.6)
cx(h, "Afro", (0, 3, 216), (38, 36, 9), 3.0)
cx(h, "Afro", (0, 15, 184), (44, 22, 18), 4.0)
for i in range(30):
    import math
    a, z = i * 2.399, 189 + (i * 7 % 24)
    r = 27.5 if z < 206 else 23.5
    x, y = math.cos(a) * r, math.sin(a) * (r - 4) + 4
    if y < -10 and z < 197:
        continue
    cx(h, "Afro luz" if i % 3 == 0 else "Afro", (x, y, z), (9, 9, 9), 1.4, (0, 0, math.degrees(a)))
# cartola, inclinada
A = (0, 9, 0)
cx(h, "Cartola", (3, 3, 221.5), (33, 33, 2.2), 0.5, A)
cx(h, "Fita", (3.6, 3, 224.6), (22, 22, 4.4), 0.5, A)
cx(h, "Cartola", (5, 3, 233), (21, 21, 14), 1.0, A, topo=(1.1, 1.1))

# bengala: a bainha roxa fica na cintura, a lâmina fina vai para a mão
ONDE, GIRO = Vector((20, -15, 112)), (50, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bengala", ONDE + v * 7, ONDE + v * 92, 3.8, 0.5)
bastao(t, "Ouro", ONDE + v * 88, ONDE + v * 94, 4.4, 0.4)
bastao(t, "Ouro", ONDE + v * 6.6, ONDE + v * 9.6, 4.8, 0.4)
bastao(g, "Bengala", (0, 9, 0), (0, -6, 0), 3.8, 0.5)
cx(g, "Ouro", (0, 11, 0), (5.4, 5, 5.4), 1.0)
cx(g, "Ouro", (0, -6.4, 0), (4.8, 1.8, 4.8), 0.4)
cx(g, "Aço", (0, -46, 0), (1.2, 78, 2.6), 0.3)
cx(g, "Aço luz", (0, -46, -1.2), (0.7, 77, 0.7), 0)
c.gerar(altura=2.66)
