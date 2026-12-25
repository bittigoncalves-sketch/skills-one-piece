# -*- coding: utf-8 -*-
"""
SABO adulto, chefe do Estado-Maior do Exército Revolucionário, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_sabo_ref.glb
Serve às duas fichas do jogo (`sabo` e `sabo_flame_emperor`): o título muda, a roupa é a mesma.

    blender -b -P tools/blender/sabo_visual.py

Conferido em https://daddyjim.com/one-piece/character/Sabo (texto): loiro ondulado, cicatriz de queimadura no olho esquerdo, cartola preta com os óculos azuis em volta,
casaco preto comprido com fivela na manga esquerda, camisa azul com colete da mesma cor, lenço de babados no pescoço, calça larga azul-clara, botas pretas,
luvas marrons.
Interpretação nossa: casaco até o meio da coxa e aberto (comprido, a perna o atravessaria); o cano de ferro com que ele luta (de memória da obra, a fonte não o cita)
vai atravessado nas costas. O Sabo criança da Dawn é outro corpo e não mudou.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna  # noqa: E402

PALETA = {
    "Pele": "f2c39c", "Pele sombra": "c48f6a", "Pele luz": "fbd7b6", "Queimado": "b4604a", "Queimado luz": "cc7c62", "Olho": "fffaf2", "Íris": "2a3448", "Pupila": "101420", "Boca": "8a4a3c",
    "Cabelo": "f1cb50", "Cabelo luz": "ffe58c", "Cabelo sombra": "c99c2c", "Preto": "25232c", "Preto luz": "403d4b", "Preto sombra": "17161c", "Forro": "34426e",
    "Azul": "3f66b4", "Azul luz": "5f88d6", "Azul sombra": "2b4884", "Colete": "2f4f94", "Branco": "f7f5ef", "Branco sombra": "cfcac0", "Calça": "a9cbe4", "Calça sombra": "7fa5c2",
    "Couro": "7a4c2c", "Couro luz": "9c683f", "Lente": ("5fb2e8", 0.2, 0.2), "Lente luz": "c4e6fa", "Aro": ("8c96a6", 0.55, 0.35), "Ouro": ("efb93a", 0.55, 0.3), "Sola": "0e0d11",
    "Ferro": ("7c8695", 0.65, 0.35), "Ferro luz": ("b4bdca", 0.6, 0.28), "Ferro escuro": ("4b535f", 0.55, 0.45),
}
c = Chefe("sabo", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (39, 24, 14), 1.0)
cx(q, "Couro", (0, 0, 105), (40.6, 25.6, 5.6), 0.6)
cx(q, "Ouro", (0, -13.6, 105), (9, 1.8, 7), 1.0)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 21, 34, 12.2)                      # calça larga dentro da bota
    cx(p, "Preto", (s * 12.2, 0, 23), (18.5, 21, 27), 1.1, topo=(1.12, 1.1))
    cx(p, "Preto luz", (s * 12.2, 0, 35.6), (21.6, 24, 4.6), 0.8)
    cx(p, "Ouro", (s * 12.2, -12.4, 24), (4.4, 1.4, 4), 0.4)
    cx(p, "Preto luz", (s * 12.2, -11, 24), (17, 1.4, 2.4), 0)
    cx(p, "Preto", (s * 12.2, -8, 6.4), (17.6, 28, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 12.2, -5, 1.4), (18.6, 35, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Colete", (0, 0, 121), (36, 22, 32), 1.4)
cx(t, "Colete", (0, 0, 143), (45, 24.5, 24), 1.8)
cx(t, "Azul", (0, -11.2, 150), (12, 4, 14), 0.7, topo=(1.7, 1))
cx(t, "Pele", (0, 1, 160), (15.5, 15, 12), 1.0)
cx(t, "Azul sombra", (0, -12.2, 126), (1.4, 1.4, 38), 0)
for s in (-1, 1):
    for z in (112, 121, 130):
        cx(t, "Ouro", (s * 5, -12.2, z), (2.6, 1.4, 2.6), 0.4)
    cx(t, "Preto", (s * 18.6, -11.4, 118), (11.4, 6, 84), 1.0, (0, s * -4, 0))                  # casaco aberto, lapela larga
    cx(t, "Preto luz", (s * 13.4, -14.2, 145), (7, 2.6, 26), 0.7, (0, s * 14, 0))
    cx(t, "Forro", (s * 12.8, -12.6, 103), (1.8, 4, 50), 0, (0, s * -4, 0))
    cx(t, "Preto", (s * 23.6, 1, 117), (4.8, 28, 84), 1.0, (0, s * -4, 0))
    cx(t, "Preto", (s * 17, 0, 157), (22, 27, 6), 1.2, (0, s * 13, 0))
    cx(t, "Preto", (s * 13.4, 4, 164), (4.4, 20, 11), 0.9, (0, s * 14, 0))                      # gola levantada
    for z in (112, 124):
        cx(t, "Ouro", (s * 18.6, -15, z), (3, 1.4, 3), 0.4)
cx(t, "Preto", (0, 15.4, 116), (49, 5, 86), 1.0, topo=(0.94, 1), desl=(0, -3))
cx(t, "Preto luz", (0, 16.6, 109), (32, 2, 5), 0.4)
cx(t, "Preto sombra", (0, 18.4, 88), (1.6, 1.6, 30), 0, desl=(0, -1.8))
cx(t, "Preto", (0, 13.4, 164), (28, 4.4, 11), 0.9)
for k, (z, w) in enumerate(((157.6, 15), (152, 13), (146.4, 10.4))):                            # lenço de babados
    cx(t, "Branco" if k % 2 == 0 else "Branco sombra", (0, -14.2 - k * 0.7, z), (w, 5, 6.6), 1.0, (-10, 0, 0), topo=(0.8, 0.7))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 150), t)
    cx(b, "Preto", (s * 34.4, 0, 140), (17, 20, 28), 1.5, topo=(1.05, 1.05))
    cx(b, "Preto", (s * 34.6, 0, 114), (15.4, 18, 24), 1.2)
    cx(b, "Preto luz", (s * 34.6, 0, 103), (17.4, 20, 6), 0.8)
    if s > 0:                                                                        # fivela da manga esquerda
        cx(b, "Couro", (34.4, 0, 134), (18.4, 21.4, 5), 0.6)
        cx(b, "Ouro", (43.8, 0, 134), (1.8, 7, 7), 0.6)
        cx(b, "Couro", (44.8, 0, 134), (0.8, 3, 3), 0)
    cx(b, "Couro luz", (s * 34.6, 0, 98.6), (14.4, 16.4, 4), 0.6)
    m = c.mao(b, s, "Couro", (34.6, 95), "Couro luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-4)
cx(h, "Queimado", (8.4, -14.7, 184), (12, 0.9, 13), 0)                                         # queimadura em volta do olho esquerdo
cx(h, "Queimado luz", (13, -14.9, 178.6), (4, 0.9, 6), 0)
cx(h, "Queimado", (15.2, -9, 184), (0.9, 10, 11), 0)
cx(h, "Boca", (0.8, -14.9, 170.4), (10, 1.1, 1.6), 0, (0, -5, 0))
cx(h, "Boca", (6, -14.9, 171.6), (2.2, 1.1, 1.6), 0, (0, -34, 0))
cx(h, "Cabelo", (0, 14.6, 180), (32, 5, 31), 1.0)
cx(h, "Cabelo", (0, 1.4, 196), (32, 29, 4), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 16.4, 5, 181), (4, 19, 28), 1.0)
    for k in range(3):                                                               # ondas soltas até a nuca
        cx(h, ("Cabelo luz", "Cabelo", "Cabelo sombra")[k], (s * (17.6 + (k % 2) * 1.8), -7 + k * 1.4, 186 - k * 8.6), (5.4, 8, 10), 1.2, (0, s * (12 if k % 2 else -12), 0))
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * (2.6 + k * 5), -16.4, 192.6 - k), (6, 3.6, 8 + k * 2), 0.7, (180, s * (20 - k * 5), 0), topo=(0.5, 0.7))
for i in range(5):
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], ((i - 2) * 6.6, 17.6, 166 + (i % 2) * 2), (7, 5.4, 12), 1.0, (168, (i - 2) * 5, 0), topo=(0.5, 0.6))
# cartola com os óculos em volta
A = (-4, 0, 0)
for tam in ((52, 32), (47, 42), (42, 47), (32, 52)):
    cx(h, "Preto", (0, 1, 199), (tam[0], tam[1], 2.8), 0.6, A)
cx(h, "Preto", (0, 2, 212), (31, 31, 24), 1.4, A, topo=(1.12, 1.12))
cx(h, "Preto luz", (0, 2.8, 224.4), (35, 35, 2), 0.6, A)
cx(h, "Couro", (0, 1.4, 204), (33, 33, 5), 0.6, A)
for s in (-1, 1):
    for w, a in ((13, 7), (10, 10)):
        cx(h, "Aro", (s * 8, -16.6, 205.4), (w, 4, a), 0.6, A)
    cx(h, "Lente", (s * 8, -18.9, 205.4), (8.6, 1, 6), 0, A)
    cx(h, "Lente luz", (s * 8 - 1.8, -19.6, 206.8), (3, 0.5, 1.2), 0, (0, 28, 0))
cx(h, "Aro", (0, -17, 205.4), (4, 2, 2), 0)

# cano de ferro nas costas
g = c.guardada((-28, 24, 158), (90, -35, 0), 90)
bastao(g, "Ferro", (0, 22, 0), (0, -88, 0), 4.6, 0.6)
for y in (20, -26, -84):
    bastao(g, "Ferro escuro", (0, y + 2.4, 0), (0, y - 2.4, 0), 6.2, 0.7)
cx(g, "Ferro luz", (0, -50, -2.6), (1.6, 44, 0.8), 0)
c.gerar()
