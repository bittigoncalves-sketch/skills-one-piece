# -*- coding: utf-8 -*-
"""
MONKEY D. GARP, o Herói da Marinha, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_monkey_d_garp_ref.glb

    blender -b -P tools/blender/monkey_d_garp_visual.py

Conferido em https://daddyjim.com/one-piece/character/Monkey-D-Garp (texto): velho altíssimo, bronzeado, de peito largo e muito musculoso, barba em volta do rosto, cicatriz em
volta do olho esquerdo, cabelo grisalho, casaco branco da Marinha de ombreiras douradas e azuis sobre terno cinza-claro, camisa azul-escura, gravata verde-azulada,
sapato branco.
Interpretação nossa: casaco só nos ombros, até o meio da coxa, com 正義 nas costas (o mesmo desenho do Smoker) e o sorriso aberto. Luta com os punhos.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import cabelo_curto, casaco_nos_ombros, perna  # noqa: E402

PALETA = {
    "Pele": "cf9566", "Pele sombra": "9b663f", "Pele luz": "e2ae80", "Olho": "fffaf0", "Íris": "2a2018", "Pupila": "100c0a", "Boca": "5e2220", "Dente": "fffdf4", "Cicatriz": "8f4632",
    "Cabelo": "b9bcc4", "Cabelo luz": "dcdfe5", "Cabelo sombra": "8d919c", "Terno": "c9ccd2", "Terno luz": "e0e2e7", "Terno sombra": "9a9ea8", "Camisa": "24386a", "Camisa luz": "3a528c",
    "Gravata": "2c8f8c", "Gravata sombra": "1c6664", "Casaco": "f7f5f0", "Casaco sombra": "cbc7be", "Letra": "24304e", "Ouro": ("efb93a", 0.55, 0.3), "Azul": "2f58a8",
    "Sapato": "f1eee6", "Sola": "6a665e", "Botão": "4a4e58",
}
c = Chefe("monkey_d_garp", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 95))
cx(q, "Terno", (0, 0, 96), (44, 27, 15), 1.2)
cx(q, "Botão", (0, 0, 104), (45.6, 28.6, 5), 0.6)
cx(q, "Ouro", (0, -15, 104), (9, 1.8, 6.4), 0.7)
for s in (-1, 1):
    perna(c, q, s, "Terno", "Terno sombra", "Sapato", "Sola", 22, 13, 13)

t = c.grupo("Tronco", (0, 0, 102))
cx(t, "Terno", (0, 0, 119), (46, 28, 32), 1.8)
cx(t, "Terno", (0, 0, 143), (62, 33, 28), 2.8)
cx(t, "Pele", (0, 1, 160), (23, 20, 12), 1.4)
cx(t, "Camisa", (0, -15.4, 147), (15, 5, 22), 0.8, topo=(1.7, 1))
cx(t, "Gravata", (0, -18.4, 155), (8, 3, 6), 0.7, topo=(1.1, 1))
cx(t, "Gravata", (0, -18.4, 142), (7.4, 2.4, 20), 0.6, topo=(0.7, 1))
cx(t, "Gravata sombra", (0, -19.8, 134), (6, 0.7, 4), 0, (0, 45, 0))
cx(t, "Terno sombra", (1, -14.6, 118), (1.4, 1.4, 30), 0)
for s in (-1, 1):
    cx(t, "Terno luz", (s * 13.6, -17, 148), (8, 3.4, 26), 0.8, (0, s * 22, 0))                  # lapela
    cx(t, "Camisa luz", (s * 9, -12.6, 159), (11, 7, 6.6), 0.8, (0, s * 30, 0))
    cx(t, "Botão", (s * 5, -14.8, 122), (2.8, 1.4, 2.8), 0.4)
    cx(t, "Botão", (s * 5, -14.8, 113), (2.8, 1.4, 2.8), 0.4)
    cx(t, "Terno sombra", (s * 14.6, -14.4, 112), (11, 1.4, 2.6), 0)
cx(t, "Dente", (20, -17.4, 146), (7, 1.4, 3), 0)                                              # lenço no bolso
casaco_nos_ombros(c, t, "Casaco", "Casaco sombra", "Ouro", "Azul", w=74, ombro=33, y=19)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 38, 0, 149), t)
    cx(b, "Terno", (s * 43, 0, 139), (21, 25, 30), 2.2, topo=(1.04, 1.04))
    cx(b, "Terno", (s * 43.4, 0, 111), (19, 22, 25), 1.6)
    cx(b, "Camisa", (s * 43.4, 0, 98), (17.6, 20.6, 3.4), 0.4)
    for z in (101, 105):
        cx(b, "Ouro", (s * 53.2, 0, z), (1.2, 2.4, 2.4), 0)
    m = c.grupo("Mão", (s * 43.4, 0, 96), b)                                                # punhos enormes
    cx(m, "Pele", (s * 43.4, -0.5, 86), (18.5, 23.5, 17), 1.6)
    for k in range(4):
        cx(m, "Pele", (s * 43.4, -9.2 + k * 5.9, 74), (16, 5.5, 10.4), 0.9)
        cx(m, "Pele luz", (s * 52, -9.2 + k * 5.9, 79), (1.3, 4.2, 3.4), 0)
    cx(m, "Pele", (s * 33, -8, 82), (5.6, 7, 14), 1.0, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-9)
cx(h, "Pele", (0, -0.6, 169), (32, 29.6, 10), 1.6)
cabelo_curto(c, h, "Cabelo", "Cabelo luz")
for i in range(5):
    for k in range(3):
        cx(h, ("Cabelo", "Cabelo luz")[(i + k) % 2], ((i - 2) * 6.2, -9 + k * 9, 201.4), (6.6, 10, 5.4), 0.7, (-14, (i - 2) * 5, 0), topo=(0.6, 0.6))
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15, -6, 175), (4, 12, 19), 0.8)                                       # barba que contorna o rosto
    cx(h, "Cabelo", (s * 12.4, -13.4, 167), (7, 5, 9), 0.8, (0, s * -18, 0))
    cx(h, "Cabelo sombra", (s * 16.8, -8, 172), (1, 6, 9), 0)
    cx(h, "Boca", (s * 4.4, -15.2, 171), (9.6, 1.3, 5), 0, (0, s * -10, 0))
    for k in range(3):
        cx(h, "Dente", (s * (1.6 + k * 2.9), -15.9, 171.8 + k * 0.5), (2.6, 0.8, 2.8), 0)
    cx(h, "Pele sombra", (s * 11.6, -14.8, 175.6), (1.2, 1, 6), 0, (0, s * 24, 0))
cx(h, "Cabelo", (0, -13, 163.4), (22, 7, 7), 1.0)
cx(h, "Cabelo luz", (0, -16.4, 163), (9, 2, 5), 0.4)
for dx, dz, a, w in ((0, -5.2, 0, 7), (5.4, -3.4, -46, 5), (6.8, 1.6, 90, 6), (-4.8, -3.6, 46, 4), (5, 6, 40, 5)):       # cicatriz em volta do olho esquerdo
    cx(h, "Cicatriz", (7.4 + dx, -15.4, 183 + dz), (w, 1.1, 1.3), 0, (0, a, 0))
c.gerar()
