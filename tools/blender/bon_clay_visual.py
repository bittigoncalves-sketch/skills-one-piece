# -*- coding: utf-8 -*-
"""
MR. 2 BON CLAY, Bentham (Alabasta), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_bon_clay_ref.glb

    blender -b -P tools/blender/bon_clay_visual.py

Conferido em https://daddyjim.com/one-piece/character/Bentham (texto): 2,38 m, traje de balé com cisnes, casacão rosa sobre roupa azul medieval, dois
cisnes de pescoço curvado em forma de 2, pernas nuas e peludas, corpo musculoso, maquiagem pesada e sorriso largo.
Cabelo preto curto, sapatilha com fitas e a cauda de penas: interpretação nossa, sem fonte lida.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "efc09a", "Pele sombra": "c78f6b", "Pele luz": "f6d0ae", "Pelos": "5a3b2c", "Blush": "ee7f86", "Batom": "c81e4a", "Boca": "5a1626", "Dente": "fffaf0",
    "Olho": "fff9f0", "Íris": "33222a", "Pupila": "120c10", "Sombra azul": "4f78d8", "Cílio": "17131a", "Cabelo": "1e1a24", "Cabelo luz": "38323f",
    "Casaco": "f27fae", "Casaco sombra": "cf5b8e", "Casaco luz": "ffa9c9", "Forro": "8a2f63",
    "Azul": "3569c4", "Azul escuro": "23478f", "Azul claro": "79a9ee", "Ouro": ("efb236", 0.45, 0.35), "Renda": "fdf6ee", "Renda sombra": "d9d2da",
    "Cisne": "ffffff", "Cisne sombra": "d5dbe6", "Bico": "f08a24", "Sapatilha": "f59bbd", "Fita": "d14a83", "Sola": "a83a68",
}
c = Chefe("bon_clay", PALETA)
cx, bastao = c.caixa, c.bastao


def babado(g, z, raio_x, raio_y, y0, n, tam):
    """Renda em volta do corpo: gomos alternados."""
    import math
    for i in range(n):
        a = 2 * math.pi * i / n
        cx(g, "Renda" if i % 2 else "Renda sombra", (raio_x * math.cos(a), y0 + raio_y * math.sin(a), z), tam, 0.5, (0, 0, math.degrees(a) + 90))


# ------------------------------------------------------------------ quadril: calção bufante e saiote de renda
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Azul escuro", (0, 0, 97), (43, 25, 14))
cx(q, "Ouro", (0, 0, 105.5), (43, 25, 5), 0.7)
babado(q, 100, 25, 16.5, 0, 18, (8.6, 3, 7))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.5, 0, 95), q)
    cx(p, "Azul", (s * 13.5, 0, 81), (25, 26, 26), 2.4, topo=(0.9, 0.94))       # bufante
    for k in (-1, 0, 1):
        cx(p, "Azul claro", (s * 13.5 + k * 7.6, -13.0, 81), (2.6, 1.6, 23), 0.4)
        cx(p, "Azul claro", (s * 13.5 + k * 7.6, 13.0, 81), (2.6, 1.6, 23), 0.4)
        cx(p, "Azul claro", (s * 26.2, k * 7.6, 81), (1.6, 2.6, 23), 0.4)
    cx(p, "Ouro", (s * 13, 0, 67.4), (21, 22, 3.4), 0.6)
    cx(p, "Pele", (s * 13, 0, 56), (17, 18.5, 23), 1.2, topo=(1.12, 1.1))
    cx(p, "Pele", (s * 13, 0.6, 32), (15, 17, 28), 1.2, topo=(1.1, 1.1))
    cx(p, "Pele luz", (s * 13, -9.0, 47), (9, 2.4, 7), 0.8)                    # joelho
    cx(p, "Pele", (s * 13, 8.2, 36), (10.5, 4, 15), 1.2)                       # panturrilha
    for k in range(16):                                                        # pernas peludas
        a, z = c.rng.uniform(-6.5, 6.5), 25 + k * 2.4
        if abs(z - 47) > 4:
            cx(p, "Pelos", (s * 13 + a, -9.1 - max(0, (z - 40)) * 0.02, z), (0.8, 1.0, 2.4), 0, (0, c.rng.uniform(-30, 30), 0))
    for k in range(5):
        cx(p, "Pelos", (s * 21.4, c.rng.uniform(-6, 6), 25 + k * 7.5), (1.0, 0.8, 2.4), 0)
    cx(p, "Sapatilha", (s * 13, -2.4, 8.5), (16.5, 26, 11), 1.4, topo=(0.92, 0.8), desl=(0, 2.4))
    cx(p, "Sapatilha", (s * 13, -18, 6), (12.5, 10, 8), 1.4, topo=(0.8, 0.7), desl=(0, 1.4))
    cx(p, "Fita", (s * 13, -23.4, 5), (8.5, 3, 6), 0.8)                         # ponta dura
    cx(p, "Sola", (s * 13, -4, 1.5), (15.5, 33, 3), 0.4)
    cx(p, "Fita", (s * 13, 0.4, 15), (16.4, 18.2, 2.8), 0.4)
    for z, g in ((20.5, 16), (26, -16)):
        cx(p, "Fita", (s * 13, 0.6, z), (16.6, 18.6, 2.4), 0, (0, g, 0))
    cx(p, "Fita", (s * 13, -9.6, 29.5), (8, 2.4, 3.6), 0.6)
    cx(p, "Fita", (s * 13, -10.6, 29.5), (2.8, 2, 2.8), 0.4)

# ------------------------------------------------------------------ tronco: gibão azul e casacão rosa
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Azul", (0, 0, 120), (38, 22, 28))
cx(t, "Azul", (0, 0, 143), (52, 25, 24), 1.4)
cx(t, "Pele", (0, 1, 159), (17, 16, 12))
cx(t, "Azul escuro", (0, -12.2, 130), (13, 2.4, 47), 0.5)
for k in range(5):
    z = 111.5 + k * 9
    cx(t, "Ouro", (0, -13.6, z), (2.8, 1.8, 2.8), 0.4)
    for s in (-1, 1):
        cx(t, "Azul claro", (s * 7.4, -12.8, z), (7.5, 2.0, 1.8), 0, (0, s * -14, 0))       # alamares
babado(t, 154.5, 13, 11.5, 0, 16, (6, 4, 7))
babado(t, 159, 11, 10, 1, 14, (5.4, 3.4, 5))
cx(t, "Casaco", (0, 15, 113), (62, 5.6, 82), 1.0, topo=(0.94, 1), desl=(0, -1))
cx(t, "Forro", (0, 11.8, 90), (56, 1.2, 36), 0)
for s in (-1, 1):
    cx(t, "Casaco", (s * 30, 0.5, 113), (5, 29, 82), 1.0, desl=(s * -1.4, 0))
    cx(t, "Casaco", (s * 23.5, -14, 113), (15, 5, 82), 1.0, desl=(s * -0.6, 0))
    cx(t, "Casaco luz", (s * 16.4, -15.0, 113), (3.4, 5.4, 82), 0.6)            # vista
    cx(t, "Casaco luz", (s * 15.5, -16.4, 145), (9, 3, 19), 0.7, (0, s * 14, 0))           # lapela
    cx(t, "Casaco", (s * 21, 0.5, 155.5), (22, 30, 5.4), 1.0, (0, s * 8, 0))
    for z in (84, 96, 108):
        cx(t, "Ouro", (s * 24.5, -17.0, z), (3, 1.4, 3), 0.4)
    cx(t, "Casaco sombra", (s * 14, 18.2, 104), (1.6, 1.2, 62), 0)
cx(t, "Renda", (0, 15.4, 72.5), (64, 6.6, 4.6), 0.7)
for s in (-1, 1):
    cx(t, "Renda", (s * 30.4, 0.5, 72.5), (6.2, 30, 4.6), 0.7)
    cx(t, "Renda", (s * 23.5, -14.2, 72.5), (16, 6, 4.6), 0.7)
# cauda de penas do cisne nas costas
for fila, (n, z, comp) in enumerate(((5, 88, 24), (4, 99, 22), (3, 110, 20))):
    for i in range(n):
        x = (i - (n - 1) / 2) * 9
        cx(t, "Cisne" if (i + fila) % 2 else "Cisne sombra", (x, 19.4 + fila * 1.5, z), (8.2, 2.4, comp), 0.9, (8, x * -0.8, 0), topo=(1.25, 1))
# dois cisnes: saem das costas, sobem por trás dos ombros e curvam para a frente em forma de 2
for s in (-1, 1):
    cx(t, "Cisne", (s * 22, 21.5, 141), (17, 11, 22), 2.0, (0, s * 12, 0), topo=(0.8, 0.8))
    for k in range(3):
        cx(t, "Cisne sombra" if k % 2 else "Cisne", (s * (31 + k * 1.6), 22.5, 146 - k * 7), (13 - k * 2, 3.6, 5.6), 0.8, (0, s * (-34 - k * 6), 0))     # asa
    pesc = [(22, 21, 150), (26, 25, 160), (28.5, 25, 171), (28.5, 20.5, 181), (28.5, 12, 186.5), (28.5, 2.5, 186)]
    c.curva(t, "Cisne", [(s * x, y, z) for x, y, z in pesc], (10, 8.6, 7.6, 7.2, 7.2, 7.6), 1.0)
    cx(t, "Cisne", (s * 28.5, -1.5, 185.5), (9.4, 11, 9.4), 1.4)
    cx(t, "Bico", (s * 28.5, -10.4, 183.6), (5.4, 8.5, 3.6), 0.7, topo=(0.8, 0.9))
    cx(t, "Pupila", (s * 28.5, -6.6, 185.6), (6.4, 1.6, 3), 0.3)
    for l in (-1, 1):
        cx(t, "Pupila", (s * 28.5 + l * 4.8, -3.4, 187), (0.8, 2.2, 2.2), 0)

# ------------------------------------------------------------------ braços
for s in (-1, 1):
    b = c.grupo("Braço", (s * 35, 0, 149), t)
    cx(b, "Casaco", (s * 40.5, 0, 145), (23, 25, 18), 2.4)                      # manga bufante
    for k in (-1, 0, 1):
        cx(b, "Casaco luz", (s * 40.5 + k * 7, 0, 145), (2.4, 25.8, 15), 0.5)
    cx(b, "Ouro", (s * 40.5, 0, 134.8), (18.6, 20.6, 3), 0.5)
    cx(b, "Casaco", (s * 40.5, 0, 123), (16.8, 18.6, 22), 1.1)
    cx(b, "Casaco", (s * 40.8, 0, 105), (16.8, 18.6, 18), 1.1, topo=(0.94, 0.94))
    cx(b, "Casaco sombra", (s * 40.8, 0, 113.6), (17.4, 19.2, 1.4), 0)
    cx(b, "Ouro", (s * 40.8, 0, 97.4), (18.6, 20.4, 2.8), 0.4)
    for k in range(4):
        cx(b, "Renda" if k % 2 else "Renda sombra", (s * 40.8 + (k - 1.5) * 5, -9.6, 93.6), (5, 3.4, 6), 0.6)
        cx(b, "Renda sombra" if k % 2 else "Renda", (s * 40.8 + (k - 1.5) * 5, 9.6, 93.6), (5, 3.4, 6), 0.6)
        cx(b, "Renda" if k % 2 else "Renda sombra", (s * 50.4, (k - 1.5) * 5, 93.6), (3.4, 5, 6), 0.6)
    m = c.mao(b, s, "Pele", (40.8, 93))
    for k in range(4):
        cx(m, "Batom", (s * 45.6, -7.0 + k * 4.4, 71.2), (2.4, 2.6, 3.4), 0)      # unhas

# ------------------------------------------------------------------ cabeça: maquiagem e sorriso
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=7)
for s in (-1, 1):
    cx(h, "Sombra azul", (s * 7.6, -15.0, 188.0), (10.6, 1.4, 3.6), 0, (0, s * 7, 0))
    cx(h, "Cabelo", (s * 8.0, -15.6, 192.2), (10.5, 2.0, 1.6), 0.3, (0, s * 14, 0))        # sobrancelha fina e arqueada
    for k in range(3):                                                         # cílios
        cx(h, "Cílio", (s * (9.2 + k * 2.2), -16.2, 187.0 + k * 0.5), (1.0, 1.8, 3.4), 0, (0, s * (16 + k * 16), 0))
        cx(h, "Cílio", (s * (8.6 + k * 2.2), -15.8, 180.2), (0.9, 1.2, 2.2), 0, (0, s * (-10 - k * 14), 0))
    cx(h, "Blush", (s * 10.8, -14.6, 175.4), (6.4, 1.2, 5.2), 0.4)
    cx(h, "Batom", (s * 9.6, -15.2, 173.4), (4.4, 1.8, 2.4), 0, (0, s * -38, 0))             # canto do sorriso
    cx(h, "Cabelo", (s * 15.4, 3, 189), (3.4, 25, 17), 0.9)
    cx(h, "Cabelo", (s * 15.8, -8.4, 184), (3.0, 6, 12), 0.7, topo=(1, 1.3))
    cx(h, "Ouro", (s * 17.8, 0.6, 173.6), (1.8, 3.4, 3.4), 0.4)
cx(h, "Boca", (0, -14.9, 169.8), (17.5, 1.0, 6.2), 0)
cx(h, "Dente", (0, -15.3, 170.9), (15.5, 0.9, 2.4), 0)
cx(h, "Dente", (0, -15.3, 168.2), (13.5, 0.9, 1.8), 0)
cx(h, "Batom", (0, -15.5, 173.0), (17, 2.0, 1.8), 0.4)
cx(h, "Batom", (0, -15.5, 166.2), (14.5, 2.2, 2.4), 0.5)
cx(h, "Cabelo", (0, 14.6, 182), (31, 5, 32), 1.2)
cx(h, "Cabelo", (0, 1, 198.5), (32.5, 31, 7), 1.4, topo=(0.9, 0.9))
for i in range(6):
    x = (i - 2.5) * 5.3
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, -14.6, 196.6), (5.0, 3.6, 7), 0.7, (0, x * -1.2, 0), topo=(1.05, 1))       # franja curta
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 17.4, 180 - (i % 2) * 2), (4.8, 2.6, 27), 0.6)
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 1, 202.4 - abs(x) * 0.08), (4.6, 24, 2.8), 0.6)

c.gerar()
