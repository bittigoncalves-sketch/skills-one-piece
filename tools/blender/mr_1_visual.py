# -*- coding: utf-8 -*-
"""
MR. 1, Daz Bones (Alabasta), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_mr_1_ref.glb

    blender -b -P tools/blender/mr_1_visual.py

Conferido em https://daddyjim.com/one-piece/character/Daz-Bonez (texto): muito alto, cabeça raspada, pele queimada e musculosa, uma sobrancelha só, grossa,
olhos redondos, lábios largos, "壱" no peito, casaco escuro sem mangas debruado de ouro, calça clara larga com faixa, canelas enfaixadas.
LÂMINAS (fruta Supa Supa) nos antebraços, dedos e pés: os três golpes dele cortam com elas, então ficam sempre à vista.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "b4754a", "Pele sombra": "8a5433", "Pele luz": "c58658", "Lábio": "8f4a3c", "Boca": "4a2420", "Olho": "fff6e8", "Íris": "2a1d18", "Pupila": "0f0b0b",
    "Pelo": "1c181a", "Raspado": "6d4632", "Tatuagem": "1d1b24",
    "Casaco": "2b2838", "Casaco luz": "3f3b50", "Forro": "5a2036", "Ouro": ("e9a92e", 0.45, 0.35),
    "Calça": "e3d8bf", "Calça sombra": "c2b495", "Faixa": "8f2f3c", "Faixa luz": "b04552", "Bandagem": "f0ead9", "Bandagem sombra": "cbc1a6", "Sola": "3a2620",
    "Aço": ("b9c2cf", 0.55, 0.3), "Fio": ("e6ecf4", 0.5, 0.25), "Aço escuro": ("747c8b", 0.5, 0.4),
}
ICHI = [".....##.....", "############", ".....##.....", "..########..", "............", "############", "#..........#", "..########..",
        "..#......#..", "..########..", "...#....#...", "############"]
c = Chefe("mr_1", PALETA)
cx, bastao = c.caixa, c.bastao


def lamina(g, centro, comp, larg, fora):
    """Lâmina do antebraço: larga no cotovelo, em ponta para fora no punho; fio claro do lado `fora` (±1 em x)."""
    x, y, z = centro
    ponta = fora * larg * 0.62
    cx(g, "Aço escuro", (x - fora * larg * 0.42, y, z + comp * 0.12), (larg * 0.34, 3.6, comp * 0.7), 0.4)
    cx(g, "Aço", (x + ponta, y, z), (larg * 0.16, 2.2, comp), 0, topo=(6.4, 1), desl=(-ponta, 0))
    cx(g, "Fio", (x + ponta + fora * larg * 0.12, y, z), (larg * 0.16, 1.2, comp + 1), 0, topo=(1.6, 1), desl=(fora * larg * 0.44 - ponta, 0))


# ------------------------------------------------------------------ quadril e pernas
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 98), (44, 26, 14))
cx(q, "Faixa", (0, 0, 106), (45, 27, 9), 0.9)
cx(q, "Faixa luz", (0, -13.8, 107.6), (43, 1.2, 1.6), 0)
cx(q, "Faixa luz", (0, -13.8, 104), (43, 1.2, 1.2), 0)
cx(q, "Faixa", (9, -14.6, 105.5), (9, 4, 9), 0.9)
cx(q, "Faixa", (6.4, -14.8, 90), (7, 2.4, 25), 0.6, (0, 5, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (13, -14.4, 93), (6, 2.2, 19), 0.6, (0, -8, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12.5, 0, 96), q)
    cx(p, "Calça", (s * 13, 0, 73), (25, 25, 46), 1.4, topo=(0.9, 0.96))
    cx(p, "Calça", (s * 13, 0, 47), (26.5, 26.5, 14), 1.6, topo=(1, 1))        # bufante sobre a bandagem
    for k in (-1, 0, 1):
        cx(p, "Calça sombra", (s * 13 + k * 7, -13.1, 60), (1.5, 1.2, 32), 0)
    cx(p, "Calça sombra", (s * 13, 0, 40.4), (23, 23, 3), 0.5)
    cx(p, "Bandagem", (s * 13, 0, 24), (17, 18, 34), 0.8, topo=(1.1, 1.1))
    for k in range(5):
        cx(p, "Bandagem sombra", (s * 13, 0, 13 + k * 5.6), (18.6, 19.6, 1.4), 0, (0, s * (6 if k % 2 else -6), 0))
    cx(p, "Pele", (s * 13, -5, 7), (17.5, 30, 8), 1.1, topo=(0.94, 0.82), desl=(0, 2.4))
    for k in range(4):
        cx(p, "Pele luz", (s * 13 - 6.4 + k * 4.3, -20.6, 5.4), (3.8, 4.4, 4.6), 0.6)
    cx(p, "Bandagem", (s * 13, -4, 8.6), (18.6, 9, 7.2), 0.7)
    cx(p, "Sola", (s * 13, -5, 1.6), (18.5, 33, 3.2), 0.4)
    cx(p, "Aço", (s * 13, -4, 4.0), (2.4, 45, 5.6), 0.4, topo=(1, 0.8))           # Atomic Spurt: patim de lâmina sob o pé
    cx(p, "Fio", (s * 13, -4, 1.0), (1.2, 47, 1.8), 0)

# ------------------------------------------------------------------ tronco
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (39, 21, 26))
cx(t, "Pele", (0, 0, 143), (54, 25, 25), 1.5)
cx(t, "Pele", (0, 1, 159), (19, 18, 12), 1.0)
cx(t, "Pele sombra", (0, -11.2, 127), (30, 1.6, 34), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 8.4, -12.8, 144), (16.2, 3.6, 16), 1.2)
    for z in (131.4, 122.8, 114.4):
        cx(t, "Pele", (s * 5.3, -11.9, z), (9.8, 3.0, 7.6), 0.7)
    cx(t, "Pele", (s * 11.5, 1, 157), (13, 15, 6), 1.2, (0, s * 22, 0))         # trapézio
    # casaco sem mangas, aberto, debruado de ouro
    cx(t, "Casaco", (s * 25, -13.6, 112), (12.5, 5, 84), 0.9, topo=(1, 1), desl=(s * 0.6, 0))
    cx(t, "Ouro", (s * 18.2, -14.4, 112), (2.4, 5.4, 84), 0.4, desl=(s * 0.6, 0))
    cx(t, "Casaco", (s * 30, 0, 112), (4.6, 28, 84), 0.9)
    cx(t, "Casaco", (s * 22.5, 0, 156), (20, 31, 4.6), 0.9, (0, s * 9, 0))
    cx(t, "Ouro", (s * 32.2, 0, 154), (3.0, 31.6, 3.4), 0.5)                    # cava
    cx(t, "Ouro", (s * 25, -13.8, 71.5), (13.4, 5.8, 3.4), 0.4)
    cx(t, "Ouro", (s * 30.2, 0, 71.5), (5.4, 28.6, 3.4), 0.4)
    cx(t, "Casaco luz", (s * 26, -16.6, 96), (9.6, 1.2, 12), 0.4)
    cx(t, "Ouro", (s * 26, -17.0, 102), (10, 1.4, 2.0), 0)
    cx(t, "Casaco", (s * 13.6, 3.5, 161), (5, 20, 9), 0.9, (0, s * 12, 0))      # gola em pé
    cx(t, "Ouro", (s * 13.0, 3.5, 165.8), (5.4, 20.6, 1.8), 0.3, (0, s * 12, 0))
cx(t, "Casaco", (0, 14, 112), (60, 5, 84), 0.9)
cx(t, "Forro", (0, 11, 90), (55, 1.2, 38), 0)
cx(t, "Ouro", (0, 14.2, 71.5), (60.8, 5.8, 3.4), 0.4)
cx(t, "Casaco", (0, 13.4, 161), (29, 4.6, 9), 0.9)
cx(t, "Ouro", (0, 13.4, 165.8), (30, 5.2, 1.8), 0.3)
cx(t, "Casaco luz", (0, 16.8, 96), (1.8, 1.2, 46), 0)
for z in (126, 138):
    cx(t, "Ouro", (0, 16.8, z), (40 if z == 138 else 30, 1.2, 1.8), 0)
c.desenho(t, "Tatuagem", ICHI, (0, -14.9, 144.5), 1.45, 0.9, nas_costas=False)

# ------------------------------------------------------------------ braços: nus, com as lâminas saindo do antebraço e dos dedos
for s in (-1, 1):
    b = c.grupo("Braço", (s * 35, 0, 149), t)
    cx(b, "Pele", (s * 40, 0, 146), (18.5, 21, 16), 1.8)
    cx(b, "Pele", (s * 40, 0, 129), (15.5, 17.5, 24), 1.2)
    cx(b, "Pele luz", (s * 40.4, -8.2, 131), (11.5, 3.4, 13), 1.0)              # bíceps
    cx(b, "Pele", (s * 40.4, 0, 107), (15, 17, 26), 1.2, topo=(1.06, 1.06))
    cx(b, "Bandagem", (s * 40.4, 0, 97), (15.6, 17.6, 6), 0.6)
    cx(b, "Bandagem sombra", (s * 40.4, 0, 97), (16, 18, 1.2), 0, (0, s * 8, 0))
    for k, y in enumerate((-6, 0, 6)):                                         # três lâminas: a do meio é a maior
        lamina(b, (s * (51.4 + (1.6 if y == 0 else 0)), y, 105), 40 if y == 0 else 31, 13 if y == 0 else 10, s)
    m = c.mao(b, s, "Pele", (40.4, 94), "Pele luz")
    for k in range(4):                                                         # dedos viram lâminas
        cx(m, "Aço", (s * 40.4, -7.0 + k * 4.4, 66.5), (6.5, 1.8, 14), 0.3, topo=(1.7, 1.4))
        cx(m, "Fio", (s * 43.2, -7.0 + k * 4.4, 65.5), (1.6, 0.9, 11), 0, (0, s * 11, 0))

# ------------------------------------------------------------------ cabeça raspada
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=-5)
cx(h, "Raspado", (0, 1.6, 196.4), (28.4, 25, 3.4), 1.2, topo=(0.86, 0.86))
cx(h, "Raspado", (0, 14.2, 187), (28, 2.2, 18), 0.8)
for s in (-1, 1):
    cx(h, "Raspado", (s * 14.8, 4.5, 190.4), (1.8, 19, 12), 0.7)
    cx(h, "Pelo", (s * 7.2, -15.9, 188.4), (13, 2.8, 4.6), 0.6, (0, s * -11, 0))
    cx(h, "Pele sombra", (s * 10.4, -14.7, 171.5), (1.1, 0.8, 8), 0, (0, s * -16, 0))
    cx(h, "Pele luz", (s * 10.6, -14.2, 176.4), (6.5, 2, 3.0), 0.7)              # maçã do rosto
cx(h, "Pelo", (0, -16.0, 187.3), (5, 2.8, 4.2), 0.6)                            # a sobrancelha é uma só
cx(h, "Lábio", (0, -15.0, 171.2), (15, 2.4, 2.4), 0.5)
cx(h, "Boca", (0, -15.2, 169.4), (15.6, 1.4, 1.2), 0)
cx(h, "Lábio", (0, -15.0, 167.6), (13.4, 2.6, 2.6), 0.5)

c.gerar()
