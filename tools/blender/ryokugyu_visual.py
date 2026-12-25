# -*- coding: utf-8 -*-
"""
RYOKUGYU (Aramaki), almirante Touro Verde, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_ryokugyu_ref.glb

    blender -b -P tools/blender/ryokugyu_visual.py

Conferido em https://daddyjim.com/one-piece/character/Aramaki (texto): mais de 3 m, muito musculoso, sem camisa, kanji verdes grandes descendo pela esquerda do peito, cabelo
verde-escuro desgrenhado até o pescoço, nariz grande, lábios cheios, cavanhaque ralo, costeletas, cigarro, óculos escuros; calça preta com florzinhas verde-claras e
verde-escuras na perna esquerda e rasgada na direita, um sapato verde-claro e o outro preto; casaco de almirante nos ombros, dragonas douradas, punho e forro verdes.
Interpretação nossa: os kanji viram dois sinais que lembram letra, sem escrever a frase (é sobre suicídio); casaco até o meio da coxa, com 正義 como nos outros da Marinha;
raminho brotando no ombro (o poder dele).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import casaco_nos_ombros, perna  # noqa: E402

PALETA = {
    "Pele": "d9a072", "Pele sombra": "a66f48", "Pele luz": "ebb88c", "Olho": "fffaf0", "Íris": "20301e", "Pupila": "0e120c", "Lábio": "b86a58", "Cabelo": "2c4a30", "Cabelo luz": "467048", "Cabelo sombra": "1c3220",
    "Lente": ("1b1d24", 0.3, 0.2), "Lente luz": "6d7a88", "Verde": "3f9a4c", "Verde claro": "9ed67e", "Verde escuro": "256a34", "Calça": "24232c", "Calça sombra": "14131a", "Couro": "5a3a22", "Ouro": ("efb93a", 0.55, 0.3),
    "Casaco": "f7f5f0", "Forro": "4aa65a", "Letra": "24304e", "Preto": "1d1c24", "Sola": "0d0d11", "Sola clara": "e8eedd", "Papel": "f6f2e8", "Brasa": ("ff7a2a", 0.0, 0.5), "Flor": "f4a6c4",
}
SINAL_A = ["#######", "..#.#..", ".#..###", "###.#.#", ".#..#..", "#...###"]
SINAL_B = [".#####.", ".#...#.", ".#####.", "...#...", "#######", "...#...", "..#.#..", ".#...#."]
c = Chefe("ryokugyu", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (41, 25, 14), 1.2)
cx(q, "Couro", (0, 0, 105), (42.6, 26.6, 5.6), 0.7)
cx(q, "Ouro", (0, -14.2, 105), (10, 2, 7), 0.8)
p = perna(c, q, -1, "Calça", "Calça sombra", "Verde claro", "Sola clara", 20, 40, 12.6)          # direita rasgada
for k in range(4):
    for lado in (-1, 1):
        cx(p, "Calça", (-19.6 + k * 4.8, lado * 9, 37 - (k % 2) * 3), (5, 5, 12), 0, (180, 0, 0), topo=(0.2, 0.6))
cx(p, "Pele", (-12.6, 0, 28), (16, 18.6, 34), 1.4)
for x, z in ((-18, 72), (-8, 60)):
    cx(p, "Pele", (x, -11.8, z), (7, 1.2, 3), 0, (0, 12, 0))
p = perna(c, q, 1, "Calça", "Calça sombra", "Preto", "Sola", 20, 12, 12.6)
for k, (x, z) in enumerate(((7, 84), (18, 78), (10, 68), (19, 60), (6, 46), (16, 40), (9, 28), (18, 22))):
    cor = "Verde claro" if k % 2 else "Verde"
    y = -12.6 if z > 52 else -11.6
    cx(p, cor, (x, y, z), (5.4, 1, 2), 0)
    cx(p, cor, (x, y, z), (2, 1, 5.4), 0)
    cx(p, "Verde claro" if cor == "Verde" else "Verde", (23.4, -6 + (k % 3) * 6, z - 4), (1.2, 4, 4), 0, (45, 0, 0))

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 118), (38, 23, 24), 1.8)
cx(t, "Pele", (0, 0, 141), (53, 28, 27), 3.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (19, 18, 12), 1.2)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 12.4, -14, 144), (22, 5, 16), 2.0)
    for z in (111, 119, 127):
        cx(t, "Pele luz", (s * 5.8, -11.8, z), (9.6, 2.6, 6.4), 0.9)
c.desenho(t, "Verde", SINAL_A, (13.4, -17.0, 145.6), 2.1, 1.4, nas_costas=False)
c.desenho(t, "Verde", SINAL_B, (13.4, -13.8, 125), 2.1, 2.4, nas_costas=False)
casaco_nos_ombros(c, t, "Casaco", "Forro", "Ouro", "Forro", w=66, ombro=31, y=16)
cx(t, "Forro", (0, 19.4, 114), (60, 1.2, 78), 0, topo=(0.92, 1), desl=(0, -8))
for s in (-1, 1):
    cx(t, "Forro", (s * 44, 6, 130), (7.4, 20.6, 7), 1.0)                                     # punho verde da manga vazia
    cx(t, "Forro", (s * 13, -10, 160), (3, 8, 9), 0.6, (0, s * 16, 0))
bastao(t, "Verde escuro", (-30, 4, 164), (-34, 3, 178), 2.4, 0)
for x, z, a in ((-38, 176, 40), (-30, 180, -36), (-36, 183, 10)):
    cx(t, "Verde claro", (x, 3, z), (9, 4, 4), 0.8, (0, a, 0))
cx(t, "Flor", (-31, 1, 172), (4.4, 4.4, 4.4), 1.0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 149), t)
    cx(b, "Pele", (s * 38.6, 0, 139), (18.6, 22, 28), 2.4)
    cx(b, "Pele", (s * 38.8, 0, 111), (16.6, 19, 30), 1.8)
    cx(b, "Couro", (s * 38.8, 0, 99), (18, 20.4, 4), 0.6)
    c.mao(b, s, "Pele", (38.8, 95), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-5)
cx(h, "Pele", (0, -17, 178), (7, 7, 9), 1.4)
for s in (-1, 1):
    cx(h, "Lente", (s * 7.8, -17, 183.6), (13, 2.4, 6.6), 0.7, (0, s * 5, 0))
    cx(h, "Lente luz", (s * 7.8 - 2.4, -18.4, 185), (4, 0.4, 1.2), 0, (0, 28, 0))
    cx(h, "Lente", (s * 16.4, -7, 185), (1.4, 20, 1.8), 0)
    cx(h, "Cabelo", (s * 15.2, -8, 174), (2.6, 7, 15), 0.5)                                    # costeleta
    cx(h, "Cabelo", (s * 16, 5, 182), (5, 19, 26), 1.0)
    for k in range(4):
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[k % 3], (s * (19 + k % 2 * 2), -4 + k * 6, 170 + (k % 2) * 9), (6, 8, 17), 0.8, (170, s * -20, 0), topo=(0.3, 0.4))
cx(h, "Lente", (0, -17.4, 185), (4, 2, 1.8), 0)
cx(h, "Lábio", (0, -15.4, 171.6), (10, 2.4, 2.2), 0.7)
cx(h, "Lábio", (0, -15.6, 169.2), (9, 2.8, 2.4), 0.8)
cx(h, "Cabelo", (0, -14.8, 164.4), (7, 2.6, 5), 0.5, (180, 0, 0), topo=(0.4, 0.8))
bastao(h, "Papel", (4, -16.6, 170.4), (8, -27, 169), 1.9, 0)
cx(h, "Brasa", (8.3, -27.8, 168.9), (2, 1.4, 2), 0)
cx(h, "Cabelo", (0, 14.6, 180), (32, 6, 32), 1.2)
cx(h, "Cabelo", (0, 1.4, 197), (33, 30, 6), 1.6)
u = c.rng.uniform
for i in range(5):
    for k in range(4):
        x, y = (i - 2) * 7.4, -12 + k * 8.6
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra")[(i + k * 2) % 4], (x, y, 202.4 - abs(i - 2)), (9, 10, 13), 0.8, (-y * 2.4 + u(-10, 10), x * 2.8 + u(-10, 10), 0), topo=(0.2, 0.3))
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], ((i - 2) * 7, 18, 164), (8, 6, 17), 0.8, (165, (i - 2) * 8, 0), topo=(0.3, 0.5))
    if i != 2:
        cx(h, ("Cabelo luz", "Cabelo")[i % 2], ((i - 2) * 6.4, -16, 192), (6.6, 4, 11), 0.6, (180, (i - 2) * -12, 0), topo=(0.2, 0.6))
c.gerar()
