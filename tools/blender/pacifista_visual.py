# -*- coding: utf-8 -*-
"""
PACIFISTA, o clone de Bartholomew Kuma, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_pacifista_ref.glb (malha comum; o jogo a leva aos 6,9 m da ficha)

    blender -b -P tools/blender/pacifista_visual.py

Conferido em https://daddyjim.com/one-piece/character/Pacifista e /Bartholomew-Kuma (texto): cópia exata do Kuma (6,89 m), sem a Bíblia, com as mesmas luvas;
"PX-" e um número no lado direito do pescoço; cabelo comprido e cacheado com tufos redondos como orelhas de urso, lentes claras, mira desenhada no casaco,
patas na barra dele.
Interpretação nossa: gorro branco de pintas, casaco azul-escuro, calça clara de pintas, tronco enorme sobre pernas finas, boca e lentes que brilham (é de onde sai o
laser). O número escolhido foi PX-4.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import no_lado, perna, redondo  # noqa: E402

PALETA = {
    "Pele": "d9a27a", "Pele sombra": "a87350", "Pele luz": "e8b890", "Metal": ("9aa4b2", 0.6, 0.35), "Metal luz": ("d5dce6", 0.55, 0.25), "Metal escuro": ("525b68", 0.55, 0.45),
    "Lente": ("e9f4ff", 0.1, 0.2, 0.7), "Laser": ("ffe884", 0.0, 0.4, 1.6), "Preto": "17161d", "Cabelo": "231d1e", "Cabelo luz": "3f3535",
    "Gorro": "f2eee4", "Gorro sombra": "cbc4b4", "Pinta": "4b3a34", "Casaco": "2b3350", "Casaco luz": "42507a", "Casaco sombra": "1c2238", "Mira": "f2eee4", "Pata": "e9e4d6",
    "Calça": "d8d0bd", "Calça sombra": "aaa18b", "Mancha": "6d5a4a", "Luva": "f4f1ea", "Luva sombra": "cfc9bc", "Sapato": "2a2328", "Sola": "100d10",
}
PATA = [".##.##.", ".##.##.", "#.....#", "#.###.#", ".#####.", ".#####."]
PX4 = ["##..#.#.....#.#", "#.#.#.#.....#.#", "##...#..###.###", "#...#.#.......#", "#...#.#.......#"]
c = Chefe("pacifista", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 88))
cx(q, "Calça", (0, 0, 88), (42, 27, 16), 1.4)
cx(q, "Metal escuro", (0, 0, 96), (45, 30, 5), 0.7)
for s in (-1, 1):
    p = perna(c, q, s, "Calça", "Calça sombra", "Sapato", "Sola", 19.5, 14, 13)               # perna fina para o tamanho do tronco
    for x, z in ((-5, 84), (4, 74), (-3, 64), (5, 40), (-5, 30), (3, 22)):
        cx(p, "Mancha", (s * 13 + x, -12.0, z), (5, 1, 4.4), 0)
        cx(p, "Mancha", (s * 13 - x, 11.9, z), (5, 1, 4.4), 0)
        cx(p, "Mancha", (s * 23.4, x, z + 3), (1, 5, 4.4), 0)

t = c.grupo("Tronco", (0, 0, 96))
for z, alt, w, d in ((103, 14, 30, 21), (117, 14, 37, 25), (131, 14, 43, 29), (144, 12, 45, 30), (154, 8, 41, 26)):      # tronco em V, enorme
    redondo(c, t, "Casaco", z, alt, w, d)
for x in (-15, 0, 15):
    for lado in (-1, 1):
        c.desenho(t, "Pata", PATA, (x, lado * 21.4, 103), 1.3, 1.4, nas_costas=lado > 0)
for lado, y in ((-1, -29.6), (1, 29.6)):                                              # mira: anel e cruz
    r = 11.5
    for i in range(16):
        import math
        a = math.radians(i * 22.5)
        cx(t, "Mira", (math.cos(a) * r, y, 134 + math.sin(a) * r), (4.8, 1.6, 2.2), 0, (0, 90 - i * 22.5, 0))
    cx(t, "Mira", (0, y, 134), (33, 1.6, 2.2), 0)
    cx(t, "Mira", (0, y, 134), (2.2, 1.6, 33), 0)
cx(t, "Casaco sombra", (0, 0, 97), (57, 39, 3), 0.8)
cx(t, "Casaco luz", (0, 0, 158.6), (39, 32, 5), 1.4)
cx(t, "Pele", (0, 1, 160), (26, 24, 9), 1.4)
no_lado(c, t, "Preto", PX4, 13.4, 1, 161.6, 0.9, -1)                                       # PX-4 no pescoço
for s in (-1, 1):
    cx(t, "Casaco luz", (s * 26, 0, 157), (30, 42, 6), 1.8, (0, s * 14, 0))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 45, 0, 148), t)
    cx(b, "Casaco", (s * 52, 0, 141), (27, 32, 32), 3.4)
    cx(b, "Casaco", (s * 52.6, 0, 112), (23.6, 27, 28), 2.4)
    cx(b, "Casaco luz", (s * 52.6, 0, 97.6), (26, 29.6, 6), 1.2)
    c.desenho(b, "Pata", PATA, (s * 52.6, -14, 112), 1.5, 1.4, nas_costas=False)
    m = c.grupo("Mão", (s * 52.6, 0, 94), b)
    cx(m, "Luva", (s * 52.6, -0.5, 84), (23, 29, 19), 2.4)
    for k in range(4):
        cx(m, "Luva", (s * 52.6, -11.4 + k * 7.3, 69.6), (19, 6.8, 13), 1.4)
        cx(m, "Luva sombra", (s * 63.4, -11.4 + k * 7.3, 77), (1, 1.6, 8), 0)
    cx(m, "Luva", (s * 40, -10, 80), (7.4, 9, 17), 1.6, (0, s * -10, 0))

h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 179), (32, 30, 32), 2.0)
cx(h, "Pele", (0, -1, 166.6), (30, 29, 10), 2.0)
cx(h, "Pele sombra", (0, -15.6, 163.4), (1.4, 1, 5), 0)
cx(h, "Pele luz", (0, -17, 178.6), (7, 5.4, 9), 1.2, topo=(0.7, 0.7), desl=(0, 1))
cx(h, "Preto", (0, -15.4, 170.4), (17, 1.4, 4.4), 0)                                       # boca-canhão entreaberta
cx(h, "Laser", (0, -15.9, 170.4), (6.4, 1.2, 3), 0)
for s in (-1, 1):
    for k in range(2):
        cx(h, "Metal luz", (s * (5.4 + k * 2.4), -16.0, 170.4), (1.9, 0.9, 3.6), 0)
    for w, a in ((12.4, 6.4), (9, 9), (6, 10.8)):                                           # lentes redondas
        cx(h, "Metal escuro", (s * 7.8, -15.8, 184), (w, 2.4, a), 0.4)
    for w, a in ((9.4, 4.4), (6.4, 6.8), (3.6, 8.4)):
        cx(h, "Lente", (s * 7.8, -17.2, 184), (w, 0.9, a), 0)
    cx(h, "Metal escuro", (s * 16.4, -3, 184.6), (1.4, 24, 2), 0)
    cx(h, "Metal", (s * 15, -9, 170), (2.4, 12, 12), 0.6)                                     # placas à mostra na mandíbula
    cx(h, "Metal luz", (s * 16.4, -9, 173), (0.9, 2, 2), 0)
    cx(h, "Metal luz", (s * 16.4, -9, 167), (0.9, 2, 2), 0)
cx(h, "Metal escuro", (0, -16.4, 185), (4, 1.8, 1.6), 0)
u = c.rng.uniform
for i in range(7):                                                                   # cabelo cacheado em volta da nuca
    for j in range(5):
        a = math.radians(-18 + i * 36)
        cx(h, "Cabelo luz" if (i + j) % 3 == 0 else "Cabelo", (math.cos(a) * 17, math.sin(a) * 15 + 3, 190 - j * 6.8), (10, 10, 8.4), 1.6, (u(-10, 10), u(-10, 10), i * 36))
cx(h, "Gorro", (0, 0.6, 196), (37, 35, 9), 2.2)
cx(h, "Gorro sombra", (0, 0.6, 191.6), (38, 36, 2.6), 0.6)
cx(h, "Gorro", (0, 1, 204), (33, 31, 10), 3.0, topo=(0.86, 0.86))
for x, y, z in ((-9, -17.6, 197), (5, -17.6, 195.4), (13, -17.4, 198), (-6, 18.8, 197), (9, 18.8, 195.6)):
    cx(h, "Pinta", (x, y, z), (5.4, 1.2, 4), 0)
for s in (-1, 1):
    cx(h, "Pinta", (s * 18.8, -5, 196), (1.2, 5.4, 4), 0)
    cx(h, "Pinta", (s * 18.8, 8, 198), (1.2, 5.4, 4), 0)
    cx(h, "Cabelo", (s * 15.6, 2, 207), (12, 9, 12), 2.8, (0, s * 14, 0))                      # tufos: orelhas de urso
    cx(h, "Cabelo luz", (s * 15.6, -2.8, 207), (7, 1.4, 7), 0.6, (0, s * 14, 0))
c.gerar()
