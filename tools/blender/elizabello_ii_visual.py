# -*- coding: utf-8 -*-
"""
ELIZABELLO II, o Rei Lutador de Prodence, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_elizabello_ii_ref.glb

    blender -b -P tools/blender/elizabello_ii_visual.py

Conferido em https://anibase.net/en/character/4ZE78/Elizabello-II (busca, texto): rei de Prodence, o "Rei Lutador", 4,36 m, muito musculoso, luta com o punho (o King Punch).
NENHUMA fonte de texto aberta que achamos descreve rosto e roupa. O resto é DE MEMÓRIA da obra e precisa do olho do dono: coroa, cabelo e barba loiros
crespos, manto vermelho com gola de pele branca, peito nu, luvas de boxe e calção de lutador com cinturão.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna, redondo  # noqa: E402

PALETA = {
    "Pele": "dfa87c", "Pele sombra": "ac764c", "Pele luz": "efc198", "Olho": "fffaf0", "Íris": "35507e", "Pupila": "0e1220", "Boca": "7a3428", "Dente": "fffdf4",
    "Loiro": "e2b448", "Loiro luz": "f4d078", "Loiro sombra": "b5852a", "Manto": "b32434", "Manto luz": "d2404c", "Manto sombra": "7c1523", "Arminho": "f8f5ee", "Mancha": "2a2830",
    "Ouro": ("efb93a", 0.6, 0.28), "Ouro luz": ("ffe08a", 0.5, 0.25), "Joia": ("2f8fd0", 0.3, 0.2), "Joia vermelha": ("d8283f", 0.3, 0.2),
    "Luva": "c62a30", "Luva luz": "e54e4c", "Punho": "f4efe4", "Calção": "3c4fa0", "Calção luz": "5a70c6", "Bota": "4a2c20", "Bota luz": "6e4630", "Sola": "1c1210",
}
c = Chefe("elizabello_ii", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 92))
cx(q, "Calção", (0, 0, 93), (47, 30, 16), 1.6)
cx(q, "Mancha", (0, 0, 102), (49, 32, 8), 1.0)
cx(q, "Ouro", (0, -17, 102), (20, 4, 13), 1.6)
cx(q, "Joia vermelha", (0, -19.6, 102), (7, 2, 7), 1.2)
for s in (-1, 1):
    cx(q, "Ouro", (s * 17, -16.6, 102), (7, 2.4, 7), 1.0)
    p = c.grupo("Coxa", (s * 13, 0, 90), q)
    cx(p, "Calção", (s * 14, 0, 76), (25.6, 31, 32), 1.8, topo=(0.94, 0.96))
    cx(p, "Ouro", (s * 14, 0, 61), (26.6, 32, 3.4), 0.6)
    cx(p, "Calção luz", (s * 26.8, 0, 77), (1.2, 8, 27), 0)
    cx(p, "Pele", (s * 14, 0, 49), (20, 23, 24), 1.8)
    cx(p, "Bota", (s * 14, 0, 26), (21, 24, 30), 1.4, topo=(1.06, 1.06))
    cx(p, "Bota luz", (s * 14, 0, 40), (24, 27, 5), 0.9)
    for z in (18, 25, 32):
        cx(p, "Punho", (s * 14, -12.8, z), (11, 1.2, 1.8), 0)
    cx(p, "Bota", (s * 14, -8, 7), (20, 32, 10), 1.5, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 14, -6, 1.6), (21, 38, 3.2), 0.3)

t = c.grupo("Tronco", (0, 0, 102))
cx(t, "Pele", (0, 0, 115), (43, 28, 24), 2.2)
cx(t, "Pele", (0, 0, 139), (62, 33, 28), 3.4, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 158), (25, 22, 12), 1.6)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 14, -17, 142), (25, 6, 18), 2.2)
    for z in (108, 116, 124):
        cx(t, "Pele luz", (s * 6.4, -14, z), (11, 3, 7), 1.0)
    cx(t, "Pele sombra", (s * 14, -19.4, 132.6), (22, 1.2, 1.4), 0)
    cx(t, "Manto", (s * 32, 12, 156), (30, 30, 7), 1.6, (0, s * 12, 0))
    for k in range(4):                                                               # gola de arminho
        cx(t, "Arminho", (s * (10 + k * 8.4), -14 + k * 2.4, 157 - k * 1.8), (11, 15, 11), 2.6, (0, s * 14, 0))
        cx(t, "Mancha", (s * (10 + k * 8.4), -21.8 + k * 2.4, 156 - k * 1.8), (2, 1.2, 4), 0)
    cx(t, "Arminho", (s * 37, 8, 153), (12, 28, 11), 2.6)
    cx(t, "Manto", (s * 38, 18, 112), (6, 12, 84), 1.2, (0, s * -4, 0))
cx(t, "Ouro", (0, -21, 153), (9, 4, 9), 1.4, (0, 45, 0))
cx(t, "Joia", (0, -23.4, 153), (4, 2, 4), 0.7, (0, 45, 0))
cx(t, "Arminho", (0, 19, 158), (54, 12, 11), 2.6)
cx(t, "Manto", (0, 25, 108), (78, 6, 94), 1.6, topo=(0.86, 1), desl=(0, -5))
for x in (-24, -8, 8, 24):
    cx(t, "Manto sombra", (x, 28, 98), (2, 1.8, 66), 0, desl=(0, -3.6))
cx(t, "Arminho", (0, 25.4, 62), (80, 9, 9), 2.0)
for k in range(6):
    cx(t, "Mancha", ((k - 2.5) * 13, 30.2, 62), (2, 1, 4), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 40, 0, 146), t)
    cx(b, "Pele", (s * 46, 0, 137), (27, 30, 28), 3.4)
    cx(b, "Pele", (s * 47, 0, 113), (23, 26, 24), 2.4, topo=(0.94, 0.94))
    cx(b, "Pele luz", (s * 47, -14.6, 138), (15, 3, 15), 1.6)
    cx(b, "Punho", (s * 47, 0, 99), (24, 27, 8), 1.4)
    m = c.grupo("Mão", (s * 47, 0, 95), b)                                                 # luva de boxe
    cx(m, "Luva", (s * 47, -1, 80), (27, 31, 27), 4.4)
    cx(m, "Luva luz", (s * 47, -10, 70.4), (24, 12, 9), 2.6)
    cx(m, "Luva", (s * 34, -9, 83), (8, 11, 16), 2.4, (0, s * -12, 0))
    cx(m, "Ouro", (s * 60.6, 0, 82), (1.6, 11, 9), 0.6)

h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Loiro sombra", ruga=-10)
cx(h, "Boca", (0, -15.2, 171.4), (12, 1.3, 4), 0)
cx(h, "Dente", (0, -15.8, 172.2), (10, 0.8, 1.8), 0)
for s in (-1, 1):
    c.curva(h, "Loiro", [(s * 1.4, -17.6, 174.6), (s * 8, -18.4, 174), (s * 13, -18.4, 177), (s * 15, -18, 181)], (4.4, 4.4, 3.4, 1.8), 0.6)
    for k in range(3):
        cx(h, ("Loiro", "Loiro luz", "Loiro sombra")[k], (s * 18, -5 + k * 7.6, 186 - k), (7, 9.4, 13), 2.2, (0, s * 10, k * 20))
        cx(h, ("Loiro sombra", "Loiro", "Loiro luz")[k], (s * 19, -7 + k * 7.6, 174 - k), (8, 9.4, 13), 2.2, (0, s * -10, k * 24))
for i in range(5):                                                                    # barba crespa
    cx(h, ("Loiro", "Loiro luz")[i % 2], ((i - 2) * 6.4, -15 + abs(i - 2) * 1.8, 164 + abs(i - 2) * 1.4), (8.4, 9, 11), 2.0, (0, (i - 2) * -8, 0))
for i in range(3):
    cx(h, ("Loiro luz", "Loiro")[i % 2], ((i - 1) * 6.4, -17, 156 + abs(i - 1) * 3), (8, 8, 9), 1.8, (0, (i - 1) * -10, 0))
for j in range(3):
    for i in range(4):
        cx(h, ("Loiro", "Loiro sombra", "Loiro luz")[(i + j) % 3], ((i - 1.5) * 9, 17 + j, 190 - j * 11), (10.4, 9, 13), 2.2, (0, (i - 1.5) * 6, 0))
cx(h, "Loiro", (0, 1, 197), (34, 32, 6), 1.8)
cx(h, "Ouro", (0, 0, 203), (33, 31, 8), 0.8)                                               # coroa
cx(h, "Manto", (0, 0, 208), (26, 25, 9), 2.4)
for i in range(-2, 3):
    for lado in (-1, 1):
        cx(h, "Ouro", (i * 7, lado * 14.4, 211), (6, 2.4, 10), 0, topo=(0.2, 1))
        cx(h, "Ouro luz", (i * 7, lado * 14.4, 216.6), (2.8, 2.8, 2.8), 0.6)
        if abs(i) < 2:
            cx(h, "Ouro", (lado * 15.4, i * 8, 211), (2.4, 6, 10), 0, topo=(1, 0.2))
    cx(h, "Joia vermelha" if i % 2 else "Joia", (i * 7, -16, 203), (3.4, 1.6, 3.4), 0.6, (0, 45, 0))
c.gerar()
