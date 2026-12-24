# -*- coding: utf-8 -*-
"""
MISS GOLDENWEEK (Marianne), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_ms_goldenweek_ref.glb

    blender -b -P tools/blender/ms_goldenweek_visual.py

Conferido em https://daddyjim.com/one-piece/character/Marianne (texto): baixinha (1,45 m), olhos grandes, rodelas de blush, duas tranças ruivo-escuras, chapéu
rosa de aba larga com faixa verde, camiseta azul-escura com GOLDEN em rosa, por cima uma camisa azul-céu de nuvens, saia-jardineira bordô de peitilho dobrado
para baixo, meias listradas de azul, sapatos vermelhos grandes de punho e sola brancos. Luta com tinta (Colors Trap).
Interpretação nossa: a paleta na mão esquerda e o pincel na direita (não saem da mão), o comprimento da saia e o coque das tranças. O porte 0,80 do jogo a
deixa menor que os outros, como na obra; a ficha é a comum de 1,8 m.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import miolo_da_saia, olhos_grandes, saia_na_perna  # noqa: E402

PALETA = {
    "Pele": "f9d3b4", "Pele sombra": "d9a583", "Corado": "f08a80", "Olho": "fffaf2", "Íris": "5a3222", "Pupila": "1c100c", "Boca": "9c4038",
    "Cabelo": "8e2f2a", "Cabelo luz": "b4463a", "Cabelo sombra": "67201f", "Chapéu": "f295b8", "Chapéu luz": "fbbcd2", "Chapéu sombra": "cf6d95", "Verde": "4ca860",
    "Camiseta": "263a72", "Letra": "f48ab8", "Camisa": "8cc9ee", "Camisa sombra": "68a8d2", "Nuvem": "fbfdff", "Bordô": "7f2638", "Bordô luz": "a03a4c", "Bordô sombra": "5c1927",
    "Meia": "f4f6fa", "Lista": "4a7fc8", "Sapato": "cf3230", "Branco": "f8f4ec", "Madeira": "b98148", "Madeira luz": "dcab6e", "Metal": ("c6ccd6", 0.55, 0.35),
    "Tinta amarela": "f6cb35", "Tinta vermelha": "dd3a34", "Tinta azul": "3978d2", "Tinta verde": "46a657",
}
GOLDEN = [".##..##..#...##..###.#..#", "#...#..#.#...#.#.#...##.#", "#.#.#..#.#...#.#.##..#.##", "#.#.#..#.#...#.#.#...#..#", ".##..##..###.##..###.#..#"]
c = Chefe("ms_goldenweek", PALETA)
cx, bastao = c.caixa, c.bastao


def nuvem(g, x, y, z, s=1.0, eixo="y"):
    for dx, dz, w, a in ((0, 0, 8, 2.6), (-0.6, 2, 4.6, 2.4)):
        cx(g, "Nuvem", (x + dx * s, y, z + dz * s) if eixo == "y" else (x, y + dx * s, z + dz * s), (w * s, 1, a * s) if eixo == "y" else (1, w * s, a * s), 0)


q = c.grupo("Quadril", (0, 0, 84))
cx(q, "Bordô", (0, 0, 86), (34, 24, 13), 1.4)
cx(q, "Bordô luz", (0, 0, 92.4), (35, 25, 3), 0.5)
miolo_da_saia(c, q, "Bordô sombra", 84, 48, 20, 20)
cx(q, "Bordô luz", (0, -13.2, 82), (21, 2.4, 17), 0.7)                                    # peitilho dobrado para baixo
cx(q, "Bordô sombra", (0, -14.6, 81), (12, 1, 8), 0)
for s in (-1, 1):
    cx(q, "Tinta amarela", (s * 7.6, -14.8, 76.4), (3.4, 1, 3.4), 0)
    p = c.grupo("Coxa", (s * 9, 0, 82), q)
    saia_na_perna(c, p, s, "Bordô", "Bordô luz", 86, 47, 18, 25, 1.3, meio=44)
    cx(p, "Meia", (s * 10.6, 0, 40), (12.6, 14, 16), 0.8)
    cx(p, "Meia", (s * 10.6, 0, 23), (12.6, 14, 18), 0.8)
    for z in (18, 25, 32, 41, 46):
        cx(p, "Lista", (s * 10.6, 0, z), (13.4, 14.8, 3), 0)
    cx(p, "Branco", (s * 10.6, 0, 14.4), (17.5, 19, 5), 1.0)
    cx(p, "Sapato", (s * 10.6, -4.5, 7.6), (20, 31, 11), 2.2, topo=(0.86, 0.78), desl=(0, 2.4))
    cx(p, "Sapato", (s * 10.6, -14, 7.6), (18.6, 13, 9), 2.0)
    cx(p, "Branco", (s * 10.6, -5, 1.7), (21, 33, 3.4), 0.5)

t = c.grupo("Tronco", (0, 0, 92))
cx(t, "Camiseta", (0, 0, 108), (31, 21, 32), 1.6)
cx(t, "Camiseta", (0, 0, 130), (35, 21.5, 18), 1.8)
c.desenho(t, "Letra", GOLDEN, (0, -11.4, 121), 0.84, 1.0, nas_costas=False)
cx(t, "Pele", (0, 0.6, 143), (12, 12, 12), 0.9)
cx(t, "Camisa sombra", (0, -7, 138), (17, 8, 3), 0.4)
for s in (-1, 1):
    cx(t, "Camisa", (s * 15.4, -9.6, 116), (9.4, 5.4, 47), 0.9)
    cx(t, "Camisa", (s * 18.4, 0.4, 116), (4.4, 23.4, 47), 0.9)
    cx(t, "Camisa", (s * 13, 0, 139), (15, 22, 4.6), 0.9, (0, s * 13, 0))
    cx(t, "Camisa sombra", (s * 9.6, -10.6, 136.6), (8, 4, 7), 0.6, (0, s * 32, 0))         # colarinho
    nuvem(t, s * 15.4, -12.8, 126)
    nuvem(t, s * 15.8, -12.8, 104, 0.9)
cx(t, "Camisa", (0, 11.4, 116), (38, 4.4, 47), 0.9)
for x, z in ((-10, 128), (8, 121), (-6, 109), (11, 103)):
    nuvem(t, x, 14, z, 1.2)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 21, 0, 134), t)
    cx(b, "Camisa", (s * 24.6, 0, 127), (13.6, 16, 23), 1.4, topo=(1.04, 1.04))
    cx(b, "Camisa", (s * 25, 0, 105), (13, 15, 21), 1.0)
    cx(b, "Camisa sombra", (s * 25, 0, 95.4), (14.2, 16.2, 3.6), 0.5)
    nuvem(b, s * 31.6, 1, 124, 1.0, "x")
    nuvem(b, s * 31.8, -1, 106, 0.9, "x")
    m = c.grupo("Mão", (s * 25, 0, 92), b)
    cx(m, "Pele", (s * 25, -0.6, 85), (11, 14, 13), 1.2)
    cx(m, "Pele sombra", (s * 25, -7.8, 82), (9.4, 1, 1.2), 0)
    cx(m, "Pele", (s * 19, -5.4, 86), (3.8, 4.6, 8), 0.6)
    if s < 0:                                                                      # pincel
        bastao(m, "Madeira", (-25, 13, 80), (-25, -24, 85), 2.8, 0.3)
        bastao(m, "Metal", (-25, -23, 84.8), (-25, -28, 85.5), 3.8, 0.3)
        bastao(m, "Branco", (-25, -28, 85.5), (-25, -33, 86.2), 4.2, 0.5)
        bastao(m, "Tinta amarela", (-25, -32, 86.1), (-25, -38, 86.9), 3.2, 0.5)
    else:                                                                         # paleta deitada sobre a mão
        cx(m, "Madeira luz", (25, -17, 90), (21, 27, 2), 0.6)
        cx(m, "Madeira luz", (25, -17, 90), (27, 18, 2), 0.6)
        for x, y, cor in ((17, -13, "Tinta amarela"), (18, -21, "Tinta vermelha"), (25, -27, "Tinta azul"), (33, -22, "Tinta verde"), (34, -14, "Letra")):
            cx(m, cor, (x, y, 91.8), (5, 5, 2.2), 0.7)

h = c.grupo("Cabeça", (0, 0, 146), t)
cx(h, "Pele", (0, 0, 167), (36, 32, 33), 3.0)
cx(h, "Pele", (0, -0.8, 151), (28, 27, 5), 1.4)
cx(h, "Pele sombra", (0, -16.6, 161.6), (3, 1.6, 2.4), 0)
for s in (-1, 1):                                                                  # olhar parado, blush redondo
    cx(h, "Pele", (s * 18.8, 1.5, 164), (3.4, 6, 8), 0.8)
    cx(h, "Olho", (s * 8.6, -16.2, 167.4), (9.6, 1.2, 9), 0)
    cx(h, "Íris", (s * 8.0, -16.8, 167.2), (6.6, 1, 8), 0)
    cx(h, "Pupila", (s * 8.0, -17.3, 167), (3.8, 0.8, 5), 0)
    cx(h, "Olho", (s * 8.0 - 1.8, -17.7, 169.4), (2, 0.6, 2), 0)
    cx(h, "Pupila", (s * 8.8, -16.8, 172), (11, 1.8, 1.8), 0)
    cx(h, "Corado", (s * 12.6, -16.2, 159.4), (7.4, 1, 3.4), 0)
    cx(h, "Corado", (s * 12.6, -16.2, 159.4), (4.6, 1, 5.4), 0)
cx(h, "Boca", (0, -16.2, 155.6), (5, 1, 1.3), 0)
cx(h, "Cabelo", (0, 2, 183), (38.6, 33, 7), 1.4)
cx(h, "Cabelo", (0, 15.4, 166), (38, 5.4, 34), 1.4)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 18.8, 6, 170), (4, 18, 28), 1.0)
    cx(h, "Cabelo luz", (s * 18.6, -11, 170), (4, 7, 25), 0.8, topo=(1.1, 1.3))
    for k in range(5):                                                               # trança: contas que afinam
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * (22.4 + k * 0.5), 5, 152 - k * 8), (9.4 - k * 0.7, 9.4 - k * 0.7, 8.4), 1.4, (0, 0, 45 if k % 2 else 0))
    cx(h, "Verde", (s * 24.6, 5, 113.4), (7.4, 7.4, 3.6), 0.6)
    cx(h, "Cabelo sombra", (s * 24.8, 5, 107.6), (6.4, 6.4, 8), 0.5, (180, 0, 0), topo=(0.5, 0.5))
for i in range(5):
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], ((i - 2) * 6.6, -17, 179.4), (7, 3.6, 9 - abs(i - 2)), 0.6, (180, (i - 2) * -3, 0), topo=(0.55, 0.7))
for tam in ((64, 38), (58, 50), (50, 58), (38, 64)):                                       # chapéu rosa
    cx(h, "Chapéu", (0, 0, 185.6), (tam[0], tam[1], 3), 0.7, (-3, 0, 0))
for s in (-1, 1):
    cx(h, "Chapéu sombra", (s * 31, 0, 185), (3, 38, 4.4), 0.5)
    cx(h, "Chapéu sombra", (0, s * 31, 185 - s * 1.6), (38, 3, 4.4), 0.5)
cx(h, "Verde", (0, 0.6, 189.4), (39, 37, 5.4), 0.9, (-3, 0, 0))
cx(h, "Chapéu", (0, 1, 195.6), (37, 35, 8), 1.8, (-3, 0, 0), topo=(0.92, 0.92))
cx(h, "Chapéu luz", (0, 1.4, 200.4), (28, 27, 3.4), 1.0, (-3, 0, 0))
c.gerar("f")
