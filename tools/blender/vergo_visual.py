# -*- coding: utf-8 -*-
"""
VERGO, o Bambu Demônio, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_vergo_ref.glb

    blender -b -P tools/blender/vergo_visual.py

Conferido em https://daddyjim.com/one-piece/character/Vergo (texto): magro e musculoso, 2,47 m, cabelo escuro curto, barba que sai das costeletas e desce em ponta
pela bochecha, óculos escuros, sobretudo branco até o joelho, acolchoado em cima, dois bolsos pretos no peito, camisa malva com lenço roxo e joia vermelha,
luvas pretas; vive com comida grudada no rosto (aqui, uma batata frita na bochecha).
Interpretação nossa: sobretudo até o meio da coxa e aberto atrás (até o joelho a perna o atravessaria), calça e sapato pretos; o bambu do apelido fica atravessado
nas costas e vai para a mão nos clipes de arma. Sem o casaco da Marinha, que o esconderia.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import cabelo_curto, perna  # noqa: E402

PALETA = {
    "Pele": "eec09a", "Pele sombra": "bb8762", "Pele luz": "f8d4b2", "Olho": "fffaf0", "Íris": "2a2020", "Pupila": "100c0c", "Boca": "7a3a34",
    "Cabelo": "211d24", "Cabelo luz": "3d3742", "Lente": ("16161d", 0.2, 0.2), "Lente luz": "7a86a6", "Armação": ("8d96a6", 0.5, 0.4),
    "Branco": "f5f3ee", "Branco sombra": "cfcbc4", "Costura": "b8b3ac", "Preto": "26242d", "Preto luz": "403d4a", "Camisa": "a878a4", "Camisa sombra": "83587f",
    "Lenço": "6a3a94", "Lenço luz": "8a56b6", "Joia": ("e0322f", 0.2, 0.25), "Ouro": ("e9b43a", 0.5, 0.33), "Batata": "f5c842", "Batata luz": "ffe07e", "Sola": "0e0d11",
    "Bambu": "8fb04a", "Bambu luz": "b5d06c", "Bambu sombra": "667f30",
}
c = Chefe("vergo", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Preto", (0, 0, 97), (38, 23, 14), 1.0)
for s in (-1, 1):
    perna(c, q, s, "Preto", "Preto luz", "Preto", "Sola", 19, 13, 11.8)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, -1, 130), (30, 24, 50), 1.2)
cx(t, "Pele", (0, 1, 160), (16, 15, 12), 1.0)
cx(t, "Branco", (0, 1, 120), (42, 24.5, 34), 1.4)
for s in (-1, 1):
    cx(t, "Branco", (s * 17, -11.4, 132), (15, 6, 54), 1.0, (0, s * -5, 0))
    for k in range(3):                                                               # acolchoado em cima: gomos
        cx(t, "Branco", (s * 17.6, -14.4, 154 - k * 7), (16, 3.6, 6.4), 1.4)
        cx(t, "Costura", (s * 17.6, -14.8, 150.6 - k * 7), (14, 1.4, 0.8), 0)
    cx(t, "Branco", (s * 24, 0, 143), (8, 27, 27), 1.4)
    cx(t, "Branco", (s * 17, 0, 158), (21, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Preto", (s * 16.4, -15.0, 129), (10, 2.4, 9), 0.6)                               # bolso preto do peito
    cx(t, "Preto luz", (s * 16.4, -16.0, 132.6), (10.6, 1.6, 2.4), 0)
    cx(t, "Ouro", (s * 16.4, -17.0, 132.4), (1.8, 0.8, 1.8), 0)
    cx(t, "Branco", (s * 13.4, 1, 163), (4.4, 22, 11), 0.9, (0, s * 16, 0))
    cx(t, "Branco sombra", (s * 12, -12, 157), (6, 4, 12), 0.7, (0, s * 28, 0))
    cx(t, "Branco", (s * 14.8, -11, 88), (17, 6, 42), 1.0, (-4, 0, 0))                       # abas
    cx(t, "Branco sombra", (s * 7, -14.4, 88), (1.8, 1, 41), 0, (-4, 0, 0))
    cx(t, "Branco", (s * 22.6, 1, 88), (4.6, 27, 42), 1.0, (0, s * -5, 0))
    cx(t, "Preto", (s * 25.4, -2, 98), (1.6, 11, 3), 0, (0, s * -5, 0))
cx(t, "Branco", (0, 14, 122), (48, 4.6, 74), 1.2)
cx(t, "Branco", (0, 16, 84), (47, 5, 34), 1.0, topo=(0.96, 1), desl=(0, -3))
for k in range(3):
    cx(t, "Costura", (0, 16.6, 151 - k * 7), (45, 1, 0.9), 0)
cx(t, "Costura", (0, 18.2, 82), (1.4, 1.4, 28), 0, desl=(0, -2.4))
cx(t, "Branco sombra", (0, 0.6, 105), (43.4, 29, 5), 0.8)                                  # cinto do sobretudo
cx(t, "Preto", (0, -14.6, 105), (8, 1.8, 6), 0.4)
cx(t, "Branco", (0, 12.4, 163), (27, 4.4, 11), 0.9)
cx(t, "Lenço", (0, -10.4, 156), (16, 7, 8), 1.4)
cx(t, "Lenço luz", (-3, -14.0, 148), (9, 4, 13), 1.0, (0, 10, 0), topo=(0.7, 1))
cx(t, "Lenço", (4, -13.6, 146), (9, 4, 15), 1.0, (0, -10, 0), topo=(0.6, 1))
cx(t, "Ouro", (0, -15.2, 154.6), (6.4, 2, 6.4), 0.8)
cx(t, "Joia", (0, -16.4, 154.6), (4, 1.6, 4), 0.7)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 31, 0, 150), t)
    cx(b, "Branco", (s * 35, 0, 141), (17, 20.5, 26), 1.6, topo=(1.06, 1.06))
    for k in range(3):
        cx(b, "Costura", (s * 35, 0, 150 - k * 7), (18.4, 21.8, 0.9), 0)
    cx(b, "Branco", (s * 35.2, 0, 115), (15.6, 18, 25), 1.2)
    cx(b, "Branco sombra", (s * 35.2, 0, 104), (17, 19.4, 5), 0.8)
    cx(b, "Preto", (s * 35.2, 0, 99), (14, 16, 6), 0.7)
    m = c.mao(b, s, "Preto", (35.2, 95))
    cx(m, "Preto luz", (s * 42, -0.5, 86), (1, 9, 6), 0)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-4)
cabelo_curto(c, h, "Cabelo", "Cabelo luz")
for k in range(4):
    cx(h, "Cabelo luz" if k % 2 else "Cabelo", (-9 + k * 6, -9, 200.4), (6.4, 14, 5), 0.8, (-10, 0, 0), topo=(0.7, 0.6))
for s in (-1, 1):
    cx(h, "Lente", (s * 7.6, -16.2, 183), (12.4, 2.6, 7), 0.8, (0, s * -4, 0))                 # óculos escuros
    cx(h, "Lente luz", (s * 7.6 - 2.4, -17.8, 184.6), (4, 0.5, 1.2), 0, (0, 24, 0))
    cx(h, "Armação", (s * 16.6, -4, 184), (1.4, 24, 2), 0)
    cx(h, "Cabelo", (s * 14.6, -7, 178), (3, 7, 16), 0.5)                                    # costeleta larga que vira para a bochecha
    cx(h, "Cabelo", (s * 11.6, -14.6, 175), (8, 2.2, 5), 0, (0, s * -14, 0))
    cx(h, "Cabelo", (s * 8.6, -14.9, 170.6), (4.4, 2, 7), 0, (180, s * -16, 0), topo=(0.2, 1))
cx(h, "Armação", (0, -16.4, 184.4), (4, 1.6, 1.4), 0)
cx(h, "Cabelo", (0, -14.6, 164.8), (9, 3, 5), 0.5, topo=(1.2, 1))
cx(h, "Boca", (0, -14.9, 170.4), (8, 1.1, 1.3), 0)
bastao(h, "Batata", (10.4, -17.0, 178.6), (14.6, -15.8, 170.4), 2.2, 0)                         # a batata frita esquecida na bochecha esquerda
cx(h, "Batata luz", (12.4, -18, 174.6), (0.9, 0.6, 5), 0, (0, -26, 0))

# bambu de cinco nós atravessado nas costas
g = c.guardada((-28, 24, 158), (90, -35, 0), 90)
for k in range(6):
    y = 10 - k * 21
    bastao(g, "Bambu" if k % 2 == 0 else "Bambu luz", (0, y + 10, 0), (0, y - 10, 0), 5.4, 0.6)
    cx(g, "Bambu sombra", (0, y - 10.4, 0), (6.6, 1.8, 6.6), 0.4)
for y, z, a in ((-30, 5, 40), (-72, -5, -40)):
    cx(g, "Bambu luz", (0, y, z), (1, 11, 3.6), 0, (a, 0, 0), topo=(1, 0.6))
c.gerar()
