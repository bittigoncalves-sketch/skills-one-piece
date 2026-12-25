# -*- coding: utf-8 -*-
"""
CHARLOTTE LINLIN, a Big Mom, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_charlotte_linlin_wano_country_ref.glb

    blender -b -P tools/blender/charlotte_linlin_wano_country_visual.py

Conferido em https://daddyjim.com/one-piece/character/Charlotte-Linlin (texto): 8,80 m, corpo enorme e pesado, queixo saliente, nariz curvo de bico, bochechas cheias,
sombra roxa, olhos redondos laranja, batom vermelho e dentes grandes, cabelo rosa crespo até o meio das costas, tatuagem de coração no ombro esquerdo, vestido rosa de
bolas vermelhas com babados brancos, capa branca, salto azul-escuro, pulseiras de pérola turquesa, anel em cada dedo, bicorne rosa com caveira (o Napoleon) sobre uma
bandana de bolinhas.
A ficha é "Wano Country": em Wano ela também usou quimono e coque shimada (disfarce de O-Lin); aqui vale a roupa de imperatriz, a que a identifica.
Interpretação nossa: vestido fechado até o pescoço, saia até a canela, capa até o joelho (arrastada, a perna a atravessaria). O jogo leva a malha à altura da ficha (6,9 m).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import olhos_grandes, redondo  # noqa: E402

PALETA = {
    "Pele": "f3c7a4", "Pele sombra": "cb9470", "Corado": "ee9a86", "Olho": "fffaf0", "Íris": "ee8424", "Pupila": "1a1010", "Boca": "7c1420", "Batom": "d32536", "Dente": "fffdf4", "Sombra": "8d55b4",
    "Cabelo": "f07fae", "Cabelo luz": "ffacca", "Cabelo sombra": "c75788", "Rosa": "f28fb4", "Rosa sombra": "cc6690", "Bola": "d2293c", "Branco": "fbf8f2", "Branco sombra": "d5cfc8",
    "Pérola": ("4cc4bd", 0.2, 0.25), "Ouro": ("efb93a", 0.55, 0.3), "Joia": ("d8283f", 0.3, 0.2), "Joia azul": ("3a78d8", 0.3, 0.2), "Azul": "26335f", "Sola": "12172c",
    "Chapéu": "e2689a", "Chapéu luz": "f590b6", "Preto": "201c26", "Bandana": "f6e27c", "Tatuagem": "c22f4a",
}
c = Chefe("charlotte_linlin_wano_country", PALETA)
cx, bastao = c.caixa, c.bastao


def bolas(g, pontos, y):
    for x, z in pontos:
        cx(g, "Bola", (x, y, z), (6.4, 1.6, 6.4), 0.5, (0, 45, 0))


q = c.grupo("Quadril", (0, 0, 88))
redondo(c, q, "Rosa", 88, 18, 43, 30)
redondo(c, q, "Branco", 98, 5, 42, 29.4)
cx(q, "Rosa", (0, 0, 54), (22, 40, 58), 1.4)                                                 # pano parado no meio, para a saia não abrir em pé
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 20, 0, 86), q)
    cx(p, "Rosa", (s * 21.4, 0, 68), (43, 58, 36), 2.4, topo=(1.0, 0.96))
    cx(p, "Rosa", (s * 22.4, 0, 37), (45, 62, 28), 2.0, topo=(0.96, 0.95))
    bolas(p, [(s * (10 + k * 13), z) for k in range(3) for z in (36, 62) if (k + z // 26) % 2], -30.6)
    bolas(p, [(s * (10 + k * 13), z) for k in range(3) for z in (36, 62) if (k + z // 26) % 2], 30.6)
    for k in range(5):                                                               # babado da barra, em ondas
        for lado in (-1, 1):
            cx(p, "Branco" if k % 2 else "Branco sombra", (s * (4.8 + k * 9), lado * 30, 22), (9.4, 8, 9), 1.6, (lado * -10, 0, 0), topo=(0.8, 0.7))
        cx(p, "Branco" if k % 2 else "Branco sombra", (s * 45, -24 + k * 12, 22), (6, 12, 9), 1.4)
    cx(p, "Pele", (s * 21, 0, 14), (17, 18, 16), 1.6)
    cx(p, "Azul", (s * 21, -7, 7.6), (18, 32, 9), 1.8, topo=(0.84, 0.7), desl=(0, 4))
    cx(p, "Azul", (s * 21, 7, 4), (8, 7, 8), 0.5)
    cx(p, "Sola", (s * 21, -10, 1.4), (18.6, 27, 2.8), 0.3)
    cx(p, "Ouro", (s * 21, -20, 10), (7, 3, 4), 0.6)

t = c.grupo("Tronco", (0, 0, 98))
for z, alt, w, d in ((106, 13, 43, 31), (118, 13, 44, 32.5), (130, 13, 43, 32), (141, 11, 40, 28), (150, 9, 34, 23)):
    redondo(c, t, "Rosa", z, alt, w, d)
bolas(t, [(-22, 110), (0, 114), (22, 110), (-12, 126), (12, 126), (-26, 134), (26, 134), (0, 140)], -32.4)
cx(t, "Branco", (0, -2, 154), (46, 40, 7), 2.0)
for k in range(6):                                                                    # babado da gola
    cx(t, "Branco" if k % 2 else "Branco sombra", ((k - 2.5) * 8.6, -26.5, 150), (9, 8, 9), 1.6, (-12, 0, 0), topo=(0.8, 0.7))
cx(t, "Pele", (0, 0, 159), (31, 28, 9), 1.8)
cx(t, "Joia", (0, -31.4, 148), (8, 4, 8), 1.4, (0, 45, 0))
for s in (-1, 1):
    cx(t, "Branco", (s * 32, 12, 154), (28, 34, 6), 1.4, (0, s * 14, 0))                       # capa branca
    cx(t, "Ouro", (s * 24, -20, 153), (8, 5, 8), 1.0)
    cx(t, "Branco", (s * 44, 26, 104), (7, 24, 98), 1.4, (0, s * -3, 0))
cx(t, "Branco", (0, 37, 102), (88, 6, 104), 1.6, topo=(0.8, 1), desl=(0, -7))
for k in range(8):
    cx(t, "Branco sombra", ((k - 3.5) * 11, 37.4, 51), (11, 8, 7), 1.4)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 44, 0, 146), t)
    cx(b, "Rosa", (s * 50, 0, 139), (28, 32, 22), 3.4)                                       # manga bufante curta
    cx(b, "Branco", (s * 50, 0, 127.6), (29, 33, 4), 1.0)
    bolas(b, [(s * 46, 142), (s * 55, 136)], -16)
    cx(b, "Pele", (s * 50, 0, 118), (22, 25, 18), 2.0)
    cx(b, "Pele", (s * 50, 0, 101), (20, 23, 18), 1.6)
    if s > 0:                                                                        # coração no braço esquerdo
        for x, z, a in ((-3, 120, 45), (3, 120, 45), (0, 117, 45)):
            cx(b, "Tatuagem", (61.4, x, z), (1.2, 5, 5), 0, (a, 0, 0))
    for k in range(4):
        for lado in (-1, 1):
            cx(b, "Pérola", (s * 50 + (k - 1.5) * 5.6, lado * 12, 95), (5, 5, 5), 1.6)
    m = c.grupo("Mão", (s * 50, 0, 92), b)
    cx(m, "Pele", (s * 50, -0.5, 83), (17, 22, 15), 1.6)
    for k in range(4):
        cx(m, "Pele", (s * 50, -8.6 + k * 5.6, 72), (14.6, 5, 10), 0.9)
        cx(m, "Ouro", (s * 50, -8.6 + k * 5.6, 74.6), (15.6, 5.4, 2), 0)
        cx(m, ("Joia", "Joia azul", "Pérola", "Joia")[k], (s * 58.4, -8.6 + k * 5.6, 74.6), (2.4, 3.6, 3.6), 0.6)
    cx(m, "Pele", (s * 40.6, -8, 80), (6, 7, 13), 1.0, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 180), (38, 33, 30), 2.6)
cx(h, "Pele", (0, -2, 167), (40, 34, 14), 3.0)                                             # bochechas e queixo saliente
cx(h, "Pele", (0, -18, 164), (17, 9, 9), 2.0)
cx(h, "Pele", (0, -20, 181), (7, 9, 7), 1.4)
cx(h, "Pele", (0, -24, 177.4), (6, 5, 7), 1.2, (-18, 0, 0))                                    # bico do nariz
cx(h, "Boca", (0, -18.8, 171), (25, 2, 7.6), 0.6)
cx(h, "Batom", (0, -19.4, 175), (27, 3, 2.6), 0.8)
cx(h, "Batom", (0, -20.0, 167.2), (24, 4, 2.8), 0.8)
for k in range(5):
    cx(h, "Dente", ((k - 2) * 4.7, -20.0, 172.4), (4.3, 1.6, 4), 0.6)
for s in (-1, 1):
    cx(h, "Sombra", (s * 9, -16.8, 186.6), (13, 1.8, 8), 0.8)
    cx(h, "Olho", (s * 9, -17.6, 184.6), (10, 1.4, 8), 0.8)
    cx(h, "Íris", (s * 8.4, -18.3, 184.4), (5.4, 1, 5.4), 0.6)
    cx(h, "Pupila", (s * 8.4, -18.8, 184.4), (2.4, 0.8, 2.6), 0)
    cx(h, "Pupila", (s * 9.4, -18.4, 188.8), (12.4, 1.8, 1.6), 0, (0, s * -8, 0))
    cx(h, "Pupila", (s * 16.0, -17.8, 190), (4, 1.4, 1.4), 0, (0, s * -36, 0))
    cx(h, "Corado", (s * 16, -18.4, 175), (6, 1, 4), 0)
    for k in range(3):                                                               # cachos dos lados
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[k], (s * (21 + (k % 2) * 3), -5 + k * 7, 184 - k * 3), (9, 11, 13), 2.4, (0, s * 14, k * 22))
        cx(h, ("Cabelo sombra", "Cabelo", "Cabelo luz")[k], (s * (24 - (k % 2) * 2), -3 + k * 7, 171 - k * 3), (9, 11, 13), 2.4, (0, s * -14, k * 25))
for j in range(5):                                                                    # cabelo crespo até o meio das costas, por cima da capa
    for i in range(5):
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[(i + j * 2) % 3], ((i - 2) * 10.4, (18, 24, 34, 37, 38)[j] + (i % 2) * 2, 184 - j * 13.4), (12, 11, 15), 2.6, (0, (i - 2) * 6, (i + j) * 18))
cx(h, "Bandana", (0, 0, 195), (40, 35, 7), 1.6)
for k in range(5):
    cx(h, "Bola", ((k - 2) * 8, -17.9, 195), (3.4, 1, 3.4), 0, (0, 45, 0))
cx(h, "Chapéu", (0, 0, 202), (62, 30, 7), 2.0)                                               # bicorne: abas que sobem nas pontas
cx(h, "Chapéu", (0, 0, 212), (46, 25, 16), 2.4, topo=(0.7, 0.8))
cx(h, "Chapéu", (0, 0, 222), (28, 18, 7), 1.8, topo=(0.7, 0.8))
for s in (-1, 1):
    cx(h, "Chapéu luz", (s * 33, 0, 206), (13, 28, 7), 1.8, (0, s * -34, 0))
    cx(h, "Ouro", (s * 38, 0, 210), (5, 26, 4), 0.8, (0, s * -34, 0))
cx(h, "Ouro", (0, -15.6, 202), (60, 1.6, 2), 0)
cx(h, "Branco", (0, -13.4, 213), (13, 5, 10), 1.6)                                          # a caveira do Napoleon
cx(h, "Branco", (0, -13.6, 207), (8, 4, 4), 0.6)
for s in (-1, 1):
    cx(h, "Preto", (s * 3, -16.2, 213), (3.6, 1, 4), 0)
    bastao(h, "Branco sombra", (s * 12, -12.6, 207), (s * -12, -12.0, 219), 2.4, 0.4)
c.gerar("f")
