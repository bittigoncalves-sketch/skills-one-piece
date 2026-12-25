# -*- coding: utf-8 -*-
"""
MR. 5, Gem (Whiskey Peak), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mr_5_ref.glb

    blender -b -P tools/blender/mr_5_visual.py

Conferido em https://daddyjim.com/one-piece/character/Gem (texto): alto, pele negra, dreads curtos espetados, óculos escuros sempre, sobretudo marrom
com um "5", lenço (cravat) rosa, 1,97 m. Calça, sapatos e os rebites em forma de bomba: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "7a4a30", "Pele sombra": "573220", "Pele luz": "93603f", "Lábio": "8e4f45", "Boca": "3a1a18", "Olho": "f6eee0", "Íris": "2a1a12", "Pupila": "0e0a09",
    "Cabelo": "1b171a", "Cabelo luz": "373038", "Armação": "14131a", "Lente": ("2b2440", 0.3, 0.2), "Reflexo": ("8d7fd0", 0.2, 0.25),
    "Sobretudo": "8a5a34", "Sobretudo luz": "a9733f", "Sobretudo sombra": "694224", "Forro": "3b2430", "Lenço": "f08cb4", "Lenço luz": "ffb7d0", "Lenço sombra": "cc6592",
    "Camisa": "e9dcc0", "Calça": "39333f", "Calça luz": "514a59", "Sapato": "201a1c", "Sola": "3f2c20",
    "Ouro": ("e8ab32", 0.45, 0.35), "Número": "ffe08a", "Bomba": ("26242c", 0.35, 0.4), "Pavio": ("ff7a22", 0.0, 0.6, 1.4),
}
CINCO = ["#######", "#######", "##.....", "######.", "#######", ".....##", ".....##", "##...##", "#######", ".#####."]
c = Chefe("mr_5", PALETA)
cx, bastao = c.caixa, c.bastao


def bomba(g, x, y, z, r=3.4):
    """Botão em forma de bombinha, com pavio aceso."""
    cx(g, "Bomba", (x, y, z), (r, r * 0.7, r), r * 0.28)
    cx(g, "Pavio", (x + r * 0.3, y - 0.2, z + r * 0.75), (r * 0.36, r * 0.36, r * 0.6), 0)


# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (42, 24, 14))
cx(q, "Sapato", (0, 0, 106), (43, 25, 5), 0.6)
cx(q, "Ouro", (0, -13.0, 106), (8, 1.8, 6), 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.5, 0, 96), q)
    cx(p, "Calça", (s * 12.5, 0, 72), (20.5, 22, 47), 1.0, topo=(1.06, 1.08))
    cx(p, "Calça", (s * 12.5, 0.4, 31), (19.5, 21, 40), 1.0)
    cx(p, "Calça luz", (s * 12.5, -10.8, 34), (1.4, 1.4, 36), 0)
    cx(p, "Calça luz", (s * 12.5, 0.4, 13), (21, 22.4, 4), 0.5)
    cx(p, "Sapato", (s * 12.5, -4, 7.5), (19.5, 31, 9), 1.2, topo=(0.94, 0.86), desl=(0, 2))
    cx(p, "Sapato", (s * 12.5, -20.6, 6), (15.5, 9, 6.6), 1.1, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Ouro", (s * 12.5, -23.4, 5.2), (12, 3.6, 4.2), 0.7)                   # biqueira: chute que explode
    cx(p, "Sola", (s * 12.5, -5, 1.6), (20.5, 37, 3.2), 0.4)

# ------------------------------------------------------------------ tronco: camisa, lenço e sobretudo comprido
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 120), (38, 21, 30))
cx(t, "Camisa", (0, 0, 143), (50, 24, 24), 1.4)
cx(t, "Pele", (0, 1, 159), (17, 16, 12), 1.0)
for s in (-1, 1):
    cx(t, "Sobretudo", (s * 16, -13.6, 137), (22, 5, 36), 0.9)                  # peito trespassado
    cx(t, "Sobretudo", (s * 19.5, -13.8, 88), (19, 5, 62), 0.9, topo=(1, 1), desl=(s * -2, 0))      # aba da frente, aberta embaixo
    cx(t, "Sobretudo", (s * 29.5, 0, 107), (5, 29, 98), 1.0, desl=(s * -1.6, 0))
    cx(t, "Sobretudo luz", (s * 9.5, -17.0, 143), (10, 3, 25), 0.8, (0, s * 17, 0), topo=(1.35, 1))   # lapela
    cx(t, "Sobretudo", (s * 21, 0, 156), (24, 29, 5), 1.0, (0, s * 9, 0))
    cx(t, "Sobretudo sombra", (s * 29, 0.2, 158), (10, 19, 2.6), 0.5, (0, s * 9, 0))        # passante do ombro
    cx(t, "Ouro", (s * 24.6, 0.2, 160.2), (2.8, 2.8, 1.6), 0.3, (0, s * 9, 0))
    cx(t, "Sobretudo luz", (s * 12.4, 6, 161.5), (5, 19, 11), 0.9, (0, s * 14, 0))         # gola levantada
    for z in (115, 126.5):
        bomba(t, s * 11, -17.6, z, 6.4)
    cx(t, "Sobretudo sombra", (s * 20.5, -16.6, 87), (11, 1.4, 3), 0.4)            # bolso
    cx(t, "Sobretudo sombra", (s * 18.4, -16.4, 59.4), (20, 1.0, 1.4), 0)
cx(t, "Sobretudo", (0, 14.4, 107), (58, 5, 98), 1.0, topo=(0.95, 1), desl=(0, -1))
cx(t, "Forro", (0, 11.2, 80), (52, 1.2, 42), 0)
cx(t, "Sobretudo luz", (0, 14.6, 161.5), (27, 5, 11), 0.9)
cx(t, "Sobretudo sombra", (0, 17.3, 78), (1.6, 1.0, 40), 0)
cx(t, "Sobretudo sombra", (0, 0, 106.5), (62.5, 35, 6), 0.7)                      # cinto do sobretudo
cx(t, "Ouro", (0, -18.0, 106.5), (10, 1.8, 8), 0.5)
cx(t, "Sobretudo sombra", (0, -18.6, 106.5), (6, 1.2, 4.4), 0)
c.desenho(t, "Número", CINCO, (0, 17.2, 136), 2.9, 1.0)                             # o "5" nas costas
for k in range(3):                                                             # lenço rosa em babados
    cx(t, "Lenço" if k % 2 else "Lenço luz", (0, -15.6 - k * 0.9, 152.5 - k * 6.5), (13 + k * 2.4, 5.2, 7.5), 1.0, topo=(0.75, 0.9))
cx(t, "Lenço sombra", (0, -13.4, 156.8), (18, 6, 4.4), 0.9)
cx(t, "Ouro", (0, -18.8, 155.2), (3.2, 1.6, 3.2), 0.5)

# ------------------------------------------------------------------ braços: "5" no ombro direito
for s in (-1, 1):
    b = c.grupo("Braço", (s * 35, 0, 149), t)
    cx(b, "Sobretudo", (s * 39.5, 0, 137), (18.5, 21, 32), 1.3, topo=(1.06, 1.06))
    cx(b, "Sobretudo", (s * 39.8, 0, 109), (17.5, 19.5, 27), 1.1)
    cx(b, "Sobretudo sombra", (s * 39.8, 0, 121.8), (18.4, 20.4, 1.5), 0)
    cx(b, "Sobretudo luz", (s * 39.8, 0, 98), (19.8, 21.8, 7), 0.8)
    bomba(b, s * 50.0, -2, 98, 5.4)
    if s == -1:
        for y, linha in enumerate(CINCO):
            for x, ponto in enumerate(linha):
                if ponto == "#":
                    cx(b, "Número", (-49.4, (3 - x) * 1.25, 146.5 - y * 1.35), (0.9, 1.27, 1.37), 0)
    m = c.mao(b, s, "Pele", (39.8, 94), "Pele luz")
    if s == -1:                                                                # a melequinha explosiva, na ponta do dedo
        cx(m, "Pele", (-39.8, -10.6, 74.5), (4, 4.2, 9), 0.7)

# ------------------------------------------------------------------ cabeça: óculos escuros e dreads espetados
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-6)
cx(h, "Armação", (0, -16.4, 183.6), (31.6, 2.4, 2.6), 0.4)
for s in (-1, 1):
    cx(h, "Armação", (s * 8.0, -16.6, 181.6), (13.4, 2.4, 9.2), 0.8)
    cx(h, "Lente", (s * 8.0, -17.9, 181.4), (11.4, 0.9, 7.2), 0.3)
    cx(h, "Reflexo", (s * 8.0 - 2.6, -18.5, 182.4), (1.5, 0.5, 5), 0, (0, 28, 0))
    cx(h, "Armação", (s * 15.9, -6.4, 184), (1.8, 19, 2.4), 0)
    cx(h, "Pele sombra", (s * 9.6, -14.7, 171.6), (1.1, 0.8, 7), 0, (0, s * -18, 0))
    cx(h, "Ouro", (s * 17.8, 0.4, 173.6), (1.8, 3.2, 3.4), 0.4)
cx(h, "Lábio", (0, -15.2, 171.0), (13, 2.4, 2.4), 0.5)
cx(h, "Boca", (0, -15.2, 169.3), (13.6, 1.4, 1.1), 0)
cx(h, "Lábio", (0, -15.2, 167.6), (11.4, 2.6, 2.5), 0.5)
cx(h, "Cabelo", (0, 1.5, 196.6), (31, 28.5, 4.6), 1.0)
cx(h, "Cabelo", (0, 14.2, 184), (30.5, 4.6, 26), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.2, 4.5, 190), (2.8, 20, 12), 0.7)
u = c.rng.uniform
for i in range(5):                                                             # dreads: gomos que saem do couro cabeludo e afinam
    for k in range(5):
        x, y = (i - 2) * 6.4, -10.5 + k * 6.2
        bastao(h, "Cabelo luz" if (i + k) % 3 == 0 else "Cabelo", (x, y, 197.5), (x * 1.22 + u(-1, 1), y * 1.2 + u(-1, 1), 205.5 + u(-1.5, 1)), 4.4, 0.8)
        cx(h, "Cabelo", (x * 1.26, y * 1.24, 206.4 + u(-1, 0.6)), (3.0, 3.0, 3.6), 0.6, (u(-20, 20), u(-20, 20), 0))
for i in range(5):
    x = (i - 2) * 6.2
    for z in (192, 183, 174):
        bastao(h, "Cabelo luz" if (i + z) % 2 else "Cabelo", (x, 15, z), (x * 1.15, 21.5 + u(-1, 1), z - 1.5), 4.2, 0.8)
    if i in (0, 4):
        for y in (-3, 4, 11):
            bastao(h, "Cabelo", (x * 1.2, y, 191), (x * 1.62, y + u(-1, 1), 193.5 + u(-1, 1)), 4.2, 0.8)
    bastao(h, "Cabelo", (x, -13, 197), (x * 1.1, -19, 198.5 + u(-0.5, 1)), 4.2, 0.8)

c.gerar()
