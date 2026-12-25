"""JAYA (15ª parada) — 11/12/2026. Cenário em caixas voxel; kit de `construcoes_orange_town.py`. Sem folhas do Codex ainda (pedido #539):
formas inspiradas no enredo (sino sobre estaca, cabana com mastro, cadafalso, ruína de ouro), a revisar quando as folhas chegarem.

    blender -b --python tools/blender/construcoes_jaya.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "jaya", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "jaya")
PALETA.update({
    "ouro_j": ("", (0.95, 0.72, 0.12, 1), 1.2), "ouro_j2": ("", (0.7, 0.5, 0.08, 1), 0.0),
    "pedra_j": ("", (0.45, 0.45, 0.42, 1), 0.0), "pedra_j2": ("", (0.32, 0.32, 0.3, 1), 0.0),
    "tora_j": ("", (0.4, 0.24, 0.1, 1), 0.0), "tora_j2": ("", (0.3, 0.17, 0.07, 1), 0.0),
    "pano_j": ("", (0.85, 0.82, 0.7, 1), 0.0), "ferro_j": ("", (0.08, 0.08, 0.09, 1), 0.0),
    "musgo": ("", (0.18, 0.4, 0.14, 1), 0.0), "letra_j": ("", (0.55, 0.12, 0.08, 1), 0.0),
    "telha_t": ("", (0.62, 0.2, 0.12, 1), 0.0), "telha_t2": ("", (0.5, 0.15, 0.1, 1), 0.0),
})


def modelo_sino(m):
    for k in range(4):                                              # base de rocha
        q = 5.5 - k * 0.9
        m.bloco(-q, q, -q * 0.8, q * 0.8, k * 0.9, (k + 1) * 0.9, "pedra_j" if k % 2 == 0 else "pedra_j2")
    for x in (-2.6, 2.6):                                            # pórtico de madeira
        m.bloco(x - 0.4, x + 0.4, -0.4, 0.4, 3.6, 12.0, "tora_j")
        m.bloco(x - 0.6, x + 0.6, -0.6, 0.6, 3.6, 4.4, "tora_j2", col=False)
    m.bloco(-3.4, 3.4, -0.45, 0.45, 12.0, 12.9, "tora_j2")
    for sx in (-1, 1):                                               # escoras diagonais
        for k in range(4):
            m.bloco(sx * (2.6 - k * 0.5) - 0.2, sx * (2.6 - k * 0.5) + 0.2, -0.2, 0.2, 11.0 - k * 0.5 - 0.0, 11.5 - k * 0.5, "tora_j2", col=False)
    m.bloco(-0.12, 0.12, -0.12, 0.12, 10.6, 12.0, "ferro_j", col=False)
    for q, z in ((1.6, 8.2), (2.0, 8.9), (1.7, 9.6), (1.0, 10.3)):    # sino dourado
        m.bloco(-q, q, -q, q, z, z + 0.7, "ouro_j", col=False)
    m.bloco(-0.35, 0.35, -0.35, 0.35, 7.5, 8.2, "ferro_j", col=False)
    m.bloco(-6.0, -2.5, 6.5, 8.2, 0.0, 0.9, "tora_j", col=False)      # jangada de bambu na água
    for k in range(5):
        m.bloco(-6.0, -2.5, 6.5 + k * 0.35, 6.8 + k * 0.35, 0.9, 1.2, "tora_j2", col=False)


def modelo_bar(m):
    w, d = 11.0, 8.0
    f = -d / 2
    m.bloco(-w / 2 - 0.4, w / 2 + 0.4, f - 2.2, d / 2 + 0.4, 0.0, 0.5, "pedra_j2")
    z, i = 0.5, 0
    while z < 4.4:
        m.bloco(-w / 2, w / 2, f, d / 2, z, z + 0.6, "tora_j" if i % 2 == 0 else "pano_j")
        z, i = z + 0.6, i + 1
    m.bloco(-w / 2 + 0.6, w / 2 - 0.6, f + 0.5, d / 2 - 0.6, 4.4, 8.0, "tora_j2")       # segundo andar torto
    for x in (-w / 2, w / 2):
        for y in (f - 2.0, f):
            m.bloco(x - 0.2, x + 0.2, y - 0.1, y + 0.1, 0.5, 4.4, "tora_j2", col=False)
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 2.2, f, 4.4, 4.8, "tora_j2", col=False)         # varanda de cima
    for x in range(-5, 6, 2):
        m.bloco(x - 0.1, x + 0.1, f - 2.1, f - 1.9, 4.8, 5.8, "tora_j2", col=False)
    m.bloco(-1.2, 1.2, f - 0.14, f, 0.5, 3.3, "ferro_j", col=False)                          # portas de vaivém
    m.bloco(-3.0, 3.0, f - 2.4, f - 2.1, 3.4, 4.4, "pano_j", col=False)
    m.bloco(-1.7, 1.7, f - 2.3, f - 2.1, 4.9, 5.7, "letra_j", col=False)                     # placa BAR
    for s_ in (-1, 1):
        m.bloco(s_ * 3.4 - 0.5, s_ * 3.4 + 0.5, f - 0.14, f, 1.4, 2.6, "ouro_j", col=False)
        m.bloco(s_ * 4.2 - 0.5, s_ * 4.2 + 0.5, f - 1.6, f - 0.7, 0.5, 1.5, "tora_j2")
    n, zz = 0, 8.0
    while True:
        sw = w - 0.4 - n * 2.0
        if sw < 0.5:
            break
        m.bloco(-sw / 2 - 0.3 + n * 0.2, sw / 2 + 0.3 + n * 0.2, f - 0.4, d / 2 + 0.4, zz, zz + 0.7, "telha_t" if n % 2 == 0 else "telha_t2", col=(n < 2))
        zz += 0.7
        n += 1
    m.bloco(2.5, 3.7, 0.5, 1.7, 8.0, 11.4, "pedra_j")                                         # chaminé


def modelo_casa_torta(m):
    w, d = 6.0, 6.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 1.0, "pedra_j")
    for k in range(5):                                                                         # corpo cada vez mais inclinado
        dx = k * 0.25
        m.bloco(-w / 2 + dx, w / 2 + dx, f, d / 2, 1.0 + k * 2.0, 3.0 + k * 2.0, "tora_j" if k % 2 == 0 else "pano_j", col=(k < 2))
    m.bloco(-w / 2 + 1.4, w / 2 + 1.4, f - 0.5, d / 2 + 0.5, 11.0, 11.7, "telha_t")
    m.bloco(-w / 2 + 1.9, w / 2 + 0.9, f - 0.2, d / 2 + 0.2, 11.7, 12.4, "telha_t2", col=False)
    m.bloco(-0.7, 0.7, f - 0.14, f, 1.0, 3.0, "tora_j2", col=False)
    for k in range(3):
        m.bloco(-w / 2 - 0.4 + 0.3 * k, -w / 2 - 0.1 + 0.3 * k, f - 0.2, d / 2, 1.0, 9.0 + k * 0.5, "tora_j2", col=False)


def modelo_cabana(m):
    w, d = 12.0, 9.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 0.5, "pedra_j2")
    z = 0.5
    i = 0
    while z < 4.5:                                                  # paredes de toras
        m.bloco(-w / 2, w / 2, f, d / 2, z, z + 0.6, "tora_j" if i % 2 == 0 else "tora_j2")
        z += 0.6
        i += 1
    m.bloco(-1.0, 1.0, f - 0.15, f, 0.5, 3.2, "tora_j2", col=False)
    for s in (-1, 1):
        m.bloco(s * 3.4 - 0.6, s * 3.4 + 0.6, f - 0.15, f, 1.7, 3.0, "luz_n" if "luz_n" in PALETA else "ouro_j", col=False)
    n, zz = 0, 4.5
    while True:
        sw = w + 1.0 - n * 2.0
        if sw < 0.5:
            break
        m.bloco(-sw / 2, sw / 2, f - 0.6, d / 2 + 0.6, zz, zz + 0.7, "tora_j2" if n % 2 == 0 else "tora_j", col=(n < 2))
        zz += 0.7
        n += 1
    m.bloco(-0.35, 0.35, -0.35, 0.35, zz, zz + 11.0, "tora_j2")       # mastro de navio
    m.bloco(-3.0, 3.0, -0.2, 0.2, zz + 8.0, zz + 8.6, "tora_j2", col=False)
    m.bloco(-2.6, 2.6, -0.1, 0.1, zz + 3.0, zz + 8.0, "pano_j", col=False)   # vela rasgada
    for k in range(5):                                              # escada de entrada
        m.bloco(-1.6, 1.6, f - 0.4 - k * 0.5, f - 0.1, 0.0, 0.5 * (5 - k) * 0.7 + 0.2, "tora_j2")
    for sx in (-1, 1):                                              # canhões na frente
        m.bloco(sx * 4.6 - 0.5, sx * 4.6 + 0.5, f - 2.8, f - 0.6, 0.6, 1.4, "ferro_j")
        m.bloco(sx * 4.6 - 0.9, sx * 4.6 + 0.9, f - 1.8, f - 1.2, 0.0, 0.9, "tora_j")
    m.bloco(w / 2 + 0.8, w / 2 + 3.4, -0.6, 0.6, 0.5, 1.4, "ferro_j")
    m.bloco(w / 2 + 0.2, w / 2 + 1.4, -0.9, 0.9, 0.0, 0.9, "tora_j")


def modelo_cadafalso(m):
    for x in (-5.0, -2.0, 1.0, 4.0):                                # estacas e vigas cruzadas sob a plataforma
        for y in (-3.0, 3.0):
            m.bloco(x - 0.35, x + 0.35, y - 0.35, y + 0.35, 0.0, 3.4, "tora_j2", col=False)
    m.bloco(-5.5, 5.0, -3.4, 3.4, 3.4, 4.0, "tora_j")                # plataforma
    m.bloco(-5.0, 4.5, -0.15, 0.15, 0.6, 3.4, "tora_j2", col=False)  # travessas em X (simplificadas)
    for k in range(6):                                              # escada lateral
        m.bloco(5.0 + k * 0.7, 5.7 + k * 0.7, -1.4, 1.4, 0.0, 3.4 - k * 0.6, "tora_j2")
    for x in (-5.4, 4.9):                                           # corrimão
        m.bloco(x - 0.1, x + 0.1, -3.3, 3.3, 4.0, 4.9, "tora_j2", col=False)
    for y in (-3.3, 3.3):
        m.bloco(-5.4, 4.9, y - 0.1, y + 0.1, 4.6, 4.9, "tora_j2", col=False)
    for x in (-3.5, 2.0):                                           # pórtico
        m.bloco(x - 0.35, x + 0.35, -0.35, 0.35, 4.0, 10.5, "tora_j2", col=False)
    m.bloco(-3.9, 2.4, -0.4, 0.4, 10.0, 10.8, "tora_j2", col=False)
    m.bloco(-0.62, -0.38, -0.12, 0.12, 6.4, 10.0, "pano_j", col=False)      # corda
    m.bloco(-1.0, -0.0, -0.12, 0.12, 5.8, 6.4, "pano_j", col=False)
    for x, y in ((-4.5, -4.5), (-3.9, -4.7)):                        # barris e caixas ao lado
        m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 0.0, 1.1, "tora_j")
    m.bloco(-6.6, -5.6, 1.0, 2.2, 0.0, 1.2, "tora_j2")


def modelo_ruina(m):
    rng = random.Random(7)
    for k in range(4):                                              # penhasco de rocha em degraus
        q = 9.0 - k * 1.3
        m.bloco(-q, q, -q * 0.7, q * 0.7, k * 1.8, (k + 1) * 1.8, "pedra_j" if k % 2 == 0 else "pedra_j2")
    z = 7.2
    for k in range(5):                                              # escadaria dourada
        m.bloco(-1.4, 1.4, 5.5 - k * 0.9, 6.4 - k * 0.9, 0.0, 0.5 * (k + 1), "ouro_j2", col=False)
    for x in (-4.0, 4.0):                                           # pilares e muros dourados
        m.bloco(x - 0.8, x + 0.8, -0.8, 0.8, z, z + 3.6, "ouro_j")
    m.bloco(-4.8, 4.8, -0.8, 0.8, z + 3.6, z + 4.5, "ouro_j")        # lintel do arco
    m.bloco(-2.0, 2.0, -0.8, 0.8, z + 3.6, z + 4.5, "ouro_j2", col=False)
    for x in (-6.5, 6.5):
        m.bloco(x - 0.7, x + 0.7, -1.0, 1.0, z, z + rng.uniform(1.5, 3.0), "ouro_j2")
    for k in range(10):                                             # musgo e pedras soltas
        x, y = rng.uniform(-7, 7), rng.uniform(-5, 5)
        m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 7.2, 7.2 + rng.uniform(0.3, 0.9), rng.choice(("musgo", "ouro_j2")), col=False)
    for x in (-10.0, 10.5):                                         # palmeiras de borda
        m.bloco(x - 0.3, x + 0.3, -1.0, -0.4, 0.0, 6.0, "tora_j", col=False)
        m.bloco(x - 1.4, x + 1.4, -1.8, 0.4, 6.0, 6.6, "musgo", col=False)


MODELOS = {"jy_bar": modelo_bar, "jy_casa_torta": modelo_casa_torta, "jy_sino": modelo_sino, "jy_cabana": modelo_cabana, "jy_cadafalso": modelo_cadafalso, "jy_ruina": modelo_ruina}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
