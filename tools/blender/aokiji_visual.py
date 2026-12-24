# -*- coding: utf-8 -*-
"""
AOKIJI, o Almirante Faisão Azul, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_aokiji_ref.glb

    blender -b -P tools/blender/aokiji_visual.py

Conferido em https://daddyjim.com/one-piece/character/Kuzan (texto): altíssimo (2,98 m) e esguio, cachos pretos até o queixo que abrem nas pontas, pele bronzeada;
na Marinha, colete branco abotoado sobre camisa azul-marinho, calça branca, gravata amarela e máscara de dormir na testa.
Interpretação nossa: sapatos, sem o casaco nos ombros (a fonte não o cita) e uma crosta de gelo no antebraço direito, para ler o poder dele de longe. O Kuzan pirata
tem outro visual e corpo próprio (kuzan_visual.py).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "c98f64", "Pele sombra": "966240", "Pele luz": "dba67a", "Olho": "fffaf0", "Íris": "2c211c", "Pupila": "110c0a", "Boca": "6e3a30",
    "Cabelo": "1b1a22", "Cabelo luz": "35333f", "Branco": "f6f4ee", "Branco sombra": "d0ccc2", "Marinho": "26345e", "Marinho luz": "3a4c80", "Marinho sombra": "1a2444",
    "Gravata": "f0c02e", "Gravata sombra": "c4951a", "Botão": "3a3a46", "Sapato": "2a262c", "Sola": "0f0d11", "Máscara": "5d9a5c", "Máscara luz": "86bf7e", "Preto": "1a1920",
    "Gelo": ("a9e2f7", 0.1, 0.18), "Gelo luz": ("e4f8ff", 0.05, 0.12), "Gelo sombra": ("6fb9dc", 0.1, 0.25),
}
c = Chefe("aokiji", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 99))
cx(q, "Branco", (0, 0, 99), (35, 22, 13), 1.0)
cx(q, "Sapato", (0, 0, 106), (36.4, 23.4, 4), 0.5)
cx(q, "Gravata sombra", (0, -12.4, 106), (6, 1.4, 5), 0.4)
for s in (-1, 1):
    p = perna(c, q, s, "Branco", "Branco sombra", "Sapato", "Sola", 17, 11, 11)              # pernas longas e finas
    cx(p, "Sapato", (s * 11, -22, 5), (9, 7, 5), 0.6, topo=(0.7, 0.6))

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Branco", (0, 0, 121), (36, 21, 32), 1.4)
cx(t, "Branco", (0, 0, 143), (45, 24, 24), 1.8)
cx(t, "Pele", (0, 1, 160), (15, 15, 12), 1.0)
cx(t, "Marinho", (0, -10.6, 150), (17, 5, 14), 0.8, topo=(1.4, 1))                         # camisa no decote do colete
cx(t, "Gravata", (0, -13.4, 153.6), (6.4, 3, 5), 0.6, topo=(1.1, 1))
cx(t, "Gravata", (0, -13.4, 144), (6, 2.2, 15), 0.5, topo=(0.7, 1))
cx(t, "Gravata sombra", (0, -14.6, 146), (4.6, 0.6, 1.4), 0, (0, 28, 0))
cx(t, "Gravata sombra", (0, -14.6, 141), (5, 0.6, 1.4), 0, (0, 28, 0))
cx(t, "Branco sombra", (0.8, -12.2, 121), (1.2, 1.4, 32), 0)
for s in (-1, 1):
    cx(t, "Branco sombra", (s * 9.6, -12.8, 149), (2.2, 1.6, 19), 0, (0, s * 22, 0))           # borda do decote
    for z in (112, 120, 128, 136):
        cx(t, "Botão", (s * 5.4, -12.4 if z < 136 else -12.8, z), (2.4, 1.4, 2.4), 0.3)
    cx(t, "Branco sombra", (s * 11.6, -11.2, 116), (8, 1.2, 1.6), 0, (0, s * -8, 0))            # bolso
    cx(t, "Marinho luz", (s * 7.4, -9.6, 159), (9, 6, 6), 0.7, (0, s * 32, 0))                 # colarinho
    cx(t, "Branco", (s * 15, 0, 156.6), (16, 23, 5), 1.0, (0, s * 14, 0))
cx(t, "Marinho", (0, 8, 158), (18, 6, 7), 0.7)
cx(t, "Branco sombra", (0, 11.2, 112), (22, 1.4, 3), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 150), t)
    cx(b, "Marinho", (s * 33.6, 0, 141), (15.5, 18.5, 26), 1.4, topo=(1.05, 1.05))
    if s > 0:
        cx(b, "Marinho", (s * 33.8, 0, 114), (14, 16.4, 27), 1.2)
        cx(b, "Marinho luz", (s * 33.8, 0, 101.6), (15.6, 18, 5), 0.7)
        c.mao(b, s, "Pele", (33.8, 96), "Pele luz")
    else:                                                                             # manga dobrada e gelo subindo do punho
        cx(b, "Marinho luz", (-33.8, 0, 124.6), (17, 20, 5), 0.8)
        cx(b, "Pele", (-33.8, 0, 111), (12.6, 14.6, 23), 1.0)
        for k in range(7):
            x, y, z, a = ((-8, -3, 104, 14), (-7, 5, 110, 17), (0, -9, 106, 13), (5, -7, 111, 9), (1, 9, 105, 13), (7, 3, 106, 11), (-4, -8, 114, 9))[k]
            cx(b, ("Gelo", "Gelo luz", "Gelo sombra")[k % 3], (-33.8 + x, y, z), (6.4, 6.4, a), 0.6, (y * 1.6, -x * 1.6, k * 25), topo=(0.3, 0.3))
        m = c.mao(b, s, "Gelo", (33.8, 96), "Gelo luz")
        cx(m, "Gelo luz", (-33.8, -9.4, 88), (9, 1.4, 8), 0.4)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=5, sobe=-0.6)
for s in (-1, 1):
    cx(h, "Pele sombra", (s * 7.3, -15.4, 184.8), (9.4, 1.4, 2), 0)                           # pálpebra pesada
    cx(h, "Cabelo", (s * 16.8, 2, 183), (4.6, 24, 26), 1.4)
    for k in range(4):                                                               # cachos que abrem na ponta, até o queixo
        y = -10 + k * 7.6
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * 19.4, y, 174), (7.4, 8, 12), 1.4, (0, s * -16, 0))
        cx(h, ("Cabelo luz", "Cabelo")[k % 2], (s * 22.4, y, 166.6), (8.6, 8, 7.6), 1.6, (0, s * -34, 0))
    cx(h, "Cabelo", (s * 9.6, -15.8, 194.4), (13, 4, 7), 1.0, (0, s * 20, 0))
cx(h, "Boca", (0, -14.9, 170), (10, 1.1, 1.5), 0)
cx(h, "Pele sombra", (0, -14.8, 166.6), (5, 0.9, 1), 0)
cx(h, "Cabelo", (0, 1, 198), (34, 31, 7), 2.2)
for i in range(4):
    for k in range(3):
        cx(h, "Cabelo luz" if (i + k) % 3 == 0 else "Cabelo", ((i - 1.5) * 8.4, -9 + k * 9.6, 202), (9.6, 10.6, 6.6), 1.8, (0, 0, (i + k) * 20))
for i in range(5):
    for j in range(3):
        cx(h, ("Cabelo", "Cabelo luz")[(i + j) % 2], ((i - 2) * 7.4, 16.6 + j * 1.4, 187 - j * 10), (8.6, 7.4, 11), 1.6, (j * -9, 0, 0))
# máscara de dormir empurrada para a testa, com olhos desenhados
cx(h, "Preto", (0, 0.4, 192.4), (35, 33.4, 2.6), 0)
for s in (-1, 1):
    cx(h, "Máscara", (s * 7.6, -18.0, 193), (14.4, 3, 8), 1.2)
    cx(h, "Olho", (s * 7.6, -19.8, 193), (7.4, 0.8, 4), 0)
    cx(h, "Preto", (s * 7.6, -20.4, 193), (2.4, 0.6, 3.2), 0)
cx(h, "Máscara luz", (0, -18.6, 196.4), (26, 1.4, 1), 0)
c.gerar()
