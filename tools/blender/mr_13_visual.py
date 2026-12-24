# -*- coding: utf-8 -*-
"""
MR. 13, a lontra dos Unluckies, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mr_13_ref.glb (1,4 m, a altura da ficha)

    blender -b -P tools/blender/mr_13_visual.py

Conferido em https://daddyjim.com/one-piece/character/Mr-13 (texto): lontra pequena e parruda, pelo marrom com o focinho branco, óculos escuros pretos, macacão
azul-claro de bolinhas roxas de mangas compridas; luta com duas conchas de garras curtas na borda, uma em cada mão (não saem dela).
Interpretação nossa: cauda em duas partes que balança, patas à mostra, número 13 nas costas e proporção de bicho (cabeça grande, perna curta).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from multidao_voxel import concluir, peca_da_cauda  # noqa: E402

PALETA = {
    "Pelo": "7a4e30", "Pelo luz": "9a683f", "Pelo sombra": "573520", "Branco": "f6efe2", "Branco sombra": "d6cbb8", "Nariz": "201818", "Boca": "5a2226", "Dente": "fffdf4",
    "Óculos": "15151b", "Reflexo": "8d97b5", "Macacão": "9bd4ee", "Macacão luz": "bfe6f7", "Macacão sombra": "6caed0", "Bolinha": "7a4bb0", "Botão": "f4f1ea",
    "Concha": "f1c9a6", "Concha luz": "fbe3cc", "Concha sombra": "cf9470", "Garra": "e9ecf2",
}
c = Chefe("mr_13", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo


def bola(g, x, y, z, r=5.0, eixo="y"):
    for a, b in ((r, r * 0.55), (r * 0.55, r)):
        cx(g, "Bolinha", (x, y, z), (a, 1.2, b) if eixo == "y" else (1.2, a, b), 0)


q = c.grupo("Quadril", (0, 0, 68))
cx(q, "Macacão", (0, 0, 70), (44, 34, 18), 3.0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12, 0, 66), q)
    cx(p, "Macacão", (s * 13, 0, 51), (24, 28, 32), 2.6)
    cx(p, "Macacão", (s * 13, 0, 26), (21, 24, 20), 1.8)
    cx(p, "Macacão sombra", (s * 13, 0, 16.4), (22.4, 25.4, 4), 0.8)
    bola(p, s * 14, -14.4, 54)
    bola(p, s * 11, -12.4, 28, 4.4)
    bola(p, s * 12, 14.4, 48)
    bola(p, s * 25.3, 2, 50, 5, "x")
    cx(p, "Pelo", (s * 13, -5, 6.4), (21, 32, 12), 2.4, topo=(0.86, 0.76), desl=(0, 3))
    for k in range(3):
        cx(p, "Pelo luz", (s * 13 + (k - 1) * 6.6, -21.4, 4), (6, 7, 7), 1.0)
        cx(p, "Garra", (s * 13 + (k - 1) * 6.6, -25.6, 3), (2, 3, 2.4), 0)

t = c.grupo("Tronco", (0, 0, 78))
cx(t, "Macacão", (0, 0, 95), (47, 37, 36), 4.0)
cx(t, "Macacão", (0, 0, 122), (43, 32, 24), 3.6)
cx(t, "Macacão luz", (0, -17.6, 104), (3, 2.4, 52), 0)
for z in (84, 96, 108, 120):
    cx(t, "Botão", (0, -19.4, z), (3.6, 1.2, 3.6), 0.4)
for x, z in ((-13, 88), (12, 94), (-10, 104), (15, 108), (-15, 118)):
    bola(t, x, -19 if z < 110 else -16.6, z)
for x, z in ((-16, 84), (15, 88), (-17, 122), (17, 124)):
    bola(t, x, 19 if z < 110 else 16.6, z)
for s in (-1, 1):
    bola(t, s * 24, 4, 90, 5, "x")
    bola(t, s * 24, -6, 104, 5, "x")
c.desenho(t, "Bolinha", [".#..###", "##....#", ".#..###", ".#....#", "###.###"], (0, 18.8, 104), 3.2, 1.6)
cx(t, "Macacão sombra", (0, 0, 135), (34, 28, 5), 1.4)                                    # gola

for s in (-1, 1):
    b = c.grupo("Braço", (s * 24, 0, 128), t)
    cx(b, "Macacão", (s * 29.4, 0, 121), (17, 20, 22), 2.4)
    cx(b, "Macacão", (s * 30, 0, 99), (15.6, 18, 24), 1.8)
    cx(b, "Macacão sombra", (s * 30, 0, 87.4), (17, 19.6, 4), 0.8)
    bola(b, s * 38, 0, 118, 5, "x")
    bola(b, s * 30, -9.6, 101, 4.4)
    m = c.grupo("Mão", (s * 30, 0, 84), b)
    cx(m, "Pelo", (s * 30, 0, 77), (14, 17, 14), 1.8)
    cx(m, "Pelo luz", (s * 22.4, -4, 78), (4, 5.4, 8), 0.8)
    for k in range(3):                                                             # concha em leque, garras na borda da frente
        cx(m, "Concha" if k % 2 else "Concha luz", (s * 30, -13 - k * 5.4, 75), (6 - k * 0.8, 6, 20 + k * 6), 1.2)
    for k in range(5):
        cx(m, "Concha sombra", (s * 33.2, -18.4, 64 + k * 5.6), (0.9, 15, 1.2), 0, ((k - 2) * -9, 0, 0))
        cx(m, "Garra", (s * 30, -29.6, 62.6 + k * 6.2), (2.4, 7, 2.8), 0, ((k - 2) * -6, 0, 0), topo=(0.8, 0.8))

h = c.grupo("Cabeça", (0, 0, 138), t)
cx(h, "Pelo", (0, 0, 162), (48, 40, 40), 4.6, topo=(0.92, 0.92))
cx(h, "Pelo", (0, 1, 142), (36, 31, 8), 1.8)
cx(h, "Branco", (0, -21.4, 152.6), (31, 12, 18), 3.4, topo=(0.84, 0.8), desl=(0, 1))        # focinho branco
cx(h, "Branco", (0, -17, 142.6), (24, 9, 6), 1.6)
cx(h, "Nariz", (0, -27.6, 160), (9, 4.4, 6), 1.2)
cx(h, "Nariz", (0, -27.6, 154.6), (1.2, 1, 6), 0)
for s in (-1, 1):
    bastao(h, "Nariz", (0, -27.6, 151.6), (s * 7, -27.2, 149.6), 1.2, 0)
    for k in range(3):
        cx(h, "Nariz", (s * 9, -27.7, 157 - k * 3), (1, 0.7, 1), 0)
        bastao(h, "Branco sombra", (s * 13.6, -24, 157 - k * 3), (s * 26, -22, 159.4 - k * 4.6), 0.8, 0)      # bigodes
    cx(h, "Óculos", (s * 10.4, -20.4, 168.4), (17, 4, 10), 1.0, (0, s * -4, 0))
    cx(h, "Reflexo", (s * 10.4 - 3, -22.6, 170.4), (6, 0.6, 1.6), 0, (0, 24, 0))
    cx(h, "Óculos", (s * 23.6, -6, 169.6), (1.8, 30, 3), 0)
    cx(h, "Pelo", (s * 21, 5, 181), (10, 7, 10), 2.0, (0, s * 24, 0))
    cx(h, "Pelo luz", (s * 21.4, 1.2, 181), (6, 1.4, 6), 0.4, (0, s * 24, 0))
    pelo(h, ["Pelo luz", "Pelo", "Pelo sombra"], [(s * 23.6, -4, 158), (s * 22, 0, 146)], (6, 9, 8), 6, 0.2)
cx(h, "Dente", (0, -27.2, 148.4), (5, 1, 3.4), 0)
cx(h, "Óculos", (0, -21, 170), (5, 2.4, 3), 0)
for i in range(3):
    cx(h, ("Pelo luz", "Pelo")[i % 2], ((i - 1) * 6, -4, 184.6), (6, 9, 8), 1.0, (12, (i - 1) * 14, 0), topo=(0.4, 0.5))

base, ponta = peca_da_cauda((0, 15, 70)), peca_da_cauda((0, 44, 50))
for g, cores, pts, gr in ((base, ("Pelo", "Pelo"), [(0, 12, 72), (0, 28, 60), (0, 45, 50)], (17, 15)),
                          (ponta, ("Pelo", "Pelo luz"), [(0, 43, 51), (0, 60, 46), (0, 76, 50)], (13, 9.6))):
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        bastao(g, cores[i], a, b, gr[i], 1.0)
        cx(g, cores[i], b, (gr[i] * 0.94,) * 3, 0.8)
concluir(c, c.gerar(), 1.4, (base, ponta), {"idle": 8, "walk": 16, "sprint": 22, "guard": 7})
