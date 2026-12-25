# -*- coding: utf-8 -*-
"""
SENTOMARU, o homem de guarda mais fechada do mundo, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_sentomaru_ref.glb (2,3 m, a ficha)

    blender -b -P tools/blender/sentomaru_visual.py

Conferido em https://daddyjim.com/one-piece/character/Sentomaru (texto): corpo de lutador de sumô, pele clara, cicatriz comprida do olho esquerdo até o canto da
boca, avental marrom com o kanji de céu (天), corda grossa vermelha e branca de yokozuna na cintura, bandagens no punho direito e nos cotovelos, kanji de
batalha (戦) no ombro esquerdo, machado de dois gumes quase da altura dele. É o de antes dos dois anos (com bandagem e sem casaco da Marinha).
Interpretação nossa: cabelo preto em franja reta com coque, calça e sandálias. O machado vai atravessado nas costas, um pouco menor que na obra.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import no_lado, pe_descalco, redondo  # noqa: E402

PALETA = {
    "Pele": "f0c8a4", "Pele sombra": "c39470", "Pele luz": "fadabb", "Olho": "fffaf0", "Íris": "2a2020", "Pupila": "100c0c", "Boca": "7a3a34", "Cicatriz": "a8503e",
    "Cabelo": "1f1d26", "Cabelo luz": "3a3745", "Avental": "7a4a2a", "Avental luz": "9a653d", "Avental sombra": "57331b", "Letra": "f6f0e0",
    "Corda": "f5f1e8", "Corda vermelha": "cc2f30", "Bandagem": "ece6d8", "Bandagem sombra": "c9c0ac", "Tinta": "1b1a24",
    "Calça": "33466e", "Calça sombra": "22304e", "Tira": "b83a30", "Sola": "4a301c", "Madeira": "8a5630", "Couro": "4e2f1c",
    "Aço": ("a9b3c1", 0.65, 0.3), "Aço luz": ("edf2f8", 0.55, 0.2), "Aço escuro": ("59626f", 0.55, 0.42), "Ouro": ("e9b43a", 0.5, 0.33),
}
TEN = [".#######.", "....#....", "....#....", "#########", "....#....", "...#.#...", "..#...#..", ".#.....#.", "#.......#"]
SEN = ["#.#.#..#...", "#.#.#..#.#.", "#####..#..#", "#.#.#.#####", "#####..#...", "..#....#.#.", "#####..#.#.", "..#....##..", "..#...#.#.#", ".....#...##"]
c = Chefe("sentomaru", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 86))
redondo(c, q, "Calça", 87, 16, 36, 27)
for k in range(16):                                                                  # corda de yokozuna: gomos torcidos em volta da cintura
    import math
    a = math.radians(k * 22.5)
    x, y = 38 * math.copysign(abs(math.cos(a)) ** 0.7, math.cos(a)), 30 * math.copysign(abs(math.sin(a)) ** 0.7, math.sin(a))
    cx(q, "Corda" if k % 2 else "Corda vermelha", (x, y, 98), (13, 13, 13), 2.6, (18, 24, k * 22.5))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 17, 0, 86), q)
    cx(p, "Calça", (s * 17.6, 0, 66), (34.6, 42, 40), 2.4, topo=(1.0, 1.08))
    cx(p, "Calça", (s * 17.6, 0, 36), (32, 38, 21), 1.8)
    cx(p, "Calça sombra", (s * 17.6, 0, 26.6), (33.4, 39.4, 3.6), 0.6)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 17.6 + k * 8, -21.2, 64), (1.6, 1.2, 28), 0, (0, k * 5, 0))
    cx(p, "Pele", (s * 17.6, 0.6, 18), (20, 22, 17), 1.4)
    pe_descalco(c, p, s, "Pele", "Pele luz", "Tira", "Sola", 17.6)

t = c.grupo("Tronco", (0, 0, 100))
for z, alt, w, d in ((110, 13, 41, 32), (123, 14, 43, 34), (136, 13, 42, 32), (147, 10, 39, 27), (154, 6, 32, 21)):
    redondo(c, t, "Pele", z, alt, w, d)
cx(t, "Pele", (0, 1, 158), (34, 28, 9), 1.8)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 17, -31.4, 141), (21, 4, 13), 1.6)
    cx(t, "Pele sombra", (s * 17, -33.0, 134.6), (18, 1.6, 1.6), 0)
# avental: peitilho com 天, laterais e alças atrás do pescoço
cx(t, "Avental", (0, -34.2, 122), (47, 3.4, 45), 1.0, topo=(0.8, 1))
cx(t, "Avental luz", (0, -34.6, 145.4), (39, 3.6, 3), 0.5)
cx(t, "Avental sombra", (0, -34.8, 101.4), (48, 3.4, 3), 0.4)
c.desenho(t, "Letra", TEN, (0, -36.4, 123), 3.0, 1.4, nas_costas=False)
cx(q, "Avental", (0, -36.4, 82), (42, 3, 30), 0.8, (-3, 0, 0))
cx(q, "Avental luz", (0, -37.4, 69), (43, 3.2, 3), 0.4)
for s in (-1, 1):
    bastao(t, "Avental", (s * 17, -34, 145), (s * 13, -14, 162), 4.4, 0.4)
    bastao(t, "Avental", (s * 13, -14, 161.4), (s * 10, 14, 161.4), 4.4, 0.4)
    bastao(t, "Avental sombra", (s * 24, -33, 112), (s * 41, -14, 110), 4, 0.4)
    bastao(t, "Avental sombra", (s * 43.4, -14, 110), (s * 42, 15, 110), 4, 0.4)
cx(t, "Avental", (0, 34.6, 110), (56, 2.6, 5), 0.4)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 43, 0, 146), t)
    cx(b, "Pele", (s * 50, 0, 139), (26, 30, 29), 3.2)
    cx(b, "Pele", (s * 51, 0, 109), (22, 25, 28), 2.0)
    if s == 1:
        no_lado(c, b, "Tinta", SEN, 63.2, 0, 140, 1.7, 1)
    for k in range(3):                                                               # bandagem no cotovelo
        z = 117 + k * 4.6
        cx(b, "Bandagem" if k % 2 == 0 else "Bandagem sombra", (s * 51, 0, z), (24.6, 27.6, 4.8), 0.6, (0, (k - 1) * 3, 0))
    m = c.grupo("Mão", (s * 51, 0, 95), b)
    cor = "Bandagem" if s < 0 else "Pele"                                              # punho direito enfaixado
    cx(m, cor, (s * 51, -0.5, 86), (20, 25, 18), 1.8)
    for k in range(4):
        cx(m, cor, (s * 51, -9.8 + k * 6.3, 72.6), (17, 5.8, 11), 1.0)
    cx(m, "Pele", (s * 40, -9, 82), (6.4, 8, 15), 1.1, (0, s * -10, 0))
    if s < 0:
        for z in (80, 86, 92):
            cx(m, "Bandagem sombra", (-51, -0.5, z), (20.8, 25.8, 1.4), 0, (0, 5, 0))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 180), (36, 32, 31), 2.6)
cx(h, "Pele", (0, -1.6, 167.6), (39, 33, 12), 2.8)                                        # bochechas caídas
cx(h, "Pele luz", (0, -17.8, 178), (8, 5, 7), 1.4)
cx(h, "Boca", (0, -18.2, 169.6), (11, 1.2, 1.8), 0)
cx(h, "Pele sombra", (0, -18.0, 166.6), (7, 1.2, 1.2), 0)
for s in (-1, 1):
    cx(h, "Pele", (s * 19, 2, 179), (3.6, 7, 10), 0.8)
    cx(h, "Olho", (s * 8.6, -16.4, 183.4), (9, 1.4, 4.4), 0)
    cx(h, "Íris", (s * 7.8, -17.1, 183.4), (3.6, 0.9, 4.2), 0)
    cx(h, "Pele sombra", (s * 8.8, -17, 186.2), (11, 2.4, 1.8), 0, (0, s * -10, 0))
    cx(h, "Cabelo", (s * 9, -17.2, 189.4), (11, 2.4, 2.8), 0.4, (0, s * -15, 0))
    cx(h, "Boca", (s * 6, -18.0, 168.8), (2.4, 1.2, 1.6), 0, (0, s * 34, 0))
    cx(h, "Cabelo", (s * 18.4, 5, 183), (4, 23, 27), 1.0)
    cx(h, "Cabelo luz", (s * 18.6, -9.4, 181), (3.4, 6, 20), 0.6)
bastao(h, "Cicatriz", (11.6, -17.4, 180.6), (8.4, -18.6, 170.4), 1.5, 0)
for k in range(3):
    cx(h, "Cicatriz", (10.8 - k * 1.0, -18.4, 178 - k * 3), (4.6, 0.9, 1), 0, (0, 14, 0))
cx(h, "Cabelo", (0, 1, 197.6), (38, 34, 6), 1.6)
cx(h, "Cabelo", (0, 16.4, 181), (37, 5, 32), 1.2)
cx(h, "Cabelo", (0, -16.4, 194.4), (35, 3.4, 6), 0.7)                                    # franja reta
cx(h, "Corda vermelha", (0, 3, 201.6), (12, 12, 4), 0.6)
cx(h, "Cabelo", (0, 3, 207), (15, 15, 9), 2.2)
cx(h, "Cabelo luz", (0, 3, 212), (10, 10, 3), 0.8)

# machado de dois gumes atravessado nas costas
g = c.guardada((-41, 47, 142), (90, -42, 0), 90)
bastao(g, "Madeira", (0, 22, 0), (0, -92, 0), 5, 0.6)
for y in (12, 4, -4, -12):
    cx(g, "Couro", (0, y, 0), (5.8, 4, 5.8), 0.4)
cx(g, "Ouro", (0, 23, 0), (7, 5, 7), 1.0)
cx(g, "Aço escuro", (0, -78, 0), (8, 20, 11), 1.0)
for s in (-1, 1):
    cx(g, "Aço", (0, -78, s * 13), (4, 22, 16), 0.6, (0, 0 if s > 0 else 180, 0), topo=(0.6, 1.5))
    cx(g, "Aço luz", (0, -78, s * 23), (2, 36, 5), 0.3, (0, 0 if s > 0 else 180, 0), topo=(0.4, 1.12))
    cx(g, "Ouro", (0, -78, s * 7.6), (8.6, 8, 2.4), 0)
cx(g, "Aço escuro", (0, -94, 0), (4, 8, 4), 0.4)
c.gerar(altura=2.3)
