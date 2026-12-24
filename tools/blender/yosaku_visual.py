# -*- coding: utf-8 -*-
"""
YOSAKU, caçador de recompensas, par do Johnny (23/12/2026). Saída: mapas/modelos/pi_yosaku_ref.glb

    blender -b -P tools/blender/yosaku_visual.py

Conferido em https://daddyjim.com/one-piece/character/Yosaku (texto): casaco verde sobre camisa preta, protetor vermelho amarrado na testa, bermuda amarela
xadrez, sapatos escuros, tatuagem no rosto que com a do Johnny escreve 海賊, facão nakiri na cintura. Formato do protetor, cabeça raspada e barba por
fazer: interpretação nossa. A tatuagem fica na bochecha direita, a do Johnny na esquerda: lado a lado, as duas aparecem.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import ZOKU, nakiri  # noqa: E402

PALETA = {
    "Pele": "d9a06e", "Pele sombra": "aa7349", "Pele luz": "e8b482", "Olho": "fff9ec", "Íris": "2a1d18", "Pupila": "0f0b0b", "Tinta": "1d2438", "Boca": "5b2420", "Dente": "fffbee",
    "Cabelo": "2a2326", "Raspado": "8a6248", "Protetor": "c22d2a", "Protetor luz": "e2524a", "Protetor sombra": "8a1c1f",
    "Casaco": "3f8a4a", "Casaco luz": "5fae69", "Casaco sombra": "2a6034", "Camisa": "25242b", "Camisa luz": "3c3a45", "Bermuda": "efc53f", "Xadrez": "b9791f", "Xadrez luz": "fbe48c",
    "Sapato": "33272a", "Sola": "18120f", "Meia": "efe8d8",
    "Ouro": ("e6ad38", 0.5, 0.35), "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Aço escuro": ("76808f", 0.5, 0.4), "Cabo": "a82c2c", "Laço": "efe6cf",
}
c = Chefe("yosaku", PALETA)
cx, bastao = c.caixa, c.bastao


def xadrez(g, x, y0, z0, z1, larg, prof):
    """Listras em relevo, nas quatro faces."""
    for k in (-1, 1):
        for f in (-1, 1):
            cx(g, "Xadrez", (x + k * larg * 0.25, y0 + f * prof / 2, (z0 + z1) / 2), (1.8, 0.9, z1 - z0), 0)
            cx(g, "Xadrez", (x + f * larg / 2, y0 + k * prof * 0.25, (z0 + z1) / 2), (0.9, 1.8, z1 - z0), 0)
    z = z0 + 4
    while z < z1:
        cx(g, "Xadrez", (x, y0, z), (larg + 1.0, prof + 1.0, 1.7), 0)
        cx(g, "Xadrez luz", (x, y0, z + 3), (larg + 0.6, prof + 0.6, 0.9), 0)
        z += 9


q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Bermuda", (0, 0, 98), (40, 24, 14), 1.0)
cx(q, "Camisa luz", (0, 0, 105), (41.4, 25.4, 4), 0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12, 0, 96), q)
    cx(p, "Bermuda", (s * 12.6, 0, 74), (23, 24, 42), 1.2, topo=(0.9, 0.96))
    xadrez(p, s * 12.6, 0, 55, 90, 22.6, 23.8)
    cx(p, "Pele", (s * 12.4, 0, 40), (14, 15.5, 30), 1.0)
    cx(p, "Pele", (s * 12.4, 0.6, 21), (13, 14.5, 22), 1.0, topo=(1.12, 1.12))
    cx(p, "Pele sombra", (s * 12.4, -8, 47), (7, 1, 1.2), 0)
    cx(p, "Meia", (s * 12.4, 0.4, 13.5), (15, 16.5, 5), 0)
    cx(p, "Sapato", (s * 12.4, 0, 8), (17.5, 20, 9), 1.0)
    cx(p, "Sapato", (s * 12.4, -9, 6), (17, 25, 8), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Sola", (s * 12.4, -5, 1.4), (18.5, 35, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 121), (37, 21, 30), 1.0)
cx(t, "Camisa", (0, 0, 143), (47, 23, 22), 1.4)
cx(t, "Pele", (0, 1, 159), (17, 16, 12), 1.0)
cx(t, "Pele", (0, -11.4, 151.8), (12, 2.4, 6), 0, topo=(1.4, 1))
for k in range(3):
    cx(t, "Camisa luz", (0, -11.9, 122 + k * 8), (18, 1, 1.2), 0)
for s in (-1, 1):                                                                  # casaco comprido, aberto, gola larga
    cx(t, "Casaco", (s * 18.4, -10.8, 121), (15, 6, 74), 1.0, (0, s * -2, 0))
    cx(t, "Casaco luz", (s * 11.6, -14.0, 121), (2.4, 1.2, 73), 0, (0, s * -2, 0))
    cx(t, "Casaco", (s * 23.6, 0, 121), (6, 26, 74), 1.0, (0, s * -3, 0))
    cx(t, "Casaco", (s * 17, 0, 156), (18, 25, 5), 1.0, (0, s * 14, 0))
    cx(t, "Casaco luz", (s * 11.4, -13.6, 151), (9, 3.6, 13), 0.6, (0, s * 30, 0), topo=(1.4, 1))
    cx(t, "Casaco sombra", (s * 19, -14.0, 106), (10, 1.4, 2), 0)
cx(t, "Casaco", (0, 11.6, 121), (49, 5, 74), 1.0, topo=(0.94, 1))
cx(t, "Casaco luz", (0, 11.8, 160), (28, 5, 7), 0.8)
cx(t, "Casaco sombra", (0, 14.4, 104), (1.6, 1, 40), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 32, 0, 149), t)
    cx(b, "Casaco", (s * 36, 0, 139), (17, 20, 30), 1.4, topo=(1.04, 1.04))
    cx(b, "Casaco", (s * 36.4, 0, 116), (16.5, 19, 18), 1.0)
    cx(b, "Casaco luz", (s * 36.4, 0, 108), (18, 20.5, 5), 0.6)                    # manga dobrada
    cx(b, "Pele", (s * 36.4, 0, 100), (12.5, 14.5, 14), 0.8)
    c.mao(b, s, "Pele", (36.4, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-9)
cx(h, "Raspado", (0, 1.4, 195.4), (30.6, 28, 3), 0.8)
cx(h, "Raspado", (0, 13.6, 185), (30.4, 3, 20), 0.6)
# protetor de testa vermelho: placa na frente, abas do lado do rosto e nó atrás
cx(h, "Protetor", (0, 0, 192.6), (33.4, 32.4, 6.4), 0.9)
cx(h, "Protetor luz", (0, -16.6, 194), (24, 2.6, 7), 0.7, topo=(0.8, 1))
cx(h, "Protetor sombra", (0, -18.2, 194), (12, 0.8, 1.6), 0)
for s in (-1, 1):
    cx(h, "Protetor", (s * 16.8, -5, 181), (2.6, 9, 20), 0.7, topo=(1, 1.3))
    cx(h, "Protetor sombra", (s * 18.2, -5, 173), (0.8, 7, 1.4), 0)
    cx(h, "Protetor", (s * 5, 18.6, 181), (6, 2.4, 20), 0, (-10, s * 14, 0), topo=(0.7, 1))
    cx(h, "Raspado", (s * 9.6, -14.0, 166.2), (6, 1, 2.6), 0)
cx(h, "Protetor sombra", (0, 17.4, 192), (8, 5, 7), 0.7)
c.desenho(h, "Tinta", ZOKU, (-9.4, -14.9, 174.6), 0.88, 0.8, nas_costas=False)
cx(h, "Raspado", (0, -14.2, 164.6), (13, 1, 2.6), 0)
cx(h, "Boca", (2.6, -14.9, 169.8), (12, 1.2, 3.0), 0, (0, -4, 0))
cx(h, "Dente", (2.6, -15.4, 170.3), (10.6, 0.8, 1.5), 0, (0, -4, 0))

nakiri(c, t)
c.gerar()
