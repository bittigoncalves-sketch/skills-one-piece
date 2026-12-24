# -*- coding: utf-8 -*-
"""
JOHNNY, caçador de recompensas, par do Yosaku (23/12/2026). Saída: mapas/modelos/pi_johnny_ref.glb

    blender -b -P tools/blender/johnny_visual.py

Conferido em https://daddyjim.com/one-piece/character/Johnny (texto): cabelo preto raspado, pele morena, 海 na bochecha esquerda, sobrancelhas bravas, óculos
escuros sempre, jaqueta azul de capuz, camisa roxa, calça bege, botas, relógio no pulso esquerdo, facão nakiri de cabo vermelho num laço de pano.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import UMI, cabelo_curto, nakiri, perna  # noqa: E402

PALETA = {
    "Pele": "c98a5a", "Pele sombra": "9a6340", "Pele luz": "da9d6b", "Olho": "fff9ec", "Íris": "2a1d18", "Pupila": "0f0b0b", "Tinta": "1d2438", "Boca": "5b2420", "Dente": "fffbee",
    "Cabelo": "1d1b20", "Cabelo luz": "33303a", "Lente": ("14151c", 0.2, 0.2), "Lente luz": "5d6b86", "Jaqueta": "2f66b0", "Jaqueta luz": "4b87d2", "Jaqueta sombra": "1f4679",
    "Camisa": "7d4a9a", "Camisa sombra": "5a3372", "Calça": "d8bd86", "Calça sombra": "ac9160", "Bota": "4a3222", "Sola": "251812", "Cinto": "3a2a20",
    "Ouro": ("e6ad38", 0.5, 0.35), "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Aço escuro": ("76808f", 0.5, 0.4), "Cabo": "a82c2c", "Laço": "efe6cf",
}
c = Chefe("johnny", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (40, 24, 14), 1.0)
cx(q, "Cinto", (0, 0, 105), (41.5, 25.5, 5), 0.5)
cx(q, "Ouro", (0, -13.2, 105), (7, 1.8, 5.6), 0.5)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", "Bota", "Sola", 20, 24)
    cx(p, "Bota", (s * 12.4, 0, 19), (20, 21.5, 14), 1.0)
    cx(p, "Cinto", (s * 12.4, 0, 21), (21, 22.5, 2.4), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 121), (37, 21, 30), 1.0)
cx(t, "Camisa", (0, 0, 143), (47, 23, 22), 1.4)
cx(t, "Pele", (0, 1, 159), (17, 16, 12), 1.0)
cx(t, "Pele", (0, -11.4, 151.6), (13, 2.4, 6), 0, topo=(1.4, 1))
cx(t, "Camisa sombra", (0, -12.0, 131), (1.4, 1, 40), 0)
for s in (-1, 1):                                                                  # jaqueta aberta, curta, com capuz caído
    cx(t, "Jaqueta", (s * 18, -10.8, 134), (15, 6, 46), 1.0, (0, s * 3, 0))
    cx(t, "Jaqueta luz", (s * 11.4, -14.0, 134), (2.4, 1.2, 45), 0, (0, s * 3, 0))
    cx(t, "Jaqueta", (s * 23, 0, 134), (6, 26, 46), 1.0)
    cx(t, "Jaqueta sombra", (s * 18.6, -14.0, 121), (9, 1.2, 1.6), 0)
    cx(t, "Jaqueta", (s * 17, 0, 156), (18, 25, 5), 1.0, (0, s * 14, 0))
    cx(t, "Jaqueta luz", (s * 13, 1, 160.6), (6, 22, 8), 1.0, (0, s * 20, 0))
    bastao(t, "Laço", (s * 8.6, -14.6, 154), (s * 9.6, -15.0, 140), 1.4, 0)
cx(t, "Jaqueta", (0, 11.4, 134), (48, 5, 46), 1.0)
cx(t, "Jaqueta sombra", (0, 0, 112), (51, 28, 3), 0)
cx(t, "Jaqueta luz", (0, 15.6, 153), (30, 9, 17), 2.0, topo=(1, 1.3))
cx(t, "Jaqueta sombra", (0, 14.6, 162), (21, 7, 2), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 32, 0, 149), t)
    cx(b, "Jaqueta", (s * 36, 0, 139), (17, 20, 30), 1.4, topo=(1.04, 1.04))
    cx(b, "Jaqueta", (s * 36.4, 0, 113), (15.5, 18, 24), 1.0)
    cx(b, "Jaqueta luz", (s * 36.4, 0, 102.6), (17, 19.5, 5), 0.6)
    cx(b, "Pele", (s * 36.4, 0, 97), (12, 14, 8), 0.6)
    if s > 0:
        cx(b, "Cinto", (36.4, 0, 97.4), (13.4, 15.4, 3), 0)
        cx(b, "Ouro", (43.4, 0, 97.4), (1.6, 5, 5), 0.3)
    c.mao(b, s, "Pele", (36.4, 94), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-14, sobe=1.2)
cabelo_curto(c, h, "Cabelo", "Cabelo luz", alto=3)
for s in (-1, 1):
    cx(h, "Lente", (s * 7.6, -16.6, 183), (13, 2.2, 7.4), 0.6, topo=(1.1, 1))
    cx(h, "Lente luz", (s * 7.6 - 2.6, -17.9, 184.6), (3.6, 0.6, 1.5), 0, (0, 20, 0))
    cx(h, "Lente", (s * 16.6, -6, 184.6), (1.4, 20, 2), 0)
cx(h, "Lente", (0, -16.8, 184.8), (4, 1.6, 1.8), 0)
c.desenho(h, "Tinta", UMI, (9.6, -14.9, 174.2), 0.88, 0.8, nas_costas=False)
cx(h, "Boca", (-2.6, -14.9, 169.6), (11, 1.2, 2.8), 0, (0, 5, 0))
cx(h, "Dente", (-2.6, -15.4, 170.0), (9.6, 0.8, 1.4), 0, (0, 5, 0))

nakiri(c, t)
c.gerar()
