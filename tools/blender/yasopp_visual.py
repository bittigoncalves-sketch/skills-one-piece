# -*- coding: utf-8 -*-
"""
YASOPP, atirador do bando do Ruivo e pai do Usopp, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_yasopp_ref.glb

    blender -b -P tools/blender/yasopp_visual.py

Conferido em https://daddyjim.com/one-piece/character/Yasopp (texto): 1,83 m, magro na época da vila Foosha; nariz comprido, menor que o do Usopp; faixa
na testa com o nome; camisa azul-escura; calça verde-escura até a canela; sapatos azuis de fivela; capa estampada de estrelas; fuzil às costas e, no
começo, pistola. O cabelo foi do preto crespo ao loiro, em ondas e depois em dreads, sem data na página: usar aqui o loiro em ondas, e as cores da capa,
das estrelas e da faixa, são interpretação nossa. Nos clipes de arma o fuzil vai para a mão.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "c98a5c", "Pele sombra": "9a6240", "Pele luz": "dda073", "Olho": "fff9ec", "Íris": "33241a", "Pupila": "110d0c", "Boca": "5a2420", "Dente": "fffbee",
    "Cabelo": "e2b548", "Cabelo luz": "f6d678", "Cabelo sombra": "b5862a", "Faixa": "f3eee0", "Faixa sombra": "cfc7b2", "Letra": "2b3f7d",
    "Camisa": "27386e", "Camisa luz": "3d549a", "Camisa sombra": "1a264d", "Capa": "ece0c2", "Capa sombra": "cbbb95", "Estrela": "27386e", "Forro": "8d3a34",
    "Cinto": "6b4226", "Ouro": ("e6ad38", 0.5, 0.35), "Calça": "3c5a3a", "Calça luz": "527650", "Calça sombra": "294028",
    "Sapato": "2f62a8", "Sapato luz": "4f86cf", "Sola": "1f1a1c", "Colar": "b8433a",
    "Madeira": "8a4a2a", "Madeira luz": "ad683a", "Metal": ("a9b2c0", 0.6, 0.32), "Metal escuro": ("4b515e", 0.55, 0.4),
}
NOME = ["#.#..#...##..##..##..##.", "#.#.#.#.#...#.#.#.#.#.#.", ".#..###..#..#.#.##..##..", ".#..#.#...#.#.#.#...#...", ".#..#.#.##..##..#...#..."]
ESTRELA = ["...#...", "...#...", "#######", ".#####.", "..###..", ".##.##.", ".#...#."]
c = Chefe("yasopp", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça até a canela, sapatos azuis de fivela
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (38, 23, 14))
cx(q, "Cinto", (0, 0, 106), (39.5, 24.5, 5.4), 0.6)
cx(q, "Ouro", (0, -12.8, 106), (8, 1.8, 7), 0.5)
cx(q, "Cinto", (0, -13.6, 106), (4.4, 0.9, 3.6), 0)
cx(q, "Cinto", (16, -13.6, 99), (10, 5, 11), 0.9)                               # bolsa de munição
cx(q, "Madeira luz", (16, -14.4, 102.6), (10.8, 5, 4), 0.6)
cx(q, "Ouro", (16, -17.2, 101), (2.2, 1, 2.2), 0)
bastao(q, "Madeira", (-14, -14.6, 111), (-17, -14.6, 104), 4.2, 0.7)               # pistola no cinto
bastao(q, "Madeira", (-17, -14.4, 105), (-11.5, -14, 93), 4.0, 0.5)
bastao(q, "Metal", (-12.8, -15, 97), (-9.5, -14.4, 88), 2.8, 0.4)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 11.4, 0, 96), q)
    cx(p, "Calça", (s * 11.6, 0, 71), (19, 21, 48), 1.2, topo=(1.02, 1.05))
    cx(p, "Calça", (s * 11.6, 0, 40), (20.5, 22.5, 18), 1.3)
    cx(p, "Calça luz", (s * 11.6, 0, 31.6), (21.6, 23.6, 4), 0.6)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 11.6 + k * 5, -11, 58), (1.3, 1.2, 24), 0, (0, k * 6, 0))
    cx(p, "Calça luz", (s * 21.4, 0, 60), (1.2, 2.4, 50), 0)                     # costura do lado
    cx(p, "Pele", (s * 11.6, 0.6, 21), (13, 14.5, 20), 1.0, topo=(1.1, 1.1))
    cx(p, "Sapato", (s * 11.6, 0.6, 11.6), (15.6, 18, 5), 0.8)
    cx(p, "Sapato", (s * 11.6, -4, 6.8), (17.5, 30, 7.6), 1.1, topo=(0.92, 0.82), desl=(0, 2))
    cx(p, "Sapato luz", (s * 11.6, -21, 5.8), (14.5, 9, 5.8), 1.1, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Sapato luz", (s * 11.6, -11.5, 11.6), (13, 3.4, 7), 0.7, (-12, 0, 0))     # lingueta
    cx(p, "Ouro", (s * 11.6, -13.4, 10.6), (8.4, 1.8, 5.4), 0.5, (-12, 0, 0))
    cx(p, "Sapato", (s * 11.6, -14.2, 10.6), (4.8, 1.0, 2.6), 0, (-12, 0, 0))
    cx(p, "Sola", (s * 11.6, -5, 1.6), (18.4, 35, 3.2), 0.4)

# ------------------------------------------------------------------ tronco magro: camisa azul com cordão no decote
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 121), (35, 20, 28))
cx(t, "Camisa", (0, 0, 143), (47, 23, 23), 1.4)
cx(t, "Camisa luz", (0, 0, 110), (36.2, 21.2, 3), 0.5)
cx(t, "Pele", (0, 1, 159), (16, 15, 12), 1.0)
cx(t, "Pele", (0, -10.7, 150.5), (3, 3, 11), 0.6, topo=(5, 1))
for s in (-1, 1):
    cx(t, "Camisa luz", (s * 5, -12.4, 150.5), (2, 1.6, 12.5), 0.3, (0, s * 28, 0))
    cx(t, "Camisa", (s * 12, 1, 156.6), (13, 16, 6), 1.0, (0, s * 18, 0))
    cx(t, "Camisa sombra", (s * 11, -10.6, 120), (1.3, 1.1, 20), 0, (0, s * 7, 0))
    cx(t, "Camisa sombra", (s * 14, -11.9, 137), (11, 1.0, 1.3), 0, (0, s * 14, 0))
for k in range(3):                                                             # cordão cruzado
    cx(t, "Faixa", (0, -12.4, 141 - k * 3.6), (6, 1.0, 1.1), 0, (0, 28 if k % 2 else -28, 0))
for k in range(5):
    cx(t, "Colar" if k % 2 else "Ouro", ((k - 2) * 3.4, -12.6, 152.6 + abs(k - 2) * 2.2), (2.6, 1.6, 2.6), 0.4)
# capa curta de estrelas, presa nos ombros
cx(t, "Capa", (0, 18.6, 112), (66, 4.4, 88), 1.0, topo=(0.82, 1), desl=(0, -6))
cx(t, "Forro", (0, 15.8, 111), (61, 1.2, 84), 0, topo=(0.82, 1), desl=(0, -6))
cx(t, "Capa sombra", (0, 21.8, 69.6), (67, 5, 3.4), 0.5)
for s in (-1, 1):
    cx(t, "Capa", (s * 24, 2, 157), (23, 26, 5.4), 1.2, (0, s * 13, 0))
    cx(t, "Capa sombra", (s * 24, -11.2, 156.6), (22, 2, 6.4), 0.5, (0, s * 13, 0))
    cx(t, "Ouro", (s * 15, -12.6, 157), (4.4, 2.2, 4.4), 0.6)
    cx(t, "Capa", (s * 13.5, 6, 162.5), (4.4, 18, 8), 0.9, (0, s * 14, 0))
cx(t, "Capa", (0, 13.6, 162.5), (29, 4.4, 8), 0.9)
bastao(t, "Capa sombra", (-14, -13, 156), (14, -13, 156), 1.8, 0.3)
for x, z, r in ((-18, 141, 1.9), (17, 146, 1.6), (0, 128, 2.2), (-21, 112, 1.7), (20, 116, 2.1), (-8, 95, 1.8), (13, 90, 1.6), (-22, 80, 2.0), (24, 79, 1.5), (2, 77, 1.5)):
    y = 20.8 - 6 * (z - 112) / 88                                              # a capa cai inclinada
    c.desenho(t, "Estrela", ESTRELA, (x, y, z), r, 1.6)

# ------------------------------------------------------------------ braços: manga curta, munhequeira de couro
for s in (-1, 1):
    b = c.grupo("Braço", (s * 31, 0, 149), t)
    cx(b, "Camisa", (s * 35.4, 0, 140), (16, 19, 25), 1.4, topo=(1.06, 1.06))
    cx(b, "Camisa luz", (s * 35.6, 0, 128.4), (17.4, 20.2, 3.4), 0.6)
    cx(b, "Pele", (s * 35.6, 0, 119), (13.4, 15.4, 17), 1.0)
    cx(b, "Pele", (s * 35.6, 0, 102), (12.4, 14.6, 20), 1.0, topo=(1.08, 1.08))
    cx(b, "Pele luz", (s * 35.6, -7.8, 117), (6.6, 1.4, 12), 0.4)
    cx(b, "Cinto", (s * 35.6, 0, 99), (14.6, 16.8, 9), 0.7)
    for z in (96.8, 101.2):
        cx(b, "Ouro", (s * 43.2, 0, z), (0.9, 4, 1.4), 0)
    c.mao(b, s, "Pele", (35.6, 93), "Pele luz")

# ------------------------------------------------------------------ cabeça: nariz comprido, sorriso de lado, faixa com o nome e cabelo loiro em ondas
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-6, sobe=-1.0)
cx(h, "Pele", (0, -20.5, 178.6), (5.4, 10, 5.4), 1.0, topo=(0.8, 0.9))
cx(h, "Pele luz", (0, -26, 178.3), (4.4, 3.4, 4.4), 0.8)
cx(h, "Boca", (1.4, -14.9, 170.2), (13.5, 1.2, 3.6), 0, (0, -5, 0))
cx(h, "Dente", (1.4, -15.4, 170.9), (12, 0.9, 1.9), 0, (0, -5, 0))
cx(h, "Boca", (8.8, -14.8, 172.2), (1.8, 1.2, 3), 0, (0, -24, 0))
cx(h, "Pele sombra", (11.2, -14.7, 172.4), (1.0, 0.8, 6), 0, (0, -14, 0))
cx(h, "Cabelo sombra", (0, -15.2, 165.6), (5.4, 1.8, 4.4), 0.4, topo=(1.3, 1))       # cavanhaque
cx(h, "Faixa", (0, 0, 193.4), (33.6, 32.4, 8.4), 0.9)
cx(h, "Faixa sombra", (0, 0, 189.6), (34, 32.8, 1.2), 0)
c.desenho(h, "Letra", NOME, (0.6, -16.6, 193.6), 1.24, 0.9, False)
cx(h, "Faixa", (0, 17.6, 192.6), (7, 4, 6.4), 0.9)
cx(h, "Faixa", (-5, 20.4, 183), (5.6, 2, 16), 0.5, (0, 14, 0), topo=(0.8, 1))
cx(h, "Faixa sombra", (4.6, 20.4, 184.6), (5.6, 2, 13), 0.5, (0, -16, 0), topo=(0.8, 1))
u = c.rng.uniform
CORES = ["Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra"]
cx(h, "Cabelo", (0, 1, 199.4), (30.5, 29, 5), 1.4)
cx(h, "Cabelo", (0, 14.8, 180), (30, 5, 26), 1.2)
for i in range(5):                                                             # topo em gomos arredondados
    for k in range(5):
        x, y = (i - 2) * 6.0, -11 + k * 6.0
        cx(h, CORES[(i * 2 + k) % 4], (x, y, 203 - (abs(i - 2) + abs(k - 2)) * 0.6 + u(-0.8, 0.8)), (6.8, 6.8, 6.4), 1.6, (-y * 1.2 + u(-10, 10), x * 1.4 + u(-10, 10), 0))
for s in (-1, 1):                                                              # mechas onduladas dos lados e da nuca
    for k, y in enumerate((-6.5, 0.0, 6.5, 13.0)):
        z0 = 189 - k * 1.0
        c.curva(h, CORES[k], [(s * 16.6, y, z0), (s * 19.0, y + 0.8, z0 - 6), (s * 16.8, y, z0 - 12), (s * (18.6 if k else 17.4), y + 0.6, z0 - (18 if k else 14))],
                [5.4, 5.6, 5.0, 3.0], 1.0)
for i in range(4):
    x = (i - 1.5) * 7.4
    c.curva(h, CORES[(i + 1) % 4], [(x, 17.4, 186), (x + 1.8, 20.0, 179), (x - 1.0, 18.4, 172), (x + 1.4, 20.2, 165)], [6, 6, 5.4, 3.4], 1.0)

# ------------------------------------------------------------------ fuzil comprido às costas, por cima da capa (empunhadura na origem)
f = c.guardada((-19, 27.5, 112), (-86, 34, 0), 0)
bastao(f, "Madeira", (0, 4, 0), (0, -9, 0.6), 4.2, 0.7)
cx(f, "Madeira", (0, 16, -2.4), (4.8, 23, 8.4), 1.0, (-8, 0, 0), topo=(0.9, 0.96))
cx(f, "Ouro", (0, 27.6, -4), (5.2, 2.2, 9.6), 0.5, (-8, 0, 0))
cx(f, "Madeira luz", (0, -36, 0.4), (4.2, 54, 4.6), 0.8)
bastao(f, "Metal", (0, -8, 3.4), (0, -92, 3.4), 2.6, 0.4)
cx(f, "Metal escuro", (0, -92.6, 3.4), (3.8, 3.4, 3.8), 0.5)
for y in (-22, -40, -60):
    cx(f, "Ouro", (0, y, 1.4), (5, 2, 7.4), 0.4)
cx(f, "Metal escuro", (2.4, -8, 3.8), (2, 9, 4.6), 0.5)
bastao(f, "Metal", (2.6, -4, 5.8), (2.6, -1.5, 10.4), 1.8, 0.3)
bastao(f, "Metal escuro", (0, -3, -3.2), (0, -11, -3.2), 1.3, 0)
cx(f, "Metal escuro", (0, -88, 5.4), (1.2, 2, 2.6), 0)                            # alça de mira
cx(f, "Metal escuro", (0, -16, 5.6), (3, 2, 2.4), 0)

c.gerar()
