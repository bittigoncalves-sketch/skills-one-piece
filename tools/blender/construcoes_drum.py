"""DRUM ISLAND (13ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_drum.py [-- --previa]

Folhas do Codex em art_src/references/drum_codex/. FRENTE em −Y.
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "drum", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "drum")
PALETA.update({
    "neve_t": ("", (0.92, 0.95, 0.98, 1), 0.0), "neve_t2": ("", (0.8, 0.86, 0.93, 1), 0.0),
    "pedra_n": ("", (0.45, 0.46, 0.5, 1), 0.0), "pedra_n2": ("", (0.35, 0.36, 0.4, 1), 0.0),
    "viga_n": ("", (0.28, 0.15, 0.06, 1), 0.0), "porta_n": ("", (0.4, 0.22, 0.08, 1), 0.0),
    "luz_n": ("", (1.0, 0.7, 0.2, 1), 2.5), "rosa_c": ("", (0.85, 0.55, 0.52, 1), 0.0),
    "rosa_c2": ("", (0.72, 0.42, 0.4, 1), 0.0), "azul_t": ("", (0.12, 0.3, 0.55, 1), 0.0),
    "bandeira": ("", (0.9, 0.9, 0.92, 1), 0.0), "ouro_n": ("", (0.9, 0.62, 0.1, 1), 0.0),
    "gelo_n": ("", (0.55, 0.8, 0.95, 1), 0.0), "tronco_s": ("", (0.38, 0.22, 0.1, 1), 0.0),
    "sakura": ("", (0.95, 0.55, 0.7, 1), 0.0), "sakura2": ("", (1.0, 0.72, 0.82, 1), 0.0),
    "sakura3": ("", (0.85, 0.4, 0.58, 1), 0.0),
})


def janela_n(m, x, y, z, ny=-1, w=0.9, h=1.1):
    m.bloco(x - w / 2, x + w / 2, y + ny * 0.1 if ny < 0 else y, y if ny < 0 else y + 0.1, z, z + h, "viga_n", col=False)
    m.bloco(x - w / 2 + 0.1, x + w / 2 - 0.1, y + ny * 0.14 if ny < 0 else y, y if ny < 0 else y + 0.14, z + 0.1, z + h - 0.1, "luz_n", col=False)


def telhado_neve(m, w, d, z0, corte=0.75, passo=0.7):
    """Telhado de duas águas em degraus, coberto de neve; cumeeira ao longo do eixo Y."""
    n, z = 0, z0
    while True:
        sw = w + 0.8 - n * 2 * corte
        if sw < 0.4:
            break
        m.bloco(-sw / 2, sw / 2, -d / 2 - 0.5, d / 2 + 0.5, z, z + passo, "viga_n" if n == 0 else ("neve_t" if n % 2 else "neve_t2"), col=(n < 2))
        z += passo
        n += 1
    return z


def modelo_casa(m):
    w, d = 7.0, 8.0
    f = -d / 2
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, f - 0.2, d / 2 + 0.2, 0.0, 0.5, "neve_t")
    m.bloco(-w / 2, w / 2, f, d / 2, 0.5, 4.0, "pedra_n")
    rng = random.Random(1)
    for _ in range(18):
        x, z = rng.uniform(-w / 2 + 0.6, w / 2 - 0.6), rng.uniform(0.9, 3.6)
        m.bloco(x - 0.5, x + 0.5, f - 0.12, f, z - 0.3, z + 0.3, rng.choice(("pedra_n", "pedra_n2")), col=False)
    for x in (-w / 2, w / 2):
        for y in (f, d / 2):
            m.bloco(x - 0.2, x + 0.2, y - 0.1, y + 0.1, 0.5, 4.0, "viga_n", col=False)
    m.bloco(-0.8, 0.8, f - 0.14, f, 0.5, 2.7, "porta_n", col=False)
    for s in (-1, 1):
        janela_n(m, s * 2.3, f, 1.7)
        janela_n(m, s * 2.3, d / 2, 1.7, ny=1)
    topo = telhado_neve(m, w, d, 4.0)
    m.bloco(1.5, 2.6, 0.6, 1.7, 4.2, topo + 1.2, "pedra_n2")                     # chaminé
    m.bloco(1.4, 2.7, 0.5, 1.8, topo + 1.2, topo + 1.6, "neve_t", col=False)


def modelo_igreja(m):
    w, d = 8.0, 12.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 0.5, "neve_t")
    m.bloco(-w / 2, w / 2, f, d / 2, 0.5, 5.0, "pedra_n")
    for x in (-w / 2, w / 2):
        for y in (f, -d / 6, d / 6, d / 2):
            m.bloco(x - 0.2, x + 0.2, y - 0.1, y + 0.1, 0.5, 5.0, "viga_n", col=False)
    m.bloco(-1.0, 1.0, f - 0.14, f, 0.5, 3.4, "porta_n", col=False)
    m.bloco(-0.5, 0.5, f - 0.08, f, 3.4, 4.4, "luz_n", col=False)
    for s in (-1, 1):
        janela_n(m, s * 2.6, f, 1.9, h=1.7)
    topo = telhado_neve(m, w, d, 5.0)
    m.bloco(-1.4, 1.4, f - 0.4, f + 2.4, 5.0, 9.0, "pedra_n")                  # campanário
    m.bloco(-0.6, 0.6, f + 0.0, f + 1.8, 7.0, 8.2, "ouro_n", col=False)
    m.bloco(-1.6, 1.6, f - 0.6, f + 2.6, 9.0, 9.8, "neve_t", col=False)
    m.bloco(-1.2, 1.2, f - 0.2, f + 2.2, 9.8, 10.6, "viga_n", col=False)
    m.bloco(-0.2, 0.2, f + 0.8, f + 1.2, 10.6, 12.6, "viga_n", col=False)
    m.bloco(-1.0, 1.0, f + 0.8, f + 1.2, 11.4, 11.9, "viga_n", col=False)


def torre(m, cx, cy, r, z0, z1):
    for fx, fy in ((1.0, 0.6), (0.8, 0.8), (0.6, 1.0)):
        m.bloco(cx - r * fx, cx + r * fx, cy - r * fy, cy + r * fy, z0, z1, "rosa_c")
    for k in range(3):
        q = r * (1.15 - k * 0.38)
        m.bloco(cx - q, cx + q, cy - q, cy + q, z1 + k * 1.0, z1 + k * 1.0 + 1.0, "azul_t", col=False)
    m.bloco(cx - 0.12, cx + 0.12, cy - 0.12, cy + 0.12, z1 + 3.0, z1 + 5.2, "viga_n", col=False)
    m.bloco(cx, cx + 1.6, cy - 0.05, cy + 0.05, z1 + 4.2, z1 + 5.2, "bandeira", col=False)


def modelo_castelo(m):
    w, d, h = 36.0, 16.0, 11.0
    m.bloco(-w / 2 - 1.0, w / 2 + 1.0, -d / 2 - 1.0, d / 2 + 1.0, 0.0, 1.0, "neve_t")
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, 1.0, h, "rosa_c")
    for i in range(10):                                           # ameias
        x = -w / 2 + 1.8 + i * (w - 3.6) / 9
        m.bloco(x - 0.8, x + 0.8, -d / 2 - 0.3, -d / 2 + 0.7, h, h + 1.2, "rosa_c2")
        m.bloco(x - 0.8, x + 0.8, d / 2 - 0.7, d / 2 + 0.3, h, h + 1.2, "rosa_c2")
    for fx, fy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        torre(m, fx * (w / 2 - 0.5), fy * (d / 2 - 0.5), 3.0, 1.0, 17.0)
    torre(m, 0.0, 0.0, 5.0, 1.0, 21.0)                            # torre central
    m.bloco(-3.0, 3.0, -d / 2 - 0.6, -d / 2 + 0.2, 1.0, 8.0, "viga_n")           # portão
    m.bloco(-2.2, 2.2, -d / 2 - 0.7, -d / 2 - 0.5, 1.0, 6.5, "porta_n", col=False)
    for x in (-12, -7, 7, 12):
        for z in (4.5,):
            m.bloco(x - 0.7, x + 0.7, -d / 2 - 0.1, -d / 2, z, z + 2.2, "luz_n", col=False)
    m.bloco(-w / 2, w / 2, -d / 2 - 0.6, -d / 2, h - 0.2, h + 0.4, "neve_t", col=False)
    for i in range(8):                                            # gelo pendurado na base
        x = -w / 2 + 2 + i * (w - 4) / 7
        m.bloco(x - 0.4, x + 0.4, -d / 2 - 1.1, -d / 2 - 0.5, 0.0, 1.0 + (i % 3), "gelo_n", col=False)


def modelo_sakura(m):
    rng = random.Random(8)
    z = 0.0
    r = 3.4
    while z < 10.0:
        for fx, fy in ((1.0, 0.6), (0.8, 0.8), (0.6, 1.0)):
            m.bloco(-r * fx, r * fx, -r * fy, r * fy, z, z + 1.6, "tronco_s", col=z < 5.0)
        z += 1.6
        r = max(2.0, r - 0.15)
    for k in range(8):
        a = k * math.tau / 8
        for t in range(1, 4):
            x, y = math.cos(a) * (2.0 + t * 2.2), math.sin(a) * (2.0 + t * 2.2)
            m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 9.0 + t * 1.3, 10.4 + t * 1.3, "tronco_s", col=False)
    for dx, dy, dz, rr in ((0, 0, 17, 10), (-8, 3, 14, 7), (8, -3, 14.5, 7), (3, 8, 13.5, 6.5), (-3, -8, 15, 6.5), (0, 0, 21, 6)):
        for k in range(3):
            q = rr * (1.0 - k * 0.2)
            m.bloco(dx - q, dx + q, dy - q * 0.85, dy + q * 0.85, dz + k * 2.4, dz + k * 2.4 + 2.4, rng.choice(("sakura", "sakura2", "sakura3")), col=False)
    for k in range(10):                                            # pétalas na neve
        a = rng.uniform(0, math.tau)
        d = rng.uniform(5, 12)
        x, y = math.cos(a) * d, math.sin(a) * d
        m.bloco(x - 0.6, x + 0.6, y - 0.6, y + 0.6, 0.0, 0.15, "sakura2", col=False)


MODELOS = {"drm_casa": modelo_casa, "drm_igreja": modelo_igreja, "drm_castelo": modelo_castelo, "drm_sakura": modelo_sakura}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
