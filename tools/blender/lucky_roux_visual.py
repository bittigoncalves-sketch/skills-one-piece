# -*- coding: utf-8 -*-
"""
LUCKY ROUX, do bando do Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_lucky_roux_ref.glb

    blender -b -P tools/blender/lucky_roux_visual.py

Conferido em https://daddyjim.com/one-piece/character/Lucky_Roux (texto): 2,41 m, redondo, quase não mudou com os anos; óculos sempre nos olhos; camiseta
verde de listras brancas verticais, faixa verde na testa, calça clara e curta, faixa verde-escura na cintura, sapatos verdes com pelo; pedaço de carne sempre
na mão; pistola de pederneira. Sem o casaco amarelo (tratado como peça atual), cor do cabelo, sorriso e pistola na cintura: interpretação nossa.
A ficha pede 2,4 m, fora da faixa que o jogo escala: o arquivo já sai nessa altura (como o Crocodile).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402

PALETA = {
    "Pele": "e6ac7e", "Pele sombra": "ba7f57", "Pele luz": "f3c197", "Bochecha": "e08a6c", "Olho": "fff9ec", "Íris": "4a2f1f", "Pupila": "15110f",
    "Boca": "5a1c20", "Dente": "fffbee", "Cabelo": "6b3b22", "Cabelo luz": "8d5230", "Armação": "2a2a33", "Lente": ("3b3f55", 0.3, 0.2),
    "Reflexo": ("a9b8e8", 0.2, 0.25), "Verde": "3f9a4a", "Verde luz": "63bd64", "Verde sombra": "2b7038", "Listra": "f4f3e6", "Faixa": "1f5230", "Faixa luz": "327246",
    "Calça": "e9dfc4", "Calça sombra": "c4b893", "Pelo": "f3ead6", "Pelo sombra": "d3c6a8", "Sola": "2c2018", "Ouro": ("e6ad38", 0.5, 0.35),
    "Carne": "a4512c", "Carne luz": "c87440", "Carne sombra": "7b371d", "Osso": "f7efdc", "Osso sombra": "d9cdb0",
    "Madeira": "7d4a28", "Metal": ("8f98a8", 0.6, 0.32),
}
c = Chefe("lucky_roux", PALETA)
cx, bastao, pelo = c.caixa, c.bastao, c.pelo


def roda(g, cor, z, alt, w, d, chanfro=1.0):
    """Fatia de corpo redondo: três caixas em degrau nos cantos. `w`, `d`: meia largura e meia profundidade."""
    k = min(w, d) * 0.42
    for a in (0, k / 2, k):
        cx(g, cor, (0, 0, z), ((w - k + a) * 2, (d - a) * 2, alt), chanfro)


def face(w, d, x):
    """Até onde o corpo redondo vai em profundidade, no x dado."""
    k = min(w, d) * 0.42
    return d if abs(x) <= w - k else (d - k / 2 if abs(x) <= w - k / 2 else d - k)


# ------------------------------------------------------------------ quadril e pernas: curtas e grossas
q = c.grupo("Quadril", (0, 0, 80))
roda(q, "Calça", 77, 14, 34, 27)
roda(q, "Faixa", 84.5, 6, 41, 34)
cx(q, "Faixa luz", (17, -33.5, 83), (10, 5, 9), 1.0)
cx(q, "Faixa", (21, -33.2, 70), (9, 3, 22), 0.7, (0, -8, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (14, -33.0, 72), (8, 3, 17), 0.7, (0, 8, 0), topo=(0.7, 1))
bastao(q, "Madeira", (-17, -35.5, 92), (-21, -35.5, 83), 5, 0.8)                  # pistola enfiada na faixa
bastao(q, "Madeira", (-21, -35.5, 84), (-13, -35, 70), 5, 0.6)
bastao(q, "Metal", (-14.5, -36, 74), (-10, -35, 65), 3.4, 0.5)
cx(q, "Ouro", (-15.8, -36, 91.5), (6, 6, 3), 0.6, (0, 20, 0))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 17, 0, 80), q)
    cx(p, "Calça", (s * 17.5, 0, 58), (31, 34, 40), 2.4, topo=(1.02, 1.04))
    cx(p, "Calça sombra", (s * 17.5, 0, 38.4), (32, 35, 4), 0.8)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 17.5 + k * 7, -17.6, 56), (1.5, 1.2, 24), 0, (0, k * 6, 0))
    cx(p, "Pele", (s * 17.5, 0.6, 27), (19, 21, 24), 1.4, topo=(1.14, 1.14))
    cx(p, "Pele luz", (s * 17.5, -10.8, 28), (8, 1.4, 15), 0.4)
    cx(p, "Verde", (s * 17.5, -3.6, 8), (23.5, 31, 11), 1.8, topo=(0.9, 0.8), desl=(0, 3))
    cx(p, "Verde luz", (s * 17.5, -20, 7), (19, 8, 8), 1.6, topo=(0.8, 0.7), desl=(0, 1))
    cx(p, "Sola", (s * 17.5, -5, 1.6), (24, 36, 3.2), 0.4)
    pelo(p, ["Pelo", "Pelo", "Pelo sombra"], [(s * 17.5 + a * 11, b * 12, 15.5) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))], (7, 7, 6.5), 4.6, 0.22)

# ------------------------------------------------------------------ tronco: barriga redonda, listras verticais que a acompanham
t = c.grupo("Tronco", (0, 0, 88))
FATIAS = [(92, 13, 43, 37), (105, 15, 46, 40.4), (120, 17, 46.5, 41), (134.5, 14, 43, 37), (146, 11, 37, 30), (154.5, 8, 28, 23)]
for z, alt, w, d in FATIAS:
    roda(t, "Verde", z, alt + 0.4, w, d, 0.4)
    for i in range(-4, 5):
        x = i * 10.4
        if abs(x) < w - 2:
            for lado in (-1, 1):
                cx(t, "Listra", (x, lado * face(w, d, x), z), (4.4, 1.6, alt), 0)
    for i in range(-1, 2):
        for lado in (-1, 1):
            cx(t, "Listra", (lado * w, i * 10.4, z), (1.6, 4.4, alt), 0)
roda(t, "Verde sombra", 85.6, 3.4, 42, 36, 0.6)                                  # barra da camiseta
cx(t, "Pele", (0, 0, 159), (24, 22, 9), 1.4)
cx(t, "Verde sombra", (0, 0, 158.4), (30, 27, 3.4), 0.9)

# ------------------------------------------------------------------ braços grossos; a carne no osso fica na mão esquerda
for s in (-1, 1):
    b = c.grupo("Braço", (s * 41, 0, 148), t)
    cx(b, "Verde", (s * 49, 0, 142), (24, 26, 19), 2.6, (0, s * 8, 0))
    cx(b, "Verde", (s * 51, 0, 131), (23, 25, 12), 1.8)
    cx(b, "Verde sombra", (s * 51.4, 0, 124.6), (24, 26, 3), 0.6)
    for k in (-1, 0, 1):
        for lado in (-1, 1):
            cx(b, "Listra", (s * 51 + k * 7, lado * 12.8, 136), (3, 1.2, 20), 0)
        cx(b, "Listra", (s * 62.6, k * 7.4, 136), (1.4, 3, 17), 0)
    cx(b, "Pele", (s * 52, 0, 107), (20, 22, 34), 1.8, topo=(1.06, 1.06))
    cx(b, "Pele luz", (s * 52, -11.2, 109), (9, 1.4, 24), 0.5)
    m = c.mao(b, s, "Pele", (52, 90), "Pele luz")
    if s == 1:                                                                 # osso atravessa o punho; a carne fica para a frente
        bastao(m, "Osso", (52, 14, 79), (52, -20, 79), 4.4, 0.8)
        for a, z in ((-3, 81.2), (3, 81.2), (0, 76.4)):
            cx(m, "Osso", (52 + a, 16, z), (5, 6, 5), 1.0)
        cx(m, "Carne sombra", (52, -15.5, 79), (13, 6, 13), 1.6)
        cx(m, "Carne", (52, -28, 79), (22, 22, 22), 3.0)
        cx(m, "Carne luz", (52, -28, 88.6), (14, 15, 4.4), 1.4)
        cx(m, "Carne", (52, -41, 79), (16, 8, 16), 2.0)
        for a, y in ((-7, -23), (3, -31), (7, -21)):
            cx(m, "Carne sombra", (52 + a * 0.8, y, 90.8), (2, 6, 1.2), 0, (0, 0, a * 5))
        cx(m, "Osso", (52, -46, 79), (5, 6, 5), 1.0)
        cx(m, "Osso sombra", (52, -49.2, 79), (2.4, 1.2, 2.4), 0)

# ------------------------------------------------------------------ cabeça: bochechas, papada, óculos redondos, faixa na testa e riso largo
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=4, sobe=0.8)
cx(h, "Pele", (0, -1, 172), (37, 29, 17), 3.0, topo=(0.9, 0.98))
cx(h, "Pele", (0, -2, 163.6), (32, 27, 6), 1.6)                                  # papada
cx(h, "Pele", (0, -17.4, 177.4), (7.6, 5, 7.4), 1.6)                              # nariz de batata
for s in (-1, 1):
    cx(h, "Pele luz", (s * 11.6, -14.6, 175), (8, 3, 6.4), 1.4)
    cx(h, "Bochecha", (s * 12.2, -16.3, 174.6), (4.6, 0.8, 2.8), 0)
cx(h, "Boca", (0, -15.4, 169.0), (21, 1.4, 6), 0)
for s in (-1, 1):
    cx(h, "Boca", (s * 11.2, -15.2, 171.2), (3, 1.4, 4), 0, (0, s * 22, 0))
for k in range(6):
    cx(h, "Dente", ((k - 2.5) * 3.4, -16.1, 170.4), (3.15, 0.9, 2.8), 0)
    cx(h, "Dente", ((k - 2.5) * 3.0, -16.1, 167.1), (2.7, 0.9, 1.9), 0)
for s in (-1, 1):                                                              # óculos: aro em cruz para ler redondo
    for w, a in ((12.6, 7.6), (10, 10.4), (7, 12.6)):
        cx(h, "Armação", (s * 7.6, -16.4, 183.4), (w, 2.4, a), 0.4)
    for w, a in ((9.8, 5.4), (7.4, 8), (4.6, 9.8)):
        cx(h, "Lente", (s * 7.6, -17.8, 183.4), (w, 0.8, a), 0)
    cx(h, "Reflexo", (s * 7.6 - 2, -18.4, 185), (1.5, 0.5, 4.4), 0, (0, 30, 0))
    cx(h, "Armação", (s * 15.7, -5, 184), (1.8, 21, 3), 0)
cx(h, "Armação", (0, -16.8, 184.6), (4, 2, 2), 0)
cx(h, "Verde", (0, 0.2, 193.6), (33.4, 32, 6.4), 0.9)                             # faixa da testa
for i in range(-2, 3):
    cx(h, "Listra", (i * 6.6, -16.1, 193.6), (2.6, 0.8, 5.6), 0)
for s in (-1, 1):
    for i in range(-1, 2):
        cx(h, "Listra", (s * 16.9, i * 7.6, 193.6), (0.8, 2.6, 5.6), 0)
cx(h, "Verde luz", (0, 17.6, 193), (9, 4, 7), 1.0)
cx(h, "Verde", (-5.5, 19, 184.5), (6, 2.4, 14), 0.6, (0, 14, 0), topo=(0.7, 1))
cx(h, "Verde sombra", (5, 19, 186), (6, 2.4, 12), 0.6, (0, -16, 0), topo=(0.7, 1))
cx(h, "Cabelo", (0, 14.6, 181), (30, 4.6, 20), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.6, 7, 184), (2.8, 13, 14), 0.8)
    cx(h, "Cabelo", (s * 15.6, -7.4, 187), (2.4, 5, 8), 0.5)
u = c.rng.uniform
cx(h, "Cabelo", (0, 0.5, 198), (29, 27, 5), 1.4)
for i in range(5):
    for k in range(4):
        x, y = (i - 2) * 5.8, -9.5 + k * 6.6
        cx(h, "Cabelo luz" if (i + k) % 3 == 0 else "Cabelo", (x, y, 201.4 + u(-0.8, 0.8)), (6.4, 7, 6), 0.8, (-y * 1.6 + u(-9, 9), x * 1.8 + u(-9, 9), 0), topo=(0.5, 0.5))

c.gerar(altura=2.4)
