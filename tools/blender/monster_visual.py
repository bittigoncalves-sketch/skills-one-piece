# -*- coding: utf-8 -*-
"""
MONSTER, o macaco do Bonk Punch (bando do Ruivo), 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_monster_ref.glb

    blender -b -P tools/blender/monster_visual.py

Conferido em https://daddyjim.com/one-piece/character/Monster (texto): macaco corpulento, marrom, de barriga, rosto e mãos brancos; 12 anos antes era menor,
de olhos miúdos e sem o tufo amarrado no alto da cabeça. Colete listrado, faixa (as cores do Bonk Punch), cauda e pés claros: interpretação nossa.
Proporção de macaco (perna curta, mão abaixo do joelho) e cauda que balança como as do macaco saqueador (macaco_saqueador_visual.py, multidao_voxel.py).
1,6 m, a altura da ficha: fora da faixa que o jogo escala, a escala vai na raiz do arquivo.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from multidao_voxel import concluir, peca_da_cauda  # noqa: E402

PALETA = {
    "Pelo": "7b4c2c", "Pelo luz": "9c683f", "Pelo sombra": "56331d", "Branco": "f6efe0", "Branco sombra": "d6cab2", "Pele": "e9c3a0", "Pele sombra": "bd9070",
    "Boca": "5a2024", "Língua": "d9656c", "Dente": "fffdf2", "Pupila": "17100d", "Reflexo": "ffffff", "Colete": "2d5a8c", "Colete luz": "f2ede0", "Forro": "1f3f63",
    "Faixa": "e0a02c", "Faixa luz": "f6c353", "Faixa sombra": "b27a1c", "Ouro": "efb63e", "Sorriso": "8b4d38",
}
c = Chefe("monster", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril redondo, pernas curtas e pés de macaco
q = c.grupo("Quadril", (0, 0, 80))
cx(q, "Pelo", (0, 0, 80), (46, 36, 18), 2.4)
cx(q, "Faixa", (0, 0, 88), (52, 42, 7), 1.0)
for k in range(2):
    cx(q, "Faixa luz" if k else "Faixa sombra", (0, -21.2, 86.4 + k * 3), (48, 1.2, 0.9), 0, (0, 2 - k * 4, 0))
cx(q, "Faixa luz", (-19, -21.6, 87), (9, 4, 8.6), 0.9)
cx(q, "Faixa", (-22.5, -21, 74), (8, 2.4, 20), 0.6, (0, 8, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (-16, -21, 76), (7, 2.4, 15), 0.6, (0, -9, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 14, 0, 80), q)
    cx(p, "Pelo", (s * 15, 0, 61), (24, 27, 38), 2.4, topo=(1.04, 1.06))
    cx(p, "Pelo luz", (s * 15, -13, 60), (13, 2, 20), 0.6)
    cx(p, "Pelo", (s * 15.4, 0.6, 28), (19, 21, 36), 1.8, topo=(1.12, 1.14))
    pelo(p, ["Pelo", "Pelo luz", "Pelo sombra"], [(s * 15.4 + a * 8.6, b * 9.6, 12.6) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))], (6, 6, 7), 5, 0.24)
    cx(p, "Branco", (s * 15.4, -6, 5), (19, 30, 10), 1.8, topo=(0.88, 0.8), desl=(0, 3))
    for i in range(3):
        cx(p, "Branco", (s * 15.4 + (i - 1) * 6.2, -21.4, 3.8), (5.6, 7, 7), 1.0)
        cx(p, "Branco sombra", (s * 15.4 + (i - 1) * 6.2, -25.0, 5.0), (3.4, 0.8, 2.6), 0)
    cx(p, "Branco", (s * 15.4 - s * 11, -5, 4), (6, 12, 7), 1.0, (0, 0, s * 20))          # polegar do pé

# ------------------------------------------------------------------ tronco corpulento: barriga branca, colete listrado aberto
t = c.grupo("Tronco", (0, 0, 90))
cx(t, "Pelo", (0, 0, 106), (52, 42, 32), 3.4)
cx(t, "Pelo", (0, 1, 130), (50, 36, 26), 3.0, topo=(0.84, 0.86))
cx(t, "Branco", (0, -20.0, 106), (32, 5, 28), 1.8)
cx(t, "Branco", (0, -17.6, 129), (24, 4, 20), 1.4, topo=(0.8, 0.9), desl=(0, 1.4))
cx(t, "Branco sombra", (0, -22.8, 101), (2.6, 0.8, 3.2), 0)
for s in (-1, 1):
    for k in range(6):                                                         # colete em tiras: azul e branco
        z = 97 + k * 8.4
        largo = 1.0 if k < 4 else 0.95 - (k - 4) * 0.06
        cor = "Colete" if k % 2 == 0 else "Colete luz"
        cx(t, cor, (s * 27 * largo, 0.6, z), (4, 40 * largo, 8.6), 0.5)
        cx(t, cor, (s * 22.4 * largo, -20.4 * largo, z), (9.6, 3.4, 8.6), 0.5)
    cx(t, "Colete", (s * 17, 0, 144.6), (15, 31, 4), 0.9, (0, s * 14, 0))
    cx(t, "Ouro", (s * 19.6, -22.4, 105), (3, 1.4, 3), 0.5)
for k in range(6):
    largo = 1.0 if k < 4 else 0.95 - (k - 4) * 0.06
    cx(t, "Colete" if k % 2 == 0 else "Colete luz", (0, 21.4 * largo, 97 + k * 8.4), (54 * largo, 3.6, 8.6), 0.5)

# ------------------------------------------------------------------ braços compridos, mãos brancas grandes
for s in (-1, 1):
    b = c.grupo("Braço", (s * 28, 0, 136), t)
    cx(b, "Pelo", (s * 34, 0, 132), (20, 24, 20), 2.6)
    cx(b, "Pelo", (s * 35.4, 0, 111), (16, 19, 30), 1.8)
    cx(b, "Pelo luz", (s * 43.4, 0, 116), (1.8, 12, 30), 0.4)
    cx(b, "Pelo", (s * 36, 0, 82), (20, 22.5, 32), 2.2, topo=(0.84, 0.86))
    pelo(b, ["Pelo", "Pelo luz", "Pelo sombra"], [(s * 36 + a * 9, d * 10, 70) for a, d in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))], (6.4, 6.4, 8), 5, 0.24)
    m = c.grupo("Mão", (s * 36, 0, 66), b)
    cx(m, "Branco", (s * 36, -0.5, 59), (16, 20, 15), 1.8)
    for i in range(4):
        cx(m, "Branco", (s * 36, -7.8 + i * 5.1, 48.6), (13.6, 4.8, 10), 1.0)
        cx(m, "Branco sombra", (s * 43, -7.8 + i * 5.1, 46.4), (0.8, 2.8, 2.6), 0)
    cx(m, "Branco", (s * 27, -7.4, 57), (5.4, 6, 12), 1.0, (0, s * -12, 0))

# ------------------------------------------------------------------ cabeça grande: rosto branco em coração, olhinhos miúdos, sorriso largo
h = c.grupo("Cabeça", (0, -2, 146), t)
cx(h, "Pelo", (0, 0, 169), (43, 36, 36), 3.6, topo=(0.9, 0.9))
cx(h, "Pelo", (0, 1, 150), (32, 29, 9), 1.8)
for s in (-1, 1):
    cx(h, "Branco", (s * 8.2, -17.6, 175), (16, 4, 17), 1.8, topo=(0.86, 0.9))
    cx(h, "Pelo", (s * 25, 2, 171), (10, 6.5, 19), 2.0)
    cx(h, "Pele", (s * 25.6, -1.8, 171), (6.4, 2, 12.5), 0.7)
    cx(h, "Pupila", (s * 7.6, -20.2, 174.4), (3.6, 1.2, 4.2), 0)                     # olhinhos de conta
    cx(h, "Reflexo", (s * 7.6 - 0.8, -20.9, 175.4), (1.2, 0.5, 1.2), 0)
    cx(h, "Pelo sombra", (s * 7.8, -20.0, 180.4), (8, 1.6, 2), 0, (0, s * 10, 0))
    pelo(h, ["Pelo luz", "Pelo", "Pelo sombra"], [(s * 21, -10, 178), (s * 21.6, -9, 166), (s * 18, -9, 154)], (6, 8, 8), 6, 0.2)
cx(h, "Branco", (0, -21, 160.6), (30, 15, 18), 3.0, topo=(0.8, 0.84), desl=(0, 1.6))         # focinho
cx(h, "Pele sombra", (0, -29.0, 167.4), (7, 2.4, 3.6), 0.6)
for s in (-1, 1):
    cx(h, "Pupila", (s * 1.9, -30.3, 167.2), (1.4, 0.6, 1.6), 0)
    bastao(h, "Sorriso", (s * 9.4, -28.9, 159.4), (s * 12.4, -27.6, 163.4), 1.4, 0)
cx(h, "Boca", (0, -28.6, 157.6), (19, 1.6, 6.2), 0)
cx(h, "Dente", (0, -29.3, 159.6), (17, 0.9, 2.2), 0)
cx(h, "Língua", (0, -29.3, 155.6), (9, 0.9, 1.8), 0)
u = c.rng.uniform
for i in range(5):                                                             # pelo curto no alto, sem o tufo amarrado
    for k in range(3):
        x = (i - 2) * 7.2
        cx(h, ("Pelo", "Pelo luz", "Pelo sombra")[(i + k) % 3], (x, -9 + k * 9, 187.6 - abs(i - 2) * 1.2), (8, 9.6, 6.4), 1.0, (14 + u(-6, 6), x * 0.9, 0), topo=(0.6, 0.5))

# ------------------------------------------------------------------ cauda em duas partes
base, ponta = peca_da_cauda((0, 17, 84)), peca_da_cauda((0, 45, 72))
for g, cores, pts, gr in ((base, ("Pelo", "Pelo", "Pelo"), [(0, 15, 85), (0, 28, 76), (0, 37, 72.5), (0, 46, 72)], (11, 10.4, 9.6)),
                          (ponta, ("Pelo", "Pelo", "Pelo luz", "Pelo luz"), [(0, 44, 72), (0, 57, 77), (0, 64, 89), (0, 60, 102), (0, 51, 105)], (9.2, 8.8, 8.4, 8))):
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        bastao(g, cores[i], a, b, gr[i], 0)
        cx(g, cores[i], b, (gr[i] * 0.94,) * 3, 0)

concluir(c, c.gerar(), 1.6, (base, ponta), {"idle": 9, "walk": 16, "sprint": 22, "guard": 7})
