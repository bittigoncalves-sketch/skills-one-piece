"""THRILLER BARK (19ª parada) — 11/12/2026. Cenário em caixas voxel, arquitetura gótica original (folhas #547 pendentes): pedra escura, madeira de casco, telhados roxos; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_thriller_bark.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "thriller_bark", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "thriller_bark")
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
    "pedra_t": ("", (0.36, 0.34, 0.4, 1), 0.0), "pedra_t2": ("", (0.24, 0.23, 0.28, 1), 0.0), "roxo_t": ("", (0.32, 0.18, 0.45, 1), 0.0),
    "mad_t": ("", (0.3, 0.2, 0.12, 1), 0.0), "mad_t2": ("", (0.2, 0.13, 0.08, 1), 0.0), "luz_t": ("", (0.95, 0.8, 0.35, 1), 1.5),
    "osso_t": ("", (0.85, 0.83, 0.75, 1), 0.0), "ferro_t": ("", (0.08, 0.08, 0.1, 1), 0.0),
})


def torreta(m, x, y, h):
    m.bloco(x - 2.4, x + 2.4, y - 2.4, y + 2.4, 0.0, h, "pedra_t")
    for k in range(4):
        q = 3.0 - k * 0.7
        m.bloco(x - q, x + q, y - q, y + q, h + k * 1.2, h + 1.2 + k * 1.2, "roxo_t", col=False)
    m.bloco(x - 0.2, x + 0.2, y - 0.2, y + 0.2, h + 4.8, h + 8.0, "ferro_t", col=False)
    m.bloco(x - 0.9, x - 0.5, y - 2.5, y - 2.3, h * 0.55, h * 0.8, "luz_t", col=False)


def modelo_mansao(m):
    """Mansão gótica: corpo central alto, duas alas, torretas de canto, janelas acesas e escadaria."""
    m.bloco(-24.0, 24.0, -14.0, 14.0, 0.0, 1.2, "pedra_t2")
    m.bloco(-10.0, 10.0, -12.0, 12.0, 1.2, 22.0, "pedra_t")
    for sx in (-1, 1):
        m.bloco(sx * 17.0 - 7.0, sx * 17.0 + 7.0, -10.0, 10.0, 1.2, 13.0, "pedra_t")
        m.bloco(sx * 17.0 - 7.8, sx * 17.0 + 7.8, -10.8, 10.8, 13.0, 14.2, "roxo_t", col=False)
        for k in range(3):
            m.bloco(sx * 17.0 - 1.0 + (k - 1) * 4.0, sx * 17.0 + 1.0 + (k - 1) * 4.0, -10.2, -9.8, 4.0, 9.0, "luz_t", col=False)
    m.bloco(-11.0, 11.0, -13.0, 13.0, 22.0, 23.4, "roxo_t", col=False)
    m.bloco(-7.0, 7.0, -9.0, 9.0, 23.4, 30.0, "pedra_t2")
    for k in range(5):
        q = 8.0 - k * 1.6
        m.bloco(-q, q, -q * 1.1, q * 1.1, 30.0 + k * 1.4, 31.4 + k * 1.4, "roxo_t", col=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            torreta(m, sx * 24.0, sy * 14.0, 18.0)
    m.bloco(-4.0, 4.0, -16.0, -12.0, 0.0, 1.2, "pedra_t2")
    m.bloco(-2.0, 2.0, -12.2, -11.8, 1.2, 8.0, "mad_t2", col=False)          # portão
    # pátio murado (folha T3): muralha baixa de pedra com torreões e arco de entrada
    for sy in (-1, 1):
        m.bloco(-24.0, 24.0, sy * 20.0 - 0.8, sy * 20.0 + 0.8, 0.0, 6.0, "pedra_t2")
    for sx in (-1, 1):
        m.bloco(sx * 24.0 - 0.8, sx * 24.0 + 0.8, -20.0, 20.0, 0.0, 6.0, "pedra_t2")
    for sx in (-1, 1):
        for sy in (-1, 1):
            torreta(m, sx * 24.0, sy * 20.0, 10.0)
    m.bloco(-4.0, -2.4, -20.8, -19.2, 0.0, 9.0, "pedra_t")                    # pilares do arco do portão
    m.bloco(2.4, 4.0, -20.8, -19.2, 0.0, 9.0, "pedra_t")
    m.bloco(-4.0, 4.0, -20.8, -19.2, 9.0, 10.2, "pedra_t")
    m.bloco(-1.5, 1.5, 1.0, 1.2, 12.0, 15.0, "luz_t", col=False)               # rosácea acesa


def modelo_cemiterio(m):
    """Cemitério: chão de terra, cerca de ferro, lápides, cruzes, mausoléu e árvores mortas."""
    W, D = 22.0, 18.0
    m.bloco(-W, W, -D, D, -0.2, 0.2, "pedra_t2")
    for sy in (-1, 1):
        for x in range(-20, 21, 4):
            m.bloco(x - 0.15, x + 0.15, sy * D - 0.15, sy * D + 0.15, 0.2, 3.2, "ferro_t", col=False)
        m.bloco(-W, W, sy * D - 0.1, sy * D + 0.1, 2.4, 2.6, "ferro_t", col=False)
    for i, x in enumerate(range(-16, 17, 8)):
        for j, y in enumerate((-8.0, 0.0, 8.0)):
            if (i, j) == (2, 1):
                continue
            m.bloco(x - 0.8, x + 0.8, y - 0.3, y + 0.3, 0.2, 2.2 + (i + j) % 2, "pedra_t")
            m.bloco(x - 0.5, x + 0.5, y - 0.3, y + 0.3, 2.2 + (i + j) % 2, 2.8 + (i + j) % 2, "pedra_t")
    m.bloco(8.0, 16.0, -3.0, 3.0, 0.2, 5.0, "pedra_t")                           # mausoléu
    for k in range(3):
        q = 4.4 - k * 1.2
        m.bloco(12.0 - q, 12.0 + q, -3.4 + k * 0.4, 3.4 - k * 0.4, 5.0 + k * 0.8, 5.8 + k * 0.8, "pedra_t2", col=False)
    m.bloco(11.0, 13.0, -3.1, -2.9, 0.2, 3.5, "ferro_t", col=False)
    m.bloco(-16.0, -8.0, 6.0, 12.0, 0.2, 4.5, "pedra_t")                          # 2º mausoléu
    for k in range(3):
        q = 4.4 - k * 1.2
        m.bloco(-12.0 - q, -12.0 + q, 6.4 + k * 0.4, 11.6 - k * 0.4, 4.5 + k * 0.8, 5.3 + k * 0.8, "roxo_t", col=False)
    m.bloco(8.0, 16.0, -3.0, 3.0, 5.0, 5.4, "roxo_t", col=False)               # telhado roxo do 1º
    m.bloco(-3.0, -1.6, -D - 0.5, -D + 0.5, 0.2, 7.0, "pedra_t")                # arco de entrada
    m.bloco(1.6, 3.0, -D - 0.5, -D + 0.5, 0.2, 7.0, "pedra_t")
    m.bloco(-3.0, 3.0, -D - 0.5, -D + 0.5, 7.0, 8.2, "pedra_t")
    for x in range(-18, 19, 6):                                               # fileira extra de lápides
        m.bloco(x - 0.5, x + 0.5, -13.3, -12.7, 0.2, 1.6, "pedra_t", col=False)
    for x, y in ((-18.0, 12.0), (-4.0, -14.0)):                                # árvores mortas
        m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 0.2, 7.0, "mad_t2")
        m.bloco(x - 3.0, x + 0.5, y - 0.3, y + 0.3, 5.0, 5.6, "mad_t2", col=False)
        m.bloco(x - 0.5, x + 3.0, y - 0.3, y + 0.3, 6.0, 6.6, "mad_t2", col=False)


def modelo_proa(m):
    """Proa do navio-ilha: casco de madeira escura com rampa de embarque, mastro curto, lanternas e figura de proa de caveira."""
    m.bloco(-14.0, 14.0, -12.0, 12.0, 0.0, 1.0, "mad_t2")
    for k in range(6):                                                           # casco afilando para a proa
        q = 14.0 - k * 1.8
        m.bloco(-q, q, -12.0 + k * 3.5, -12.0 + k * 3.5 + 3.6, 1.0, 5.0 + k * 0.4, "mad_t", col=(k < 3))
    m.bloco(-3.0, 3.0, -14.0, -9.0, 0.0, 1.0, "mad_t")                           # rampa
    m.bloco(-0.5, 0.5, 4.0, 5.0, 5.0, 22.0, "mad_t2", col=False)                 # mastro
    m.bloco(-7.0, 7.0, 4.2, 4.6, 14.0, 21.0, "osso_t", col=False)                # vela rasgada
    for x in (-6.0, 6.0):
        m.bloco(x - 0.3, x + 0.3, -9.5, -9.1, 5.0, 7.0, "ferro_t", col=False)
        m.bloco(x - 0.5, x + 0.5, -9.8, -8.8, 7.0, 7.8, "luz_t", col=False)
    m.bloco(-1.2, 1.2, -13.0, -11.0, 5.4, 8.0, "osso_t", col=False)              # caveira de proa
    m.bloco(-0.9, -0.3, -13.1, -12.9, 6.8, 7.4, "ferro_t", col=False)
    m.bloco(0.3, 0.9, -13.1, -12.9, 6.8, 7.4, "ferro_t", col=False)


def modelo_salao(m):
    """Torre-salão sombria: torre alta de pedra escura com janelas acesas e coroa roxa."""
    m.bloco(-9.0, 9.0, -9.0, 9.0, 0.0, 1.5, "pedra_t2")
    z = 1.5
    for k, (q, h) in enumerate(((7.0, 10.0), (6.0, 9.0), (5.0, 8.0), (3.8, 7.0))):
        m.bloco(-q, q, -q, q, z, z + h, "pedra_t" if k % 2 == 0 else "pedra_t2")
        for a in (-1, 1):
            m.bloco(a * q - 0.1, a * q + 0.1, -0.7, 0.7, z + 3.0, z + h - 2.0, "luz_t", col=False)
        m.bloco(-q - 0.5, q + 0.5, -q - 0.5, q + 0.5, z + h, z + h + 0.7, "roxo_t", col=False)
        z += h + 0.7
    for k in range(4):
        q = 3.4 - k * 0.8
        m.bloco(-q, q, -q, q, z + k * 1.5, z + 1.5 + k * 1.5, "roxo_t", col=False)
    m.bloco(-0.2, 0.2, -0.2, 0.2, z + 6.0, z + 10.0, "ferro_t", col=False)


MODELOS = {"tb_mansao": modelo_mansao, "tb_cemiterio": modelo_cemiterio, "tb_proa": modelo_proa, "tb_salao": modelo_salao}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
