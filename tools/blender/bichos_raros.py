# -*- coding: utf-8 -*-
"""
BICHOS SOLTOS DO MAPA (spawn_natural.json) que nasciam em caixa branca (23/12/2026). Saída: mapas/modelos/pi_<id>_ref.glb

    blender -b --python tools/blender/bichos_raros.py -- [--so=komachiyo,bananawani]

Usa o molde de `animais_dawn.py` (caixas, azulejo 16x16, esqueleto) sem alterá-lo. Quem os executa é o `PersonagemMinePiece`, que toca clipe pelo NOME e
não exige esqueleto humano; por isso cada bicho traz os nomes que ele pede (idle, walk, sprint, punch_right, punch_left, kick_right, damage, death), com o
contato aos 0,2 s, e olha para −Z como os outros pi_*. Joelho e cotovelo saem no jogo dos ossos pata_*, perna_*, braco_*, asa_* (src/anim/articulacoes.gd).
Altura final em metros = a da ficha.

Aparência. Conferido em texto (https://wikipedia2006.classicistranieri.com/en/l/i/s/List_of_One_Piece_animals_626a.html e buscas de 23/12/2026):
 bananawani     crocodilo gigante com um calombo em forma de banana na cabeça.
 hiking_bear    urso branco gigante de Drum, em pé, alpinista. De memória: chapéu, mochila com manta enrolada e cajado.
 kungfu_jugon   dugongo de Alabasta que luta artes marciais. De memória: casco nas costas, faixa na testa e cinto.
 island_whale   https://daddyjim.com/one-piece/character/Laboon: pele preta (azul no anime), barbatana curta, cauda de baleia. Aqui sem as cicatrizes e a pintura, que são do
                Laboon. `cg_laboon.glb` (Cabo Gêmeo) é ele, peça de cenário sem ossos: não serve de corpo que anda.
 komachiyo      https://daddyjim.com/one-piece/character/Komachiyo: komainu de quatro patas, mistura de leão, cachorro e porco, tufos em forma de chama, duas presas curtas.
 fighting_fish  peixe preto grande com cabeça de touro, presas e olhos vermelhos e amarelos (busca, onepiece.fandom.com).
 super_penguin  só o nome e o papel (o Camel do Kuzan). Desenho de memória: pinguim enorme.
Cores e proporções sem fonte são interpretação nossa. Peixe e baleia nascem apoiados na barriga: o spawn do jogo é só em terra.
"""
import json
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402

PASTA = os.path.join(D.RAIZ, "art_src", "blender", "bichos_raros")
D.PASTA_TEX_PROV = os.path.join(PASTA, "azulejos")
D.PASTA_TEX_CODEX = os.path.join(D.RAIZ, "assets", "textures", "bichos_raros")
LADOS = ((1, "e"), (-1, "d"))


def olho(b, x, y, z, t, cor="olho", pup="preto"):
    """Olho no lado da frente: órbita, íris e pupila. `t`: largura."""
    s = 1 if x > 0 else -1
    b.caixa("cabeca", (x, y, z), (t * 1.3, t * 0.3, t * 1.15), pup)
    b.caixa("cabeca", (x, y - t * 0.16, z), (t, t * 0.2, t * 0.85), cor)
    b.caixa("cabeca", (x - s * t * 0.1, y - t * 0.27, z), (t * 0.42, t * 0.12, t * 0.7), pup)


def rabo(b, pontos, larg, mat, enfeite=None):
    """Cauda em gomos (cauda, cauda2…), de trás para a ponta. `pontos`: (y, z); `larg`: espessura de cada gomo."""
    pai = "corpo"
    for k, (p, n) in enumerate(zip(pontos, pontos[1:])):
        nome = "cauda" + ("" if k == 0 else str(k + 1))
        b.osso(nome, pai, (0, p[0], p[1]))
        for i in range(2):
            f = (i + 0.5) / 2
            e = larg[k] + (larg[min(k + 1, len(larg) - 1)] - larg[k]) * f
            b.caixa(nome, (0, p[0] + (n[0] - p[0]) * f, p[1] + (n[1] - p[1]) * f), (e, (n[0] - p[0]) / 2 + 0.06, e * 0.8), mat)
            if enfeite:
                enfeite(b, nome, p[0] + (n[0] - p[0]) * f, p[1] + (n[1] - p[1]) * f + e * 0.4, e)
        pai = nome


def quatro(b, postos, alt, esp, mat, pe, unha, z0=0.0):
    for nome, (x, y) in postos.items():
        b.osso(nome, "corpo", (x, y, alt))
        b.caixa(nome, (x, y, alt * 0.74), (esp * 1.15, esp * 1.2, alt * 0.6), mat)
        b.caixa(nome, (x, y, alt * 0.30), (esp * 0.9, esp * 0.9, alt * 0.52), mat)
        b.caixa(nome, (x, y - esp * 0.2, alt * 0.09), (esp * 1.15, esp * 1.45, alt * 0.18), pe)
        for k in (-1, 0, 1):
            b.caixa(nome, (x + k * esp * 0.36, y - esp * 1.0, alt * 0.06), (esp * 0.2, esp * 0.3, alt * 0.1), unha)


# ------------------------------------------------------------------------------------------------ corpos
def bananawani():
    b = D.Bicho("bananawani", 0.07)
    b.mat("couro", "#5c8f48", "escamas", "#416c35"); b.mat("dorso", "#3f6a38", "escamas", "#2d4f2a"); b.mat("barriga", "#dcd79c", "listras", "#c2bb7c")
    b.mat("banana", "#f6cf33", "liso"); b.mat("banana_escura", "#cf9f1c", "liso"); b.mat("ponta", "#5b4522"); b.mat("dente", "#f7f2df"); b.mat("olho", "#f4c93a")
    b.mat("preto", "#15120f"); b.mat("boca", "#a03a42")
    b.osso("corpo", "root", (0, 0, 0.95))
    b.caixa("corpo", (0, 0, 1.0), (1.75, 3.0, 0.86), "couro")
    b.caixa("corpo", (0, 0.1, 0.55), (1.5, 2.9, 0.16), "barriga")
    b.caixa("corpo", (0, 0, 1.46), (1.2, 2.8, 0.12), "dorso")
    for k in range(5):
        for x in (-0.42, 0, 0.42):
            b.caixa("corpo", (x, -1.1 + k * 0.56, 1.58), (0.16, 0.26, 0.2), "dorso")
    quatro(b, {"pata_fe": (0.98, -1.1), "pata_fd": (-0.98, -1.1), "pata_te": (0.98, 1.05), "pata_td": (-0.98, 1.05)}, 0.85, 0.46, "couro", "dorso", "dente")
    b.osso("cabeca", "corpo", (0, -1.45, 1.15))
    b.caixa("cabeca", (0, -1.85, 1.2), (1.36, 0.95, 0.66), "couro")
    b.caixa("cabeca", (0, -2.95, 1.12), (0.98, 1.4, 0.36), "couro")
    b.caixa("cabeca", (0, -3.5, 1.33), (0.6, 0.3, 0.12), "dorso")
    b.caixa("cabeca", (0, -2.9, 0.93), (0.86, 1.36, 0.05), "boca")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.18, -3.64, 1.36), (0.1, 0.05, 0.08), "preto")
        b.caixa("cabeca", (s * 0.48, -2.1, 1.58), (0.36, 0.4, 0.3), "couro")
        olho(b, s * 0.48, -2.31, 1.6, 0.2)
        b.caixa("cabeca", (s * 0.46, -2.32, 1.76), (0.4, 0.14, 0.1), "dorso")
        for k in range(5):
            b.caixa("cabeca", (s * 0.44, -3.5 + k * 0.28, 0.86), (0.09, 0.12, 0.2), "dente")
    b.osso("mandibula", "cabeca", (0, -1.7, 0.95))
    b.caixa("mandibula", (0, -2.7, 0.76), (0.86, 1.7, 0.2), "barriga")
    for s in (1, -1):
        for k in range(4):
            b.caixa("mandibula", (s * 0.36, -3.36 + k * 0.28, 0.92), (0.08, 0.1, 0.16), "dente")
    for k, (y, z, e) in enumerate(((-1.62, 1.66, 0.52), (-1.5, 1.98, 0.56), (-1.24, 2.28, 0.54), (-0.86, 2.5, 0.46), (-0.44, 2.58, 0.34))):      # a banana, curva para trás
        b.caixa("cabeca", (0, y, z), (e, e, 0.42), "banana")
        for s in (1, -1):
            b.caixa("cabeca", (s * e * 0.5, y, z), (0.05, e * 0.3, 0.42), "banana_escura")
    b.caixa("cabeca", (0, -0.2, 2.6), (0.2, 0.22, 0.2), "ponta")
    rabo(b, [(1.45, 1.05), (2.4, 0.95), (3.3, 0.8), (4.1, 0.66)], [1.15, 0.86, 0.56, 0.3], "couro",
         lambda b, n, y, z, e: b.caixa(n, (0, y, z + 0.1), (0.16, 0.26, 0.24), "dorso"))
    return b


def komachiyo():
    b = D.Bicho("komachiyo", 0.08)
    b.mat("pelo", "#f1e6d2", "pelo"); b.mat("chama", "#e98a4a", "pelo", "#c96a30"); b.mat("chama_clara", "#f6b872", "pelo"); b.mat("focinho", "#f0b9a6"); b.mat("preto", "#1d1716")
    b.mat("olho", "#fff6e0"); b.mat("dente", "#fbf6e6"); b.mat("pata", "#d9c8ac", "pelo"); b.mat("boca", "#93333c"); b.mat("coleira", "#b8323a"); b.mat("guizo", "#e8b43a")
    b.osso("corpo", "root", (0, 0, 1.75))
    b.caixa("corpo", (0, 0.35, 1.8), (1.7, 2.5, 1.35), "pelo")
    b.caixa("corpo", (0, -0.85, 1.95), (1.95, 1.0, 1.6), "pelo")
    quatro(b, {"pata_fe": (0.68, -0.85), "pata_fd": (-0.68, -0.85), "pata_te": (0.62, 1.2), "pata_td": (-0.62, 1.2)}, 1.3, 0.56, "pelo", "pata", "preto")
    for nome, x, y in (("pata_fe", 0.68, -0.85), ("pata_fd", -0.68, -0.85), ("pata_te", 0.62, 1.2), ("pata_td", -0.62, 1.2)):
        for k, dz in enumerate((0.0, 0.2, 0.4)):                                       # tufo de chama atrás da canela
            b.caixa(nome, (x, y + 0.36 + k * 0.06, 0.42 + dz), (0.3 - k * 0.06, 0.2, 0.24), "chama" if k % 2 == 0 else "chama_clara")
    for k in range(4):                                                               # crina no dorso
        b.caixa("corpo", (0, -0.4 + k * 0.5, 2.62 + 0.06 * (k % 2)), (0.6 - k * 0.08, 0.36, 0.34), "chama" if k % 2 else "chama_clara")
        b.caixa("corpo", (0, -0.26 + k * 0.5, 2.86), (0.3, 0.2, 0.26), "chama")
    b.osso("cabeca", "corpo", (0, -1.2, 2.3))
    y, z = -1.75, 2.55
    b.caixa("cabeca", (0, y, z), (1.5, 1.1, 1.25), "pelo")
    b.caixa("cabeca", (0, y - 0.72, z - 0.22), (0.95, 0.46, 0.55), "pelo")
    b.caixa("cabeca", (0, y - 0.98, z - 0.1), (0.56, 0.14, 0.36), "focinho")             # focinho de porco
    b.caixa("cabeca", (0, y - 0.7, z - 0.51), (0.8, 0.44, 0.05), "boca")
    for a in range(12):                                                              # juba em chamas à volta do rosto
        t = math.radians(a * 30 + 15)
        x, dz = math.cos(t), math.sin(t)
        b.caixa("cabeca", (x * 0.95, y + 0.3, z + dz * 0.86), (0.52, 0.5, 0.52), "chama" if a % 2 else "chama_clara")
        b.caixa("cabeca", (x * 1.24, y + 0.42 + (a % 2) * 0.1, z + 0.1 + dz * 1.1), (0.28, 0.32, 0.36), "chama_clara" if a % 2 else "chama")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.13, y - 1.06, z - 0.1), (0.1, 0.05, 0.16), "preto")
        olho(b, s * 0.42, y - 0.56, z + 0.18, 0.24)
        b.caixa("cabeca", (s * 0.46, y - 0.6, z + 0.42), (0.44, 0.14, 0.16), "chama")
        b.caixa("cabeca", (s * 0.6, y - 0.62, z + 0.54), (0.2, 0.14, 0.16), "chama")
        b.caixa("cabeca", (s * 0.62, y + 0.05, z + 0.78), (0.4, 0.24, 0.42), "pelo")
        b.caixa("cabeca", (s * 0.62, y - 0.08, z + 0.76), (0.22, 0.05, 0.24), "focinho")
    b.osso("mandibula", "cabeca", (0, y - 0.45, z - 0.55))
    b.caixa("mandibula", (0, y - 0.68, z - 0.64), (0.84, 0.5, 0.2), "pelo")
    for s in (1, -1):
        b.caixa("mandibula", (s * 0.34, y - 0.94, z - 0.42), (0.16, 0.14, 0.32), "dente")       # presas curtas, para cima
    b.caixa("corpo", (0, -1.2, 1.5), (1.3, 0.5, 0.2), "coleira")
    b.caixa("corpo", (0, -1.5, 1.4), (0.32, 0.26, 0.32), "guizo")
    b.osso("cauda", "corpo", (0, 1.55, 2.2))                                              # cauda grande em chama, onde cabe gente
    for k, (yy, zz, e) in enumerate(((1.75, 2.4, 0.7), (2.0, 2.75, 1.0), (2.2, 3.2, 1.15))):
        b.caixa("cauda", (0, yy, zz), (e, 0.7, 0.62), "chama" if k % 2 else "chama_clara")
        for s in (1, -1):
            b.caixa("cauda", (s * e * 0.52, yy + 0.05, zz + 0.2), (0.3, 0.46, 0.5), "chama_clara" if k % 2 else "chama")
    b.osso("cauda2", "cauda", (0, 2.25, 3.4))
    for x, zz, e in ((0, 3.72, 0.74), (0, 4.1, 0.42), (0.42, 3.75, 0.34), (-0.42, 3.75, 0.34)):
        b.caixa("cauda2", (x, 2.25, zz), (e, 0.5, 0.5), "chama")
    return b


def hiking_bear():
    b = D.Bicho("hiking_bear", 0.07)
    b.mat("pelo", "#f3f1ec", "pelo"); b.mat("focinho", "#ddd6c8"); b.mat("preto", "#1c1a1c"); b.mat("olho", "#fffdf4"); b.mat("mochila", "#a5562c", "liso"); b.mat("bolso", "#c9793f")
    b.mat("tira", "#5b3820"); b.mat("manta", "#3f6fae", "listras", "#e8e2d0"); b.mat("chapeu", "#6d8a4a"); b.mat("fita", "#c23a34"); b.mat("pau", "#8b6236"); b.mat("lenco", "#c23a34")
    b.osso("corpo", "root", (0, 0, 1.1))
    b.caixa("corpo", (0, 0, 1.2), (1.36, 1.05, 0.7), "pelo"); b.caixa("corpo", (0, 0, 1.75), (1.5, 1.15, 0.75), "pelo"); b.caixa("corpo", (0, 0, 2.2), (1.25, 0.95, 0.4), "pelo")
    b.caixa("corpo", (0, -0.56, 1.5), (0.95, 0.08, 1.0), "focinho")
    b.caixa("corpo", (0, -0.06, 2.36), (0.95, 0.86, 0.2), "lenco"); b.caixa("corpo", (0, -0.58, 2.2), (0.34, 0.14, 0.34), "lenco")
    b.caixa("corpo", (0, 0.86, 1.7), (1.15, 0.62, 1.15), "mochila"); b.caixa("corpo", (0, 0.86, 2.42), (1.5, 0.5, 0.44), "manta"); b.caixa("corpo", (0, 1.2, 1.5), (0.7, 0.2, 0.55), "bolso")
    b.caixa("corpo", (0, 0.86, 2.22), (1.2, 0.66, 0.12), "tira")
    for s, l in LADOS:
        b.caixa("corpo", (s * 0.42, -0.59, 1.85), (0.16, 0.06, 0.9), "tira"); b.caixa("corpo", (s * 0.42, 0.1, 2.38), (0.18, 1.3, 0.1), "tira")
        b.caixa("corpo", (s * 0.5, 0.86, 2.42), (0.1, 0.54, 0.48), "tira")
        b.osso("perna_" + l, "corpo", (s * 0.38, 0, 1.0))
        b.caixa("perna_" + l, (s * 0.38, 0, 0.62), (0.62, 0.7, 0.8), "pelo"); b.caixa("perna_" + l, (s * 0.38, -0.12, 0.12), (0.66, 0.95, 0.24), "pelo")
        b.osso("braco_" + l, "corpo", (s * 0.78, 0, 2.15))
        b.caixa("braco_" + l, (s * 0.98, 0, 1.92), (0.5, 0.56, 0.68), "pelo"); b.caixa("braco_" + l, (s * 1.0, 0, 1.38), (0.44, 0.5, 0.6), "pelo")
        b.caixa("braco_" + l, (s * 1.0, -0.04, 1.02), (0.5, 0.56, 0.32), "pelo")
        for k in (-1, 0, 1):
            b.caixa("perna_" + l, (s * 0.38 + k * 0.2, -0.62, 0.08), (0.1, 0.12, 0.12), "preto"); b.caixa("braco_" + l, (s * 1.0 + k * 0.14, -0.3, 0.9), (0.08, 0.1, 0.16), "preto")
    b.caixa("braco_d", (-1.0, -0.42, 1.2), (0.13, 0.13, 2.4), "pau"); b.caixa("braco_d", (-1.0, -0.42, 2.3), (0.2, 0.2, 0.14), "tira")            # cajado
    b.osso("cabeca", "corpo", (0, -0.05, 2.42))
    b.caixa("cabeca", (0, -0.12, 2.86), (1.02, 0.92, 0.84), "pelo"); b.caixa("cabeca", (0, -0.72, 2.7), (0.54, 0.4, 0.38), "focinho"); b.caixa("cabeca", (0, -0.94, 2.83), (0.26, 0.1, 0.15), "preto")
    b.caixa("cabeca", (0, -0.93, 2.6), (0.24, 0.04, 0.05), "preto")
    for s in (1, -1):
        olho(b, s * 0.27, -0.58, 2.96, 0.14)
        b.caixa("cabeca", (s * 0.46, 0.0, 3.3), (0.3, 0.2, 0.3), "pelo"); b.caixa("cabeca", (s * 0.46, -0.11, 3.29), (0.16, 0.04, 0.16), "focinho")
    b.caixa("cabeca", (0, -0.12, 3.32), (1.0, 1.3, 0.1), "chapeu"); b.caixa("cabeca", (0, -0.1, 3.52), (0.62, 0.66, 0.36), "chapeu"); b.caixa("cabeca", (0, -0.1, 3.42), (0.66, 0.7, 0.1), "fita")
    return b


def super_penguin():
    b = D.Bicho("super_penguin", 0.07)
    b.mat("dorso", "#28334a", "penas", "#1b2334"); b.mat("branco", "#f7f5ee"); b.mat("bico", "#f0a02c"); b.mat("bico_escuro", "#c8781a"); b.mat("olho", "#fffdf6"); b.mat("preto", "#14141a")
    b.mat("amarelo", "#f8cf45"); b.mat("lenco", "#c93a3c")
    b.osso("corpo", "root", (0, 0, 0.7))
    for z, w, d, a in ((0.62, 1.5, 1.35, 0.7), (1.25, 1.75, 1.5, 0.75), (1.85, 1.5, 1.3, 0.6)):
        b.caixa("corpo", (0, 0, z), (w, d, a), "dorso"); b.caixa("corpo", (0, -d / 2 - 0.02, z), (w * 0.72, 0.1, a), "branco")
        for s in (1, -1):
            b.caixa("corpo", (s * w * 0.5, 0, z), (0.12, d * 0.7, a * 0.9), "dorso")
    b.caixa("corpo", (0, -0.72, 1.9), (0.7, 0.1, 0.3), "amarelo")
    b.caixa("corpo", (0, -0.02, 2.16), (1.25, 1.2, 0.2), "lenco"); b.caixa("corpo", (0.4, -0.66, 1.98), (0.28, 0.14, 0.44), "lenco")
    b.osso("cauda", "corpo", (0, 0.65, 0.5)); b.caixa("cauda", (0, 0.86, 0.36), (0.6, 0.5, 0.2), "dorso"); b.caixa("cauda", (0, 1.1, 0.26), (0.36, 0.3, 0.14), "dorso")
    for s, l in LADOS:
        b.osso("perna_" + l, "corpo", (s * 0.42, 0, 0.55)); b.caixa("perna_" + l, (s * 0.42, 0, 0.34), (0.36, 0.38, 0.42), "bico"); b.caixa("perna_" + l, (s * 0.42, -0.24, 0.08), (0.58, 0.8, 0.16), "bico")
        for k in (-1, 0, 1):
            b.caixa("perna_" + l, (s * 0.42 + k * 0.2, -0.7, 0.06), (0.14, 0.2, 0.12), "bico_escuro")
        b.osso("braco_" + l, "corpo", (s * 0.82, 0, 1.95))                                # asa curta: dobra como braço
        b.caixa("braco_" + l, (s * 0.98, 0, 1.6), (0.24, 0.72, 0.75), "dorso"); b.caixa("braco_" + l, (s * 1.02, 0.02, 1.02), (0.2, 0.6, 0.62), "dorso"); b.caixa("braco_" + l, (s * 0.9, 0, 1.3), (0.06, 0.5, 1.1), "branco")
    b.osso("cabeca", "corpo", (0, -0.15, 2.2))          # à frente do corpo: é por ele que o jogo sabe o lado do joelho
    b.caixa("cabeca", (0, -0.02, 2.66), (1.15, 1.08, 0.9), "dorso"); b.caixa("cabeca", (0, 0.02, 3.16), (0.85, 0.8, 0.16), "dorso")
    b.caixa("cabeca", (0, -0.86, 2.6), (0.44, 0.7, 0.2), "bico"); b.caixa("cabeca", (0, -1.24, 2.54), (0.26, 0.2, 0.22), "bico_escuro")
    b.osso("mandibula", "cabeca", (0, -0.5, 2.48)); b.caixa("mandibula", (0, -0.8, 2.44), (0.36, 0.56, 0.12), "bico_escuro")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.32, -0.58, 2.72), (0.42, 0.08, 0.5), "branco"); olho(b, s * 0.3, -0.64, 2.78, 0.2)
        b.caixa("cabeca", (s * 0.34, -0.66, 3.0), (0.44, 0.12, 0.1), "amarelo"); b.caixa("cabeca", (s * 0.62, -0.5, 3.1), (0.2, 0.3, 0.14), "amarelo")
    return b


def kungfu_jugon():
    b = D.Bicho("kungfu_jugon", 0.05)
    b.mat("pele", "#7f9fb4", "liso"); b.mat("barriga", "#dfe6df"); b.mat("casco", "#7d5a34", "escamas", "#5c3f22"); b.mat("borda", "#caa45c"); b.mat("preto", "#17161a"); b.mat("olho", "#fffdf6")
    b.mat("faixa", "#c9332f"); b.mat("cinto", "#24222a"); b.mat("focinho", "#a9bfcb")
    b.osso("corpo", "root", (0, 0, 0.5))
    for z, w, d, a in ((0.5, 1.15, 1.0, 0.7), (1.1, 1.35, 1.1, 0.6), (1.6, 1.15, 0.95, 0.5)):
        b.caixa("corpo", (0, 0, z), (w, d, a), "pele"); b.caixa("corpo", (0, -d / 2 - 0.02, z), (w * 0.7, 0.08, a), "barriga")
    b.caixa("corpo", (0, -0.02, 0.86), (1.42, 1.2, 0.16), "cinto"); b.caixa("corpo", (0.1, -0.66, 0.72), (0.16, 0.08, 0.36), "cinto")
    b.caixa("corpo", (0, 0.66, 1.15), (1.3, 0.3, 1.35), "borda"); b.caixa("corpo", (0, 0.86, 1.15), (1.06, 0.3, 1.1), "casco"); b.caixa("corpo", (0, 1.04, 1.15), (0.66, 0.16, 0.7), "casco")
    rabo(b, [(0.3, 0.26), (0.9, 0.2), (1.4, 0.16)], [0.8, 0.55, 0.36], "pele")
    for s in (1, -1):
        b.caixa("cauda2", (s * 0.42, 1.55, 0.14), (0.7, 0.42, 0.14), "pele"); b.caixa("cauda2", (s * 0.72, 1.75, 0.14), (0.3, 0.3, 0.12), "pele")
    b.caixa("corpo", (0, -0.05, 0.12), (1.1, 0.95, 0.24), "pele")
    for s, l in LADOS:
        b.osso("braco_" + l, "corpo", (s * 0.6, -0.1, 1.6)); b.caixa("braco_" + l, (s * 0.78, -0.12, 1.36), (0.34, 0.42, 0.52), "pele"); b.caixa("braco_" + l, (s * 0.8, -0.16, 0.92), (0.38, 0.52, 0.46), "pele")
        b.caixa("braco_" + l, (s * 0.79, -0.14, 1.14), (0.4, 0.5, 0.1), "faixa")
    b.osso("cabeca", "corpo", (0, -0.05, 1.8))
    b.caixa("cabeca", (0, -0.1, 2.24), (1.12, 1.0, 0.86), "pele"); b.caixa("cabeca", (0, -0.7, 2.04), (0.8, 0.36, 0.5), "focinho"); b.caixa("cabeca", (0, -0.86, 1.84), (0.5, 0.06, 0.06), "preto")
    b.caixa("cabeca", (0, -0.1, 2.5), (1.18, 1.06, 0.16), "faixa"); b.caixa("cabeca", (0.2, 0.62, 2.36), (0.18, 0.4, 0.14), "faixa"); b.caixa("cabeca", (-0.1, 0.66, 2.26), (0.18, 0.5, 0.14), "faixa")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.18, -0.9, 2.16), (0.09, 0.05, 0.1), "preto"); olho(b, s * 0.34, -0.61, 2.36, 0.17); b.caixa("cabeca", (s * 0.34, -0.66, 2.5), (0.32, 0.1, 0.08), "preto")
        for k in range(2):
            b.caixa("cabeca", (s * 0.46, -0.84, 1.98 - k * 0.12), (0.26, 0.04, 0.04), "preto")
    return b


def fighting_fish():
    b = D.Bicho("fighting_fish", 0.07)
    b.mat("pele", "#2b2c38", "escamas", "#1c1d27"); b.mat("barriga", "#6c6a78"); b.mat("nadadeira", "#7e2630", "listras", "#54161f"); b.mat("chifre", "#ece0c0"); b.mat("chifre_ponta", "#8a7650")
    b.mat("dente", "#fbf6e6"); b.mat("olho", "#f6c52c"); b.mat("iris", "#d8252c"); b.mat("preto", "#0d0d12"); b.mat("boca", "#8d2632"); b.mat("argola", "#e2a834"); b.mat("focinho", "#4a4656")
    b.osso("corpo", "root", (0, 0.4, 0.95))
    b.caixa("corpo", (0, -0.2, 0.95), (1.45, 1.7, 1.5), "pele"); b.caixa("corpo", (0, 0.95, 0.95), (1.15, 0.8, 1.2), "pele"); b.caixa("corpo", (0, 0.1, 0.14), (1.0, 2.2, 0.28), "barriga")
    for k, (y, a) in enumerate(((-0.6, 0.3), (-0.2, 0.5), (0.2, 0.55), (0.6, 0.4))):
        b.caixa("corpo", (0, y, 1.68 + a / 2), (0.14, 0.36, a), "nadadeira")
    for s, l in LADOS:                                                                # nadadeira peitoral: ossos de asa (junta para os dois lados)
        b.osso("asa_" + l, "corpo", (s * 0.7, -0.3, 0.75)); b.caixa("asa_" + l, (s * 1.0, -0.2, 0.75), (0.62, 0.6, 0.12), "nadadeira"); b.caixa("asa_" + l, (s * 1.5, -0.05, 0.75), (0.5, 0.42, 0.1), "nadadeira")
    b.osso("cabeca", "corpo", (0, -0.95, 1.05))
    b.caixa("cabeca", (0, -1.35, 1.12), (1.3, 0.9, 1.2), "pele"); b.caixa("cabeca", (0, -1.98, 0.92), (0.95, 0.5, 0.62), "focinho"); b.caixa("cabeca", (0, -1.96, 0.6), (0.86, 0.46, 0.05), "boca")
    b.caixa("cabeca", (0, -2.26, 0.86), (0.34, 0.08, 0.3), "argola"); b.caixa("cabeca", (0, -2.28, 0.9), (0.18, 0.09, 0.18), "focinho")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.26, -2.25, 1.04), (0.16, 0.05, 0.12), "preto")
        olho(b, s * 0.4, -1.82, 1.38, 0.24); b.caixa("cabeca", (s * 0.38, -1.885, 1.38), (0.12, 0.03, 0.2), "iris"); b.caixa("cabeca", (s * 0.42, -1.86, 1.56), (0.42, 0.14, 0.12), "preto")
        for x, z, w, a, m in ((0.76, 1.6, 0.46, 0.34, "chifre"), (1.06, 1.76, 0.34, 0.42, "chifre"), (1.14, 2.06, 0.22, 0.36, "chifre"), (1.1, 2.3, 0.13, 0.24, "chifre_ponta")):
            b.caixa("cabeca", (s * x, -1.4, z), (w, 0.3 if w > 0.3 else w, a), m)
        b.caixa("cabeca", (s * 0.34, -2.14, 0.5), (0.15, 0.15, 0.3), "dente"); b.caixa("cabeca", (s * 0.12, -2.16, 0.55), (0.1, 0.1, 0.18), "dente")
    b.osso("mandibula", "cabeca", (0, -1.7, 0.55)); b.caixa("mandibula", (0, -1.94, 0.42), (0.8, 0.5, 0.2), "barriga")
    for s in (1, -1):
        b.caixa("mandibula", (s * 0.22, -2.12, 0.58), (0.12, 0.12, 0.24), "dente")
    rabo(b, [(1.3, 0.95), (1.8, 0.95), (2.25, 0.95)], [0.85, 0.55, 0.36], "pele")
    for s in (1, -1):
        b.caixa("cauda2", (0, 2.4, 0.95 + s * 0.42), (0.12, 0.5, 0.6), "nadadeira"); b.caixa("cauda2", (0, 2.72, 0.95 + s * 0.68), (0.1, 0.4, 0.4), "nadadeira")
    return b


def island_whale():
    b = D.Bicho("island_whale", 0.16)
    b.mat("pele", "#2c3f63", "liso"); b.mat("dorso", "#223250", "liso"); b.mat("barriga", "#e6e4da", "listras", "#c5c2b6"); b.mat("olho", "#fffdf6"); b.mat("preto", "#0f1320"); b.mat("dente", "#f6f1e0")
    b.mat("boca", "#8a3444"); b.mat("craca", "#b9b3a2")
    b.osso("corpo", "root", (0, 0.5, 2.6))
    b.caixa("corpo", (0, 0.2, 3.1), (5.2, 5.0, 4.6), "pele"); b.caixa("corpo", (0, 0.3, 5.5), (4.0, 4.4, 0.6), "dorso"); b.caixa("corpo", (0, 0.2, 0.5), (4.2, 5.0, 1.0), "barriga"); b.caixa("corpo", (0, 3.4, 3.0), (4.2, 1.8, 3.6), "pele")
    b.caixa("corpo", (0, 3.4, 4.95), (3.0, 1.6, 0.4), "dorso"); b.caixa("corpo", (0, 2.6, 5.9), (0.4, 1.2, 0.6), "dorso")
    for s, l in LADOS:
        b.caixa("corpo", (s * 2.68, 0.2, 3.2), (0.3, 4.2, 3.4), "pele")
        b.osso("asa_" + l, "corpo", (s * 2.6, -0.6, 1.7)); b.caixa("asa_" + l, (s * 3.3, -0.4, 1.6), (1.6, 1.5, 0.4), "pele"); b.caixa("asa_" + l, (s * 4.5, 0.0, 1.55), (1.2, 1.1, 0.32), "dorso")
        for y, z in ((1.6, 4.4), (0.4, 4.9), (2.2, 3.8)):
            b.caixa("corpo", (s * 2.86, y, z), (0.16, 0.4, 0.4), "craca")
    b.osso("cabeca", "corpo", (0, -2.1, 3.0))
    b.caixa("cabeca", (0, -3.6, 3.5), (5.4, 3.2, 4.4), "pele"); b.caixa("cabeca", (0, -3.5, 5.85), (4.2, 2.8, 0.5), "dorso"); b.caixa("cabeca", (0, -5.3, 3.8), (4.4, 0.5, 3.2), "pele"); b.caixa("cabeca", (0, -3.9, 1.32), (4.6, 2.8, 0.12), "boca")
    b.caixa("cabeca", (0, -2.6, 6.15), (0.9, 0.6, 0.2), "preto")
    for s in (1, -1):
        b.caixa("cabeca", (s * 2.74, -4.0, 3.0), (0.12, 0.8, 0.8), "olho"); b.caixa("cabeca", (s * 2.82, -4.12, 3.0), (0.1, 0.42, 0.5), "preto"); b.caixa("cabeca", (s * 2.82, -4.0, 3.5), (0.16, 1.0, 0.2), "dorso")
    for k in range(7):
        b.caixa("cabeca", ((k - 3) * 0.62, -5.3, 1.45), (0.42, 0.3, 0.6), "dente")
    b.osso("mandibula", "cabeca", (0, -2.4, 1.2)); b.caixa("mandibula", (0, -3.9, 0.7), (4.9, 3.1, 0.9), "barriga")
    rabo(b, [(4.2, 2.9), (5.6, 2.7), (7.0, 2.6), (8.0, 2.6)], [3.2, 2.3, 1.4, 0.9], "pele")
    for s in (1, -1):
        b.caixa("cauda3", (s * 1.2, 8.2, 2.6), (2.0, 1.2, 0.36), "dorso"); b.caixa("cauda3", (s * 2.4, 8.7, 2.6), (1.1, 0.9, 0.3), "dorso")
    return b


# ------------------------------------------------------------------------------------------------ clipes
def rab(a, d=0.0, n=3):
    return {"cauda" + ("" if k == 0 else str(k + 1)): (0, a * (1 - 0.1 * k) + d * k) for k in range(n)}


def comuns(c, larg, cai):
    c.clipe("damage", 10, {0: {}, 3: {"corpo": (-7,), "cabeca": (-14,), "root_y": 0.06 * larg}, 10: {}})
    fim = {"root": (0, 0, 82), "root_z": larg * cai, "cabeca": (18,), "mandibula": (16,), "pata_fe": (-20,), "pata_te": (20,), "braco_e": (-30,), "perna_e": (18,)}
    c.clipe("death", 30, {0: {}, 10: {"root": (0, 0, 30), "root_z": 0.03 * larg, "cabeca": (12,)}, 22: fim, 30: fim})


def clipes_quatro(c, larg, v=1.0):
    P = D._pernas
    c.clipe("idle_loop", 48, {0: rab(-10), 24: {"corpo": (1.2,), "cabeca": (4, 7), "mandibula": (4,), **rab(12, 4)}, 48: rab(-10)}, laco=True)
    c.clipe("walk_loop", 24, {0: {**P(26 * v, 1), **rab(12)}, 6: {"root_z": 0.03, "cabeca": (3,), **rab(0, 6)}, 12: {**P(26 * v, -1), **rab(-12)},
                              18: {"root_z": 0.03, "cabeca": (3,), **rab(0, -6)}, 24: {**P(26 * v, 1), **rab(12)}}, laco=True)
    ab, ju = {"pata_fe": (38 * v,), "pata_fd": (30 * v,), "pata_te": (-36 * v,), "pata_td": (-28 * v,), "corpo": (-4,)}, {"pata_fe": (-38 * v,), "pata_fd": (-30 * v,), "pata_te": (36 * v,), "pata_td": (28 * v,), "corpo": (4,)}
    c.clipe("sprint_loop", 14, {0: {**ab, **rab(5)}, 4: {"root_z": 0.12, "mandibula": (8,)}, 7: {**ju, **rab(-5)}, 11: {"root_z": 0.12}, 14: {**ab, **rab(5)}}, laco=True)
    c.clipe("punch_right", 14, {0: {}, 2: {"cabeca": (-18,), "mandibula": (30,), "root_y": 0.12 * larg}, 5: {"cabeca": (16,), "root_y": -0.3 * larg, "pata_fe": (-18,), "pata_fd": (-18,)},
                                9: {"cabeca": (8, 10), "root_y": -0.18 * larg}, 14: {}}, impacto=5)                                                           # mordida
    c.clipe("punch_left", 14, {0: {}, 2: {"corpo": (-10, 10), "pata_fe": (-60,), "cabeca": (4, 10)}, 5: {"corpo": (4, -12), "pata_fe": (-14, 0, -16), "root_y": -0.15 * larg, "cabeca": (0, -10)},
                               14: {}}, impacto=5)                                                                                                    # patada
    c.clipe("kick_right", 18, {0: {}, 3: {"root": (0, -22), **rab(-30, -10)}, 6: {"root": (0, 46), **rab(48, 18), "cabeca": (0, -20)}, 11: {"root": (0, 20), **rab(20)}, 18: {}}, impacto=6)      # rabada
    comuns(c, larg, 0.42)


def clipes_de_pe(c, larg, salto=False, pinguim=False):
    """Bípede: braço e perna opostos. `salto`: sem pernas, avança aos pulos sobre a cauda; `pinguim`: passo curto que balança o corpo."""
    a, g, r = (14 if pinguim else 28), (10 if pinguim else 32), (9 if pinguim else 2)
    guarda = {"braco_d": (-55, 0, 10), "braco_e": (-40, 0, -10)} if salto else {}
    c.clipe("idle_loop", 48, {0: guarda, 24: {**guarda, "corpo": (1.5,), "cabeca": (2, 6), "cauda": (0, 8), "root_z": 0.012 * larg}, 48: guarda}, laco=True)
    f = lambda s, k=1.0: {"perna_d": (a * s * k,), "perna_e": (-a * s * k,), "braco_d": (-g * s * k + (-30 if salto else 0),), "braco_e": (g * s * k + (-30 if salto else 0),), "corpo": (4 * k, 0, r * s), "cauda": (0, 10 * s)}
    alto = 0.16 * larg if salto else 0.02 * larg
    c.clipe("walk_loop", 24, {0: f(1), 6: {"root_z": alto, "corpo": (2,)}, 12: f(-1), 18: {"root_z": alto, "corpo": (2,)}, 24: f(1)}, laco=True)
    c.clipe("sprint_loop", 14, {0: f(1, 1.35), 4: {"root_z": alto * 1.8, "corpo": (9,)}, 7: f(-1, 1.35), 11: {"root_z": alto * 1.8, "corpo": (9,)}, 14: f(1, 1.35)}, laco=True)
    for lado, s in (("d", 1), ("e", -1)):
        o = "e" if lado == "d" else "d"
        c.clipe("punch_right" if s > 0 else "punch_left", 12, {0: guarda, 2: {"corpo": (-3, -16 * s), "braco_" + lado: (30, 0, 0), "braco_" + o: (-40,)},
                5: {"corpo": (6, 18 * s), "braco_" + lado: (-92, 0, 0), "braco_" + o: (18,), "root_y": -0.2 * larg}, 8: {"corpo": (4, 8 * s), "braco_" + lado: (-60,)}, 12: guarda}, impacto=5)
    if salto:                                                                         # sem perna: giro com a cauda
        c.clipe("kick_right", 16, {0: guarda, 3: {"root": (0, -40), "cauda": (0, -30)}, 6: {"root": (0, 120), "cauda": (0, 45), "root_z": 0.2 * larg, "braco_d": (0, 0, 60), "braco_e": (0, 0, -60)}, 16: guarda}, impacto=6)
    else:
        c.clipe("kick_right", 16, {0: {}, 3: {"perna_d": (24,), "corpo": (4,)}, 6: {"perna_d": (-70,), "corpo": (-10,), "braco_d": (24,), "braco_e": (-24,)}, 10: {"perna_d": (-30,)}, 16: {}}, impacto=6)
    comuns(c, larg, 0.42)


def clipes_nado(c, larg, v=1.0):
    """Peixe e baleia: o corpo ondula da cabeça à cauda. Na baleia (`v` < 1) mais devagar; a nadadeira rema nos dois."""
    def n(s, k=1.0):
        return {"corpo": (0, 5 * s * k), "cabeca": (0, -9 * s * k), "asa_e": (0, 0, 18 * s * k), "asa_d": (0, 0, -18 * s * k), **rab(20 * s * k, 6 * s)}
    q = int(24 / v)
    c.clipe("idle_loop", q * 2, {0: n(0.35), q: {**n(-0.35), "mandibula": (6,)}, q * 2: n(0.35)}, laco=True)
    c.clipe("walk_loop", q, {0: n(1), q // 4: {"root_z": 0.02 * larg}, q // 2: n(-1), q * 3 // 4: {"root_z": 0.02 * larg}, q: n(1)}, laco=True)
    c.clipe("sprint_loop", q // 2, {0: n(1, 1.4), q // 4: {**n(-1, 1.4), "root_z": 0.05 * larg}, q // 2: n(1, 1.4)}, laco=True)
    c.clipe("punch_right", 14, {0: {}, 2: {"cabeca": (-16,), "mandibula": (32,), "root_y": 0.1 * larg}, 5: {"cabeca": (14,), "root_y": -0.35 * larg, **rab(10)}, 14: {}}, impacto=5)      # mordida
    c.clipe("punch_left", 14, {0: {}, 2: {"cabeca": (10, 18), "corpo": (0, 10)}, 5: {"cabeca": (-22, -24), "corpo": (-6, -12), "root_y": -0.25 * larg}, 14: {}}, impacto=5)              # chifrada
    c.clipe("kick_right", 18, {0: {}, 3: {"root": (0, -24), **rab(-30, -8)}, 6: {"root": (0, 50), **rab(46, 14)}, 11: {"root": (0, 20), **rab(16)}, 18: {}}, impacto=6)                # rabada
    comuns(c, larg, 0.42)


# id: (corpo, clipes, altura da ficha em metros)
BICHOS = {
    "bananawani": (bananawani, lambda c, l: clipes_quatro(c, l, 0.8), 2.0), "komachiyo": (komachiyo, clipes_quatro, 3.0),
    "hiking_bear": (hiking_bear, clipes_de_pe, 3.0), "super_penguin": (super_penguin, lambda c, l: clipes_de_pe(c, l, pinguim=True), 3.0),
    "kungfu_jugon": (kungfu_jugon, lambda c, l: clipes_de_pe(c, l, salto=True), 0.6),
    "fighting_fish": (fighting_fish, clipes_nado, 2.0), "island_whale": (island_whale, lambda c, l: clipes_nado(c, l, 0.6), 6.0),
}


def principal():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    so = next((a.split("=", 1)[1].split(",") for a in args if a.startswith("--so=")), None)
    os.makedirs(PASTA, exist_ok=True)
    for id_, (corpo_f, clipes_f, alt) in BICHOS.items():
        if so and id_ not in so:
            continue
        D.limpar()
        b = corpo_f()
        base, topo = min(c[1][2] - c[2][2] / 2 for c in b.caixas), max(c[1][2] + c[2][2] / 2 for c in b.caixas)
        k = alt / (topo - base)
        b.px *= k
        b.ossos = {n: (p, (h[0] * k, h[1] * k, (h[2] - base) * k) if p else h) for n, (p, h) in b.ossos.items()}
        b.caixas = [(o, (c[0] * k, c[1] * k, (c[2] - base) * k), tuple(v * k for v in t), m) for o, c, t, m in b.caixas]
        rig, corpo = b.montar()
        c = D.Clipes(rig)
        clipes_f(c, max(t[0] for o, _, t, _ in b.caixas if o == "corpo"))
        rig.rotation_euler = (0, 0, math.pi)                          # os pi_* olham para −Z no jogo
        bpy.context.scene.render.fps = D.FPS
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        corpo.select_set(True)
        destino = os.path.join(D.PASTA_GLB, f"pi_{id_}_ref.glb")
        bpy.ops.export_scene.gltf(filepath=destino, export_format="GLB", use_selection=True, export_animations=True, export_animation_mode="ACTIONS",
                                  export_skins=True, export_yup=True, export_force_sampling=True, export_frame_range=False)
        print("BICHO %s: %d caixas, %d triângulos, %.2f m, %.2f MB" % (id_, len(b.caixas), len(b.caixas) * 12, alt, os.path.getsize(destino) / 1e6))


if __name__ == "__main__":
    principal()
