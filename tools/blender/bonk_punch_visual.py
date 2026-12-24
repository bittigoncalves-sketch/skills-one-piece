# -*- coding: utf-8 -*-
"""
BONK PUNCH, do bando do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_bonk_punch_ref.glb

    blender -b -P tools/blender/bonk_punch_visual.py

Conferido em https://daddyjim.com/one-piece/character/Bonk_Punch (texto): enorme e forte, cabeça raspada, olheiras escuras em volta dos olhos, cicatriz do lado
esquerdo do rosto que desce pelo pescoço até o peito; sandálias; pistola de pederneira; 12 anos antes, mais magro, de camisa listrada e faixa na cintura.
Cores das listras, da faixa e da calça, bigode, brinco e faixas nos punhos: interpretação nossa. O macaco Monster é personagem à parte.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "d99a6c", "Pele sombra": "a86f48", "Pele luz": "eab184", "Olho": "fff9ec", "Íris": "4b5a3a", "Pupila": "120f0e", "Olheira": "4c3038", "Boca": "5c2523",
    "Dente": "fffbee", "Cicatriz": "93402f", "Raspado": "b98563", "Bigode": "2b211f", "Bigode luz": "47373a",
    "Camisa": "f2ede0", "Camisa sombra": "cdc6b4", "Listra": "2d5a8c", "Listra luz": "4377ad", "Faixa": "e0a02c", "Faixa luz": "f6c353", "Faixa sombra": "b27a1c",
    "Calça": "5a3b52", "Calça luz": "7a5470", "Calça sombra": "412a3b", "Sandália": "6e4527", "Sola": "33200f", "Atadura": "efe8d6", "Atadura sombra": "c9bfa6",
    "Ouro": ("e6ad38", 0.5, 0.35), "Madeira": "7d4a28", "Metal": ("99a2b0", 0.6, 0.32),
}
c = Chefe("bonk_punch", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça bufante até o meio da canela, sandálias
q = c.grupo("Quadril", (0, 0, 95))
cx(q, "Calça", (0, 0, 95), (45, 28, 14))
cx(q, "Faixa", (0, 0, 105), (47.5, 30.5, 12), 1.2)
for k in range(4):
    cx(q, "Faixa luz" if k % 2 else "Faixa sombra", (0, -15.4, 100.8 + k * 2.9), (45, 1.2, 0.9), 0, (0, (-2, 3, -3, 2)[k], 0))
cx(q, "Faixa luz", (17, -17, 104.5), (10, 5, 10.6), 1.0)
cx(q, "Faixa", (21, -16.6, 85), (10, 3, 32), 0.7, (0, -7, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (13, -16.4, 89), (8.4, 2.8, 24), 0.7, (0, 8, 0), topo=(0.7, 1))
bastao(q, "Madeira", (-14, -18.4, 114), (-18, -18.4, 105.5), 5, 0.8)                 # pistola enfiada na faixa
bastao(q, "Madeira", (-18, -18.2, 106.5), (-11, -17.6, 92), 5, 0.6)
bastao(q, "Metal", (-12.6, -18.8, 97), (-8, -17.6, 85), 3.4, 0.5)
cx(q, "Ouro", (-13.6, -18.4, 115), (6, 5.4, 3), 0.6, (0, 24, 0))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 14, 0, 94), q)
    cx(p, "Calça", (s * 14.6, 0, 70), (25.5, 28.5, 46), 2.0, topo=(0.95, 0.98))
    cx(p, "Calça", (s * 14.8, 0, 42), (27, 30, 22), 2.8, topo=(1.0, 1.0))
    cx(p, "Calça sombra", (s * 14.6, 0, 30.6), (22, 24, 4), 0.8)
    for k in (-1, 0, 1):
        cx(p, "Calça sombra" if k else "Calça luz", (s * 14.6 + k * 7, -14.8, 62), (1.6, 1.2, 40), 0, (0, k * 5, 0))
    cx(p, "Pele", (s * 14.4, 0.6, 20), (17, 19, 24), 1.4, topo=(1.1, 1.1))
    cx(p, "Pele luz", (s * 14.4, -9.2, 21), (7, 1.6, 14), 0.4)
    cx(p, "Pele", (s * 14.4, -4.6, 7), (18, 30, 7.4), 1.2, topo=(0.9, 0.74), desl=(0, 3))
    for k in range(4):
        cx(p, "Pele luz", (s * 14.4 + (k - 1.5) * 4.4, -20, 5.6), (4.0, 5.4, 4.4), 0.6)
    cx(p, "Sandália", (s * 14.4, -4.4, 2.4), (20.6, 36, 2.8), 0.4)
    cx(p, "Sola", (s * 14.4, -4.4, 0.8), (21, 36.4, 1.6), 0)
    for k in (-1, 1):                                                          # tiras cruzadas
        bastao(p, "Sandália", (s * 14.4 + k * 8.6, -3, 9.4), (s * 14.4 - k * 5, -15, 9.0), 2.8, 0.4)
    cx(p, "Sandália", (s * 14.4, 0.8, 13), (19.4, 21.4, 3), 0.5)

# ------------------------------------------------------------------ tronco em V: camisa listrada na horizontal, aberta no peito, gola em babado
t = c.grupo("Tronco", (0, 0, 102))
cx(t, "Camisa", (0, 0, 119), (44, 26, 30), 1.2)
cx(t, "Camisa", (0, 0, 143), (62, 31, 24), 2.0)
for k in range(4):                                                             # listras de volta inteira
    cx(t, "Listra" if k % 2 else "Listra luz", (0, 0, 110.4 + k * 6.6), (45, 27, 3.2), 0.4)
for k in range(3):
    cx(t, "Listra luz" if k % 2 else "Listra", (0, 0, 135.4 + k * 7), (63, 32, 3.4), 0.4)
cx(t, "Pele", (0, 1, 159), (22, 21, 12), 1.2)
cx(t, "Pele", (0, -14.8, 144), (7, 5, 24), 0.8, topo=(3.2, 1))                    # peito à mostra
cx(t, "Pele sombra", (0, -17.4, 142.5), (1.4, 0.8, 15), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 5, -17.0, 147), (7.6, 1.4, 7.6), 0.6)
    cx(t, "Pele", (s * 14, 1, 157.4), (16, 19, 7), 1.4, (0, s * 20, 0))
    for k in range(4):                                                         # babado da gola
        cx(t, "Camisa" if k % 2 else "Camisa sombra", (s * (4.6 + k * 2.9), -17.0 - (k % 2) * 0.8, 133.6 + k * 6.6), (5.6, 3.6, 7.4), 1.0, (0, s * 24 + (k % 2) * 10, 0))
    for k in range(3):
        cx(t, "Camisa sombra" if k % 2 else "Camisa", (s * (17 + k * 1.2), -9 + k * 9, 158.4), (7, 9.6, 5), 1.0, (0, s * 28, 0))
    cx(t, "Camisa sombra", (s * 12, 15.9, 128), (1.4, 1.2, 40), 0, (0, s * 8, 0))
for k in range(3):
    cx(t, "Camisa sombra" if k % 2 else "Camisa", ((k - 1) * 11, 13.6, 159), (11.6, 6, 5.6), 1.0, (12, 0, 0))
bastao(t, "Cicatriz", (7.6, -11.0, 164), (6.6, -17.6, 153), 2.0, 0)                  # a cicatriz desce do rosto ao peito
bastao(t, "Cicatriz", (6.6, -18.0, 153), (2.4, -18.0, 141), 1.8, 0)
for k in range(3):
    bastao(t, "Cicatriz", (3.0 + k * 1.4, -18.3, 146 + k * 3.4), (6.0 + k * 1.4, -18.3, 144.6 + k * 3.4), 1.1, 0)

# ------------------------------------------------------------------ braços de lutador: manga empurrada, faixas nos punhos
for s in (-1, 1):
    b = c.grupo("Braço", (s * 41, 0, 147), t)
    cx(b, "Camisa", (s * 46, 0, 141), (23.5, 26.5, 21), 2.4)
    for z in (136, 143.6):
        cx(b, "Listra" if z < 140 else "Listra luz", (s * 46, 0, z), (24.3, 27.3, 3.2), 0.4)
    cx(b, "Camisa sombra", (s * 46.2, 0, 130.4), (24, 27, 4.4), 1.2)
    cx(b, "Pele", (s * 46.4, 0, 122), (20.5, 23.5, 17), 1.6)
    cx(b, "Pele luz", (s * 46.6, -11.4, 122), (13, 2.6, 11), 1.1)
    cx(b, "Pele", (s * 47, 0, 104), (20, 22.5, 25), 1.6, topo=(1.0, 1.0))
    for k in range(4):                                                         # atadura de pugilista
        cx(b, "Atadura" if k % 2 else "Atadura sombra", (s * 47, 0, 95.4 + k * 3.8), (21.6, 24.2, 4.1), 0.6, (0, 4 if k % 2 else -4, 0))
    m = c.mao(b, s, "Pele", (47, 92), "Pele luz")
    cx(m, "Atadura", (s * 47, -0.5, 84), (14, 18, 6), 0.7)
    cx(m, "Atadura sombra", (s * 47, -0.5, 80.4), (14.2, 18.2, 1.2), 0)

# ------------------------------------------------------------------ cabeça raspada, olheiras, cicatriz e bigode
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Bigode", ruga=-9)
for s in (-1, 1):                                                              # olheira em volta do olho inteiro
    cx(h, "Olheira", (s * 7.2, -14.5, 182.6), (11.6, 1.0, 9.4), 0)
    cx(h, "Olheira", (s * 7.2, -14.4, 177.6), (8, 1.0, 2.2), 0)
    cx(h, "Pele sombra", (s * 9.6, -14.7, 173.2), (1.2, 0.8, 7), 0, (0, s * -20, 0))
    cx(h, "Bigode", (s * 5.4, -16.2, 174.4), (9.6, 3, 4), 0.7, (0, s * 12, 0), topo=(0.8, 0.8))
    cx(h, "Bigode luz", (s * 11.0, -15.8, 171.0), (3.6, 2.6, 6.4), 0.6, (180, s * -10, 0), topo=(0.5, 0.7))
cx(h, "Pele", (0, -14.8, 165), (16, 3.4, 5), 0.9)                                 # queixo largo
cx(h, "Boca", (0, -15.2, 170.0), (12, 1.4, 2.8), 0)
cx(h, "Dente", (0, -15.8, 170.4), (10.4, 0.9, 1.5), 0)
cx(h, "Raspado", (0, 1.0, 194.6), (30.6, 28.4, 5), 1.2)                            # sombra do cabelo raspado
cx(h, "Raspado", (0, 2.0, 197.6), (26, 24, 3.6), 1.4, topo=(0.86, 0.86))
cx(h, "Raspado", (0, 14.2, 184), (29.6, 1.6, 20), 0.4)
for s in (-1, 1):
    cx(h, "Raspado", (s * 15.0, 5.5, 188), (1.0, 17, 13), 0.2)
    bastao(h, "Pele sombra", (-6, -14.9, 191 + s * 1.3), (6, -14.9, 191 + s * 1.3), 0.9, 0)
bastao(h, "Cicatriz", (12.4, -15.6, 194), (10.6, -15.6, 176), 1.6, 0)                # do lado esquerdo dele, até o pescoço
bastao(h, "Cicatriz", (10.6, -15.6, 176), (8.6, -14.8, 163.6), 1.6, 0)
for z in (191, 178.4, 172.4, 166.8):
    bastao(h, "Cicatriz", (8.4 + (z - 166) * 0.09, -15.9, z - 0.7), (12.2 + (z - 166) * 0.09, -15.9, z + 0.7), 1.0, 0)
for z in (173.0, 170.4):
    cx(h, "Ouro", (-18.2, 0.6, z), (1.8, 4.2 if z > 172 else 3.0, 1.8), 0.3)

c.gerar()
