# -*- coding: utf-8 -*-
"""
BROGY, o Ogro Vermelho (Little Garden), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_brogy_ref.glb

    blender -b -P tools/blender/brogy_visual.py

Conferido em https://daddyjim.com/one-piece/character/Brogy (texto): elmo vermelho de chifres, barba loira em forma de fio de machado, olhos miúdos, sorriso
largo, nariz de porco, capa azul com fivela, macacão vermelho de tiras com botões dourados e pelo, calça amarela de listras pretas, calçado amarelo, tira
de couro no ombro direito, machado enorme. GIGANTE: quem o leva a 11 m é o jogo (`ESCALA_PELA_FICHA` em personagem_mine_piece.gd).
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "d99f74", "Pele sombra": "a8714c", "Pele luz": "e8b48a", "Olho": "fffaf0", "Íris": "3a6fae", "Pupila": "15110f", "Boca": "4a1a1c", "Dente": "fffaf0",
    "Barba": "e9bf4a", "Barba luz": "ffdd7c", "Barba sombra": "bf9128", "Elmo": ("b5303a", 0.3, 0.4), "Elmo luz": ("dc5058", 0.3, 0.35), "Elmo sombra": ("7c1f2a", 0.3, 0.45),
    "Chifre": "efe3c2", "Chifre ponta": "b99a63", "Ouro": ("e6a92e", 0.45, 0.35), "Capa": "2f62b4", "Capa luz": "4f86d8", "Pelo": "f5f1e6", "Pelo sombra": "d0cabb",
    "Calça": "f0bf3a", "Calça sombra": "26211f", "Couro": "6b4328", "Couro luz": "8d5c38", "Amarelo": "e0a92c", "Amarelo luz": "f6cf62", "Macacão": "c23a36", "Macacão sombra": "932a2a", "Sola": "24181a",
    "Aço": ("bcc5d1", 0.6, 0.28), "Fio": ("e8edf4", 0.5, 0.25), "Aço sombra": ("7a8494", 0.55, 0.4), "Madeira": "8a5a34", "Madeira sombra": "6b4327", "Azul": "2f62b4",
}
PELOS = ["Pelo", "Pelo", "Pelo sombra"]
c = Chefe("brogy", PALETA)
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
        cx(p, "Calça sombra", (s * 13.6 + k * 7, -13.8, 68), (3.4, 1.2, 40), 0)
        cx(p, "Calça sombra", (s * 13.6 + k * 7, 13.8, 68), (3.4, 1.2, 40), 0)
    cx(p, "Amarelo", (s * 13.6, 0, 27), (22, 25, 36), 1.4, topo=(1.06, 1.06))
    pelo(p, PELOS, [(s * 13.6 - 11.5, -12.5, 43), (s * 13.6 + 11.5, -12.5, 43), (s * 13.6 + 11.5, 12.5, 43), (s * 13.6 - 11.5, 12.5, 43), (s * 13.6 - 11.5, -12.5, 43)], (7.5, 7.5, 8.5), 5.2, 0.2)
    for z, g in ((19, 18), (27, -18)):                                         # tiras cruzadas
        cx(p, "Amarelo luz", (s * 13.6, 0, z), (23.6, 26.6, 3), 0, (0, g, 0))
    cx(p, "Amarelo", (s * 13.6, -5, 8), (22.5, 35, 10), 1.4, topo=(0.92, 0.8), desl=(0, 3))
    cx(p, "Amarelo luz", (s * 13.6, -20.5, 7), (20, 8, 8), 1.1, topo=(0.85, 0.75), desl=(0, 1))
    cx(p, "Sola", (s * 13.6, -6, 1.6), (24, 40, 3.2), 0.4)

# ------------------------------------------------------------------ tronco nu e largo, correia, capa
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 121), (47, 26, 28), 1.4)
cx(t, "Pele", (0, 0, 143), (63, 31, 25), 2.0)
cx(t, "Pele", (0, 1, 158), (25, 21, 11), 1.2)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 13, -15.8, 145), (22, 3.6, 15), 1.4)
    cx(t, "Macacão", (s * 14.5, -17.2, 146), (9, 3.4, 26), 0.8, (0, s * 5, 0))                 # alça e botão dourado
    cx(t, "Ouro", (s * 14, -19.6, 138), (6.5, 2, 6.5), 1.0)
    cx(t, "Macacão", (s * 14.5, 15.4, 146), (9, 3, 26), 0.8)
    cx(t, "Capa", (s * 27, 4, 156.5), (28, 32, 7), 1.4, (0, s * 11, 0))
    cx(t, "Capa", (s * 33, 10, 108), (5, 18, 92), 1.0, desl=(s * -2, 0))
cx(t, "Macacão", (0, -2, 121), (53, 35, 31), 2.4)
cx(t, "Macacão sombra", (0, -20.0, 121), (1.8, 1.4, 27), 0)
pelo(t, PELOS, [(-25, -17, 137), (0, -19, 137), (25, -17, 137)], (7.5, 6, 7), 4.8, 0.2)
cx(t, "Ouro", (0, -18.6, 154), (12, 4, 9), 0.9)                                  # fivela da capa
cx(t, "Capa", (0, -15.6, 155), (34, 4, 5), 0.8)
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
    if s == -1:
        cx(b, "Couro", (-44, 0, 147), (24.5, 27.5, 14), 2.0)
        for y in (-7, 0, 7):
            cx(b, "Ouro", (-56.8, y, 147), (1.8, 3.4, 3.4), 0.5)
    m = c.mao(b, s, "Pele", (43.5, 94), "Pele luz")
    if s == -1:
        o, d = (-43.5, 8.0, 73.5), (-0.05, -0.80, 0.60)                          # aponta para a frente e para cima: não raspa no chão ao andar
        def no(k, u=0.0):
            return (o[0] + d[0] * k + u, o[1] + d[1] * k, o[2] + d[2] * k)
        bastao(m, "Ouro", no(-22), no(-17), 8, 1.0)
        bastao(m, "Madeira", no(-18), no(92), 6, 0.7)
        for k in (2, 16, 60):
            bastao(m, "Couro", no(k), no(k + 4), 7, 0.4)
        bastao(m, "Aço sombra", no(68), no(92), 9.5, 0.9)
        giro = (math.degrees(math.atan2(d[2], -d[1])) * -1, 0, 0)
        for l in (-1, 1):                                                       # duas folhas: do cabo para fora, abrindo em leque
            for k, (x, comp, cor) in enumerate(((7, 20, "Aço sombra"), (13, 27, "Aço"), (19, 36, "Aço"), (25, 46, "Aço"), (29.6, 52, "Fio"))):
                cx(m, cor, no(80, l * x), (6.3 if k < 4 else 3.6, comp, 5.4 - k * 0.8), 0.4, giro)
        bastao(m, "Ouro", no(92), no(97), 7, 1.2)

# ------------------------------------------------------------------ cabeça: elmo com protetor de olhos, chifres e barba até o cinto
h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=-9)
cx(h, "Boca", (0, -14.9, 171), (22, 1.0, 6.4), 0)
for k in range(6):
    cx(h, "Dente", ((k - 2.5) * 3.5, -15.4, 172.4), (3.2, 0.9, 3.0), 0)
cx(h, "Pele luz", (0, -18.2, 178.6), (10, 5, 7.5), 1.2)                            # focinho de porco
for s in (-1, 1):
    cx(h, "Boca", (s * 2.3, -20.9, 178.4), (2.2, 0.8, 3), 0)
cx(h, "Elmo", (0, 0.5, 193), (34, 33, 9), 1.4)
cx(h, "Elmo", (0, 0.5, 200.5), (28, 27, 7), 1.8)
cx(h, "Elmo luz", (0, 0.5, 197), (5, 35, 13), 1.0)
cx(h, "Ouro", (0, 0.5, 189), (35.4, 34.4, 3), 0.5)
for s in (-1, 1):
    cx(h, "Pele", (s * 10.6, -15.4, 183), (3.4, 1.6, 5.4), 0)                      # olhos miúdos
    cx(h, "Barba sombra", (s * 7.6, -16.2, 187.2), (11, 2.6, 3), 0.6, (0, s * -12, 0))
    cx(h, "Elmo", (s * 16.8, 2, 183), (3, 18, 14), 0.8)
    cx(h, "Ouro", (s * 18.6, 0.5, 194), (4, 11, 10), 1.0)
    c.curva(h, "Chifre", [(s * 19, 0.5, 194), (s * 29, 0.5, 194), (s * 36, 0.5, 200), (s * 38.5, 0.5, 209)], (9.5, 8.4, 6.6, 4.6), 0.8)
    bastao(h, "Chifre ponta", (s * 38.3, 0.5, 208), (s * 38, 0.5, 215), 3.2, 0.5)
CORES = ["Barba", "Barba", "Barba luz", "Barba sombra"]
for i in range(9):                                                             # barba em fio de machado: estreita no queixo, abre em arco embaixo
    u = (i - 4) / 4
    x, fundo = u * 29, 121 + 13 * abs(u) ** 1.6
    alto = 168
    bastao(h, CORES[i % 4], (u * 11, -16.6, alto), (x, -20.5, fundo), 8.4, 0.9)
    bastao(h, CORES[(i + 2) % 4], (u * 10, -20.0, alto - 5), (x * 0.86, -24.0, fundo + 13), 5, 0.7)
    cx(h, "Barba luz", (x, -20.8, fundo), (8.2, 7.6, 5), 0.9, (0, u * 24, 0))
for i in range(7):
    cx(h, CORES[(i + 1) % 4], ((i - 3) * 5.2, 16.5, 171 - (i % 2) * 3), (5.8, 5, 30), 0.9)
for s in (-1, 1):
    cx(h, "Barba luz", (s * 5.4, -17.4, 174.6), (11, 4, 4.2), 0.9, (0, s * 16, 0))             # bigode
    cx(h, "Barba", (s * 11.6, -17.2, 169), (4.6, 4, 11), 0.8, (0, s * -8, 0))
    cx(h, "Barba", (s * 15.6, -6, 171), (4, 16, 15), 0.9)

c.gerar()
