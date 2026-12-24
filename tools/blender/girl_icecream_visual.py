# -*- coding: utf-8 -*-
"""
YU, a menina do sorvete de Loguetown (`mp_girl_icecream`), malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_girl_icecream_ref.glb

    blender -b -P tools/blender/girl_icecream_visual.py

Conferido em https://daddyjim.com/one-piece/character/Yu (texto): loira, rabo de cavalo atrás e uma mecha solta na frente, dois prendedores azuis, olhos grandes
e castanhos, camisa bege listrada de vermelho e branco, duas faixas laranja nas mangas. O sorvete de três bolas é o do encontro com o Smoker.
Interpretação nossa: jardineira azul, meias, sapatos, os sabores e a cara de brava. Ela briga na raid: o sorvete não sai da mão direita.
1,2 m (altura da ficha e da cápsula): proporção de criança, cabeça grande.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from multidao_voxel import concluir  # noqa: E402

PALETA = {
    "Pele": "f2c39b", "Pele sombra": "d49a72", "Corado": "ee9c86", "Olho": "fffaf0", "Íris": "6b3d1e", "Pupila": "1f120b", "Boca": "7a2a2a", "Dente": "fffdf4",
    "Cabelo": "f3cd55", "Cabelo luz": "ffe48a", "Cabelo sombra": "cf9f31", "Prendedor": "2f7fd6", "Prendedor luz": "7dbcf5",
    "Camisa": "e6cfa4", "Lista": "c93a34", "Branco": "fbf6ea", "Laranja": "f08a2c", "Jeans": "3d5f9a", "Jeans luz": "5b80bd", "Jeans sombra": "2a4473", "Botão": "f0bd3c",
    "Sapato": "b2382f", "Sola": "f1e8d8", "Casquinha": "d99a4a", "Casquinha sombra": "a96c2a", "Morango": "f58fae", "Creme": "fff1c9", "Menta": "8fdcb4", "Cereja": "c4202f",
}
c = Chefe("girl_icecream", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ jardineira curta, meias listradas, sapatos
q = c.grupo("Quadril", (0, 0, 64))
cx(q, "Jeans", (0, 0, 65), (35, 24, 13), 1.2)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 9, 0, 63), q)
    cx(p, "Jeans", (s * 9.4, 0, 50), (18, 22.5, 24), 1.4, topo=(0.95, 0.98))
    cx(p, "Jeans luz", (s * 9.4, 0, 39), (19.4, 24, 5), 0.8)                        # barra dobrada
    cx(p, "Pele", (s * 9.4, 0, 29), (12.5, 14, 18), 1.0)
    cx(p, "Branco", (s * 9.4, 0, 14), (14, 15.5, 16), 0.8)
    for z in (12, 18):
        cx(p, "Lista", (s * 9.4, 0, z), (14.8, 16.3, 2.6), 0)
    cx(p, "Sapato", (s * 9.4, -3.5, 6), (17, 27, 9), 1.6, topo=(0.9, 0.82), desl=(0, 1.6))
    cx(p, "Branco", (s * 9.4, -8, 10.4), (13, 4, 2.4), 0)
    cx(p, "Sola", (s * 9.4, -3.8, 1.5), (18, 28.6, 3), 0)

# ------------------------------------------------------------------ tronco: camisa listrada, peitilho e alças
t = c.grupo("Tronco", (0, 0, 70))
cx(t, "Camisa", (0, 0, 88), (34, 22, 40), 1.6, topo=(0.94, 0.95))
for k in range(4):
    cx(t, "Lista" if k % 2 else "Branco", (0, 0, 80.5 + k * 7.2), (35.2 - k * 0.5, 23.2, 3), 0)
cx(t, "Jeans", (0, 0, 73), (36, 24.4, 9), 1.0)
cx(t, "Jeans", (0, -11.8, 86), (22, 3, 22), 0.8)
cx(t, "Jeans sombra", (0, -13.6, 84), (13, 1.2, 9), 0)
cx(t, "Jeans luz", (0, -14.0, 88.6), (13.6, 1.2, 1.8), 0)
for s in (-1, 1):
    cx(t, "Jeans", (s * 9, -11.4, 101), (4.6, 3, 14), 0)
    cx(t, "Jeans", (s * 9, 0, 108.4), (4.6, 24, 2.6), 0)
    bastao(t, "Jeans", (s * 9, 11.8, 108), (s * -2 + s * 5, 11.8, 76), 4.4, 0)
    cx(t, "Botão", (s * 9, -13.8, 95), (4.2, 1.6, 4.2), 0)
    cx(t, "Branco", (s * 6.4, -10.8, 109), (11, 4, 5), 0, (0, s * 14, 0))              # gola
cx(t, "Pele", (0, 0, 110), (13, 13, 8), 0.8)

# ------------------------------------------------------------------ braços: manga listrada com duas faixas laranja
for s in (-1, 1):
    b = c.grupo("Braço", (s * 19, 0, 103), t)
    cx(b, "Camisa", (s * 21.6, 0, 96), (12.5, 15, 21), 1.4)
    for z in (89, 95.5):
        cx(b, "Laranja", (s * 21.6, 0, z), (13.6, 16.1, 3.2), 0)
    cx(b, "Pele", (s * 21.8, 0, 75), (10, 11.5, 27), 1.0)
    m = c.grupo("Mão", (s * 21.8, 0, 62), b)
    cx(m, "Pele", (s * 21.8, -1, 57), (11, 13.5, 13), 1.2)
    cx(m, "Pele sombra", (s * 21.8, -8.2, 55), (9.6, 1.2, 1.2), 0)
    cx(m, "Pele", (s * 16.4, -5.6, 59), (3.6, 4.6, 7.5), 0)
    if s < 0:                                                                      # sorvete: inclinado à frente; no soco ele fica em pé
        x, eixo = -21.8, (0, -0.80, 0.60)
        ponto = lambda d: (x, -4 + eixo[1] * d, 55 + eixo[2] * d)
        for d, g in ((0, 4.5), (5, 6.5), (10, 8.8), (15, 11)):
            bastao(m, "Casquinha", ponto(d - 2.6), ponto(d + 2.6), g, 0)
        bastao(m, "Casquinha sombra", ponto(17), ponto(19.4), 13, 0)
        for d, g, cor in ((25, 16, "Morango"), (36, 14.5, "Creme"), (46, 12.5, "Menta")):
            bastao(m, cor, ponto(d - g * 0.42), ponto(d + g * 0.42), g, 2.6)
            bastao(m, cor, ponto(d - g * 0.5), ponto(d - g * 0.28), g * 1.14, 0.8)
        bastao(m, "Cereja", ponto(51.4), ponto(56), 5, 0.8)

# ------------------------------------------------------------------ cabeça grande, olhos castanhos, rabo de cavalo
h = c.grupo("Cabeça", (0, 0, 112), t)
cx(h, "Pele", (0, 0, 135), (42, 37, 38), 3.0, topo=(1.0, 1.0))
cx(h, "Pele", (0, -1, 116.6), (32, 30, 5), 1.4)
cx(h, "Pele sombra", (0, -19.2, 129), (3.4, 2, 2.8), 0)
for s in (-1, 1):
    cx(h, "Pele", (s * 22, 2, 131), (4, 7, 9), 0.8)
    cx(h, "Olho", (s * 10, -18.7, 134.5), (10.4, 1.4, 11), 0)
    cx(h, "Íris", (s * 9.2, -19.3, 134), (7, 1.2, 9), 0)
    cx(h, "Pupila", (s * 9.2, -19.8, 133.6), (3.8, 1, 5.4), 0)
    cx(h, "Olho", (s * 9.2 - 2.0, -20.2, 136.8), (2.2, 0.8, 2.4), 0)
    cx(h, "Pupila", (s * 10.2, -19.2, 140.6), (11.6, 1.8, 1.8), 0)                    # cílios
    cx(h, "Cabelo sombra", (s * 10, -19.4, 145), (11, 1.8, 2.6), 0, (0, s * -15, 0))   # brava
    cx(h, "Corado", (s * 15, -18.6, 125.6), (6.4, 1.0, 3.6), 0)
cx(h, "Boca", (0, -18.7, 122), (9.5, 1.2, 4), 0)
cx(h, "Dente", (0, -19.2, 123.3), (7.6, 0.8, 1.5), 0)
# cabelo
cx(h, "Cabelo", (0, 2, 155), (46, 40, 11), 3.0, topo=(0.86, 0.86))
cx(h, "Cabelo", (0, 15, 137), (45, 11, 38), 2.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 21.6, 5, 143), (4.6, 24, 25), 1.2)
    cx(h, "Cabelo", (s * 21.8, -13, 137), (4.6, 8, 30), 0.8, topo=(1, 1.3))
    cx(h, "Cabelo luz", (s * 21.0, -17.4, 134), (4.2, 3.6, 25), 0, (0, s * 3, 0), topo=(1.4, 1))
    cx(h, "Prendedor", (s * 18.4, -19.6, 149.4), (10.5, 2.6, 4), 0.5, (0, s * 28, 0))  # os dois prendedores azuis
    cx(h, "Prendedor luz", (s * 18.4, -21.1, 150), (7, 0.8, 1.2), 0, (0, s * 28, 0))
    cx(h, "Cabelo sombra", (s * 11, 20.8, 140), (1.4, 1.2, 28), 0)
for i, (x, comp, giro) in enumerate(((-14, 9, 14), (-7, 11, 6), (6, 12, -5), (13.5, 9, -14))):
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], (x, -18.6, 153 - comp / 2), (8.4, 4.6, comp + 3), 0.8, (180, giro, 0), topo=(0.45, 0.7))
cx(h, "Cabelo luz", (-0.5, -20.0, 146.5), (6, 4.6, 21), 0.8, (180, -7, 0), topo=(0.35, 0.6))        # a mecha solta da frente
cx(h, "Prendedor", (0, 21.5, 152), (10, 6, 10), 1.0)
c.curva(h, "Cabelo", [(0, 20, 152), (0, 32, 154), (0, 39, 143), (0, 40, 125), (0, 36, 110)], (11, 15, 17, 14, 8), 1.6)
cx(h, "Cabelo luz", (0, 47.6, 136), (6, 2, 24), 0)

concluir(c, c.gerar("f"), 1.2)
