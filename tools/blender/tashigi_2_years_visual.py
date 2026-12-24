# -*- coding: utf-8 -*-
"""
TASHIGI, capitã da Marinha, dois anos depois, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_tashigi_2_years_ref.glb

    blender -b -P tools/blender/tashigi_2_years_visual.py

Conferido em https://daddyjim.com/one-piece/character/Tashigi (texto): cabelo preto agora comprido, preso com uma presilha, óculos retangulares de aro vermelho, olhos
castanho-escuros; casaco de oficial em versão rosa, blusa de estampa florida, calça capri, luvas e botas rosa; espadachim.
Interpretação nossa: blusa abotoada até o pescoço, casaco vestido e aberto até o meio da coxa, sem letreiro, cor da calça e desenho da espada (Shigure, na cintura esquerda).
A Tashigi de Loguetown tem modelo próprio do Codex (`of_tashigi`) e não mudou.
"""
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import olhos_grandes, perna  # noqa: E402

PALETA = {
    "Pele": "f6cda8", "Pele sombra": "d29c78", "Corado": "f0a08c", "Olho": "fffaf2", "Íris": "5a3a26", "Pupila": "170e0a", "Boca": "a84a44", "Cabelo": "22212c", "Cabelo luz": "42404f",
    "Aro": "d2323a", "Rosa": "f08fb0", "Rosa luz": "fbb6cc", "Rosa sombra": "c9688a", "Forro": "f8ecef", "Blusa": "f8f4ea", "Blusa sombra": "d4cdbd", "Flor": "e0503e", "Flor azul": "4a86cc", "Folha": "5aa860",
    "Calça": "3c4f86", "Calça sombra": "2a3862", "Ouro": ("efb93a", 0.55, 0.3), "Couro": "5a3822", "Sola": "7a3a50",
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "2c3a66", "Cabo": "d8dce8", "Presilha": "4fb0a2",
}
c = Chefe("tashigi_2_years", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (34, 22, 14), 1.2)
cx(q, "Couro", (0, 0, 105), (33.4, 21.6, 5), 0.6)
cx(q, "Ouro", (0, -11.6, 105), (7, 1.6, 5.6), 0.6)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 16.6, 44, 9.6)                       # capri
    cx(p, "Pele", (s * 9.6, 0, 39), (11.6, 13, 10), 0.6)
    cx(p, "Rosa", (s * 9.6, 0, 22), (14.4, 17, 27), 1.0, topo=(1.12, 1.1))                       # bota rosa
    cx(p, "Rosa luz", (s * 9.6, 0, 34.6), (17.4, 20, 4.6), 0.8)
    cx(p, "Rosa", (s * 9.6, -7, 6.4), (14, 25, 8.6), 1.3, topo=(0.84, 0.7), desl=(0, 3))
    cx(p, "Rosa sombra", (s * 9.6, -9.2, 22), (1.4, 1.2, 20), 0)
    cx(p, "Sola", (s * 9.6, -5, 1.4), (15, 31, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Blusa", (0, 0, 118), (30, 19.5, 28), 1.4, topo=(1.14, 1.06))
cx(t, "Blusa", (0, 0, 142), (38.4, 23, 26), 2.0, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (12.6, 13, 12), 0.9)
cx(t, "Blusa sombra", (0, -12.0, 130), (1.4, 1.2, 46), 0)
for z in (112, 121, 130, 139, 148):
    cx(t, "Ouro", (1.8, -12.2, z), (1.8, 1.4, 1.8), 0)
for x, z, cor in ((-8, 146, "Flor"), (7, 141, "Flor azul"), (-6.6, 132, "Flor azul"), (8.4, 128, "Flor"), (-8.4, 119, "Flor"), (7, 115, "Flor azul")):
    y = -12.2 if z > 128 else -11.0
    cx(t, cor, (x, y, z), (5.4, 1.2, 2.2), 0)
    cx(t, cor, (x, y, z), (2.2, 1.2, 5.4), 0)
    cx(t, "Ouro", (x, y - 0.6, z), (1.6, 0.8, 1.6), 0)
    cx(t, "Folha", (x + 3, y + 0.2, z - 3.2), (3.4, 1, 1.6), 0, (0, 30, 0))
for s in (-1, 1):
    cx(t, "Blusa", (s * 6, -8.6, 157), (9, 6, 5), 0.7, (0, s * 26, 0))
    cx(t, "Rosa", (s * 17.6, -10, 119), (8.4, 6, 82), 1.0, (0, s * -3, 0))                       # casaco rosa
    cx(t, "Forro", (s * 13.0, -11.4, 104), (1.4, 4, 50), 0, (0, s * -3, 0))
    cx(t, "Rosa luz", (s * 13.2, -12.8, 147), (6, 2.6, 22), 0.7, (0, s * 14, 0))
    cx(t, "Rosa", (s * 21, 1, 118), (4.4, 25, 82), 1.0, (0, s * -4, 0))
    cx(t, "Rosa", (s * 14, 0, 156.6), (17, 24, 5), 1.0, (0, s * 13, 0))
    cx(t, "Rosa luz", (s * 11, 4, 161), (4, 17, 7), 0.7, (0, s * 18, 0))
    for z in (112, 124):
        cx(t, "Ouro", (s * 17.6, -13.6, z), (2.8, 1.4, 2.8), 0.4)
    cx(t, "Ouro", (s * 20, 0, 159.6), (12, 14, 2.4), 0.6, (0, s * 13, 0))                         # galão de capitã
cx(t, "Rosa", (0, 13.6, 117), (43, 5, 84), 1.0, topo=(0.94, 1), desl=(0, -2.6))
cx(t, "Rosa sombra", (0, 16.4, 90), (1.6, 1.6, 30), 0, desl=(0, -1.6))
cx(t, "Rosa sombra", (0, 15.0, 111), (28, 2, 4.6), 0.4)
cx(t, "Rosa luz", (0, 12, 161), (22, 4, 7), 0.7)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 24, 0, 149), t)
    cx(b, "Rosa", (s * 28, 0, 140), (13.6, 16.4, 26), 1.4, topo=(1.06, 1.06))
    cx(b, "Rosa", (s * 28.2, 0, 115), (12.6, 15, 24), 1.0)
    cx(b, "Rosa luz", (s * 28.2, 0, 103.6), (14.6, 17, 6), 0.8)
    cx(b, "Ouro", (s * 28.2, 0, 108.4), (13.6, 16, 1.6), 0)
    c.mao(b, s, "Rosa sombra", (28.2, 98))                                                    # luvas

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=0)
olhos_grandes(c, h, "Íris", z=182)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 7.8, -15.5, 190.6), (9, 1.5, 1.6), 0, (0, s * -9, 0))
    cx(h, "Corado", (s * 11, -15.0, 174.6), (5, 0.9, 2.2), 0)
    for z in (177.6, 187.4):                                                              # óculos: só o aro, o olho aparece
        cx(h, "Aro", (s * 7.6, -18.2, z), (12.6, 1.2, 1.3), 0)
    for x in (1.6, 13.4):
        cx(h, "Aro", (s * x, -18.2, 182.5), (1.3, 1.2, 10.6), 0)
    cx(h, "Aro", (s * 15.8, -8, 184), (1.2, 20, 1.4), 0)
    cx(h, "Cabelo", (s * 16.4, 5, 182), (4, 20, 30), 1.0)
    cx(h, "Cabelo", (s * 16.4, -8.4, 176), (3.8, 6, 32), 0.7, topo=(1.1, 1.3))
    for k in range(3):
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * (2.8 + k * 4.9), -16.0, 193.4), (5.6, 3.4, 8 + k * 1.4), 0.6, (180, s * (16 - k * 5), 0), topo=(0.5, 0.7))
cx(h, "Aro", (0, -18.2, 184), (3.4, 1.2, 1.3), 0)
cx(h, "Boca", (0, -15.0, 170.4), (6.4, 1.1, 1.5), 0)
cx(h, "Cabelo", (0, 1.4, 197), (32.6, 30, 6), 1.8)
cx(h, "Cabelo", (0, 15, 172), (32, 6, 48), 1.2)
cx(h, "Cabelo", (0, 20.4, 142), (28, 5.4, 34), 1.2, topo=(1.1, 1), desl=(0, -2))
for i in range(4):
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", ((i - 1.5) * 7, 21.6, 126), (7.6, 5, 14), 0.8, (180, (i - 1.5) * 4, 0), topo=(0.4, 0.6))
cx(h, "Presilha", (0, 19.4, 180), (17, 3.4, 6), 1.0)                                          # presilha segura a parte de cima
cx(h, "Ouro", (0, 21.4, 180), (5, 1.2, 3), 0.3)
for s in (-1, 1):
    bastao(h, "Cabelo luz", (s * 16, 12, 190), (s * 7, 19, 181), 4, 0.6)

# Shigure na cintura esquerda
ONDE, GIRO = Vector((26, -15, 108)), (46, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 9.6, ONDE + v * 86, 5.0, 0.6)
bastao(t, "Rosa luz", ONDE + v * 22, ONDE + v * 26, 6, 0.4)
bastao(t, "Ouro", ONDE + v * 82, ONDE + v * 88, 5.8, 0.5)
bastao(g, "Cabo", (0, 14, 0), (0, -6, 0), 4.0, 0.6)
for k in range(4):
    cx(g, "Bainha", (0, 11 - k * 4.6, 0), (4.4, 1.6, 4.4), 0, (0, 45, 0))
cx(g, "Ouro", (0, -7.4, 0), (9, 2.2, 9), 1.6)
cx(g, "Aço", (0, -44, 0), (1.6, 71, 4.2), 0.4)
cx(g, "Aço luz", (0, -44, -2.0), (0.8, 70, 1.0), 0)
cx(g, "Aço", (0, -81, 0.7), (1.4, 6, 2.6), 0.3)
c.gerar("f")
