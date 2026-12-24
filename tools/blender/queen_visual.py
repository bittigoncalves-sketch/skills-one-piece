# -*- coding: utf-8 -*-
"""
QUEEN, a Praga, um dos três desastres das Feras, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_queen_ref.glb

    blender -b -P tools/blender/queen_visual.py

Conferido em https://daddyjim.com/one-piece/character/Queen (texto): 6,12 m, enorme e redondo, pele clara, braços grossos e pernas pequenas, cabeça enfiada no pescoço, óculos
de lente azul presos por fita preta em X na testa e na nuca, sem sobrancelha, nariz pequeno, lábios azul-marinho, charuto, trança loira comprida que acaba em ferrão, bigode
fino caído, careca; cicatriz costurada do peito direito ao ombro, emblema no braço direito, braço esquerdo inteiro cibernético cinza e ouro; macacão de listras verticais
com suspensórios de fivela em 8, botina marrom.
Interpretação nossa: cores das listras (preto e creme), trança até o meio das costas, emblema simplificado (caveira com chifres). O jogo leva à altura da ficha (4,5 m).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import redondo  # noqa: E402

PALETA = {
    "Pele": "f0c7a2", "Pele sombra": "c4926c", "Pele luz": "fad9ba", "Cicatriz": "a85a4a", "Ponto": "4a2a28", "Lente": ("3f8fe0", 0.2, 0.2), "Lente luz": "b8dcfa", "Preto": "22212a", "Preto luz": "3d3b48",
    "Marinho": "26305c", "Loiro": "f0c848", "Loiro luz": "ffe288", "Loiro sombra": "c2962a", "Charuto": "7a4a2a", "Brasa": ("ff7a2a", 0.0, 0.5), "Creme": "efe4c8", "Listra": "2b2936",
    "Metal": ("98a2b0", 0.6, 0.35), "Metal luz": ("c6cfda", 0.55, 0.3), "Metal sombra": ("5c6674", 0.55, 0.45), "Ouro": ("e2a834", 0.6, 0.3), "Bota": "6a4024", "Bota luz": "8f5c38", "Sola": "23140c", "Tinta": "3a2c48",
}
CAVEIRA = ["#.....#", "##...##", ".#####.", ".#.#.#.", ".#####.", "..###..", "..#.#.."]
c = Chefe("queen", PALETA)
cx, bastao = c.caixa, c.bastao


def listras(g, x, y, z, w, alt, n):
    for k in range(n):
        for lado in (-1, 1):
            cx(g, "Listra", (x + (k - (n - 1) / 2) * w / n, lado * y, z), (w / n * 0.48, 1.4, alt), 0)


q = c.grupo("Quadril", (0, 0, 74))
redondo(c, q, "Creme", 74, 18, 43, 33)
listras(q, 0, 33.4, 74, 60, 17, 7)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 20, 0, 72), q)                                                # pernas curtas
    cx(p, "Creme", (s * 21, 0, 57), (39, 46, 32), 2.4)
    cx(p, "Creme", (s * 21, 0, 32), (32, 38, 20), 2.0, topo=(1.1, 1.1))
    listras(p, s * 21, 23.2, 57, 38, 31, 4)
    cx(p, "Bota", (s * 21, 0, 17), (27, 30, 14), 1.6)
    cx(p, "Bota luz", (s * 21, 0, 24), (30, 33, 5), 1.0)
    cx(p, "Bota", (s * 21, -4.5, 8.6), (28, 35, 12), 2.2, topo=(0.86, 0.72), desl=(0, 4))
    cx(p, "Sola", (s * 21, -4, 1.7), (28, 35, 3.4), 0.4)

t = c.grupo("Tronco", (0, 0, 86))
for z, alt, w, d in ((93, 14, 50, 40), (106, 14, 53, 42), (119, 14, 53, 40)):
    redondo(c, t, "Creme", z, alt, w, d)
    listras(t, 0, d + 0.4, z, 74, alt - 0.4, 8)
    for s in (-1, 1):
        for y in (-10, 4, 18):
            cx(t, "Listra", (s * (w + 0.4), y - 4, z), (1.4, 6, alt - 0.4), 0)
for z, alt, w, d in ((131, 12, 52, 37), (142, 12, 49, 33), (152, 9, 40, 27)):
    redondo(c, t, "Pele", z, alt, w, d)
cx(t, "Preto", (0, -40.4, 125.6), (60, 3, 3), 0.4)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 17, -35, 139), (30, 9, 15), 2.6)
    cx(t, "Preto", (s * 30, -38.6, 136), (8, 5, 24), 0.8, (-10, 0, 0))                       # suspensório
    cx(t, "Preto", (s * 31, 0, 156), (8, 62, 5), 0.8, (0, s * 16, 0))
    cx(t, "Preto", (s * 28, 36, 138), (8, 6, 30), 0.8, (10, 0, 0))
    for dz in (-3.6, 3.6):                                                            # fivela em oito
        cx(t, "Ouro", (s * 30, -42.4, 127 + dz), (9, 3, 7), 1.8)
        cx(t, "Listra", (s * 30, -44, 127 + dz), (3.6, 1, 2.8), 0.4)
c.curva(t, "Cicatriz", [(-8, -39.4, 134), (-20, -39, 143), (-32, -32, 150), (-40, -20, 156)], (2.6, 2.6, 2.6, 2.6), 0)
for x, y, z in ((-13, -40, 138), (-20, -39.8, 143), (-27, -36.6, 147), (-34, -30, 151.6)):
    cx(t, "Ponto", (x, y, z), (1.4, 1.6, 8), 0, (0, 40, 0))

b = c.grupo("Braço", (-52, 0, 146), t)                                                     # direito, de carne
cx(b, "Pele", (-60, 0, 138), (33, 37, 30), 4.0)
cx(b, "Pele", (-61, 0, 112), (29, 32, 28), 3.0)
for j, l in enumerate(CAVEIRA):
    for i, ch in enumerate(l):
        if ch == "#":
            cx(b, "Tinta", (-76.8, (i - 3) * 2.8, 147 - j * 2.8), (1, 2.8, 2.8), 0)
m = c.grupo("Mão", (-61, 0, 98), b)
cx(m, "Pele", (-61, -0.5, 87), (23, 29, 20), 2.4)
for k in range(4):
    cx(m, "Pele", (-61, -11 + k * 7.2, 72), (20, 6.6, 13), 1.4)
    cx(m, "Pele luz", (-71.8, -11 + k * 7.2, 78), (1.4, 5, 4), 0)
cx(m, "Pele", (-48, -10, 83), (7, 9, 16), 1.4, (0, 10, 0))
b = c.grupo("Braço", (52, 0, 146), t)                                                      # esquerdo, máquina
cx(b, "Metal", (60, 0, 139), (36, 40, 30), 4.0)
cx(b, "Ouro", (60, 0, 125), (30, 33, 5), 1.0)
cx(b, "Metal sombra", (60, 0, 119), (24, 27, 10), 1.0)
cx(b, "Metal", (61, 0, 106), (32, 35, 22), 2.4)
cx(b, "Ouro", (61, 0, 97), (34, 37, 4), 1.0)
for y in (-10, 0, 10):
    cx(b, "Metal luz", (78.4, y, 140), (1.6, 6, 18), 0.5)
    cx(b, "Metal sombra", (77.4, y, 107), (1.4, 5, 12), 0)
for x in (50, 70):
    cx(b, "Ouro", (x, -20.6, 146), (4.4, 2, 4.4), 0.8)
m = c.grupo("Mão", (61, 0, 95), b)
cx(m, "Metal", (61, -0.5, 85), (25, 31, 19), 2.0)
for k in range(4):
    cx(m, "Metal luz", (61, -11.4 + k * 7.5, 74), (22, 6.4, 6), 0.8)
    cx(m, "Metal sombra", (61, -11.4 + k * 7.5, 67), (19, 5.6, 9), 0.8)
cx(m, "Metal luz", (47, -10, 83), (7, 9, 16), 1.0, (0, -10, 0))

h = c.grupo("Cabeça", (0, 0, 150), t)
redondo(c, h, "Pele", 156, 14, 25, 21, 1.6)                                               # pescoço que engole a cabeça
cx(h, "Pele", (0, -2, 172), (38, 36, 24), 4.0)
cx(h, "Pele", (0, -1, 186), (33, 32, 10), 3.6)
cx(h, "Pele sombra", (0, -21.4, 165), (22, 1.4, 1.6), 0)
for s in (-1, 1):
    bastao(h, "Preto", (s * 3, -20.6, 177), (s * -13, -16, 190), 4, 0.4)                       # fita em X
    bastao(h, "Preto", (s * -13, -16, 190), (s * -10, 12, 191), 4, 0.4)
    bastao(h, "Preto", (s * -10, 13, 191), (s * 14, 17, 176), 4, 0.4)
    cx(h, "Preto", (s * 18.6, -3, 177.4), (2.4, 34, 3), 0)
    cx(h, "Preto", (s * 8.6, -20.4, 177), (15, 3, 9), 1.6)
    cx(h, "Lente", (s * 8.6, -22, 177), (12, 1.4, 6.4), 1.0)
    cx(h, "Lente luz", (s * 8.6 - 2.4, -22.9, 178.4), (4, 0.5, 1.4), 0, (0, 28, 0))
    c.curva(h, "Loiro", [(s * 2, -21.4, 170.4), (s * 10, -22, 168.6), (s * 14, -23, 158), (s * 14.4, -28, 146)], (3.2, 3.2, 2.8, 1.8), 0.4)      # bigode caído
cx(h, "Pele", (0, -21.4, 173), (6, 5, 6), 1.4)
cx(h, "Marinho", (0, -20.8, 166.8), (13, 2.4, 2.4), 0.6)
cx(h, "Marinho", (0, -20.8, 163.8), (11, 2.4, 2.4), 0.6)
bastao(h, "Charuto", (5, -21, 165.4), (11, -34, 164), 3.8, 0.6)
cx(h, "Brasa", (11.6, -35.4, 163.8), (4, 2.4, 4), 0.5)
pts = [(0, 14, 188), (0, 26, 186), (0, 34, 174), (0, 39, 160), (0, 42, 146), (0, 45, 132), (0, 48, 118)]          # trança
for k, (a, d) in enumerate(zip(pts, pts[1:])):
    m3 = [(a[i] + d[i]) / 2 for i in range(3)]
    for s in (-1, 1):
        cx(h, ("Loiro", "Loiro luz", "Loiro sombra")[(k + (s > 0)) % 3], (s * 3.6, m3[1], m3[2]), (9, 9, 14), 2.0, (-14, s * 24, 0))
cx(h, "Preto", (0, 49, 113), (8, 8, 5), 0.8)
cx(h, "Loiro", (0, 50, 104), (12, 12, 14), 2.0, (180, 0, 0), topo=(0.2, 0.2))
c.gerar()
