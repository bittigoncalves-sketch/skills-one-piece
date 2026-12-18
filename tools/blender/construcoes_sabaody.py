"""SABAODY (20ª parada) — 11/12/2026. Cenário em caixas voxel, manguezais gigantes, casas-bolha e casa de leilão, arquitetura original (folhas #548 pendentes); kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_sabaody.py [-- --previa]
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "sabaody", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "sabaody")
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
    "tronco_s": ("", (0.45, 0.3, 0.14, 1), 0.0), "tronco_s2": ("", (0.32, 0.2, 0.09, 1), 0.0), "copa_s": ("", (0.2, 0.55, 0.2, 1), 0.0),
    "copa_s2": ("", (0.3, 0.68, 0.28, 1), 0.0), "bolha_s": ("", (0.7, 0.9, 1.0, 1), 0.0), "pedra_s": ("", (0.85, 0.82, 0.76, 1), 0.0),
    "tel_s": ("", (0.9, 0.55, 0.2, 1), 0.0), "ouro_s": ("", (0.95, 0.75, 0.2, 1), 0.0), "vm_s": ("", (0.75, 0.18, 0.15, 1), 0.0), "rosa_s": ("", (0.92, 0.55, 0.62, 1), 0.0), "amar_s": ("", (0.96, 0.82, 0.45, 1), 0.0), "verde_s": ("", (0.5, 0.78, 0.55, 1), 0.0), "cupula_s": ("", (0.82, 0.85, 0.98, 1), 0.0),
})


def modelo_mangue(m):
    """Mangue gigante: raízes em arco, tronco largo e copa em camadas (~40 m)."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 5.0 - 1.4, sx * 5.0 + 1.4, sy * 5.0 - 1.4, sy * 5.0 + 1.4, 0.0, 6.0, "tronco_s2", col=False)
            m.bloco(sx * 3.0 - 1.4, sx * 3.0 + 1.4, sy * 3.0 - 1.4, sy * 3.0 + 1.4, 5.0, 11.0, "tronco_s2", col=False)
    m.bloco(-3.0, 3.0, -3.0, 3.0, 0.0, 14.0, "tronco_s")
    m.bloco(-2.2, 2.2, -2.2, 2.2, 14.0, 30.0, "tronco_s")
    for k, (q, z) in enumerate(((13.0, 27.0), (11.0, 30.5), (8.5, 34.0), (5.5, 37.0), (3.0, 39.5))):
        m.bloco(-q, q, -q, q, z, z + 3.2, "copa_s" if k % 2 == 0 else "copa_s2", col=(k == 0))
    for x, y, z in ((-12.0, 4.0, 22.0), (12.0, -4.0, 24.0), (4.0, 12.0, 20.0)):    # bolhas subindo
        m.bloco(x - 1.0, x + 1.0, y - 1.0, y + 1.0, z, z + 2.0, "bolha_s", col=False)


def modelo_bolha(m):
    """Casa-bolha (folha S2): corpo colorido de dois andares com toldo listrado e cúpula translúcida em camadas."""
    m.bloco(-6.0, 6.0, -6.0, 6.0, 0.0, 0.8, "pedra_s")
    m.bloco(-5.0, 5.0, -5.0, 5.0, 0.8, 8.0, "rosa_s")
    m.bloco(-5.6, 5.6, -5.6, 5.6, 8.0, 8.8, "amar_s", col=False)
    m.bloco(-4.0, 4.0, -0.6, 0.6, 1.0, 4.0, "tronco_s", col=False)
    m.bloco(-2.6, 2.6, -5.9, -5.0, 3.6, 4.4, "vm_s", col=False)                  # toldo
    for sx in (-1, 1):
        m.bloco(sx * 5.1 - 0.1, sx * 5.1 + 0.1, -1.2, 1.2, 3.0, 6.0, "ouro_s", col=False)
    for k, q in enumerate((4.6, 4.0, 3.0, 1.8)):                                  # cúpula de bolha
        m.bloco(-q, q, -q, q, 8.8 + k * 1.3, 10.1 + k * 1.3, "cupula_s", col=False)
    m.bloco(-0.3, 0.3, -0.3, 0.3, 14.0, 16.0, "ouro_s", col=False)


def modelo_leilao(m):
    """Casa de leilão (folha S2): fachada rosa e dourada, pórtico, grande cúpula pastel e galerias laterais."""
    m.bloco(-20.0, 20.0, -14.0, 14.0, 0.0, 1.2, "pedra_s")
    m.bloco(-16.0, 16.0, -10.0, 10.0, 1.2, 12.0, "rosa_s")
    for sx in (-1, 1):
        m.bloco(sx * 17.0 - 3.0, sx * 17.0 + 3.0, -9.0, 9.0, 1.2, 8.0, "amar_s")  # alas coloridas
        m.bloco(sx * 17.0 - 3.6, sx * 17.0 + 3.6, -9.6, 9.6, 8.0, 8.8, "ouro_s", col=False)
    for x in range(-14, 15, 4):
        m.bloco(x - 0.6, x + 0.6, -11.0, -10.0, 1.2, 11.0, "amar_s", col=False)
    m.bloco(-17.0, 17.0, -11.5, 11.5, 12.0, 13.4, "ouro_s", col=False)
    for k in range(6):                                                           # cúpula pastel
        q = 10.0 - k * 1.5
        m.bloco(-q, q, -q * 0.85, q * 0.85, 13.4 + k * 1.7, 15.1 + k * 1.7, "cupula_s", col=(k < 2))
    m.bloco(-0.3, 0.3, -0.3, 0.3, 23.6, 27.0, "ouro_s", col=False)
    m.bloco(-5.0, 5.0, -16.0, -10.0, 0.0, 1.2, "pedra_s")
    m.bloco(-2.0, 2.0, -10.2, -9.8, 1.2, 7.0, "tronco_s2", col=False)           # porta


MODELOS = {"sb_mangue": modelo_mangue, "sb_bolha": modelo_bolha, "sb_leilao": modelo_leilao}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
