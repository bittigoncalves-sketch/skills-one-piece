# -*- coding: utf-8 -*-
"""
MACACO SAQUEADOR (Ilha dos Macacos, missão "Os saqueadores"), criação própria (23/12/2026). Três corpos do mesmo desenho:

    blender -b -P tools/blender/macaco_saqueador_visual.py        → mapas/modelos/pi_macaco_saqueador{,_b,_c}_ref.glb

Cores da ilha: vermelho do vigia, azul do pescador, verde do curandeiro; marfim e olho vermelho do totem guardião, amarelo e madeira do totem alegre.
1,5 m (a altura da ficha e da cápsula). Bando de 16: uma superfície por parte (multidao_voxel.py) e a cauda em duas partes, que balança.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from multidao_voxel import concluir, peca_da_cauda  # noqa: E402

COMUM = {"Rosto": "d9a878", "Rosto sombra": "a8744c", "Boca": "3a1512", "Dente": "fff6dc", "Olho": "ffd23c", "Pupila": "1a0d0a", "Marfim": "eee3c4", "Marfim sombra": "c4b48c",
         "Couro": "5a3a22", "Couro luz": "7d5532", "Palha": "d3ac58", "Palha sombra": "a47f38", "Banana": "f4cf3a", "Saco": "b59a6b", "Saco sombra": "8c744c", "Madeira": "8a5c34"}
CORPOS = {
    "macaco_saqueador": dict(COMUM, **{"Pelo": "74482a", "Pelo luz": "94633c", "Pelo sombra": "4e2e1a", "Pano": "b03426", "Pano sombra": "7c2219", "Pintura": "f3ead2"}),
    "macaco_saqueador_b": dict(COMUM, **{"Pelo": "8e5a30", "Pelo luz": "b27a46", "Pelo sombra": "633c1e", "Pano": "2f7f9e", "Pano sombra": "1f566d", "Pintura": "c8322a"}),
    "macaco_saqueador_c": dict(COMUM, **{"Pelo": "543626", "Pelo luz": "735040", "Pelo sombra": "382218", "Pano": "4f8a3c", "Pano sombra": "345f27", "Pintura": "f4cf3a"}),
}


def desenhar(ident, paleta):
    c = Chefe(ident, paleta)
    cx, bastao = c.caixa, c.bastao
    vermelho, azul, verde = ident.endswith("saqueador"), ident.endswith("_b"), ident.endswith("_c")

    # -------------------------------------------------------------- quadril e pernas curtas, joelhos para fora
    q = c.grupo("Quadril", (0, 0, 84))
    cx(q, "Pelo", (0, 0, 85), (38, 26, 14), 1.2)
    cx(q, "Couro", (0, 0, 91), (41, 29, 5), 0.6)
    cx(q, "Marfim", (0, -15, 91), (8, 3, 7), 0.6)                                     # fivela de osso
    for y in (-14.6, 14.6):
        cx(q, "Pano", (0, y, 76), (20, 2.4, 27), 0, topo=(1.25, 1))
        cx(q, "Pano sombra", (0, y, 65.5), (20.4, 2.8, 3.4), 0)
    for s in (-1, 1):                                                                 # saiote de palha dos lados
        for i in range(3):
            cx(q, "Palha" if i % 2 else "Palha sombra", (s * 20.5, -9 + i * 9, 80), (2.6, 7.6, 19 - i % 2 * 4), 0, (0, s * -9, 0))
        p = c.grupo("Coxa", (s * 12, 0, 83), q)
        cx(p, "Pelo", (s * 13, 0, 64), (18.5, 21, 36), 1.4, topo=(1.05, 1.08))
        cx(p, "Pelo luz", (s * 13, -10.4, 62), (11, 1.6, 20), 0)
        cx(p, "Pelo", (s * 13.4, 0.5, 29), (15.5, 17, 38), 1.2, topo=(1.1, 1.12))
        cx(p, "Couro luz", (s * 13.4, 0.5, 15), (18, 19.6, 4), 0)                     # tornozeleira
        cx(p, "Rosto", (s * 13.4, -6, 4.8), (17, 30, 9.6), 1.2, topo=(0.9, 0.8), desl=(0, 3))
        for i in range(3):
            cx(p, "Rosto sombra", (s * 13.4 + (i - 1) * 5.6, -21.5, 3.4), (4.6, 5, 6), 0)
        cx(p, "Rosto sombra", (s * 13.4 - s * 9.5, -5, 3.6), (5, 11, 6), 0, (0, 0, s * 18))   # polegar do pé

    # -------------------------------------------------------------- tronco: peito largo, barriga clara
    t = c.grupo("Tronco", (0, 0, 92))
    cx(t, "Pelo", (0, 0, 106), (39, 27, 28), 1.6, topo=(1.08, 1.0))
    cx(t, "Pelo", (0, 1, 131), (50, 30, 26), 2.0, topo=(0.9, 0.92))
    cx(t, "Pelo sombra", (0, 16, 126), (30, 3.4, 36), 0, topo=(0.8, 1))
    cx(t, "Rosto", (0, -14.2, 106), (25, 3.2, 24), 0.9)
    cx(t, "Rosto", (0, -15.2, 129), (31, 3.6, 17), 0.9, topo=(0.85, 0.9))
    cx(t, "Rosto sombra", (0, -16.4, 119.6), (24, 2, 1.8), 0)
    cx(t, "Rosto sombra", (0, -16.0, 104), (2.4, 0.8, 2.8), 0)
    bastao(t, "Couro", (-22, -17.2, 142), (21, -17.2, 99), 5, 0)                       # bandoleira
    bastao(t, "Couro", (-22, 17.6, 142), (21, 17.6, 99), 5, 0)
    cx(t, "Couro", (-22.5, 0, 143.6), (6, 34, 4), 0, (0, -18, 0))
    for i in range(6):                                                                # colar de dentes
        x = (i - 2.5) * 6.2
        cx(t, "Marfim", (x, -18.2, 138.5 - (6 - abs(x) * 0.45)), (3.4, 2.4, 7.5), 0, (180, 0, 0), topo=(0.35, 0.6))
    cx(t, "Couro luz", (0, -16.8, 141), (38, 2.4, 2.6), 0)
    # saque: saco de pano com bananas nas costas
    cx(t, "Saco", (3, 25, 121), (30, 17, 27), 2.2, topo=(0.8, 0.8))
    cx(t, "Saco sombra", (3, 25, 136), (15, 11, 4), 0)
    cx(t, "Saco", (3, 25, 140), (20, 14, 5), 0, topo=(1.2, 1.2))
    cx(t, "Pano sombra", (10, 34, 119), (10, 1.6, 10), 0, (0, 12, 0))                  # remendo
    for i in range(3):
        cx(t, "Banana", (-3 + i * 6, 25, 147), (4, 5, 13), 0, (-12, (i - 1) * 22, 0), topo=(0.6, 0.6), desl=(0, -2))
    # ombreira diferente em cada corpo
    if vermelho:
        cx(t, "Marfim", (28, 0, 148), (20, 24, 8), 1.0, (0, 14, 0))
        for y in (-7, 7):
            cx(t, "Marfim sombra", (32, y, 154), (5, 5, 11), 0, (0, 28, 0), topo=(0.2, 0.2))
    elif azul:
        for s in (-1, 1):
            cx(t, "Pano", (s * 20, 0, 145), (24, 33, 7), 0.9, (0, s * 13, 0))
        cx(t, "Pano sombra", (0, -17, 140), (9, 5, 8), 0.7)
        cx(t, "Pano", (3, -18, 131), (6, 2.6, 13), 0, (0, -9, 0))
    else:
        for i in range(4):
            cx(t, "Pano" if i % 2 else "Pano sombra", (24 + i * 2.6, -9 + i * 6, 147 - i * 0.6), (22, 7.4, 3), 0, (0, 22 + i * 4, 0), topo=(0.75, 0.6))

    # -------------------------------------------------------------- braços longos: a mão passa do joelho
    for s in (-1, 1):
        b = c.grupo("Braço", (s * 29, 0, 138), t)
        cx(b, "Pelo", (s * 33, 0, 134), (17, 20, 17), 1.6)
        cx(b, "Pelo", (s * 34, 0, 113), (13.5, 15.5, 30), 1.2)
        cx(b, "Pelo luz", (s * 40.6, 0, 122), (1.6, 11, 26), 0)
        cx(b, "Pelo", (s * 34.5, 0, 83), (16.5, 18.5, 32), 1.4, topo=(0.86, 0.86))
        cx(b, "Pano", (s * 34, 0, 119), (16, 18, 5.5), 0)                              # tira no braço
        for z in (75, 80.5):
            cx(b, "Couro luz" if z < 76 else "Couro", (s * 34.5, 0, z), (19, 21, 4), 0)
        m = c.grupo("Mão", (s * 34.5, 0, 68), b)
        cx(m, "Rosto", (s * 34.5, -0.5, 61), (13, 17, 14), 1.0)
        for i in range(4):
            cx(m, "Rosto sombra" if i % 2 else "Rosto", (s * 34.5, -7 + i * 4.4, 51.5), (11.5, 4.1, 9), 0)
        cx(m, "Rosto", (s * 27, -6.5, 58), (4.4, 5.2, 11), 0, (0, s * -10, 0))

    # -------------------------------------------------------------- cabeça: grande, focinho para a frente, orelhas de abano
    h = c.grupo("Cabeça", (0, -2, 145), t)
    cx(h, "Pelo", (0, 0, 168), (37, 32, 33), 2.2, topo=(0.92, 0.92))
    cx(h, "Pelo", (0, 1, 149.5), (27, 25, 9), 1.2)
    for s in (-1, 1):
        cx(h, "Rosto", (s * 7.6, -16.2, 172), (14.6, 3, 15), 0.9)                      # máscara clara em volta dos olhos
        cx(h, "Pelo", (s * 22.5, 2, 171), (10, 5.5, 17), 1.4)
        cx(h, "Rosto", (s * 22.8, -1.2, 171), (6.4, 1.8, 11.5), 0)
        cx(h, "Olho", (s * 7.6, -18.1, 172), (8.4, 1.2, 6), 0)
        cx(h, "Pupila", (s * 6.2, -18.9, 171.4), (3.4, 1, 4), 0)
        cx(h, "Pelo sombra", (s * 8, -19, 177.2), (13.5, 4, 4), 0, (0, s * -16, 0))     # sobrancelha brava
        for z in (161.5, 165.5):
            cx(h, "Pintura", (s * 14.6, -17.6, z), (7.5, 1.6, 2.2), 0, (0, s * 12, 0))  # pintura de guerra
        cx(h, "Pelo luz", (s * 17.6, -7, 159), (5, 14, 13), 0, (0, s * 8, 0))
        cx(h, "Dente", (s * 6, -28.6, 154.8), (2.8, 1.6, 5.4), 0, topo=(1, 1))
    cx(h, "Rosto", (0, -20, 160), (22, 15, 14), 1.8, topo=(0.8, 0.86), desl=(0, 1.2))
    cx(h, "Rosto", (0, -18.5, 150.8), (18, 13, 4.6), 0.9)
    cx(h, "Boca", (0, -20.6, 154.2), (18.6, 14.6, 3.6), 0)
    cx(h, "Dente", (0, -28.1, 155.4), (8, 1.2, 1.8), 0)
    for s in (-1, 1):
        cx(h, "Boca", (s * 3, -27, 163.8), (2.8, 1.6, 2.2), 0)
    # cabeça de cada um
    if vermelho:                                                                      # faixa com dois chifres de osso, como o totem guardião
        cx(h, "Pano", (0, 0, 182), (38.5, 33.5, 6), 0.7)
        cx(h, "Marfim", (0, -17.6, 182.4), (8, 2.6, 8), 0, (0, 45, 0))
        for s in (-1, 1):
            cx(h, "Marfim", (s * 20, -3, 187), (7, 7, 11), 0, (0, s * 35, 0), topo=(0.8, 0.8))
            cx(h, "Marfim sombra", (s * 23.6, -3, 194.4), (5.4, 5.4, 10), 0, (0, s * -4, 0), topo=(0.3, 0.3))
        for i in range(3):
            cx(h, "Pelo luz", ((i - 1) * 8, -2, 187.5), (7, 12, 8), 0, (0, (i - 1) * 16, 0), topo=(0.5, 0.6))
    elif azul:                                                                        # lenço de pirata roubado, com o nó atrás
        cx(h, "Pano", (0, 0, 184), (38.5, 33.5, 11), 1.2, topo=(0.84, 0.84))
        cx(h, "Pano sombra", (0, -0.2, 179.6), (39.4, 34.4, 3.6), 0)
        cx(h, "Pano", (0, 19, 180), (8, 6, 7), 0.7)
        for s in (-1, 1):
            cx(h, "Pano", (s * 5, 21.5, 171), (6, 2.4, 15), 0, (-12, s * 14, 0))
            cx(h, "Pintura", (s * 7, -17.6, 185), (4, 1.6, 4), 0, (0, 45, 0))
        cx(h, "Marfim", (24, -2, 163.6), (3, 3, 6), 0)                                 # brinco de osso
    else:                                                                             # cocar de folhas e penas
        cx(h, "Madeira", (0, 0, 181.6), (38.5, 33.5, 5), 0.6)
        for i in range(5):
            x = (i - 2) * 7.6
            cx(h, ("Pano", "Banana", "Pano sombra", "Banana", "Pano")[i], (x, -9, 191 - abs(i - 2) * 1.6), (6.6, 2.6, 17), 0, (6, x * 1.5, 0), topo=(0.45, 1))
        for i in range(3):
            cx(h, "Pelo luz", ((i - 1) * 9, 4, 186), (8, 14, 6), 0, topo=(0.6, 0.6))

    # -------------------------------------------------------------- cauda em duas partes, enrolada para cima
    base, ponta = peca_da_cauda((0, 13, 93)), peca_da_cauda((0, 41, 77))
    for g, cores, pts, gr in ((base, ("Pelo", "Pelo", "Pelo"), [(0, 11, 94), (0, 24, 83), (0, 33, 78), (0, 42, 77)], (9.5, 9, 8.4)),
                              (ponta, ("Pelo", "Pelo", "Pelo luz", "Pelo luz"), [(0, 40, 77), (0, 53, 81), (0, 60, 92), (0, 57, 104), (0, 49, 107)], (8, 7.6, 7.2, 7))):
        zero = {"bm": g["bm"], "mats": g["mats"], "pivo": g["pivo"]}
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            bastao(zero, cores[i], a, b, gr[i], 0)
            cx(zero, cores[i], b, (gr[i] * 0.94,) * 3, 0)
    concluir(c, c.gerar(), 1.5, (base, ponta), {"idle": 9, "walk": 16, "sprint": 22, "guard": 7})


for ident, paleta in CORPOS.items():
    desenhar(ident, paleta)
