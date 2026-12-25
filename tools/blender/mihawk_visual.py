# -*- coding: utf-8 -*-
"""
DRACULE MIHAWK, Olhos de Falcão, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mihawk_ref.glb (serve às duas versões do jogo)

    blender -b -P tools/blender/mihawk_visual.py

Conferido em https://daddyjim.com/one-piece/character/Dracule-Mihawk (texto): cabelo preto curto para trás, barba, bigode e costeletas aparados, olhos
amarelos com anéis, chapéu preto de aba larga com pluma, casaco comprido aberto de forro vermelho sobre o peito nu, cruz de ouro no pescoço, Yoru preta nas
costas. Calça, botas, faixa e os enfeites do casaco: interpretação nossa.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import cabelo_curto, perna  # noqa: E402

PALETA = {
    "Pele": "dfae86", "Pele sombra": "b07e5a", "Pele luz": "edc09a", "Olho": "fff6d8", "Íris": "f0b81e", "Pupila": "120d0a", "Cabelo": "1a1820", "Cabelo luz": "34303c", "Boca": "7a4036",
    "Casaco": "211e28", "Casaco luz": "3a3544", "Forro": "9e1f2c", "Forro luz": "c4343c", "Ouro": ("e9b43a", 0.5, 0.33), "Calça": "ece4d2", "Calça sombra": "c5baa2",
    "Bota": "2a242c", "Bota luz": "473e4a", "Sola": "120f14", "Faixa": "7d1a28", "Pluma": "f7f3ea", "Pluma sombra": "d2cbbd",
    "Yoru": ("1b1a24", 0.55, 0.28), "Yoru fio": ("5b5a72", 0.6, 0.22), "Joia": "2fa39a", "Cabo": "3d2430",
}
c = Chefe("mihawk", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (40, 24, 14), 1.0)
cx(q, "Faixa", (0, 0, 105), (41.5, 25.5, 6), 0.6)
cx(q, "Ouro", (0, -13.4, 105), (9, 1.8, 6.6), 0.6)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 20, 40)
    cx(p, "Bota", (s * 12.4, 0, 27), (20.5, 22.5, 36), 1.2, topo=(1.1, 1.08))
    cx(p, "Bota luz", (s * 12.4, 0, 45), (24, 25.6, 6), 0.8)
    cx(p, "Ouro", (s * 12.4, -12.9, 45), (4, 1.4, 4), 0)
    cx(p, "Bota", (s * 12.4, -8, 6.4), (18, 28, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 12.4, -5, 1.4), (19, 35, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (36, 20, 30), 1.0)
cx(t, "Pele", (0, 0, 144), (48, 24, 23), 1.5)
cx(t, "Pele", (0, 1, 159), (18, 17, 12), 1.0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 6.6, -12.4, 146), (12.4, 2.6, 12), 0.9)
    cx(t, "Pele sombra", (s * 6.6, -12.8, 139.4), (11, 1.2, 1.2), 0)
    for z in (131, 123, 115):
        cx(t, "Pele luz", (s * 4.6, -10.6, z), (8, 1.4, 6.4), 0)
    cx(t, "Casaco", (s * 22, -9.6, 118), (13, 7, 78), 1.0, (0, s * -3, 0))             # frente do casaco, aberta
    cx(t, "Forro luz", (s * 14.8, -12.2, 118), (3.4, 2.6, 78), 0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 25.4, 1, 116), (5, 27, 82), 1.0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 18, 0, 157), (22, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Forro", (s * 12.6, -9.4, 156), (8, 9, 10), 0.8, (0, s * 28, 0), topo=(1.4, 1))
    cx(t, "Casaco", (s * 14.6, 4, 164), (4.4, 19, 13), 0.9, (0, s * 14, 0))            # gola alta
    cx(t, "Forro", (s * 12.2, 3.4, 164), (1.2, 17, 11), 0, (0, s * 14, 0))
    for z in (96, 108):
        cx(t, "Ouro", (s * 24, -13.6, z), (3, 1.4, 3), 0)
    bastao(t, "Ouro", (s * 9, -11.6, 158), (0, -14.4, 142), 1.4, 0)
cx(t, "Casaco", (0, 14, 106), (56, 5, 104), 1.0, topo=(0.86, 1), desl=(0, -3))
cx(t, "Forro", (0, 11, 104), (52, 1.2, 99), 0, topo=(0.86, 1), desl=(0, -3))
cx(t, "Casaco", (0, 12, 164), (30, 4.4, 13), 0.9, topo=(1.1, 1))
for s in (-1, 1):
    cx(t, "Casaco luz", (s * 13, 16.8, 82), (2, 1.4, 52), 0, desl=(0, -1.5))
cx(t, "Ouro", (0, -15.2, 134), (3, 1.8, 15), 0.3)                                     # a cruz (punhal) no peito
cx(t, "Ouro", (0, -15.3, 138), (9.6, 1.8, 3), 0.3)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 33, 0, 149), t)
    cx(b, "Casaco", (s * 37, 0, 142), (18.5, 21.5, 24), 1.6, topo=(1.06, 1.06))
    cx(b, "Forro", (s * 37.2, 0, 122), (15.6, 18, 20), 1.0)
    for k in range(3):
        cx(b, "Forro luz", (s * 37.2, 0, 117 + k * 6), (16.4, 18.8, 1.6), 0, (0, s * 8, 0))
    cx(b, "Casaco", (s * 37.4, 0, 105), (18, 21, 15), 1.2, topo=(0.92, 0.92))
    cx(b, "Ouro", (s * 37.4, 0, 98.6), (19, 22, 2.4), 0)
    c.mao(b, s, "Pele", (37.4, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-13)
for s in (-1, 1):                                                                  # olho de falcão: íris inteira, anel e pupila pequena
    cx(h, "Íris", (s * 6.9, -15.4, 183), (5.4, 1, 4.8), 0)
    cx(h, "Pupila", (s * 6.9, -15.8, 183), (3.4, 0.8, 3.4), 0)
    cx(h, "Íris", (s * 6.9, -16.1, 183), (2.2, 0.7, 2.2), 0)
    cx(h, "Pupila", (s * 6.9, -16.4, 183), (1.0, 0.6, 1.2), 0)
    cx(h, "Cabelo", (s * 14.4, -9, 175), (2.6, 7, 13), 0, (0, 0, 0), topo=(1, 0.7))    # costeleta
    cx(h, "Cabelo", (s * 5.4, -15.6, 172.6), (8.6, 1.6, 1.9), 0, (0, s * -16, 0))       # bigode fino, pontas para cima
    cx(h, "Cabelo", (s * 10.4, -15.4, 174.6), (3.2, 1.4, 1.6), 0, (0, s * -38, 0))
cx(h, "Boca", (0, -14.9, 169.2), (8.5, 1, 1.3), 0)
cx(h, "Cabelo", (0, -14.6, 164.6), (6, 3, 7), 0.5, topo=(1.3, 1))                     # cavanhaque
cabelo_curto(c, h, "Cabelo", "Cabelo luz", alto=2)
# chapéu largo com pluma
for tam in ((66, 38), (60, 50), (50, 60), (38, 66)):
    cx(h, "Casaco", (0, 1, 199.6), (tam[0], tam[1], 2.8), 0.6)
for s in (-1, 1):
    cx(h, "Casaco", (s * 31, 1, 202), (3.4, 36, 5), 0.8, (0, s * 14, 0))
cx(h, "Forro", (0, 1, 203), (36.5, 35, 4.6), 0.8)
cx(h, "Casaco", (0, 1, 208.6), (35, 33.5, 8), 1.4, topo=(0.94, 0.94))
cx(h, "Casaco luz", (0, 1, 213), (29, 28, 2.4), 0.8)
cx(h, "Ouro", (16, -15, 203.4), (5, 4, 5), 0.6)
for k, (x, y, z, g) in enumerate(((19, -15, 208, 10), (22, -8, 214, -20), (24, 3, 217, -62), (26, 15, 215, -88), (27, 26, 209.6, -112), (27, 34, 201.6, -140))):
    cx(h, "Pluma" if k % 2 == 0 else "Pluma sombra", (x, y, z), (10 - k * 0.5, 7.4, 14), 1.0, (g, 0, 0), topo=(0.85, 0.85))

# Yoru: a lâmina negra em cruz, deitada nas costas; cabo atrás do ombro direito
g = c.guardada((-29, 22.4, 176), (90, -33, 0), 90)
bastao(g, "Cabo", (0, 15, 0), (0, -8, 0), 4.6, 0.6)
for k in range(4):
    cx(g, "Ouro", (0, 11 - k * 5, 0), (5.1, 1.1, 5.1), 0)
cx(g, "Ouro", (0, 17, 0), (6, 4, 6), 0.9)
cx(g, "Joia", (0, 20, 0), (3.4, 3, 3.4), 0.5)
cx(g, "Ouro", (0, -11, 0), (5.4, 5, 44), 1.0)                                       # guarda comprida: a espada lê como cruz
for s in (-1, 1):
    cx(g, "Ouro", (0, -11, s * 23), (6.4, 7, 5), 0.8)
    cx(g, "Joia", (0, -11, s * 14), (6.0, 2.6, 4), 0)
cx(g, "Joia", (0, -11, 0), (6.6, 4, 6), 0.6)
cx(g, "Yoru", (0, -66, 0), (2.4, 106, 10.5), 0.6, topo=(1, 1))
cx(g, "Yoru", (0, -122, -0.6), (2.2, 10, 13), 0.4)
cx(g, "Yoru", (0, -131, -2.4), (2.0, 12, 8), 0.4, (0, 0, 0))
cx(g, "Yoru fio", (0, -68, -5.6), (1.0, 110, 1.6), 0)
cx(g, "Yoru fio", (0, -64, 1.6), (2.8, 96, 0.9), 0)
c.gerar()
