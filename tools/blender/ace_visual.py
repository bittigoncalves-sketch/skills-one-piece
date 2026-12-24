# -*- coding: utf-8 -*-
"""
PORTGAS D. ACE, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_ace_ref.glb

    blender -b -P tools/blender/ace_visual.py

Conferido em https://daddyjim.com/one-piece/character/Portgas-D-Ace (texto): cabelo preto ondulado até o queixo, sardas, chapéu laranja com dois rostos
(um sorri, outro não) e contas, colar de contas vermelhas, emblema do Barba Branca nas costas, ASCE com o S riscado no braço esquerdo, bermuda preta até o
joelho, cinto laranja, outro com fivela "A" vermelha, botas pretas, bolsa na perna. Punhal no cinto e braçadeira: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import no_lado  # noqa: E402

PALETA = {
    "Pele": "dfa478", "Pele sombra": "b27a52", "Pele luz": "eeb98e", "Olho": "fffaf0", "Íris": "2a1f1c", "Pupila": "0f0b0b", "Sarda": "a8623e", "Boca": "7a2e28", "Dente": "fffdf4",
    "Cabelo": "1b191f", "Cabelo luz": "37333f", "Chapéu": "ee7a22", "Chapéu luz": "ff9a44", "Chapéu sombra": "bb5614", "Conta": "d02f2c", "Conta sombra": "931c1e",
    "Feliz": "5cb8e6", "Triste": "4a7fc0", "Traço": "16202e", "Bermuda": "1f1e26", "Bermuda luz": "393743", "Cinto": "e98428", "Metal": ("d2d8e0", 0.5, 0.3), "Fivela": "cc2a2c", "Letra": "fff6e6",
    "Bota": "24222a", "Bota luz": "403d49", "Sola": "0f0e12", "Bolsa": "3b6ea8", "Bolsa sombra": "284d78", "Tinta": "1b2130", "Roxo": "6a4a9c", "Bigode": "fbfaf4", "Couro": "6a4026",
}
c = Chefe("ace", PALETA)
cx, bastao = c.caixa, c.bastao
LETRAS = {"A": [".##.", "#..#", "####", "#..#", "#..#"], "S": [".###", "#...", ".##.", "...#", "###."], "C": [".###", "#...", "#...", "#...", ".###"], "E": ["####", "#...", "###.", "#...", "####"]}

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Bermuda", (0, 0, 98), (39, 23, 14), 1.0)
cx(q, "Cinto", (0, 0, 105.4), (40.6, 24.8, 5), 0.5)
for k in range(5):
    cx(q, "Metal", ((k - 2) * 7.6, -12.8, 105.4), (2, 1, 2), 0)
cx(q, "Couro", (0, 0, 99), (41.6, 25.8, 4.6), 0.5, (0, 7, 0))
cx(q, "Fivela", (-2, -13.8, 99.2), (10, 2, 10), 0.8)
c.desenho(q, "Letra", LETRAS["A"], (-2, -15, 99.2), 1.6, 0.8, nas_costas=False)
bastao(q, "Couro", (22, -5, 103), (24, 0, 84), 5.6, 0.6)                             # punhal na bainha
bastao(q, "Metal", (21.4, -6.4, 108.6), (22, -5, 103), 4, 0.4)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.4, 0, 96), q)
    cx(p, "Bermuda", (s * 12, 0, 71), (22.5, 24, 48), 1.3, topo=(0.9, 0.95))
    cx(p, "Bermuda luz", (s * 12, 0, 48.6), (23.4, 24.8, 3), 0)
    cx(p, "Bermuda luz", (s * 12, -12.0, 70), (1.3, 1, 38), 0)
    cx(p, "Pele", (s * 12, 0, 42), (13, 14.5, 14), 0.8)
    cx(p, "Bota", (s * 12, 0, 24), (16.5, 18.5, 30), 1.2, topo=(1.14, 1.12))
    cx(p, "Bota luz", (s * 12, 0, 37.4), (20, 21.6, 4), 0.6)
    for z in (18, 26):
        cx(p, "Cinto", (s * 12, 0, z), (18.6, 20.6, 1.8), 0)
    cx(p, "Bota", (s * 12, -8, 6.4), (17.5, 28, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 12, -5, 1.4), (18.6, 35, 2.8), 0)
    if s < 0:
        cx(p, "Bolsa", (-25, 0, 74), (6, 14, 17), 0.9)
        cx(p, "Bolsa sombra", (-28.2, 0, 79), (1.4, 14.6, 6), 0)
        cx(p, "Couro", (-12, 0, 70), (24.4, 25.6, 2.4), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (36, 20, 30), 1.2)
cx(t, "Pele", (0, 0, 144), (49, 24, 23), 1.6)
cx(t, "Pele", (0, 1, 159), (17, 16, 12), 1.0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 7.6, -12.2, 146), (14.4, 3, 13), 1.0)
    cx(t, "Pele sombra", (s * 7.6, -12.8, 138.8), (13, 1.2, 1.2), 0)
    for z in (131, 122.6, 114.4):
        cx(t, "Pele luz", (s * 5, -10.8, z), (9, 2, 7), 0.5)
    cx(t, "Pele", (s * 14, 1, 156), (14, 16, 6), 1.0, (0, s * 18, 0))
n = 17                                                                             # colar de contas vermelhas
for k in range(n):
    a = (k / (n - 1) - 0.5) * 2
    cx(t, "Conta" if k % 2 else "Conta sombra", (a * 13.5, -15.0 + abs(a) ** 4 * 6, 141 + abs(a) ** 1.6 * 17), (4, 4, 4), 0.8)
# emblema do Barba Branca: cruz de ossos, caveira e o bigode em meia-lua
cx(t, "Roxo", (0, 12.6, 134), (6, 1.2, 40), 0.3)
cx(t, "Roxo", (0, 12.6, 136), (40, 1.2, 6), 0.3)
for x, z in ((0, 115), (0, 153), (-19, 136), (19, 136)):
    cx(t, "Roxo", (x, 12.7, z), (9, 1.2, 9) if x == 0 else (6, 1.2, 10), 0.3)
cx(t, "Roxo", (0, 13.2, 137), (19, 1.6, 18), 0.4)
cx(t, "Roxo", (0, 13.2, 126.6), (12, 1.6, 5), 0)
for s in (-1, 1):
    cx(t, "Pele", (s * 4.4, 14.2, 139), (4.6, 0.8, 4.6), 0)
    cx(t, "Bigode", (s * 6.4, 14.6, 131.6), (13, 1.6, 4.6), 0, (0, s * 14, 0))
    cx(t, "Bigode", (s * 14, 14.6, 135.4), (4.4, 1.6, 10), 0, (0, s * -14, 0), topo=(0.4, 1))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 32, 0, 149), t)
    cx(b, "Pele", (s * 36, 0, 145), (16, 19, 15), 1.7)
    cx(b, "Pele", (s * 36.2, 0, 128), (13.5, 15.5, 26), 1.1)
    cx(b, "Pele luz", (s * 36.4, -7.6, 130), (9, 2, 13), 0.6)
    cx(b, "Pele", (s * 36.4, 0, 106), (13, 15, 27), 1.1, topo=(1.06, 1.06))
    if s > 0:                                                                      # ASCE de cima para baixo, o S riscado
        for k, letra in enumerate("ASCE"):
            no_lado(c, b, "Tinta", LETRAS[letra], 43.8 if k == 0 else 43.0, 0, 142.5 - k * 7.3, 1.2, 1)
        for d in (-1, 1):
            cx(b, "Tinta", (43.3, 0, 135.2), (0.9, 1.1, 8.4), 0, (d * 45, 0, 0))
        cx(b, "Couro", (36.2, 0, 114.6), (15.4, 17.4, 5), 0.6)
        cx(b, "Metal", (44.2, 0, 114.6), (1.6, 5, 4), 0)
    else:
        cx(b, "Conta", (-36.4, 0, 98.6), (14.6, 16.6, 3), 0.4)
        cx(b, "Bigode", (-36.4, 0, 102), (14.4, 16.4, 2), 0)
    c.mao(b, s, "Pele", (36.4, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-3)
for s in (-1, 1):
    for x, z in ((5.4, 177.6), (8.4, 178.6), (11.2, 177.4), (7.2, 175.6), (10, 175.4)):
        cx(h, "Sarda", (s * x, -14.7, z), (1.1, 0.8, 1.1), 0)
cx(h, "Boca", (1, -14.9, 170), (13, 1.2, 3.4), 0, (0, -5, 0))
cx(h, "Dente", (1, -15.4, 170.6), (11.4, 0.8, 1.8), 0, (0, -5, 0))
cx(h, "Cabelo", (0, 1.4, 195), (32, 29.5, 4), 1.0)
cx(h, "Cabelo", (0, 14.2, 180), (32, 5.5, 31), 1.0)
for s in (-1, 1):                                                                  # ondas até o queixo
    cx(h, "Cabelo", (s * 16.8, 6, 182), (4, 15, 28), 0.9)
    for k in range(4):
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * (17.2 + (k % 2) * 1.2), -7.5 + (k % 2) * 1.6, 190 - k * 6.6), (4.4, 7.4, 7.4), 0.8)
    cx(h, "Cabelo", (s * 18, 5, 167), (4.6, 10, 7), 0.8, (0, s * 14, 0))
for i in range(6):
    x = (i - 2.5) * 5.3
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], (x, -15.6, 191.4 - (i % 3)), (5.6, 3.8, 7.6), 0, (180, x * 1.8, 0), topo=(0.4, 0.6))
for i in range(5):
    cx(h, ("Cabelo luz", "Cabelo")[i % 2], ((i - 2) * 6.4, 17.4, 164.5 + (i % 2) * 2), (6.4, 5, 7), 0.8)
# chapéu laranja: aba, contas em volta e os dois rostos
A = -4
for tam in ((60, 34), (55, 46), (46, 55), (34, 60)):
    cx(h, "Chapéu", (0, 1, 199.2), (tam[0], tam[1], 2.8), 0.6, (A, 0, 0))
cx(h, "Chapéu sombra", (0, 1, 197.6), (44, 44, 1), 0, (A, 0, 0))
cx(h, "Chapéu", (0, 1.8, 207), (35, 34, 14), 2.2, (A, 0, 0), topo=(0.88, 0.88))
cx(h, "Chapéu luz", (0, 2.4, 214.4), (24, 24, 2.6), 0.9, (A, 0, 0))
for k in range(9):
    for f in (-1, 1):
        cx(h, "Conta" if k % 2 else "Conta sombra", ((k - 4) * 4.2, 1.6 + f * 18.2, 202.6 - f * 1.2), (3.6, 3.2, 3.6), 0)
        if 0 < k < 8:
            cx(h, "Conta" if k % 2 else "Conta sombra", (f * 18.8, 1.6 + (k - 4) * 4.2, 202.6 - (k - 4) * 0.3), (3.2, 3.6, 3.6), 0)
for x, cor, curva in ((-7.6, "Feliz", 1), (7.6, "Triste", -1)):
    cx(h, cor, (x, -17.0, 209.4), (11, 2.6, 9.4), 0.9, (A - 4, 0, 0))
    for d in (-1, 1):
        cx(h, "Traço", (x + d * 2.3, -18.5, 211.2), (1.4, 0.8, 2), 0)
        cx(h, "Traço", (x + d * 2.6, -18.6, 207.4 + curva * 0.5), (2.2, 0.8, 1.1), 0, (0, d * curva * -28, 0))
    cx(h, "Traço", (x, -18.6, 207.0 - curva * 0.1), (3.2, 0.8, 1.1), 0)
for s in (-1, 1):                                                                  # cordões do chapéu, caídos na nuca
    bastao(h, "Conta", (s * 9, 19, 199), (s * 5, 20.6, 172), 1.6, 0)
cx(h, "Metal", (0, 21, 170), (8, 3, 8), 1.0)
c.gerar()
