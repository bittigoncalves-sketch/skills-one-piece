# -*- coding: utf-8 -*-
"""
MISS VALENTINE (Mikita), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_ms_valentine_ref.glb

    blender -b -P tools/blender/ms_valentine_visual.py

Conferido em https://daddyjim.com/one-piece/character/Mikita (texto): alta, loira de cabelo curto, olhos verdes (anime), chapéu amarelo e laranja, vestido amarelo
com limões, brincos de limão, sapato branco de salto; em Little Garden, casaco azul de listras brancas; sombrinha verde de listras azuis.
Interpretação nossa: vestido até a canela, tamanho do casaco e a sombrinha FECHADA presa às costas (vai para a mão nos clipes de arma; aberta, ela entraria
na altura do corpo e encolheria a personagem).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import miolo_da_saia, olhos_grandes, saia_na_perna  # noqa: E402

PALETA = {
    "Pele": "f9d2b0", "Pele sombra": "d8a27c", "Corado": "f4a48e", "Olho": "fffaf2", "Íris": "3fae4e", "Pupila": "14200f", "Boca": "c23b3f", "Dente": "fffdf6",
    "Cabelo": "f0c94e", "Cabelo luz": "ffe58a", "Cabelo sombra": "c89c2c", "Amarelo": "f8dc4a", "Amarelo luz": "fff09a", "Amarelo sombra": "d4b024", "Laranja": "f08c2c",
    "Limão": "fff27a", "Gomo": "f2b81f", "Folha": "4fa84c", "Casaco": "3a69b8", "Casaco sombra": "284c8c", "Branco": "f8f6f0", "Salto": "d8d4ca",
    "Verde": "3f9f5a", "Verde luz": "67c27c", "Azul": "3b62c4", "Madeira": "8a5630", "Ouro": ("e9b43a", 0.5, 0.33),
}
c = Chefe("ms_valentine", PALETA)
cx, bastao = c.caixa, c.bastao


def limao(g, x, y, z, r=9.0):
    """Rodela de limão: casca, miolo claro e gomos."""
    d = -1 if y < 0 else 1
    for w, a in ((r, r * 0.6), (r * 0.6, r)):
        cx(g, "Gomo", (x, y, z), (w, 1.4, a), 0)
        cx(g, "Limão", (x, y + d * 0.8, z), (w - 1.8, 0.8, a - 1.8), 0)
    for a in (0, 60, 120):
        cx(g, "Gomo", (x, y + d * 1.4, z), (r * 0.74, 0.5, 0.8), 0, (0, a, 0))


q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Amarelo", (0, 0, 98), (33, 22, 14), 1.4)
cx(q, "Laranja", (0, 0, 105.4), (30.6, 20.6, 4), 0.6)
miolo_da_saia(c, q, "Amarelo sombra", 95, 34, 20, 20)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 9, 0, 95), q)
    saia_na_perna(c, p, s, "Amarelo", "Laranja", 97, 30, 17.4, 23, 1.4)
    limao(p, s * 11.4, -15.4, 66, 11)
    limao(p, s * 12, -16.8, 42, 9)
    limao(p, s * 11.4, 15.2, 60, 11)
    cx(p, "Pele", (s * 10.4, 0, 21), (10, 11.6, 24), 0.8, topo=(1.12, 1.12))
    cx(p, "Branco", (s * 10.4, -6.4, 6.4), (12.6, 23, 7), 1.2, topo=(0.8, 0.66), desl=(0, 3))
    cx(p, "Branco", (s * 10.4, 4, 10), (11, 10, 7), 0.6)
    cx(p, "Salto", (s * 10.4, 5.6, 3.6), (5.4, 5, 7.2), 0)
    cx(p, "Salto", (s * 10.4, -9, 1.3), (12.8, 19, 2.6), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Amarelo", (0, 0, 116), (29, 19.5, 26), 1.4, topo=(1.14, 1.06))
cx(t, "Amarelo", (0, 0, 141), (38, 23, 27), 2.0, topo=(1.0, 0.9))
limao(t, 0, -12.4, 136, 11)
cx(t, "Pele", (0, 1, 160), (12.5, 12.5, 12), 0.9)
cx(t, "Laranja", (0, 1, 156), (16.4, 16.4, 3.4), 0.6)
for s in (-1, 1):                                                                  # casaco curto listrado
    cx(t, "Casaco", (s * 16.4, -9.8, 128), (9, 6.4, 54), 1.0)
    cx(t, "Casaco", (s * 20, 0.6, 128), (4.4, 25, 54), 1.0)
    cx(t, "Casaco", (s * 13.4, 0, 156), (15, 23.4, 4.6), 0.9, (0, s * 13, 0))
    cx(t, "Casaco sombra", (s * 11, -11.8, 151), (7, 4, 12), 0.7, (0, s * 24, 0))
    for x in (13.6, 18.2):
        cx(t, "Branco", (s * x, -13.3, 124), (1.7, 0.9, 45), 0)
    for y in (-5, 1, 7):
        cx(t, "Branco", (s * 22.5, y, 128), (0.9, 1.7, 53), 0)
cx(t, "Casaco", (0, 12, 128), (41, 4.4, 54), 1.0)
for x in range(-16, 17, 8):
    cx(t, "Branco", (x, 14.4, 128), (1.7, 0.9, 53), 0)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 23, 0, 149), t)
    cx(b, "Casaco", (s * 27, 0, 140), (13, 15.6, 26), 1.4, topo=(1.06, 1.06))
    cx(b, "Casaco", (s * 27.2, 0, 115), (12, 14, 24), 1.0)
    for k in (-1, 1):
        cx(b, "Branco", (s * 27.2 + k * 3.4, -7.6, 115), (1.6, 0.9, 23), 0)
        cx(b, "Branco", (s * 27 + k * 3.4, -8.2, 139), (1.6, 0.9, 23), 0)
        cx(b, "Branco", (s * 33.5, k * 3.4, 115), (0.9, 1.6, 23), 0)
        cx(b, "Branco", (s * 34, k * 3.4, 138), (0.9, 1.6, 22), 0)
    cx(b, "Branco", (s * 27.2, 0, 102.4), (13.6, 15.6, 4), 0.7)
    c.mao(b, s, "Pele", (27, 98))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=0)
olhos_grandes(c, h, "Íris")
for s in (-1, 1):
    cx(h, "Cabelo sombra", (s * 7.8, -15.4, 190.4), (8.6, 1.4, 1.5), 0, (0, s * -8, 0))
    cx(h, "Corado", (s * 11, -15.0, 175.4), (5, 0.9, 2.4), 0)
    cx(h, "Boca", (s * 3.4, -15.0, 170.8), (7.4, 1.1, 3), 0, (0, s * -14, 0))                 # riso largo (Kyahahaha)
    cx(h, "Dente", (s * 2.8, -15.6, 171.4), (5.4, 0.7, 1.4), 0, (0, s * -14, 0))
    limao(h, s * 18.8, -5, 172, 6.4)                                                   # brinco de limão
    cx(h, "Cabelo", (s * 16.8, 4, 182), (4.4, 22, 27), 1.2)
    cx(h, "Cabelo luz", (s * 17.0, -10.4, 181), (4, 7, 21), 0.8, (0, s * 6, 0), topo=(1, 1.3))
    cx(h, "Cabelo", (s * 18.6, 6, 167.4), (6, 17, 8), 1.2, (0, s * 30, 0))                  # pontas viradas para fora
    for k in range(3):
        cx(h, ("Cabelo luz", "Cabelo")[k % 2], (s * (2.8 + k * 5), -16.2, 192.4), (5.6, 3.4, 9 - k), 0.6, (180, s * (14 - k * 5), 0), topo=(0.5, 0.7))
cx(h, "Cabelo", (0, 1.4, 196), (33, 30, 5), 1.2)
cx(h, "Cabelo", (0, 14.6, 181), (32, 5.4, 32), 1.2)
cx(h, "Cabelo sombra", (0, 17.4, 166), (31, 5, 8), 1.0, (26, 0, 0))
# chapéu amarelo e laranja, como meia fruta
for tam in ((48, 30), (43, 40), (40, 43), (30, 48)):
    cx(h, "Laranja", (0, 0.6, 198.6), (tam[0], tam[1], 2.8), 0.6)
cx(h, "Amarelo", (0, 0.6, 204), (35, 33, 9), 2.0)
cx(h, "Amarelo luz", (0, 0.6, 210), (28, 26, 5), 1.6)
for x in (-12, -4, 4, 12):
    cx(h, "Laranja", (x, 0.6, 204.4), (2, 34.2, 7.6), 0)
cx(h, "Folha", (4, 0, 214.4), (9, 5, 2), 0.4, (0, -18, 0))
cx(h, "Madeira", (0, 0, 214.4), (2.4, 2.4, 4), 0)

# sombrinha fechada, atravessada nas costas
g = c.guardada((-24, 20, 152), (90, -34, 0), 90)
bastao(g, "Madeira", (0, 15, 0), (0, -84, 0), 2.6, 0.3)
bastao(g, "Madeira", (0, 14, 0), (0, 17, -7), 2.8, 0.3)                                  # cabo curvo
bastao(g, "Madeira", (0, 17, -6), (0, 11, -9), 2.8, 0.3)
for k, (y, r) in enumerate(((-18, 10), (-29, 9), (-40, 8), (-51, 7), (-62, 6), (-72, 4.6))):
    bastao(g, "Verde" if k % 2 == 0 else "Azul", (0, y + 5.6, 0), (0, y - 5.6, 0), r, 0.7)
cx(g, "Verde luz", (0, -13, 0), (12, 2.6, 12), 0.6)
bastao(g, "Ouro", (0, -82, 0), (0, -89, 0), 1.8, 0)
c.gerar("f")
