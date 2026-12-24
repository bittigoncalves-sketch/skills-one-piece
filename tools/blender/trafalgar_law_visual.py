# -*- coding: utf-8 -*-
"""
TRAFALGAR LAW, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_trafalgar_law_ref.glb (serve às três versões do jogo)

    blender -b -P tools/blender/trafalgar_law_visual.py

Conferido em https://daddyjim.com/one-piece/character/Trafalgar-D-Water-Law (texto): gorro de pele malhado, cabelo curto escuro, cavanhaque fino e
costeletas, moletom amarelo com o emblema do bando e mangas puxadas, jeans malhado, sapato marrom de bico, olhos amarelos, tatuagens nos braços, DEATH nos
dedos e cruz na mão, nodachi Kikoku. É a roupa de antes dos dois anos. Mangas e capuz pretos, brincos e a bainha de cruzes brancas: interpretação nossa.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import cabelo_curto, no_lado, perna  # noqa: E402

PALETA = {
    "Pele": "c99468", "Pele sombra": "9a6a46", "Pele luz": "dba87a", "Olho": "fffaea", "Íris": "e0a81e", "Pupila": "120d0a", "Olheira": "8a5a48", "Boca": "6d3a30", "Cabelo": "1c1b24", "Cabelo luz": "34323f",
    "Gorro": "f4f1e8", "Gorro sombra": "d2cdbf", "Mancha": "4a3a34", "Moletom": "f0c42c", "Moletom sombra": "c4991c", "Preto": "22212a", "Preto luz": "3a3845", "Emblema": "1a1922",
    "Jeans": "4a6da6", "Jeans sombra": "33507e", "Pinta": "24344f", "Sapato": "5a3622", "Sola": "24150d", "Tinta": "1b2130", "Ouro": ("e9b43a", 0.5, 0.33),
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "1d1c26", "Cruz": "f4f1ea", "Cordão": "b5303a", "Pelo": "efe9dc", "Pelo sombra": "cfc6b2",
}
ROSTO = ["....###....", "..#######..", ".###...###.", "##.#...#.##", "#..##.##..#", "##.......##", ".#.#####.#.", ".##.#.#.##.", "..#######..", "....###...."]
CRUZ = ["..#..", "..#..", "#####", "..#..", "..#.."]
c = Chefe("trafalgar_law", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Jeans", (0, 0, 98), (38, 23, 14), 1.0)
for s in (-1, 1):
    p = perna(c, q, s, "Jeans", "Jeans sombra", "Sapato", "Sola", 19, 13, 11.6)
    cx(p, "Sapato", (s * 11.6, -23, 5.4), (9, 7, 5), 0.6, topo=(0.7, 0.6))              # bico fino
    for x, z in ((-5, 88), (4, 80), (-3, 71), (6, 62), (-6, 55), (2, 46), (-4, 36), (5, 28)):
        cx(p, "Pinta", (s * 11.6 + x, -11.9, z), (4.6, 0.9, 4), 0)
        cx(p, "Pinta", (s * 11.6 - x, 12.0, z - 4), (4.6, 0.9, 4), 0)
        cx(p, "Pinta", (s * 22, x, z - 2), (1, 4.4, 4), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Moletom", (0, 0, 120), (39, 23, 34), 1.4)
cx(t, "Moletom", (0, 0, 143), (47, 25, 23), 1.6)
cx(t, "Moletom sombra", (0, 0, 104.6), (40.5, 24.5, 5), 0.6)
cx(t, "Pele", (0, 1, 160), (15, 15, 12), 1.0)
cx(t, "Preto", (0, -9, 156), (22, 8, 5), 0.8, (14, 0, 0))
cx(t, "Preto", (0, 13, 152), (31, 10, 17), 2.0, topo=(1, 1.2))                        # capuz caído
cx(t, "Preto luz", (0, 12.4, 161), (23, 8, 2), 0)
for s in (-1, 1):
    cx(t, "Preto", (s * 13, 1, 157), (13, 21, 7), 1.0, (0, s * 16, 0))
    bastao(t, "Gorro", (s * 4.6, -13.2, 153), (s * 5.2, -13.4, 141), 1.3, 0)
cx(t, "Moletom sombra", (0, -12.2, 114), (27, 2.4, 13), 0.7, topo=(0.75, 1))           # bolso
c.desenho(t, "Emblema", ROSTO, (0, -13.0, 131.6), 1.75, 1.0, nas_costas=False)        # o rosto sorrindo do bando
c.desenho(t, "Emblema", ROSTO, (0, 12.9, 128), 2.1, 1.0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 31, 0, 149), t)
    cx(b, "Preto", (s * 34.6, 0, 140), (16.5, 19.5, 27), 1.5, topo=(1.04, 1.04))
    cx(b, "Preto luz", (s * 34.8, 0, 124.6), (17.6, 20, 6), 0.8)
    cx(b, "Pele", (s * 34.8, 0, 107), (12, 14, 32), 1.0, topo=(1.12, 1.12))
    no_lado(c, b, "Tinta", ["#...#", ".#.#.", "#.#.#", ".#.#.", "#.#.#", ".#.#.", "#...#", "..#.."], 41.4, 0, 110, 2.1, s)
    m = c.mao(b, s, "Pele", (34.8, 94))
    no_lado(c, m, "Tinta", CRUZ, 41.4, 0, 85.4, 1.7, s)
    for k in range(4):                                                             # as letras nos dedos
        cx(m, "Tinta", (s * 40.8, -7.0 + k * 4.4, 78), (0.8, 2, 2.6), 0)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-7)
cabelo_curto(c, h, "Cabelo", "Cabelo luz", alto=1)
for s in (-1, 1):
    cx(h, "Olheira", (s * 7.2, -15.0, 179.6), (7.6, 0.9, 1.4), 0)
    cx(h, "Cabelo", (s * 14.6, -8.6, 175.6), (2.4, 5.6, 12), 0, topo=(1, 1.2))
    for z in (173.6, 176.4):
        cx(h, "Ouro", (s * 18.4, -0.6, z), (1.4, 1.8, 1.8), 0)
cx(h, "Boca", (1.4, -14.9, 170), (9, 1, 1.4), 0, (0, -9, 0))
cx(h, "Cabelo", (0, -14.6, 164.8), (6.4, 2.6, 4.6), 0.4, topo=(0.7, 1))
# gorro de pele malhado
cx(h, "Gorro", (0, 0.6, 195.6), (40, 38, 9), 2.4)
cx(h, "Gorro sombra", (0, 0.6, 190.8), (37, 35, 2.4), 0)
cx(h, "Gorro", (0, 1, 206), (36, 34, 15), 3.0, topo=(0.84, 0.84))
for x, y, z, g in ((-9, -18.4, 196, 0), (6, -18.4, 194.4, 0), (15, -18.2, 197.4, 0), (-6, 19.4, 195, 0), (9, 19.6, 197, 0)):
    cx(h, "Mancha", (x, y, z), (6, 1.4, 4.4), 0)
for x, y, z in ((-19.8, -7, 196), (-19.8, 8, 194.6), (19.8, -9, 195), (19.8, 7, 197)):
    cx(h, "Mancha", (x, y, z), (1.4, 6, 4.4), 0)
for x, y in ((-8, -7), (6, -10), (10, 5), (-3, 7), (-12, 8)):
    cx(h, "Mancha", (x, y, 213.4), (6, 5.4, 1.2), 0)
for x, y, z in ((-9, -16.4, 205), (8, -16.2, 206), (-2, 17.6, 205)):
    cx(h, "Mancha", (x, y, z), (6, 1.8, 5), 0, (8 if y < 0 else -8, 0, 0))
for x, y, z in ((-16.8, 2, 205), (17, -3, 206)):
    cx(h, "Mancha", (x, y, z), (1.8, 6, 5), 0, (0, -8 if x > 0 else 8, 0))

# Kikoku: nodachi nas costas; a bainha fica, a lâmina vai para a mão
ONDE, GIRO = Vector((-29, 23.4, 172)), (90, -31, 0)
g = c.guardada(ONDE, GIRO, 90)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 13, ONDE + v * 130, 6.4, 0.7)
for k in range(5):
    e = ONDE + v * (28 + k * 21) + Vector((0, 3.4, 0))
    bastao(t, "Cruz", e - v * 4.2, e + v * 4.2, 1.6, 0)
    w = Vector((v.z, 0, -v.x))
    bastao(t, "Cruz", e - w * 2.8, e + w * 2.8, 1.6, 0)
bastao(t, "Cordão", ONDE + v * 34, ONDE + v * 38, 7.2, 0.5)
bastao(t, "Cordão", (-22, 13, 152), (14, 13, 106), 3.4, 0)
bastao(t, "Cordão", (-22, -13.6, 152), (18, -13.6, 107), 3.4, 0)
bastao(g, "Cordão", (0, 20, 0), (0, -8, 0), 4.4, 0.6)
for k in range(5):
    cx(g, "Cruz", (0, 17 - k * 5.4, 0), (4.9, 1.6, 4.9), 0)
cx(g, "Bainha", (0, 21, 0), (5.4, 3, 5.4), 0.6)
cx(g, "Pelo", (0, -9.6, 0), (9.5, 5, 9.5), 1.2)                                      # guarda forrada de pelo
cx(g, "Pelo sombra", (0, -12.4, 0), (7.6, 1.6, 7.6), 0)
cx(g, "Aço", (0, -68, 0), (1.7, 112, 4.2), 0.4)
cx(g, "Aço luz", (0, -68, -2.0), (0.8, 111, 1.0), 0)
c.gerar()
