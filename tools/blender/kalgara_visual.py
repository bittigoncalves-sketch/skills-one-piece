# -*- coding: utf-8 -*-
"""
KALGARA, o grande guerreiro de Shandora, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_kalgara_ref.glb

    blender -b -P tools/blender/kalgara_visual.py

Conferido em https://daddyjim.com/one-piece/character/Kalgara (texto): 2,22 m, cabelo vermelho em cascata quase até os joelhos, tatuagens vermelhas nos dois
ombros, par de asinhas brancas nas costas, corpo muito musculoso, olhos arregalados e sorriso feroz, calça roxa de pernas amarradas por baixo de uma saia de
palha; lança.
Interpretação nossa: cabelo até o quadril (até o joelho a perna de trás o atravessaria), colar e braceletes de osso, penas na lança, desenho das tatuagens.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import pe_descalco, perna  # noqa: E402

PALETA = {
    "Pele": "b9764a", "Pele sombra": "874f2e", "Pele luz": "cf8f60", "Olho": "fffbf0", "Íris": "2a1410", "Pupila": "0e0706", "Boca": "4d1518", "Dente": "fffdf2",
    "Cabelo": "b8261f", "Cabelo luz": "dd4a34", "Cabelo sombra": "861812", "Tinta": "d3352b", "Roxo": "6b4396", "Roxo sombra": "4d2e70", "Cordão": "e2c98c",
    "Palha": "d9b75a", "Palha luz": "f0d684", "Palha sombra": "ac8a38", "Osso": "f3ead4", "Pena": "fbfaf6", "Pena sombra": "d5dae4", "Couro": "6b4024", "Sola": "33200f",
    "Madeira": "8a5a30", "Pedra": ("b9c2cc", 0.45, 0.35), "Pedra luz": ("e6ecf2", 0.4, 0.28), "Verde": "3f9a6a",
}
c = Chefe("kalgara", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Roxo", (0, 0, 97), (41, 25, 14), 1.0)
cx(q, "Couro", (0, 0, 105.6), (43, 27, 6), 0.8)
for x in (-15, -5, 5, 15):
    cx(q, "Verde" if x in (-5, 5) else "Tinta", (x, -14, 105.6), (5, 1.4, 3.4), 0)
for lado, n, larg in (("f", 7, 40), ("t", 7, 40)):                                         # saia de palha: tiras soltas, curtas
    y = -14.4 if lado == "f" else 14.4
    for k in range(n):
        x = (k - (n - 1) / 2) * larg / n
        cx(q, ("Palha", "Palha luz", "Palha sombra")[k % 3], (x, y, 91), (6.4, 2.6, 24 + (k % 2) * 4), 0.4, (180 + (6 if lado == "t" else -6), 0, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = perna(c, q, s, "Roxo", "Roxo sombra", None, None, 20.5, 16)
    for k in range(4):
        cx(p, ("Palha luz", "Palha")[k % 2], (s * 23.6, -8 + k * 5.4, 86), (2.4, 5.6, 24 + k % 2 * 3), 0, (0, s * -4, 0))
    for z in (66, 40, 28):                                                             # pernas amarradas
        cx(p, "Cordão", (s * 12.4, 0, z), (22.2, 24.4, 1.8), 0, (0, s * 5, 0))
    for z in (72, 34, 22):
        for k in (-1, 1):
            bastao(p, "Cordão", (s * 12.4 - k * 5, -12.4, z - 3.4), (s * 12.4 + k * 5, -12.4, z + 3.4), 1.3, 0)
    cx(p, "Pele", (s * 12.4, 0, 13), (14.5, 16, 10), 0.8)
    pe_descalco(c, p, s, "Pele", "Pele luz", "Couro", "Sola")

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 121), (38, 22, 32), 1.2)
cx(t, "Pele", (0, 0, 143), (53, 27, 25), 2.0)
cx(t, "Pele", (0, 1, 159), (20, 18, 12), 1.0)
cx(t, "Pele sombra", (0, -14.4, 143), (1.4, 1, 18), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 9, -14.0, 146.4), (17, 3.2, 14), 1.1)
    cx(t, "Pele sombra", (s * 9, -14.6, 138.6), (15, 1.4, 1.4), 0)
    for z in (131, 123, 115):
        cx(t, "Pele luz", (s * 5.2, -11.6, z), (9.4, 1.8, 7), 0.5)
    cx(t, "Pele", (s * 17, 0, 156), (17, 20, 7), 1.4, (0, s * 20, 0))
    cx(t, "Pele luz", (s * 11, 13.4, 146), (17, 2, 18), 0.8)
    cx(t, "Pena", (s * 20, 17, 150), (20, 6, 11), 1.4, (0, s * 28, 0))                        # asinhas shandianas
    for k in range(4):
        cx(t, "Pena" if k % 2 == 0 else "Pena sombra", (s * (24 + k * 5.4), 18.6, 143 + k * 3.4), (7.4, 3.6, 27 - k * 2), 0.6, (180, s * (-10 - k * 12), 0), topo=(0.5, 0.7))
for k in range(9):                                                                   # colar de dentes
    a = (k - 4) / 4
    cx(t, "Osso", (a * 15, -16.4 + abs(a) * 3, 146 + abs(a) ** 1.8 * 10), (3.4, 2.2, 6.4), 0, (180, a * -18, 0), topo=(0.4, 0.6))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 150), t)
    cx(b, "Pele", (s * 38.6, 0, 143), (20, 23, 22), 2.4)
    cx(b, "Pele", (s * 38.6, 0, 126), (16.5, 18.5, 16), 1.3)
    for k in range(3):                                                               # tatuagem vermelha em espigas
        cx(b, "Tinta", (s * 49, -6 + k * 6, 143), (1.2, 4.4, 17 - abs(k - 1) * -4), 0, (180, 0, 0), topo=(1, 0.2))
        cx(b, "Tinta", (s * 38.6 - 5 + k * 5, -11.9, 143), (3.6, 1.2, 17 - abs(k - 1) * -4), 0, (180, 0, 0), topo=(0.2, 1))
    cx(b, "Tinta", (s * 38.6, 0, 151), (20.6, 23.6, 2.6), 0)
    cx(b, "Tinta", (s * 38.6, 0, 126), (17.4, 19.4, 2.4), 0)
    cx(b, "Pele", (s * 38.8, 0, 107), (15.6, 17.6, 26), 1.3, topo=(1.0, 1.0))
    cx(b, "Pele luz", (s * 38.8, -9, 109), (7, 1.4, 17), 0.4)
    cx(b, "Osso", (s * 38.8, 0, 98.6), (17, 19, 4), 0.8)
    cx(b, "Couro", (s * 38.8, 0, 102), (16.8, 18.8, 2), 0)
    c.mao(b, s, "Pele", (38.8, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-14, sobe=1.4)
for s in (-1, 1):                                                                    # olhos arregalados: íris pequena no meio do branco
    cx(h, "Olho", (s * 7.4, -15.7, 183.2), (9.6, 1.2, 6.6), 0)
    cx(h, "Íris", (s * 7.0, -16.4, 183.2), (3, 0.8, 3.2), 0)
    cx(h, "Boca", (s * 5, -15.4, 171), (11, 1.4, 6), 0, (0, s * -12, 0))
    for k in range(3):
        cx(h, "Dente", (s * (1.8 + k * 3.3), -16.2, 172.4 + k * 0.7), (2.9, 0.8, 2.6), 0)
        cx(h, "Dente", (s * (1.8 + k * 3.1), -16.2, 169 + k * 0.7), (2.7, 0.8, 1.9), 0)
    cx(h, "Tinta", (s * 11.6, -15.2, 176.4), (5, 0.9, 1.6), 0, (0, s * -20, 0))
cx(h, "Cabelo", (0, 1.4, 197), (33, 31, 7), 1.6)
u = c.rng.uniform
for i in range(5):                                                                   # topo revolto, jogado para trás
    for k in range(3):
        x = (i - 2) * 7
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[(i + k) % 3], (x, -11 + k * 11, 201), (9, 13, 9), 1.0, (-38 + u(-6, 6), x * 1.4 + u(-6, 6), 0), topo=(0.4, 0.5))
cx(h, "Cabelo", (0, 16, 172), (34, 7, 52), 1.6)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 17.4, 7, 178), (5, 18, 42), 1.2)
    cx(h, "Cabelo luz", (s * 18.4, -4.6, 172), (4.6, 7, 44), 0.8, (0, s * -5, 0), topo=(1, 1.3))
for i in range(6):                                                                   # cascata até o quadril, em mechas
    for j in range(4):
        x, z = (i - 2.5) * 8.4, 178 - j * 22
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra")[(i * 2 + j) % 4], (x * (1 + j * 0.05), 21.6 + (i % 2) * 1.8, z), (9.8, 6.4, 27), 0.8, (182, x * 0.18, 0), topo=(0.62, 0.8))

# lança com ponta de pedra e penas, nas costas
g = c.guardada((-30, 28, 150), (90, -38, 0), 90)
bastao(g, "Madeira", (0, 20, 0), (0, -84, 0), 3.4, 0.4)
for y in (-4, 4, -76):
    cx(g, "Tinta", (0, y, 0), (4.2, 2.6, 4.2), 0)
cx(g, "Couro", (0, -84, 0), (5, 8, 6), 0.6)
cx(g, "Pedra", (0, -96, 0), (2.4, 18, 11), 0.5)
cx(g, "Pedra luz", (0, -96, -4.8), (1.2, 17, 1.8), 0)
cx(g, "Pedra", (0, -108, 0), (2.2, 8, 7), 0.4)
cx(g, "Pedra luz", (0, -114, 0), (1.8, 5, 3), 0)
for k in (-1, 1):
    cx(g, "Pena", (k * 2, -76, 7), (1, 4, 12), 0, (18 * k, 0, 0), topo=(1, 0.5))
c.gerar()
