# -*- coding: utf-8 -*-
"""
SABO aos 10 anos, no dia em que sai de Goa de barco (Dawn, cap. 588), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_sabo_crianca_ref.glb

    blender -b -P tools/blender/sabo_crianca_visual.py

Conferido em https://daddyjim.com/one-piece/character/Sabo (texto): cartola preta grande com óculos azuis em volta; cabelo loiro curto e cacheado; falha de um
dente; casaco azul de manga dobrada; lenço (cravat); bermuda ciano clara com cinto de fivela em flor. Camisa, botas, cor do lenço e o lado do
dente que falta: interpretação nossa. Sem a cicatriz de queimadura, que ele só ganha depois do tiro. A ficha `mp_sabo` é a do ADULTO e não usa este corpo.

Proporção de criança: a cabeça fica no lugar do comum (`rosto`) e o corpo tem 1,11 m em vez de 1,61; o desenho começa em z = PISO e a raiz desce.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import CM, Chefe  # noqa: E402

PISO = 50
PALETA = {
    "Pele": "f0bd92", "Pele sombra": "c48c64", "Pele luz": "fbd3ad", "Bochecha": "ea9a80", "Olho": "fff9ec", "Íris": "2f4f8f", "Pupila": "14121a",
    "Boca": "6a2228", "Dente": "fffbee", "Cabelo": "f0cc55", "Cabelo luz": "ffe38a", "Cabelo sombra": "c99c30",
    "Cartola": "26252f", "Cartola luz": "3f3e4d", "Cartola sombra": "18171f", "Óculos": "2f6fc0", "Óculos luz": "5d9be4", "Lente": ("9fd8f2", 0.2, 0.2), "Reflexo": "f4fcff",
    "Casaco": "2c4f9c", "Casaco luz": "4a72c6", "Casaco sombra": "1d3570", "Camisa": "f5f2e8", "Lenço": "fbfaf4", "Lenço sombra": "d3d2cc",
    "Bermuda": "a9dcdc", "Bermuda sombra": "7fb8ba", "Cinto": "5b3a26", "Ouro": ("e8b23a", 0.5, 0.35), "Bota": "2b2a33", "Bota luz": "4a4956", "Sola": "15141a",
}
c = Chefe("sabo_crianca", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas finas: bermuda, joelho à mostra e botas
q = c.grupo("Quadril", (0, 0, 104))
cx(q, "Bermuda", (0, 0, 104), (30, 20, 11))
cx(q, "Cinto", (0, 0, 110), (31.4, 21.4, 4.4), 0.5)
for x, z in ((0, 2.6), (0, -2.6), (2.6, 0), (-2.6, 0)):                             # fivela em flor
    cx(q, "Ouro", (x, -11.4, 110 + z), (3, 1.6, 3), 0.5)
cx(q, "Casaco luz", (0, -12.2, 110), (2.4, 1.2, 2.4), 0.3)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 8.4, 0, 103), q)
    cx(p, "Bermuda", (s * 8.8, 0, 91), (16, 19, 24), 1.2, topo=(0.94, 0.98))
    cx(p, "Bermuda sombra", (s * 8.8, 0, 79.6), (17, 20, 3.2), 0.5)
    cx(p, "Bermuda sombra", (s * 9.6, -9.8, 91), (1.2, 1.0, 16), 0, (0, s * 5, 0))
    cx(p, "Pele", (s * 8.8, 0.4, 73), (10.6, 12, 13), 0.9)
    cx(p, "Pele luz", (s * 8.8, -6, 76.4), (6.4, 1.6, 4.4), 0.5)                   # joelho
    cx(p, "Bota", (s * 8.8, 0.4, 62.6), (12.6, 14.2, 13), 0.9, topo=(1.06, 1.06))
    cx(p, "Bota luz", (s * 8.8, 0.4, 69), (14.6, 16.2, 3.4), 0.6)
    cx(p, "Bota", (s * 8.8, -3.4, 55.6), (14, 23, 7.4), 1.1, topo=(0.92, 0.82), desl=(0, 1.6))
    cx(p, "Bota luz", (s * 8.8, -15.4, 54.8), (11.6, 6, 5.4), 1.0, topo=(0.8, 0.7), desl=(0, 1))
    for z in (60.5, 65):
        cx(p, "Bota luz", (s * 8.8, -7.4, z), (7, 1.0, 1.2), 0)
    cx(p, "Sola", (s * 8.8, -4.2, 51.4), (15, 27.4, 2.8), 0.4)

# ------------------------------------------------------------------ tronco: casaco azul aberto, camisa e lenço
t = c.grupo("Tronco", (0, 0, 110))
cx(t, "Camisa", (0, 0, 122), (27, 17, 24))
cx(t, "Camisa", (0, 0, 143), (33, 19, 20), 1.2)
cx(t, "Pele", (0, 0.6, 158), (13, 13, 12), 0.9)
cx(t, "Casaco", (0, 9.6, 126), (37, 4, 52), 0.9, topo=(0.98, 1), desl=(0, -0.6))
cx(t, "Casaco sombra", (0, 11.8, 112), (1.4, 1.0, 24), 0)
cx(t, "Casaco sombra", (0, 11.8, 125.6), (26, 1.2, 2.6), 0)                        # martingale
for s in (-1, 1):
    cx(t, "Ouro", (s * 11, 12.4, 125.6), (2.4, 1.2, 2.4), 0.3)
    cx(t, "Casaco", (s * 17, 0, 127), (4.4, 21, 51), 0.9)
    cx(t, "Casaco", (s * 12.4, -10.0, 127), (10, 3.6, 51), 0.8, (0, s * 3, 0))
    cx(t, "Casaco luz", (s * 8.8, -12.2, 143), (6.4, 2.2, 17), 0.6, (0, s * 15, 0), topo=(1.4, 1))
    for z in (117, 126):
        cx(t, "Ouro", (s * 10.6, -12.2, z), (2.6, 1.2, 2.6), 0.4)
    cx(t, "Casaco sombra", (s * 13, -12.0, 108.5), (7, 1.0, 1.6), 0)
    cx(t, "Casaco", (s * 11, 0.4, 154), (13, 18, 5), 0.9, (0, s * 14, 0))
    cx(t, "Casaco luz", (s * 9.4, 3, 157.6), (3.6, 14, 7), 0.7, (0, s * 16, 0))
cx(t, "Casaco luz", (0, 9.4, 157.4), (20, 3.6, 7), 0.7)
cx(t, "Lenço", (0, -9.4, 154.6), (14, 4.6, 5), 0.9)
cx(t, "Lenço", (0, -12.6, 150.4), (6.4, 3.4, 5.4), 0.9)
cx(t, "Lenço", (-2.6, -12.8, 142.5), (7, 2.4, 13), 0.6, (0, 9, 0), topo=(0.6, 1))
cx(t, "Lenço sombra", (3, -12.6, 143.8), (6, 2.2, 10.5), 0.6, (0, -12, 0), topo=(0.6, 1))

# ------------------------------------------------------------------ braços: mangas dobradas no cotovelo
for s in (-1, 1):
    b = c.grupo("Braço", (s * 22, 0, 148), t)
    cx(b, "Casaco", (s * 25.4, 0, 141), (13, 15.5, 20), 1.3, topo=(1.04, 1.04))
    cx(b, "Casaco luz", (s * 25.6, 0, 130.6), (15, 17.4, 5.6), 0.8)
    cx(b, "Casaco sombra", (s * 25.6, 0, 127.6), (14, 16.4, 1.4), 0)
    cx(b, "Pele", (s * 25.6, 0, 119.4), (10, 11.6, 17), 0.9, topo=(1.06, 1.06))
    m = c.grupo("Mão", (s * 25.6, 0, 112), b)
    cx(m, "Pele", (s * 25.6, -0.4, 106.6), (10, 12.6, 9.4), 0.9)
    for k in range(4):
        cx(m, "Pele", (s * 25.6, -5.2 + k * 3.3, 100.4), (8.8, 3.1, 6), 0.5)
    cx(m, "Pele", (s * 20.2, -5, 105), (3.4, 4, 8), 0.6, (0, s * -10, 0))

# ------------------------------------------------------------------ cabeça: olhos grandes, sorriso com a falha de um dente, cartola com óculos
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", None, ruga=2)
for s in (-1, 1):                                                              # olhos maiores que os do adulto
    cx(h, "Olho", (s * 7.0, -14.9, 181.6), (8.6, 1.2, 8.2), 0)
    cx(h, "Íris", (s * 6.4, -15.4, 181.4), (5.0, 1.0, 7.4), 0)
    cx(h, "Pupila", (s * 6.3, -15.8, 181.2), (2.8, 0.8, 5), 0)
    cx(h, "Reflexo", (s * 6.3 - 1.0, -16.2, 183.2), (1.4, 0.5, 1.6), 0)
    cx(h, "Cabelo sombra", (s * 7.6, -15.4, 188.4), (8.4, 1.8, 1.8), 0, (0, s * 8, 0))
    cx(h, "Bochecha", (s * 11.4, -14.8, 175), (4.4, 0.8, 2.2), 0)
cx(h, "Pele luz", (0, -17.6, 177.4), (3.8, 2.4, 3.6), 0.6)
cx(h, "Boca", (0, -14.9, 170.2), (15, 1.2, 5.4), 0)
for s in (-1, 1):
    cx(h, "Boca", (s * 8.0, -14.8, 172.2), (2, 1.2, 2.8), 0, (0, s * 22, 0))
for k in range(5):                                                             # o segundo dente de cima falta
    if k != 3:
        cx(h, "Dente", ((k - 2) * 2.9, -15.5, 171.6), (2.7, 0.9, 2.5), 0)
cx(h, "Dente", (0, -15.5, 168.2), (9.6, 0.9, 1.3), 0)
cx(h, "Cabelo", (0, 14.6, 182), (30.5, 5, 24), 1.2)
cx(h, "Cabelo", (0, 1, 196), (31.4, 29.4, 4), 1.0)
CORES = ["Cabelo", "Cabelo luz", "Cabelo", "Cabelo sombra"]
u = c.rng.uniform
for s in (-1, 1):                                                              # cachos em volta da aba
    for k, y in enumerate((-8.5, -2.5, 3.5, 9.5)):
        for j in range(3 if k else 2):
            cx(h, CORES[(k + j) % 4], (s * (16.4 + (j % 2) * 1.6), y + u(-0.6, 0.6), 191.4 - j * 6.0), (5.4, 6.4, 6.4), 1.6, (u(-18, 18), s * (12 - j * 12), 0))
for i in range(5):
    for j in range(4):
        cx(h, CORES[(i + j) % 4], ((i - 2) * 6.2, 17.4 + (j % 2) * 1.4, 190 - j * 6.2), (6.4, 5.2, 6.6), 1.6, (u(-14, 14), u(-14, 14), 0))
    if i != 2:
        cx(h, CORES[i % 3], ((i - 2) * 6.0, -15.6, 193.4 - abs(i - 2) * 0.8), (6.2, 4.6, 6.4), 1.5, (0, (i - 2) * -14, 0))
cx(h, "Cabelo luz", (0.8, -16.2, 192.6), (5, 4.4, 7.6), 1.4, (0, 16, 0))
A = -4
for tam in ((47, 27), (43, 37), (37, 43), (27, 47)):                                # aba
    cx(h, "Cartola", (0, 0.6, 199.4), (tam[0], tam[1], 2.8), 0.6, (A, 0, 0))
for w, d in ((31, 27), (27, 31)):                                                  # copa, mais larga em cima
    cx(h, "Cartola", (0, 1.6, 213.4), (w, d, 26), 1.2, (A, 0, 0), topo=(1.12, 1.12))
    cx(h, "Cartola luz", (0, 2.6, 227.2), (w * 1.13, d * 1.13, 2.4), 0.6, (A, 0, 0))
cx(h, "Cartola sombra", (0, 1.2, 201.6), (31.8, 31.8, 2.4), 0.5, (A, 0, 0))
for w, d in ((32.6, 28.6), (28.6, 32.6)):                                          # óculos em volta da copa
    cx(h, "Óculos", (0, 1.3, 206.8), (w, d, 4.2), 0.5, (A, 0, 0))
for s in (-1, 1):
    for w, a in ((11.4, 7), (9, 9.4)):
        cx(h, "Óculos luz", (s * 6.6, -15.4, 208), (w, 4.4, a), 0.7, (A, 0, 0))
    for w, a in ((8.4, 4.6), (6.4, 6.6)):
        cx(h, "Lente", (s * 6.6, -17.8, 208.2), (w, 0.9, a), 0, (A, 0, 0))
    cx(h, "Reflexo", (s * 6.6 - 1.6, -18.5, 209), (1.2, 0.5, 3.2), 0, (A, 28, 0))
cx(h, "Óculos luz", (0, -16.4, 208), (3, 2.4, 2.4), 0.3, (A, 0, 0))

c.raiz["obj"].location.z = -PISO * CM
c.gerar()
