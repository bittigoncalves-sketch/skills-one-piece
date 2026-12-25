# -*- coding: utf-8 -*-
"""
Z (ZEPHYR), o Braço Negro, comandante da Neo Marinha, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_zephyr_ref.glb

    blender -b -P tools/blender/zephyr_visual.py

Conferido em https://daddyjim.com/one-piece/character/Z (texto): bronzeado, muito musculoso, o dobro de um homem comum, cabelo roxo curto, óculos escuros triangulares; braço
direito mecânico enorme (Battle Smasher) preso ao quadril esquerdo por uma viga de mastro; casaco ao modo da Marinha com a bandeira dele, calça larga dentro da bota.
Interpretação nossa: a viga vira um correame no peito (rígida, ela atravessaria o corpo quando o braço mexe); casaco vestido e aberto, até o meio da coxa; o braço mecânico
acompanha a mão do jogo, então o soco é dele; o Z com ossos nas costas é desenho nosso.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "bb7d52", "Pele sombra": "875333", "Pele luz": "d0966a", "Cicatriz": "7c3c2c", "Olho": "fffaf0", "Íris": "20202a", "Pupila": "0c0c10", "Boca": "5e2a22", "Cabelo": "6a4596", "Cabelo luz": "8e68bc",
    "Lente": ("d6a02c", 0.3, 0.2), "Lente luz": "ffe9a8", "Preto": "23222b", "Preto luz": "3e3c49", "Casaco": "f5f3ee", "Casaco sombra": "c9c5bc", "Ouro": ("efb93a", 0.55, 0.3), "Azul": "2f58a8", "Letra": "2a2440",
    "Calça": "4d3a72", "Calça sombra": "352651", "Bota": "2a262e", "Bota luz": "4a4450", "Sola": "100e12", "Couro": "5a3822",
    "Ferro": ("6a7380", 0.6, 0.4), "Ferro luz": ("a3aebb", 0.6, 0.32), "Ferro sombra": ("3a414c", 0.55, 0.5), "Kairoseki": ("3d5a78", 0.5, 0.4), "Vermelho": "b5282e", "Madeira": "8a5c34",
}
Z = ["#######", "#######", "....##.", "...##..", "..##...", ".##....", "#######", "#######"]
c = Chefe("zephyr", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (43, 27, 15), 1.2)
cx(q, "Couro", (0, 0, 105), (44.6, 28.6, 6), 0.7)
cx(q, "Ouro", (0, -15, 105), (11, 2, 8), 0.8)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 25, 32, 13.6)
    cx(p, "Bota", (s * 13.6, 0, 22), (20, 23, 26), 1.2, topo=(1.14, 1.12))
    cx(p, "Bota luz", (s * 13.6, 0, 34.6), (24, 27, 5), 0.9)
    cx(p, "Bota luz", (s * 13.6, -12.4, 20), (16, 1.6, 3), 0)
    cx(p, "Ouro", (s * 13.6, -13.4, 20), (5, 1.4, 5), 0.5)
    cx(p, "Bota", (s * 13.6, -8, 7), (19.6, 31, 10), 1.5, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 13.6, -6, 1.6), (21, 38, 3.2), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 118), (42, 26, 26), 1.8)
cx(t, "Pele", (0, 0, 142), (57, 31, 28), 3.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (22, 20, 12), 1.4)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 11.6, -15.4, 145), (21, 5, 16), 2.0)
    for z in (111, 119, 127):
        cx(t, "Pele luz", (s * 5.8, -13.2, z), (9.6, 2.6, 6.4), 0.9)
    cx(t, "Casaco", (s * 25, -13, 116), (12, 7, 84), 1.0, (0, s * -4, 0))
    cx(t, "Casaco sombra", (s * 18.6, -15.4, 118), (2.4, 3, 80), 0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 30, 1, 116), (5, 31, 84), 1.0, (0, s * -4, 0))
    cx(t, "Casaco", (s * 21, 0, 157), (26, 32, 6), 1.4, (0, s * 13, 0))
    cx(t, "Casaco", (s * 15, 3, 164), (5, 23, 11), 1.0, (0, s * 16, 0))
    cx(t, "Azul", (s * 14.6, -9.4, 164), (5.6, 3, 9), 0.5, (0, s * 16, 0))
cx(t, "Cicatriz", (7, -18.2, 146), (18, 1, 1.8), 0, (0, 32, 0))
bastao(t, "Madeira", (-22, -18.6, 150), (20, -16.4, 108), 5, 0.6)                                 # correame do braço, da axila ao quadril esquerdo
for k in range(3):
    cx(t, "Ferro", (-15 + k * 13, -18.4 + k * 0.6, 143.4 - k * 13), (7, 6.4, 5), 0.6, (0, 45, 0))
cx(t, "Casaco", (0, 18, 115), (58, 5, 86), 1.0, topo=(0.94, 1), desl=(0, -3))
cx(t, "Casaco", (0, 15, 164), (30, 5, 11), 1.0)
for s in (-1, 1):
    bastao(t, "Letra", (s * 17, 20.6, 111), (s * -17, 19.6, 137), 4, 0.6)
    for e in (-1, 1):
        cx(t, "Letra", (s * 17 + e * 1.8, 20.6, 111 + e * 2), (5, 4, 5), 1.2)
cx(t, "Casaco", (0, 20.6, 124), (21, 4, 22), 0.8)
c.desenho(t, "Letra", Z, (0, 22.6, 124), 2.4, 2.4)
cx(t, "Ouro", (30, 0, 162), (21, 24, 4), 0.8, (0, 11, 0))
for k in range(5):
    cx(t, "Ouro", (41, -9 + k * 4.4, 157), (2.6, 3.4, 7), 0, (0, 6, 0))

b = c.grupo("Braço", (36, 0, 149), t)                                                          # esquerdo, de carne, manga do casaco
cx(b, "Casaco", (41, 0, 139), (19, 22.6, 28), 1.6, topo=(1.05, 1.05))
cx(b, "Casaco", (41.2, 0, 113), (17.4, 21, 25), 1.2)
cx(b, "Azul", (41.2, 0, 102.4), (19.4, 23, 6), 0.8)
cx(b, "Ouro", (41.2, 0, 106.4), (19.6, 23.2, 1.6), 0)
c.mao(b, 1, "Pele", (41.2, 96), "Pele luz")
b = c.grupo("Braço", (-37, 0, 149), t)                                                         # direito: Battle Smasher
cx(b, "Ferro sombra", (-46, 0, 146), (31, 36, 24), 4.0)
cx(b, "Ferro luz", (-46, 0, 156.6), (25, 30, 5), 1.6)
cx(b, "Vermelho", (-46, 0, 134), (28, 32, 4), 0.8)
for lado in (-1, 1):
    bastao(b, "Ferro luz", (-46 + lado * 9, -13, 136), (-46 + lado * 9, -13, 112), 5, 0.8)            # pistões
    bastao(b, "Ferro luz", (-46 + lado * 9, 13, 136), (-46 + lado * 9, 13, 112), 5, 0.8)
cx(b, "Ferro sombra", (-46, 0, 124), (22, 24, 22), 1.0)
cx(b, "Ferro", (-47, 0, 107), (36, 42, 18), 3.0)
cx(b, "Kairoseki", (-47, 0, 97.6), (38, 44, 5), 1.0)
for y in (-13, 0, 13):
    cx(b, "Ouro", (-65.4, y, 107), (1.8, 5, 5), 0.8)
    cx(b, "Ferro luz", (-62, y, 147), (1.8, 7, 14), 0.6)
m = c.grupo("Mão", (-47, 0, 95), b)
cx(m, "Ferro", (-47, 0, 84), (35, 41, 18), 2.6)
cx(m, "Ferro sombra", (-47, -21.4, 84), (13, 3, 10), 0.8)                                        # boca do canhão
for k in range(4):
    y = -15.6 + k * 10.4
    cx(m, "Ferro luz", (-47, y, 71), (29, 9.4, 11), 1.4)
    cx(m, "Kairoseki", (-47, y, 60), (25, 8.6, 13), 1.4, (180, 0, 0), topo=(0.8, 0.7))
cx(m, "Ferro luz", (-28.6, -13, 80), (9, 12, 20), 1.6, (0, 10, 0))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-9)
cx(h, "Pele", (0, -1, 168), (30, 29, 10), 1.8)
cx(h, "Boca", (0, -15.6, 169.6), (11, 1.2, 1.8), 0)
cx(h, "Pele sombra", (0, -15.8, 166), (7, 0.9, 1.2), 0)
for s in (-1, 1):
    cx(h, "Preto", (s * 8, -17, 183.4), (14.4, 2.4, 8), 0.4, (180, 0, 0), topo=(1, 1))
    cx(h, "Lente", (s * 8, -18.2, 183.6), (12, 1.2, 7), 0, (180, 0, 0), topo=(0.3, 1), desl=(s * -2.6, 0))      # triangular
    cx(h, "Lente luz", (s * 8 - 1, -19, 185.4), (4, 0.4, 1.2), 0, (0, 20, 0))
    cx(h, "Preto", (s * 16.4, -7, 185), (1.4, 20, 2), 0)
    cx(h, "Pele sombra", (s * 11, -15.2, 173), (1.2, 1, 7), 0, (0, s * 22, 0))
    cx(h, "Cabelo", (s * 15.4, 4, 188), (3.4, 20, 17), 0.8)
cx(h, "Preto", (0, -17.4, 186), (4, 2, 2), 0)
cx(h, "Cabelo", (0, 13.8, 184), (31.6, 5, 25), 1.0)
cx(h, "Cabelo", (0, 1, 197), (32, 30, 6), 1.2)
for i in range(5):
    for k in range(4):
        cx(h, ("Cabelo", "Cabelo luz")[(i + k) % 2], ((i - 2) * 6.2, -11 + k * 7.6, 201.6), (6, 7.6, 6), 0.7, (-8, (i - 2) * 6, 0), topo=(0.6, 0.6))
c.gerar(altura=2.85)
