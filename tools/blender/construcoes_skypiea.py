"""SKYPIEA (16ª parada) — 11/12/2026. Cenário em caixas voxel; kit de `construcoes_orange_town.py`. Folhas do Codex #542 (art_src/references/skypiea_codex/): casa de concha, feijoeiro com plataforma, altar do sino.

    blender -b --python tools/blender/construcoes_skypiea.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "skypiea", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "skypiea")
PALETA.update({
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


def modelo_concha(m, mat="concha_r"):
    m.bloco(-4.2, 4.2, -3.6, 3.6, 0.0, 0.6, "nuvem_s")
    m.bloco(-3.0, 3.0, -2.6, 2.6, 0.6, 3.0, "concha_c")                   # parede branca
    m.bloco(-0.8, 0.8, -2.7, -2.6, 0.6, 2.4, "tora_j2", col=False)         # porta
    for sx in (-1, 1):
        m.bloco(sx * 1.8 - 0.4, sx * 1.8 + 0.4, -2.7, -2.6, 1.4, 2.2, "concha_b", col=False)
    for k in range(5):                                                      # cúpula de concha, em degraus
        q = 3.4 - k * 0.6
        m.bloco(-q, q, -q * 0.9, q * 0.9, 3.0 + k * 0.7, 3.7 + k * 0.7, mat, col=(k < 2))
    for k in range(-2, 3):                                                  # nervuras
        m.bloco(k * 0.9 - 0.08, k * 0.9 + 0.08, -2.9, -2.5, 3.0, 4.6 - abs(k) * 0.3, "concha_c", col=False)


def modelo_concha_r(m): modelo_concha(m, "concha_r")
def modelo_concha_a(m): modelo_concha(m, "concha_a")
def modelo_concha_b(m): modelo_concha(m, "concha_b")
def modelo_concha_l(m): modelo_concha(m, "concha_l")


def modelo_feijoeiro(m):
    rng = random.Random(21)
    m.bloco(-5.0, 5.0, -5.0, 5.0, 0.0, 1.0, "pedra_j2")
    H = 42.0
    for k in range(28):                                                     # caule enrolado
        z = k * H / 28.0
        a = k * 0.55
        for off in (0.0, 2.1, 4.2):
            x, y = math.cos(a + off) * 2.2, math.sin(a + off) * 2.2
            r = 1.5 - k * 0.012
            m.bloco(x - r, x + r, y - r, y + r, z, z + H / 28.0 + 0.2, "cipo_s", col=(k < 8 and off == 0.0))
    m.bloco(-2.2, 2.2, -2.2, 2.2, 1.0, H, "cipo_s")                         # núcleo
    for k in range(7):                                                      # folhas grandes
        a, z = k * 2.4, 5.0 + k * 5.5
        x, y = math.cos(a) * 6.0, math.sin(a) * 6.0
        m.bloco(min(0, x) - 2.0, max(0, x) + 2.0, min(0, y) - 2.0, max(0, y) + 2.0, z, z + 0.5, "folha_s", col=False)
    for k in range(18):                                                     # rampa espiral de madeira
        a = k * 0.5 + 0.8
        x, y = math.cos(a) * 3.8, math.sin(a) * 3.8
        m.bloco(x - 1.0, x + 1.0, y - 1.0, y + 1.0, 2.0 + k * 2.1, 2.5 + k * 2.1, "tora_j", col=False)
    m.bloco(-8.0, 8.0, -8.0, 8.0, H, H + 0.7, "tora_j")                     # plataforma no topo
    for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        m.bloco(sx * 7.4 - 0.15, sx * 7.4 + 0.15, sy * 7.4 - 0.15, sy * 7.4 + 0.15, H + 0.7, H + 1.9, "tora_j2", col=False)
    for sx in (-1, 1):
        m.bloco(sx * 7.5 - 0.1, sx * 7.5 + 0.1, -7.5, 7.5, H + 1.5, H + 1.8, "tora_j2", col=False)
        m.bloco(-7.5, 7.5, sx * 7.5 - 0.1, sx * 7.5 + 0.1, H + 1.5, H + 1.8, "tora_j2", col=False)
    for x, y in ((-4.0, 0.0), (4.0, 0.0)):                                  # dois mirantes
        m.bloco(x - 1.6, x + 1.6, y - 1.6, y + 1.6, H + 0.7, H + 3.0, "tora_j2", col=False)
        m.bloco(x - 2.0, x + 2.0, y - 2.0, y + 2.0, H + 3.0, H + 3.6, "telha_t2", col=False)


def modelo_coluna(m):
    H = 40.0
    for k in range(20):                                              # coluna d'água em espiral, estreitando para o alto
        z = k * H / 20.0
        r = 4.0 - k * 0.08
        a = k * 0.7
        for off in (0.0, 3.14):
            x, y = math.cos(a + off) * 1.2, math.sin(a + off) * 1.2
            m.bloco(x - r, x + r, y - r, y + r, z, z + H / 20.0 + 0.1, "agua_k" if k % 2 == 0 else "espuma_k", col=False)
    m.bloco(-7.0, 7.0, -7.0, 7.0, -0.3, 0.6, "espuma_k", col=False)    # espuma na base
    m.bloco(-5.0, 5.0, -5.0, 5.0, 0.6, 1.4, "agua_k", col=False)


def modelo_altar(m):
    for k in range(4):                                                      # base em degraus de ouro
        q = 12.0 - k * 1.6
        m.bloco(-q, q, -q * 0.85, q * 0.85, k * 1.1, (k + 1) * 1.1, "ouro_j2" if k % 2 else "pedra_j")
    for k in range(6):                                                      # escadaria frontal
        m.bloco(-2.4, 2.4, -10.2 - (5 - k) * 0.8, -9.4 - (5 - k) * 0.8 + 0.8, 0.0, 0.7 * (k + 1), "pedra_j", col=False)
    z = 4.4
    for x in (-4.6, 4.6):                                                   # torres douradas
        m.bloco(x - 1.4, x + 1.4, -1.4, 1.4, z, z + 9.0, "ouro_j")
        m.bloco(x - 1.0, x + 1.0, -1.0, 1.0, z + 9.0, z + 11.0, "ouro_j2")
    m.bloco(-5.4, 5.4, -0.8, 0.8, z + 10.4, z + 11.6, "ouro_j")
    for q, zz in ((2.6, 8.0), (3.2, 9.4), (3.4, 11.0), (2.8, 12.4), (1.6, 13.6)):   # o sino
        m.bloco(-q, q, -q, q, zz - 4.0, zz - 4.0 + 1.5, "ouro_j", col=False)
    for x, y in ((-10.0, -6.0), (9.5, -4.5), (-9.0, 6.0)):                  # colunas em ruína
        m.bloco(x - 0.6, x + 0.6, y - 0.6, y + 0.6, 4.4, 4.4 + 4.0, "pedra_j")
    for k in range(8):
        x, y = random.Random(k).uniform(-9, 9), random.Random(k + 9).uniform(-8, 8)
        m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 4.4, 4.7, "musgo", col=False)


MODELOS = {"sk_coluna": modelo_coluna, "sk_concha_r": modelo_concha_r, "sk_concha_a": modelo_concha_a, "sk_concha_b": modelo_concha_b,
    "sk_concha_l": modelo_concha_l, "sk_feijoeiro": modelo_feijoeiro, "sk_altar": modelo_altar}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
