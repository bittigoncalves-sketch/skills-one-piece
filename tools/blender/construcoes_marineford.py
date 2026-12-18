"""MARINEFORD (22ª parada) — 11/12/2026. Cenário em caixas voxel, muralha com torres e canhões, praça com plataforma e quartel-general (arquitetura original; folhas #552 pendentes); kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_marineford.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "marineford", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "marineford")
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
    "tronco_a": ("", (0.4, 0.26, 0.12, 1), 0.0), "tronco_a2": ("", (0.28, 0.17, 0.08, 1), 0.0), "folha_a": ("", (0.12, 0.5, 0.18, 1), 0.0),
    "folha_a2": ("", (0.25, 0.65, 0.25, 1), 0.0), "palha_a": ("", (0.8, 0.65, 0.3, 1), 0.0), "corda_a": ("", (0.7, 0.55, 0.3, 1), 0.0),
    "pedra_a": ("", (0.8, 0.77, 0.7, 1), 0.0), "pedra_a2": ("", (0.55, 0.52, 0.47, 1), 0.0), "verde_a": ("", (0.18, 0.55, 0.38, 1), 0.0),
    "ouro_a": ("", (0.92, 0.72, 0.2, 1), 0.0), "vm_a": ("", (0.7, 0.18, 0.2, 1), 0.0), "azul_m": ("", (0.2, 0.34, 0.62, 1), 0.0), "branco_m": ("", (0.93, 0.93, 0.95, 1), 0.0),
})


def modelo_torre(m):
    """Torre de vigia/artilharia: base larga de pedra, fuste, plataforma com ameias e dois canhões."""
    m.bloco(-7.0, 7.0, -7.0, 7.0, 0.0, 14.0, "pedra_a")
    m.bloco(-8.0, 8.0, -8.0, 8.0, 14.0, 15.2, "pedra_a2")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 7.2 - 0.9, sx * 7.2 + 0.9, sy * 7.2 - 0.9, sy * 7.2 + 0.9, 15.2, 17.0, "pedra_a", col=False)
    for k in (-1, 1):
        m.bloco(k * 3.0 - 0.8, k * 3.0 + 0.8, -11.0, -6.0, 15.4, 17.0, "pedra_a2", col=False)   # canhões
    m.bloco(-5.0, 5.0, -5.0, 5.0, 15.2, 20.0, "pedra_a")
    m.bloco(-6.0, 6.0, -6.0, 6.0, 20.0, 21.0, "azul_m", col=False)
    m.bloco(-2.0, 2.0, -7.2, -6.8, 1.0, 5.0, "tronco_a2", col=False)


def modelo_barraca(m):
    """Barraca/depósito militar: caixa baixa com telhado inclinado em degraus e bandeira azul."""
    m.bloco(-6.0, 6.0, -5.0, 5.0, 0.0, 5.0, "pedra_a")
    for k in range(3):
        q = 6.6 - k * 1.8
        m.bloco(-q, q, -q * 0.85, q * 0.85, 5.0 + k * 1.0, 6.0 + k * 1.0, "azul_m", col=False)
    m.bloco(-1.5, 1.5, -5.2, -4.8, 0.0, 3.4, "tronco_a2", col=False)
    m.bloco(-0.15, 0.15, -0.15, 0.15, 8.0, 12.0, "pedra_a2", col=False)
    m.bloco(0.15, 2.4, -0.1, 0.1, 10.0, 12.0, "branco_m", col=False)


def modelo_praca(m):
    """Praça central: lajes, grande plataforma elevada com escada e muretas, colunas nas quatro pontas."""
    R = 26.0
    m.bloco(-R, R, -R, R, -0.2, 0.3, "pedra_a")
    m.bloco(-9.0, 9.0, -9.0, 9.0, 0.3, 4.5, "pedra_a2")
    m.bloco(-10.0, 10.0, -10.0, 10.0, 4.5, 5.2, "pedra_a")
    m.bloco(-3.0, 3.0, -15.0, -9.0, 0.3, 2.0, "pedra_a2")     # escada em dois degraus
    m.bloco(-3.0, 3.0, -12.0, -9.0, 2.0, 3.6, "pedra_a2", col=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 22.0 - 1.0, sx * 22.0 + 1.0, sy * 22.0 - 1.0, sy * 22.0 + 1.0, 0.3, 10.0, "pedra_a")
            m.bloco(sx * 22.0 - 1.5, sx * 22.0 + 1.5, sy * 22.0 - 1.5, sy * 22.0 + 1.5, 10.0, 10.8, "azul_m", col=False)
    for sx in (-1, 1):
        m.bloco(sx * 9.5 - 0.4, sx * 9.5 + 0.4, -9.5, 9.5, 5.2, 6.4, "pedra_a2", col=False)


def modelo_quartel(m):
    """Quartel-general: prédio largo de blocos, escadaria frontal, pórtico de colunas, torre central e telhado azul."""
    m.bloco(-22.0, 22.0, -15.0, 15.0, 0.0, 1.0, "pedra_a2")
    m.bloco(-18.0, 18.0, -11.0, 11.0, 1.0, 14.0, "pedra_a")
    m.bloco(-24.0, 24.0, -3.0, 3.0, 1.0, 10.0, "pedra_a")
    for x in range(-14, 15, 4):
        m.bloco(x - 0.7, x + 0.7, -12.5, -11.1, 1.0, 13.0, "branco_m", col=False)
    m.bloco(-16.0, 16.0, -13.5, -10.0, 13.0, 14.4, "pedra_a2", col=False)
    for k in range(4):
        q = 17.0 - k * 3.0
        m.bloco(-q, q, -q * 0.6, q * 0.6, 14.0 + k * 1.2, 15.2 + k * 1.2, "azul_m", col=(k < 1))
    m.bloco(-4.0, 4.0, -4.0, 4.0, 18.8, 26.0, "pedra_a")
    m.bloco(-5.0, 5.0, -5.0, 5.0, 26.0, 27.0, "azul_m", col=False)
    m.bloco(-0.2, 0.2, -0.2, 0.2, 27.0, 31.0, "pedra_a2", col=False)
    m.bloco(0.2, 3.5, -0.1, 0.1, 28.0, 31.0, "branco_m", col=False)
    m.bloco(-5.0, 5.0, -18.0, -13.0, 0.0, 1.0, "pedra_a")
    m.bloco(-2.0, 2.0, -11.2, -10.8, 1.0, 8.0, "tronco_a2", col=False)


MODELOS = {"mf_torre": modelo_torre, "mf_barraca": modelo_barraca, "mf_praca": modelo_praca, "mf_quartel": modelo_quartel}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
