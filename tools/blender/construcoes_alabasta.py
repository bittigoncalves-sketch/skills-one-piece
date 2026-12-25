"""ALABASTA (14ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_alabasta.py [-- --previa]

Folhas do Codex em art_src/references/alabasta_codex/. FRENTE em −Y.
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "alabasta", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "alabasta")
PALETA.update({
    "adobe": ("", (0.85, 0.7, 0.42, 1), 0.0), "adobe2": ("", (0.76, 0.6, 0.34, 1), 0.0),
    "cupula_b": ("", (0.93, 0.88, 0.75, 1), 0.0), "azul_a": ("", (0.2, 0.4, 0.75, 1), 0.0),
    "viga_a": ("", (0.35, 0.18, 0.07, 1), 0.0), "porta_a": ("", (0.45, 0.25, 0.1, 1), 0.0),
    "toldo_v": ("", (0.7, 0.18, 0.15, 1), 0.0), "toldo_b": ("", (0.9, 0.85, 0.75, 1), 0.0),
    "toldo_a": ("", (0.2, 0.35, 0.7, 1), 0.0), "jarro": ("", (0.7, 0.3, 0.12, 1), 0.0),
    "roxo": ("", (0.4, 0.15, 0.5, 1), 0.0), "ouro_a": ("", (0.95, 0.72, 0.15, 1), 1.0),
    "creme": ("", (0.9, 0.82, 0.62, 1), 0.0), "tapete": ("", (0.65, 0.1, 0.15, 1), 0.0),
    "agua_a": ("", (0.2, 0.6, 0.85, 1), 0.0), "palma_t": ("", (0.4, 0.25, 0.1, 1), 0.0),
    "palma_f": ("", (0.12, 0.5, 0.15, 1), 0.0), "luz_a": ("", (1.0, 0.7, 0.2, 1), 2.5),
    "branco_a": ("", (0.94, 0.92, 0.85, 1), 0.0), "turq": ("", (0.1, 0.6, 0.6, 1), 0.0),
})


def cupula(m, cx, cy, r, z, mat="cupula_b", passos=5, h=0.7, ponta="ouro_a"):
    for k in range(passos):
        q = r * (1.0 - (k / passos) ** 2 * 0.9)
        m.bloco(cx - q, cx + q, cy - q, cy + q, z + k * h, z + (k + 1) * h, mat, col=(k < 2))
    m.bloco(cx - 0.18, cx + 0.18, cy - 0.18, cy + 0.18, z + passos * h, z + passos * h + 0.9, ponta, col=False)


def janela_a(m, x, y, z, ny=-1, w=0.7, h=1.3):
    a, b = (y - 0.1, y) if ny < 0 else (y, y + 0.1)
    m.bloco(x - w / 2, x + w / 2, a, b, z, z + h, "viga_a", col=False)


def vigas(m, x0, x1, y, z):
    x = x0 + 0.6
    while x < x1:
        m.bloco(x - 0.12, x + 0.12, y - 0.3, y + 0.3, z, z + 0.24, "viga_a", col=False)
        x += 1.6


def casa_a(m):
    w, d = 9.0, 8.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 0.5, "adobe2")
    m.bloco(-w / 2, w / 2, f, d / 2, 0.5, 5.0, "adobe")
    vigas(m, -w / 2, w / 2, f, 4.4)
    m.bloco(-0.9, 0.9, f - 0.14, f, 0.5, 3.2, "porta_a", col=False)
    for s in (-1, 1):
        janela_a(m, s * 3.0, f, 1.8)
    m.bloco(-w / 2 + 1.0, w / 2 - 1.0, f + 1.0, d / 2 - 1.0, 5.0, 6.6, "adobe", col=False)
    for k in range(5):
        m.bloco(-2.8 + k * 1.4 - 0.4, -2.8 + k * 1.4 + 0.4, f + 0.9, f + 1.0, 5.5, 6.2, "azul_a", col=False)
    cupula(m, 0.0, 0.0, 3.0, 6.6)
    m.bloco(w / 2, w / 2 + 2.0, f + 1.0, f + 3.4, 2.8, 3.1, "toldo_v", col=False)
    m.bloco(w / 2 + 1.8, w / 2 + 2.1, f + 1.0, f + 1.3, 0.5, 2.8, "viga_a", col=False)


def casa_b(m):
    w, d = 11.0, 8.0
    f = -d / 2
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 0.3, d / 2 + 0.3, 0.0, 0.5, "adobe2")
    m.bloco(-w / 2, 0.5, f, d / 2, 0.5, 9.0, "adobe")              # torre
    m.bloco(0.5, w / 2, f, d / 2, 0.5, 4.5, "adobe")
    for z in (8.2,):
        for i in range(4):
            x = -w / 2 + 0.6 + i * 1.5
            m.bloco(x - 0.4, x + 0.4, f - 0.5, d / 2 + 0.5, 9.0, 9.9, "adobe2", col=False)
    m.bloco(-1.2, 1.2 - 2.0, f - 0.14, f, 0.5, 3.4, "porta_a", col=False)
    for x in (-3.5, -2.2, -0.9):
        m.bloco(x - 0.3, x + 0.3, f - 0.1, f, 6.5, 7.8, "viga_a", col=False)
    cupula(m, w / 4 + 0.8, 0.0, 2.6, 4.5, passos=4)
    m.bloco(1.5, w / 2 - 0.2, f - 2.2, f, 2.9, 3.2, "toldo_b", col=False)
    for i in range(4):
        m.bloco(1.5 + i * 1.2, 2.2 + i * 1.2, f - 2.2, f, 2.9, 3.2, "toldo_v", col=False) if i % 2 == 0 else None
    for x in (1.6, w / 2 - 0.4):
        m.bloco(x - 0.14, x + 0.14, f - 2.1, f - 1.8, 0.5, 2.9, "viga_a", col=False)
    for k in range(5):                                             # escada externa
        m.bloco(w / 2, w / 2 + 3.0 - k * 0.5, -1.5 + k * 0.0, 1.5, 0.5 + k * 0.7, 1.2 + k * 0.7, "adobe", col=(k < 3))


def casa_c(m):
    r = 5.0
    m.bloco(-r - 0.3, r + 0.3, -r * 0.6 - 0.3, r * 0.6 + 0.3, 0.0, 0.5, "adobe2")
    for fx, fy in ((1.0, 0.55), (0.82, 0.82), (0.55, 1.0)):
        m.bloco(-r * fx, r * fx, -r * fy, r * fy, 0.5, 4.8, "adobe")
    m.bloco(-0.9, 0.9, -r - 0.1, -r * 0.82, 0.5, 3.2, "porta_a", col=False)
    m.bloco(-4.0, 4.0, -r - 1.4, -r * 0.82, 3.2, 3.5, "toldo_a", col=False)
    for x in (-3.8, 3.8):
        m.bloco(x - 0.14, x + 0.14, -r - 1.3, -r - 1.0, 0.5, 3.2, "viga_a", col=False)
    for s in (-1, 1):
        m.bloco(s * 4.1 - 0.5, s * 4.1 + 0.5, -r - 0.9, -r - 0.2, 0.5, 1.6, "jarro", col=False)
    for k in range(5):
        a = k * math.tau / 5
        m.bloco(math.cos(a) * 3.6 - 0.4, math.cos(a) * 3.6 + 0.4, math.sin(a) * 3.6 - 0.4, math.sin(a) * 3.6 + 0.4, 4.8, 6.0, "azul_a", col=False)
    cupula(m, 0.0, 0.0, 3.8, 6.0, passos=5)


def palmeira(m, x, y, h=7.0):
    m.bloco(x - 0.3, x + 0.3, y - 0.3, y + 0.3, 0.0, h, "palma_t", col=False)
    for k in range(6):
        a = k * math.tau / 6
        for t in (1.0, 2.0):
            m.bloco(x + math.cos(a) * t - 0.5, x + math.cos(a) * t + 0.5, y + math.sin(a) * t - 0.5, y + math.sin(a) * t + 0.5,
                    h - t * 0.3, h - t * 0.3 + 0.35, "palma_f", col=False)


def cassino(m):
    w, d = 44.0, 28.0
    f = -d / 2
    m.bloco(-w / 2 - 1.0, w / 2 + 1.0, f - 1.0, d / 2 + 1.0, 0.0, 0.8, "creme")
    for s in (-1, 1):                                              # espelhos d'água nas laterais
        m.bloco(s * (w / 2 - 3.0) - 3.0, s * (w / 2 - 3.0) + 3.0, f - 5.0, f - 0.5, 0.0, 0.5, "agua_a", col=False)
    m.bloco(-w / 2, w / 2, f, d / 2, 0.8, 14.0, "creme")
    for x in range(-20, 21, 5):                                    # colunas e ouro
        m.bloco(x - 0.5, x + 0.5, f - 0.6, f, 0.8, 13.0, "ouro_a", col=False)
    for i in range(7):                                             # toldos listrados
        x0 = -w / 2 + 1.0 + i * 3.0
        if abs(x0 + 1.5) < 8.0:
            continue
        m.bloco(x0, x0 + 3.0, f - 3.6, f - 0.5, 4.2 - i * 0.0, 4.5, "toldo_v" if i % 2 == 0 else "toldo_b", col=False)
    for s in (-1, 1):
        for i in range(5):
            x0 = s * (8.5 + i * 3.0) - (3.0 if s < 0 else 0)
            m.bloco(x0, x0 + 3.0, f - 3.6, f - 0.5, 4.2, 4.5, "toldo_v" if i % 2 == 0 else "toldo_b", col=False)
    m.bloco(-4.0, 4.0, f - 0.5, f, 0.8, 9.0, "ouro_a", col=False)                  # portal
    m.bloco(-3.0, 3.0, f - 0.7, f - 0.5, 0.8, 7.5, "luz_a", col=False)
    m.bloco(-2.0, 2.0, f - 6.0, f - 0.5, 0.8, 1.0, "tapete", col=False)
    for k in range(8):                                              # cúpula listrada roxa e dourada
        q = 15.0 * (1.0 - (k / 8) ** 2 * 0.85)
        mat = "roxo" if k % 2 == 0 else "ouro_a"
        m.bloco(-q, q, -q * 0.72, q * 0.72, 14.0 + k * 1.5, 14.0 + (k + 1) * 1.5, mat, col=(k < 4))
    m.bloco(-0.4, 0.4, -0.4, 0.4, 26.0, 29.5, "ouro_a", col=False)
    for fx, fy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        cx, cy = fx * (w / 2 - 3.5), fy * (d / 2 - 3.5)
        m.bloco(cx - 3.0, cx + 3.0, cy - 3.0, cy + 3.0, 14.0, 21.0, "creme")
        cupula(m, cx, cy, 3.4, 21.0, mat="roxo", passos=4, h=0.9)
    for x in (-w / 2 - 3.0, w / 2 + 3.0, -12.0, 12.0):
        palmeira(m, x, f - 4.0, 8.0)


def palacio(m):
    w, d = 46.0, 26.0
    f = -d / 2
    m.bloco(-w / 2 - 2.0, w / 2 + 2.0, f - 2.0, d / 2 + 2.0, 0.0, 1.0, "adobe2")
    m.bloco(-w / 2, w / 2, f, d / 2, 1.0, 12.0, "branco_a")
    for x in range(-20, 21, 5):
        m.bloco(x - 0.35, x + 0.35, f - 0.15, f, 1.5, 10.5, "turq", col=False)
    for s in (-1, 1):
        for x0 in (-18, -12, 6, 12):
            m.bloco(x0, x0 + 3.0, f - 0.1, f, 3.0, 7.5, "azul_a", col=False)
    m.bloco(-4.0, 4.0, f - 0.3, f, 1.0, 9.0, "creme", col=False)
    m.bloco(-2.0, 2.0, f - 0.4, f - 0.2, 1.0, 7.0, "viga_a", col=False)
    for k in range(7):                                              # escadaria
        m.bloco(-4.5, 4.5, f - 1.0 - k * 0.8, f - 0.5, 0.0, 0.35 * (7 - k) + 0.3, "creme")
    cupula(m, 0.0, 0.0, 9.0, 12.0, passos=7, h=1.3, mat="ouro_a", ponta="ouro_a")
    for fx, fy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        cx, cy = fx * (w / 2 - 3.0), fy * (d / 2 - 3.0)
        m.bloco(cx - 2.6, cx + 2.6, cy - 2.6, cy + 2.6, 12.0, 20.0, "branco_a")
        cupula(m, cx, cy, 3.0, 20.0, mat="ouro_a", passos=4, h=1.0)
    for x in (-14, 14):
        cupula(m, x, 0.0, 4.5, 12.0, mat="ouro_a", passos=4, h=1.0)


def tenda(m, cx, cy, mat_b="toldo_v"):
    r = 3.4
    m.bloco(cx - r, cx + r, cy - r * 0.8, cy + r * 0.8, 0.0, 2.2, "toldo_b")
    for k in range(4):
        q = r * (1.0 - k * 0.22)
        m.bloco(cx - q, cx + q, cy - q * 0.8, cy + q * 0.8, 2.2 + k * 0.7, 2.9 + k * 0.7, mat_b if k % 2 == 0 else "toldo_b", col=(k < 1))
    m.bloco(cx - 0.9, cx + 0.9, cy - r * 0.8 - 0.1, cy - r * 0.8, 0.0, 1.9, "porta_a", col=False)
    m.bloco(cx - 0.1, cx + 0.1, cy - 0.1, cy + 0.1, 5.0, 6.2, "viga_a", col=False)


def oasis(m):
    rng = random.Random(14)
    m.bloco(-22.0, 22.0, -17.0, 17.0, -0.6, 0.0, "adobe2", col=False)
    m.bloco(-9.0, 9.0, -6.5, 6.5, -0.4, 0.15, "agua_a", col=False)                # a lagoa
    m.bloco(-5.0, 6.5, 6.5, 8.0, -0.4, 0.15, "agua_a", col=False)
    for k in range(18):                                                          # borda de pedra
        a = k * math.tau / 18
        x, y = math.cos(a) * 10.2, math.sin(a) * 7.8
        m.bloco(x - 0.7, x + 0.7, y - 0.7, y + 0.7, 0.0, 0.4, "pedra_cinza" if "pedra_cinza" in PALETA else "adobe2", col=False)
    tenda(m, -15.0, -6.0, "toldo_v")
    tenda(m, 15.0, 8.0, "toldo_a")
    for x, y, h in ((-7, 9, 9.0), (6, -9, 11.0), (11, -2, 8.0), (-11, 5, 7.5), (0, 10, 8.5)):
        palmeira(m, x, y, h)
    for k in range(6):                                                           # rochas e arbustos
        x, y = rng.uniform(-20, 20), rng.uniform(-15, 15)
        if abs(x) < 12 and abs(y) < 9:
            continue
        m.bloco(x - 1.0, x + 1.0, y - 1.0, y + 1.0, 0.0, rng.uniform(0.8, 1.6), "adobe2")
    for k in range(5):                                                           # ruína em arco ao fundo
        m.bloco(-20.0, -17.0, 8.0 + k * 0.0, 12.0, 0.0, 6.0 + k * 0.0, "adobe", col=(k == 0))
    m.bloco(-20.0, -12.0, 8.0, 12.0, 6.0, 8.0, "adobe", col=False)
    m.bloco(-14.0, -12.0, 8.0, 12.0, 0.0, 6.0, "adobe", col=False)


def muralha(m):
    w, d, h = 40.0, 5.0, 11.0
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, 0.0, h, "adobe")
    for k in range(10):                                                          # ameias
        x = -w / 2 + 1.0 + k * (w - 2.0) / 9
        m.bloco(x - 0.9, x + 0.9, -d / 2, d / 2, h, h + 1.4, "adobe2")
    for x in (-w / 2, w / 2):                                                    # torres nas pontas
        m.bloco(x - 3.0, x + 3.0, -d / 2 - 1.0, d / 2 + 1.0, 0.0, h + 4.0, "adobe2")
        m.bloco(x - 3.4, x + 3.4, -d / 2 - 1.4, d / 2 + 1.4, h + 4.0, h + 5.0, "adobe")
    m.bloco(-4.0, 4.0, -d / 2 - 0.4, -d / 2, 0.0, 7.5, "viga_a", col=False)       # portão
    m.bloco(-3.0, 3.0, -d / 2 - 0.5, -d / 2 - 0.3, 0.0, 6.0, "porta_a", col=False)
    for x in (-8.0, 8.0):
        m.bloco(x - 0.6, x + 0.6, -d / 2 - 0.3, -d / 2, 5.0, 9.5, "toldo_v", col=False)
    m.bloco(-w / 2, w / 2, -d / 2 - 0.2, -d / 2, 5.2, 5.6, "toldo_v", col=False)


def barraca(m, cx, cy, mat):
    m.bloco(cx - 2.2, cx + 2.2, cy - 1.0, cy + 1.0, 0.0, 1.1, "viga_a")                     # balcão
    for sx in (-2.0, 2.0):
        for sy in (-1.4, 1.4):
            m.bloco(cx + sx - 0.12, cx + sx + 0.12, cy + sy - 0.12, cy + sy + 0.12, 0.0, 3.4, "viga_a", col=False)
    m.bloco(cx - 2.6, cx + 2.6, cy - 1.9, cy + 1.9, 3.4, 3.7, mat, col=False)
    m.bloco(cx - 2.6, cx + 2.6, cy - 2.1, cy - 1.9, 3.0, 3.7, "toldo_b" if mat != "toldo_b" else "toldo_v", col=False)
    for k in range(3):
        m.bloco(cx - 1.7 + k * 1.2, cx - 1.0 + k * 1.2, cy - 0.4, cy + 0.4, 1.1, 1.7, ("jarro", "pao", "toldo_a")[k] if ("pao" in PALETA or k != 1) else "jarro", col=False)


def mercado(m):
    barraca(m, -7.0, -3.0, "toldo_v")
    barraca(m, 0.0, 3.0, "toldo_a")
    barraca(m, 7.0, -3.0, "toldo_b")
    for x, y in ((-3.5, 6.0), (4.0, 7.5), (10.0, 3.0)):
        m.bloco(x - 0.6, x + 0.6, y - 0.6, y + 0.6, 0.0, 1.1, "viga_a")
        m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 1.1, 1.4, "adobe2", col=False)
    for x in (-10.0, 10.5):
        m.bloco(x - 0.5, x + 0.5, 5.0, 6.0, 0.0, 1.6, "jarro")


def tumba(m):
    rng = random.Random(33)
    w, d = 22.0, 16.0
    f = -d / 2
    for k in range(6):                                              # monte em degraus de arenito
        q = k * 1.0
        m.bloco(-w / 2 + q, w / 2 - q, f + q * 0.5, d / 2 - q * 0.4, k * 1.6, (k + 1) * 1.6, "adobe" if k % 2 == 0 else "adobe2")
    for k in range(5):                                              # cúpula com faixa azul
        q = 5.0 * (1.0 - (k / 5) ** 2 * 0.8)
        m.bloco(-q, q, -q * 0.8 + 1.0, q * 0.8 + 1.0, 9.6 + k * 0.8, 9.6 + (k + 1) * 0.8, "azul_a" if k == 1 else "cupula_b", col=(k < 2))
    m.bloco(-4.0, 4.0, f - 0.8, f + 0.4, 0.0, 6.5, "adobe")           # fachada
    m.bloco(-1.6, 1.6, f - 1.0, f + 0.2, 0.0, 4.4, "ferro_t" if "ferro_t" in PALETA else "viga_a", col=False)       # entrada escura
    for s_ in (-1, 1):
        m.bloco(s_ * 3.2 - 0.55, s_ * 3.2 + 0.55, f - 1.6, f - 0.5, 0.0, 6.2, "adobe2")                              # colunas
        m.bloco(s_ * 3.2 - 0.75, s_ * 3.2 + 0.75, f - 1.8, f - 0.3, 5.2, 5.6, "azul_a", col=False)
        m.bloco(s_ * 5.0 - 0.4, s_ * 5.0 + 0.4, f - 1.0, f - 0.7, 1.0, 5.5, "tapete", col=False)                     # estandartes
    for k in range(4):                                              # escada de entrada
        m.bloco(-2.2, 2.2, f - 3.4 + k * 0.7, f - 0.8, 0.0, 0.35 * (4 - k), "adobe2")
    m.bloco(-w / 2, w / 2, f + 0.4, f + 0.6, 3.3, 3.6, "azul_a", col=False)
    m.bloco(-2.0, 2.0, 2.0, 6.0, 0.0, 2.6, "viga_a")                    # bloco de pedra escura sobre degraus (sem inscrições)
    m.bloco(-2.6, 2.6, 1.4, 6.6, 0.0, 0.6, "adobe2", col=False)
    for k in range(6):
        x, y = rng.uniform(-w / 2, w / 2), rng.uniform(f - 3, d / 2 + 2)
        if abs(x) < 6 and y < f + 1:
            continue
        m.bloco(x - 0.8, x + 0.8, y - 0.8, y + 0.8, 0.0, rng.uniform(0.6, 1.4), "adobe2", col=False)


MODELOS = {"alb_tumba": tumba, "alb_mercado": mercado, "alb_oasis": oasis, "alb_muralha": muralha, "alb_casa_a": casa_a, "alb_casa_b": casa_b, "alb_casa_c": casa_c, "alb_cassino": cassino, "alb_palacio": palacio}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
