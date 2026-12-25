# -*- coding: utf-8 -*-
"""
SHANKS, o Ruivo, 12 anos antes da história, malha e cores próprias (23/12/2026). Saída: mapas/modelos/pi_shanks_ref.glb

    blender -b -P tools/blender/shanks_visual.py

SEM O BRAÇO ESQUERDO (decisão do dono, 23/12/2026): "Twelve years ago, he lost his left arm below the shoulder. A Sea King bit it off while he shielded
Luffy from it" (resumo de https://daddyjim.com/one-piece/character/Shanks). A ficha do jogo é a de "12 Years Before" e este corpo serve à mesa do Partys Bar
e à raid. A manga esquerda fica vazia, com um nó na ponta; os nós `Braço` e `Mão` continuam no rig (só sem malha de braço), para os clipes e as juntas.
Da mesma página: cabelo carmesim solto, repartido no meio; três cicatrizes paralelas no olho esquerdo; capa preta comprida de gola alta; camisa branca meio
aberta; calça cortada abaixo do joelho; sandálias marrons; faixa na cintura com o sabre Gryphon; chapéu de palha até entregá-lo ao Luffy, 12 anos antes.
A roupa descrita é a de hoje: usá-la nessa época, a manga amarrada e as cores da faixa, da calça e do sabre são interpretação nossa.
A capa vai só até o meio da coxa e abre para trás: comprida como na obra, a perna de trás a atravessava ao andar.
"""
import copy
import os
import sys

from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from chefe_voxel import Chefe, H  # noqa: E402

PALETA = {
    "Pele": "e0a577", "Pele sombra": "b47a52", "Pele luz": "eeb88c", "Olho": "fff9ec", "Íris": "4a2a1c", "Pupila": "15110f", "Cicatriz": "8f3b30", "Boca": "6d2b26",
    "Dente": "fffbee", "Barba": "a8604a", "Cabelo": "b3202a", "Cabelo luz": "d63a3c", "Cabelo sombra": "84141f",
    "Palha": "e8c257", "Palha luz": "f7dc84", "Palha sombra": "c2963a", "Fita": "c22a2c",
    "Camisa": "f7f4ec", "Camisa sombra": "d5d0c4", "Faixa": "c03a30", "Faixa luz": "e05a48", "Calça": "8a7a4e", "Calça sombra": "6b5d38", "Calça luz": "a3925f",
    "Capa": "24222c", "Capa luz": "3b3847", "Forro": "4a2030", "Sandália": "7a4a2a", "Sola": "3f2616",
    "Ouro": ("e6ad38", 0.5, 0.35), "Aço": ("ccd6e2", 0.6, 0.28), "Aço luz": ("f2f6fb", 0.5, 0.2), "Bainha": "2c2438", "Cabo": "6b2430",
}
c = Chefe("shanks", PALETA)
cx, bastao = c.caixa, c.bastao

# ------------------------------------------------------------------ quadril e pernas: calça até abaixo do joelho, sandálias
q = c.grupo("Quadril", (0, 0, 97))
cx(q, "Calça", (0, 0, 97), (41, 24, 14))
cx(q, "Faixa", (0, 0, 106), (43, 26.5, 10), 1.0)
for k in range(3):
    cx(q, "Faixa luz", (0, -13.4, 102.8 + k * 3.2), (41, 1.2, 0.9), 0, (0, (-3, 2, -2)[k], 0))
cx(q, "Faixa luz", (-14, -14.6, 105), (8, 4, 9), 0.9)
cx(q, "Faixa", (-17, -14.4, 88), (8.5, 2.6, 30), 0.7, (0, 6, 0), topo=(0.7, 1))
cx(q, "Faixa luz", (-10, -14.2, 91), (7, 2.4, 24), 0.7, (0, -7, 0), topo=(0.7, 1))
for s in (-1, 1):
    p = c.grupo("Coxa", (s * 12, 0, 96), q)
    cx(p, "Calça", (s * 12.4, 0, 71), (21, 22.5, 48), 1.2, topo=(0.98, 1.04))
    cx(p, "Calça", (s * 12.4, 0, 42), (22, 23.5, 14), 1.2)
    cx(p, "Calça sombra", (s * 12.4, 0, 35.6), (22.8, 24.3, 3), 0.4)
    for k in (-1, 1):
        cx(p, "Calça sombra", (s * 12.4 + k * 5, -11.8, 58), (1.4, 1.2, 24), 0, (0, k * 7, 0))
    cx(p, "Calça luz", (s * 12.4, -11.9, 48.5), (13, 1.2, 1.4), 0, (0, s * 6, 0))
    cx(p, "Pele", (s * 12.4, 0.6, 22), (14, 15.5, 28), 1.1, topo=(1.12, 1.12))
    cx(p, "Pele luz", (s * 12.4, -7.6, 23), (5, 1.6, 20), 0.4)
    cx(p, "Pele", (s * 12.4, -4.6, 6.6), (15, 28, 6.6), 1.0, topo=(0.9, 0.72), desl=(0, 3))
    for k in range(4):
        cx(p, "Pele luz", (s * 12.4 + (k - 1.5) * 3.7, -20, 5.2), (3.3, 5, 3.6), 0.5)
    cx(p, "Sandália", (s * 12.4, -5, 2.3), (18.5, 36, 2.6), 0.4)
    cx(p, "Sola", (s * 12.4, -5, 0.8), (19, 36.6, 1.6), 0)
    cx(p, "Sandália", (s * 12.4, -11.5, 8.2), (16.6, 4, 5.4), 0.6, (-14, 0, 0))
    for k in (-1, 1):
        bastao(p, "Sandália", (s * 12.4 + k * 6.6, -8, 9), (s * 12.4 + k * 7.8, 4, 11.5), 2.0, 0.3)
    cx(p, "Sandália", (s * 12.4, 0.8, 12), (17, 18, 3), 0.5)
    cx(p, "Ouro", (s * 21.2, 0, 12), (1.4, 3.6, 3.6), 0.3)

# ------------------------------------------------------------------ tronco: camisa branca aberta até o meio do peito
t = c.grupo("Tronco", (0, 0, 104))
cx(t, "Camisa", (0, 0, 121), (38, 22, 28))
cx(t, "Camisa", (0, 0, 143), (51, 25, 23), 1.5)
cx(t, "Pele", (0, 1, 159), (17, 16, 12), 1.0)
cx(t, "Pele", (0, -11.9, 143), (9, 3.4, 26), 0.7, topo=(2.3, 1))                  # peito à mostra, em V
cx(t, "Pele sombra", (0, -13.8, 142), (1.2, 0.8, 16), 0)
for s in (-1, 1):
    cx(t, "Pele luz", (s * 4.8, -13.5, 146.5), (7.6, 1.6, 7.5), 0.5)
    cx(t, "Pele sombra", (s * 4.4, -13.9, 142.4), (6.6, 0.8, 1.1), 0, (0, s * -6, 0))
    cx(t, "Camisa", (s * 14, -12.8, 141), (12, 3.4, 27), 0.9, (0, s * 12, 0), topo=(0.85, 1))
    cx(t, "Camisa sombra", (s * 7.6, -14.4, 141), (1.5, 1.6, 27), 0, (0, s * 14, 0))
    cx(t, "Camisa", (s * 11.6, -11.4, 158.0), (11, 5, 8), 0.8, (0, s * 38, 0))      # colarinho aberto
    cx(t, "Camisa sombra", (s * 13, -11.4, 117), (1.3, 1.2, 17), 0, (0, s * 9, 0))
    cx(t, "Camisa", (s * 13, 1, 157), (15, 17, 6), 1.0, (0, s * 18, 0))
cx(t, "Camisa sombra", (0, -11.6, 120), (1.4, 1.2, 20), 0)
for k in range(3):
    cx(t, "Ouro", (2.6, -11.9, 126 - k * 6.5), (1.8, 1.2, 1.8), 0)

# capa preta de gola alta, puxada para a direita dele: o sabre fica livre na esquerda
cx(t, "Capa", (-6, 30.0, 116), (66, 4.6, 80), 1.0, topo=(0.9, 1), desl=(6, -15.6))
cx(t, "Forro", (-6, 27.1, 115), (61, 1.0, 76), 0, topo=(0.9, 1), desl=(6, -15.6))
for k, x in enumerate((-32, -19, -5, 9)):                                       # dobras
    cx(t, "Capa luz" if k % 2 else "Capa", (x, 32.6, 114), (4.6, 2.6, 72), 0.6, topo=(0.7, 1), desl=(3 + k * 0.6, -14))
cx(t, "Capa luz", (-6, 30.7, 77.4), (66.8, 5, 2.6), 0.5)
for s in (-1, 1):
    cx(t, "Capa", (s * 28, 2.5, 156.5), (23, 29, 6), 1.2, (0, s * 12, 0))
    cx(t, "Capa luz", (s * 28, -11.4, 156), (22, 2.2, 7), 0.6, (0, s * 12, 0))
    cx(t, "Capa", (s * 17.6, 3, 163.5), (4.6, 24, 14), 1.0, (0, s * 16, 0), topo=(1, 0.86), desl=(0, 2))      # gola levantada
    cx(t, "Forro", (s * 15.4, 2.6, 163.5), (1.2, 21, 11), 0, (0, s * 16, 0))
    cx(t, "Ouro", (s * 18.5, -12.4, 155.5), (4.4, 2.2, 4.4), 0.6)
cx(t, "Capa", (0, 14.2, 163.5), (34, 4.6, 14), 1.0, topo=(1.1, 1))
cx(t, "Forro", (0, 11.6, 163.5), (30, 1.2, 11), 0)
cx(t, "Capa", (-37, 20.5, 116), (4.4, 20, 80), 0.9, topo=(1, 0.72), desl=(5.4, -10))

# ------------------------------------------------------------------ braço direito de manga dobrada; do esquerdo só a manga, vazia e com um nó
b = c.grupo("Braço", (-34, 0, 149), t)
cx(b, "Camisa", (-38.4, 0, 137), (17, 19.5, 31), 1.4, topo=(1.06, 1.06))
cx(b, "Camisa", (-38.8, 0, 116), (17.5, 20, 12), 1.0)
cx(b, "Camisa sombra", (-38.8, 0, 110.4), (18.6, 21, 4), 0.6)
for k in range(2):
    cx(b, "Camisa sombra", (-47.4, 0, 131 + k * 9), (1.0, 12, 1.2), 0, (14 - k * 26, 0, 0))
cx(b, "Pele", (-38.8, 0, 101), (13.5, 15.5, 18), 1.0, topo=(1.1, 1.1))
cx(b, "Pele luz", (-38.8, -7.8, 102), (6, 1.4, 13), 0.4)
c.mao(b, -1, "Pele", (38.8, 93), "Pele luz")
b = c.grupo("Braço", (30, 0, 149), t)
cx(b, "Camisa", (31.6, 0, 147), (11, 17.5, 12), 2.0, (0, 14, 0), topo=(0.8, 0.92))      # ombro caído
cx(b, "Camisa", (33.0, 0, 133), (7.4, 11.5, 23), 1.4, (0, 2, 0), topo=(1.45, 1.45))     # pano murcho
for k, y in enumerate((-4, 0.4, 4.6)):
    cx(b, "Camisa sombra", (38.0 - k * 0.2, y, 132), (1.2, 1.2, 20), 0, (y * 1.2, 8, 0))
    cx(b, "Camisa sombra", (33 + (k - 1) * 1.4, -7.2, 131), (1.2, 1.2, 17), 0, (-6, (k - 1) * 9, 0))
cx(b, "Camisa", (33.4, 0, 119), (10, 13.4, 8), 2.0, (0, 0, 10))                      # nó
cx(b, "Camisa sombra", (33.4, 0, 119), (10.8, 4.6, 8.8), 0.8, (28, 0, 0))
for a in (-1, 1):
    cx(b, "Camisa", (33.4 + a * 0.6, a * 4.4, 111.5), (5, 6.4, 11), 0.7, (180 + a * 16, 0, 0), topo=(1.0, 0.5))
c.grupo("Mão", (33.4, 0, 93), b)                                             # nó vazio: os clipes e o jogo procuram a mão

# ------------------------------------------------------------------ cabeça: sorriso calmo, três cicatrizes, cabelo repartido, chapéu
h = c.grupo("Cabeça", (0, 0, 161), t)
c.rosto(h, "Pele", "Pele sombra", "Íris", "Cabelo sombra", ruga=-3)
cx(h, "Boca", (0.8, -14.9, 170.6), (13, 1.2, 3.2), 0, (0, -4, 0))
cx(h, "Dente", (0.8, -15.3, 171.2), (11.4, 0.9, 1.7), 0, (0, -4, 0))
cx(h, "Boca", (8.0, -14.8, 172.2), (1.8, 1.2, 2.6), 0, (0, -25, 0))
cx(h, "Barba", (0, -14.9, 166.4), (7, 0.8, 1.2), 0)                              # barba por fazer
for k in range(3):                                                             # três cortes paralelos sobre o olho esquerdo dele
    cx(h, "Cicatriz", (4.4 + k * 3.0, -16.6, 183.4 - k * 0.6), (0.9, 1.2, 12.5), 0, (0, -14, 0))
for cor, onde, tam in (("Cabelo", (0, 14.8, 180), (31, 5, 32)), ("Cabelo sombra", (0, 15.4, 163.5), (27, 4, 8)), ("Cabelo", (0, 1.5, 196), (32, 29, 4))):
    cx(h, cor, onde, tam, 1.0)
for s in (-1, 1):
    cx(h, "Cabelo", (s * 16.6, 7.5, 180), (3.6, 13, 32), 0.9, topo=(1, 1))
    cx(h, "Cabelo luz", (s * 17.2, -3.0, 184), (3.4, 7, 22), 0.9, (0, s * 3, 0))
    cx(h, "Cabelo", (s * 17.0, -9.6, 183.5), (3.6, 6.4, 25), 0.9, (0, s * 2, 0), topo=(1, 1.2))
    cx(h, "Cabelo sombra", (s * 17.2, -10.6, 169), (3.0, 4.4, 7), 0.6, (0, s * -8, 0), topo=(1.1, 1.5))
    for k in range(3):                                                         # franja aberta do meio para os lados
        cx(h, ("Cabelo luz", "Cabelo", "Cabelo luz")[k], (s * (3.6 + k * 4.9), -16.2, 194.0 - k * 1.6), (5.4, 3.6, 7 + k * 3.4), 0.7, (180, s * (24 - k * 6), 0),
           topo=(0.45, 0.6))
for i in range(5):
    cx(h, ("Cabelo", "Cabelo luz", "Cabelo sombra")[i % 3], ((i - 2) * 6, 17.6, 164.5 + (i % 2) * 2.5), (5.6, 3.6, 13), 0.7, (172, (i - 2) * 4, 0), topo=(0.45, 0.6))
# chapéu de palha, um pouco para trás
A = -5
for tam in ((58, 32), (53, 45), (45, 53), (32, 58)):
    cx(h, "Palha", (0, 1, 199.4), (tam[0], tam[1], 2.4), 0.5, (A, 0, 0))
for r in (24.5, 28.0):                                                         # trança da aba
    for s in (-1, 1):
        cx(h, "Palha sombra", (s * r, 1, 200.7), (1.1, 26, 0.9), 0, (A, 0, 0))
        cx(h, "Palha sombra", (0, 1 + s * r, 200.7 - s * r * 0.087), (26, 1.1, 0.9), 0, (A, 0, 0))
        for d in (-1, 1):
            bastao(h, "Palha sombra", (s * 13, 1 + d * r, 200.8 - d * r * 0.087), (s * r, 1 + d * 13, 200.8 - d * 13 * 0.087), 1.0, 0)
cx(h, "Fita", (0, 1.6, 203.2), (34.5, 34.5, 5.6), 1.0, (A, 0, 0))
cx(h, "Palha", (0, 2.0, 208.2), (33, 33, 6), 1.4, (A, 0, 0), topo=(0.93, 0.93))
cx(h, "Palha luz", (0, 2.4, 212.0), (26, 26, 3.4), 1.0, (A, 0, 0), topo=(0.8, 0.8))
for s in (-1, 1):
    for k in range(3):
        cx(h, "Palha sombra", ((k - 1) * 8.5, 2 + s * 16.2, 208.2 - s * 1.4), (1.1, 1.0, 5), 0, (A, 0, 0))
        cx(h, "Palha sombra", (s * 16.2, 2 + (k - 1) * 8.5, 208.4), (1.0, 1.1, 5), 0, (A, 0, 0))

# ------------------------------------------------------------------ Gryphon: a bainha fica na cintura, o sabre sai para a mão (empunhadura na origem)
ONDE, GIRO = Vector((28, -17, 108)), (48, 0, 176)
g = c.guardada(ONDE, GIRO)
v = c.arma["giro"] @ Vector((0, -1, 0))
bastao(t, "Bainha", ONDE + v * 9.6, ONDE + v * 84, 5.6, 0.6)
for a, b in ((9.4, 14), (44, 47), (80, 86)):
    bastao(t, "Ouro", ONDE + v * a, ONDE + v * b, 6.6, 0.6)
bastao(g, "Cabo", (0, 9, 0), (0, -6, 0), 4.2, 0.6)
for k in range(3):
    cx(g, "Ouro", (0, 6 - k * 4.4, 0), (4.7, 1.0, 4.7), 0)
cx(g, "Ouro", (0, 11, 0), (5.6, 4.4, 5.6), 0.9)
cx(g, "Ouro", (0, -7.4, 0), (5.4, 2.8, 14), 0.7)                                # guarda
bastao(g, "Ouro", (0, -7, -6.4), (0, 2, -8.4), 2.2, 0.4)                         # arco que protege os dedos
bastao(g, "Ouro", (0, 2, -8.4), (0, 11, -2.4), 2.2, 0.4)
cx(g, "Aço", (0, -43, 0), (1.8, 69, 4.6), 0.4)
cx(g, "Aço luz", (0, -43, -2.2), (0.8, 68, 1.0), 0)
cx(g, "Aço", (0, -79.4, 0.7), (1.5, 6, 3.0), 0.3)

destino = c.gerar()
doc, buf = H.ler(destino)                                                         # o soco esquerdo do combate básico sai com o braço que ele tem
soco = {a["name"]: a for a in doc["animations"]}
soco["punch_left"]["channels"], soco["punch_left"]["samplers"] = (copy.deepcopy(soco["punch_right"][k]) for k in ("channels", "samplers"))
H.escrever(destino, doc, H.podar(doc, buf))
