# -*- coding: utf-8 -*-
"""
KILLER, o Soldado Massacrador, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_killer_ref.glb

    blender -b -P tools/blender/killer_visual.py

Conferido em https://daddyjim.com/one-piece/character/Killer (texto): alto e forte, cabelo loiro revolto para todos os lados, quase até a coxa; cabeça inteira num
elmo listrado com fileiras de furos e o que parecem fones; camisa preta de bolinhas aberta no peito, perneiras (chaps) sobre calça azul-acinzentada, faixa
vermelha; duas foices compridas presas a guarda-mãos.
Interpretação nossa: elmo azul e branco, cabelo até o meio das costas (mais comprido a perna de trás o atravessaria), perneiras marrons. As foices são
fixas, uma em cada mão: não saem para as costas.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "e6b088", "Pele sombra": "b67f5a", "Pele luz": "f2c5a0", "Cabelo": "f0c542", "Cabelo luz": "ffe07a", "Cabelo sombra": "c4952a",
    "Elmo": "3f6db0", "Elmo sombra": "294c82", "Elmo branco": "eef2f8", "Furo": "14161e", "Fone": ("3a3e4a", 0.4, 0.45), "Fone luz": ("8f97a8", 0.55, 0.35),
    "Camisa": "23222b", "Camisa luz": "3b3945", "Bola": "f3efe4", "Faixa": "c22f34", "Faixa luz": "e2544e", "Calça": "6d7f98", "Calça sombra": "52627a",
    "Couro": "6a4128", "Couro luz": "8d5c38", "Bota": "2b2524", "Sola": "120e0d", "Ouro": ("e9b43a", 0.5, 0.33),
    "Aço": ("c6cfdc", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Aço escuro": ("6a7383", 0.55, 0.4),
}
c = Chefe("killer", PALETA)
cx, bastao = c.caixa, c.bastao


def bolinhas(g, pts, eixo="y"):
    for x, y, z in pts:
        cx(g, "Bola", (x, y, z), (3.6, 1, 3.6) if eixo == "y" else (1, 3.6, 3.6), 0)


q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (41, 25, 14), 1.0)
cx(q, "Faixa", (0, 0, 106), (43, 27, 9), 1.0)
for k in range(2):
    cx(q, "Faixa luz", (0, -13.9, 103.6 + k * 4), (41, 1, 1.2), 0, (0, 2 - k * 4, 0))
cx(q, "Faixa luz", (15, -14.6, 105), (8, 4, 9), 0.9)
cx(q, "Faixa", (18.4, -14.4, 88), (8, 2.6, 28), 0.7, (0, -6, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (11.6, -14.2, 91), (7, 2.4, 22), 0.7, (0, 7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 20, 14)
    cx(p, "Couro", (s * 15.4, 0, 74), (16.4, 25, 38), 1.0)                                  # perneira por fora da calça
    cx(p, "Couro", (s * 14.4, 0, 33), (20, 25.4, 38), 1.0, topo=(0.94, 0.94))
    for k in range(6):                                                              # franja do lado
        z = 86 - k * 13
        if abs(z - 52) > 5:
            cx(p, "Couro luz", (s * 25, 0, z), (2, 4, 9), 0, (0, s * -14, 0))
    for z in (64, 82):
        cx(p, "Ouro", (s * 18, -13.2, z), (3, 1.2, 3), 0)
    cx(p, "Bota", (s * 12.4, 0, 9), (18.5, 21, 14), 1.0)
    cx(p, "Bota", (s * 12.4, -9, 6), (18, 27, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 12.4, -5, 1.4), (19.5, 36, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 121), (37, 21, 32), 1.2)
cx(t, "Pele", (0, 0, 143), (50, 25, 24), 1.6)
cx(t, "Pele", (0, 1, 159), (18, 17, 12), 1.0)
cx(t, "Pele sombra", (0, -13, 142), (1.3, 1, 18), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 7, -12.9, 146), (13, 2.8, 12), 0.9)
    for z in (131, 123, 115):
        cx(t, "Pele luz", (s * 4.8, -11.0, z), (8.6, 1.6, 6.8), 0.5)
    cx(t, "Camisa", (s * 21, -10.6, 131), (13, 6.4, 50), 1.0, (0, s * -5, 0))
    cx(t, "Camisa", (s * 25.6, 0.6, 131), (4.6, 27, 50), 1.0, (0, s * -4, 0))
    cx(t, "Camisa", (s * 18, 0, 157), (23, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Camisa luz", (s * 12.6, -11.6, 154), (9, 5, 12), 0.8, (0, s * 30, 0), topo=(1.3, 1))
    bolinhas(t, [(s * 20, -14.2, 145), (s * 25, -14.2, 135), (s * 19, -14.2, 125), (s * 24, -14.2, 114)])
cx(t, "Camisa", (0, 13, 131), (53, 5, 52), 1.2)
bolinhas(t, [(-18, 15.8, 112), (-6, 15.8, 116), (8, 15.8, 111), (19, 15.8, 116)])

for s in (-1, 1):
    b = c.grupo("Braço", (s * 32, 0, 149), t)
    cx(b, "Camisa", (s * 37, 0, 140), (18.5, 21.5, 27), 1.5, topo=(1.04, 1.04))
    cx(b, "Camisa luz", (s * 37, 0, 126.4), (19.6, 22.6, 4), 0.7)
    bolinhas(b, [(s * 37, -11, 146), (s * 42, -11, 134), (s * 32.6, -11, 135)])
    bolinhas(b, [(s * 46.6, -4, 143), (s * 46.6, 5, 134)], "x")
    cx(b, "Pele", (s * 37.4, 0, 108), (14.4, 16.4, 32), 1.2, topo=(1.12, 1.12))
    cx(b, "Pele luz", (s * 37.4, -8.4, 110), (7, 1.4, 20), 0.4)
    m = c.mao(b, s, "Pele", (37.4, 94), "Pele luz")
    # guarda-mão com a foice curva para a frente e para baixo
    cx(m, "Aço escuro", (s * 37.4, -10.6, 77), (16, 4, 20), 1.0)
    cx(m, "Ouro", (s * 37.4, -12.8, 77), (8, 1.4, 8), 0.5)
    cx(m, "Aço escuro", (s * 45.4, -1, 80), (3.4, 18, 7), 0.8)
    pts = [(s * 45.6, 10, 84), (s * 45.6, -12, 86), (s * 45.6, -34, 81), (s * 45.6, -52, 69), (s * 45.6, -63, 52)]
    for k, (a, d) in enumerate(zip(pts, pts[1:])):
        comp = ((a[1] - d[1]) ** 2 + (a[2] - d[2]) ** 2) ** 0.5
        import math
        ang = math.degrees(math.atan2(a[2] - d[2], a[1] - d[1]))
        alto = (8, 11, 10, 6.4)[k]
        meio = ((a[0]), (a[1] + d[1]) / 2, (a[2] + d[2]) / 2)
        cx(m, "Aço", meio, (2, comp + 2, alto), 0.3, (ang, 0, 0))
        cx(m, "Aço luz", (meio[0], meio[1] + math.sin(math.radians(ang)) * alto * 0.5, meio[2] - math.cos(math.radians(ang)) * alto * 0.5), (0.9, comp + 1, 1.8), 0, (ang, 0, 0))
    cx(m, "Aço escuro", (s * 45.6, -1, 86), (3.4, 12, 6), 0.6)

h = c.grupo("Cabeça", (0, 0, 161), t)
cx(h, "Elmo branco", (0, 0, 181), (33, 32, 32), 2.6, topo=(0.96, 0.96))
cx(h, "Elmo branco", (0, -1, 165.4), (28, 28, 6), 1.4)
for k, z in enumerate((169.5, 177, 184.5, 192)):                                        # listras do elmo
    cx(h, "Elmo", (0, 0, z), (33.9 - k * 0.2, 32.9 - k * 0.2, 3.8), 0.5)
for j, z in enumerate((173.2, 180.7, 188.2)):                                           # fileiras de furos entre as listras
    for i in range(-3, 4):
        cx(h, "Furo", (i * 4.2, -16.2, z), (2.3, 1.2, 2.3), 0)
cx(h, "Elmo sombra", (0, -16.8, 181), (1.6, 1.4, 30), 0)
for s in (-1, 1):
    cx(h, "Fone", (s * 18, 0, 180), (5, 13, 13), 1.6)
    cx(h, "Fone luz", (s * 20.8, 0, 180), (1.6, 7, 7), 0.8)
    bastao(h, "Fone", (s * 18.4, 0, 186), (s * 13, 0, 199), 3.4, 0.4)
cx(h, "Fone", (0, 0, 199), (27, 4.6, 3.4), 0.6)
u = c.rng.uniform
# cabelo: sai por trás e pelos lados do elmo, em mechas grandes que abrem
cx(h, "Cabelo", (0, 17, 176), (33, 9, 40), 2.0)
for i in range(6):
    for j in range(4):
        x, z = (i - 2.5) * 9.6, 186 - j * 17
        cor = ("Cabelo", "Cabelo luz", "Cabelo sombra", "Cabelo")[(i + j * 3) % 4]
        cx(h, cor, (x * (1 + j * 0.10), 20 + (j % 2) * 2.4, z - 8), (12, 9.6, 25), 1.2, (186 + u(-4, 6), x * 0.75 + u(-6, 6), 0), topo=(0.5, 0.6))
for s in (-1, 1):
    for j, (y, z, a, comp) in enumerate(((8, 193, 62, 20), (12, 183, 44, 24), (10, 170, 34, 26), (13, 156, 24, 26), (15, 142, 16, 24))):
        cx(h, ("Cabelo luz", "Cabelo", "Cabelo sombra")[j % 3], (s * (22 + j * 1.4), y, z), (10, 10, comp), 1.0, (180, s * a, 0), topo=(0.4, 0.5))
for i in range(5):
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], ((i - 2) * 8, 12, 200), (9.6, 13, 13), 1.0, (-34, (i - 2) * 17, 0), topo=(0.4, 0.5))
c.gerar()
