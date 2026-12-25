"""ENIES LOBBY (18ª parada) — 11/12/2026. Cenário em caixas voxel, folhas do Codex #546 (art_src/references/enies_lobby_codex/): fortaleza de pedra clara com telhados azuis; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_enies_lobby.py [-- --previa]
"""
import math
import os
import random
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CONSTRUCOES_OT_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_orange_town.py")).read(), globals())

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "enies_lobby", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "enies_lobby")
PALETA.update({
    "pedra_w": ("", (0.78, 0.74, 0.68, 1), 0.0), "pedra_w2": ("", (0.62, 0.6, 0.56, 1), 0.0), "telha_az": ("", (0.2, 0.35, 0.75, 1), 0.0),
    "telha_vm": ("", (0.75, 0.3, 0.2, 1), 0.0), "parede_r": ("", (0.9, 0.62, 0.7, 1), 0.0), "parede_a": ("", (0.95, 0.82, 0.5, 1), 0.0),
    "agua_w": ("", (0.25, 0.6, 0.9, 1), 0.0), "ferro_w": ("", (0.2, 0.2, 0.22, 1), 0.0), "mad_w": ("", (0.55, 0.36, 0.16, 1), 0.0),
    "agua_k": ("", (0.35, 0.65, 0.95, 1), 0.0), "espuma_k": ("", (0.9, 0.96, 1.0, 1), 0.0),
    "nuvem_s": ("", (0.93, 0.94, 0.98, 1), 0.0), "concha_r": ("", (0.95, 0.6, 0.7, 1), 0.0), "concha_a": ("", (0.98, 0.85, 0.35, 1), 0.0),
    "concha_b": ("", (0.45, 0.62, 0.9, 1), 0.0), "concha_l": ("", (0.65, 0.5, 0.85, 1), 0.0), "concha_c": ("", (0.97, 0.9, 0.78, 1), 0.0),
    "folha_s": ("", (0.3, 0.65, 0.2, 1), 0.0), "cipo_s": ("", (0.2, 0.5, 0.15, 1), 0.0),
    "ouro_j": ("", (0.95, 0.72, 0.12, 1), 1.2), "ouro_j2": ("", (0.7, 0.5, 0.08, 1), 0.0),
    "pedra_j": ("", (0.45, 0.45, 0.42, 1), 0.0), "pedra_j2": ("", (0.32, 0.32, 0.3, 1), 0.0),
    "tora_j": ("", (0.4, 0.24, 0.1, 1), 0.0), "tora_j2": ("", (0.3, 0.17, 0.07, 1), 0.0),
    "pano_j": ("", (0.85, 0.82, 0.7, 1), 0.0), "ferro_j": ("", (0.08, 0.08, 0.09, 1), 0.0),
    "musgo": ("", (0.18, 0.4, 0.14, 1), 0.0), "letra_j": ("", (0.55, 0.12, 0.08, 1), 0.0),
    "telha_t": ("", (0.62, 0.2, 0.12, 1), 0.0), "telha_t2": ("", (0.5, 0.15, 0.1, 1), 0.0),
})


PALETA.update({
    "pedra_e": ("", (0.82, 0.8, 0.76, 1), 0.0), "pedra_e2": ("", (0.55, 0.54, 0.52, 1), 0.0), "azul_e": ("", (0.18, 0.3, 0.6, 1), 0.0),
    "ouro_e": ("", (0.92, 0.72, 0.2, 1), 0.0), "grade_e": ("", (0.1, 0.1, 0.12, 1), 0.0), "vidro_e": ("", (0.5, 0.75, 0.9, 1), 0.0), "agua_k": ("", (0.35, 0.65, 0.95, 1), 0.0), "espuma_k": ("", (0.9, 0.96, 1.0, 1), 0.0),
})


def torre_canto(m, x, y, h=14.0):
    m.bloco(x - 2.6, x + 2.6, y - 2.6, y + 2.6, 0.0, h, "pedra_e2")
    m.bloco(x - 3.0, x + 3.0, y - 3.0, y + 3.0, h, h + 0.8, "pedra_e")
    for k in range(3):                                                       # telhado azul em degraus
        q = 2.6 - k * 0.8
        m.bloco(x - q, x + q, y - q, y + q, h + 0.8 + k * 0.9, h + 1.7 + k * 0.9, "azul_e", col=False)


def modelo_torre(m):
    """Complexo da Torre da Justiça: muralha com torres de canto, escadaria e corpo central escalonado com telhados azuis."""
    W, D = 30.0, 22.0
    m.bloco(-W, W, -D, D, 0.0, 1.0, "pedra_e2")
    for sy in (-1, 1):                                                       # muralhas longas com arcadas
        m.bloco(-W, W, sy * D - 1.0, sy * D + 1.0, 1.0, 8.0, "pedra_e")
        for x in range(-26, 27, 6):
            m.bloco(x - 0.4, x + 0.4, sy * D - 1.3, sy * D + 1.3, 1.0, 8.0, "pedra_e2", col=False)
    for sx in (-1, 1):
        m.bloco(sx * W - 1.0, sx * W + 1.0, -D, D, 1.0, 8.0, "pedra_e")
    for sx in (-1, 1):
        for sy in (-1, 1):
            torre_canto(m, sx * W, sy * D)
    m.bloco(-7.0, 7.0, -D + 0.5, -D + 5.0, 1.0, 6.0, "pedra_e")               # entrada e escadaria
    m.bloco(-3.0, 3.0, -D - 4.0, -D + 0.5, 0.0, 2.0, "pedra_e2")
    m.bloco(-3.0, 3.0, -D + 0.3, -D + 0.7, 0.0, 5.0, "grade_e", col=False)    # portão
    z = 1.0
    for k, (w, d, h) in enumerate(((18.0, 13.0, 9.0), (13.0, 10.0, 8.0), (9.0, 7.5, 8.0), (6.0, 5.0, 7.0))):
        m.bloco(-w, w, -d, d, z, z + h, "pedra_e" if k % 2 == 0 else "pedra_e2")
        for sx in (-1, 1):
            for yy in (-d * 0.5, d * 0.5):
                m.bloco(sx * w - 0.1, sx * w + 0.1, yy - 0.5, yy + 0.5, z + 2.5, z + h - 1.5, "vidro_e", col=False)
        m.bloco(-w - 0.6, w + 0.6, -d - 0.6, d + 0.6, z + h, z + h + 0.7, "azul_e", col=False)
        z += h + 0.7
    m.bloco(-1.2, 1.2, -1.2, 1.2, z, z + 7.0, "azul_e", col=False)           # cúpula/pináculo
    m.bloco(-0.3, 0.3, -0.3, 0.3, z + 7.0, z + 11.0, "ouro_e", col=False)


def modelo_portao(m):
    """Portão da muralha: dois torreões de telhado azul, arco central e grade levantada."""
    for sx in (-1, 1):
        torre_canto(m, sx * 9.0, 0.0, 16.0)
    m.bloco(-6.4, 6.4, -2.0, 2.0, 11.0, 16.0, "pedra_e")
    m.bloco(-6.4, 6.4, -0.4, 0.4, 0.0, 11.0, "grade_e", col=False)
    m.bloco(-6.4, 6.4, -2.3, 2.3, 16.0, 17.0, "azul_e", col=False)


def modelo_ponte(m):
    """Ponte da Esperança: tabuleiro de pedra sobre arcadas com cascata, torres nas pontas e trecho central levadiço."""
    L = 60.0
    m.bloco(-5.0, 5.0, -L / 2, L / 2, -0.4, 0.5, "pedra_e")
    m.bloco(-5.0, 5.0, -4.0, 4.0, -0.4, 0.5, "grade_e")                      # trecho levadiço (ferro escuro)
    for sx in (-1, 1):
        m.bloco(sx * 5.0 - 0.3, sx * 5.0 + 0.3, -L / 2, L / 2, 0.5, 1.5, "pedra_e2")
    for k in range(6):                                                       # arcadas e cascatas sob o tabuleiro
        y = -L / 2 + 8.0 + k * 8.8
        m.bloco(-3.5, 3.5, y - 1.0, y + 1.0, -9.0, -0.4, "pedra_e2", col=False)
        if abs(y) > 5.0:
            m.bloco(-4.0, 4.0, y + 1.0, y + 7.8, -9.0, -1.2, "agua_k", col=False)
            m.bloco(-4.0, 4.0, y + 1.0, y + 7.8, -9.0, -7.5, "espuma_k", col=False)
    for sy in (-1, 1):                                                       # torre de ponta + guindaste do levadiço
        torre_canto(m, 0.0, sy * 26.0, 12.0)
        for sx in (-1, 1):
            m.bloco(sx * 5.4 - 0.4, sx * 5.4 + 0.4, sy * 6.0 - 0.4, sy * 6.0 + 0.4, 0.5, 7.0, "grade_e", col=False)
    m.bloco(-5.8, 5.8, -6.4, -5.6, 7.0, 7.6, "grade_e", col=False)
    m.bloco(-5.8, 5.8, 5.6, 6.4, 7.0, 7.6, "grade_e", col=False)


def modelo_tribunal(m):
    """Pátio judicial: muralha baixa com portão, tribunal de colunata ao fundo e prisão escura ao lado."""
    W, D = 22.0, 16.0
    m.bloco(-W, W, -D, D, 0.0, 0.6, "pedra_e2")
    for sy in (-1, 1):
        m.bloco(-W, W, sy * D - 0.7, sy * D + 0.7, 0.6, 5.5, "pedra_e")
    for sx in (-1, 1):
        m.bloco(sx * W - 0.7, sx * W + 0.7, -D, D, 0.6, 5.5, "pedra_e")
    m.bloco(-3.0, 3.0, -D - 0.8, -D + 0.8, 0.6, 5.0, "grade_e", col=False)    # portão do pátio
    for sx in (-1, 1):
        for sy in (-1, 1):
            torre_canto(m, sx * W, sy * D, 9.0)
    m.bloco(-12.0, 12.0, 4.0, 15.0, 0.6, 12.0, "pedra_e")                     # tribunal
    for x in range(-10, 11, 4):
        m.bloco(x - 0.5, x + 0.5, 2.5, 3.7, 0.6, 9.0, "pedra_e2", col=False)  # colunata
    m.bloco(-13.0, 13.0, 3.0, 16.0, 12.0, 13.2, "azul_e", col=False)
    m.bloco(-8.0, 8.0, 6.0, 13.0, 13.2, 15.0, "azul_e", col=False)
    m.bloco(-8.0, -1.0, -14.0, -2.0, 0.6, 8.0, "pedra_e2")                    # prisão escura (lado esquerdo)
    m.bloco(-8.3, -0.7, -14.3, -1.7, 8.0, 8.6, "grade_e", col=False)
    for yy in (-11.0, -5.0):
        m.bloco(-8.2, -7.8, yy - 0.6, yy + 0.6, 3.0, 6.0, "vidro_e", col=False)


MODELOS = {"el_torre": modelo_torre, "el_portao": modelo_portao, "el_ponte": modelo_ponte, "el_tribunal": modelo_tribunal}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
