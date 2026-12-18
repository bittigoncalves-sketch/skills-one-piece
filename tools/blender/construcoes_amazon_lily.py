"""AMAZON LILY (21ª parada) — 11/12/2026. Cenário em caixas voxel, árvores gigantes com casas, palácio-templo e arena (arquitetura original; folhas #551 pendentes); kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_amazon_lily.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "amazon_lily", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "amazon_lily")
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
    "ouro_a": ("", (0.92, 0.72, 0.2, 1), 0.0), "vm_a": ("", (0.7, 0.18, 0.2, 1), 0.0), "telha_a": ("", (0.66, 0.16, 0.12, 1), 0.0), "creme_a": ("", (0.9, 0.84, 0.66, 1), 0.0),
})


def modelo_arvore(m):
    """Árvore gigante com plataforma: tronco largo, copa em camadas e plataforma de madeira com cabana no meio."""
    m.bloco(-4.0, 4.0, -4.0, 4.0, 0.0, 30.0, "tronco_a")
    for sx in (-1, 1):
        m.bloco(sx * 5.0 - 1.2, sx * 5.0 + 1.2, -1.2, 1.2, 0.0, 6.0, "tronco_a2", col=False)
        m.bloco(-1.2, 1.2, sx * 5.0 - 1.2, sx * 5.0 + 1.2, 0.0, 6.0, "tronco_a2", col=False)
    m.bloco(-9.0, 9.0, -9.0, 9.0, 14.0, 14.8, "tronco_a2")                       # plataforma
    m.bloco(-4.5, 4.5, -4.5, 4.5, 14.8, 19.0, "palha_a")
    m.bloco(-5.5, 5.5, -5.5, 5.5, 19.0, 20.0, "folha_a2", col=False)
    m.bloco(-10.5, -6.5, -2.0, 2.0, 22.0, 23.0, "tronco_a2", col=False)           # ponte de corda / varanda
    m.bloco(-12.0, -8.0, -2.0, 2.0, 23.0, 27.0, "palha_a", col=False)
    for k, (q, z) in enumerate(((14.0, 26.0), (11.0, 29.5), (7.5, 33.0), (4.0, 36.0))):
        m.bloco(-q, q, -q, q, z, z + 3.0, "folha_a" if k % 2 == 0 else "folha_a2", col=False)


def modelo_cabana(m):
    """Cabana de palha sobre pilotis, com escada e varanda."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 4.0 - 0.4, sx * 4.0 + 0.4, sy * 4.0 - 0.4, sy * 4.0 + 0.4, 0.0, 3.0, "tronco_a2", col=False)
    m.bloco(-5.0, 5.0, -5.0, 5.0, 3.0, 3.6, "tronco_a")
    m.bloco(-4.0, 4.0, -4.0, 4.0, 3.6, 8.0, "palha_a")
    for k in range(4):
        q = 5.4 - k * 1.2
        m.bloco(-q, q, -q, q, 8.0 + k * 1.0, 9.0 + k * 1.0, "folha_a2", col=False)
    m.bloco(-1.0, 1.0, -4.2, -3.8, 3.6, 6.4, "tronco_a2", col=False)
    m.bloco(-1.2, 1.2, -9.0, -5.0, 0.0, 3.6, "tronco_a", col=False)               # escada


def modelo_palacio(m):
    """Palácio-templo (folha A1): base de pedra em terraço, salão creme com colunata, telhado vermelho em 5 camadas,
    alas laterais com telhados menores e duas serpentes de pedra ladeando a escadaria."""
    m.bloco(-22.0, 22.0, -17.0, 17.0, 0.0, 1.4, "pedra_a2")
    m.bloco(-19.0, 19.0, -14.0, 14.0, 1.4, 3.0, "pedra_a")
    m.bloco(-13.0, 13.0, -10.0, 10.0, 3.0, 13.0, "creme_a")
    for x in range(-12, 13, 4):
        m.bloco(x - 0.7, x + 0.7, -12.0, -10.6, 3.0, 12.0, "creme_a", col=False)
    m.bloco(-15.0, 15.0, -13.5, -9.0, 12.0, 13.0, "ouro_a", col=False)
    for k in range(5):                                                           # telhado vermelho escalonado
        q = 15.0 - k * 2.6
        m.bloco(-q, q, -q * 0.7, q * 0.7, 13.0 + k * 1.5, 14.5 + k * 1.5, "telha_a", col=(k < 2))
    m.bloco(-0.3, 0.3, -0.3, 0.3, 20.5, 23.0, "ouro_a", col=False)
    for sx in (-1, 1):                                                           # alas com telhado menor
        m.bloco(sx * 17.0 - 3.0, sx * 17.0 + 3.0, -8.0, 8.0, 3.0, 8.0, "creme_a")
        for k in range(2):
            q = 4.2 - k * 1.8
            m.bloco(sx * 17.0 - q, sx * 17.0 + q, -q * 1.6, q * 1.6, 8.0 + k, 9.0 + k, "telha_a", col=False)
    for sx in (-1, 1):                                                           # serpentes de pedra
        m.bloco(sx * 6.0 - 1.2, sx * 6.0 + 1.2, -17.0, -14.6, 1.4, 6.0, "creme_a")
        m.bloco(sx * 6.0 - 1.6, sx * 6.0 + 1.6, -17.4, -14.2, 6.0, 9.0, "creme_a", col=False)
        m.bloco(sx * 6.0 - 0.3, sx * 6.0 + 0.3, -17.8, -17.4, 7.6, 8.2, "vm_a", col=False)
    m.bloco(-4.0, 4.0, -26.0, -17.0, 0.0, 1.4, "pedra_a")                       # escadaria
    m.bloco(-3.0, 3.0, -21.0, -17.0, 1.4, 2.4, "pedra_a", col=False)
    m.bloco(-2.0, 2.0, -10.2, -9.8, 3.0, 9.0, "ouro_a", col=False)              # portal dourado


def modelo_arena(m):
    """Arena (folha A3): anel de arquibancadas em degraus, muro de pedra, pavilhões de telha vermelha nos cantos e
    duas grandes serpentes de pedra à entrada sul."""
    R = 24.0
    m.bloco(-R, R, -R, R, -0.2, 0.2, "palha_a")
    for k in range(4):
        d = R - 2.0 + k * 1.8
        z = 0.2 + k * 1.4
        m.bloco(-R - k * 1.8 - 2.0, R + k * 1.8 + 2.0, d, d + 1.8, z, z + 1.4, "pedra_a")
        m.bloco(-R - k * 1.8 - 2.0, R + k * 1.8 + 2.0, -d - 1.8, -d, z, z + 1.4, "pedra_a") if k > 0 else None
        m.bloco(d, d + 1.8, -R - k * 1.8 - 2.0, R + k * 1.8 + 2.0, z, z + 1.4, "pedra_a")
        m.bloco(-d - 1.8, -d, -R - k * 1.8 - 2.0, R + k * 1.8 + 2.0, z, z + 1.4, "pedra_a")
    m.bloco(-8.0, -2.0, -R - 7.0, -R + 0.4, 0.2, 5.0, "pedra_a") if False else None
    for sx in (-1, 1):                                                           # pavilhões nos cantos
        for sy in (-1, 1):
            cx, cy = sx * (R + 6.0), sy * (R + 6.0)
            m.bloco(cx - 1.6, cx + 1.6, cy - 1.6, cy + 1.6, 0.2, 7.0, "tronco_a2")
            m.bloco(cx - 3.2, cx + 3.2, cy - 3.2, cy + 3.2, 7.0, 8.0, "telha_a", col=False)
            m.bloco(cx - 1.8, cx + 1.8, cy - 1.8, cy + 1.8, 8.0, 9.2, "telha_a", col=False)
    for sx in (-1, 1):                                                           # serpentes de entrada
        m.bloco(sx * 7.0 - 1.6, sx * 7.0 + 1.6, -R - 3.0, -R + 0.5, 0.2, 7.0, "creme_a")
        m.bloco(sx * 7.0 - 2.2, sx * 7.0 + 2.2, -R - 3.6, -R + 0.5, 7.0, 10.5, "creme_a", col=False)
        m.bloco(sx * 7.0 - 0.3, sx * 7.0 + 0.3, -R - 4.0, -R - 3.6, 9.0, 9.6, "vm_a", col=False)
    m.bloco(-2.5, 2.5, -R - 1.0, -R + 3.0, 0.2, 0.7, "pedra_a2", col=False)
    m.bloco(-5.0, 5.0, -5.0, 5.0, 0.2, 0.5, "pedra_a2", col=False)             # centro do ringue


MODELOS = {"am_arvore": modelo_arvore, "am_cabana": modelo_cabana, "am_palacio": modelo_palacio, "am_arena": modelo_arena}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
