# -*- coding: utf-8 -*-
"""
FULLBODY "Punho de Ferro", tenente da Marinha à paisana no Baratie (23/12/2026). Saída: mapas/modelos/pi_fullbody_ref.glb

    blender -b -P tools/blender/fullbody_visual.py

Conferido em https://daddyjim.com/one-piece/character/Fullbody (texto): cabelo rosa penteado, cicatriz sob o olho direito, terno branco riscado,
parafusos de ferro presos aos nós dos dedos. Camisa, gravata, sapato e cavanhaque nenhum: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "e6ae80", "Pele sombra": "b67d55", "Pele luz": "f2c096", "Olho": "fff9ec", "Íris": "3a4a6a", "Pupila": "0f0b0b", "Cicatriz": "8f3b30", "Boca": "6d2b26", "Dente": "fffbee",
    "Cabelo": "e487ae", "Cabelo luz": "f7a9c8", "Cabelo sombra": "b85d86", "Terno": "f2f0ea", "Terno sombra": "cfccc4", "Risca": "8790a6", "Camisa": "39466e", "Gravata": "c23a3e",
    "Gravata luz": "e05c5a", "Sapato": "6b3f26", "Sola": "2a1a12", "Ouro": ("e6ad38", 0.5, 0.35), "Ferro": ("7d8794", 0.6, 0.35), "Ferro luz": ("b8c1cd", 0.6, 0.3), "Ferro escuro": ("4b525d", 0.5, 0.45),
}
c = Chefe("fullbody", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Terno", (0, 0, 98), (42, 25, 14), 1.0)
for s in (-1, 1):
    p = perna(c, q, s, "Terno", "Terno sombra", "Sapato", "Sola", 20.5, 12)
    for k in (-1, 1):
        cx(p, "Risca", (s * 12.4 + k * 5.6, -11.6, 55), (0.8, 1, 82), 0)
        cx(p, "Risca", (s * 12.4 + k * 5.6, 11.6, 55), (0.8, 1, 82), 0)
        cx(p, "Risca", (s * 23, k * 5, 55), (1, 0.8, 82), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Terno", (0, 0, 120), (42, 25, 34), 1.2)
cx(t, "Terno", (0, 0, 144), (53, 27, 23), 1.6)
cx(t, "Terno", (0, 0, 101), (46, 28, 12), 1.0, topo=(0.94, 0.94))
cx(t, "Pele", (0, 1, 159), (18, 17, 12), 1.0)
cx(t, "Camisa", (0, -12.6, 146), (9, 3.4, 22), 0, topo=(2.2, 1))
cx(t, "Camisa", (0, -9.6, 157.4), (19, 6, 6), 0.7)
cx(t, "Gravata", (0, -14.8, 153.6), (5.6, 2, 4.6), 0, topo=(1.3, 1))
cx(t, "Gravata", (0, -14.8, 143), (5, 1.6, 18), 0, topo=(0.6, 1))
cx(t, "Gravata luz", (0, -15.8, 145), (4.6, 0.6, 1.8), 0, (0, 30, 0))
for s in (-1, 1):
    cx(t, "Terno", (s * 10.6, -14.6, 146.5), (9, 2.6, 25), 0.6, (0, s * 18, 0))     # lapela
    cx(t, "Terno sombra", (s * 5.8, -15.6, 146), (1.2, 1.2, 25), 0, (0, s * 18, 0))
    cx(t, "Terno", (s * 17, 1, 157), (22, 24, 6), 1.2, (0, s * 14, 0))
    cx(t, "Terno sombra", (s * 14, -13.2, 111), (11, 1.4, 2), 0)
    for f in (-1, 1):
        for x in (13, 19):
            cx(t, "Risca", (s * x, f * 12.9, 112), (0.8, 1, 32), 0)
        cx(t, "Risca", (s * 20.6, f * 13.9, 143), (0.8, 1, 20), 0)
for x in (-4, 4):
    cx(t, "Risca", (x, 12.9, 118), (0.8, 1, 44), 0)
    cx(t, "Risca", (x, 13.9, 144), (0.8, 1, 20), 0)
cx(t, "Terno sombra", (0, -13.0, 113), (1.4, 1, 32), 0)
for k in range(2):
    cx(t, "Ouro", (-3.4, -13.4, 127 - k * 10), (2.6, 1.4, 2.6), 0)
cx(t, "Gravata", (16, -14.4, 149), (7, 1.6, 4), 0, topo=(0.5, 1))                    # lenço no bolso

for s in (-1, 1):
    b = c.grupo("Braço", (s * 35, 0, 149), t)
    cx(b, "Terno", (s * 39, 0, 139), (18, 21, 30), 1.5, topo=(1.04, 1.04))
    cx(b, "Terno", (s * 39.4, 0, 113), (16, 18.5, 26), 1.0)
    cx(b, "Camisa", (s * 39.4, 0, 99.6), (15, 17, 3), 0)
    for k in (-1, 1):
        cx(b, "Risca", (s * 47.8, k * 5, 126), (1.2, 0.8, 50), 0, (0, s * 1, 0))
    m = c.mao(b, s, "Pele", (39.4, 94))
    cx(m, "Ferro escuro", (s * 46.4, -0.4, 78), (3.4, 18.6, 5), 0.5)                   # soqueira: placa e um parafuso por dedo
    for k in range(4):
        y = -7.0 + k * 4.4
        cx(m, "Ferro", (s * 49.4, y, 78), (4, 3.6, 4.2), 0)
        cx(m, "Ferro luz", (s * 52.2, y, 78), (2.2, 2.4, 2.6), 0)
        cx(m, "Ferro escuro", (s * 39.4, y, 70.6), (10, 3.2, 2.6), 0)

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-7)
cx(h, "Cicatriz", (-7.6, -15.2, 176.6), (8.5, 1, 1.3), 0, (0, 14, 0))
for x in (-9.6, -5.8):
    cx(h, "Cicatriz", (x, -15.3, 176.6 + (x + 7.6) * -0.2), (0.9, 1, 3.6), 0, (0, 14, 0))
cx(h, "Boca", (1.6, -14.9, 169.8), (11, 1.2, 2.2), 0, (0, -7, 0))
cx(h, "Pele sombra", (0, -14.3, 165.2), (6, 1, 1.2), 0)
# cabelo penteado para trás, repartido na direita dele
cx(h, "Cabelo", (0, 1.6, 197), (32, 29.5, 7), 1.6, topo=(0.9, 0.94))
cx(h, "Cabelo", (0, 14, 183), (31.6, 5, 27), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.6, 5, 189.5), (3.6, 19, 14), 0.8)
    cx(h, "Cabelo sombra", (s * 15.4, -6, 184), (2.6, 4.6, 11), 0)
for i in range(5):
    x = -7 + i * 4.9
    cx(h, ("Cabelo luz", "Cabelo")[i % 2], (x, -9, 201 - abs(i - 1.6) * 0.7), (5.2, 15, 5), 0.8, (16, 0, 8), topo=(0.9, 0.9))
    cx(h, ("Cabelo luz", "Cabelo")[i % 2], (x, 6, 201.6 - abs(i - 1.6) * 0.7), (5.0, 17, 3.4), 0.6, (-10, 0, 4))
cx(h, "Cabelo", (6, -14.6, 195.4), (18, 4.6, 6), 1.0, (0, 9, 0))
cx(h, "Cabelo sombra", (-9.6, -12.6, 198.6), (1.2, 8, 2), 0)

c.gerar()
