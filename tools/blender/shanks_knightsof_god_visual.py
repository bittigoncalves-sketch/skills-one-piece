# -*- coding: utf-8 -*-
"""
SHANKS NOS CAVALEIROS SAGRADOS (a ficha é "God Steel Devotee" Figarland Shanks), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_shanks_knightsof_god_ref.glb

    blender -b -P tools/blender/shanks_knightsof_god_visual.py

OS DOIS BRAÇOS: esta versão é a do capítulo 1167, um flashback de cerca de 15 anos atrás em Mary Geoise. Ele perdeu o braço esquerdo depois, salvando o Luffy
menino de um Rei dos Mares; então aqui ele o tem. (O dono autorizou tirar um braço do Shanks; a condição combinada foi seguir a obra.)
Conferido em texto: https://techwiser.com/one-piece-chapter-1167-full-summary/ (15 anos antes, roupa dos Cavaleiros, faixa cobrindo o olho esquerdo, 24 anos de idade);
https://beebom.com/we-meet-shanks-as-gods-knight-one-piece-chapter-1167/amp/ (posto God's Steel); https://daddyjim.com/one-piece/character/Shanks (cabelo vermelho que veio da
mãe, braço perdido salvando o Luffy).
Interpretação nossa: as fontes não descrevem a farda; usamos a do irmão Shamrock (conferida no script dele), com capa branca curta, cabelo na altura do queixo e o sabre Gryphon.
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
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Faixa": "f3eee2", "Faixa sombra": "cbc4b4", "Capa": "f4f2ee", "Capa sombra": "c9c6c0",
}
c = Chefe("shanks_knightsof_god", PALETA)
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

cx(t, "Capa", (0, 18.4, 122), (48, 4, 68), 1.0, topo=(0.86, 1), desl=(0, -4))                    # capa curta
cx(t, "Ouro", (0, 18.6, 89.4), (49, 4.8, 3), 0.4)
for x in (-13, 0, 13):
    cx(t, "Capa sombra", (x, 20.6, 118), (1.6, 1.4, 54), 0, desl=(0, -3.2))
for s in (-1, 1):
    cx(t, "Capa", (s * 15, 9, 158.6), (17, 17, 4.6), 1.0, (0, s * 11, 0))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Vermelho sombra", ruga=-4)
cx(h, "Boca", (0, -14.9, 170.2), (8, 1.1, 1.5), 0)
cx(h, "Faixa", (7.4, -15.4, 183), (12.4, 3, 9), 0.8)                                             # faixa no olho esquerdo
cx(h, "Faixa sombra", (7.4, -17.1, 183), (12.6, 0.6, 1.2), 0, (0, 8, 0))
bastao(h, "Faixa", (2, -15.8, 187), (-15.6, -9, 193), 4, 0)
bastao(h, "Faixa", (13, -15, 180), (17.6, 2, 176), 4, 0)
for s in (-1, 1):
    cx(h, "Vermelho", (s * 16.2, 4, 182), (4, 20, 26), 1.0)
    cx(h, "Vermelho luz", (s * 16.6, -7.6, 176), (3.6, 7, 21), 0.6, (0, s * 5, 0), topo=(1.1, 1.4))
    for k in range(3):                                                               # partido ao meio, solto
        cx(h, ("Vermelho luz", "Vermelho", "Vermelho sombra")[k], (s * (4 + k * 5), -16 + k * 0.8, 193 - k * 2.4), (7, 4, 12), 0.7, (170, s * 36, 0), topo=(0.4, 0.7))
cx(h, "Vermelho", (0, 1.4, 197), (32.6, 30, 6), 1.8)
cx(h, "Vermelho", (0, 14.8, 180), (32, 5.6, 32), 1.2)
for i in range(5):
    cx(h, ("Vermelho", "Vermelho luz", "Vermelho sombra")[i % 3], ((i - 2) * 6.8, 17.6, 163), (8, 6, 15), 0.8, (168, (i - 2) * 7, 0), topo=(0.3, 0.5))

# Gryphon no quadril esquerdo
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
