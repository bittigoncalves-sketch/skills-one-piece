# -*- coding: utf-8 -*-
"""
CROCODILE (Alabasta), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_crocodile_ref.glb

    blender -b -P tools/blender/crocodile_visual.py

Conferido em https://daddyjim.com/one-piece/character/Crocodile (texto): gancho dourado na mão ESQUERDA, cicatriz costurada no nariz, cabelo preto
penteado para trás até a nuca, olhos laranja de pálpebra pesada, colete laranja de listras pretas sobre camisa pêssego, brinco na orelha direita,
anéis na mão direita menos no anelar. Casaco de pele nos ombros, lenço e charuto: interpretação nossa, sem fonte lida.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "ecd2ba", "Pele sombra": "bd967b", "Boca": "5a2a2a", "Olho": "fff6e8", "Íris": "e07a1c", "Pupila": "1a1214", "Cicatriz": "8c4a3c",
    "Cabelo": "1d1b22", "Cabelo luz": "34313d",
    "Casaco": "3f3b4a", "Casaco luz": "544f61", "Forro": "6e2233", "Pelo": "7d6650", "Pelo claro": "a48b6c", "Pelo escuro": "56432f",
    "Colete": "e58124", "Listra": "231d20", "Camisa": "f2a67c", "Camisa sombra": "cf7f5a", "Lenço": "2f7f79", "Lenço luz": "4aa79c",
    "Calça": "2c2a38", "Calça luz": "413e50", "Sapato": "191519", "Sola": "4a2f20",
    "Ouro": ("f2b02c", 0.45, 0.32), "Ouro escuro": ("b87a1b", 0.45, 0.4), "Rubi": "c2263a", "Esmeralda": "2a9d5c", "Safira": "2f62c4",
    "Charuto": "6d3d22", "Brasa": ("ff6a1f", 0.0, 0.6, 1.6), "Cinza": "b9b6b0",
}
PELOS = ["Pelo", "Pelo", "Pelo claro", "Pelo escuro"]
c = Chefe("crocodile", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo

# ------------------------------------------------------------------ quadril e pernas: calça social e sapato de bico
q = c.grupo("Quadril", (0, 0, 96))
cx(q, "Calça", (0, 0, 97), (43, 25, 14))
cx(q, "Listra", (0, 0, 105), (44.5, 26.5, 5))
cx(q, "Ouro", (0, -13.9, 105), (9, 1.8, 6.5), 0.5)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.5, 0, 95), q)
    cx(p, "Calça", (s * 12.5, 0, 72), (21, 22, 46), 0.9, topo=(1.06, 1.08))
    cx(p, "Calça", (s * 12.5, 0.4, 31), (20, 21, 40), 0.9, topo=(0.98, 0.98))
    cx(p, "Calça luz", (s * 12.5, -10.9, 52), (1.4, 1.6, 76), 0)               # vinco
    cx(p, "Calça luz", (s * 12.5, 0.4, 12.5), (21.4, 22.4, 4), 0.4)            # bainha
    cx(p, "Sapato", (s * 12.5, -4, 7.5), (19.5, 32, 9), 1.2, topo=(0.94, 0.86), desl=(0, 2))
    cx(p, "Sapato", (s * 12.5, -21.5, 6), (14.5, 9, 6), 1.0, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Ouro", (s * 12.5, -14.6, 11.4), (9, 2.4, 2.4), 0.4, (24, 0, 0))
    cx(p, "Sola", (s * 12.5, -5.5, 1.5), (20.5, 38, 3), 0.4, topo=(0.97, 0.97))

# ------------------------------------------------------------------ tronco: camisa, colete listrado, lenço
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 119), (40, 23, 28))
cx(t, "Camisa", (0, 0, 142), (54, 26, 24), 1.4)
cx(t, "Pele", (0, 1, 158), (17, 16, 12))
for s in (-1, 1):
    cx(t, "Colete", (s * 11.6, -12.7, 119), (18, 3.4, 27), 0.6, topo=(1.1, 1))
    cx(t, "Colete", (s * 13.4, -14.2, 141), (21, 3.4, 20), 0.6)
    cx(t, "Colete", (s * 6.5, -12.9, 104.5), (11, 3.2, 6), 0.5, (0, s * 14, 0))      # pontas do colete
    cx(t, "Colete", (s * 20.6, 0, 119), (2.4, 21, 27), 0.4)
    for k in range(3):                                                       # listras pretas
        cx(t, "Listra", (s * (5.4 + k * 6.6), -14.6, 119.5), (1.8, 1.2, 26), 0)
        cx(t, "Listra", (s * (6.4 + k * 6.6), -16.1, 141), (1.8, 1.2, 19.6), 0)
    cx(t, "Colete", (s * 6.4, -16.2, 147), (4.2, 1.8, 17), 0.4, (0, s * 26, 0))      # lapela
    cx(t, "Camisa sombra", (s * 7.6, -8.5, 156), (9, 13, 5), 0.7, (0, s * 22, 0))    # colarinho
for z in (112.5, 121, 129.5, 138):
    cx(t, "Ouro", (0, -15.0 if z < 132 else -16.4, z), (2.6, 1.6, 2.6), 0.3)
cx(t, "Lenço", (0, -11.6, 154.5), (15, 7, 7), 1.0)
cx(t, "Lenço luz", (0, -16.0, 151.5), (7.5, 4.4, 6.5), 1.0)
for s in (-1, 1):
    cx(t, "Lenço", (s * 3.6, -17.2, 143.6), (7, 2.4, 11), 0.6, (0, s * -10, 0), topo=(0.6, 1))
cx(t, "Lenço luz", (0, -18.2, 144.6), (4.6, 1.6, 9), 0.4, topo=(0.7, 1))

# ------------------------------------------------------------------ casaco de pele jogado nos ombros: mangas vazias, braços livres
cx(t, "Casaco", (0, 18.2, 101), (82, 6, 106), 1.2, topo=(0.86, 1), desl=(0, -5))
cx(t, "Forro", (0, 14.8, 100), (76, 1.2, 102), 0, topo=(0.86, 1), desl=(0, -5))
for s in (-1, 1):
    cx(t, "Casaco luz", (s * 13, 21.6, 98), (2, 1.2, 100), 0, topo=(1, 1), desl=(s * -2, -5))      # costuras das costas
    cx(t, "Casaco", (s * 41, 13.5, 101), (5, 14, 104), 1.0, desl=(s * -5, -3))
    cx(t, "Casaco", (s * 30.5, 3, 156.5), (28, 28, 6), 1.2, (0, s * 13, 0))
    cx(t, "Casaco", (s * 53, 14, 121), (11, 13, 62), 1.2, (0, s * -6, 0), topo=(1.15, 1.1), desl=(s * -4, 0))     # manga vazia
    cx(t, "Casaco luz", (s * 55.6, 14, 93), (12.6, 14.6, 5), 0.6, (0, s * -6, 0))
    for k in range(2):
        cx(t, "Ouro", (s * 60.8, 11 + k * 6, 100.5), (1.6, 2.6, 2.6), 0)
pelo(t, PELOS, [(-22, -14, 146), (-25, -11, 154), (-29, 0, 161), (-24, 13, 164), (0, 17.5, 165), (24, 13, 164), (29, 0, 161), (25, -11, 154), (22, -14, 146)], (7.8, 8, 8), 3.3, 0.26)
pelo(t, PELOS, [(-36, 4, 157.5), (-30, 15, 158), (0, 20.5, 158), (30, 15, 158), (36, 4, 157.5)], (8, 8, 8), 3.8, 0.26)

# ------------------------------------------------------------------ braços
for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 149), t)
    cx(b, "Camisa", (s * 38, 0, 136), (18.5, 20, 32), 1.2, topo=(1.06, 1.06))
    cx(b, "Camisa", (s * 38.4, 0, 108), (16.5, 18, 26), 1.0)
    cx(b, "Camisa sombra", (s * 38.4, 0, 120.4), (17.6, 19, 1.5), 0)
    cx(b, "Camisa sombra", (s * 38.4, 0, 97), (18.4, 20, 6.5), 0.7)
    if s == -1:                                                             # mão direita com os anéis (sem o anelar)
        m = c.mao(b, s, "Pele", (38.4, 94))
        for k, pedra in ((0, "Rubi"), (1, "Esmeralda"), (3, "Safira")):
            cx(m, "Ouro", (s * 38.4, -7.0 + k * 4.4, 77.4), (12.6, 4.7, 2.4), 0)
            cx(m, pedra, (s * 45.2, -7.0 + k * 4.4, 77.4), (1.8, 3.0, 3.0), 0.3)
    else:                                                                   # GANCHO: grosso, aberto para fora, lido de longe
        m = c.grupo("Mão", (38.4, 0, 94), b)
        cx(m, "Ouro escuro", (38.4, 0, 90.5), (17.5, 19, 7), 0.9)
        cx(m, "Ouro", (38.4, 0, 84.5), (14.5, 15.5, 7), 1.0)
        cx(m, "Ouro escuro", (38.4, 0, 80.4), (16, 17, 2.4), 0.5)
        perfil = ((0, 81), (0, 69), (3.5, 59), (12, 52), (23, 52), (31.5, 59), (34.5, 69), (33, 79))
        c.curva(m, "Ouro", [(38.4 + u * 0.92, -u * 0.38, z) for u, z in perfil], (11, 10.8, 10.6, 10.2, 9.4, 8, 5.8, 2.2), 0.8)

# ------------------------------------------------------------------ cabeça
h = c.grupo("Cabeça", (0, 0, 160), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-4)
for s in (-1, 1):
    cx(h, "Pele", (s * 7.3, -15.5, 185.0), (9.2, 1.6, 2.4), 0, (0, s * -4, 0))          # pálpebra pesada: olhar de desprezo
    cx(h, "Pele sombra", (s * 9.8, -14.7, 171.8), (1.1, 0.8, 6.5), 0, (0, s * -20, 0))
cx(h, "Cicatriz", (0, -15.2, 178.2), (30.6, 1.0, 1.5), 0)                      # de orelha a orelha, por cima do nariz
cx(h, "Cicatriz", (0, -17.9, 178.4), (5.2, 1.6, 1.5), 0)
for s in (-1, 1):
    cx(h, "Cicatriz", (s * 15.2, -8.5, 178.2), (0.9, 13, 1.5), 0)
    for k in range(4):
        cx(h, "Cicatriz", (s * (4.6 + k * 3.0), -15.3, 178.2), (0.9, 1.0, 4.4), 0)       # pontos
cx(h, "Boca", (0.5, -14.9, 169.6), (12.5, 1.0, 1.8), 0, (0, -5, 0))
cx(h, "Pele sombra", (0, -14.8, 166.6), (7, 1.0, 1.1), 0)
bastao(h, "Charuto", (-3.5, -14.5, 169.8), (-9.0, -29.0, 171.0), 4.0, 0.6)
bastao(h, "Ouro", (-4.8, -18.0, 170.1), (-5.4, -19.6, 170.2), 4.5, 0)
bastao(h, "Brasa", (-9.0, -29.0, 171.0), (-9.5, -30.3, 171.1), 4.0, 0)
bastao(h, "Cinza", (-9.5, -30.3, 171.1), (-10.2, -32.2, 171.3), 3.5, 0.4)
for a, z in (((-17.8, 1.5), 174.0), ((-17.8, 1.5), 169.4)):                    # argola na orelha direita
    cx(h, "Ouro", (a[0], a[1], z), (1.4, 5.0, 1.3), 0)
for y in (-0.6, 3.6):
    cx(h, "Ouro", (-17.8, y, 171.7), (1.4, 1.3, 4.6), 0)
# cabelo colado para trás, até a nuca
cx(h, "Cabelo", (0, 3, 197.5), (31.5, 27, 6), 1.2, topo=(0.94, 0.9), desl=(0, 0.6))
cx(h, "Cabelo", (0, 14.6, 180), (31, 6, 40), 1.2)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.4, 7.5, 189), (3.0, 17, 14), 0.8)
    cx(h, "Cabelo", (s * 15.2, -4.6, 191.5), (2.4, 8, 7), 0.6)
    cx(h, "Cabelo", (s * 13.4, 13.6, 163), (6, 6, 9), 0.8, (0, s * -10, 0))            # pontas na nuca
for i in range(7):
    x = (i - 3) * 4.3
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 1.5, 201.2 - abs(i - 3) * 0.5), (3.7, 30, 3.0), 0.6, (-3 - (i % 2) * 2, 0, 0))      # mechas do pente
    cx(h, "Cabelo luz" if i % 2 else "Cabelo", (x, 18.0, 183 - (i % 3)), (3.7, 2.4, 34), 0.5, (3, 0, 0))

c.gerar()
