# -*- coding: utf-8 -*-
"""
BELLAMY, o Hiena (Jaya), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_bellamy_ref.glb

    blender -b -P tools/blender/bellamy_visual.py

Conferido em https://daddyjim.com/one-piece/character/Bellamy (texto): cabelo loiro curto e bagunçado, sorriso largo com a língua de fora, cicatriz na
sobrancelha direita, casaco de capitão, blusa rosa sem mangas, faixa verde marcada, calça branca, olhos tatuados nos braços, 2,40 m.
Canelas em MOLA (fruta Bane Bane), sempre à vista: os dois golpes dele saltam delas. Cor do casaco e o brinco: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "e3a678", "Pele sombra": "b67a52", "Pele luz": "efb98d", "Olho": "fff9ec", "Íris": "3a6fb5", "Pupila": "15110f", "Cicatriz": "9b4a3c",
    "Cabelo": "f0c63c", "Cabelo luz": "ffe07a", "Cabelo sombra": "c89a24", "Boca": "4a1620", "Dente": "fffbee", "Língua": "e2566a", "Língua luz": "f07f8c",
    "Blusa": "f08bb0", "Blusa sombra": "cc6790", "Casaco": "2d4f86", "Casaco luz": "4470b0", "Forro": "b5343c", "Ouro": ("efb236", 0.45, 0.35),
    "Pelo": "f3ead6", "Pelo sombra": "d3c6a8", "Faixa": "2f9e56", "Faixa luz": "5cc67e", "Faixa marca": "17603a",
    "Calça": "f4f1ea", "Calça sombra": "cfcabd", "Tatuagem": "23304f", "Mola": ("aab4c2", 0.55, 0.3), "Mola luz": ("dfe6ee", 0.5, 0.25), "Mola escura": ("646d7c", 0.5, 0.4),
    "Sapato": "3a2720", "Sola": "1f1613",
}
OLHO = ["...####...", ".##....##.", "#...##...#", "#..####..#", "#...##...#", ".##....##.", "...####..."]
c = Chefe("bellamy", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (43, 26, 14))
cx(q, "Faixa", (0, 0, 106), (45, 28, 10), 1.0)
for k in range(5):                                                             # a faixa é marcada
    cx(q, "Faixa marca", (-16 + k * 8, -14.2, 106), (3.6, 1.2, 5.4), 0, (0, 35, 0))
    cx(q, "Faixa marca", (-16 + k * 8, 14.2, 106), (3.6, 1.2, 5.4), 0, (0, 35, 0))
cx(q, "Faixa luz", (-15, -15.2, 105), (9, 4, 9), 0.9)
cx(q, "Faixa", (-17.5, -15.0, 88), (8, 2.6, 28), 0.7, (0, 6, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (-10.5, -14.8, 91), (7, 2.4, 22), 0.7, (0, -7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.5, 0, 96), q)
    cx(p, "Calça", (s * 13, 0, 73), (22.5, 24, 46), 1.4, topo=(0.98, 1.02))
    cx(p, "Calça", (s * 13, 0, 49), (24.5, 25.5, 10), 1.6)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 13 + k * 6, -12.4, 62), (1.5, 1.2, 28), 0, (0, k * 5, 0))
    cx(p, "Calça sombra", (s * 13, 0, 43.4), (21.5, 22.5, 3), 0.5)
    cx(p, "Mola escura", (s * 13, 0, 26), (7, 7, 34), 0.5)                       # eixo por dentro
    for k in range(6):                                                         # espiras: anel aberto, inclinado para ler como mola
        z, g = 14.4 + k * 5.0, 9
        for l in (-1, 1):
            cx(p, "Mola luz" if l < 0 else "Mola", (s * 13, l * 8.6, z + l * 0.9), (20.4, 3.2, 3.0), 0.5, (0, g * l, 0))
            cx(p, "Mola", (s * 13 + l * 8.6, 0, z - l * 1.3), (3.2, 17.2, 3.0), 0.5)
    cx(p, "Sapato", (s * 13, -4, 7), (19, 31, 8), 1.2, topo=(0.92, 0.84), desl=(0, 2))
    cx(p, "Sapato", (s * 13, -20.5, 6), (15.5, 9, 6.6), 1.2, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Ouro", (s * 13, -10.5, 11.4), (10, 5, 1.8), 0.4)
    cx(p, "Sola", (s * 13, -5, 1.6), (20, 36, 3.2), 0.4)

# ------------------------------------------------------------------ tronco: blusa rosa justa, peito largo
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Blusa", (0, 0, 120), (39, 22, 28))
cx(t, "Blusa", (0, 0, 142), (54, 26, 22), 1.5)
cx(t, "Pele", (0, 0, 153.5), (46, 22, 5), 1.4)
cx(t, "Pele", (0, 1, 159), (19, 18, 12), 1.0)
cx(t, "Pele", (0, -11.6, 149.5), (20, 4, 9), 0.9, topo=(1.3, 1))                   # decote
cx(t, "Pele sombra", (0, -13.8, 148.6), (1.4, 0.8, 7), 0)
for s in (-1, 1):
    cx(t, "Blusa", (s * 9.6, -13.0, 140), (17, 3, 12), 1.2)                     # peitoral
    cx(t, "Blusa sombra", (s * 9.6, -13.0, 133.2), (16, 1.6, 1.6), 0, (0, s * -5, 0))
    cx(t, "Blusa sombra", (s * 6, -11.4, 121), (1.2, 1.0, 20), 0)
    cx(t, "Pele", (s * 12, 1, 157), (13, 15, 6), 1.2, (0, s * 20, 0))
cx(t, "Blusa sombra", (0, -11.4, 124), (24, 1.0, 1.2), 0)
# casaco de capitão jogado nos ombros, gola de pelo; mangas vazias
cx(t, "Casaco", (0, 18.2, 104), (80, 6, 98), 1.2, topo=(0.86, 1), desl=(0, -5))
cx(t, "Forro", (0, 14.8, 103), (74, 1.2, 94), 0, topo=(0.86, 1), desl=(0, -5))
cx(t, "Ouro", (0, 18.4, 58), (81, 6.6, 3), 0.4)
for s in (-1, 1):
    cx(t, "Casaco", (s * 40, 13.5, 104), (5, 14, 97), 1.0, desl=(s * -5, -3))
    cx(t, "Casaco", (s * 32, 3, 157), (26, 28, 6), 1.2, (0, s * 13, 0))
    cx(t, "Ouro", (s * 38, 2.6, 159), (15, 20, 3.2), 0.6, (0, s * 13, 0))        # dragona
    for k in range(4):
        cx(t, "Ouro", (s * 45.4, -5 + k * 5, 153.6), (2.2, 2.8, 6), 0.3)
    cx(t, "Casaco", (s * 53, 14, 122), (11, 13, 60), 1.2, (0, s * -6, 0), topo=(1.15, 1.1), desl=(s * -4, 0))
    cx(t, "Ouro", (s * 55.4, 14, 97), (12.8, 14.8, 3), 0.5, (0, s * -6, 0))
    cx(t, "Casaco luz", (s * 13, 21.4, 101), (2, 1.2, 92), 0, desl=(s * -2, -5))
pelo(t, ["Pelo", "Pelo", "Pelo sombra"], [(-23, -11, 153), (-28, 0, 162), (-23, 13, 164), (0, 17.5, 165), (23, 13, 164), (28, 0, 162), (23, -11, 153)], (8, 8, 8), 4.0, 0.25)

# ------------------------------------------------------------------ braços nus, com o olho tatuado e braçadeira de mola
for s in (-1, 1):
    b = c.grupo("Braço", (s * 35, 0, 149), t)
    cx(b, "Pele", (s * 40, 0, 145), (18, 21, 16), 1.8)
    cx(b, "Pele", (s * 40, 0, 129), (15.5, 17.5, 24), 1.2)
    cx(b, "Pele luz", (s * 40.4, -8.4, 131), (11.5, 3.2, 13), 1.0)
    cx(b, "Pele", (s * 40.4, 0, 107), (15, 17, 26), 1.2, topo=(1.06, 1.06))
    for y in range(7):                                                         # olho no lado de fora do braço
        for x, ponto in enumerate(OLHO[y]):
            if ponto == "#":
                cx(b, "Tatuagem", (s * 48.0, (x - 4.5) * 1.45, 131.5 - (y - 3) * 1.6), (0.9, 1.47, 1.62), 0)
    for k in range(3):
        cx(b, "Mola" if k % 2 else "Mola luz", (s * 40.4, 0, 98 + k * 4.2), (18.2, 20.2, 2.4), 0.5, (0, s * 7, 0))
    c.mao(b, s, "Pele", (40.4, 94), "Pele luz")

# ------------------------------------------------------------------ cabeça: riso de hiena, língua de fora, cabelo loiro bagunçado
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-9)
cx(h, "Boca", (0, -14.8, 170.0), (21, 1.2, 7.6), 0)
for s in (-1, 1):
    cx(h, "Boca", (s * 11.0, -14.7, 172.6), (2.6, 1.2, 3.6), 0, (0, s * 20, 0))
    cx(h, "Pele sombra", (s * 13.4, -14.7, 172), (1.1, 0.8, 8), 0, (0, s * -12, 0))
for k in range(6):
    cx(h, "Dente", ((k - 2.5) * 3.45, -15.4, 172.9), (3.25, 0.9, 3.2), 0)
    if k in (0, 1, 5):
        cx(h, "Dente", ((k - 2.5) * 3.0, -15.4, 167.9), (2.7, 0.9, 1.9), 0)
cx(h, "Língua", (2.6, -17.4, 168.6), (8.4, 6, 2.6), 0.6)
cx(h, "Língua", (2.8, -20.2, 163.8), (8.2, 2.8, 10), 1.0, topo=(1, 1))
cx(h, "Língua luz", (2.8, -21.7, 164.6), (1.6, 0.8, 7), 0)
for d in (-1.6, 1.6):                                                          # cicatriz na sobrancelha direita
    cx(h, "Cicatriz", (-8.6 + d, -16.6, 188.6), (1.2, 1.2, 8.5), 0, (0, 18, 0))
cx(h, "Ouro", (18.0, 0.6, 173.4), (1.8, 3.4, 3.6), 0.4)
cx(h, "Cabelo", (0, 1.5, 197), (31.5, 29, 6), 1.2)
cx(h, "Cabelo", (0, 14.4, 184), (31, 5, 27), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.4, 5, 189.5), (3.2, 20, 14), 0.9)
    cx(h, "Cabelo sombra", (s * 15.4, -5.6, 184.5), (2.6, 5, 9), 0.6)
CORES = ["Cabelo", "Cabelo", "Cabelo luz", "Cabelo sombra"]
for i in range(6):
    for k in range(5):                                                         # tufos espetados para todo lado
        x, y = (i - 2.5) * 5.4, -11.5 + k * 6.0
        cx(h, CORES[c.rng.randrange(4)], (x, y, 201 + c.rng.uniform(-1, 1.5)), (6.2, 6.6, 9), 0.8,
           (-y * 1.7 + c.rng.uniform(-12, 12), x * 1.9 + c.rng.uniform(-12, 12), 0), topo=(0.45, 0.45))
for i in range(6):
    x = (i - 2.5) * 5.2
    cx(h, CORES[i % 3], (x, -15.2, 195.6), (5.4, 4.6, 7.5), 0.7, (180 + c.rng.uniform(-10, 10), x * 1.4, 0), topo=(0.4, 0.5))
    cx(h, CORES[(i + 1) % 4], (x, 17.4, 176 + c.rng.uniform(-3, 3)), (5.6, 4.4, 12), 0.7, (165, x * 1.5, 0), topo=(0.45, 0.5))

c.gerar()
