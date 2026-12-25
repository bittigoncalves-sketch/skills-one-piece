# -*- coding: utf-8 -*-
"""
COBY, capitão e herói da Marinha, dois anos depois, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_coby_2_ref.glb

    blender -b -P tools/blender/coby_2_visual.py

Conferido em https://daddyjim.com/one-piece/character/Koby (texto): cabelo rosa mais comprido e revolto, bandana estampada na testa com os óculos empurrados para cima,
cicatriz em cruz na testa, sobre o olho direito, lenço no pescoço, casaco de oficial com "justiça", condecoração na roupa; mais alto que antes.
Interpretação nossa: cores da bandana e do lenço, uniforme azul e branco por baixo, casaco só nos ombros até o meio da coxa. Luta com os punhos. O Koby
menino é outro corpo (pi_koby_ref) e não mudou.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import casaco_nos_ombros, perna  # noqa: E402

PALETA = {
    "Pele": "f0bd94", "Pele sombra": "c08a64", "Pele luz": "fad2b0", "Olho": "fffaf2", "Íris": "3a2a3a", "Pupila": "140e14", "Boca": "8a4038", "Cicatriz": "b0563f",
    "Cabelo": "ee7fa8", "Cabelo luz": "ffaac8", "Cabelo sombra": "c65a84", "Bandana": "3f7fc4", "Bandana luz": "f4e27a", "Bandana sombra": "2b5c94",
    "Aro": "2c2c36", "Lente": ("bfe3f2", 0.1, 0.2), "Casaco": "f7f5f0", "Casaco sombra": "cbc7be", "Letra": "24304e", "Ouro": ("efb93a", 0.55, 0.3), "Azul": "2f58a8",
    "Camisa": "f3f1ea", "Camisa sombra": "c6c2b8", "Colete": "2f4f94", "Colete luz": "4a70bc", "Colete sombra": "203a70", "Lenço": "e8b53a", "Lenço luz": "f8d472", "Fita": "c9333a",
    "Calça": "2c3f74", "Calça sombra": "1e2c54", "Bota": "26242c", "Bota luz": "45414e", "Sola": "100e12", "Couro": "5a3822",
}
c = Chefe("coby_2", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (37, 23, 14), 1.0)
cx(q, "Couro", (0, 0, 105), (38.6, 24.6, 5.4), 0.6)
cx(q, "Ouro", (0, -13, 105), (8, 1.6, 6), 0.6)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", None, None, 18.5, 38, 11.4)
    cx(p, "Bota", (s * 11.4, 0, 25), (18.5, 21, 30), 1.1, topo=(1.1, 1.08))
    cx(p, "Bota luz", (s * 11.4, 0, 39), (21.6, 24, 4.6), 0.8)
    cx(p, "Bota", (s * 11.4, -8, 6.4), (17.4, 28, 9), 1.4, topo=(0.86, 0.72), desl=(0, 3))
    cx(p, "Bota luz", (s * 11.4, -11.0, 24), (12, 1.2, 2), 0)
    cx(p, "Sola", (s * 11.4, -5, 1.4), (18.4, 35, 2.8), 0)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Colete", (0, 0, 121), (36, 22, 32), 1.4)
cx(t, "Colete", (0, 0, 143), (46, 25, 24), 1.8)
cx(t, "Pele", (0, 1, 160), (15.5, 15, 12), 1.0)
cx(t, "Camisa", (0, -11.4, 149), (12, 4, 16), 0.7, topo=(1.8, 1))
cx(t, "Colete sombra", (0, -12.4, 126), (1.4, 1.4, 40), 0)
for s in (-1, 1):
    for z in (113, 122, 131):
        cx(t, "Ouro", (s * 6, -12.2, z), (2.6, 1.4, 2.6), 0.4)
    cx(t, "Colete luz", (s * 10.6, -13, 148), (4.4, 1.8, 20), 0.4, (0, s * 20, 0))
cx(t, "Lenço", (0, -7.6, 157.6), (22, 14, 7), 1.6)                                           # lenço no pescoço
cx(t, "Lenço luz", (0, -14.4, 155), (8, 4, 7), 1.0)
cx(t, "Lenço", (-4, -14.6, 146.6), (7, 2.6, 13), 0.6, (0, 12, 0), topo=(0.8, 1))
cx(t, "Lenço luz", (4, -14.4, 147.6), (6.4, 2.4, 11), 0.6, (0, -14, 0), topo=(0.8, 1))
cx(t, "Fita", (15, -13.6, 143), (5, 1.2, 6), 0)                                              # condecoração
cx(t, "Ouro", (15, -14, 138), (5, 1.6, 5), 0.7, (0, 45, 0))
casaco_nos_ombros(c, t, "Casaco", "Casaco sombra", "Ouro", "Azul", w=58, ombro=27, y=14)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 30, 0, 149), t)
    cx(b, "Camisa", (s * 34, 0, 139), (15.5, 18, 27), 1.4, topo=(1.05, 1.05))
    cx(b, "Camisa sombra", (s * 34.2, 0, 125), (17, 19.6, 4.4), 0.7)
    cx(b, "Pele", (s * 34.2, 0, 109), (12.6, 14.6, 28), 1.0, topo=(1.1, 1.1))
    cx(b, "Bota", (s * 34.2, 0, 98.6), (14.6, 16.6, 6), 0.7)
    m = c.mao(b, s, "Pele", (34.2, 95), "Pele luz")
    cx(m, "Bota", (s * 34.2, -0.5, 87), (14, 18, 8), 0.6)                                      # luva sem dedos

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-6)
cx(h, "Boca", (0, -14.9, 170.4), (8, 1.1, 1.5), 0)
for a in (45, -45):
    cx(h, "Cicatriz", (-7.6, -16.4, 189.6), (9, 1, 1.5), 0, (0, a, 0))                          # cruz sobre o olho direito
cx(h, "Bandana", (0, 0.2, 193.4), (33, 31.6, 6), 0.9)
for i in range(-2, 3):
    cx(h, "Bandana luz", (i * 6.4, -16.2, 193.4 + (i % 2) * 1.2), (2.6, 0.8, 2.6), 0, (0, 45, 0))
    cx(h, "Bandana sombra", (i * 6.4 + 3.2, -16.1, 192.2 + (i % 2)), (1.6, 0.8, 1.6), 0)
cx(h, "Bandana", (0, 17.6, 192), (8, 4, 6), 0.8)
for s in (-1, 1):
    cx(h, "Bandana sombra" if s > 0 else "Bandana", (s * 4.4, 19.4, 182), (5.4, 2.2, 16), 0.5, (0, s * -14, 0), topo=(0.8, 1))
    for w, a in ((11.6, 6.4), (9, 9)):                                                       # óculos na testa, sobre a bandana
        cx(h, "Aro", (s * 7.4, -17.4, 197), (w, 2, a), 0.4)
    cx(h, "Lente", (s * 7.4, -18.6, 197), (8, 0.8, 5.6), 0)
    cx(h, "Aro", (s * 16.6, -6, 196), (1.4, 20, 1.6), 0)
    cx(h, "Cabelo", (s * 16, 6, 182), (4, 17, 22), 0.9)
    cx(h, "Cabelo luz", (s * 16.6, -4.6, 179), (3, 5.4, 17), 0.5, (0, s * 4, 0), topo=(1, 1.4))
cx(h, "Aro", (0, -17.4, 197.6), (4, 1.6, 1.4), 0)
cx(h, "Cabelo", (0, 14.6, 179), (32, 5, 28), 1.0)
cx(h, "Cabelo", (0, 1.4, 199), (32, 29, 6), 1.6)
u = c.rng.uniform
for i in range(5):                                                                    # revolto, para cima e para os lados
    for k in range(4):
        x, y = (i - 2) * 7, -11 + k * 8
        cx(h, ("Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra")[(i + k * 2) % 4], (x, y, 204.4 - abs(i - 2)), (8.4, 9, 11), 0.8, (-y * 1.8 - 10 + u(-8, 8), x * 2.2 + u(-8, 8), 0), topo=(0.3, 0.4))
for i in range(5):
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], ((i - 2) * 6.6, 18.4, 167.6), (7, 5, 14), 0.7, (170, (i - 2) * 5, 0), topo=(0.4, 0.6))
c.gerar()
