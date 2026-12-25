# -*- coding: utf-8 -*-
"""
BENN BECKMAN, imediato do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_benn_beckman_ref.glb

    blender -b -P tools/blender/benn_beckman_visual.py

Conferido em https://daddyjim.com/one-piece/character/Benn_Beckman (texto): 2,06 m, alto e musculoso; na época da vila Foosha, cabelo comprido em rabo
de cavalo (preto no anime); cigarro na boca; blusa preta de gola em V e manga três-quartos; calça cargo larga e cheia de bolsos por dentro da bota de
fivela; faixa como a do bando; fuzil de pederneira. A roupa descrita é a atual: usá-la 12 anos antes, sem a cicatriz da têmpora e sem a capa, a cor da
faixa e levar o fuzil às costas são interpretação nossa. Nos clipes de arma o fuzil vai para a mão e serve de porrete.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "d79c6e", "Pele sombra": "a8704a", "Pele luz": "e8b285", "Olho": "fff9ec", "Íris": "3a4452", "Pupila": "121014", "Boca": "6a3a2c",
    "Cabelo": "23212a", "Cabelo luz": "43404f", "Cabelo sombra": "141218", "Fio": "9a3a34",
    "Blusa": "2f3040", "Blusa luz": "4a4c62", "Blusa sombra": "1e1f2b", "Faixa": "6b3f78", "Faixa luz": "8f5d9c",
    "Calça": "8c8f98", "Calça sombra": "666973", "Calça luz": "abaeb6", "Bota": "4a3022", "Bota luz": "6d4932", "Sola": "231712",
    "Couro": "6e4527", "Couro luz": "91602f", "Metal": ("a9b2c0", 0.6, 0.32), "Metal escuro": ("4b515e", 0.55, 0.4), "Ouro": ("dea33a", 0.5, 0.35),
    "Madeira": "7d4a28", "Madeira luz": "a0673a", "Cigarro": "f6f1e6", "Brasa": ("ff6a26", 0.0, 0.6, 2.0),
}
c = Chefe("benn_beckman", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça cargo por dentro da bota
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (43, 25, 14))
cx(q, "Faixa", (0, 0, 107), (44, 27, 9), 1.0)
for k in range(3):
    cx(q, "Faixa luz", (0, -13.7, 104.2 + k * 2.9), (42, 1.2, 0.9), 0, (0, (2, -3, 2)[k], 0))
cx(q, "Faixa luz", (15, -14.8, 106), (8, 4, 8.4), 0.9)
cx(q, "Faixa", (18, -14.4, 91), (8, 2.6, 26), 0.7, (0, -7, 0), topo=(0.7, 1))
cx(q, "Couro", (0, 0, 100.5), (45, 27.6, 3.4), 0.5)
cx(q, "Ouro", (0, -14.2, 100.5), (6.4, 1.6, 5), 0.4)
cx(q, "Couro luz", (-17, -14.6, 97.5), (9, 4, 9.5), 0.8)                         # cartucheira
cx(q, "Couro", (-17, -15.4, 100.6), (9.8, 4, 3.6), 0.5)
cx(q, "Ouro", (-17, -17.6, 99.4), (2, 0.9, 2), 0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.6, 0, 96), q)
    cx(p, "Calça", (s * 13, 0, 71), (22.5, 24.5, 49), 1.4, topo=(0.95, 0.98))
    cx(p, "Calça", (s * 13, 0, 44.5), (24, 26, 13), 1.8)                        # sobra de pano sobre a bota
    cx(p, "Calça sombra", (s * 13, 0, 37.8), (21.4, 23.4, 3), 0.5)
    cx(p, "Calça luz", (s * 25, 0, 67), (3.4, 15, 17), 0.8)                     # bolso da coxa
    cx(p, "Calça sombra", (s * 25.4, 0, 74), (3.8, 16, 4.6), 0.6)
    cx(p, "Ouro", (s * 27.4, 0, 72.8), (0.9, 2, 2), 0)
    cx(p, "Calça luz", (s * 14.5, -12.8, 56), (12, 2.4, 11.5), 0.7)              # bolso da frente
    cx(p, "Calça sombra", (s * 14.5, -13.2, 60.6), (12.8, 2.6, 3.4), 0.5)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 13 + k * 6.4, -12.6, 79), (1.3, 1.2, 15), 0, (0, k * 9, 0))
    cx(p, "Bota", (s * 13, 0.4, 24), (18.5, 20.5, 28), 1.1, topo=(1.1, 1.08))
    cx(p, "Bota luz", (s * 13, 0.4, 36.4), (21.4, 23.4, 4), 0.6)
    for z in (17.5, 27):
        cx(p, "Bota luz", (s * 13, 0.2, z), (20.8, 22.8, 3.2), 0.4)
        cx(p, "Ouro", (s * 15.6, -11.6, z), (5, 1.4, 4.6), 0.4)
        cx(p, "Bota", (s * 15.6, -12.2, z), (2.6, 0.8, 2.2), 0)
    cx(p, "Bota", (s * 13, -4.2, 7.8), (19.5, 31, 9.4), 1.2, topo=(0.93, 0.82), desl=(0, 2.4))
    cx(p, "Bota luz", (s * 13, -20.6, 6.4), (16, 8, 6.6), 1.0, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Sola", (s * 13, -5, 1.6), (20.5, 37, 3.2), 0.4)

# ------------------------------------------------------------------ tronco largo, blusa preta de gola em V
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Blusa", (0, 0, 121), (40, 23, 28))
cx(t, "Blusa", (0, 0, 143), (56, 27, 24), 1.6)
cx(t, "Pele", (0, 1, 159), (19, 18, 12), 1.0)
cx(t, "Pele", (0, -12.4, 150), (4, 4, 13), 0.8, topo=(5.4, 1))                    # decote em V
cx(t, "Pele sombra", (0, -14.6, 149.5), (1.2, 0.8, 8), 0)
for s in (-1, 1):
    cx(t, "Blusa luz", (s * 6.7, -14.6, 150), (2.2, 1.8, 15), 0.3, (0, s * 34, 0))
    cx(t, "Blusa", (s * 11, -13.4, 138.5), (19, 3, 12), 1.2)                    # peitoral sob o pano
    cx(t, "Blusa sombra", (s * 11, -13.6, 131.8), (17, 1.6, 1.5), 0, (0, s * -5, 0))
    cx(t, "Blusa sombra", (s * 9, -11.9, 119), (1.2, 1.0, 18), 0, (0, s * -5, 0))
    cx(t, "Blusa", (s * 13, 1, 157), (14, 17, 6), 1.2, (0, s * 20, 0))
    cx(t, "Blusa sombra", (s * 9, 13.7, 141), (14, 1.0, 1.3), 0, (0, s * 20, 0))
cx(t, "Blusa sombra", (0, 13.8, 131), (1.4, 1.0, 38), 0)
cx(t, "Blusa luz", (0, 0, 109.4), (41.4, 24.4, 2.6), 0.4)
# bandoleira do fuzil: do ombro esquerdo ao quadril direito, na frente e nas costas
for lado in (-1, 1):
    y = lado * 15.4
    bastao(t, "Couro", (23, y, 156), (-21, y * 0.88, 113), 4.4, 0.6)
bastao(t, "Couro", (23, -15.4, 156), (23, 15.4, 156), 4.4, 0.6)
bastao(t, "Couro", (-21, -13.5, 113), (-21, 13.5, 113), 4.4, 0.6)
cx(t, "Ouro", (8, -17.8, 141.3), (6, 1.6, 6), 0.4, (0, -45, 0))
for k in range(3):                                                             # cartuchos
    cx(t, "Ouro", (-3 - k * 4.4, -17.6, 130.8 - k * 4.3), (2.4, 1.8, 6.4), 0.3, (0, 45, 0))

# ------------------------------------------------------------------ braços: manga três-quartos
for s in (-1, 1):
    b = c.grupo("Braço", (s * 36, 0, 149), t)
    cx(b, "Blusa", (s * 41, 0, 143), (19, 22, 20), 1.8)
    cx(b, "Blusa", (s * 41, 0, 124), (17, 19.5, 24), 1.3)
    cx(b, "Blusa luz", (s * 41, 0, 112.4), (18.6, 21, 3.6), 0.6)
    for k in range(2):
        cx(b, "Blusa sombra", (s * 49.8, 0, 129 + k * 9), (1.0, 12, 1.2), 0, (14 - k * 28, 0, 0))
    cx(b, "Pele", (s * 41, 0, 103), (15, 17, 17), 1.1, topo=(1.06, 1.06))
    cx(b, "Pele luz", (s * 41, -8.5, 103.5), (7, 1.4, 12), 0.4)
    if s == 1:
        cx(b, "Couro", (41, 0, 97.6), (16.6, 18.6, 4), 0.5)
    c.mao(b, s, "Pele", (41, 93), "Pele luz")

# ------------------------------------------------------------------ cabeça: rosto sério, cigarro, cabelo puxado para trás e rabo de cavalo
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-7, sobe=-0.6)
cx(h, "Boca", (0, -14.9, 170.2), (11, 1.0, 1.3), 0, (0, 3, 0))
cx(h, "Pele sombra", (0, -15.0, 167.2), (6, 0.9, 1.1), 0)
cx(h, "Pele", (0, -14.6, 164.6), (13, 3, 4), 0.8)                                # queixo quadrado
for s in (-1, 1):
    cx(h, "Pele sombra", (s * 9.4, -14.7, 172.6), (1.1, 0.8, 7.5), 0, (0, s * -16, 0))
    cx(h, "Pele sombra", (s * 8.4, -14.8, 179.4), (6, 0.8, 1.0), 0, (0, s * 10, 0))
bastao(h, "Cigarro", (-4.2, -15, 170), (-7.6, -25, 168.4), 1.9, 0.2)
bastao(h, "Brasa", (-7.6, -25, 168.4), (-8.1, -26.6, 168.1), 2.0, 0)
cx(h, "Cabelo", (0, 2.0, 197.4), (31.5, 29, 6.4), 1.6, topo=(0.88, 0.9), desl=(0, 1))
cx(h, "Cabelo", (0, 14.6, 184), (31, 5, 27), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.6, 6, 188), (3.0, 19, 17), 0.9)
    cx(h, "Cabelo sombra", (s * 15.5, -5.4, 189.5), (2.6, 5.4, 12), 0.6)
    cx(h, "Cabelo", (s * 15.6, -6.4, 180), (2.2, 3.4, 9), 0.5)                    # costeleta
    bastao(h, "Cabelo", (s * 6.5, -14.4, 197.5), (s * 14.6, -16.6, 186.5), 3.4, 0.7)      # mecha solta na testa
    bastao(h, "Cabelo luz", (s * 14.6, -16.6, 186.5), (s * 16.4, -15.6, 178.5), 2.6, 0.6)
for i in range(6):                                                             # fios penteados para trás
    x = (i - 2.5) * 5
    bastao(h, "Cabelo luz" if i % 2 else "Cabelo", (x, -13.6, 196.2), (x * 0.86, 13.5, 200.6), 3.2, 0.6)
cx(h, "Cabelo sombra", (0, 17.6, 190), (12, 6, 11), 1.0)
cx(h, "Fio", (0, 21.4, 189.5), (8.6, 5, 7.6), 0.8)
c.curva(h, "Cabelo", [(0, 22, 189), (0, 27, 184), (0, 28.5, 172), (0, 27, 156), (0, 25, 140), (0, 23.5, 128)], [8, 10.5, 11, 10, 8, 4.5], 1.0)
for d, z in ((-1, 176), (1, 166), (-1, 154), (1, 144)):
    cx(h, "Cabelo luz", (d * 3.4, 32.4 - (176 - z) * 0.07, z), (2.4, 2.4, 13), 0.5, (3, d * 6, 0))

# ------------------------------------------------------------------ fuzil de pederneira às costas (empunhadura na origem, cano para a frente)
f = c.guardada((-20, 21, 118), (-90, 40, 0), 0)
bastao(f, "Madeira", (0, 4, 0), (0, -9, 0.6), 4.6, 0.8)
cx(f, "Madeira", (0, 17, -2.6), (5.2, 25, 9), 1.0, (-8, 0, 0), topo=(0.9, 0.96))    # coronha
cx(f, "Metal escuro", (0, 29.6, -4.4), (5.6, 2.4, 10.4), 0.5, (-8, 0, 0))
cx(f, "Madeira luz", (0, -34, 0.6), (4.8, 50, 5), 0.8)
bastao(f, "Metal", (0, -8, 3.6), (0, -80, 3.6), 3.0, 0.5)
cx(f, "Metal escuro", (0, -81, 3.6), (4.0, 3, 4.0), 0.5)
for y in (-24, -42, -57):
    cx(f, "Ouro", (0, y, 1.6), (5.6, 2.2, 8), 0.4)
cx(f, "Metal escuro", (2.6, -8, 4), (2.2, 10, 5), 0.5)                            # fecho
bastao(f, "Metal", (2.8, -4, 6), (2.8, -1.5, 11), 2.0, 0.3)
bastao(f, "Metal escuro", (0, -3, -3.4), (0, -11, -3.4), 1.4, 0)
bastao(f, "Metal escuro", (0, -7, -2), (0, -7, -5), 1.2, 0)

c.gerar()
