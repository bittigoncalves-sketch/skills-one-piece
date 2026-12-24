# -*- coding: utf-8 -*-
"""
FIGARLAND SHAMROCK, comandante dos Cavaleiros Sagrados, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_shamrock_ref.glb

    blender -b -P tools/blender/shamrock_visual.py

Conferido em https://daddyjim.com/one-piece/character/Figarland-Shamrock (texto): alto e magro, cabelo vermelho comprido com uma trancinha à esquerda, barba rala, igual ao gêmeo
Shanks mas com os dois braços e sem cicatriz; casaca militar preta e ouro de alamares, calça branca, luvas vermelhas, bota marrom até a coxa de borda dourada, grevas
douradas, lenço no pescoço, sabre dourado no quadril esquerdo preso a um talabarte.
Interpretação nossa: sem a capa azul (a fonte diz "muitas vezes, quando viaja"), para a casaca aparecer; cabelo até o meio das costas.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "efc09a", "Pele sombra": "be8a64", "Pele luz": "f9d3b2", "Barba": "a8604a", "Olho": "fffaf2", "Íris": "3a2420", "Pupila": "120c0c", "Boca": "7c3a34",
    "Vermelho": "c3222e", "Vermelho luz": "e2464a", "Vermelho sombra": "8c1420", "Preto": "25232c", "Preto luz": "3f3c4a", "Preto sombra": "16151b", "Ouro": ("efb93a", 0.55, 0.3), "Ouro luz": ("ffdf88", 0.5, 0.25),
    "Branco": "f6f3ec", "Branco sombra": "cfcac0", "Bota": "6a4328", "Bota luz": "8f613e", "Sola": "24150c", "Luva": "b3242c", "Luva luz": "d4484a",
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2),
}
c = Chefe("shamrock", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Branco", (0, 0, 97), (35, 22, 14), 1.0)
cx(q, "Preto", (0, 0, 105), (36.6, 23.6, 5), 0.6)
cx(q, "Ouro", (0, -12.8, 105), (8, 1.8, 6), 0.7)
for s in (-1, 1):
    p = perna(c, q, s, "Branco", "Branco sombra", None, None, 18, 50, 11)
    cx(p, "Bota", (s * 11, 0, 62), (20, 23.6, 24), 1.2)                                       # bota até a coxa
    cx(p, "Ouro", (s * 11, 0, 73.4), (21.4, 25, 3), 0.6)
    cx(p, "Bota", (s * 11, 0, 27), (17.6, 20.4, 44), 1.2, topo=(1.1, 1.1))
    cx(p, "Ouro", (s * 11, -8, 26), (15.6, 7, 25), 1.4, topo=(1.1, 1))                          # greva
    cx(p, "Ouro luz", (s * 11, -12.2, 27), (3.4, 1.4, 20), 0.4)
    cx(p, "Ouro", (s * 11, -9.6, 47), (14, 7, 10), 1.8)
    cx(p, "Bota", (s * 11, -8, 6.4), (16.6, 28, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Ouro", (s * 11, -19, 7), (12, 7, 5.6), 1.2)
    cx(p, "Sola", (s * 11, -5, 1.4), (17.6, 35, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Preto", (0, 0, 121), (35, 21.4, 32), 1.4)
cx(t, "Preto", (0, 0, 143), (45, 24.5, 24), 1.8)
cx(t, "Pele", (0, 1, 160), (15, 15, 12), 1.0)
for k in range(5):                                                                    # alamares
    z = 113 + k * 8
    y = -12.8 if z > 131 else -11.3
    cx(t, "Ouro", (0, y, z), (19 + k * 1.6, 1.6, 2.2), 0)
    for s in (-1, 1):
        cx(t, "Ouro luz", (s * (10 + k * 0.8), y - 0.4, z), (4, 2, 4.4), 0.8)
for k, (z, w) in enumerate(((158, 14), (152.6, 12))):
    cx(t, "Branco" if k % 2 == 0 else "Branco sombra", (0, -13.2 - k * 0.7, z), (w, 5, 7), 1.0, (-10, 0, 0), topo=(0.8, 0.7))
for s in (-1, 1):
    cx(t, "Preto", (s * 11.6, 6, 160), (5, 17, 8), 0.8, (0, s * 12, 0))
    cx(t, "Ouro", (s * 11.6, 6, 164.2), (5.4, 17.6, 1.6), 0, (0, s * 12, 0))
    cx(t, "Ouro", (s * 21, 0, 157), (16, 19, 4), 0.9, (0, s * 11, 0))                          # dragona
    for k in range(4):
        cx(t, "Ouro luz", (s * 30.6, -6 + k * 4, 152.6), (2.4, 3, 6), 0, (0, s * 6, 0))
    cx(t, "Preto", (s * 9.4, 13.4, 90), (17, 4, 50), 0.9, (0, s * -2, 0))                       # cauda da casaca
    cx(t, "Ouro", (s * 9.8, 15.6, 67), (17.4, 1.4, 2.6), 0)
    cx(t, "Ouro", (s * 18.2, 13.4, 90), (1.6, 4.6, 50), 0, (0, s * -2, 0))
    cx(t, "Ouro", (s * 6, 12.2, 113), (3, 1.6, 3), 0.5)
cx(t, "Preto", (0, 13, 160), (22, 4, 8), 0.8)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 150), t)
    cx(b, "Preto", (s * 33.6, 0, 140), (15, 18, 28), 1.4, topo=(1.05, 1.05))
    cx(b, "Preto", (s * 33.8, 0, 116), (13.6, 16.4, 22), 1.0)
    cx(b, "Ouro", (s * 33.8, 0, 108.4), (14.8, 17.6, 2.6), 0)
    cx(b, "Luva", (s * 33.8, 0, 102), (15.6, 18, 11), 1.0, topo=(1.1, 1.1))
    c.mao(b, s, "Luva", (33.8, 95), "Luva luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Vermelho sombra", ruga=-6)
cx(h, "Boca", (0, -14.9, 170.2), (8, 1.1, 1.5), 0)
cx(h, "Barba", (0, -14.0, 165.4), (20, 1.6, 3), 0)
for s in (-1, 1):
    cx(h, "Barba", (s * 13.4, -8, 168.6), (1.2, 10, 7), 0)
    cx(h, "Vermelho", (s * 16.4, 5, 180), (4, 19, 30), 1.0)
    cx(h, "Vermelho luz", (s * 16.6, -8, 178), (3.4, 6, 27), 0.6, topo=(1.1, 1.3))
    for k in range(3):                                                               # partido ao meio
        cx(h, ("Vermelho", "Vermelho luz", "Vermelho sombra")[k], (s * (4 + k * 5), -15.4 + k * 0.8, 193 - k * 2.4), (7, 4, 11), 0.7, (170, s * 38, 0), topo=(0.4, 0.7))
cx(h, "Vermelho", (0, 1.4, 197), (32.6, 30, 6), 1.8)
cx(h, "Vermelho", (0, 15, 172), (32, 6, 46), 1.2)
cx(h, "Vermelho", (0, 19.4, 143), (27, 5, 32), 1.0, topo=(1.14, 1), desl=(0, -2))
for i in range(4):
    cx(h, ("Vermelho", "Vermelho luz")[i % 2], ((i - 1.5) * 6.8, 19.8, 124), (7.4, 5, 14), 0.8, (178, (i - 1.5) * 5, 0), topo=(0.3, 0.5))
    cx(h, "Vermelho sombra", ((i - 1.5) * 7, 18.6, 172), (1.2, 1, 38), 0)
for k in range(6):                                                                    # trancinha
    cx(h, ("Vermelho luz", "Vermelho sombra")[k % 2], (18.4, -11.6, 172 - k * 4.4), (4.6, 4.6, 5.4), 1.0, (0, 0, 45))
cx(h, "Ouro", (18.4, -11.6, 145.4), (5, 5, 3), 0.8)

# sabre dourado no quadril esquerdo
ONDE, GIRO = Vector((29, -16, 107)), (46, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Ouro", ONDE + v * 9.6, ONDE + v * 88, 5.4, 0.7)
for d in (22, 52, 84):
    bastao(t, "Preto", ONDE + v * d, ONDE + v * (d + 4), 6.2, 0.5)
bastao(t, "Bota", (-20, -13.4, 154), (22, -13, 108), 3.4, 0.3)                                   # talabarte
bastao(t, "Bota", (-20, 13.4, 154), (20, 13, 108), 3.4, 0.3)
bastao(g, "Vermelho", (0, 13, 0), (0, -6, 0), 4.0, 0.6)
cx(g, "Ouro", (0, 15, 0), (5.4, 4, 5.4), 1.2)
cx(g, "Ouro", (0, -7.4, 0), (5, 3, 12), 1.0)
c.curva(g, "Ouro", [(0, 14, 2), (0, 9, 8), (0, -1, 9), (0, -7, 6)], (2, 2, 2, 2), 0.3)                # guarda-mão
cx(g, "Aço", (0, -42, 0), (1.8, 68, 5), 0.4)
cx(g, "Aço luz", (0, -42, -2.4), (0.9, 67, 1), 0)
cx(g, "Aço", (0, -78.6, 0.8), (1.4, 7, 3), 0.3)
c.gerar()
