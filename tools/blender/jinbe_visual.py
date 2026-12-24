# -*- coding: utf-8 -*-
"""
JINBE, Cavaleiro do Mar, no bando do Chapéu de Palha, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_jinbe_ref.glb (2,2 m, a altura da ficha)

    blender -b -P tools/blender/jinbe_visual.py

Conferido em https://daddyjim.com/one-piece/character/Jinbe (texto): homem-peixe azul de corpo de sumô, rosto de oni, sobrancelhas e costeletas amarelas, nariz
de batata, lábio de baixo saliente com duas presas, cicatriz de raio da costeleta esquerda até acima do olho, cabelo preto com duas faixas douradas e coque, tufo
esverdeado no queixo, membranas nos dedos, guelras rosadas no pescoço, quimono coral de quadrados pretos e brancos, faixa roxa em laço, casaco preto
depois dos dois anos, sol dos Piratas do Sol tatuado no peito.
Interpretação nossa: tamanho do casaco, sandálias e o desenho simplificado do sol.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import redondo  # noqa: E402

PALETA = {
    "Pele": "3f74b4", "Pele luz": "6196cf", "Pele sombra": "2a528a", "Barriga": "8db6de", "Olho": "fff6df", "Íris": "1c2028", "Pupila": "0a0b0f", "Boca": "4a1a26", "Dente": "fffbec",
    "Amarelo": "f2bd2e", "Amarelo sombra": "c48f18", "Cabelo": "1b1a22", "Cabelo luz": "34323e", "Tufo": "5d8f6a", "Guelra": "f0b0ac", "Cicatriz": "c9dcee",
    "Quimono": "e8705a", "Quimono luz": "f59078", "Quimono sombra": "ba4c3e", "Quadro preto": "25232c", "Quadro branco": "f6f1e6", "Obi": "6d3f9a", "Obi luz": "9162bf", "Obi sombra": "4d2a70",
    "Casaco": "22212b", "Casaco luz": "3c3a49", "Forro": "8f2430", "Sol": "d6352f", "Sandália": "7a4a2a", "Sola": "3a2114",
}
SOL = ["....#....", ".#..#..#.", "..#####..", "..#...#..", "###.#.###", "..#...#..", "..#####..", ".#..#..#.", "....#...."]
c = Chefe("jinbe", PALETA)
cx, bastao = c.caixa, c.bastao


def quadros(g, x, y, z, eixo_x=True, n=(4, 2), px=4.2):
    """Retalho xadrez preto e branco do quimono."""
    for i in range(n[0]):
        for j in range(n[1]):
            a = (i - (n[0] - 1) / 2) * px
            cx(g, "Quadro preto" if (i + j) % 2 else "Quadro branco", (x + (a if eixo_x else 0), y + (0 if eixo_x else a), z + j * px),
               (px, 1.4, px) if eixo_x else (1.4, px, px), 0)


q = c.grupo("Quadril", (0, 0, 88))
redondo(c, q, "Quimono", 88, 16, 35, 25)
redondo(c, q, "Obi", 99, 11, 39, 29)
for z in (96.4, 101.6):
    cx(q, "Obi sombra", (0, -29.4, z), (46, 1, 1.4), 0)
for s in (-1, 1):                                                                  # laço grande atrás e nó na frente
    cx(q, "Obi luz", (s * 12, 46, 101), (20, 7, 14), 1.6, (0, s * -16, 0), topo=(1, 1))
    cx(q, "Obi", (s * 6, 45, 82), (9, 3, 28), 0.7, (0, s * 8, 0))
cx(q, "Obi luz", (0, 46, 100), (9, 9, 10), 1.2)
cx(q, "Obi luz", (0, -30, 99), (12, 3.4, 12), 1.0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 17, 0, 86), q)
    cx(p, "Quimono", (s * 17.6, 0, 66), (34.6, 41, 42), 2.2, topo=(1.0, 1.1))
    cx(p, "Quimono", (s * 17.6, 0, 36), (34, 39, 22), 1.8)
    quadros(p, s * 17.6, -20.4, 28.5, n=(7, 2), px=4.8)
    quadros(p, s * 17.6, 20.4, 28.5, n=(7, 2), px=4.8)
    quadros(p, s * 35, 0, 28.5, False, n=(7, 2), px=4.8)
    bastao(p, "Quimono sombra", (s * 9, -21.4, 84), (s * 6, -20.4, 42), 1.6, 0)
    cx(p, "Pele", (s * 17.6, 0.6, 17), (20, 21, 20), 1.4)
    cx(p, "Pele", (s * 17.6, -5, 8), (24, 32, 8), 1.4, topo=(0.9, 0.75), desl=(0, 3))
    for k in range(3):
        cx(p, "Pele luz", (s * 17.6 + (k - 1) * 7.2, -22.6, 6.4), (6.6, 6, 5), 0.6)
    cx(p, "Sola", (s * 17.6, -6, 2.2), (26, 41, 4.4), 0.5)
    for k in (-1, 1):
        bastao(p, "Sandália", (s * 17.6, -21, 9), (s * 17.6 + k * 11, 0, 11), 3, 0)

t = c.grupo("Tronco", (0, 0, 100))
for z, alt, w, d in ((110, 13, 39, 30), (122, 13, 40.5, 31), (134, 13, 40, 30), (145, 11, 37.5, 26), (153, 7, 31, 21)):
    redondo(c, t, "Quimono", z, alt, w, d)
cx(t, "Barriga", (0, -29.6, 142), (13, 8, 28), 1.0, topo=(2.5, 0.6), desl=(0, 5))              # peito à mostra em V
c.desenho(t, "Sol", SOL, (0, -32.6, 141), 1.75, 3.0, nas_costas=False)
for s in (-1, 1):
    cx(t, "Quimono luz", (s * 13.6, -29.4, 139), (6, 4, 38), 0.8, (0, s * 22, 0))
    for k in range(5):
        cx(t, "Quadro preto" if k % 2 else "Quadro branco", (s * (9 + k * 3), -31.6 + k * 0.7, 126 + k * 7.6), (5, 1.4, 6.6), 0, (0, s * 22, 0))
cx(t, "Pele", (0, 1, 157), (34, 28, 9), 1.8)
for s in (-1, 1):
    for k in range(3):
        cx(t, "Guelra", (s * 17.4, -4 + k * 4.2, 157.6), (1.6, 2, 6), 0, (10, 0, 0))
    cx(t, "Casaco", (s * 37, -10, 116), (9, 32, 74), 1.4, (0, s * -4, 0))                    # casaco aberto
    cx(t, "Forro", (s * 32.4, -22, 116), (2.2, 9, 72), 0, (0, s * -4, 0))
    cx(t, "Casaco luz", (s * 36.4, -26.6, 116), (8, 1.4, 73), 0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 40, 17, 116), (6, 38, 76), 1.2, (0, s * -4, 0))
    cx(t, "Casaco", (s * 29, 1, 156), (28, 40, 6), 1.4, (0, s * 15, 0))
    cx(t, "Casaco luz", (s * 21, -4, 160), (6, 34, 7), 1.0, (0, s * 22, 0))
cx(t, "Casaco", (0, 37, 115), (84, 6, 80), 1.4, topo=(0.88, 1), desl=(0, -8))
cx(t, "Casaco luz", (0, 19, 160), (40, 5, 8), 1.0)
for x in (-20, 0, 20):
    cx(t, "Casaco luz", (x, 41.4, 96), (1.8, 1.6, 42), 0, desl=(0, -4))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 42, 0, 146), t)
    cx(b, "Casaco", (s * 48.6, 0, 137), (25, 29, 29), 2.4, topo=(1.0, 1.0))
    cx(b, "Casaco", (s * 49, 0, 113.6), (25, 30, 18), 1.6)
    cx(b, "Quimono", (s * 49, 0, 103.4), (23, 28, 4), 0.6)
    cx(b, "Casaco luz", (s * 49, 0, 106.4), (26, 31, 2.4), 0)
    cx(b, "Pele", (s * 49, 0, 96), (17, 20, 14), 1.4)
    m = c.grupo("Mão", (s * 49, 0, 90), b)
    cx(m, "Pele", (s * 49, -0.5, 81), (18, 23, 16), 1.6)
    for k in range(4):
        cx(m, "Pele", (s * 49, -9 + k * 5.8, 69), (15.6, 5.2, 10), 0.9)
        cx(m, "Pele luz", (s * 57.4, -9 + k * 5.8, 74), (1.2, 4, 3), 0)
        if k < 3:
            cx(m, "Barriga", (s * 49, -6.1 + k * 5.8, 71), (13, 1.4, 6), 0)                 # membrana
    cx(m, "Pele", (s * 39, -8, 78), (6, 7, 13), 1.0, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 181), (36, 32, 30), 2.4)
cx(h, "Pele", (0, -1.5, 168.6), (38, 32, 12), 2.4)                                     # queixada larga
cx(h, "Pele luz", (0, -17.8, 172.6), (24, 5, 5.4), 1.2)                                 # lábio de baixo, para fora
cx(h, "Boca", (0, -16.8, 175.8), (25, 2, 2.4), 0)
cx(h, "Pele luz", (0, -19.6, 181), (11, 8, 8.4), 2.0)                                   # nariz de batata
for s in (-1, 1):
    cx(h, "Dente", (s * 8.4, -19.6, 177.4), (3.6, 3, 7), 0, (0, s * 6, 0), topo=(0.25, 0.4))   # presas
    cx(h, "Pele", (s * 19, 2, 181), (3.6, 7, 9), 0.8)
    cx(h, "Olho", (s * 8.8, -16.4, 185), (9, 1.4, 4.6), 0)
    cx(h, "Íris", (s * 8.0, -17.1, 185), (3.6, 0.9, 4.2), 0)
    cx(h, "Pele sombra", (s * 9, -17, 187.8), (11, 2.4, 2), 0, (0, s * -10, 0))
    cx(h, "Amarelo", (s * 8.4, -17.6, 191.4), (12, 3.4, 4), 0.6, (0, s * -20, 0))             # sobrancelha de oni
    cx(h, "Amarelo", (s * 15.4, -17.2, 195.8), (6, 3, 4), 0.5, (0, s * -48, 0), topo=(0.6, 1))
    cx(h, "Amarelo", (s * 18.4, -8, 180), (4, 9, 18), 0.8)                                    # costeleta que sobe em ponta
    cx(h, "Amarelo sombra", (s * 19.6, -9, 170), (5, 9, 9), 0.6, (0, s * -14, 0), topo=(1, 0.9))
    cx(h, "Amarelo", (s * 21.6, -9, 176), (5, 7, 8), 0, (0, s * 36, 0), topo=(0.4, 0.4))
for a, b in (((18, -17.4, 184), (12.4, -18.0, 188.4)), ((12.4, -18, 188.4), (14.4, -18.0, 191)), ((14.4, -18.6, 191), (9, -17.4, 199))):
    bastao(h, "Cicatriz", a, b, 1.3, 0)                                                 # raio, da costeleta esquerda para cima do olho
cx(h, "Tufo", (0, -17, 164.4), (8, 5, 9), 0.7, (180, 0, 0), topo=(0.4, 0.5))
cx(h, "Cabelo", (0, 2.6, 198), (37, 30, 7), 1.6)
cx(h, "Cabelo", (0, 16.4, 180), (37, 6, 36), 1.4)
cx(h, "Cabelo", (0, 20, 160), (32, 6, 14), 1.0, topo=(1.1, 1))
for s in (-1, 1):
    cx(h, "Cabelo", (s * 18.6, 8, 188), (3.6, 17, 20), 0.8)
    cx(h, "Amarelo", (s * 8, 2.4, 201.8), (4.4, 28, 1.4), 0)                                  # as duas faixas, da testa à nuca
    cx(h, "Amarelo", (s * 8, -12.8, 198.4), (4.4, 1.6, 7), 0)
    cx(h, "Amarelo", (s * 8, 19.8, 182), (4.4, 1.4, 36), 0)
    cx(h, "Amarelo", (s * 8, 23.4, 161), (4.4, 1.4, 14), 0)
cx(h, "Obi", (0, 6, 203.6), (11, 11, 4), 0.6)
cx(h, "Cabelo", (0, 7, 209), (13, 14, 9), 1.8, (-12, 0, 0))
cx(h, "Cabelo luz", (0, 13, 212), (9, 9, 7), 1.2, (-40, 0, 0))
c.gerar(altura=2.2)
