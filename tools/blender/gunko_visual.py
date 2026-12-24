# -*- coding: utf-8 -*-
"""
GUNKO, dos Cavaleiros Sagrados, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_gunko_ref.glb

    blender -b -P tools/blender/gunko_visual.py

Conferido em https://daddyjim.com/one-piece/character/Manmayer-Gunko (texto): altura comum, cabelo azul que parece curto por ficar sob o boné, um olho ciano e o outro
vermelho, faixas nos dois joelhos e na metade de baixo do rosto, boné preto de jornaleiro com óculos dourados, jaqueta preta trespassada de mangas que passam muito das
mãos, capa rosa, botas com peças cilíndricas no alto.
Interpretação nossa: calça escura justa e saia curta por cima dela (a fonte não cita a parte de baixo), olho ciano no lado direito, capa até a coxa, setas claras na capa
(o poder dela). Nas mangas compridas, a mão fica escondida.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import olhos_grandes, perna  # noqa: E402

PALETA = {
    "Pele": "f4d2b8", "Pele sombra": "cba084", "Olho": "fffaf4", "Ciano": "38c6dc", "Vermelho": "d8303c", "Pupila": "14121a", "Cabelo": "3a5cae", "Cabelo luz": "5f84d6", "Cabelo sombra": "283f7c",
    "Faixa": "f1ece0", "Faixa sombra": "c9c2b2", "Preto": "26242d", "Preto luz": "413e4b", "Preto sombra": "17161c", "Rosa": "ee86ac", "Rosa luz": "fbb0ca", "Rosa sombra": "c45f86",
    "Ouro": ("efb93a", 0.55, 0.3), "Lente": ("3a2c18", 0.2, 0.2), "Lente luz": "ffe6a8", "Calça": "34323f", "Bota": "2b2730", "Cilindro": ("a8aebb", 0.6, 0.35), "Sola": "0f0e12",
}
SETA = ["...#...", "..###..", ".#####.", "#######", "..###..", "..###..", "..###.."]
c = Chefe("gunko", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Preto", (0, 0, 97), (33, 22, 15), 1.2)
cx(q, "Ouro", (0, 0, 104.6), (33.6, 22.6, 2.4), 0)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Preto sombra", None, None, 16, 44, 9.4)
    cx(p, "Preto", (s * 9.4, 0, 84), (18.6, 25, 22), 1.0, topo=(0.92, 0.92))                   # saia curta por cima da calça
    cx(p, "Rosa", (s * 9.4, 0, 73.6), (19.4, 25.8, 2.4), 0)
    for k, z in enumerate((47, 51, 55, 59)):
        cx(p, "Faixa" if k % 2 else "Faixa sombra", (s * 9.4, 0, z), (17.4, 23.4, 4), 0.6, (0, (-1) ** k * 4, 0))
    cx(p, "Bota", (s * 9.4, 0, 23), (14.6, 17.6, 32), 1.0, topo=(1.08, 1.06))
    for a in range(5):                                                               # cilindros no alto da bota
        for lado in (-1, 1):
            cx(p, "Cilindro", (s * 9.4 + (a - 2) * 3.9, lado * 9.8, 36), (3.2, 3.6, 10), 1.0)
    for lado in (-1, 1):
        cx(p, "Cilindro", (s * 9.4 + lado * 9, 0, 36), (3.4, 5, 10), 1.0)
    cx(p, "Bota", (s * 9.4, -7, 6.4), (14.4, 26, 9), 1.3, topo=(0.84, 0.7), desl=(0, 3))
    cx(p, "Sola", (s * 9.4, -5, 1.4), (15.4, 32, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Preto", (0, 0, 118), (30, 20, 28), 1.4, topo=(1.16, 1.08))
cx(t, "Preto", (0, 0, 142), (39, 23.4, 26), 2.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (12.4, 13, 12), 0.9)
cx(t, "Preto luz", (0, -1, 158), (20, 19, 7), 1.0)
cx(t, "Preto sombra", (6.4, -12.2, 130), (1.4, 1.2, 46), 0)
for s in (-1, 1):
    for z in (112, 122, 132, 142):
        cx(t, "Ouro", (s * 6.4 - 2, -12.0, z), (3, 1.6, 3), 0.5)
    cx(t, "Preto luz", (s * 11, -11.8, 150), (7, 2.6, 13), 0.7, (0, s * 24, 0))
    cx(t, "Rosa", (s * 17, 1, 157), (22, 27, 5), 1.0, (0, s * 13, 0))                          # capa rosa
    cx(t, "Rosa luz", (s * 12, -2, 161), (5, 20, 7), 0.8, (0, s * 18, 0))
    cx(t, "Rosa", (s * 25, 13, 122), (5, 9, 70), 0.9, (0, s * -4, 0))
cx(t, "Rosa", (0, 18, 120), (52, 4.4, 76), 1.0, topo=(0.84, 1), desl=(0, -5))
cx(t, "Rosa sombra", (0, 18.4, 83), (53, 5, 3), 0.4)
c.desenho(t, "Rosa luz", SETA, (0, 18.6, 120), 3.6, 3.4)
cx(t, "Rosa luz", (0, 12, 161), (22, 4, 7), 0.8)
cx(t, "Ouro", (0, -12.6, 156), (6, 3, 6), 1.0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 24, 0, 149), t)
    cx(b, "Preto", (s * 28, 0, 139), (13.6, 16.4, 27), 1.4)
    cx(b, "Preto", (s * 28.4, 0, 112), (14.4, 17.4, 28), 1.0, topo=(0.92, 0.92))
    cx(b, "Ouro", (s * 28.4, 0, 121), (14.8, 17.8, 1.6), 0)
    m = c.grupo("Mão", (s * 28.4, 0, 98), b)                                              # manga que passa da mão e cai
    cx(m, "Preto", (s * 28.4, 0, 88), (17, 20.6, 22), 1.2, topo=(0.86, 0.86))
    cx(m, "Preto luz", (s * 28.4, 0, 78.4), (18, 21.6, 4), 0.7)
    cx(m, "Preto sombra", (s * 28.4, 0, 75.8), (13, 16, 1.4), 0)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Ciano", None, ruga=0)
olhos_grandes(c, h, "Ciano", z=183)
cx(h, "Vermelho", (6.9, -16.75, 182.8), (5.2, 0.9, 6.2), 0)                                   # o olho esquerdo é o vermelho
cx(h, "Pupila", (6.9, -17.3, 182.8), (2.2, 0.6, 3.2), 0)
cx(h, "Olho", (5.9, -17.7, 184.6), (1.5, 0.5, 1.5), 0)
for k, z in enumerate((164.6, 168.4, 172.2, 176)):                                          # faixas do nariz para baixo
    cx(h, "Faixa" if k % 2 else "Faixa sombra", (0, -1, z), (31.6 if z > 170 else 29.4, 31.6, 4), 0.6, (0, (-1) ** k * 3, 0))
cx(h, "Faixa", (0, -17.4, 177.4), (7, 4, 5), 0.8)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 16.4, 4, 180), (4, 20, 26), 1.0)
    cx(h, "Cabelo luz", (s * 16.2, -9.6, 178), (3.8, 6, 22), 0.7, (0, s * 4, 0), topo=(1.1, 1.4))
    for k in range(3):
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[k], (s * (2.8 + k * 4.9), -16.4, 192), (5.6, 3.4, 8 + k), 0.6, (180, s * (18 - k * 6), 0), topo=(0.4, 0.7))
cx(h, "Cabelo", (0, 14.8, 178), (32, 5, 32), 1.0)
for i in range(5):
    cx(h, ("Cabelo", "Cabelo sombra", "Cabelo luz")[i % 3], ((i - 2) * 6.6, 17, 162), (7, 5, 11), 0.8, (172, (i - 2) * 6, 0), topo=(0.4, 0.6))
cx(h, "Preto", (0, 1, 199), (36, 34, 7), 1.8)                                                # boné de jornaleiro
cx(h, "Preto", (0, 2.4, 205.6), (42, 38, 9), 3.0, (4, 0, 0))
cx(h, "Preto luz", (0, 2.4, 210.6), (7, 7, 2.4), 0.8)
for a in (0, 90):
    cx(h, "Preto sombra", (0, 2.4, 210), (40, 1, 1), 0, (0, 0, a))
cx(h, "Preto luz", (0, -19, 197), (28, 11, 2.8), 0.9, (8, 0, 0))
for s in (-1, 1):
    for w, a in ((12, 6.6), (9, 9.4)):
        cx(h, "Ouro", (s * 7.6, -18.6, 203), (w, 3, a), 0.6)
    cx(h, "Lente", (s * 7.6, -20.4, 203), (7.6, 0.8, 5.6), 0)
    cx(h, "Lente luz", (s * 7.6 - 1.6, -20.9, 204.2), (2.6, 0.4, 1.2), 0, (0, 28, 0))
c.gerar("f")
