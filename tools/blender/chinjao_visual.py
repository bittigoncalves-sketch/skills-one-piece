# -*- coding: utf-8 -*-
"""
CHINJAO, ex-chefe da Marinha Happo, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_chinjao_ref.glb

    blender -b -P tools/blender/chinjao_visual.py

Conferido em https://daddyjim.com/one-piece/character/Chinjao (texto): velho enorme, o dobro de um homem comum; careca com um amassado no alto, sobrancelhas brancas
cheias, bigode caído e barba branca comprida, número 12 tatuado na têmpora esquerda, camisa verde-clara de barra branca aberta no peito e na barriga redonda, calça
amarelo-escura.
Interpretação nossa: o amassado é um rebaixo cercado por uma borda, sapato chinês preto, faixa na cintura, barba até a barriga. Luta com a cabeça e os punhos; sem arma.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna, redondo  # noqa: E402

PALETA = {
    "Pele": "e6b489", "Pele sombra": "b88357", "Pele luz": "f3c9a4", "Olho": "fffaf0", "Íris": "2c221c", "Pupila": "100c0a", "Boca": "7a3428", "Branco": "f6f5f0", "Branco sombra": "cfcdc6",
    "Verde": "a9d6a0", "Verde luz": "c4e8ba", "Verde sombra": "7cae76", "Calça": "bd9226", "Calça sombra": "8f6c18", "Faixa": "6b4a86", "Faixa luz": "8b68a8", "Sapato": "24222a", "Sola": "e8e2d4", "Tinta": "28304a",
}
UM = [".#.", "##.", ".#.", ".#.", "###"]
DOIS = ["##.", "..#", ".#.", "#..", "###"]
c = Chefe("chinjao", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 88))
redondo(c, q, "Calça", 88, 16, 36, 27)
redondo(c, q, "Faixa", 98, 9, 38.6, 30)
cx(q, "Faixa luz", (0, -30.4, 98), (12, 4, 11), 1.2)
for s in (-1, 1):
    cx(q, "Faixa luz" if s > 0 else "Faixa", (s * 5, -30, 82), (8, 2.6, 24), 0.6, (0, s * -10, 0))
    p = c.grupo("Coxa", (s * 17, 0, 86), q)
    cx(p, "Calça", (s * 18, 0, 67), (34, 41, 40), 2.4)
    cx(p, "Calça", (s * 18, 0, 34), (32, 38, 28), 2.2, topo=(1.04, 1.06))
    for z in (28, 58, 76):
        cx(p, "Calça sombra", (s * 18, -20.2 if z > 40 else -19.2, z), (26, 1.4, 1.8), 0, (0, s * 8, 0))
    cx(p, "Branco", (s * 18, 0, 18), (24, 27, 8), 1.4)
    cx(p, "Sapato", (s * 18, -6, 8), (23, 38, 11), 1.8, topo=(0.86, 0.72), desl=(0, 4))
    cx(p, "Sola", (s * 18, -6, 1.6), (24, 40, 3.2), 0.4)

t = c.grupo("Tronco", (0, 0, 98))
for z, alt, w, d in ((107, 13, 38, 31), (119, 13, 39.5, 33), (131, 13, 39.5, 31), (142, 11, 37.5, 26), (151, 9, 32, 21)):
    redondo(c, t, "Pele", z, alt, w, d)
cx(t, "Pele sombra", (0, -34.4, 114), (4, 1.4, 5), 0.6)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 13, -25.4, 143), (20, 7, 12), 2.0)
    for z, y in ((107, 31), (119, 33), (131, 31.6), (143, 28)):                              # camisa aberta, só nos lados
        cx(t, "Verde", (s * 32, -8, z), (19, y * 1.7, 13), 1.6)
        cx(t, "Branco", (s * 24.4, -y - 2.0, z), (4, 5, 13), 0.7)
        cx(t, "Verde", (s * 29, -y + 1.6, z), (8, 8, 13), 1.2)
    cx(t, "Verde", (s * 26, 0, 154), (28, 42, 7), 1.6, (0, s * 14, 0))
    cx(t, "Branco", (s * 15, -4, 158), (5, 30, 7), 1.0, (0, s * 18, 0))
redondo(c, t, "Verde", 128, 56, 39, 22, 1.6, 14)
cx(t, "Branco", (0, 16, 158), (30, 5, 7), 1.0)
cx(t, "Branco", (0, 36.6, 101.4), (66, 2, 4), 0.4)
cx(t, "Pele", (0, 1, 157), (30, 26, 8), 1.6)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 40, 0, 147), t)
    cx(b, "Verde", (s * 46, 0, 137), (25, 29, 27), 2.4)
    cx(b, "Branco", (s * 46, 0, 123), (27, 31, 4.4), 0.8)
    cx(b, "Pele", (s * 46.4, 0, 107), (20, 23, 32), 2.0, topo=(1.06, 1.06))
    m = c.grupo("Mão", (s * 46.4, 0, 92), b)
    cx(m, "Pele", (s * 46.4, -0.5, 83), (18, 23, 16), 1.6)
    for k in range(4):
        cx(m, "Pele", (s * 46.4, -9 + k * 5.8, 71), (15.6, 5.3, 10), 0.9)
        cx(m, "Pele luz", (s * 54.8, -9 + k * 5.8, 76), (1.2, 4, 3), 0)
    cx(m, "Pele", (s * 36.6, -8, 80), (6, 7, 13), 1.0, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 158), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=-10)
cx(h, "Pele", (0, 0, 194), (33, 32, 12), 2.4)
for g in ((0, -12.6, 30, 7), (0, 12.6, 30, 7), (-12, 0, 7, 28), (12, 0, 7, 28)):                 # borda do amassado
    cx(h, "Pele", (g[0], g[1], 202), (g[2], g[3], 9), 1.8)
cx(h, "Pele sombra", (0, 0, 200.4), (19, 20, 1.6), 0.4)
for a in (30, -40):
    cx(h, "Pele sombra", (0, -16.3, 197), (9, 0.8, 1), 0, (0, a, 0))
for s in (-1, 1):
    cx(h, "Branco", (s * 9, -17, 189.6), (14, 5, 5.4), 1.2, (0, s * -14, 0))
    cx(h, "Branco sombra", (s * 16, -16.6, 190.4), (5, 5, 9), 1.0, (0, s * -30, 0), topo=(0.5, 0.7))
    c.curva(h, "Branco", [(s * 2, -17, 173.6), (s * 12, -18.4, 172), (s * 18, -20, 162), (s * 19, -26, 148)], (5.4, 5.4, 4.4, 2.4), 0.8)
for num, y0 in ((UM, -2.6), (DOIS, 5.0)):                                                 # 12 na têmpora esquerda
    for j, l in enumerate(num):
        for i, ch in enumerate(l):
            if ch == "#":
                cx(h, "Tinta", (16.9, y0 + i * 1.9 - 6, 194.6 - j * 1.9), (0.8, 1.9, 1.9), 0)
cx(h, "Boca", (0, -15.2, 170), (9, 1.2, 2), 0)
cx(h, "Branco", (0, -14, 163), (22, 10, 10), 1.8)
for z, w, y in ((153, 21, -23), (143, 19, -30), (133, 16, -34.6), (123, 11, -37), (115, 6, -38)):
    cx(h, "Branco", (0, y, z), (w, 8, 12), 1.4, (-10, 0, 0))
    cx(h, "Branco sombra", (0, y - 4.2, z), (1.4, 1, 10), 0, (-10, 0, 0))
c.gerar()
