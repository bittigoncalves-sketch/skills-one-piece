# -*- coding: utf-8 -*-
"""
MR. 9 (Cabo Gêmeo), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mr_9_ref.glb

    blender -b -P tools/blender/mr_9_visual.py

Conferido em https://daddyjim.com/one-piece/character/Mr-9 (texto): coroa dourada sobre cabelo ruivo, "9" nas duas bochechas, terno verde debruado de
renda branca, lenço vermelho de babados, dois tacos de aço que escondem cordas de aço. Calça, sapatos e a cor da camisa: interpretação nossa.
TACOS fixos nas duas mãos (como o gancho do Crocodile): os dois golpes dele batem com eles.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "f0c39c", "Pele sombra": "c79069", "Olho": "fffaf0", "Íris": "3d7a4a", "Pupila": "15110f", "Boca": "7a2c30", "Dente": "fffbee", "Número": "26222c",
    "Cabelo": "d9532c", "Cabelo luz": "f07a48", "Cabelo sombra": "a83a1e", "Ouro": ("f4bb34", 0.45, 0.3), "Ouro escuro": ("bd8420", 0.45, 0.4),
    "Rubi": "cf2740", "Safira": "2f62c4", "Terno": "2f8f4f", "Terno luz": "4cb56d", "Terno sombra": "1f6838", "Forro": "174a29", "Renda": "fffaf0", "Renda sombra": "dcd5cb",
    "Lenço": "cf2f3a", "Lenço luz": "ee5a5f", "Lenço sombra": "992029", "Camisa": "f6ecd4", "Sapato": "3a2a24", "Sola": "1f1613",
    "Aço": ("b4bdca", 0.6, 0.28), "Aço luz": ("e4eaf1", 0.5, 0.25), "Aço escuro": ("6b7382", 0.55, 0.4), "Fita": "7a2430",
}
NOVE = [".####.", "##..##", "##..##", ".#####", "....##", "##..##", ".####."]
c = Chefe("mr_9", PALETA)
cx, bastao = c.caixa, c.bastao


def renda(g, centro, comp, eixo, prof=2.4):
    """Tira de renda em gomos alternados. eixo: 0 = x, 1 = y, 2 = z."""
    n = max(2, round(comp / 5))
    for k in range(n):
        p, t = list(centro), [prof, prof, prof]
        p[eixo] += (k - (n - 1) / 2) * comp / n
        t[eixo] = comp / n * 0.96
        t[2 if eixo != 2 else 0] = 4.2 if k % 2 else 3.2
        cx(g, "Renda" if k % 2 else "Renda sombra", tuple(p), tuple(t), 0.4)


# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Terno", (0, 0, 98), (41, 24, 14))
cx(q, "Sapato", (0, 0, 106), (42, 25, 5), 0.6)
cx(q, "Ouro", (0, -13.0, 106), (8, 1.8, 6), 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12, 0, 96), q)
    cx(p, "Terno", (s * 12.2, 0, 72), (20, 21.5, 47), 1.0, topo=(1.06, 1.06))
    cx(p, "Terno", (s * 12.2, 0.4, 32), (19, 20.5, 38), 1.0)
    cx(p, "Terno luz", (s * 12.2, -10.6, 36), (1.4, 1.4, 36), 0)
    cx(p, "Renda", (s * 22.6, 0, 58), (1.2, 3.2, 72), 0)                         # galão lateral
    for l in (-1, 1):
        renda(p, (s * 12.2, 0.4 + l * 10.6, 14.4), 21, 0)
        renda(p, (s * 12.2 + l * 9.9, 0.4, 14.4), 19, 1)
    cx(p, "Sapato", (s * 12.2, -4, 7.5), (18, 29, 9), 1.2, topo=(0.94, 0.86), desl=(0, 2))
    cx(p, "Sapato", (s * 12.2, -20, 6), (13.5, 9, 6), 1.1, topo=(0.75, 0.7), desl=(0, 1))
    cx(p, "Ouro", (s * 12.2, -13.6, 11.6), (8, 3, 2.6), 0.4, (22, 0, 0))
    cx(p, "Sola", (s * 12.2, -5, 1.6), (19, 35, 3.2), 0.4)

# ------------------------------------------------------------------ tronco: terno verde com renda na beirada, lenço de babados
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 120), (36, 20, 30))
cx(t, "Camisa", (0, 0, 143), (48, 23, 23), 1.4)
cx(t, "Pele", (0, 1, 159), (16, 15, 12), 1.0)
for s in (-1, 1):
    cx(t, "Terno", (s * 16, -12.8, 128), (21, 4.6, 50), 0.9, topo=(1.05, 1))
    cx(t, "Terno", (s * 26, 0, 126), (5, 26, 56), 1.0)
    cx(t, "Terno", (s * 20, 0, 155), (24, 27, 5), 1.0, (0, s * 9, 0))
    cx(t, "Terno luz", (s * 13.4, -15.6, 144), (9, 2.4, 22), 0.7, (0, s * 16, 0), topo=(1.3, 1))    # lapela
    renda(t, (s * 6.2, -15.4, 118), 28, 2, 2.2)                                # beirada da frente
    renda(t, (s * 16, -13.6, 101.6), 21, 0)
    renda(t, (s * 27.2, 0, 98.6), 26, 1)
    for z in (110, 120):
        cx(t, "Ouro", (s * 11.6, -15.8, z), (3, 1.6, 3), 0.4)
    cx(t, "Terno sombra", (s * 18.6, -15.4, 111), (9, 1.2, 2.6), 0.3)
    cx(t, "Terno", (s * 11.5, 19, 86), (20, 4, 40), 0.9, (6, s * -4, 0), topo=(1.1, 1))      # abas de fraque
    renda(t, (s * 13, 21.2, 66.6), 18, 0)
cx(t, "Terno", (0, 13, 126), (54, 4.6, 56), 1.0)
cx(t, "Terno sombra", (0, 15.6, 126), (1.6, 1.0, 50), 0)
cx(t, "Ouro", (-8, 15.8, 104), (3.4, 1.4, 3.4), 0.4)
cx(t, "Ouro", (8, 15.8, 104), (3.4, 1.4, 3.4), 0.4)
for i in range(12):                                                            # lenço vermelho de babados em volta do pescoço
    a = 2 * math.pi * i / 12
    cx(t, ("Lenço", "Lenço luz", "Lenço sombra")[i % 3], (13.5 * math.cos(a), 1 + 12.5 * math.sin(a), 157.5), (7.4, 4.2, 7), 0.8, (0, 0, math.degrees(a) + 90))
for k in range(4):
    cx(t, "Lenço luz" if k % 2 else "Lenço", (0, -16.4 - (k % 2) * 0.8, 151 - k * 5.4), (12 + k * 1.6, 4.6, 6.6), 0.9, topo=(0.75, 0.9))
cx(t, "Ouro", (0, -18.4, 155.6), (4, 1.8, 4), 0.5)
cx(t, "Rubi", (0, -19.5, 155.6), (2.2, 1.0, 2.2), 0.2)

# ------------------------------------------------------------------ braços e tacos de aço
for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 149), t)
    cx(b, "Terno", (s * 38, 0, 137), (18, 20, 32), 1.3, topo=(1.06, 1.06))
    cx(b, "Terno", (s * 38, 0, 110), (16.5, 18.5, 26), 1.1)
    cx(b, "Terno sombra", (s * 38, 0, 121.8), (17.4, 19.4, 1.5), 0)
    cx(b, "Terno luz", (s * 38, 0, 101), (18, 20, 5), 0.7)
    for l in (-1, 1):
        renda(b, (s * 38, l * 9.6, 96), 19, 0)
        renda(b, (s * 38 + l * 8.8, 0, 96), 18, 1)
    m = c.mao(b, s, "Pele", (38, 93))
    a0, d = (s * 38, 9.0, 72.5), (s * 0.10, -0.985, 0.14)                        # taco atravessa o punho e aponta para a frente
    def no(k):
        return tuple(a0[i] + d[i] * k for i in range(3))
    bastao(m, "Aço escuro", no(-3), no(0.6), 7.4, 0.9)                          # pomo
    bastao(m, "Fita", no(0), no(19), 4.8, 0.5)
    for k in (3, 15.5):
        bastao(m, "Aço escuro", no(k), no(k + 1.4), 5.4, 0)
    for k, (g, l) in enumerate(((5.4, 9), (7.0, 9), (8.6, 10), (10.2, 24))):     # engrossa até a ponta
        ini = 19 + (0, 9, 18, 28)[k]
        bastao(m, "Aço", no(ini), no(ini + l + 0.4), g, 1.1)
    bastao(m, "Aço luz", no(33), no(35), 9.4, 0.4)
    bastao(m, "Aço luz", no(45), no(47), 11.0, 0.4)
    bastao(m, "Aço escuro", no(51.8), no(54), 8.4, 0.8)

# ------------------------------------------------------------------ cabeça: coroa, cabelo ruivo e o "9" nas bochechas
h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-6)
cx(h, "Boca", (0, -14.9, 169.2), (11.5, 1.0, 4), 0, (0, 5, 0))                    # sorriso convencido
cx(h, "Dente", (0, -15.4, 169.9), (9.6, 0.8, 1.8), 0, (0, 5, 0))
for s in (-1, 1):
    for y, linha in enumerate(NOVE):
        for x, ponto in enumerate(linha):
            if ponto == "#":
                cx(h, "Número", (s * 10.2 + (x - 2.5) * 1.12, -14.9, 178.3 - y * 1.12), (1.14, 0.8, 1.14), 0)
    cx(h, "Cabelo", (s * 15.4, 5, 187), (3.2, 20, 19), 0.9)
    cx(h, "Cabelo luz", (s * 15.9, -6, 184), (3, 5.6, 14), 0.8, topo=(1, 1.3))
    cx(h, "Cabelo sombra", (s * 13.4, 14.4, 166), (6.5, 6, 11), 0.9, (0, s * -14, 0))
cx(h, "Cabelo", (0, 14.6, 182), (31, 5.4, 32), 1.2)
cx(h, "Cabelo", (0, 0.5, 197), (32, 30, 5), 1.2)
for i in range(6):
    x = (i - 2.5) * 5.3
    cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[i % 3], (x, -15.2, 193.6), (5.2, 4, 7.4), 0.7, (0, x * -1.6, 0), topo=(1.2, 1))
    cx(h, ("Cabelo luz", "Cabelo", "Cabelo sombra")[i % 3], (x, 17.6, 178 - (i % 2) * 3), (5, 3, 28), 0.7)
for l in (-1, 1):                                                              # coroa: aro, cinco pontas à vista de cada lado, pedras
    cx(h, "Ouro", (0, l * 12.6, 201.4), (27, 2.4, 5.6), 0.4)
    cx(h, "Ouro", (l * 12.4, 0, 201.4), (2.4, 25, 5.6), 0.4)
    cx(h, "Ouro escuro", (0, l * 12.8, 199.3), (28, 2.8, 1.5), 0.2)
    cx(h, "Ouro escuro", (l * 12.7, 0, 199.3), (2.8, 26, 1.5), 0.2)
    for k in (-1, 0, 1):
        cx(h, "Ouro", (k * 10.6, l * 12.6, 207), (6, 2.2, 7), 0, topo=(0.15, 0.8))
        cx(h, "Rubi" if k == 0 else "Safira", (k * 9, l * 14.0, 202), (2.6, 1.0, 2.6), 0.2)
    for k in (-0.5, 0.5):
        cx(h, "Ouro", (l * 12.4, k * 11, 207), (2.2, 6, 7), 0, topo=(0.8, 0.15))

c.gerar()
