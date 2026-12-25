"""PEÇAS do deserto e da mata de árvores gigantes (24/12/2026). z = 0 no chão; a base desce para não flutuar no relevo em degraus.
    blender -b --python tools/blender/pecas_quentes.py   ->  mapas/modelos/{arvore_colossal,tronco_oco,cacto_gigante,rocha_do_deserto}.glb
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402


def novo(id_, px, cores):
    b = D.Bicho(id_, px)
    b.osso("corpo", "root", (0, 0, 0))
    for nome, cor, tipo, cor2 in cores:
        b.mat(nome, cor, tipo, cor2)
    return b


MADEIRA = (("casca", "#6b4a2e", "manchas", "#543822"), ("claro", "#82603c", "manchas", "#6b4a2e"), ("musgo", "#5d8a35", "manchas", "#4a7129"))


def arvore():
    """26 m: tronco de 4,6 m, raízes que se abrem, galhos e a copa em andares, toda acima de 14 m para a luta caber embaixo."""
    b, r = novo("arvore_colossal", 0.25, MADEIRA + (("folha", "#4d8a34", "manchas", "#3c7028"), ("folha2", "#68a83e", "manchas", "#4d8a34"), ("sombra", "#356126", "manchas", "#294e1d"))), random.Random(11)
    for k in range(9):
        w = 4.6 - 0.24 * k
        b.caixa("corpo", (0.12 * math.sin(k), 0.12 * math.cos(k * 1.7), 2.2 * k + 0.6), (w, w * 0.94, 2.35), "casca" if k % 2 else "claro")
    for k in range(8):                                              # raízes em três degraus
        a = k * math.tau / 8 + 0.2
        for d, h, w in ((2.5, 2.4, 1.5), (3.5, 1.4, 1.3), (4.5, 0.6, 1.1)):
            d *= r.uniform(0.92, 1.08)
            b.caixa("corpo", (math.cos(a) * d, math.sin(a) * d, h / 2 - 0.4), (w, w, h + 0.8), "casca" if k % 2 else "claro")
    for x, y, z in ((2.2, 0.5, 5.0), (-2.15, -0.6, 7.6), (0.4, 2.1, 9.8), (-0.6, -2.1, 3.4)):
        b.caixa("corpo", (x, y, z), (1.3, 1.3, 0.5), "musgo")
    for k in range(6):                                              # galhos subindo para a copa
        a = k * math.tau / 6
        for j in range(3):
            b.caixa("corpo", (math.cos(a) * (2.4 + 1.7 * j), math.sin(a) * (2.4 + 1.7 * j), 15.2 + 0.9 * j + 0.5 * (k % 2)), (1.9, 1.9, 1.2), "casca")
    for z, raio, n, cor in ((16.6, 7.4, 9, "sombra"), (18.8, 7.0, 9, "folha"), (21.2, 5.4, 7, "folha2"), (23.4, 3.2, 5, "folha")):
        b.caixa("corpo", (0, 0, z + 0.3), (raio * 1.25, raio * 1.2, 2.3), cor)
        for k in range(n):
            a = (k + r.uniform(-0.2, 0.2)) * math.tau / n
            w = r.uniform(3.4, 4.8)
            b.caixa("corpo", (math.cos(a) * raio * 0.72, math.sin(a) * raio * 0.72, z + r.uniform(-0.5, 0.6)), (w, w * r.uniform(0.85, 1.1), r.uniform(1.9, 2.7)), cor if k % 3 else "folha2")
    b.caixa("corpo", (0, 0, 25.2), (3.6, 3.4, 1.6), "folha2")
    return b


def tronco():
    """Tronco caído e oco, 13 m: dá para atravessar por dentro (vão de 2,9 m)."""
    b, r = novo("tronco_oco", 0.2, MADEIRA + (("miolo", "#b08a58", "manchas", "#96713f"),)), random.Random(3)
    for k in range(5):
        x = -5.2 + 2.6 * k
        for a, (y, z, w, h) in enumerate(((0, 3.55, 2.7, 0.8), (0, -0.1, 2.9, 0.5), (1.75, 1.7, 0.8, 2.9), (-1.75, 1.7, 0.8, 2.9), (1.35, 3.1, 0.9, 0.8), (-1.35, 3.1, 0.9, 0.8))):
            if a == 0 and k == 1:
                continue                                            # buraco no teto: entra luz
            b.caixa("corpo", (x + r.uniform(-0.05, 0.05), y, z), (2.66, w, h), "casca" if (k + a) % 2 else "claro")
        if k in (0, 2, 3):
            b.caixa("corpo", (x, 0.3, 4.05), (1.9, 1.7, 0.3), "musgo")
    for x in (-6.4, 6.4):
        for y, z, w, h in ((0, 3.5, 2.0, 0.5), (1.75, 1.7, 0.5, 2.2), (-1.75, 1.7, 0.5, 2.2)):
            b.caixa("corpo", (x, y, z), (0.3, w, h), "miolo")
    b.caixa("corpo", (2.4, 2.6, 2.6), (1.0, 1.4, 1.0), "casca"); b.caixa("corpo", (2.4, 3.4, 3.2), (0.8, 0.8, 1.3), "claro")
    return b


def cacto():
    b = novo("cacto_gigante", 0.12, (("verde", "#5b8f4a", "pelo", "#4a7a3b"), ("claro", "#7bae62", "pelo", "#5b8f4a"), ("espinho", "#efe3b6", "liso", "#efe3b6"), ("flor", "#e0527c", "liso", "#e0527c")))
    b.caixa("corpo", (0, 0, 2.4), (1.3, 1.3, 5.6), "verde"); b.caixa("corpo", (0, 0, 5.35), (1.0, 1.0, 0.4), "claro")
    for sx, z, alt in ((1, 2.2, 1.9), (-1, 3.1, 1.5)):
        b.caixa("corpo", (sx * 1.1, 0, z), (1.2, 0.86, 0.86), "verde"); b.caixa("corpo", (sx * 1.6, 0, z + alt / 2), (0.86, 0.86, alt + 0.6), "verde"); b.caixa("corpo", (sx * 1.6, 0, z + alt + 0.4), (0.6, 0.6, 0.3), "flor")
    for k in range(6):
        for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            b.caixa("corpo", (sx * 0.7 + 0.3 * sy, sy * 0.7 + 0.3 * sx, 0.6 + 0.8 * k), (0.12, 0.12, 0.12), "espinho")
    b.caixa("corpo", (0.1, 0.1, 5.65), (0.6, 0.6, 0.36), "flor")
    return b


def rocha():
    """Rocha gasta pelo vento: pé fino e topo largo, em camadas."""
    b, r = novo("rocha_do_deserto", 0.2, (("a", "#c08a4e", "manchas", "#a87640"), ("b", "#a8683a", "manchas", "#8f562e"), ("c", "#d8a868", "manchas", "#c08a4e"))), random.Random(9)
    for k, (w, h) in enumerate(((5.2, 1.6), (3.9, 1.2), (3.0, 1.3), (3.3, 1.0), (4.6, 1.1), (5.8, 1.2), (5.0, 0.8))):
        z = (-0.5, 1.0, 2.1, 3.3, 4.2, 5.2, 6.3)[k]
        b.caixa("corpo", (0.12 * k, r.uniform(-0.2, 0.2), z + h / 2), (w, w * r.uniform(0.72, 0.86), h + 0.05), "abcabca"[k])
        b.caixa("corpo", (0.12 * k + w * 0.34, w * 0.2, z + h / 2 - 0.1), (w * 0.46, w * 0.5, h * 0.8), "bcabcab"[k])
    return b


for faz in (arvore, tronco, cacto, rocha):
    D.limpar()
    F.exportar_peca(faz())
