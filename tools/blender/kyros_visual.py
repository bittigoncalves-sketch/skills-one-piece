# -*- coding: utf-8 -*-
"""
KYROS, o gladiador de Dressrosa, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_kyros_ref.glb

    blender -b -P tools/blender/kyros_visual.py

Conferido em https://anibase.net/en/character/l92AA/Kyros (busca, texto): 2,98 m, gladiador invicto do Coliseu Corrida, depois capitão do exército real; tem uma perna só.
NENHUMA fonte de texto aberta que achamos descreve rosto e roupa. O resto é DE MEMÓRIA da obra e precisa do olho do dono: elmo dourado de crista, cabelo e barba
escuros grisalhos, peitoral de couro, capa vermelha rasgada, saiote de tiras, espada na cintura.
Interpretação nossa: ele luta sobre uma perna; aqui a que falta (esquerda, do joelho para baixo) tem uma perna de pau, porque o andar do jogo precisa das duas.
"""
import os
import sys

from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import perna, pe_descalco  # noqa: E402

PALETA = {
    "Pele": "cb9264", "Pele sombra": "965f3a", "Pele luz": "dfab80", "Cicatriz": "8a4634", "Olho": "fffaf0", "Íris": "32281e", "Pupila": "100c0a", "Boca": "6e3228",
    "Cabelo": "3c3a42", "Cabelo luz": "77757f", "Ouro": ("dfa634", 0.6, 0.32), "Ouro luz": ("ffd878", 0.5, 0.26), "Ouro sombra": ("9d701c", 0.55, 0.4), "Crista": "b8262c", "Crista luz": "dc4844",
    "Couro": "6f4427", "Couro luz": "95623b", "Couro sombra": "482a17", "Capa": "a5262e", "Capa sombra": "74171f", "Pano": "e9dfc6", "Madeira": "a8773f", "Madeira sombra": "77502a", "Sola": "2c1a10",
    "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "3e2a1e",
}
c = Chefe("kyros", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Pano", (0, 0, 96), (39, 25, 13), 1.0)
cx(q, "Couro", (0, 0, 105), (41, 27, 8), 1.0)
cx(q, "Ouro", (0, -14.4, 105), (11, 2.6, 10), 1.4)
p = c.grupo("Coxa", (-12, 0, 96), q)                                                      # direita
for s, g in ((-1, p), (1, c.grupo("Coxa", (12, 0, 96), q))):
    cx(g, "Pele", (s * 12.4, 0, 68), (19, 21.4, 36), 1.6)
    for k in range(4):                                                               # saiote de tiras de couro
        for lado in (-1, 1):
            cx(g, "Couro" if k % 2 else "Couro luz", (s * (4.4 + k * 5.4), lado * 12.6, 82), (5, 2.6, 28), 0.5, (lado * -5, 0, 0))
            cx(g, "Ouro", (s * (4.4 + k * 5.4), lado * 14.6, 70.6), (2.6, 1.6, 2.6), 0.5)
    for k in range(3):
        cx(g, "Couro" if k % 2 else "Couro luz", (s * 23.6, -7 + k * 7, 82), (2.6, 6.4, 28), 0.5, (0, s * -5, 0))
cx(p, "Pele", (-12.4, 0, 34), (17.6, 20, 40), 1.4)
cx(p, "Ouro", (-12.4, -3, 30), (19, 17, 26), 1.4, topo=(1.08, 1.06))                          # caneleira
cx(p, "Ouro luz", (-12.4, -12.4, 32), (4, 1.6, 22), 0.5)
cx(p, "Ouro", (-12.4, -8, 48), (17, 10, 11), 2.0)
pe_descalco(c, p, -1, "Pele", "Pele luz", "Couro", "Sola")
p = c.grupos[-1]
cx(p, "Couro", (12.4, 0, 47), (20.6, 23, 12), 1.4)                                          # coto coberto e perna de pau
for z in (44, 50):
    cx(p, "Ouro sombra", (12.4, 0, z), (21.4, 23.8, 2), 0)
cx(p, "Madeira", (12.4, 0, 24), (9.6, 10.6, 42), 1.2, topo=(1.3, 1.3))
for z in (14, 28):
    cx(p, "Madeira sombra", (12.4, 0, z), (11.4, 12.4, 2), 0)
cx(p, "Ouro sombra", (12.4, 0, 2.4), (12.4, 13.4, 4.8), 0.8)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 118), (38, 23, 24), 1.8)
cx(t, "Pele", (0, 0, 141), (51, 28, 27), 2.6)
cx(t, "Pele", (0, 1, 160), (19, 18, 12), 1.2)
cx(t, "Couro", (0, -1.4, 138), (46, 28.6, 27), 2.0)                                         # peitoral
cx(t, "Couro", (0, -1, 118), (40, 24.6, 14), 1.4)
for s in (-1, 1):
    cx(t, "Couro luz", (s * 11, -15.6, 141), (19, 3.4, 14), 1.6)
    cx(t, "Ouro", (s * 21, 0, 154), (7, 31, 4), 0.8, (0, s * 14, 0))
    cx(t, "Capa", (s * 25, 8, 156), (25, 26, 7), 1.6, (0, s * 12, 0))
    for k in range(3):
        cx(t, "Ouro", (s * (5 + k * 6.6), -14.0, 126), (3, 1.6, 3), 0.5)
cx(t, "Ouro", (0, -16.2, 148), (8, 3, 8), 1.4, (0, 45, 0))
cx(t, "Cicatriz", (-9, -13.6, 114), (13, 1, 1.6), 0, (0, 28, 0))
cx(t, "Capa", (0, 20, 116), (62, 4.6, 80), 1.0, topo=(0.84, 1), desl=(0, -6))
for k in range(6):                                                                    # barra rasgada
    cx(t, "Capa" if k % 2 else "Capa sombra", ((k - 2.5) * 10.2, 20, 73 - (k % 3) * 2), (9.6, 4, 12), 0, (180, 0, 0), topo=(0.3, 0.8))
for x in (-16, 0, 16):
    cx(t, "Capa sombra", (x, 22.6, 112), (1.8, 1.6, 62), 0, desl=(0, -4.6))

for s in (-1, 1):
    b = c.grupo("Braço", (s * 34, 0, 149), t)
    cx(b, "Pele", (s * 38.6, 0, 139), (18.6, 21.6, 28), 2.2)
    cx(b, "Pele", (s * 38.8, 0, 112), (16.6, 19, 28), 1.6)
    if s > 0:
        cx(b, "Ouro", (39, 0, 148), (22, 25, 14), 3.0)                                       # ombreira só na esquerda
        cx(b, "Ouro luz", (39, 0, 140.6), (23, 26, 3), 0.6)
    cx(b, "Couro", (s * 38.8, 0, 107), (18.4, 21, 20), 1.4)
    for z in (100, 114):
        cx(b, "Ouro", (s * 38.8, 0, z), (19.4, 22, 2.6), 0.4)
    c.mao(b, s, "Pele", (38.8, 95), "Pele luz")
    cx(b, "Cicatriz", (s * 48.2, 0, 131), (0.9, 10, 1.6), 0, (30, 0, 0))

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=-9)
cx(h, "Boca", (0, -15, 170), (9, 1.1, 1.6), 0)
cx(h, "Cabelo", (0, -13.4, 164.4), (23, 5.4, 7), 1.0)                                         # barba curta grisalha
cx(h, "Cabelo", (0, -15.4, 173.2), (13, 2, 2.4), 0.5)
cx(h, "Cabelo luz", (0, -16.4, 163), (8, 1.6, 6), 0.4)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 14.2, -7, 171), (4, 12, 14), 0.7)
    cx(h, "Cabelo", (s * 14.6, 9, 168), (6, 12, 17), 1.0, (0, s * -6, 0))
    cx(h, "Ouro", (s * 16.4, -5, 182), (3, 21, 22), 0.9)                                     # face do elmo
    cx(h, "Ouro", (s * 14, -14.4, 176), (4.4, 4.4, 14), 0.7, (0, s * -8, 0))
cx(h, "Cabelo", (0, 16, 170), (28, 5, 22), 1.0)
cx(h, "Ouro", (0, 1, 197), (35, 33, 11), 2.2)
cx(h, "Ouro", (0, 1, 204), (27, 27, 6), 2.0)
cx(h, "Ouro", (0, 15.4, 185), (33, 4.6, 20), 1.0)
cx(h, "Ouro luz", (0, -1, 192.4), (36.4, 35, 3), 0.6)
cx(h, "Ouro luz", (0, -17, 187), (4, 2.6, 10), 0.5)                                          # protetor do nariz
for k in range(6):                                                                    # crista
    a = k / 5
    cx(h, "Crista" if k % 2 else "Crista luz", (0, -12 + a * 32, 211 - a * a * 19), (5.4, 8.4, 13), 0.8, (-10 - a * 62, 0, 0))

# espada na cintura esquerda
ONDE, GIRO = Vector((31, -17, 108)), (46, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 9.6, ONDE + v * 84, 7, 0.8)
for d in (14, 48, 82):
    bastao(t, "Ouro", ONDE + v * d, ONDE + v * (d + 4), 8, 0.6)
bastao(g, "Couro", (0, 14, 0), (0, -6, 0), 4.4, 0.6)
cx(g, "Ouro", (0, 16, 0), (6, 5, 6), 1.2)
cx(g, "Ouro", (0, -7.4, 0), (5, 3.4, 17), 0.8)
cx(g, "Aço", (0, -44, 0), (2, 70, 6.4), 0.4)
cx(g, "Aço luz", (0, -44, 0), (2.6, 66, 1.4), 0)
cx(g, "Aço", (0, -82, 0), (1.6, 8, 4), 0.3)
c.gerar(altura=2.7)
