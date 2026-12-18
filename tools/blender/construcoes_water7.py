"""WATER 7 (17ª parada) — 11/12/2026. Cenário em caixas voxel; kit de `construcoes_orange_town.py`. Folhas do Codex #544 (art_src/references/water7_codex/): praça com fonte, casas de telhado azul, estaleiro, estação.

    blender -b --python tools/blender/construcoes_water7.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "water7", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "water7")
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


def casa(m, parede, telha, andares=3):
    w, d = 8.0, 7.0
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, -d / 2 - 0.3, d / 2 + 0.3, 0.0, 0.6, "pedra_w2")
    z = 0.6
    for a in range(andares):
        m.bloco(-w / 2, w / 2, -d / 2, d / 2, z, z + 3.0, parede)
        for x in (-2.4, 0.0, 2.4):
            m.bloco(x - 0.5, x + 0.5, -d / 2 - 0.1, -d / 2, z + 0.9, z + 2.3, "agua_w" if a else "mad_w", col=False)
        m.bloco(-w / 2 - 0.2, w / 2 + 0.2, -d / 2 - 0.3, d / 2 + 0.3, z + 3.0, z + 3.3, "pedra_w", col=False)
        z += 3.3
    for k in range(3):
        q = w / 2 + 0.4 - k * 1.5
        m.bloco(-q, q, -d / 2 - 0.5 + k * 0.5, d / 2 + 0.5 - k * 0.5, z + k * 0.9, z + (k + 1) * 0.9, telha, col=(k == 0))
    m.bloco(-2.4, 2.4, -d / 2 - 0.2, -d / 2 - 1.2, 0.6, 1.0, telha, col=False)    # toldo na porta
    m.bloco(-2.4, 2.4, -d / 2 - 1.2, -d / 2 - 0.2, 2.6, 2.9, "telha_vm", col=False)


def modelo_casa_azul(m): casa(m, "parede_a", "telha_az")
def modelo_casa_rosa(m): casa(m, "parede_r", "telha_vm", 4)


def modelo_praca(m):
    m.bloco(-22.0, 22.0, -18.0, 18.0, -0.4, 0.2, "pedra_w")
    for k in range(5):                                                      # fonte em camadas
        q = 6.0 - k * 1.1
        m.bloco(-q, q, -q, q, 0.2 + k * 0.7, 0.9 + k * 0.7, "pedra_w2" if k % 2 == 0 else "agua_w", col=(k < 2))
    m.bloco(-0.4, 0.4, -0.4, 0.4, 3.7, 5.2, "agua_w", col=False)
    for x in (-15.0, -8.0, 8.0, 15.0):                                       # postes de luz
        for y in (-12.0, 12.0):
            m.bloco(x - 0.12, x + 0.12, y - 0.12, y + 0.12, 0.2, 3.4, "ferro_w", col=False)
            m.bloco(x - 0.4, x + 0.4, y - 0.4, y + 0.4, 3.4, 3.9, "parede_a", col=False)
    for sx in (-1, 1):                                                       # pontes de pedra sobre os canais (x = ±25)
        m.bloco(sx * 25.0 - 3.5, sx * 25.0 + 3.5, -2.0, 2.0, 0.0, 0.5, "pedra_w2")
        for k in range(3):
            m.bloco(sx * 25.0 - 0.1 + k * 0.0 - 2.5, sx * 25.0 + 2.5, -2.2, -1.9, 0.5, 1.1, "pedra_w", col=False)
            m.bloco(sx * 25.0 - 2.5, sx * 25.0 + 2.5, 1.9, 2.2, 0.5, 1.1, "pedra_w", col=False)


def modelo_estaleiro(m):
    m.bloco(-30.0, 30.0, -12.0, 14.0, 0.0, 1.0, "pedra_w2")                  # cais
    m.bloco(-24.0, 24.0, -2.0, 12.0, 1.0, 9.0, "pedra_w")                    # galpão principal
    for k in range(4):
        q = 24.0 - k * 5.0
        m.bloco(-q, q, -2.0 + k * 0.6, 12.0 - k * 0.6, 9.0 + k * 0.9, 9.9 + k * 0.9, "telha_az", col=(k < 2))
    m.bloco(-6.0, 6.0, -2.2, -1.8, 1.0, 7.5, "mad_w", col=False)             # portão das docas
    m.bloco(-4.5, 4.5, -2.4, -1.9, 1.0, 6.5, "agua_w", col=False)
    for x in (-28.0, 26.0):                                                  # guindastes
        m.bloco(x - 1.0, x + 1.0, -6.0, -4.0, 1.0, 14.0, "ferro_w")
        m.bloco(x - 0.4, x + 7.0, -5.4, -4.6, 13.0, 14.0, "ferro_w", col=False)
        m.bloco(x + 6.4, x + 7.0, -5.2, -4.8, 8.0, 13.0, "ferro_w", col=False)
    for x in (-18.0, 18.0):                                                  # galpões de madeira
        m.bloco(x - 5.0, x + 5.0, -10.0, -4.0, 1.0, 5.0, "mad_w")
        m.bloco(x - 5.5, x + 5.5, -10.5, -3.5, 5.0, 6.0, "telha_az", col=False)


def modelo_estacao(m):
    m.bloco(-16.0, 16.0, -8.0, 8.0, 0.0, 1.2, "pedra_w2")
    m.bloco(-13.0, 13.0, -6.0, 6.0, 1.2, 9.0, "pedra_w")                     # salão
    for k in range(5):                                                       # abóbada azul
        q = 13.0 - k * 2.2
        m.bloco(-q, q, -6.0 + k * 0.5, 6.0 - k * 0.5, 9.0 + k * 0.8, 9.8 + k * 0.8, "telha_az", col=(k < 2))
    for x in (-13.5, 13.5):                                                  # torres laterais
        m.bloco(x - 1.6, x + 1.6, -6.5, -3.0, 1.2, 14.0, "pedra_w")
        m.bloco(x - 1.9, x + 1.9, -6.8, -2.7, 14.0, 15.4, "telha_az", col=False)
    m.bloco(-3.0, 3.0, -6.2, -5.8, 1.2, 7.0, "agua_w", col=False)            # janelão
    m.bloco(16.0, 46.0, -2.5, 2.5, 0.0, 1.0, "pedra_w2")                     # plataforma e trilho
    m.bloco(16.0, 46.0, -0.5, 0.5, 1.0, 1.3, "ferro_w", col=False)
    for x in range(18, 46, 5):
        m.bloco(x - 0.2, x + 0.2, -2.4, 2.4, 1.0, 5.0, "mad_w", col=False)
        m.bloco(16.0, 46.0, -2.8, 2.8, 5.0, 5.5, "telha_az", col=False) if x == 18 else None
    m.bloco(46.0, 80.0, -1.5, 1.5, 0.0, 0.6, "pedra_w2", col=False)         # ponte do trilho (trecho curto)
    m.bloco(46.0, 80.0, -0.4, 0.4, 0.6, 0.9, "ferro_w", col=False)


MODELOS = {"wt_casa_azul": modelo_casa_azul, "wt_casa_rosa": modelo_casa_rosa, "wt_praca": modelo_praca,
    "wt_estaleiro": modelo_estaleiro, "wt_estacao": modelo_estacao}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
