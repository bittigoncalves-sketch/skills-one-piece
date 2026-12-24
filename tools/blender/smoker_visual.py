# -*- coding: utf-8 -*-
"""
SMOKER (Loguetown), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_smoker_ref.glb

    blender -b -P tools/blender/smoker_visual.py

Visual conferido em https://myanimelist.net/character/2753 (texto): jaqueta branca e azul aberta, pelo esverdeado na gola, nos punhos e na
barra, charutos presos nela, "justiça" nas costas, dois charutos na boca, jeans, cinto, luvas e botas marrons, jitte de ponta de kairōseki.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "e0a077", "Pele sombra": "bb7853", "Pele luz": "ecb28a", "Boca": "6b2f2c", "Olho": "fff9f0", "Íris": "5b3420", "Pupila": "1a1214",
    "Cabelo": "eef0ec", "Cabelo meio": "cfd6d3", "Cabelo sombra": "a9b4b3",
    "Jaqueta": "f6f3ea", "Jaqueta sombra": "d3d5d6", "Azul": "2f5aa8", "Marinho": "20386f",
    "Pelo": "7d9870", "Pelo claro": "a9bf95", "Pelo escuro": "587352",
    "Jeans": "34589b", "Jeans sombra": "27447c", "Costura": "6f8fc6",
    "Couro": "6f4125", "Couro claro": "93592f", "Couro escuro": "472717", "Sola": "261a16",
    "Charuto": "7a4526", "Anel": "d8a640", "Cinza": "b9b6b0", "Brasa": ("ff6a1f", 0.0, 0.6, 1.6),
    "Aço": ("aab2bf", 0.5, 0.35), "Aço escuro": ("5a606e", 0.5, 0.4), "Kairōseki": ("4f7f86", 0.35, 0.45), "Corda": "8b2f33",
}
PELOS = ["Pelo", "Pelo", "Pelo claro", "Pelo escuro", "Pelo escuro"]
SEI = [".#########.", ".....#.....", ".....#.....", "..#..#.....", "..#..#####.", "..#..#.....", "..#..#.....", "..#..#.....", "###########"]
GI = ["...#.....#...", "....#...#....", ".###########.", "......#......", "..#########..", "......#......", "#############", "...##.#..#...",
      ".##.#.#...#..", "#############", "....#.#..#...", "..###..##..#.", "....#..##..#.", "..##.##..##.."]

c = Chefe("smoker", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo


def charuto(g, a, b, aceso=False):
    """Charuto de `a` (boca/tira) até `b`, com o anel dourado; aceso ganha cinza e brasa."""
    a, b = [__import__("mathutils").Vector(v) for v in (a, b)]
    d = (b - a).normalized()
    bastao(g, "Charuto", a, b, 3.3, 0.5)
    bastao(g, "Anel", a + d * 3.4, a + d * 5.0, 3.7, 0)
    if aceso:
        bastao(g, "Brasa", b, b + d * 1.3, 3.4, 0)
        bastao(g, "Cinza", b + d * 1.3, b + d * 3.0, 3.0, 0.4)


# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 96))
cx(q, "Jeans", (0, 0, 97), (45, 26, 14))
cx(q, "Couro", (0, 0, 105.5), (47, 28, 6.5))
cx(q, "Aço", (0, -14.6, 105.5), (10, 1.8, 8), 0.5)
cx(q, "Couro escuro", (0, -15.4, 105.5), (5.5, 1, 4), 0)
for s in (-1, 1):
    cx(q, "Couro escuro", (s * 14, -14.2, 105.5), (3, 1.2, 8.5), 0)          # passadores do cinto
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 13, 0, 95), q)
    cx(p, "Jeans", (s * 13, 0, 72), (22, 23, 46), 0.9, topo=(1.06, 1.08))
    cx(p, "Jeans", (s * 13, 0, 47), (20.5, 21.5, 14))
    cx(p, "Jeans sombra", (s * 13, -11.4, 58), (15, 1.6, 12), 0.4)          # joelho gasto
    cx(p, "Costura", (s * 24.1, 0, 70), (0.8, 2, 40), 0)
    cx(p, "Jeans sombra", (s * 15.5, -11.9, 86), (11, 1.2, 1.6), 0, (0, s * 18, 0))      # boca do bolso
    cx(p, "Couro", (s * 13, 0.5, 22.5), (23, 24, 35), 0.9)                     # cano da bota
    cx(p, "Couro claro", (s * 13, 0.5, 40.5), (25.5, 26.5, 7), 0.9)
    cx(p, "Couro escuro", (s * 13, 0.5, 36.3), (24, 25, 1.6), 0)
    cx(p, "Couro", (s * 13, -5.5, 11), (23.5, 36, 14), 1.2, topo=(0.96, 0.9), desl=(0, 1.8))
    cx(p, "Couro claro", (s * 13, -18.6, 9.5), (24, 11, 11), 1.2, topo=(0.94, 0.8), desl=(0, 1.0))
    cx(p, "Couro escuro", (s * 13, 10.6, 10.5), (24, 6.4, 13), 0.6)          # reforço do calcanhar (o pé e o cano terminam no mesmo plano)
    cx(p, "Sola", (s * 13, -5.5, 2.25), (25, 38, 4.5), 0.6)
    for z in (18.5, 28.5):
        cx(p, "Couro escuro", (s * 13, 0.5, z), (24.2, 25.2, 3.2), 0)
        cx(p, "Aço", (s * 13, -12.6, z), (5.5, 1.4, 4.6), 0.3)
    for k in range(3):
        cx(p, "Couro escuro", (s * 13, -13.2 - k * 1.6, 14.8 - k * 0.7), (13 - k, 1.1, 1.3), 0)      # cadarço

# ------------------------------------------------------------------ tronco: peito nu e jaqueta aberta
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 119), (38, 21, 26))
cx(t, "Pele", (0, 0, 141), (50, 24, 24), 1.4)
cx(t, "Pele", (0, 1, 158), (18, 17, 12))
cx(t, "Pele sombra", (0, -11.4, 126), (30, 1.4, 34), 0)                      # sulcos entre os músculos
for s in (-1, 1):
    cx(t, "Pele luz", (s * 7.6, -12.6, 142), (14.6, 3.6, 13.5), 1.0)
    for z in (130.2, 121.6, 113.2):
        cx(t, "Pele", (s * 5.2, -11.9, z), (9.6, 3.0, 7.6), 0.7)
    cx(t, "Pele", (s * 7, -11, 152), (12, 2, 2.4), 0.4, (0, s * 8, 0))        # clavícula
cx(t, "Jaqueta", (0, 14.5, 117), (62, 6, 74), 1.0, topo=(0.98, 1))
cx(t, "Marinho", (0, 11, 117), (56, 1.4, 72), 0)                            # forro
cx(t, "Jaqueta sombra", (0, 17.7, 148.5), (54, 1, 1.2), 0)
for s in (-1, 1):
    cx(t, "Jaqueta", (s * 29.5, 0.5, 117), (6, 30, 74), 1.0)
    cx(t, "Marinho", (s * 26.2, 0.5, 117), (1.2, 26, 72), 0)
    cx(t, "Jaqueta", (s * 23.5, -14.5, 117), (16.5, 6, 74), 1.0)
    cx(t, "Azul", (s * 15.8, -14.8, 113), (2.6, 6.6, 66), 0.4)               # vista azul na borda da frente
    cx(t, "Jaqueta", (s * 20.5, 0.5, 153.5), (24, 34, 6), 1.0, (0, s * 7, 0))
    cx(t, "Azul", (s * 27, 0.5, 157), (11, 13, 2.2), 0.5, (0, s * 7, 0))      # dragona
    cx(t, "Anel", (s * 32, 0.5, 156.6), (2.2, 13.4, 2.8), 0.3, (0, s * 7, 0))
    cx(t, "Jaqueta sombra", (s * 24, -17.9, 98), (13, 1.2, 14), 0.4)         # bolso
    cx(t, "Azul", (s * 24, -18.4, 104.5), (14, 1.6, 4), 0.4)
    # charutos presos na jaqueta: duas tiras de couro com quatro charutos de cada lado
    for k in range(4):
        x = s * (18.6 + k * 3.9)
        charuto(t, (x, -19.0, 137.5), (x, -19.0, 121.5))
    for z in (134.6, 125.0):
        cx(t, "Couro", (s * 24.5, -20.4, z), (16.4, 1.4, 2.6), 0.3)
        cx(t, "Anel", (s * 32.0, -20.9, z), (1.8, 1.4, 2.8), 0)
c.desenho(t, "Azul", SEI, (0, 17.9, 134.0), 2.1)
c.desenho(t, "Azul", GI, (0, 17.9, 109.0), 1.8)
# pelo: barra (contorno aberto na frente) e gola alta que desce pelo peito
barra = [(-16, -16, 80.5), (-31, -16, 80.5), (-32, 0, 80.5), (-31, 16, 80.5), (31, 16, 80.5), (32, 0, 80.5), (31, -16, 80.5), (16, -16, 80.5)]
pelo(t, PELOS, barra, (6.0, 7.6, 8.6), 3.9, 0.24)
gola = [(-17, -18, 141), (-18.5, -16, 151), (-20, -6, 160), (-17, 8, 162.5), (0, 13.5, 163.5), (17, 8, 162.5), (20, -6, 160), (18.5, -16, 151), (17, -18, 141)]
pelo(t, PELOS, gola, (7.4, 7.6, 7.8), 3.3, 0.24)
pelo(t, PELOS, [(-22, 9, 156.5), (0, 16, 157), (22, 9, 156.5)], (7.4, 7.4, 7), 3.8, 0.24)

# ------------------------------------------------------------------ braços
for s in (-1, 1):
    b = c.grupo("Braço", (s * 38, 0.5, 149), t)
    cx(b, "Jaqueta", (s * 42.5, 0.5, 136), (20, 22, 34), 1.2, topo=(1.06, 1.06))
    cx(b, "Jaqueta", (s * 43, 0.5, 109), (18.5, 20, 24), 1.0)
    cx(b, "Jaqueta sombra", (s * 43, 0.5, 119.6), (19.4, 21, 1.6), 0)
    cx(b, "Azul", (s * 42.6, 0.5, 128), (21.4, 23.4, 4.2), 0.5)              # faixa azul da manga
    if s == 1:                                                              # charutos também na manga esquerda
        for k in range(3):
            charuto(b, (54.6, -4.6 + k * 4.6, 150), (54.6, -4.6 + k * 4.6, 135.5))
        cx(b, "Couro", (55.8, 0, 143.5), (1.4, 16, 3), 0.3)
    r = 10.4
    pelo(b, PELOS, [(s * 43 + r * x, 0.5 + r * y, 96) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))], (6.0, 6.0, 8.6), 3.9, 0.22)
    m = c.grupo("Mão", (s * 43, 0, 92), b)
    cx(m, "Couro escuro", (s * 43, 0, 90), (15.5, 17, 5), 0.6)
    cx(m, "Couro", (s * 43, -0.5, 82), (14, 17.5, 13), 1.1)
    for k in range(4):
        cx(m, "Couro", (s * 43, -7.0 + k * 4.4, 73.5), (12.5, 4.1, 9), 0.7)
        cx(m, "Couro claro", (s * 50.2, -7.0 + k * 4.4, 78.4), (1.4, 3.4, 3), 0.3)      # nós dos dedos
    cx(m, "Couro", (s * 35.4, -6.5, 80), (4.6, 5.4, 11), 0.8, (0, s * -10, 0))

# ------------------------------------------------------------------ cabeça
h = c.grupo("Cabeça", (0, 0, 160), t)
cx(h, "Pele", (0, 0, 181), (30, 29, 30), 1.4)
cx(h, "Pele", (0, -0.6, 168.5), (27, 28, 9), 1.4, topo=(1.08, 1.02))
cx(h, "Pele luz", (0, -16.2, 178.5), (5, 4.4, 8), 0.9, topo=(0.7, 0.6), desl=(0, 1.0))
for s in (-1, 1):
    cx(h, "Pele", (s * 16, 1.5, 180), (3.4, 6.5, 8.5), 0.8)
    cx(h, "Pele sombra", (s * 17.6, 1, 180), (0.8, 3, 4.5), 0)
    cx(h, "Olho", (s * 7.2, -14.7, 183), (8.4, 1.2, 4.6), 0)
    cx(h, "Íris", (s * 6.5, -15.2, 183), (4.0, 1.0, 4.6), 0)
    cx(h, "Pupila", (s * 6.4, -15.6, 183), (2.0, 0.8, 2.6), 0)
    cx(h, "Pele sombra", (s * 7.4, -15.3, 185.9), (9.6, 2.0, 1.8), 0, (0, s * -8, 0))      # pálpebra pesada
    cx(h, "Pele sombra", (s * 7.6, -14.8, 179.9), (7.0, 0.9, 1.1), 0)
    cx(h, "Cabelo", (s * 8.0, -16.0, 189.0), (11.6, 3.0, 3.6), 0.6, (0, s * -15, 0))
    cx(h, "Pele sombra", (s * 9.6, -14.7, 172.8), (1.1, 0.8, 6.5), 0, (0, s * -20, 0))     # vinco da bochecha
    charuto(h, (s * 3.6, -14.5, 170.2), (s * 9.4, -26.5, 176.0), True)
    cx(h, "Boca", (s * 6.9, -14.9, 169.0), (2.2, 1.0, 2.4), 0)
cx(h, "Boca", (0, -14.9, 170.2), (13.5, 1.0, 3.4), 0)
cx(h, "Olho", (0, -15.3, 170.4), (11, 0.8, 1.9), 0)                          # dentes cerrados
cx(h, "Pele sombra", (0, -14.7, 166.8), (7.5, 1.0, 1.1), 0)
# cabelo curto, penteado para trás em mechas
cx(h, "Cabelo sombra", (0, 13.6, 185), (31, 5, 24), 1.0)
cx(h, "Cabelo meio", (0, 1, 197), (31.5, 30, 6), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo meio", (s * 15.2, 5, 190), (3.2, 21, 12), 0.8)
    cx(h, "Cabelo sombra", (s * 15.1, -5.6, 188.5), (2.6, 4.2, 8), 0.6)      # costeleta
    for k in range(3):
        cx(h, "Cabelo", (s * 16.4, 0.5 + k * 6.4, 194.5 - k * 2.0), (3.0, 5.8, 9), 0.6, (-20, s * 8, 0))
for fila, (y, z, alto) in enumerate(((-12.5, 199.0, 8.6), (-5.5, 201.6, 9.0), (2.0, 202.0, 8.4), (9.0, 200.2, 8.0))):
    for i in range(5 if fila % 2 == 0 else 4):
        x = (i - (2 if fila % 2 == 0 else 1.5)) * 6.5
        cx(h, c.rng.choice(["Cabelo", "Cabelo", "Cabelo meio"]), (x, y, z - abs(x) * 0.14 + c.rng.uniform(-0.6, 0.9)), (6.3, 8.6, alto), 0.8,
           (c.rng.uniform(-34, -24), x * 0.9, c.rng.uniform(-5, 5)), topo=(0.72, 0.6))
for i in range(5):
    cx(h, c.rng.choice(["Cabelo", "Cabelo meio"]), ((i - 2) * 6.2, 16.2, 187 + c.rng.uniform(-1.5, 1.5)), (5.6, 3.4, 17), 0.7, (6, 0, 0))

# ------------------------------------------------------------------ jitte (empunhadura na origem, ponta para a frente = −Y)
j = c.guardada((-27, 23.5, 170), (90, -33, 0), 90)            # atravessada nas costas, cabo no ombro direito
bastao(j, "Corda", (0, 17, 0), (0, -17, 0), 4.6, 0.6)
for k in range(5):
    cx(j, "Couro escuro", (0, 13 - k * 6.5, 0), (5.1, 1.6, 5.1), 0)
cx(j, "Aço escuro", (0, 19.5, 0), (6.4, 5, 6.4), 0.9)
cx(j, "Aço escuro", (0, -19, 0), (7.4, 4.2, 7.4), 0.8)
bastao(j, "Aço", (0, -20, 0), (0, -92, 0), 4.0, 0.7)
bastao(j, "Kairōseki", (0, -92, 0), (0, -112, 0), 4.5, 0.8)
cx(j, "Aço escuro", (0, -92, 0), (5.4, 2.6, 5.4), 0.5)
bastao(j, "Aço", (0, -25, 1), (0, -25, 9.4), 3.0, 0.5)                       # o gancho do jitte
bastao(j, "Aço", (0, -23.6, 9.2), (0, -42, 9.2), 3.0, 0.5)

c.gerar()
