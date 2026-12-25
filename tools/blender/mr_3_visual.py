# -*- coding: utf-8 -*-
"""
MR. 3, Galdino (Little Garden), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mr_3_ref.glb

    blender -b -P tools/blender/mr_3_visual.py

Conferido em https://daddyjim.com/one-piece/character/Galdino (texto): magro e franzino, cabelo penteado com o coque em forma de "3", "3" no colete e
no aro de cima dos óculos, Log Pose no pulso esquerdo. Cores, casaca, calça listrada, bigode e a cera nas mãos (Doru Doru): interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "f1cfae", "Pele sombra": "c9a07d", "Olho": "fffaf0", "Íris": "4a5a7a", "Pupila": "15110f", "Boca": "6a2a2c",
    "Cabelo": "2a2530", "Cabelo luz": "4a4355", "Armação": "e8a92c", "Lente": ("cfe6f2", 0.1, 0.2),
    "Casaca": "3f6fae", "Casaca luz": "5f92d2", "Casaca sombra": "2b4d7d", "Colete": "f0b93a", "Colete sombra": "c48e22", "Número": "b8323a",
    "Camisa": "fbf5e8", "Laço": "b8323a", "Laço luz": "dc525a", "Calça": "f4efe2", "Listra": "5f92d2", "Sapato": "5a3524", "Sola": "24181a", "Ouro": ("efb236", 0.45, 0.35),
    "Cera": ("fff6dc", 0.0, 0.35), "Cera sombra": ("e6d7ae", 0.0, 0.4), "Couro": "5a3524", "Vidro": ("9fd8e8", 0.2, 0.2), "Agulha": "c2263a",
}
TRES = ["#####.", "....##", "....##", ".####.", "....##", "....##", "#####."]
c = Chefe("mr_3", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas finas, calça listrada
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (35, 21, 13))
cx(q, "Couro", (0, 0, 105.5), (36, 22, 4.6), 0.6)
cx(q, "Ouro", (0, -11.6, 105.5), (7, 1.6, 5.4), 0.4)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 10.5, 0, 96), q)
    cx(p, "Calça", (s * 10.6, 0, 72), (16.5, 18, 47), 1.0, topo=(1.06, 1.08))
    cx(p, "Calça", (s * 10.6, 0.4, 32), (15.5, 17, 40), 1.0)
    for x in (-5, 0, 5):
        for l in (-1, 1):
            cx(p, "Listra", (s * 10.6 + x, l * 9.0, 72), (2.0, 1.2, 45), 0)
            cx(p, "Listra", (s * 10.6 + x, 0.4 + l * 8.4, 32), (2.0, 1.2, 38), 0)
    for y in (-5, 0, 5):
        cx(p, "Listra", (s * 19.0, y, 72), (1.2, 2.0, 45), 0)
        cx(p, "Listra", (s * 18.4, y, 32), (1.2, 2.0, 38), 0)
    cx(p, "Sapato", (s * 10.6, -4, 7.5), (16, 28, 9), 1.2, topo=(0.94, 0.84), desl=(0, 2))
    cx(p, "Sapato", (s * 10.6, -20, 6.4), (12, 10, 6), 1.1, topo=(0.7, 0.7), desl=(0, 1))
    cx(p, "Ouro", (s * 10.6, -13.6, 11.4), (7, 3, 2.4), 0.4, (22, 0, 0))
    cx(p, "Sola", (s * 10.6, -5, 1.6), (17, 35, 3.2), 0.4)

# ------------------------------------------------------------------ tronco: colete com o "3", casaca de abas
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Colete", (0, 0, 120), (32, 18, 30))
cx(t, "Colete", (0, 0, 142), (42, 20, 22), 1.3)
cx(t, "Pele", (0, 1, 159), (14, 13.5, 13), 0.9)
cx(t, "Colete sombra", (0, -9.6, 108), (27, 1.4, 5), 0.4)
c.desenho(t, "Número", TRES, (0, -10.8, 127), 2.5, 1.0, nas_costas=False)
cx(t, "Camisa", (0, -10.6, 150), (17, 2.4, 9), 0.6, topo=(1.3, 1))
for s in (-1, 1):
    cx(t, "Casaca", (s * 17.5, -10.4, 131), (11, 4.4, 44), 0.8, topo=(1.25, 1))
    cx(t, "Casaca", (s * 22, 0, 128), (4.6, 23, 48), 0.9)
    cx(t, "Casaca", (s * 17, 0, 153.5), (21, 23, 5), 0.9, (0, s * 11, 0))
    cx(t, "Casaca luz", (s * 12.8, -13.0, 143), (6.5, 2.2, 21), 0.6, (0, s * 14, 0), topo=(1.4, 1))
    cx(t, "Camisa", (s * 5.6, -7.6, 157), (7, 9, 6), 0.7, (0, s * 20, 0))
    cx(t, "Laço", (s * 5.4, -13.2, 153), (8, 3.4, 7), 0.7, (0, s * 8, 0))
    cx(t, "Ouro", (s * 14.5, -12.9, 114), (2.6, 1.4, 2.6), 0.4)
    cx(t, "Ouro", (s * 14.5, -12.9, 122), (2.6, 1.4, 2.6), 0.4)
    cx(t, "Casaca", (s * 9.8, 14.6, 81), (16, 3.6, 50), 0.9, (5, s * -4, 0), topo=(1.2, 1))       # abas compridas
    cx(t, "Casaca luz", (s * 9.8, 18.6, 59), (15.4, 2, 3), 0.3, (5, s * -4, 0))
cx(t, "Laço luz", (0, -14.2, 153), (4.2, 3.4, 4.6), 0.7)
cx(t, "Casaca", (0, 11, 128), (44, 4.4, 48), 0.9)
cx(t, "Casaca sombra", (0, 13.4, 130), (1.5, 1.0, 42), 0)
cx(t, "Casaca luz", (0, 11, 156), (24, 5, 8), 0.8)

# ------------------------------------------------------------------ braços finos, mãos pingando cera
for s in (-1, 1):
    b = c.grupo("Braço", (s * 32, 0, 149), t)
    cx(b, "Casaca", (s * 34.4, 0, 137), (15, 17, 32), 1.2, topo=(1.08, 1.08))
    cx(b, "Casaca", (s * 34.6, 0, 110), (13.5, 15.5, 26), 1.0)
    cx(b, "Casaca sombra", (s * 34.6, 0, 122), (14.4, 16.4, 1.4), 0)
    cx(b, "Casaca luz", (s * 34.6, 0, 100), (15.6, 17.6, 5), 0.6)
    cx(b, "Camisa", (s * 34.6, 0, 96), (14, 16, 4), 0.5)
    if s == 1:                                                                 # Log Pose no pulso esquerdo
        cx(b, "Couro", (43.4, 0, 97.5), (2, 9, 4), 0.4)
        cx(b, "Vidro", (46.6, 0, 97.5), (5.4, 6.4, 6.4), 1.5)
        cx(b, "Agulha", (49.4, 0, 97.5), (0.8, 1.2, 4), 0, (30, 0, 0))
    m = c.mao(b, s, "Pele", (34.6, 93))
    cx(m, "Cera", (s * 34.6, -0.6, 80), (14.6, 18.6, 5), 1.2)
    for k in range(4):                                                         # dedos cobertos e pingos
        y = -7.0 + k * 4.4
        cx(m, "Cera" if k % 2 else "Cera sombra", (s * 34.6, y, 73.6), (12.6, 4.3, 7), 0.8)
        cx(m, "Cera", (s * (31 + (k % 2) * 6), y, 67.4 - (k % 3) * 1.6), (3.0, 3.0, 8), 0.8, topo=(1.4, 1.2))

# ------------------------------------------------------------------ cabeça: óculos de aro "3" e o coque em "3"
h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-3)
for s in (-1, 1):
    cx(h, "Armação", (s * 7.4, -17.4, 188.0), (10.6, 1.8, 1.8), 0, (0, s * 10, 0))             # aro de cima em dois arcos: um "3" deitado
    cx(h, "Armação", (s * 12.6, -17.4, 184.4), (1.8, 1.8, 6.5), 0)
    cx(h, "Armação", (s * 2.6, -17.4, 185.0), (1.8, 1.8, 5), 0)
    cx(h, "Armação", (s * 7.4, -17.4, 179.4), (11, 1.6, 1.4), 0)
    cx(h, "Armação", (s * 15.9, -7, 186), (1.4, 20, 1.6), 0)
    cx(h, "Cabelo", (s * 5.0, -16.0, 172.6), (8.5, 2.4, 2.6), 0.6, (0, s * 14, 0), topo=(1, 1))   # bigodinho
    cx(h, "Cabelo", (s * 15.3, 4.5, 188), (2.6, 20, 17), 0.8)
    cx(h, "Pele sombra", (s * 11.6, -14.6, 172), (1.0, 0.8, 9), 0, (0, s * -10, 0))              # face magra
cx(h, "Boca", (0, -14.9, 168.8), (8, 1.0, 1.6), 0, (0, -6, 0))
cx(h, "Cabelo", (0, -15.4, 163.6), (5, 2.6, 5), 0.7, topo=(1.3, 1))                             # cavanhaque
cx(h, "Cabelo", (0, 2.6, 197.4), (31, 27, 5), 1.2)
cx(h, "Cabelo", (0, 14.4, 184), (30.6, 4.6, 30), 1.2)
for i in range(6):
    x = (i - 2.5) * 4.9
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 2, 200.2), (4.4, 28, 2.4), 0.6)
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 17.0, 184), (4.4, 2.2, 28), 0.5)
for y, linha in enumerate(TRES):                                               # o coque: um "3" cheio, lido de frente e de costas
    for x, ponto in enumerate(linha):
        if ponto == "#":
            cx(h, "Cabelo luz" if (x + y) % 3 == 0 else "Cabelo", ((x - 2.5) * 4.0, 2, 226.4 - y * 4.0), (4.3, 7.5, 4.3), 0.5)

c.gerar()
