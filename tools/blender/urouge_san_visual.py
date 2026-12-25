# -*- coding: utf-8 -*-
"""
UROUGE, o Monge Louco, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_urouge_san_ref.glb (malha comum; o jogo a leva aos 4 m da ficha)

    blender -b -P tools/blender/urouge_san_visual.py

Conferido em https://daddyjim.com/one-piece/character/Urouge (texto): enorme e largo, rosto de totem que sorri sempre, cicatriz costurada descendo até perto do olho
esquerdo, barba escura que sobe até as costeletas, cabelo curto de monge, tatuagens de chama a partir dos ombros; veste branca sem mangas sob o manto
cáqui, brincos de ouro, luvas pretas, colar grosso de contas vermelhas, par de asas nas costas; luta com um pilar de metal em forma de lápis.
Interpretação nossa: asas pequenas e fechadas (abertas entrariam no caminho dos braços), manto de um ombro só, sandálias. O pilar fica atravessado nas costas e
vai para a mão nos clipes de arma.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import pe_descalco, redondo  # noqa: E402

PALETA = {
    "Pele": "d69a68", "Pele sombra": "a56f44", "Pele luz": "e6b382", "Olho": "fffaf0", "Íris": "2a1c14", "Pupila": "0e0a08", "Boca": "571a1e", "Dente": "fffdf2", "Cicatriz": "8c4634",
    "Cabelo": "1f1b20", "Cabelo luz": "3a343c", "Tinta": "2a2430", "Branco": "f5f1e6", "Branco sombra": "d2cbba", "Cáqui": "b69a5e", "Cáqui luz": "cfb67c", "Cáqui sombra": "8c743f",
    "Conta": "c42c2c", "Conta luz": "ec5a4c", "Luva": "26242c", "Luva luz": "45414e", "Ouro": ("efb93a", 0.55, 0.3), "Pena": "fbfaf6", "Pena sombra": "d3d6de",
    "Faixa": "5b2f6e", "Metal": ("7d8795", 0.6, 0.36), "Metal luz": ("aeb8c6", 0.6, 0.28), "Metal escuro": ("4a525e", 0.55, 0.45), "Tira": "6a3b22", "Sola": "33200f",
}
c = Chefe("urouge_san", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

q = c.grupo("Quadril", (0, 0, 88))
redondo(c, q, "Cáqui", 89, 17, 33, 24)
redondo(c, q, "Faixa", 100, 7, 36, 27)
cx(q, "Ouro", (0, -28, 100), (11, 2.4, 8), 0.8)
cx(q, "Branco", (0, -26, 77), (20, 2.4, 36), 0.7)                                         # pano da frente, bordado
for z, w in ((63, 17), (67, 17), (74, 8)):
    cx(q, "Conta", (0, -27.4, z), (w, 1, 1.8), 0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 16, 0, 88), q)
    cx(p, "Cáqui", (s * 16.8, 0, 68), (33, 40, 40), 2.4, topo=(1.0, 1.08))
    cx(p, "Cáqui", (s * 16.8, 0, 37), (31, 37, 22), 1.8)
    cx(p, "Cáqui sombra", (s * 16.8, 0, 27), (32.4, 38.4, 4), 0.7)
    for k in (-1, 1):
        bastao(p, "Cáqui luz", (s * 16.8 + k * 8, -20.8, 84), (s * 16.8 + k * 9, -19.4, 50), 1.8, 0)
    cx(p, "Pele", (s * 16.8, 0.6, 19), (19, 21, 18), 1.2)
    pe_descalco(c, p, s, "Pele", "Pele luz", "Tira", "Sola", 16.8)

t = c.grupo("Tronco", (0, 0, 100))
for z, alt, w, d in ((110, 14, 37, 29), (123, 14, 39.5, 31), (136, 14, 41, 31), (147, 10, 39, 27), (154, 6, 32, 22)):
    redondo(c, t, "Branco", z, alt, w, d)
bastao(t, "Branco sombra", (-6, -31.8, 146), (8, -31.8, 106), 2, 0)
cx(t, "Pele", (0, 1, 158), (34, 28, 9), 1.8)
cx(t, "Pele", (0, -24, 152), (24, 8, 11), 1.6, topo=(1.3, 0.8))
for k in range(10):                                                                  # manto cáqui, do ombro esquerdo ao quadril direito
    a = k / 9
    x, z = 31 - a * 60, 156 - a * 50
    for lado in (-1, 1):
        cx(t, "Cáqui" if k % 2 else "Cáqui luz", (x, lado * 32, z), (12, 4, 19), 0.8, (0, -40 if lado else 0, 0))
cx(t, "Cáqui", (33, 0, 154), (18, 52, 9), 1.6, (0, 20, 0))
cx(t, "Cáqui sombra", (-37, 0, 106), (9, 48, 14), 1.4)
for k in range(11):                                                                  # contas vermelhas grossas
    a = (k - 5) / 5
    cx(t, "Conta" if k % 2 else "Conta luz", (a * 24, -34 + abs(a) ** 3 * 14, 134 + abs(a) ** 1.8 * 24), (8.4, 8.4, 8.4), 2.2)
for s in (-1, 1):                                                                    # asas fechadas
    cx(t, "Pena", (s * 15, 35, 154), (16, 8, 17), 1.8, (0, s * 26, 0))
    for k in range(5):
        cx(t, "Pena" if k % 2 == 0 else "Pena sombra", (s * (18 + k * 7.6), 37 + k * 0.6, 137 + k * 3.4), (9.4, 4.6, 40 - k * 3), 0.8, (180, s * (-6 - k * 9), 0), topo=(0.5, 0.7))
    cx(t, "Pena", (s * 31, 36, 162), (34, 7, 9), 1.6, (0, s * -18, 0))

CHAMA = ["..#..#...", ".##.##..#", ".#####.##", "#########", "#########"]
for s in (-1, 1):
    b = c.grupo("Braço", (s * 42, 0, 146), t)
    cx(b, "Pele", (s * 49, 0, 139), (25, 29, 29), 3.0)
    cx(b, "Pele", (s * 50, 0, 113), (21.5, 24.5, 26), 2.0)
    for dx, z, a, w in ((-7, 128, 24, 7), (0, 122, 32, 8), (7, 128, 24, 7)):                  # chamas que descem do ombro
        cx(b, "Tinta", (s * 49 + dx, -14.8, 151 - a / 2), (w, 1.2, a), 0, (180, dx * 0.7, 0), topo=(0.2, 1))
        cx(b, "Tinta", (s * 49 + dx, 14.8, 151 - a / 2), (w, 1.2, a), 0, (180, dx * 0.7, 0), topo=(0.2, 1))
        cx(b, "Tinta", (s * 61.8, dx * 1.2, 151 - a / 2), (1.2, w, a), 0, (180, 0, 0), topo=(1, 0.2))
    cx(b, "Luva", (s * 50, 0, 99), (23.5, 26.5, 7), 1.2)
    m = c.grupo("Mão", (s * 50, 0, 95), b)
    cx(m, "Luva", (s * 50, -0.5, 85), (20, 25, 18), 1.8)
    for k in range(4):
        cx(m, "Luva", (s * 50, -9.8 + k * 6.3, 71.6), (17, 5.8, 11), 1.0)
        cx(m, "Luva luz", (s * 59, -9.8 + k * 6.3, 77), (1.2, 4.2, 3.4), 0)
    cx(m, "Luva", (s * 39, -9, 81), (6.4, 8, 15), 1.1, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 180), (37, 33, 32), 2.6)
cx(h, "Pele", (0, -1.6, 167), (38, 33, 11), 2.4)
cx(h, "Pele luz", (0, -19, 180.4), (11, 7, 9), 1.8)
for s in (-1, 1):
    cx(h, "Pele", (s * 19.6, 2, 179), (4, 8, 12), 1.0)
    for z in (167, 172):
        cx(h, "Ouro", (s * 20.4, 1, z), (3.4, 5, 5), 1.0)
    cx(h, "Olho", (s * 8.8, -17, 185), (9.6, 1.4, 4.4), 0, (0, s * 6, 0))
    cx(h, "Íris", (s * 8, -17.8, 185), (3.2, 0.9, 3.6), 0)
    cx(h, "Pele sombra", (s * 9, -17.4, 188.2), (12, 2.6, 2.2), 0, (0, s * 10, 0))
    cx(h, "Cabelo", (s * 9, -17.6, 191.6), (12, 2.6, 3.4), 0.5, (0, s * 12, 0))
    cx(h, "Pele luz", (s * 13, -17, 178), (8, 3.4, 6), 1.2)                                # maçãs do rosto do sorriso
    cx(h, "Boca", (s * 5.6, -17.4, 171.4), (12.4, 1.6, 7), 0, (0, s * -13, 0))
    for k in range(3):
        cx(h, "Dente", (s * (2.2 + k * 3.9), -18.3, 173 + k * 0.9), (3.5, 0.9, 2.8), 0)
        cx(h, "Dente", (s * (2.0 + k * 3.6), -18.3, 169.4 + k * 0.9), (3.2, 0.9, 2.2), 0)
    cx(h, "Cabelo", (s * 19, -7, 176), (3.6, 12, 20), 0.8)
    pelo(h, ["Cabelo", "Cabelo luz", "Cabelo"], [(s * 19, -13, 176), (s * 16, -16, 165), (0, -17, 160.6)], (8, 7, 9), 6, 0.2)
    cx(h, "Cabelo", (s * 18, 6, 190), (4, 20, 13), 0.9)
bastao(h, "Cicatriz", (4, -17.4, 197), (9, -18.6, 189.4), 1.5, 0)                          # costurada, até logo acima do olho esquerdo
for k in range(3):
    bastao(h, "Cicatriz", (3 + k * 1.9, -18.4, 193 - k * 2.3), (7.6 + k * 1.9, -18.4, 195 - k * 2.3), 1.1, 0)
cx(h, "Cabelo", (0, 2, 197.6), (37, 32, 6), 1.8)
cx(h, "Cabelo", (0, 16, 182), (36, 5, 29), 1.2)
for i in range(6):
    for k in range(4):
        cx(h, "Cabelo luz" if (i + k) % 3 == 0 else "Cabelo", ((i - 2.5) * 6, -10 + k * 8, 201), (5.6, 6.6, 3.6), 0, topo=(0.6, 0.6))

# pilar em forma de lápis: corpo sextavado, ponta afiada, empunhadura perto do fim
g = c.guardada((-37, 47, 146), (90, -40, 0), 0)
for a in (0, 60, 120):
    cx(g, "Metal" if a else "Metal luz", (0, -34, 0), (9.2, 88, 15.6), 0.6, (0, a, 0))
for y in (-74, 6):
    for a in (0, 60, 120):
        cx(g, "Metal escuro", (0, y, 0), (10, 5, 17), 0, (0, a, 0))
for a in (0, 60, 120):
    cx(g, "Metal escuro", (0, 13, 0), (8.4, 9, 14), 0, (0, a, 0))
for y, r in ((-81, 13), (-87, 10), (-93, 7), (-98, 4)):
    bastao(g, "Metal luz" if r > 5 else "Metal escuro", (0, y + 3.2, 0), (0, y - 3.2, 0), r, 0.5)
c.gerar()
