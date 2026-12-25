"""LITTLE GARDEN (12ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_little_garden.py [-- --previa]

Folhas do Codex em art_src/references/littlegarden_codex/. FRENTE em −Y.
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "little_garden", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "little_garden")
PALETA.update({
    "palha": ("", (0.78, 0.6, 0.12, 1), 0.0), "palha2": ("", (0.65, 0.48, 0.08, 1), 0.0),
    "tronco": ("", (0.36, 0.2, 0.08, 1), 0.0), "tronco2": ("", (0.27, 0.14, 0.05, 1), 0.0),
    "pedra_g": ("", (0.5, 0.5, 0.48, 1), 0.0), "pedra_g2": ("", (0.38, 0.38, 0.37, 1), 0.0),
    "corda": ("", (0.8, 0.68, 0.38, 1), 0.0), "marfim": ("", (0.9, 0.86, 0.7, 1), 0.0),
    "ferro_g": ("", (0.05, 0.05, 0.06, 1), 0.0), "barril_g": ("", (0.5, 0.28, 0.08, 1), 0.0),
    "folha_a": ("", (0.12, 0.45, 0.08, 1), 0.0), "folha_b": ("", (0.3, 0.65, 0.12, 1), 0.0),
    "cipo": ("", (0.15, 0.4, 0.1, 1), 0.0), "casca": ("", (0.42, 0.26, 0.11, 1), 0.0),
    "ovo": ("", (0.85, 0.8, 0.65, 1), 0.0), "ovo_m": ("", (0.55, 0.4, 0.28, 1), 0.0),
    "ninho": ("", (0.7, 0.55, 0.2, 1), 0.0), "basalto": ("", (0.17, 0.16, 0.17, 1), 0.0),
    "basalto2": ("", (0.26, 0.24, 0.24, 1), 0.0), "lava": ("", (1.0, 0.35, 0.03, 1), 3.0),
    "fumaca": ("", (0.62, 0.6, 0.6, 1), 0.0),
})


def modelo_casa(m):
    w, d = 26.0, 20.0
    f = -d / 2
    m.bloco(-w / 2, w / 2, f, d / 2, 0.0, 9.0, "pedra_g")
    rng = random.Random(3)
    for _ in range(40):                                  # blocos de pedra em relevo
        x, z = rng.uniform(-w / 2 + 1, w / 2 - 1), rng.uniform(0.5, 8.5)
        m.bloco(x - 1.1, x + 1.1, f - 0.25, f, z - 0.7, z + 0.7, rng.choice(("pedra_g", "pedra_g2")), col=False)
    for x in (-w / 2 + 1, -w / 6, w / 6, w / 2 - 1):     # esteios inclinados
        m.bloco(x - 0.7, x + 0.7, f - 0.5, f + 0.7, 0.0, 12.0, "tronco")
        m.bloco(x - 0.8, x + 0.8, f - 0.6, f + 0.8, 5.0, 5.8, "corda", col=False)
    m.bloco(-3.4, 3.4, f - 0.3, f, 0.0, 8.0, "tronco2", col=False)           # portão
    for s in (-1, 1):
        m.bloco(s * 1.7 - 0.05, s * 1.7 + 0.05, f - 0.4, f - 0.3, 0.0, 8.0, "ferro_g", col=False)
    for k in range(3):
        m.bloco(-3.4, 3.4, f - 0.45, f - 0.3, 1.5 + k * 2.6, 1.9 + k * 2.6, "ferro_g", col=False)
    # telhado de palha em degraus
    n = 0
    z = 9.0
    while z < 21.0:
        sw = w + 3.0 - n * 2.2
        if sw < 1.5:
            break
        m.bloco(-sw / 2, sw / 2, f - 1.2 + n * 0.5, d / 2 + 1.2 - n * 0.5, z, z + 1.6, "palha" if n % 2 else "palha2", col=(n < 2))
        z += 1.6
        n += 1
    m.bloco(-w / 2 - 0.5, w / 2 + 0.5, -0.4, 0.4, z, z + 0.8, "tronco", col=False)   # cumeeira
    for s in (-1, 1):                                    # chifres sobre o portão
        for k in range(4):
            m.bloco(s * (1.0 + k * 0.9) - 0.3, s * (1.0 + k * 0.9) + 0.3, f - 1.0, f - 0.4, 10.0 + (k ** 2) * 0.35, 10.7 + (k ** 2) * 0.35, "marfim", col=False)
    m.bloco(-1.0, 1.0, f - 1.0, f - 0.4, 9.7, 10.4, "marfim", col=False)


def modelo_mesa(m):
    m.bloco(-6.0, 6.0, -3.0, 3.0, 4.2, 5.0, "pedra_g")
    for x in (-5.0, 5.0):
        for y in (-2.0, 2.0):
            m.bloco(x - 0.8, x + 0.8, y - 0.8, y + 0.8, 0.0, 4.2, "pedra_g2")
    for s in (-1, 1):
        m.bloco(-6.0, 6.0, s * 5.0 - 0.8, s * 5.0 + 0.8, 2.0, 2.6, "pedra_g")
        for x in (-5.0, 5.0):
            m.bloco(x - 0.6, x + 0.6, s * 5.0 - 0.6, s * 5.0 + 0.6, 0.0, 2.0, "pedra_g2", col=False)
    rng = random.Random(5)
    for k in range(4):                                   # peças de carne e ossos
        x = -4.5 + k * 3.0
        m.bloco(x - 0.9, x + 0.9, -1.0, 1.0, 5.0, 5.6, "carne" if "carne" in PALETA else "tronco2", col=False)
        m.bloco(x - 1.4, x + 1.4, -0.25, 0.25, 5.2, 5.8, "marfim", col=False)


def modelo_barril(m):
    for z0, z1, r in ((0.0, 1.0, 2.6), (1.0, 5.0, 3.0), (5.0, 6.0, 2.6)):
        m.bloco(-r, r, -r * 0.55, r * 0.55, z0, z1, "barril_g")
        m.bloco(-r * 0.55, r * 0.55, -r, r, z0, z1, "barril_g")
    for z in (1.3, 4.5):
        m.bloco(-3.15, 3.15, -1.9, 1.9, z, z + 0.4, "ferro_g", col=False)
        m.bloco(-1.9, 1.9, -3.15, 3.15, z, z + 0.4, "ferro_g", col=False)


def modelo_ninho(m):
    for r, z in ((9.0, 0.0), (8.0, 0.6), (6.5, 1.2)):
        m.bloco(-r, r, -r * 0.55, r * 0.55, z, z + 0.7, "ninho")
        m.bloco(-r * 0.55, r * 0.55, -r, r, z, z + 0.7, "ninho2" if "ninho2" in PALETA else "palha2")
    for x, y, s in ((0, 0, 1.0), (2.8, 1.2, 0.9), (-2.8, 1.0, 0.95), (0.5, -2.8, 0.9), (-1.2, 2.6, 0.85)):
        m.bloco(x - 1.6 * s, x + 1.6 * s, y - 1.3 * s, y + 1.3 * s, 1.9, 3.4 * s + 1.9, "ovo")
        m.bloco(x - 1.2 * s, x + 1.2 * s, y - 1.0 * s, y + 1.0 * s, 3.4 * s + 1.9, 4.2 * s + 1.9, "ovo", col=False)
        m.bloco(x - 1.0 * s, x + 1.0 * s, y - 1.7 * s, y - 1.2 * s, 2.6, 3.3, "ovo_m", col=False)


def modelo_samambaia(m):
    rng = random.Random(9)
    m.bloco(-1.0, 1.0, -1.0, 1.0, 0.0, 5.0, "casca")
    for k in range(10):
        a = k * math.tau / 10
        for t in range(1, 8):
            r = t * 1.1
            x, y = math.cos(a) * r, math.sin(a) * r
            z = 5.0 + 3.0 * math.sin(t / 7 * 1.9) - t * 0.15
            m.bloco(x - 0.45, x + 0.45, y - 0.45, y + 0.45, z, z + 0.45, "folha_a" if (k + t) % 2 else "folha_b", col=False)
            for s in (-1, 1):
                px, py = x - math.sin(a) * s * 0.9, y + math.cos(a) * s * 0.9
                m.bloco(px - 0.3, px + 0.3, py - 0.3, py + 0.3, z - 0.2, z + 0.25, "folha_b", col=False)


def modelo_arvore(m):
    rng = random.Random(21)
    z = 0.0
    r = 7.0
    while z < 40.0:
        h = 3.0
        for fx, fy in ((1.0, 0.5), (0.85, 0.85), (0.5, 1.0)):
            m.bloco(-r * fx, r * fx, -r * fy, r * fy, z, z + h, rng.choice(("casca", "tronco")), col=z < 8.0)
        z += h
        r = max(3.6, r - 0.2)
    for k in range(10):                                   # raízes
        a = k * math.tau / 10
        for t in range(1, 5):
            rr = 5.0 + t * 2.2
            x, y = math.cos(a) * rr, math.sin(a) * rr
            m.bloco(x - 1.2 + t * 0.15, x + 1.2 - t * 0.15, y - 1.2 + t * 0.15, y + 1.2 - t * 0.15, 0.0, 6.0 - t * 1.3, "casca", col=(t < 3))
    for dx, dy, dz, rr in ((0, 0, 42, 18), (-12, 4, 36, 11), (12, -4, 37, 11), (4, 12, 35, 10), (-4, -12, 38, 10)):
        for k in range(3):
            q = rr * (1.0 - k * 0.22)
            m.bloco(dx - q, dx + q, dy - q * 0.8, dy + q * 0.8, dz + k * 3.2, dz + k * 3.2 + 3.2, "folha_a" if k % 2 == 0 else "folha_b", col=False)
    for k in range(14):                                   # cipós
        a = rng.uniform(0, math.tau)
        x, y = math.cos(a) * rng.uniform(8, 17), math.sin(a) * rng.uniform(8, 14)
        m.bloco(x - 0.2, x + 0.2, y - 0.2, y + 0.2, 26.0 - rng.uniform(0, 8), 41.0, "cipo", col=False)


def modelo_vulcao(m):
    rng = random.Random(77)
    z = -3.0
    rx = 40.0
    while rx > 8.0:
        h = 4.0
        for fx, fy in ((1.0, 0.6), (0.85, 0.85), (0.6, 1.0)):
            m.bloco(-rx * fx, rx * fx, -rx * fy, rx * fy, z, z + h, rng.choice(("basalto", "basalto2")), col=z < 6.0)
        z += h
        rx -= 3.2
    m.bloco(-9.0, 9.0, -9.0, 9.0, z, z + 0.8, "lava", col=False)
    for k in range(6):
        a = k * math.tau / 6
        for t in range(1, 6):
            x, y = math.cos(a) * (8 + t * 3.5), math.sin(a) * (8 + t * 3.5)
            m.bloco(x - 0.6, x + 0.6, y - 0.6, y + 0.6, z - t * 3.2 - 1.0, z - t * 3.2 + 0.4, "lava", col=False)
    for k, (s, dz) in enumerate(((3.0, 2.0), (4.5, 5.0), (6.0, 9.5), (7.0, 15.0))):
        m.bloco(-s, s, -s, s, z + 0.8 + dz, z + 0.8 + dz + s, "fumaca", col=False)


MODELOS = {"lgd_casa": modelo_casa, "lgd_mesa": modelo_mesa, "lgd_barril": modelo_barril, "lgd_ninho": modelo_ninho,
           "lgd_samambaia": modelo_samambaia, "lgd_arvore": modelo_arvore, "lgd_vulcao": modelo_vulcao}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
