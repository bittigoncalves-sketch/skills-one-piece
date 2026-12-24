# -*- coding: utf-8 -*-
"""
DORRY, o Ogro Azul (Little Garden), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_dorry_ref.glb

    blender -b -P tools/blender/dorry_visual.py

Conferido em https://daddyjim.com/one-piece/character/Dorry (texto): elmo de chifres com protetor de olhos, barba comprida e juba cinza-escura até o cinto,
capa azul-marinho, calça verde-acinzentada, faixa branca de pelo na cintura, botas debruadas de pelo, espada larga e escudo redondo.
GIGANTE: desenhado na altura comum; quem o leva a 11 m é o jogo (`ESCALA_PELA_FICHA` em personagem_mine_piece.gd).
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "d99f74", "Pele sombra": "a8714c", "Pele luz": "e8b48a", "Olho": "fffaf0", "Íris": "3a6fae", "Pupila": "15110f", "Boca": "4a1a1c", "Dente": "fffaf0",
    "Barba": "4b4d57", "Barba luz": "6a6d7a", "Barba sombra": "34363f", "Elmo": ("7f8a9b", 0.5, 0.4), "Elmo luz": ("b6c0cf", 0.5, 0.3), "Elmo sombra": ("545d6c", 0.5, 0.45),
    "Chifre": "efe3c2", "Chifre ponta": "b99a63", "Ouro": ("e6a92e", 0.45, 0.35), "Capa": "27366b", "Capa luz": "3b4f94", "Pelo": "f5f1e6", "Pelo sombra": "d0cabb",
    "Calça": "6f8071", "Calça sombra": "55645a", "Couro": "6b4328", "Couro luz": "8d5c38", "Sola": "24181a",
    "Aço": ("bcc5d1", 0.6, 0.28), "Fio": ("e8edf4", 0.5, 0.25), "Aço sombra": ("7a8494", 0.55, 0.4), "Madeira": "8a5a34", "Madeira sombra": "6b4327", "Azul": "2f62b4",
}
PELOS = ["Pelo", "Pelo", "Pelo sombra"]
c = Chefe("dorry", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 96))
cx(q, "Calça", (0, 0, 96), (47, 29, 15), 1.2)
cx(q, "Couro", (0, 0, 106), (50, 32, 6), 0.8)
cx(q, "Ouro", (0, -17, 106), (13, 2.4, 10), 0.8)
pelo(q, PELOS, [(-24, -14, 99), (0, -16.5, 98), (24, -14, 99), (24, 11, 99), (0, 12, 98), (-24, 11, 99), (-24, -14, 99)], (9, 8, 11), 5.4, 0.18)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 13, 0, 95), q)
    cx(p, "Calça", (s * 13.6, 0, 70), (24.5, 27, 46), 1.6, topo=(1, 1.02))
    for k in (-1, 0, 1):
        cx(p, "Calça sombra", (s * 13.6 + k * 7, -13.8, 68), (1.6, 1.2, 34), 0)
    cx(p, "Couro", (s * 13.6, 0, 27), (22, 25, 36), 1.4, topo=(1.06, 1.06))
    pelo(p, PELOS, [(s * 13.6 - 11.5, -12.5, 43), (s * 13.6 + 11.5, -12.5, 43), (s * 13.6 + 11.5, 12.5, 43), (s * 13.6 - 11.5, 12.5, 43), (s * 13.6 - 11.5, -12.5, 43)], (7.5, 7.5, 8.5), 5.2, 0.2)
    for z, g in ((19, 18), (27, -18)):                                         # tiras cruzadas
        cx(p, "Couro luz", (s * 13.6, 0, z), (23.6, 26.6, 3), 0, (0, g, 0))
    cx(p, "Couro", (s * 13.6, -5, 8), (22.5, 35, 10), 1.4, topo=(0.92, 0.8), desl=(0, 3))
    cx(p, "Aço sombra", (s * 13.6, -20.5, 7), (20, 8, 8), 1.1, topo=(0.85, 0.75), desl=(0, 1))
    cx(p, "Sola", (s * 13.6, -6, 1.6), (24, 40, 3.2), 0.4)

# ------------------------------------------------------------------ tronco nu e largo, correia, capa
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 121), (47, 26, 28), 1.4)
cx(t, "Pele", (0, 0, 143), (63, 31, 25), 2.0)
cx(t, "Pele", (0, 1, 158), (25, 21, 11), 1.2)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 13, -15.8, 145), (22, 3.6, 15), 1.4)
    for z in (131, 122, 113.5):
        cx(t, "Pele luz", (s * 6.4, -13.6, z), (11.6, 2.6, 7.4), 0.8)
    cx(t, "Capa", (s * 27, 4, 156.5), (28, 32, 7), 1.4, (0, s * 11, 0))
    cx(t, "Capa", (s * 33, 10, 108), (5, 18, 92), 1.0, desl=(s * -2, 0))
cx(t, "Couro", (0, -16.6, 134), (6.5, 2.6, 58), 0.6, (0, 42, 0))
cx(t, "Ouro", (0, -18.4, 134), (10, 2, 10), 0.8, (0, 42, 0))
cx(t, "Capa", (0, 19.5, 106), (72, 6, 100), 1.4, topo=(0.88, 1), desl=(0, -3))
for k in (-1, 0, 1):
    cx(t, "Capa luz", (k * 17, 23.0, 104), (2.4, 1.4, 92), 0, desl=(k * -2, -3))
pelo(t, PELOS, [(-24, -13, 155), (-32, 0, 159), (-26, 15, 161), (0, 18.5, 163), (26, 15, 161), (32, 0, 159), (24, -13, 155)], (8.5, 8.5, 8.5), 4.8, 0.22)

# ------------------------------------------------------------------ braços: espada larga na direita, escudo redondo na esquerda
for s in (-1, 1):
    b = c.grupo("Braço", (s * 37, 0, 149), t)
    cx(b, "Pele", (s * 43.5, 0, 145), (22, 25, 18), 2.0)
    cx(b, "Pele", (s * 43.5, 0, 128), (19, 21, 24), 1.4)
    cx(b, "Pele luz", (s * 43.5, -10, 131), (14, 3.4, 14), 1.1)
    cx(b, "Ouro", (s * 43.5, 0, 121.5), (20.4, 22.4, 4), 0.6)
    cx(b, "Pele", (s * 43.5, 0, 107), (18.5, 20.5, 24), 1.3)
    cx(b, "Couro", (s * 43.5, 0, 102), (20, 22, 14), 1.0)
    for z in (97.4, 106.6):
        cx(b, "Couro luz", (s * 43.5, 0, z), (20.8, 22.8, 2.2), 0.3)
    m = c.mao(b, s, "Pele", (43.5, 94), "Pele luz")
    if s == -1:
        o, d = (-43.5, 8.0, 73.5), (-0.06, -0.86, 0.50)                          # aponta para a frente e para cima: não raspa no chão ao andar
        def no(k, u=0.0):
            return (o[0] + d[0] * k + u, o[1] + d[1] * k, o[2] + d[2] * k)
        bastao(m, "Ouro", no(-5), no(-0.5), 7.5, 1.0)
        bastao(m, "Couro", no(-1), no(19), 5.2, 0.6)
        bastao(m, "Ouro", no(20.5, -14), no(20.5, 14), 6.5, 0.9)                  # guarda atravessada
        giro = (math.degrees(math.atan2(d[2], -d[1])) * -1, 0, 0)
        cx(m, "Aço", no(66), (15, 90, 3.4), 0.5, giro)
        cx(m, "Aço sombra", no(60), (4, 74, 4.4), 0.4, giro)                       # sulco
        for u in (-1, 1):
            cx(m, "Fio", no(66, u * 8.2), (2.6, 90, 1.6), 0, giro)
        for k in range(5):                                                      # ponta em degraus
            cx(m, "Fio" if k % 2 else "Aço", no(112.4 + k * 3), (16 - k * 3.2, 3.4, 3.2 - k * 0.3), 0, giro)
    else:
        for r, (cor, x) in enumerate((("Madeira", 57.5), ("Madeira sombra", 56.0))):          # disco em faixas de tábuas
            for k in range(-4, 5):
                meia = math.sqrt(max(0.0, 27.0 ** 2 - (k * 6.0) ** 2))
                cx(b, cor if (k + r) % 2 else "Madeira sombra", (x, k * 6.0, 106), (3 - r, 5.9, meia * 2), 0.3)
        for k in range(16):
            a = 2 * math.pi * k / 16
            cx(b, "Aço", (58, 27.0 * math.cos(a), 106 + 27.0 * math.sin(a)), (5.4, 5, 11.4), 0.6, (math.degrees(a), 0, 0))
        cx(b, "Azul", (59.6, 0, 106), (2.4, 9, 46), 0.4)
        cx(b, "Azul", (59.6, 0, 106), (2.4, 46, 9), 0.4)
        cx(b, "Ouro", (61.5, 0, 106), (6, 15, 15), 2.4)

# ------------------------------------------------------------------ cabeça: elmo com protetor de olhos, chifres e barba até o cinto
h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=-9)
cx(h, "Boca", (0, -14.9, 171), (16, 1.0, 5), 0)
cx(h, "Dente", (0, -15.4, 172.2), (14, 0.9, 2.4), 0)
cx(h, "Elmo", (0, 0.5, 193), (34, 33, 9), 1.4)
cx(h, "Elmo", (0, 0.5, 200.5), (28, 27, 7), 1.8)
cx(h, "Elmo luz", (0, 0.5, 197), (5, 35, 13), 1.0)
cx(h, "Ouro", (0, 0.5, 189), (35.4, 34.4, 3), 0.5)
cx(h, "Elmo sombra", (0, -17.4, 183), (4.4, 2.6, 14), 0.6)                         # protetor: nasal e aros dos olhos
for s in (-1, 1):
    cx(h, "Elmo sombra", (s * 8, -17.0, 178.8), (13, 2.2, 2.4), 0.4)
    cx(h, "Elmo sombra", (s * 14.6, -16.4, 183), (2.6, 2.6, 10), 0.5)
    cx(h, "Elmo", (s * 16.8, 2, 183), (3, 18, 14), 0.8)
    cx(h, "Ouro", (s * 18.6, 0.5, 194), (4, 11, 10), 1.0)
    c.curva(h, "Chifre", [(s * 19, 0.5, 194), (s * 29, 0.5, 194), (s * 36, 0.5, 200), (s * 38.5, 0.5, 209)], (9.5, 8.4, 6.6, 4.6), 0.8)
    bastao(h, "Chifre ponta", (s * 38.3, 0.5, 208), (s * 38, 0.5, 215), 3.2, 0.5)
CORES = ["Barba", "Barba", "Barba luz", "Barba sombra"]
for i in range(7):                                                             # barba em mechas, de orelha a orelha
    x = (i - 3) * 5.0
    comp = 58 - abs(i - 3) * 7
    cx(h, CORES[i % 4], (x, -17.0 + abs(i - 3) * 0.9, 168.5 - comp / 2), (5.8, 7, comp), 0.9, (3, x * -0.35, 0), topo=(1.5 if i in (0, 6) else 1.15, 1.2))
    cx(h, CORES[(i + 2) % 4], (x * 0.96, -20.2 + abs(i - 3) * 0.9, 165 - comp * 0.36), (4.4, 3, comp * 0.7), 0.7, (3, x * -0.35, 0), topo=(1.2, 1))
    cx(h, CORES[(i + 1) % 4], ((i - 3) * 5.2, 16.5, 160 - (i % 2) * 3), (5.8, 6, 52), 0.9, (-3, 0, 0), topo=(0.9, 1))              # juba atrás
for s in (-1, 1):
    cx(h, "Barba luz", (s * 5.4, -17.4, 174.6), (11, 4, 4.2), 0.9, (0, s * 16, 0))             # bigode
    cx(h, "Barba", (s * 11.6, -17.2, 169), (4.6, 4, 11), 0.8, (0, s * -8, 0))
    cx(h, "Barba", (s * 15.6, -6, 171), (4, 16, 15), 0.9)

c.gerar()
