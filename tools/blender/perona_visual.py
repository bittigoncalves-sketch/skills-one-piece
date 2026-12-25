# -*- coding: utf-8 -*-
"""
PERONA, a Princesa Fantasma, dois anos depois (é a ficha do jogo), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_perona_ref.glb

    blender -b -P tools/blender/perona_visual.py

Conferido em https://daddyjim.com/one-piece/character/Perona (texto): olhos pretos, grandes e redondos, com cílios de baixo irregulares; cabelo rosa até a
cintura, agora em vários cachos em espiral; vestido preto comprido com babados lavanda, sapato vermelho de salto, cartola larga enfeitada de flores, morcego
rosa tatuado no braço esquerdo.
Interpretação nossa: o corpete ganhou gola alta e mangas (na obra não tem alças), a saia fechada em duas metades (andar sem a perna atravessar o pano) e as cores
das flores. O morcego fica no antebraço, abaixo da manga.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import espiral, miolo_da_saia, no_lado, olhos_grandes, saia_na_perna  # noqa: E402

PALETA = {
    "Pele": "f8dccb", "Pele sombra": "dcae9c", "Corado": "f3a9ad", "Olho": "fffaf6", "Íris": "2a2030", "Pupila": "0d090f", "Boca": "b8405c",
    "Cabelo": "f28fb8", "Cabelo luz": "ffb8d4", "Cabelo sombra": "cf6a98", "Preto": "23202b", "Preto luz": "3c3748", "Lavanda": "c9b2ea", "Lavanda luz": "e2d4f7", "Lavanda sombra": "9f86c8",
    "Vermelho": "c92a3a", "Sola": "5f1420", "Flor": "f7f0f4", "Flor rosa": "f06a9c", "Miolo": "f2c23c", "Folha": "4c8f5a", "Morcego": "e0568f",
}
MORCEGO = ["#.......#", "##.#.#.##", "#########", ".#######.", "..#.#.#.."]
c = Chefe("perona", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Preto", (0, 0, 98), (32, 22, 14), 1.4)
cx(q, "Vermelho", (0, 0, 105), (29.5, 20.5, 4), 0.6)
miolo_da_saia(c, q, "Preto", 95, 22, 22, 22)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 9, 0, 95), q)
    saia_na_perna(c, p, s, "Preto", "Lavanda", 97, 13, 17, 23, 1.62)
    for z, w, d in ((26, 26.6, 36), (17, 28, 38)):                                       # babados em camadas
        cx(p, "Lavanda luz" if z == 26 else "Lavanda sombra", (s * w / 2, 0, z), (w + 0.6, d, 2.6), 0)
    for k in range(5):
        cx(p, "Lavanda", (s * (3 + k * 5.4), -19.2, 14), (4.4, 2, 6.4), 0, (8, 0, 0))
        cx(p, "Lavanda", (s * (3 + k * 5.4), 19.2, 14), (4.4, 2, 6.4), 0, (-8, 0, 0))
    bastao(p, "Preto luz", (s * 12, -13.2, 88), (s * 17, -16.8, 32), 1.4, 0)
    cx(p, "Pele", (s * 11, 0, 11), (9.5, 11, 10), 0.6)
    cx(p, "Vermelho", (s * 11, -6, 5.6), (12.5, 23, 7), 1.2, topo=(0.8, 0.66), desl=(0, 3))
    cx(p, "Vermelho", (s * 11, 5.4, 3), (6, 5, 6), 0)
    cx(p, "Sola", (s * 11, -8, 1), (12.6, 19, 2), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Preto", (0, 0, 116), (29, 19.5, 26), 1.4, topo=(1.14, 1.06))
cx(t, "Preto", (0, 0, 141), (39, 23, 27), 2.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (12.5, 12.5, 12), 0.9)
cx(t, "Preto", (0, 1, 156.4), (17, 17, 5), 0.7)                                         # gola alta
cx(t, "Lavanda", (0, 1, 159.4), (18.4, 18.4, 2.4), 0)
for z in (112, 118, 124, 130):                                                      # cadarço do corpete
    for s in (-1, 1):
        bastao(t, "Lavanda", (s * -3, -11.6, z - 2), (s * 3, -11.6, z + 3), 1.1, 0)
for k in range(7):                                                                  # babado do decote ao ombro
    x = (k - 3) * 6
    cx(t, "Lavanda luz" if k % 2 else "Lavanda", (x, -12.2, 147 + abs(k - 3) * 1.1), (6.6, 3, 6), 0.5, (-8, 0, 0))
    cx(t, "Lavanda luz" if k % 2 else "Lavanda", (x, 11.6, 147 + abs(k - 3) * 1.1), (6.6, 3, 6), 0.5, (8, 0, 0))
cx(t, "Vermelho", (0, -13.4, 151), (6.6, 2.6, 5), 0.6)
for s in (-1, 1):
    cx(t, "Vermelho", (s * 5.4, -13.2, 151.4), (6, 2.2, 6.4), 0.5, (0, s * -14, 0), topo=(1, 1))
    b = c.grupo("Braço", (s * 22, 0, 149), t)
    cx(b, "Preto", (s * 26.6, 0, 145), (15, 18, 15), 2.6)                                 # manga bufante
    cx(b, "Preto", (s * 27, 0, 131), (11, 13, 18), 1.0)
    cx(b, "Lavanda", (s * 27, 0, 122), (13.4, 15.4, 3.4), 0.6)
    cx(b, "Pele", (s * 27, 0, 107), (9.4, 11, 30), 0.9, topo=(1.08, 1.08))
    if s == 1:
        no_lado(c, b, "Morcego", MORCEGO, 32.0, 0, 109, 1.2, 1)
    cx(b, "Preto", (s * 27, 0, 95.6), (11, 12.6, 4), 0.5)
    c.mao(b, s, "Pele", (27, 95))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=0)
olhos_grandes(c, h, "Íris", "Pupila", 181.6)
for s in (-1, 1):
    for k in range(3):                                                               # cílios de baixo, riscados
        cx(h, "Pupila", (s * (4.4 + k * 3.2), -16.0, 176.8 - (k % 2)), (0.9, 0.9, 2.6), 0, (0, s * -12, 0))
    cx(h, "Corado", (s * 11, -15.0, 174.6), (5, 0.9, 2.4), 0)
    cx(h, "Cabelo sombra", (s * 7.6, -15.4, 189.4), (7, 1.4, 1.3), 0, (0, s * 10, 0))
cx(h, "Boca", (0, -15.0, 170.6), (6, 1.1, 1.8), 0)
cx(h, "Boca", (0, -15.2, 169.4), (3.6, 1.1, 1.4), 0)
cx(h, "Cabelo", (0, 1.4, 196), (32.6, 30, 5), 1.2)
cx(h, "Cabelo", (0, 14.6, 180), (32, 5.4, 34), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 16.6, 5, 182), (3.8, 19, 28), 1.0)
    cx(h, "Cabelo luz", (s * 16.4, -10.6, 181), (3.4, 6, 27), 0.8, (0, s * 3, 0), topo=(1.2, 1.2))
    for k in range(3):
        cx(h, ("Cabelo luz", "Cabelo")[k % 2], (s * (2.6 + k * 4.9), -16.4, 193 - k * 0.6), (5.4, 3.2, 8 + k * 2), 0.6, (180, s * (6 - k * 3), 0), topo=(0.5, 0.7))
    espiral(c, h, ["Cabelo", "Cabelo luz"], s * 22, -2, 176, 116, 11, 5)
    espiral(c, h, ["Cabelo luz", "Cabelo sombra"], s * 21, 13, 180, 108, 12, 5)
    espiral(c, h, ["Cabelo", "Cabelo luz"], s * 8, 19, 172, 104, 12, 5)
# cartola larga com flores
A = (-4, 0, 0)
for tam in ((52, 32), (47, 42), (42, 47), (32, 52)):
    cx(h, "Preto", (0, 1, 199.6), (tam[0], tam[1], 2.6), 0.5, A)
cx(h, "Vermelho", (0, 1.4, 203), (31, 31, 5), 0.6, A)
cx(h, "Preto", (0, 2, 213), (30, 30, 17), 1.2, A, topo=(1.12, 1.12))
cx(h, "Preto luz", (0, 2.6, 221.8), (34.4, 34.4, 2), 0.6, A)
for x, z, cor, r in ((-11, 205, "Flor", 7), (-3.6, 207, "Flor rosa", 8), (4.8, 205, "Flor", 7), (-7, 211.6, "Flor rosa", 5.4), (11.4, 206.4, "Flor rosa", 5.6)):
    cx(h, cor, (x, -16.4, z), (r, 2.6, r * 0.5), 0)
    cx(h, cor, (x, -16.4, z), (r * 0.5, 2.6, r), 0)
    cx(h, "Miolo", (x, -18, z), (2.2, 0.9, 2.2), 0)
    cx(h, "Folha", (x + r * 0.55, -15.8, z - 2.8), (4, 1.4, 2), 0, (0, 30, 0))
c.gerar("f")
