# -*- coding: utf-8 -*-
"""
YAMATO, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_yamato_ref.glb

    blender -b -P tools/blender/yamato_visual.py

Conferido em https://daddyjim.com/one-piece/character/Yamato (texto): 2,63 m, cabelo branco comprido preso por hastes laranja num rabo que passa a verde-água e a azul
nas pontas, olhos grandes e laranja, chifres vermelhos que clareiam na base, argolas de ouro nas orelhas, blusa branca sem mangas com losangos, hakama
vermelho de desenho índigo na barra, sandálias, nio-dasuki (corda grossa) roxo e branco nas costas, ao modo do Oden.
Interpretação nossa: blusa fechada até o pescoço, com faixa larga na cintura e braçadeiras; cabelo até o quadril; o kanabo com que luta (de memória da obra, a fonte não o
cita) atravessado nas costas.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import olhos_grandes  # noqa: E402

PALETA = {
    "Pele": "f8d3b6", "Pele sombra": "d6a282", "Corado": "f2a08e", "Olho": "fffaf2", "Íris": "f08a24", "Pupila": "2a140a", "Boca": "a8443e", "Dente": "fffdf6",
    "Cabelo": "f4f5f8", "Cabelo luz": "ffffff", "Cabelo sombra": "cfd6e0", "Água": "8edcd2", "Azul": "3f83cc", "Haste": "f08a2e", "Chifre": "cc2c30", "Chifre base": "f2cdb0",
    "Branco": "f8f6f1", "Branco sombra": "d0ccc4", "Losango": "d03a34", "Vermelho": "cc2f33", "Vermelho luz": "e5534d", "Vermelho sombra": "94191f", "Índigo": "33407e", "Índigo luz": "5566ae",
    "Roxo": "6f42a2", "Roxo sombra": "50297c", "Ouro": ("efb93a", 0.55, 0.3), "Madeira": "b98a52", "Tira": "7a2630", "Sola": "8a5e34",
    "Ferro": ("4a5160", 0.6, 0.38), "Ferro luz": ("8b95a6", 0.6, 0.3), "Couro": "6a3f26",
}
c = Chefe("yamato", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Vermelho", (0, 0, 97), (38, 25, 15), 1.4)
cx(q, "Branco", (0, 0, 107), (35, 23, 8), 1.0)                                              # faixa larga
cx(q, "Vermelho sombra", (0, 0, 103), (37, 25, 2), 0)
cx(q, "Branco sombra", (-6, -13.4, 98), (6, 2.4, 20), 0.5, (0, 7, 0))
cx(q, "Branco", (2, -13.4, 97), (6, 2.4, 23), 0.5, (0, -6, 0))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11, 0, 95), q)
    cx(p, "Vermelho", (s * 12.2, 0, 73), (24, 29, 44), 1.6, topo=(0.84, 0.9))                 # hakama: pregas largas
    cx(p, "Vermelho", (s * 12.8, 0, 34), (25.4, 33, 34), 1.4, topo=(0.95, 0.92))
    for k in range(3):
        x = s * 12.4 + (k - 1) * 7
        bastao(p, "Vermelho sombra", (x * 0.94, -13.6, 90), (x, -15.2, 53), 1.4, 0)
        bastao(p, "Vermelho sombra", (x, -15.6, 49), (x, -16.8, 20), 1.4, 0)
    cx(p, "Índigo", (s * 12.8, 0, 19.6), (26.6, 34.4, 7), 0.8)                                 # barra índigo com volutas
    for k in range(3):
        x = s * 12.8 + (k - 1) * 8
        for lado in (-1, 1):
            cx(p, "Índigo luz", (x, lado * 17.5, 21), (5, 0.9, 1.4), 0)
            cx(p, "Índigo luz", (x + 2, lado * 17.5, 19), (1.4, 0.9, 4), 0)
            cx(p, "Índigo", (x + 1, lado * 16.9, 26.6), (4.6, 1.2, 8), 0, topo=(0.2, 1))
    cx(p, "Pele", (s * 12.4, 0, 12), (11, 12, 9), 0.6)
    cx(p, "Pele", (s * 12.4, -4, 8), (12.6, 24, 6), 1.0, topo=(0.9, 0.72), desl=(0, 3))
    cx(p, "Tira", (s * 12.4, -10.5, 10), (13.4, 4, 4), 0.5, (-12, 0, 0))
    cx(p, "Madeira", (s * 12.4, -4.6, 4), (15, 31, 3), 0.4)                                    # geta
    for y in (-11, 4):
        cx(p, "Sola", (s * 12.4, y, 1.4), (14, 4, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 106))
cx(t, "Branco", (0, 0, 120), (32, 21, 26), 1.4, topo=(1.18, 1.08))
cx(t, "Branco", (0, 0, 143), (43, 25, 26), 2.2, topo=(1.0, 0.9))
cx(t, "Pele", (0, 1, 160), (13.6, 13.6, 12), 0.9)
cx(t, "Branco", (0, 1, 157), (18, 18, 5), 0.8)
cx(t, "Vermelho", (0, 1, 159.6), (18.8, 18.8, 1.6), 0)
for x, z in ((-13, 147), (0, 140), (13, 147), (-9, 127), (9, 127), (0, 116)):                   # losangos
    cx(t, "Losango", (x, -13.2 if z > 130 else -11.8, z), (5, 1.2, 5), 0, (0, 45, 0))
for s in (-1, 1):
    cx(t, "Branco", (s * 17, 0, 155.6), (13, 19, 5), 1.0, (0, s * 14, 0))
    # nio-dasuki: duas cordas grossas que passam pelos ombros e se amarram num laço nas costas
    for k in range(7):
        a = math.radians(-62 + k * 34)
        cx(t, "Roxo" if k % 2 else "Branco", (s * (21 + math.cos(a) * 1.4), math.cos(a) * -15 + 3, 146 + math.sin(a) * 14), (8.6, 8.6, 8.6), 2.0, (0, 0, 20))
cx(t, "Roxo", (0, 17.6, 146), (15, 9, 13), 2.4)
for s in (-1, 1):
    for k in range(4):
        cx(t, "Branco" if k % 2 else "Roxo", (s * (11 + k * 6.6), 19, 148 + k * 3.6), (8.6, 8.6, 9.6), 2.0, (0, s * -24, 0))
        cx(t, "Roxo" if k % 2 else "Branco", (s * (6 + k * 3), 18.4 + k * 0.6, 137 - k * 8), (7.4, 7.4, 9), 1.8, (0, s * 16, 0))
    cx(t, "Roxo sombra", (s * 16, 20.6, 106), (7, 7, 7), 1.6)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 25, 0, 150), t)
    cx(b, "Pele", (s * 28.6, 0, 142), (13, 16, 22), 1.6)
    cx(b, "Pele", (s * 28.8, 0, 124), (11.6, 14, 18), 1.0)
    cx(b, "Vermelho", (s * 28.8, 0, 136), (14, 17, 3), 0.4)
    cx(b, "Branco", (s * 28.8, 0, 109), (13.4, 15.6, 20), 1.0)                                 # braçadeira
    for z in (103, 109, 115):
        cx(b, "Índigo", (s * 28.8, 0, z), (14.2, 16.4, 1.8), 0)
    c.mao(b, s, "Pele", (28.8, 98))

h = c.grupo("Cabeça", (0, 0, 162), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=0)
olhos_grandes(c, h, "Íris", z=182)
for s in (-1, 1):
    cx(h, "Cabelo sombra", (s * 7.8, -15.5, 190), (9, 1.6, 2), 0, (0, s * -12, 0))
    cx(h, "Corado", (s * 11, -15.0, 175), (5, 0.9, 2.4), 0)
    cx(h, "Ouro", (s * 18.6, -1, 172.6), (1.6, 6, 6), 0.6)                                      # argola
    cx(h, "Pele", (s * 18.8, -1, 172.6), (1.8, 2.6, 2.6), 0)
    c.curva(h, "Chifre", [(s * 13, -4, 199), (s * 22, -5, 205), (s * 26, -5, 214), (s * 24, -5, 223)], (8, 7.4, 5.4, 2.4), 0.8)
    cx(h, "Chifre base", (s * 12.6, -4, 198.4), (9.4, 9.4, 6), 1.2, (0, s * 40, 0))
    cx(h, "Cabelo", (s * 16.6, 4, 182), (4.2, 21, 29), 1.1)
    cx(h, "Cabelo luz", (s * 16.6, -11.4, 178), (4, 6.4, 32), 0.8, (0, s * 3, 0), topo=(1.2, 1.3))
    cx(h, "Água", (s * 17.6, -11.6, 160), (3.6, 5.4, 8), 0.6, (180, 0, 0), topo=(0.4, 0.5))
    for k in range(3):
        cx(h, ("Cabelo luz", "Cabelo")[k % 2], (s * (2.7 + k * 5), -16.4, 192.6), (5.8, 3.6, 9 + k), 0.6, (180, s * (12 - k * 4), 0), topo=(0.4, 0.7))
cx(h, "Boca", (0, -15.0, 170.6), (9, 1.1, 2.6), 0)
cx(h, "Dente", (0, -15.6, 171.2), (7.4, 0.7, 1.3), 0)
cx(h, "Cabelo", (0, 1.4, 197), (33, 31, 6), 1.8)
cx(h, "Cabelo", (0, 14.6, 181), (32, 5.4, 32), 1.2)
cx(h, "Cabelo", (0, 12, 203), (14, 14, 9), 2.0, (-24, 0, 0))                                   # rabo alto preso pelas hastes
for g in (32, -32):
    a = math.radians(g)
    bastao(h, "Haste", (math.cos(a) * -19, 15, 205 - math.sin(a) * 19), (math.cos(a) * 19, 15, 205 + math.sin(a) * 19), 2.4, 0.3)
pts = [(0, 17, 203), (0, 29, 198), (0, 33, 182), (0, 34, 164), (0, 34.6, 146), (0, 35, 128), (0, 35, 110), (0, 33, 96)]
for k, (a, d) in enumerate(zip(pts, pts[1:])):                                            # branco → verde-água → azul
    cor = ("Cabelo", "Cabelo luz", "Cabelo", "Água", "Água", "Azul", "Azul")[k]
    larg = (14, 21, 25, 26, 24, 20, 13)[k]
    m = [(a[i] + d[i]) / 2 for i in range(3)]
    comp = math.dist(a, d)
    ang = math.degrees(math.atan2(a[1] - d[1], a[2] - d[2]))
    cx(h, cor, m, (larg, 9, comp + 3), 1.6, (-ang, 0, 0))
    for s in (-1, 1):
        if k > 1:
            cx(h, cor, (s * larg * 0.46, m[1] + 1, m[2] - 5), (7, 7, 15), 0.9, (180, s * -12, 0), topo=(0.3, 0.5))

# kanabo de ferro nas costas, por baixo do rabo de cavalo
g = c.guardada((-28, 28, 150), (90, -38, 0), 90)
bastao(g, "Couro", (0, 18, 0), (0, -16, 0), 4.4, 0.5)
for k in range(5):
    cx(g, "Tira", (0, 13 - k * 6, 0), (5, 1.8, 5), 0, (0, 45, 0))
cx(g, "Ouro", (0, 19.6, 0), (6.6, 4, 6.6), 0.9)
cx(g, "Ouro", (0, -17, 0), (8, 3, 8), 0.9)
for k in range(4):
    r = 8 + k * 1.3
    bastao(g, "Ferro", (0, -18 - k * 17, 0), (0, -35 - k * 17, 0), r, 0.8)
    for a in range(0, 360, 90):
        x, z = math.cos(math.radians(a)) * (r / 2 + 0.8), math.sin(math.radians(a)) * (r / 2 + 0.8)
        cx(g, "Ferro luz", (x, -26.5 - k * 17, z), (3.4, 3.4, 3.4), 0.6, (0, 45, 0))
bastao(g, "Ouro", (0, -86, 0), (0, -90, 0), 13.4, 1.0)
c.gerar("f")
