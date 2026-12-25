# -*- coding: utf-8 -*-
"""
BOA HANCOCK, a Imperatriz Pirata, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_boa_hancock_ref.glb

    blender -b -P tools/blender/boa_hancock_visual.py

Conferido em https://daddyjim.com/one-piece/character/Boa-Hancock (texto): alta e esguia, cabelo preto liso em corte hime (franja reta e mechas curtas dos lados) que passa da
cintura, pele clara, olhos escuros de cílios longos, testa alta, brincos dourados de serpente, blusa vermelha e saia comprida das Kuja, capa com dragonas ao
modo da Marinha.
Interpretação nossa: roupa fechada até o pescoço, mangas compridas e saia inteira, com discrição; cabelo até o quadril (mais comprido a perna o atravessaria);
desenhos dourados. A Salome (a cobra) não entrou: seria outro bicho em cena.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import miolo_da_saia, olhos_grandes, saia_na_perna  # noqa: E402

PALETA = {
    "Pele": "f8d6bd", "Pele sombra": "d8a68a", "Olho": "fffaf4", "Íris": "3c2a4e", "Pupila": "120c18", "Boca": "c22f45", "Cabelo": "18161f", "Cabelo luz": "38344a", "Cabelo sombra": "0c0b11",
    "Vermelho": "c4243a", "Vermelho luz": "e2465a", "Vermelho sombra": "8e1628", "Ouro": ("efb93a", 0.55, 0.3), "Ouro luz": ("ffe08a", 0.5, 0.25), "Branco": "f7f4ee", "Branco sombra": "cfcac2",
    "Roxo": "6c3f94", "Roxo luz": "9464bd", "Sola": "5a1420", "Joia": ("48b0a8", 0.2, 0.25),
}
COBRA = ["..###..", ".#...#.", "....#..", "..##...", ".#.....", ".#...#.", "..###.."]
c = Chefe("boa_hancock", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 99))
cx(q, "Vermelho", (0, 0, 99), (32, 21.5, 13), 1.4)
cx(q, "Roxo", (0, 0, 106.4), (29.6, 20.6, 7), 0.9)
cx(q, "Ouro", (0, 0, 103), (31, 21.6, 1.6), 0)
cx(q, "Ouro", (0, -11, 106.4), (8, 2, 8), 1.2)
cx(q, "Joia", (0, -12.2, 106.4), (4, 1.4, 4), 0.7)
miolo_da_saia(c, q, "Vermelho", 97, 24, 20, 13)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 9, 0, 96), q)
    saia_na_perna(c, p, s, "Vermelho", "Ouro", 98, 13, 16.6, 22, 1.44)
    cx(p, "Vermelho luz", (s * 11.6, 0, 19), (23.6, 31.8, 2), 0)
    for z in (30, 41, 64, 76):                                                         # escamas douradas, subindo
        for k in range(2):
            x, w = s * (7 + k * 9), 5.4
            y = 11 + (98 - z) * 0.058
            cx(p, "Ouro", (x, -y - 0.6, z), (w, 1.2, 1.2), 0, (0, 45, 0))
            cx(p, "Ouro", (x, -y - 0.6, z), (w, 1.2, 1.2), 0, (0, -45, 0))
            cx(p, "Ouro", (x, y + 0.6, z), (w, 1.2, 1.2), 0, (0, 45, 0))
            cx(p, "Ouro", (x, y + 0.6, z), (w, 1.2, 1.2), 0, (0, -45, 0))
    cx(p, "Pele", (s * 10.6, 0, 11), (9.5, 11, 10), 0.6)
    cx(p, "Vermelho luz", (s * 10.6, -6, 5.6), (12, 23, 6.6), 1.2, topo=(0.8, 0.66), desl=(0, 3))
    cx(p, "Vermelho sombra", (s * 10.6, 5.4, 3), (5.4, 5, 6), 0)
    cx(p, "Sola", (s * 10.6, -8, 1), (12.4, 19, 2), 0)

t = c.grupo("Tronco", (0, 0, 106))
cx(t, "Vermelho", (0, 0, 118), (28, 19, 24), 1.4, topo=(1.18, 1.06))
cx(t, "Vermelho", (0, 0, 142), (39, 23, 26), 2.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 161), (12, 12.4, 12), 0.9)
cx(t, "Vermelho", (0, 1, 157), (16.6, 16.6, 5.4), 0.8)                                       # gola alta
cx(t, "Ouro", (0, 1, 160.2), (17.6, 17.6, 1.6), 0)
c.desenho(t, "Ouro", COBRA, (0, -12.2, 141), 2.0, 1.4, nas_costas=False)
for s in (-1, 1):
    bastao(t, "Ouro", (s * 4, -11.8, 154), (s * 14, -11.0, 146), 1.4, 0)
    bastao(t, "Ouro", (s * 14, -11.6, 132), (s * 11, -10.6, 112), 1.4, 0)
    cx(t, "Branco", (s * 21, 3, 157), (19, 27, 5), 1.2, (0, s * 12, 0))                         # capa e dragonas
    cx(t, "Ouro", (s * 23, 1, 160.6), (16, 18, 3), 0.7, (0, s * 12, 0))
    for k in range(5):
        cx(t, "Ouro luz", (s * 32, -7 + k * 4, 155), (2.4, 3, 7), 0, (0, s * 8, 0))
    cx(t, "Branco", (s * 24, 15, 122), (6, 7, 70), 1.0, (0, s * -4, 0))
    cx(t, "Ouro", (s * 12, -10.6, 156), (4.4, 2.4, 4.4), 0.8)
cx(t, "Branco", (0, 21.5, 118), (50, 4, 78), 1.0, topo=(0.9, 1), desl=(0, -6))
cx(t, "Vermelho", (0, 19.4, 117), (46, 1, 74), 0, topo=(0.9, 1), desl=(0, -6))
cx(t, "Ouro", (0, 24.8, 81), (51, 4.4, 2.4), 0.3)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 22, 0, 150), t)
    cx(b, "Vermelho", (s * 26.4, 0, 141), (12.4, 15, 25), 1.4, topo=(1.06, 1.06))
    cx(b, "Vermelho", (s * 26.8, 0, 119), (12.4, 14.6, 20), 1.0)
    cx(b, "Vermelho", (s * 26.8, 0, 106.6), (17, 20, 9), 1.2, topo=(0.8, 0.8))                  # manga em sino
    cx(b, "Ouro", (s * 26.8, 0, 102.4), (18, 21, 2), 0.3)
    cx(b, "Ouro", (s * 26.8, 0, 130), (13.4, 16, 2), 0)
    cx(b, "Pele", (s * 26.8, 0, 100), (9, 10.6, 5), 0.6)
    c.mao(b, s, "Pele", (26.8, 98))

h = c.grupo("Cabeça", (0, 0, 162), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=0)
olhos_grandes(c, h, "Íris", z=181.6)
for s in (-1, 1):
    cx(h, "Pupila", (s * 13.4, -15.6, 183.4), (4, 1.4, 1.2), 0, (0, s * -20, 0))
    cx(h, "Cabelo", (s * 7.8, -15.4, 189.4), (8.6, 1.4, 1.5), 0, (0, s * -9, 0))
    c.curva(h, "Ouro", [(s * 18.6, -2, 175), (s * 20.4, -3.4, 171), (s * 18.4, -4, 167), (s * 20.6, -3.4, 163)], (2.4, 2.4, 2.2, 1.6), 0)       # brinco de serpente
    cx(h, "Ouro luz", (s * 18.8, -2, 176.4), (3, 3.4, 3), 0.5)
    cx(h, "Cabelo", (s * 16.6, 4, 182), (4, 21, 30), 1.0)
    cx(h, "Cabelo", (s * 15.6, -12.6, 177.6), (4.4, 6, 24), 0.5)                                # mecha lateral cortada reta
    cx(h, "Cabelo luz", (s * 15.8, -15.9, 180), (2.4, 0.7, 14), 0)
cx(h, "Boca", (0, -15.0, 170.8), (6.4, 1.2, 1.6), 0)
cx(h, "Boca", (0, -15.2, 169.4), (4.4, 1.2, 1.6), 0)
cx(h, "Cabelo", (0, 1.4, 197), (33, 31, 6), 1.8)
cx(h, "Cabelo", (0, -14.8, 194.4), (29, 3.6, 5), 0.6)                                       # franja reta, alta
cx(h, "Cabelo", (0, 16.6, 165), (33, 6.4, 66), 1.4)
cx(h, "Cabelo", (0, 27, 124), (35, 6.4, 40), 1.4, topo=(0.96, 1), desl=(0, -4))                # por cima da capa
cx(h, "Cabelo", (0, 21.6, 143), (34, 10, 16), 1.0)
for i in range(5):
    cx(h, "Cabelo luz" if i % 2 else "Cabelo sombra", ((i - 2) * 6.8, 20.2, 174), (1.4, 1.2, 44), 0)
    cx(h, "Cabelo luz" if i % 2 else "Cabelo sombra", ((i - 2) * 6.8, 30.6, 122), (1.4, 1.2, 34), 0, desl=(0, -3))
cx(h, "Ouro", (0, -0.6, 199.6), (34.4, 3, 2.4), 0.3)                                        # tiara
cx(h, "Joia", (0, -16.6, 198.6), (4.4, 2, 4.4), 0.7)
c.gerar("f")
