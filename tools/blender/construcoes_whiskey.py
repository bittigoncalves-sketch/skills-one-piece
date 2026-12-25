"""WHISKEY PEAK (11ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_whiskey.py [-- --previa]

Folhas do Codex em art_src/references/whiskey_codex/. O emblema do bando que a folha pôs no saloon NÃO entra. FRENTE em −Y.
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "whiskey_peak", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "whiskey_peak")
PALETA.update({
    "terra_v": ("", (0.38, 0.07, 0.018, 1), 0.0),
    "terra_v2": ("", (0.52, 0.12, 0.025, 1), 0.0),
    "terra_c": ("", (0.7, 0.3, 0.08, 1), 0.0),
    "cruz": ("", (0.45, 0.4, 0.32, 1), 0.0),
    "tabua": ("", (0.5, 0.24, 0.05, 1), 0.0),
    "tabua2": ("", (0.4, 0.18, 0.04, 1), 0.0),
    "viga": ("", (0.14, 0.05, 0.015, 1), 0.0),
    "estuque": ("", (0.68, 0.47, 0.22, 1), 0.0),
    "cal": ("", (0.76, 0.66, 0.47, 1), 0.0),
    "telha_o": ("", (0.38, 0.06, 0.03, 1), 0.0),
    "telha_o2": ("", (0.5, 0.12, 0.04, 1), 0.0),
    "vidro": ("", (0.025, 0.07, 0.16, 1), 0.0),
    "luz": ("", (1.0, 0.55, 0.1, 1), 2.5),
    "pedra_b": ("", (0.4, 0.33, 0.24, 1), 0.0),
    "sino": ("", (0.8, 0.45, 0.04, 1), 0.0),
    "letra": ("", (0.35, 0.03, 0.02, 1), 0.0),
    "placa": ("", (0.85, 0.7, 0.42, 1), 0.0),
    "carne": ("", (0.35, 0.07, 0.025, 1), 0.0),
    "pao": ("", (0.75, 0.45, 0.1, 1), 0.0),
    "verde_p": ("", (0.07, 0.25, 0.04, 1), 0.0),
    "branco_p": ("", (0.85, 0.83, 0.76, 1), 0.0),
    "ferro": ("", (0.03, 0.03, 0.04, 1), 0.0),
})


def coluna(m, cx, cy, r, z0, z1, rng, col=True):
    """Coluna rochosa arredondada, em faixas de dois tons."""
    z = z0
    while z < z1 - 0.1:
        h = min(rng.uniform(1.6, 3.2), z1 - z)
        mat = rng.choice(("terra_v", "terra_v2", "terra_v", "terra_c"))
        d = rng.uniform(-0.35, 0.35)
        for fx, fy in ((1.0, 0.45), (0.8, 0.8), (0.45, 1.0)):
            rr = r + d
            m.bloco(cx - rr * fx, cx + rr * fx, cy - rr * fy, cy + rr * fy, z, z + h, mat, col=col and z < 6.0)
        z += h


def cruz(m, x, y, z, s=1.0):
    m.bloco(x - 0.18 * s, x + 0.18 * s, y - 0.18 * s, y + 0.18 * s, z, z + 2.0 * s, "cruz", col=False)
    m.bloco(x - 0.7 * s, x + 0.7 * s, y - 0.16 * s, y + 0.16 * s, z + 1.15 * s, z + 1.5 * s, "cruz", col=False)


def tumulos(m, cx, cy, r, z, rng, n):
    for _ in range(n):
        a, d = rng.uniform(0, math.tau), rng.uniform(0, r * 0.7)
        cruz(m, cx + math.cos(a) * d, cy + math.sin(a) * d, z, rng.uniform(0.7, 1.3))


def braco(m, cx, cy, lado, z, alcance, alto, r, rng):
    """Braço do cacto: sai de lado e sobe."""
    n = 6
    for k in range(n):
        x = cx + lado * (alcance * (k + 1) / n)
        coluna(m, x, cy, r, z + (k / n) ** 2 * r, z + r * 1.7 + (k / n) ** 2 * r, rng, False)
    coluna(m, cx + lado * alcance, cy, r, z + r, z + alto, rng, False)
    tumulos(m, cx + lado * alcance, cy, r, z + alto, rng, 3)


def modelo_cacto(m):
    rng = random.Random(106)
    coluna(m, 0.0, 0.0, 9.0, -3.0, 58.0, rng)
    tumulos(m, 0.0, 0.0, 9.0, 58.0, rng, 12)
    braco(m, -5.0, 0.0, -1, 28.0, 14.0, 22.0, 4.2, rng)
    braco(m, 5.0, 0.0, 1, 24.0, 15.0, 24.0, 4.4, rng)
    for cx, cy, r, h in ((-22, 3, 6.0, 20.0), (21, -2, 6.5, 24.0), (-12, -9, 5.0, 13.0), (13, -10, 5.0, 11.0), (0, -12, 6.0, 8.0),
                          (-30, -3, 4.5, 11.0), (30, 4, 4.5, 14.0), (-5, 9, 7.0, 30.0)):
        coluna(m, cx, cy, r, -3.0, h, rng)
        tumulos(m, cx, cy, r, h, rng, 4)


def janela_w(m, x, y, z, ny=-1, acesa=True, w=1.1, h=1.4):
    for dw, z0, z1, fora, mat in ((w / 2, z, z + h, 0.08, "viga"), (w / 2 - 0.12, z + 0.12, z + h - 0.12, 0.1, "luz" if acesa else "vidro"),
                                  (0.05, z + 0.1, z + h - 0.1, 0.13, "viga"), (w / 2, z + h * 0.5, z + h * 0.5 + 0.09, 0.13, "viga")):
        a, b = sorted((y + ny * fora, y - ny * 0.02))
        m.bloco(x - dw, x + dw, a, b, z0, z1, mat, col=False)


def tabuado(m, x0, x1, y0, y1, z0, z1):
    z, i = z0, 0
    while z < z1 - 0.05:
        h = min(0.5, z1 - z)
        m.bloco(x0, x1, y0, y1, z, z + h, "tabua" if i % 2 else "tabua2")
        z, i = z + h, i + 1


LETRAS = {"S": ("111", "100", "111", "001", "111"), "A": ("010", "101", "111", "101", "101"), "L": ("100", "100", "100", "100", "111"),
          "O": ("111", "101", "101", "101", "111"), "N": ("101", "111", "111", "111", "101")}


def letreiro(m, texto, y, z, px=0.28):
    larg = len(texto) * 4 * px - px
    m.bloco(-larg / 2 - 0.5, larg / 2 + 0.5, y, y + 0.2, z - 0.35, z + 5 * px + 0.35, "placa", col=False)
    for i, c in enumerate(texto):
        for linha, bits in enumerate(LETRAS[c]):
            for col, b in enumerate(bits):
                if b == "1":
                    x = -larg / 2 + (i * 4 + col) * px
                    m.bloco(x, x + px, y - 0.08, y, z + (4 - linha) * px, z + (5 - linha) * px, "letra", col=False)


def casa_faroeste(m, w, d, fachada, saloon=False, corpo="estuque"):
    f = -d / 2
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, f - 0.2, d / 2 + 0.2, 0.0, 0.5, "pedra_b")
    m.bloco(-w / 2, w / 2, f, d / 2, 0.5, 3.8, corpo)
    tabuado(m, -w / 2, w / 2, f, d / 2, 3.8, 6.8)
    for x in (-w / 2, -w / 6, w / 6, w / 2):
        for y in (f, d / 2):
            m.bloco(x - 0.14, x + 0.14, y - 0.09, y + 0.09, 0.5, 6.8, "viga", col=False)
    for x in (-w / 3, w / 3):
        janela_w(m, x, f, 4.6)
        janela_w(m, x, f, 1.5, w=1.8)
        janela_w(m, x, d / 2, 4.6, ny=1)
        janela_w(m, x, d / 2, 1.5, ny=1)
    # telhado de uma água para trás e a fachada falsa em degraus
    for i in range(6):
        y0 = f + i * d / 6
        m.bloco(-w / 2 - 0.4, w / 2 + 0.4, y0, y0 + d / 6 + 0.1, 7.4 - i * 0.16, 7.7 - i * 0.16, "telha_o" if i % 2 else "telha_o2")
    for k, (fx, h) in enumerate(((1.0, 0.9), (0.66, 1.7), (0.34, 2.4))):
        tabuado(m, -w / 2 * fx, w / 2 * fx, f - 0.35, f, 6.8, 6.8 + fachada * h / 2.4)
        m.bloco(-w / 2 * fx - 0.15, w / 2 * fx + 0.15, f - 0.45, f + 0.1, 6.8 + fachada * h / 2.4, 7.0 + fachada * h / 2.4, "viga", col=False)
    # varanda, sacada e porta de vaivém
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, f - 2.4, f, 0.0, 0.5, "tabua2")
    for x in (-w / 2, -w / 6, w / 6, w / 2):
        m.bloco(x - 0.15, x + 0.15, f - 2.3, f - 2.0, 0.5, 3.6, "viga")
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 2.5, f, 3.6, 3.85, "tabua")
    x = -w / 2
    while x <= w / 2 + 0.01:
        m.bloco(x - 0.07, x + 0.07, f - 2.4, f - 2.26, 3.85, 4.9, "viga", col=False)
        x += w / 14
    m.bloco(-w / 2, w / 2, f - 2.45, f - 2.22, 4.9, 5.05, "viga", col=False)
    m.bloco(-1.2, 1.2, f - 0.1, f, 0.5, 3.0, "viga", col=False)
    m.bloco(-0.9, 0.9, f - 0.06, f + 0.02, 0.6, 2.8, "luz", col=False)
    for s in (-1, 1):
        m.bloco(s * 0.46 - 0.42, s * 0.46 + 0.42, f - 0.2, f - 0.1, 1.1, 2.3, "tabua2", col=False)
        m.bloco(s * 1.6 - 0.13, s * 1.6 + 0.13, f - 0.35, f - 0.1, 2.3, 2.8, "luz", col=False)
    for bx in (-w / 2 + 0.7, w / 2 - 0.7):
        m.bloco(bx - 0.45, bx + 0.45, f - 1.5, f - 0.6, 0.5, 1.55, "tabua2")
        m.bloco(bx - 0.49, bx + 0.49, f - 1.54, f - 0.56, 0.75, 0.87, "ferro", col=False)
    if saloon:
        letreiro(m, "SALOON", f - 0.55, 7.15, 0.3)


def modelo_saloon(m):
    casa_faroeste(m, 15.0, 9.0, 3.4, saloon=True)


def modelo_casa(m):
    casa_faroeste(m, 9.0, 8.0, 2.0)


def modelo_casa_tabua(m):
    casa_faroeste(m, 10.0, 7.0, 2.6, corpo="tabua2")


def modelo_igreja(m):
    w, d = 9.0, 11.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 0.6, "pedra_b")
    m.bloco(-w / 2, w / 2, f, d / 2, 0.6, 4.8, "cal")
    for x in (-w / 2, w / 2):
        for y in (f, -d / 6, d / 6, d / 2):
            m.bloco(x - 0.18, x + 0.18, y - 0.18, y + 0.18, 0.6, 4.8, "viga", col=False)
    n = 0
    while True:
        sw = w + 1.0 - n * 1.1
        if sw < 0.5:
            break
        k, y = 0, f - 0.2
        while y < d / 2 + 0.2 - 1e-6:
            e = min(y + 0.7, d / 2 + 0.2)
            for s in (-1, 1):
                a, b = sorted((s * sw / 2, s * max(sw / 2 - 0.75, 0.0)))
                m.bloco(a, b, y, e, 4.8 + n * 0.42, 5.22 + n * 0.42, "telha_o" if (k + n) % 3 else "terra_c", col=(n < 2))
            y, k = e, k + 1
        for y in (f, d / 2):
            m.bloco(-max(sw / 2 - 0.75, 0.2), max(sw / 2 - 0.75, 0.2), y - 0.12, y + 0.12, 4.8 + n * 0.42, 5.22 + n * 0.42, "cal", col=False)
        n += 1
    m.bloco(-1.7, 1.7, f - 0.2, f + 1.6, 4.8, 8.6, "cal", col=False)          # campanário
    for s in (-1, 1):
        for y in (f - 0.2, f + 1.2):
            m.bloco(s * 1.3 - 0.4, s * 1.3 + 0.4, y, y + 0.4, 8.6, 10.8, "cal", col=False)
    m.bloco(-1.7, 1.7, f - 0.2, f + 1.6, 10.8, 11.4, "cal", col=False)
    for i, r in enumerate((2.0, 1.4, 0.7)):
        m.bloco(-r, r, f + 0.7 - r, f + 0.7 + r, 11.4 + i * 0.4, 11.8 + i * 0.4, "telha_o2" if i % 2 else "telha_o", col=False)
    cruz(m, 0.0, f + 0.7, 12.6, 0.8)
    m.bloco(-0.55, 0.55, f + 0.15, f + 1.25, 9.1, 10.0, "sino", col=False)
    m.bloco(-0.75, 0.75, f - 0.05, f + 1.45, 9.0, 9.2, "sino", col=False)
    m.bloco(-0.12, 0.12, f + 0.55, f + 0.85, 10.0, 10.8, "ferro", col=False)
    m.bloco(-1.3, 1.3, f - 0.12, f, 0.6, 3.4, "viga", col=False)
    m.bloco(-1.1, 1.1, f - 0.18, f - 0.1, 0.6, 3.2, "tabua2", col=False)
    for i in range(3):
        m.bloco(-2.0 + i * 0.5, 2.0 - i * 0.5, f - 1.5, f, 3.5 + i * 0.3, 3.8 + i * 0.3, "telha_o", col=False)
    for s in (-1, 1):
        m.bloco(s * 1.8 - 0.13, s * 1.8 + 0.13, f - 1.4, f - 1.14, 0.6, 3.5, "viga")
        janela_w(m, s * 3.1, f, 2.0, acesa=False, w=1.0, h=1.7)
    for i in range(3):
        m.bloco(-1.8, 1.8, f - 2.4 + i * 0.4, f - 0.3, 0.0, 0.2 * (i + 1), "pedra_b")


def modelo_mesa(m):
    m.bloco(-3.0, 3.0, -1.0, 1.0, 0.85, 1.05, "tabua")
    for x in (-2.7, 2.7):
        for y in (-0.75, 0.75):
            m.bloco(x - 0.14, x + 0.14, y - 0.14, y + 0.14, 0.0, 0.85, "viga")
    for s in (-1, 1):
        m.bloco(-3.0, 3.0, s * 1.8 - 0.3, s * 1.8 + 0.3, 0.45, 0.6, "tabua2")
        for x in (-2.6, 2.6):
            m.bloco(x - 0.12, x + 0.12, s * 1.8 - 0.2, s * 1.8 + 0.2, 0.0, 0.45, "viga", col=False)
    rng = random.Random(7)
    for k in range(7):
        x, y = -2.5 + k * 0.82, rng.uniform(-0.45, 0.45)
        m.bloco(x - 0.34, x + 0.34, y - 0.3, y + 0.3, 1.05, 1.1, "branco_p", col=False)
        tipo = ("carne", "pao", "verde_p")[k % 3]
        m.bloco(x - 0.22, x + 0.22, y - 0.18, y + 0.18, 1.1, 1.34, tipo, col=False)
        m.bloco(x + 0.26, x + 0.44, -y - 0.09, -y + 0.09, 1.05, 1.4, "sino", col=False)


MODELOS = {
    "wp_cacto": modelo_cacto,
    "wp_saloon": modelo_saloon,
    "wp_casa": modelo_casa,
    "wp_casa_tabua": modelo_casa_tabua,
    "wp_igreja": modelo_igreja,
    "wp_mesa": modelo_mesa,
}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
