"""FERAS DA ILHA DOS ANIMAIS RAROS (23/12/2026, pedido do dono). Chefes gigantes em blocos, com mandíbula e cauda articuladas.

    blender -b --python tools/blender/feras_raras.py -- [--so=urso_tigre] [--previa]

Usa o molde de `animais_dawn.py` (caixas, azulejo 16x16, esqueleto vertical, frente −Y) com corpo e clipes PRÓPRIOS.
Na obra: híbridos sem nome da ilha do Gaimon (mangá, caps. 22 e 47: urso-tigre). INTERPRETAÇÃO nossa: tamanho gigante, cores (pelagem de tigre
sobre porte de urso, manto pardo nos ombros), garras e golpes. Plano: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §2.

Saídas: mapas/modelos/fera_<id>.glb · art_src/blender/feras_raras/<id>.blend + manifesto.json · docs/agentes/provas/fera_<id>_prancha.png (--previa).
Ossos `pata_*` ganham joelho e cotovelo no jogo (`src/anim/articulacoes.gd`); `mandibula` e `cauda2/3` são daqui.
"""
import json
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402

PASTA = os.path.join(D.RAIZ, "art_src", "blender", "feras_raras")
PROVAS = os.path.join(D.RAIZ, "docs", "agentes", "provas")
D.PASTA_TEX_PROV = os.path.join(PASTA, "azulejos")
D.PASTA_TEX_CODEX = os.path.join(D.RAIZ, "assets", "textures", "feras_raras")


# ------------------------------------------------------------------------------------------------ corpo
def patas(b, postos, alt, esp, mat, mat_pe, garra="garra"):
    """Quatro patas grossas: coxa larga, canela, pé saliente e três garras. `postos`: nome -> (x, y)."""
    for nome, (x, y) in postos.items():
        b.osso(nome, "corpo", (x, y, alt))
        b.caixa(nome, (x, y, alt * 0.72), (esp * 1.12, esp * 1.15, alt * 0.62), mat)
        b.caixa(nome, (x, y, alt * 0.30), (esp * 0.92, esp * 0.92, alt * 0.50), mat_pe)
        b.caixa(nome, (x, y - esp * 0.16, alt * 0.075), (esp * 1.14, esp * 1.36, alt * 0.15), mat_pe)
        for k in (-1, 0, 1):
            b.caixa(nome, (x + k * esp * 0.36, y - esp * 0.98, alt * 0.05), (esp * 0.16, esp * 0.36, alt * 0.09), garra)


def separar_planos(b, folga=0.024):
    """Faces de caixas diferentes no MESMO plano brigam e viram risco preto. Engorda a caixa de cima em `folga` até não sobrar par sobreposto."""
    cx = [[o, list(c), list(t), m] for o, c, t, m in b.caixas]
    for volta in range(30):
        mexeu = 0
        for j in range(len(cx)):
            for i in range(j):
                ci, ti, cj, tj = cx[i][1], cx[i][2], cx[j][1], cx[j][2]
                for e in range(3):
                    if all((ti[k] + tj[k]) / 2 - abs(ci[k] - cj[k]) > 0.02 for k in range(3) if k != e) and \
                            any(abs((ci[e] + s * ti[e] / 2) - (cj[e] + s * tj[e] / 2)) < 0.006 for s in (1, -1)):
                        tj[e] += folga
                        mexeu += 1
        if not mexeu:
            break
    b.caixas = [(o, tuple(c), tuple(t), m) for o, c, t, m in cx]
    print(f"PLANOS {b.id}: separados em {volta} voltas, sobram {mexeu}")
    return b


def cauda(b, y, z, gomos, esp, mat, mat_anel):
    """Cauda em gomos que ondulam: `cauda`, `cauda2`, `cauda3`, com anel escuro no fim de cada um."""
    pai, nome = "corpo", "cauda"
    for k, (comp, cai) in enumerate(gomos):
        nome = "cauda" if k == 0 else f"cauda{k + 1}"
        b.osso(nome, pai, (0, y, z))
        e = esp * (1 - 0.1 * k)
        for i in range(3):                                          # cada gomo desce em três degraus; o último é o anel
            f = (i + 0.5) / 3
            g = 1.1 if i == 2 else 1.0
            b.caixa(nome, (0, y + comp * f, z - cai * f), (e * g, comp / 3 + 0.05, e * g), mat_anel if i == 2 else mat)
        y, z, pai = y + comp, z - cai, nome


def esp_urso_tigre():
    b = D.Bicho("urso_tigre", 0.09)
    b.mat("pelo", "#d9802c", "pelo"); b.mat("listra", "#231814", "pelo"); b.mat("claro", "#f0e2c4", "pelo")
    b.mat("manto", "#5b3b25", "pelo", "#3a2416"); b.mat("pata", "#4a2f1f", "pelo"); b.mat("garra", "#ece3cf")
    b.mat("focinho", "#e9cfa2"); b.mat("nariz", "#1b1414"); b.mat("olho", "#ffcf3a"); b.mat("boca", "#7d1f26"); b.mat("lingua", "#c9565f")
    alt = 1.75
    b.osso("corpo", "root", (0, 0.9, 2.5))                               # gira perto do quadril: ele se ergue nas patas de trás
    b.caixa("corpo", (0, 1.05, 2.45), (2.15, 2.5, 1.75), "pelo")         # garupa
    b.caixa("corpo", (0, -0.95, 2.72), (2.55, 2.1, 2.2), "pelo")         # peito de urso
    b.caixa("corpo", (0, 0.2, 1.56), (1.7, 3.7, 0.16), "claro")          # barriga
    b.caixa("corpo", (0, -2.03, 2.55), (1.5, 0.12, 1.5), "claro")        # peito claro
    b.caixa("corpo", (0, -0.85, 3.92), (2.2, 1.9, 0.42), "manto")        # corcova
    b.caixa("corpo", (0, -1.0, 4.18), (1.5, 1.2, 0.26), "manto")
    for sx in (1, -1):
        b.caixa("corpo", (sx * 1.33, -0.95, 3.45), (0.14, 1.9, 0.75), "manto")     # manto cai pelos ombros em pontas
        for k, d in enumerate((0.34, 0.2, 0.42)):
            b.caixa("corpo", (sx * 1.33, -1.6 + k * 0.62, 3.08 - d / 2), (0.12, 0.42, d), "manto")
    # listras em relevo: dorso inteiro e flancos que descem em comprimentos diferentes
    for y, d, e in ((0.28, 1.05, 0.2), (0.82, 1.35, 0.22), (1.36, 1.0, 0.2), (1.9, 1.25, 0.2)):
        b.caixa("corpo", (0, y, 3.34), (1.9, e, 0.06), "listra")
        for sx in (1, -1):
            b.caixa("corpo", (sx * 1.085, y, 3.32 - d / 2), (0.05, e, d), "listra")
            b.caixa("corpo", (sx * 1.085, y + 0.16, 3.32 - d * 0.82), (0.045, e * 0.8, d * 0.3), "listra")
    for y in (-0.35, -0.95, -1.55):
        for sx in (1, -1):
            b.caixa("corpo", (sx * 1.285, y, 2.35), (0.05, 0.2, 0.8), "listra")
    patas(b, {"pata_fe": (0.86, -1.35), "pata_fd": (-0.86, -1.35), "pata_te": (0.72, 1.75), "pata_td": (-0.72, 1.75)}, alt, 0.82, "pelo", "pata")
    for nome, x in (("pata_fe", 0.86), ("pata_fd", -0.86)):              # braçadeiras de listra
        b.caixa(nome, (x, -1.35, 1.32), (0.96, 0.98, 0.14), "listra")
        b.caixa(nome, (x, -1.35, 1.0), (0.95, 0.97, 0.1), "listra")
    for nome, x in (("pata_te", 0.72), ("pata_td", -0.72)):
        b.caixa(nome, (x, 1.75, 1.2), (0.96, 0.98, 0.14), "listra")
    # cabeça de urso com cara de tigre
    b.osso("cabeca", "corpo", (0, -1.85, 3.45))
    y, z = -2.45, 3.72
    b.caixa("cabeca", (0, -1.95, 3.5), (1.75, 0.6, 1.5), "manto")        # juba atrás do rosto
    b.caixa("cabeca", (0, y, z), (1.6, 1.25, 1.35), "pelo")
    b.caixa("cabeca", (0, y - 0.86, z - 0.2), (0.86, 0.62, 0.42), "focinho")
    b.caixa("cabeca", (0, y - 1.16, z - 0.02), (0.36, 0.12, 0.2), "nariz")
    b.caixa("cabeca", (0, y - 0.8, z - 0.425), (0.7, 0.66, 0.05), "boca")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.64, y + 0.14, z + 0.74), (0.5, 0.36, 0.4), "manto")   # orelhas redondas de urso
        b.caixa("cabeca", (sx * 0.64, y - 0.05, z + 0.74), (0.28, 0.06, 0.22), "claro")
        b.caixa("cabeca", (sx * 0.74, y - 0.35, z - 0.32), (0.3, 0.6, 0.56), "claro")      # bochechas
        b.caixa("cabeca", (sx * 0.86, y - 0.3, z - 0.18), (0.1, 0.5, 0.09), "listra")
        b.caixa("cabeca", (sx * 0.86, y - 0.3, z - 0.42), (0.1, 0.4, 0.09), "listra")
        b.caixa("cabeca", (sx * 0.4, y - 0.64, z + 0.16), (0.34, 0.05, 0.22), "nariz")     # órbita, íris e pupila
        b.caixa("cabeca", (sx * 0.4, y - 0.67, z + 0.15), (0.25, 0.04, 0.14), "olho")
        b.caixa("cabeca", (sx * 0.37, y - 0.695, z + 0.15), (0.07, 0.03, 0.14), "nariz")
        b.caixa("cabeca", (sx * 0.46, y - 0.68, z + 0.31), (0.36, 0.1, 0.1), "listra")     # sobrancelha brava
        b.caixa("cabeca", (sx * 0.26, y - 0.69, z + 0.25), (0.16, 0.1, 0.1), "listra")
        b.caixa("cabeca", (sx * 0.3, y - 1.06, z - 0.6), (0.13, 0.13, 0.4), "garra")       # presas de cima
        b.caixa("cabeca", (sx * 0.36, y - 0.72, z - 0.5), (0.08, 0.36, 0.13), "garra")
    for k, w in ((0.0, 0.62), (0.22, 0.42), (0.42, 0.22)):               # listras da testa
        b.caixa("cabeca", (0, y - 0.1 + k * 0.5, z + 0.69), (w + 0.3, 0.12, 0.05), "listra")
        b.caixa("cabeca", (0, y - 0.64, z + 0.6 - k * 0.55), (w * 0.6, 0.05, 0.08), "listra")
    b.osso("mandibula", "cabeca", (0, y - 0.45, z - 0.5))
    b.caixa("mandibula", (0, y - 0.78, z - 0.6), (0.74, 0.72, 0.2), "claro")
    b.caixa("mandibula", (0, y - 0.76, z - 0.49), (0.42, 0.56, 0.05), "lingua")
    for sx in (1, -1):
        b.caixa("mandibula", (sx * 0.2, y - 1.08, z - 0.42), (0.1, 0.1, 0.22), "garra")
        b.caixa("mandibula", (sx * 0.32, y - 0.76, z - 0.45), (0.06, 0.4, 0.1), "garra")
    cauda(b, 2.25, 3.0, ((0.9, 0.5), (0.95, 0.45), (0.95, -0.15)), 0.4, "pelo", "listra")
    return b


# ------------------------------------------------------------------------------------------------ clipes
def clipes_urso_tigre(c):
    P = D._pernas
    on = lambda a, d=0.0: {"cauda": (4, a), "cauda2": (0, a * 0.8 + d), "cauda3": (-6, a * 0.7 - d)}
    c.clipe("idle", 60, {0: on(-14), 15: {"corpo": (0.8,), "cabeca": (3, 8), "mandibula": (3,), "root_z": 0.03, **on(4, 8)},
                         30: {**on(16)}, 45: {"corpo": (0.8,), "cabeca": (3, -8), "root_z": 0.03, **on(-4, -8)}, 60: on(-14)}, laco=True)
    c.clipe("walk", 32, {0: {**P(20, 1), "cabeca": (3, 0), "corpo": (0, 2, 1.5), **on(12)}, 8: {"root_z": 0.06, "cabeca": (-2,), **on(0, 8)},
                         16: {**P(20, -1), "cabeca": (3, 0), "corpo": (0, -2, -1.5), **on(-12)}, 24: {"root_z": 0.06, "cabeca": (-2,), **on(0, -8)},
                         32: {**P(20, 1), "cabeca": (3, 0), "corpo": (0, 2, 1.5), **on(12)}}, laco=True)
    abre = {"pata_fe": (32,), "pata_fd": (24,), "pata_te": (-30,), "pata_td": (-24,), "corpo": (-4,), "cabeca": (6,), "mandibula": (8,)}
    junta = {"pata_fe": (-34,), "pata_fd": (-26,), "pata_te": (34,), "pata_td": (28,), "corpo": (5,), "cabeca": (-4,), "mandibula": (14,)}
    c.clipe("run", 18, {0: {**abre, **on(6)}, 5: {"root_z": 0.24, "cauda": (-14,)}, 9: {**junta, **on(-6)}, 14: {"root_z": 0.18, "cauda": (-14,)},
                        18: {**abre, **on(6)}}, laco=True)
    # MORDIDA: recua a cabeça de boca aberta e fecha à frente
    c.clipe("attack", 26, {0: {}, 9: {"cabeca": (-24,), "mandibula": (38,), "root_y": 0.35, "corpo": (-3,), "pata_fe": (10,), "pata_fd": (10,)},
                           14: {"cabeca": (20,), "mandibula": (0,), "root_y": -0.75, "corpo": (5,), "pata_fe": (-24,), "pata_fd": (-18,), "pata_te": (16,), "pata_td": (16,)},
                           19: {"cabeca": (12, 14), "mandibula": (4,), "root_y": -0.45}, 26: {}}, impacto=14)
    # PATADA DUPLA: ergue a direita, rasga, e a esquerda vem em seguida (dois contatos)
    pe = {"pata_te": (10,), "pata_td": (10,)}
    c.clipe("patada", 40, {0: {}, 10: {"corpo": (-20, -10), "pata_fd": (-80, 0, -30), "pata_fe": (18,), "cabeca": (10, -8), "mandibula": (22,), **pe},
                           16: {"corpo": (6, 12), "pata_fd": (30, 0, 26), "pata_fe": (-10,), "cabeca": (0, 10), "mandibula": (10,), "root_y": -0.35},
                           23: {"corpo": (-18, 10), "pata_fe": (-80, 0, 30), "pata_fd": (18,), "cabeca": (10, 8), "mandibula": (22,), "root_y": -0.35, **pe},
                           29: {"corpo": (7, -12), "pata_fe": (30, 0, -26), "pata_fd": (-10,), "cabeca": (0, -10), "root_y": -0.6}, 40: {}}, impacto=16)
    # AGARRÃO: levanta nas patas de trás de braços abertos e se joga
    alto = {"corpo": (-44,), "pata_te": (44,), "pata_td": (44,), "cabeca": (32,)}
    c.clipe("agarrao", 44, {0: {}, 14: {**alto, "pata_fe": (-46, 0, 42), "pata_fd": (-46, 0, -42), "mandibula": (30,), "root_z": 0.1},
                            20: {**alto, "pata_fe": (-54, 0, 50), "pata_fd": (-54, 0, -50), "mandibula": (36,), "root_z": 0.1},
                            25: {"corpo": (4,), "pata_fe": (-40, 0, -16), "pata_fd": (-40, 0, 16), "cabeca": (14,), "mandibula": (6,), "root_y": -0.7},
                            34: {"corpo": (2,), "pata_fe": (-30, 0, -14), "pata_fd": (-30, 0, 14), "cabeca": (18, 10), "root_y": -0.5}, 44: {}}, impacto=25)
    # RUGIDO da fúria: enche o peito e ruge para cima tremendo a cabeça
    r = {"corpo": (-12,), "pata_te": (12,), "pata_td": (12,), "pata_fe": (-6, 0, 8), "pata_fd": (-6, 0, -8), "mandibula": (42,), "cauda": (-20,)}
    c.clipe("rugido", 52, {0: {}, 10: {"corpo": (6,), "cabeca": (20,), "root_z": -0.08}, 20: {**r, "cabeca": (-34, 6)}, 25: {**r, "cabeca": (-30, -6)},
                           30: {**r, "cabeca": (-34, 6)}, 35: {**r, "cabeca": (-30, -6)}, 40: {**r, "cabeca": (-32, 0)}, 52: {}}, impacto=20)
    c.clipe("damage", 12, {0: {}, 3: {"corpo": (-6, 5), "cabeca": (-16, 14), "mandibula": (20,), "root_y": 0.25}, 12: {}})
    cai = {"root": (0, 0, 88), "root_z": 1.2, "cabeca": (20,), "mandibula": (18,), "pata_fe": (-28,), "pata_te": (26,), "pata_fd": (-10,), "pata_td": (12,)}
    c.clipe("death", 44, {0: {}, 10: {"corpo": (-14,), "cabeca": (-30,), "mandibula": (36,), "pata_te": (14,), "pata_td": (14,)},
                          22: {"root": (0, 0, 30), "root_z": 0.3, "cabeca": (10,), "mandibula": (20,)}, 34: cai, 44: cai})


def esp_tigre_elefante():
    """Só no anime (ilha do Gaimon), sem nome. INTERPRETAÇÃO: corpo e tromba de elefante, listras, cara e cauda de tigre."""
    b = D.Bicho("tigre_elefante", 0.11)
    b.mat("pele", "#8d93a6", "pelo"); b.mat("escura", "#6d7288", "pelo"); b.mat("listra", "#22202b", "pelo"); b.mat("pelo", "#d9802c", "pelo")
    b.mat("claro", "#f0e2c4", "pelo"); b.mat("marfim", "#f3ead2"); b.mat("rosa", "#d79a9a"); b.mat("olho", "#ffcf3a"); b.mat("nariz", "#17151b")
    b.mat("boca", "#7d1f26")
    alt = 2.5
    b.osso("corpo", "root", (0, 1.1, 3.6))
    b.caixa("corpo", (0, 1.0, 3.75), (3.1, 3.0, 2.7), "pele")
    b.caixa("corpo", (0, -1.2, 3.95), (3.3, 2.0, 2.9), "pele")
    b.caixa("corpo", (0, -0.1, 2.4), (2.4, 4.0, 0.2), "escura")
    b.caixa("corpo", (0, -0.2, 5.38), (2.5, 3.9, 0.34), "pelo")            # manta de tigre no dorso
    b.caixa("corpo", (0, -0.9, 5.62), (1.7, 2.0, 0.24), "pelo")
    for sx in (1, -1):
        for k, d in enumerate((0.7, 1.1, 0.6, 0.95, 0.5)):
            b.caixa("corpo", (sx * (1.7 if k < 2 else 1.6), -1.85 + k * 0.86, 5.3 - d / 2), (0.14, 0.8, d), "pelo")
    for y, d, e in ((-1.85, 1.5, 0.24), (-1.15, 1.15, 0.22), (-0.35, 1.6, 0.24), (0.45, 1.2, 0.22), (1.2, 1.5, 0.24), (1.95, 1.0, 0.22)):
        b.caixa("corpo", (0, y, 5.58 if y > 0 else 5.6), (2.3, e, 0.08), "listra")
        meio = 1.68 if y < -0.2 else 1.58
        for sx in (1, -1):
            b.caixa("corpo", (sx * (meio + 0.12), y, 5.1 - d / 2), (0.06, e, d), "listra")
            b.caixa("corpo", (sx * meio, y + 0.14, 5.0 - d), (0.06, e * 0.9, d * 0.35), "listra")
    postos = {"pata_fe": (1.05, -1.6), "pata_fd": (-1.05, -1.6), "pata_te": (0.98, 1.85), "pata_td": (-0.98, 1.85)}
    for nome, (x, y) in postos.items():                                    # colunas de elefante, com unhas em arco
        b.osso(nome, "corpo", (x, y, alt))
        b.caixa(nome, (x, y, alt * 0.7), (1.16, 1.2, alt * 0.66), "pele")
        b.caixa(nome, (x, y, alt * 0.3), (1.04, 1.06, alt * 0.44), "pele")
        b.caixa(nome, (x, y, 0.2), (1.24, 1.3, 0.4), "escura")
        b.caixa(nome, (x, y, alt * 0.62), (1.2, 1.24, 0.16), "listra")
        b.caixa(nome, (x, y, alt * 0.46), (1.1, 1.12, 0.14), "listra")
        for k in (-1, 0, 1):
            b.caixa(nome, (x + k * 0.38, y - 0.68, 0.16), (0.26, 0.1, 0.26), "marfim")
    b.osso("cabeca", "corpo", (0, -2.1, 5.0))
    y, z = -2.95, 5.35
    b.caixa("cabeca", (0, y, z), (2.1, 1.7, 1.9), "pele")
    b.caixa("cabeca", (0, y - 0.05, z + 1.02), (1.7, 1.5, 0.3), "pelo")
    b.caixa("cabeca", (0, y - 0.05, z + 1.24), (1.1, 1.1, 0.2), "pelo")
    for k, w in ((0, 1.2), (1, 0.8), (2, 0.45)):
        b.caixa("cabeca", (0, y - 0.88, z + 0.98 - k * 0.24), (w, 0.08, 0.12), "listra")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.62, y - 0.87, z + 0.2), (0.46, 0.06, 0.32), "nariz")
        b.caixa("cabeca", (sx * 0.62, y - 0.91, z + 0.18), (0.32, 0.05, 0.2), "olho")
        b.caixa("cabeca", (sx * 0.57, y - 0.94, z + 0.18), (0.09, 0.04, 0.2), "nariz")
        b.caixa("cabeca", (sx * 0.68, y - 0.92, z + 0.42), (0.52, 0.12, 0.13), "listra")
        b.caixa("cabeca", (sx * 0.4, y - 0.93, z + 0.33), (0.2, 0.12, 0.13), "listra")
        b.caixa("cabeca", (sx * 0.84, y - 0.6, z - 0.45), (0.5, 0.7, 0.7), "claro")               # bochecha de tigre
        for k in range(2):
            b.caixa("cabeca", (sx * 1.09, y - 0.6, z - 0.3 - k * 0.28), (0.08, 0.55, 0.1), "listra")
        b.caixa("cabeca", (sx * 0.66, y - 1.05, z - 0.82), (0.26, 0.7, 0.28), "marfim")           # presas que curvam para cima
        b.caixa("cabeca", (sx * 0.72, y - 1.6, z - 0.76), (0.23, 0.6, 0.25), "marfim")
        b.caixa("cabeca", (sx * 0.74, y - 2.05, z - 0.55), (0.19, 0.45, 0.3), "marfim")
        b.caixa("cabeca", (sx * 0.74, y - 2.25, z - 0.26), (0.14, 0.22, 0.36), "marfim")
        lado = "e" if sx > 0 else "d"
        b.osso(f"orelha_{lado}", "cabeca", (sx * 1.02, y + 0.35, z + 0.55))
        b.caixa(f"orelha_{lado}", (sx * 1.72, y + 0.42, z + 0.1), (1.4, 0.2, 1.7), "pele")
        b.caixa(f"orelha_{lado}", (sx * 1.62, y + 0.42, z - 0.95), (1.0, 0.18, 0.5), "pele")
        b.caixa(f"orelha_{lado}", (sx * 1.66, y + 0.31, z + 0.02), (1.05, 0.06, 1.3), "rosa")
        b.caixa(f"orelha_{lado}", (sx * 1.72, y + 0.42, z + 0.98), (1.2, 0.24, 0.12), "listra")
    b.osso("mandibula", "cabeca", (0, y - 0.3, z - 0.8))
    b.caixa("mandibula", (0, y - 0.62, z - 1.02), (0.8, 0.9, 0.24), "claro")
    b.caixa("mandibula", (0, y - 0.6, z - 0.89), (0.6, 0.76, 0.05), "boca")
    pai, zz = "cabeca", z - 0.1
    for k, (c, e) in enumerate(((0.95, 0.78), (0.95, 0.66), (0.9, 0.55), (0.85, 0.46))):          # tromba em quatro gomos
        nome = "tromba" if k == 0 else f"tromba{k + 1}"
        yy = y - 1.05 - k * 0.1
        b.osso(nome, pai, (0, yy, zz))
        b.caixa(nome, (0, yy, zz - c / 2), (e, e, c + 0.06), "pele")
        for i in range(2):
            b.caixa(nome, (0, yy - 0.02, zz - c * (0.3 + 0.45 * i)), (e * 1.06, e * 1.06, 0.1), "listra" if i == 0 else "escura")
        zz -= c
        pai = nome
    b.caixa("tromba4", (0, y - 1.62, zz + 0.05), (0.3, 0.24, 0.18), "rosa")
    cauda(b, 2.5, 4.5, ((0.7, 0.7), (0.75, 0.75), (0.7, 0.2)), 0.4, "pelo", "listra")
    return b


def clipes_tigre_elefante(c):
    P = D._pernas
    tr = lambda a, g=0.0: {"tromba": (a * 0.6, g), "tromba2": (a, g), "tromba3": (a * 1.2, g), "tromba4": (a * 1.4, g)}
    ore = lambda a: {"orelha_e": (0, -a), "orelha_d": (0, a)}
    cd = lambda a: {"cauda": (0, a), "cauda2": (0, a), "cauda3": (0, a)}
    c.clipe("idle", 72, {0: {**tr(-6, 4), **ore(0), **cd(-10)}, 18: {**tr(4, -5), **ore(24), "root_z": 0.03, "cabeca": (2, 5), **cd(6)}, 36: {**tr(-10, -6), **ore(4), **cd(12)},
                         54: {**tr(2, 6), **ore(24), "root_z": 0.03, "cabeca": (2, -5), **cd(-4)}, 72: {**tr(-6, 4), **ore(0), **cd(-10)}}, laco=True)
    c.clipe("walk", 40, {0: {**P(17, 1), "corpo": (0, 1.5, 1.5), **tr(-8, 6), **ore(8), **cd(10)}, 10: {"root_z": 0.08, "cabeca": (3,), **tr(2)},
                         20: {**P(17, -1), "corpo": (0, -1.5, -1.5), **tr(-8, -6), **ore(16), **cd(-10)}, 30: {"root_z": 0.08, "cabeca": (3,), **tr(2)},
                         40: {**P(17, 1), "corpo": (0, 1.5, 1.5), **tr(-8, 6), **ore(8), **cd(10)}}, laco=True)
    corre = lambda f: {**P(28, f), "cabeca": (14,), "corpo": (3, 0, 1.5 * f), **tr(-34), **ore(40), **cd(8 * f), "mandibula": (12,)}
    c.clipe("run", 22, {0: corre(1), 6: {"root_z": 0.2, "cabeca": (18,), **tr(-40), **ore(46)}, 11: corre(-1), 17: {"root_z": 0.2, "cabeca": (18,), **tr(-40), **ore(46)}, 22: corre(1)}, laco=True)
    # PRESAS: abaixa a cabeça, enrola a tromba e raspa a pata; quem corre é o `run`
    c.clipe("presas", 26, {0: {}, 8: {"cabeca": (24,), "corpo": (4,), "pata_fd": (34,), "root_y": 0.4, **tr(-50), **ore(50)},
                           15: {"cabeca": (26,), "corpo": (4,), "pata_fd": (-22,), "root_y": 0.45, **tr(-50), **ore(54)},
                           20: {"cabeca": (24,), "corpo": (4,), "pata_fd": (34,), "root_y": 0.5, **tr(-50), **ore(50)}, 26: {"cabeca": (20,), **tr(-45), **ore(40), "root_y": 0.2}}, impacto=26)
    # TROMBA: varre de um lado ao outro, esticada
    est = {"tromba": (-34,), "tromba2": (-16,), "tromba3": (-10,), "tromba4": (-6,)}
    vira = lambda g: {k: (v[0], g * (0.6 + 0.15 * i)) for i, (k, v) in enumerate(est.items())}
    c.clipe("tromba", 34, {0: {}, 11: {"cabeca": (-4, 34), "corpo": (0, 10), **vira(30), **ore(20)}, 17: {"cabeca": (4, -10), "corpo": (0, -4), **vira(-14), **ore(44)},
                           22: {"cabeca": (2, -34), "corpo": (0, -10), **vira(-34)}, 34: {}}, impacto=17)
    # PISÃO: ergue as patas da frente e desaba
    alto = {"corpo": (-34,), "pata_te": (34,), "pata_td": (34,), "cabeca": (10,)}
    c.clipe("pisao", 44, {0: {}, 14: {**alto, "pata_fe": (-34,), "pata_fd": (-20,), **tr(-52), **ore(40), "mandibula": (26,), "root_z": 0.1},
                          20: {**alto, "corpo": (-38,), "pata_te": (38,), "pata_td": (38,), "pata_fe": (-44,), "pata_fd": (-30,), **tr(-60), **ore(56), "mandibula": (30,), "root_z": 0.15},
                          25: {"corpo": (5,), "cabeca": (12,), "root_z": -0.12, **tr(18), **ore(-6)}, 30: {"root_z": 0.05, **tr(-6)}, 44: {}}, impacto=25)
    c.clipe("attack", 34, {0: {}, 11: {"cabeca": (-4, 34), **vira(30)}, 17: {"cabeca": (4, -10), **vira(-14)}, 34: {}}, impacto=17)
    c.clipe("damage", 14, {0: {}, 4: {"cabeca": (-14, 10), "corpo": (-4,), **tr(-40, 14), **ore(46), "mandibula": (22,), "root_y": 0.2}, 14: {}})
    c.clipe("atordoado", 40, {0: {"cabeca": (22, 10), **tr(10, 10), **ore(-6)}, 20: {"cabeca": (24, -10), "corpo": (2, 0, 2), **tr(10, -10), **ore(-6)}, 40: {"cabeca": (22, 10), **tr(10, 10), **ore(-6)}}, laco=True)
    cai = {"root": (0, 0, 88), "root_z": 1.65, "cabeca": (18,), "mandibula": (20,), "pata_fe": (-18,), "pata_te": (16,), **tr(-20, 10)}
    c.clipe("death", 50, {0: {}, 12: {"corpo": (-10,), "cabeca": (-22,), **tr(-60), "mandibula": (30,), "pata_te": (10,), "pata_td": (10,)},
                          26: {"root": (0, 0, 28), "root_z": 0.4, "cabeca": (12,), **tr(-10)}, 40: cai, 50: cai})


def esp_tartaruga_vaca():
    """Só no anime ("giant cattle/tortoise hybrid"). INTERPRETAÇÃO: cabeça e úbere de vaca, manchas, casco alto com musgo e quatro patas de jabuti."""
    b = D.Bicho("tartaruga_vaca", 0.11)
    b.mat("couro", "#efe8dc", "manchas", "#2b2522"); b.mat("claro", "#f4eee2", "pelo"); b.mat("preto", "#2b2522", "pelo"); b.mat("casco", "#6b7a3c", "pelo", "#4c5a2a")
    b.mat("placa", "#8a9a4e", "pelo"); b.mat("borda", "#54452c", "pelo"); b.mat("musgo", "#3f7a35", "la"); b.mat("chifre", "#e8dcc0"); b.mat("ponta", "#4a3a2c")
    b.mat("rosa", "#e6a3a0"); b.mat("nariz", "#1b1614"); b.mat("olho", "#f7f3e6"); b.mat("escama", "#8b7a55", "escamas", "#6c5d3f"); b.mat("ferro", "#c9a23a")
    alt = 1.35
    b.osso("corpo", "root", (0, 0.2, 2.2))
    b.caixa("corpo", (0, 0.2, 1.75), (3.6, 5.2, 1.0), "couro")
    b.osso("casca", "corpo", (0, 0.3, 2.2))
    b.caixa("casca", (0, 0.35, 2.3), (4.7, 6.0, 0.55), "borda")
    for lar, com, zz, m in ((4.3, 5.5, 2.9, "casco"), (3.6, 4.6, 3.65, "casco"), (2.7, 3.5, 4.3, "casco"), (1.6, 2.2, 4.8, "casco")):
        b.caixa("casca", (0, 0.35, zz), (lar, com, 0.8), m)
    for ix in (-1, 0, 1):                                                 # placas em relevo: cada degrau com as suas
        b.caixa("casca", (ix * 0.78, 0.35, 4.76 if ix else 5.24), (0.62 if ix else 1.0, 1.2, 0.16), "placa")
    for sx in (1, -1):
        for k in range(4):
            b.caixa("casca", (sx * 2.17, -1.75 + k * 1.4, 2.95), (0.14, 1.0, 0.56), "placa")
        for k in range(3):
            b.caixa("casca", (sx * 1.82, -1.05 + k * 1.4, 3.7), (0.14, 1.0, 0.56), "placa")
        for k in range(5):                                                # espigões da borda
            b.caixa("casca", (sx * 2.45, -2.1 + k * 1.22, 2.3), (0.36, 0.42, 0.36), "chifre")
    for x, yy, zz, lx, ly in ((-1.1, 1.6, 4.1, 1.1, 0.9), (0.9, -0.9, 4.76, 0.9, 0.8), (1.6, 1.9, 3.36, 0.7, 1.0), (-1.7, -1.3, 3.36, 0.6, 0.9)):
        b.caixa("casca", (x, yy, zz + 0.03), (lx, ly, 0.16), "musgo")
        b.caixa("casca", (x + lx * 0.2, yy, zz + 0.2), (lx * 0.4, ly * 0.4, 0.2), "musgo")
    b.caixa("corpo", (0, 1.75, 1.12), (1.1, 1.0, 0.4), "rosa")            # úbere
    for sx in (1, -1):
        for sy in (1, -1):
            b.caixa("corpo", (sx * 0.32, 1.75 + sy * 0.28, 0.86), (0.16, 0.16, 0.24), "rosa")
    for nome, (x, y) in {"pata_fe": (1.55, -1.75), "pata_fd": (-1.55, -1.75), "pata_te": (1.5, 2.1), "pata_td": (-1.5, 2.1)}.items():
        b.osso(nome, "corpo", (x, y, alt + 0.2))
        b.caixa(nome, (x, y, 1.0), (1.05, 1.1, 1.1), "escama")
        b.caixa(nome, (x, y - 0.06, 0.28), (1.2, 1.3, 0.56), "escama")
        for k in (-1, 0, 1):
            b.caixa(nome, (x + k * 0.38, y - 0.76, 0.14), (0.24, 0.2, 0.26), "ponta")
    b.osso("pescoco", "corpo", (0, -2.35, 2.0))
    b.caixa("pescoco", (0, -2.8, 2.1), (1.2, 1.2, 1.1), "claro")
    b.osso("cabeca", "pescoco", (0, -3.25, 2.4))
    y, z = -3.75, 2.75
    b.caixa("cabeca", (0, y, z), (1.45, 1.2, 1.35), "claro")
    b.caixa("cabeca", (0.42, y - 0.02, z + 0.1), (0.66, 1.24, 1.2), "preto")
    b.caixa("cabeca", (0, y - 0.8, z - 0.3), (1.15, 0.6, 0.62), "rosa")
    b.caixa("cabeca", (0, y - 0.1, z + 0.72), (0.6, 0.7, 0.2), "preto")
    b.caixa("cabeca", (0, y - 1.12, z - 0.5), (0.5, 0.1, 0.1), "ferro")   # argola do focinho
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.28, y - 1.11, z - 0.2), (0.18, 0.05, 0.18), "nariz")
        b.caixa("cabeca", (sx * 0.42, y - 0.63, z + 0.2), (0.34, 0.05, 0.28), "olho")
        b.caixa("cabeca", (sx * 0.38, y - 0.66, z + 0.18), (0.14, 0.05, 0.2), "nariz")
        b.caixa("cabeca", (sx * 0.44, y - 0.66, z + 0.39), (0.46, 0.12, 0.12), "nariz")
        b.caixa("cabeca", (sx * 0.98, y + 0.2, z + 0.28), (0.6, 0.18, 0.3), "claro" if sx < 0 else "preto")
        b.caixa("cabeca", (sx * 0.78, y - 0.05, z + 0.78), (0.5, 0.36, 0.36), "chifre")
        b.caixa("cabeca", (sx * 1.1, y - 0.25, z + 0.98), (0.34, 0.5, 0.34), "chifre")
        b.caixa("cabeca", (sx * 1.16, y - 0.66, z + 1.08), (0.26, 0.5, 0.28), "chifre")
        b.caixa("cabeca", (sx * 1.14, y - 1.02, z + 1.18), (0.18, 0.34, 0.2), "ponta")
    b.osso("mandibula", "cabeca", (0, y - 0.35, z - 0.55))
    b.caixa("mandibula", (0, y - 0.72, z - 0.7), (0.95, 0.75, 0.22), "claro")
    cauda(b, 2.85, 1.9, ((0.6, 0.35), (0.6, 0.45), (0.5, 0.2)), 0.28, "claro", "preto")
    return b


def clipes_tartaruga_vaca(c):
    P = D._pernas
    cd = lambda a: {"cauda": (0, a), "cauda2": (0, a), "cauda3": (0, a)}
    c.clipe("idle", 72, {0: cd(-20), 18: {"pescoco": (4,), "cabeca": (6, 6), "mandibula": (8,), "casca": (0, 0, 0.6), **cd(10)}, 28: {"cabeca": (6, 6), "mandibula": (0,)},
                         36: {"root_z": 0.03, "mandibula": (8,), **cd(20)}, 54: {"pescoco": (4,), "cabeca": (6, -6), "casca": (0, 0, -0.6), **cd(-6)}, 72: cd(-20)}, laco=True)
    c.clipe("walk", 44, {0: {**P(18, 1), "corpo": (0, 2, 2), "pescoco": (-4,), **cd(14)}, 11: {"root_z": 0.06, "pescoco": (6,)}, 22: {**P(18, -1), "corpo": (0, -2, -2), "pescoco": (-4,), **cd(-14)},
                         33: {"root_z": 0.06, "pescoco": (6,)}, 44: {**P(18, 1), "corpo": (0, 2, 2), "pescoco": (-4,), **cd(14)}}, laco=True)
    c.clipe("run", 20, {0: {**P(32, 1), "pescoco": (12,), "cabeca": (16,), "corpo": (2, 0, 2)}, 5: {"root_z": 0.16, "pescoco": (12,), "cabeca": (18,)},
                        10: {**P(32, -1), "pescoco": (12,), "cabeca": (16,), "corpo": (2, 0, -2)}, 15: {"root_z": 0.16, "pescoco": (12,), "cabeca": (18,)},
                        20: {**P(32, 1), "pescoco": (12,), "cabeca": (16,), "corpo": (2, 0, 2)}}, laco=True)
    c.clipe("chifres", 28, {0: {}, 8: {"pescoco": (16,), "cabeca": (24,), "pata_fd": (36,), "root_y": 0.35}, 15: {"pescoco": (18,), "cabeca": (26,), "pata_fd": (-20,), "root_y": 0.4},
                            21: {"pescoco": (16,), "cabeca": (24,), "pata_fd": (36,), "root_y": 0.45}, 28: {"pescoco": (14,), "cabeca": (20,), "root_y": 0.2}}, impacto=28)
    c.clipe("attack", 26, {0: {}, 9: {"pescoco": (20,), "cabeca": (18,)}, 14: {"pescoco": (-24,), "cabeca": (-20,), "corpo": (-3,)}, 26: {}}, impacto=14)
    # CASCO: recolhe cabeça, cauda e patas (encolhem para dentro da borda) e assenta no chão
    fe = {"root_z": -1.25, "pescoco@": (0, 2.9, 0.5), "pata_fe@": (-0.35, 0.3, 1.6), "pata_fd@": (0.35, 0.3, 1.6), "pata_te@": (-0.35, -0.3, 1.6), "pata_td@": (0.35, -0.3, 1.6),
          "cauda@": (0, -2.2, 0.6)}
    c.clipe("casco", 40, {0: {}, 8: fe, 18: {**fe, "root": (0, 0, 2)}, 28: {**fe, "root": (0, 0, -2)}, 40: fe})
    g = {k: v for k, v in fe.items()}
    c.clipe("giro", 48, {0: g, 10: {**g, "root": (0, -14)}, 16: {**g, "root": (0, 90)}, 21: {**g, "root": (0, 180)}, 26: {**g, "root": (0, 270)}, 31: {**g, "root": (0, 360)}, 38: {**g, "root": (0, 372)}, 48: {"root": (0, 360)}}, impacto=18)
    # QUEDA DO CASCO: agacha, salta e desaba de barriga
    c.clipe("queda", 46, {0: {}, 9: {"root_z": -0.5, "pata_fe": (24,), "pata_fd": (24,), "pata_te": (-24,), "pata_td": (-24,), "pescoco": (14,)},
                          16: {"root_z": 2.6, "corpo": (-10,), "pata_fe": (-34,), "pata_fd": (-34,), "pata_te": (34,), "pata_td": (34,), "pescoco": (-20,), "mandibula": (24,)},
                          21: {"root_z": 3.4, **{k: v for k, v in fe.items() if k != "root_z"}}, 27: {**fe}, 33: {**fe, "root_z": -0.85}, 46: {}}, impacto=27)
    c.clipe("damage", 14, {0: {}, 4: {"pescoco": (-16, 12), "cabeca": (-14,), "mandibula": (24,), "root_y": 0.15}, 14: {}})
    c.clipe("atordoado", 40, {0: {"pescoco": (18, 12), "cabeca": (10, 8)}, 20: {"pescoco": (20, -12), "cabeca": (10, -8), "corpo": (0, 0, 2)}, 40: {"pescoco": (18, 12), "cabeca": (10, 8)}}, laco=True)
    cai = {"root": (0, 0, 178), "root_z": 5.3, "pescoco": (-30,), "mandibula": (20,), "pata_fe": (20, 0, 10), "pata_te": (-16,), "pata_fd": (-10,), "pata_td": (14,)}
    c.clipe("death", 54, {0: {}, 12: {"pescoco": (-24,), "mandibula": (30,), "root_z": 0.1}, 26: {"root": (0, 0, 80), "root_z": 2.6}, 40: cai, 47: {**cai, "root": (0, 0, 172)}, 54: cai})


FERAS = {"urso_tigre": (esp_urso_tigre, clipes_urso_tigre, 5.0), "tigre_elefante": (esp_tigre_elefante, clipes_tigre_elefante, 7.0),
         "tartaruga_vaca": (esp_tartaruga_vaca, clipes_tartaruga_vaca, 6.0)}


# ------------------------------------------------------------------------------------------------ prancha
PARADAS = [("frente", None, 0, (0, -1, 0.12)), ("lado", None, 0, (1, 0, 0.1)), ("costas", None, 0, (0.45, 1, 0.3)), ("andar", "walk", 0, (1, -0.8, 0.3))]
GOLPES = {"urso_tigre": [("corrida", "run", 9), ("mordida", "attack", 9), ("patada", "patada", 10), ("agarrao", "agarrao", 20), ("rugido", "rugido", 20), ("queda", "death", 44)],
          "tigre_elefante": [("corrida", "run", 0), ("presas", "presas", 8), ("tromba", "tromba", 11), ("tromba2", "tromba", 20), ("pisao", "pisao", 20), ("queda", "death", 50)],
          "tartaruga_vaca": [("corrida", "run", 0), ("chifres", "chifres", 8), ("casco", "casco", 40), ("giro", "giro", 13), ("salto", "queda", 16), ("queda", "death", 54)]}


def prancha(rig, id_, alt, tmp):
    """As poses, cinco por linha, + a figura de 2,05 m do jogador na primeira linha, em Cycles na CPU."""
    cena = bpy.context.scene
    cena.render.engine = "CYCLES"
    cena.cycles.device = "CPU"
    cena.cycles.samples = 12
    cena.view_settings.view_transform = "Standard"
    cena.render.resolution_x, cena.render.resolution_y = 380, 330
    cena.world = bpy.data.worlds.new("mundo")
    cena.world.use_nodes = True
    f = next(n for n in cena.world.node_tree.nodes if n.type == "BACKGROUND")
    f.inputs["Color"].default_value = (0.75, 0.82, 0.9, 1)
    f.inputs["Strength"].default_value = 0.8
    sol = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN"))
    sol.data.energy = 3.2
    sol.rotation_euler = (0.8, 0.3, 0.6)
    bpy.context.collection.objects.link(sol)
    jog = D.Bicho("jogador", 0.05)
    jog.mat("c", "#3b6fb0")
    jog.osso("corpo", "root", (0, 0, 1))
    jog.caixa("corpo", (2.3, -3.2, 0.77), (0.5, 0.3, 1.54), "c")
    jog.caixa("corpo", (2.3, -3.2, 1.79), (0.5, 0.5, 0.5), "c")
    jog.montar()
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.type = "ORTHO"
    bpy.context.collection.objects.link(cam)
    cena.camera = cam
    alvo = Vector((0, 0, alt * 0.48))
    import numpy as np
    quadros = []
    for nome, clipe, q, direcao in PARADAS + [(*g, (0.9, -1, 0.25)) for g in GOLPES[id_]]:
        rig.animation_data.action = bpy.data.actions[clipe] if clipe else None
        if not clipe:
            for pb in rig.pose.bones:
                pb.rotation_quaternion = (1, 0, 0, 0)
                pb.location = (0, 0, 0)
        cena.frame_set(q)
        cam.data.ortho_scale = alt * 2.4
        cam.location = alvo + Vector(direcao).normalized() * 40
        cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
        cena.render.filepath = os.path.join(tmp, f"{id_}_{nome}.png")
        bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(cena.render.filepath)
        quadros.append(np.array(im.pixels[:]).reshape(im.size[1], im.size[0], 4))
        os.remove(cena.render.filepath)
    while len(quadros) % 5:                                         # linhas de cinco; o que falta fica vazio
        quadros.append(np.ones_like(quadros[0]))
    m = np.vstack([np.hstack(quadros[k:k + 5]) for k in range(len(quadros) - 5, -1, -5)])
    o = bpy.data.images.new("prancha", m.shape[1], m.shape[0])
    o.pixels = m.ravel()
    o.filepath_raw = os.path.join(PROVAS, f"fera_{id_}_prancha.png")
    o.file_format = "PNG"
    o.save()


ENTERRA = ()                                                       # clipes que entram no chão de propósito (escorpião)
ASSENTA = False                                                    # lote 5 em diante: nenhum quadro entra no chão


def assentar(rig, corpo, folga=0.02):
    """Quadro a quadro, ergue a raiz o quanto o ponto mais baixo da malha passou do chão. Não abaixa quem está no ar."""
    raiz = rig.pose.bones["root"]
    for acao in list(bpy.data.actions):
        if acao.name in ENTERRA:
            continue
        rig.animation_data.action = acao
        if getattr(acao, "slots", None):
            rig.animation_data.action_slot = acao.slots[0]
        novos = []
        for q in range(int(acao.frame_range[0]), int(acao.frame_range[1]) + 1):
            bpy.context.scene.frame_set(q)
            e = corpo.evaluated_get(bpy.context.evaluated_depsgraph_get())
            malha = e.to_mesh()
            baixo = min((e.matrix_world @ v.co).z for v in malha.vertices)
            e.to_mesh_clear()
            novos.append((q, raiz.location.copy(), max(0.0, -baixo - folga)))
        for q, loc, sobe in novos:
            raiz.location = (loc[0], loc[1] + sobe, loc[2])
            raiz.keyframe_insert("location", frame=q)
    rig.animation_data.action = None


def exportar_peca(b):
    """Peça de cenário parada: malha sem esqueleto, em `mapas/modelos/<id>.glb`."""
    rig, corpo = separar_planos(b).montar()
    corpo.parent = None
    corpo.modifiers.clear()
    corpo.vertex_groups.clear()
    bpy.data.objects.remove(rig)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PASTA, b.id + ".blend"), compress=True)
    bpy.ops.object.select_all(action="DESELECT")
    corpo.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(D.PASTA_GLB, b.id + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_animations=False)
    print("OK", b.id, len(b.caixas), "caixas", tuple(round(v, 2) for v in corpo.dimensions))


def principal():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    so = next((a.split("=", 1)[1].split(",") for a in args if a.startswith("--so=")), None)
    os.makedirs(PASTA, exist_ok=True)
    arq = os.path.join(PASTA, "manifesto.json")
    manifesto = json.load(open(arq)) if os.path.exists(arq) else {}
    for id_, (corpo_f, clipes_f, alt) in FERAS.items():
        if so and id_ not in so:
            continue
        D.limpar()
        b = corpo_f()
        topo = max(c[1][2] + c[2][2] / 2 for c in b.caixas)
        k = alt / topo                                              # altura final em metros, no próprio arquivo
        b.ossos = {n: (p, tuple(v * k for v in h)) for n, (p, h) in b.ossos.items()}
        b.caixas = [(o, tuple(v * k for v in c), tuple(v * k for v in t), m) for o, c, t, m in b.caixas]
        rig, corpo = b.montar()
        c = D.Clipes(rig)
        clipes_f(c)
        if ASSENTA:
            assentar(rig, corpo)
        bpy.context.scene.render.fps = D.FPS
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PASTA, f"{id_}.blend"), compress=True)
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        corpo.select_set(True)
        destino = os.path.join(D.PASTA_GLB, f"fera_{id_}.glb")
        bpy.ops.export_scene.gltf(filepath=destino, export_format="GLB", use_selection=True, export_animations=True, export_animation_mode="ACTIONS",
                                  export_skins=True, export_yup=True, export_force_sampling=True, export_frame_range=False)
        manifesto[id_] = {"glb": os.path.relpath(destino, D.RAIZ), "caixas": len(b.caixas), "altura": alt, "clipes": c.manifesto}
        print(f"OK {id_} {len(b.caixas)} caixas, {len(corpo.data.polygons) * 2} triângulos, topo {topo:.2f} -> {alt} m")
        if "--previa" in args:
            prancha(rig, id_, alt, bpy.app.tempdir)
    json.dump(manifesto, open(arq, "w"), indent=2, ensure_ascii=False)


if __name__ == "__main__":
    principal()
