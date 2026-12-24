# -*- coding: utf-8 -*-
"""
LUFFY do East Blue, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_luffy_east_blue_ref.glb

    blender -b -P tools/blender/luffy_east_blue_visual.py

Conferido em https://daddyjim.com/one-piece/character/Monkey-D-Luffy (texto): cabelo preto desgrenhado, cicatriz de dois pontos sob o olho esquerdo, colete
vermelho, bermuda jeans, sandálias, chapéu de palha amarelo de fita vermelha dado pelo Shanks. Não havia corpo do Luffy no projeto: o chapéu é o mesmo
desenho do Shanks. Botões dourados e a barra de pelo da bermuda: interpretação nossa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe  # noqa: E402
from elenco_comum import chapeu_de_palha, pe_descalco  # noqa: E402

PALETA = {
    "Pele": "eab488", "Pele sombra": "bf8760", "Pele luz": "f6c69c", "Olho": "fffdf6", "Íris": "1c1614", "Pupila": "0c0a0a", "Cicatriz": "8f3b30", "Boca": "7a2226",
    "Dente": "fffdf4", "Cabelo": "1b191f", "Cabelo luz": "35323d", "Palha": "e8c257", "Palha luz": "f7dc84", "Palha sombra": "c2963a", "Fita": "c22a2c",
    "Colete": "d2322e", "Colete luz": "ea5247", "Colete sombra": "9c1f22", "Ouro": ("efc13c", 0.45, 0.35),
    "Jeans": "4877b8", "Jeans luz": "6c9ad4", "Jeans sombra": "315687", "Pelo": "f6f2e6", "Pelo sombra": "d9d2c0", "Tira": "8a5a34", "Sola": "5a3820",
}
c = Chefe("luffy_east_blue", PALETA)
cx, bastao = c.caixa, c.bastao

q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Jeans", (0, 0, 98), (36, 22, 14), 1.0)
cx(q, "Jeans sombra", (0, 0, 104), (37, 23, 3), 0)
cx(q, "Ouro", (0, -11.8, 104), (3.4, 1.4, 3.4), 0)
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 10.6, 0, 96), q)
    cx(p, "Jeans", (s * 11, 0, 76), (20.5, 22.5, 38), 1.3, topo=(0.9, 0.96))
    cx(p, "Jeans luz", (s * 11, -11.2, 78), (8, 1.4, 24), 0)
    cx(p, "Jeans sombra", (s * 21.2, 0, 77), (1.0, 2, 34), 0)
    c.pelo(p, ["Pelo", "Pelo", "Pelo sombra"], [(s * 11 - 9, -10, 57), (s * 11 + 9, -10, 57), (s * 11 + 9, 10, 57), (s * 11 - 9, 10, 57), (s * 11 - 9, -10, 57)], (6.4, 6.4, 6), 4.6, 0.15)
    cx(p, "Pelo sombra", (s * 11, 0, 57), (18, 20, 4), 0)
    cx(p, "Pele", (s * 11, 0, 42), (13, 14.5, 34), 1.0)
    cx(p, "Pele", (s * 11, 0.6, 21), (12, 13.5, 26), 1.0, topo=(1.12, 1.14))
    cx(p, "Pele luz", (s * 11, -7.4, 45), (6.4, 1.2, 7), 0)
    pe_descalco(c, p, s, "Pele", "Pele luz", "Tira", "Sola", 11)

t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Pele", (0, 0, 120), (31, 18, 30), 1.2)
cx(t, "Pele", (0, 0, 144), (42, 20.5, 22), 1.5)
cx(t, "Pele", (0, 1, 158), (14, 14, 13), 1.0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 4.4, -10.7, 146), (7.6, 1.6, 8), 0)
    cx(t, "Pele sombra", (s * 4.4, -11.0, 141.4), (7, 1, 1.1), 0)
    cx(t, "Colete", (s * 13, -10.6, 130), (17.5, 5, 48), 1.0, (0, s * 3, 0))
    cx(t, "Colete luz", (s * 5.6, -13.0, 130), (2.6, 1.2, 47), 0, (0, s * 3, 0))
    cx(t, "Colete", (s * 19.4, 0, 130), (5, 23, 48), 1.0, (0, s * 6, 0))
    cx(t, "Colete", (s * 14.6, 0, 155.6), (13, 23, 4.6), 0.9, (0, s * 14, 0))
    cx(t, "Colete sombra", (s * 22.6, 0, 149), (2, 17, 9), 0)
cx(t, "Colete", (0, 10.6, 130.5), (39, 5, 49), 1.0, topo=(1.1, 1))
cx(t, "Colete sombra", (0, 13.2, 128), (1.4, 1, 44), 0)
cx(t, "Colete sombra", (0, 0, 106.6), (40, 26, 2.6), 0)
for k in range(4):
    cx(t, "Ouro", (-7.4 - k * 0.3, -13.8, 146 - k * 11), (3.4, 1.8, 3.4), 0.4)

for s in (-1, 1):
    b = c.grupo("Braço", (s * 27, 0, 150), t)
    cx(b, "Pele", (s * 30.4, 0, 146), (14, 16.5, 14), 1.4)
    cx(b, "Pele", (s * 30.8, 0, 129), (11.6, 13, 28), 1.0)
    cx(b, "Pele luz", (s * 31, -6.6, 131), (7, 1.6, 14), 0)
    cx(b, "Pele", (s * 31, 0, 105), (11, 12.5, 27), 1.0, topo=(1.06, 1.06))
    c.mao(b, s, "Pele", (31, 95), "Pele luz")

h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo", ruga=2, sobe=0.6)
for s in (-1, 1):
    cx(h, "Olho", (s * 7.2, -14.9, 183), (8.8, 1.3, 7), 0)                            # olhos redondos e abertos
    cx(h, "Pupila", (s * 6.4, -15.9, 183), (3.6, 1, 4.6), 0)
    cx(h, "Olho", (s * 6.4 - 0.9, -16.5, 184.3), (1.2, 0.6, 1.2), 0)
cx(h, "Boca", (0, -14.9, 170.8), (21, 1.4, 6.4), 0)                                 # sorriso de orelha a orelha
for s in (-1, 1):
    cx(h, "Boca", (s * 11.0, -14.8, 173.4), (2.4, 1.2, 3.8), 0, (0, s * 18, 0))
for k in range(6):
    cx(h, "Dente", ((k - 2.5) * 3.3, -15.7, 171.2), (3.05, 0.8, 4.6), 0)
cx(h, "Cicatriz", (7.4, -15.3, 178.0), (7, 1, 1.1), 0)
for x in (5.8, 9.0):
    cx(h, "Cicatriz", (x, -15.4, 178.0), (0.9, 1, 3.4), 0)
cx(h, "Cabelo", (0, 1.2, 195.5), (32, 29.5, 5), 1.0)
cx(h, "Cabelo", (0, 13.8, 182), (32, 5, 28), 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 15.8, 5.5, 186), (3.8, 17, 21), 0.8)
    cx(h, "Cabelo luz", (s * 16.4, -6.6, 186.5), (3, 6.4, 15), 0, (0, s * -5, 0), topo=(1, 1.4))
    for k in range(3):
        cx(h, ("Cabelo", "Cabelo luz")[k % 2], (s * 18, 2 + k * 5, 173), (4, 5.6, 9), 0, (180, s * 22, 0), topo=(0.4, 0.5))
for i in range(6):                                                                 # franja em pontas irregulares
    x = (i - 2.5) * 5.3
    cx(h, ("Cabelo", "Cabelo luz")[i % 2], (x, -15.4, 192.2 - (i * 7 % 3) * 0.8), (5.8, 3.8, 8.5), 0, (180, x * 1.6, 0), topo=(0.35, 0.6))
    cx(h, ("Cabelo luz", "Cabelo")[i % 2], (x, 17, 167.5 + (i % 2) * 2), (5.6, 4, 10), 0, (165, x * 1.4, 0), topo=(0.4, 0.5))
chapeu_de_palha(c, h)
c.gerar()
