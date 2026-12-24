# -*- coding: utf-8 -*-
"""
KUZAN, ex-almirante no bando do Barba Negra, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_kuzan_ref.glb

    blender -b -P tools/blender/kuzan_visual.py

Conferido em https://daddyjim.com/one-piece/character/Kuzan (texto): depois da Marinha, bandana azul, camiseta branca de gola V, calça escura, casaco comprido esverdeado,
botas de caubói, bigode e barba finos; cicatriz de queimadura do lado direito do corpo; parte da perna esquerda perdida, trocada por uma prótese do gelo dele.
Interpretação nossa: casaco até o meio da coxa e aberto (comprido, a perna o atravessaria), óculos redondos na bandana, desenho da prótese do joelho para baixo e a
cicatriz só no pescoço e no rosto, que é o que a roupa mostra.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "c98f64", "Pele sombra": "966240", "Pele luz": "dba67a", "Queimado": "a04e3c", "Olho": "fffaf0", "Íris": "2c211c", "Pupila": "110c0a", "Boca": "6e3a30",
    "Cabelo": "1b1a22", "Cabelo luz": "35333f", "Bandana": "2f62ac", "Bandana luz": "5588d2", "Bandana sombra": "20457c", "Branco": "f4f2ec", "Branco sombra": "cfcac0",
    "Casaco": "5b6f52", "Casaco luz": "768c6a", "Casaco sombra": "3f4f39", "Calça": "2c2b36", "Calça sombra": "1c1b24", "Bota": "6e4527", "Bota luz": "946238", "Sola": "24160c",
    "Ouro": ("e6ad38", 0.5, 0.35), "Lente": ("20242e", 0.2, 0.2), "Lente luz": "8fa3c4", "Gelo": ("a9e2f7", 0.1, 0.18), "Gelo luz": ("e4f8ff", 0.05, 0.12), "Gelo sombra": ("6fb9dc", 0.1, 0.25),
}
c = Chefe("kuzan", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 99))
cx(q, "Calça", (0, 0, 99), (36, 22, 13), 1.0)
cx(q, "Bota", (0, 0, 106), (37.4, 23.4, 4.6), 0.6)
cx(q, "Ouro", (0, -12.6, 106), (8, 1.8, 6), 0.7)
p = perna(c, q, -1, "Calça", "Calça sombra", None, None, 17.5, 38, 11)                       # perna direita: bota de caubói
cx(p, "Bota", (-11, 0, 26), (17.5, 20, 30), 1.0, topo=(1.14, 1.12))
cx(p, "Bota luz", (-11, 0, 40.4), (21, 23.4, 4), 0.8)
cx(p, "Bota luz", (-11, -11, 30), (5, 1.2, 12), 0, (0, 45, 0))
cx(p, "Bota", (-11, -7, 6.6), (16.4, 29, 8.6), 1.4, topo=(0.84, 0.7), desl=(0, 3))
cx(p, "Bota", (-11, -23, 5.4), (9, 8, 5), 0.6, topo=(0.7, 0.6))
cx(p, "Sola", (-11, -8, 1.4), (17, 32, 2.8), 0)
cx(p, "Sola", (-11, 7, 3), (14, 8, 6), 0.3)
p = c.grupo("Coxa", (10.6, 0, 96), q)                                                       # esquerda: calça rasgada, prótese de gelo
cx(p, "Calça", (11, 0, 74), (18.5, 23, 44), 1.2, topo=(1.0, 1.04))
for k in range(4):
    cx(p, "Calça", (3.8 + k * 4.8, -8 + (k % 2) * 16, 49.6), (5.4, 6, 8), 0, (180, 0, 0), topo=(0.3, 0.7))
cx(p, "Gelo", (11, 0, 41), (15, 17, 20), 1.0, topo=(1.06, 1.06))
cx(p, "Gelo sombra", (11, 0, 25), (11, 12.6, 15), 0.8)
cx(p, "Gelo", (11, 0, 14), (13, 15, 10), 0.8)
for x, y, z, a in ((3.6, -6, 40, 15), (18, -4, 36, 17), (12, -9, 44, 13), (15, 8, 40, 15), (5, 7, 34, 14)):
    cx(p, "Gelo luz", (x, y, z), (5, 5, a), 0.4, (y * 1.4, (x - 11) * 1.6, 20), topo=(0.3, 0.3))
cx(p, "Gelo", (11, -6, 5.4), (15, 30, 10.6), 1.2, topo=(0.8, 0.6), desl=(0, 4))
cx(p, "Gelo luz", (11, -16, 9), (8, 9, 2), 0.4, (14, 0, 0))

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Branco", (0, 0, 121), (34, 20, 32), 1.4)
cx(t, "Branco", (0, 0, 143), (43, 23, 24), 1.8)
cx(t, "Pele", (0, 1, 160), (15, 15, 12), 1.0)
cx(t, "Pele", (0, -11.4, 150), (4, 2.6, 13), 0.3, topo=(3.4, 1))                              # gola V
cx(t, "Queimado", (-6, -9.6, 158), (6, 3, 9), 0.5)
for s in (-1, 1):
    cx(t, "Branco sombra", (s * 4.8, -12.8, 149.6), (1.6, 1.2, 14), 0, (0, s * 20, 0))
    cx(t, "Branco sombra", (s * 6, -10.8, 122), (1.2, 1.2, 18), 0, (0, s * 12, 0))
    cx(t, "Casaco", (s * 19, -11, 116), (11, 6, 82), 1.0, (0, s * -4, 0))                       # casaco aberto
    cx(t, "Casaco luz", (s * 13.2, -14, 118), (2.6, 1.6, 78), 0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 23, 1, 116), (4.6, 27, 82), 1.0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 17, 0, 157), (22, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Casaco luz", (s * 12.4, -11, 152), (9, 5, 15), 0.8, (0, s * 24, 0), topo=(1.3, 1))     # lapela
    cx(t, "Casaco", (s * 13, 4, 163), (4.4, 19, 9), 0.9, (0, s * 14, 0))
    cx(t, "Casaco sombra", (s * 20, -14.6, 98), (9, 1.4, 8), 0.4)
    cx(t, "Ouro", (s * 14.6, -15, 122), (2.4, 1.2, 2.4), 0)
cx(t, "Casaco", (0, 15, 115), (48, 5, 84), 1.0, topo=(0.94, 1), desl=(0, -3))
cx(t, "Casaco sombra", (0, 18, 88), (1.6, 1.6, 28), 0, desl=(0, -1.6))
cx(t, "Casaco sombra", (0, 16.2, 110), (30, 2, 5), 0.4)
cx(t, "Casaco", (0, 13, 163), (28, 4.4, 9), 0.9)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 150), t)
    cx(b, "Casaco", (s * 34, 0, 140), (16.5, 19.5, 28), 1.4, topo=(1.05, 1.05))
    cx(b, "Casaco", (s * 34.2, 0, 113), (15, 17.6, 25), 1.2)
    cx(b, "Casaco luz", (s * 34.2, 0, 101.6), (17, 19.6, 6), 0.8)
    for z in (134, 142):
        cx(b, "Casaco sombra", (s * 42.4, 0, z), (1, 12, 1.2), 0, (12, 0, 0))
    m = c.mao(b, s, "Pele", (34.2, 96), "Pele luz")
    if s < 0:
        cx(m, "Queimado", (-40.8, 1, 88), (1, 11, 8), 0.3)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=2, sobe=-0.4)
cx(h, "Queimado", (-13.6, -12.6, 172), (4, 4.4, 14), 0.4)                                    # queimadura no lado direito
cx(h, "Queimado", (-15.4, -5, 176), (1.4, 8, 12), 0)
for s in (-1, 1):
    cx(h, "Pele sombra", (s * 7.3, -15.4, 184.8), (9.4, 1.4, 2), 0)
    cx(h, "Cabelo", (s * 4.6, -15.6, 172.8), (8, 1.6, 1.5), 0, (0, s * 12, 0))                  # bigode fino
    for k in range(4):
        y = -7 + k * 7.4
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * 18, y, 178), (6.4, 8, 17), 1.4, (0, s * -8, 0))
        cx(h, ("Cabelo luz", "Cabelo")[k % 2], (s * 20.6, y, 167.6), (8, 8, 8), 1.6, (0, s * -30, 0))
cx(h, "Boca", (0, -14.9, 170.2), (9, 1.1, 1.4), 0)
cx(h, "Cabelo", (0, -14.8, 165), (7, 2.6, 6), 0.5, (180, 0, 0), topo=(0.4, 0.8))
for i in range(5):
    for j in range(3):
        cx(h, ("Cabelo", "Cabelo luz")[(i + j) % 2], ((i - 2) * 7.4, 16.2 + j * 1.6, 184 - j * 9.6), (8.6, 7.4, 11), 1.6, (j * -9, 0, 0))
cx(h, "Bandana", (0, 0.4, 196), (35, 33, 11), 2.2)
cx(h, "Bandana", (0, 0.8, 202.6), (30, 28, 5), 1.8)
cx(h, "Bandana luz", (0, -0.2, 191.6), (36, 34.4, 3), 0.6)
for x, z, a in ((-9, 199, 20), (4, 197, -16), (12, 199.6, 30)):
    cx(h, "Bandana sombra", (x, -16.6, z), (7, 1.2, 1.2), 0, (0, a, 0))
cx(h, "Bandana", (0, 18, 193), (8, 5, 7), 1.0)
for s in (-1, 1):
    cx(h, "Bandana luz" if s > 0 else "Bandana", (s * 4.6, 20, 184), (6, 2.4, 15), 0.5, (0, s * -16, 0), topo=(0.8, 1))
    for w, a in ((10.4, 5.6), (7.6, 8.4)):                                                  # óculos redondos na testa
        cx(h, "Ouro", (s * 7, -17.6, 196), (w, 2, a), 0.4)
    cx(h, "Lente", (s * 7, -18.8, 196), (6.6, 0.8, 5), 0)
    cx(h, "Lente luz", (s * 7 - 1.4, -19.4, 197), (2.4, 0.4, 1), 0, (0, 28, 0))
c.gerar()
