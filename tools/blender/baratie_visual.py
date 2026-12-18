# -*- coding: utf-8 -*-
"""
Visual de ZEFF e SANJI (Baratie) — peças do sistema de aparência do Modo História (10/12/2026).
Referências do Codex: art_src/references/baratie_codex/{zeff,sanji}_tres_vistas.png. A perna de pau do Zeff fica de fora
(o sistema de aparência não troca membros).

    blender --background --python tools/blender/baratie_visual.py

Saída: assets/models/cabelos/cabelo_sanji.glb e assets/models/acessorios/{toque,bigode,dolma}_zeff.glb, {rosto,paleto}_sanji.glb.
Convenções de `customizacao_codex.py` (como `higuma_visual.py`): o olho coberto pela franja é o do lado +X. Só NPC.
"""
import os
import random

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
L, P, NEUTRO = _base["L"], _base["P"], _base["NEUTRO"]

OURO = (0.75, 0.45, 0.05)


def cabelo_sanji():
    """Corte cheio e liso, em mechas, com a franja caída sobre o olho de +X. Origem no TOPO do crânio."""
    limpar()
    cab = mat("Cabelo", NEUTRO, 0.0, 0.9)
    rng = random.Random(5)
    p = [caixa("Calota", (L + 0.05, P + 0.04, 0.13), (0, 0, -0.01), cab), caixa("Topo", (L - 0.1, P - 0.14, 0.07), (0.02, 0, 0.08), cab)]
    for s in (1, -1):                                        # laterais, em mechas desencontradas
        for i in range(8):
            y = -P * 0.5 + 0.05 + i * 0.092
            if y > 0.2:
                continue
            h = rng.uniform(0.32, 0.46)
            p.append(caixa("Lado", (0.075, 0.095, h), (s * (L * 0.5 + 0.005), y, 0.03 - h / 2), cab))
    for i in range(7):                                       # nuca
        x = -L * 0.5 + 0.04 + i * 0.077
        h = rng.uniform(0.4, 0.52)
        p.append(caixa("Nuca", (0.08, 0.075, h), (x, -P * 0.5 + 0.01, 0.03 - h / 2), cab))
    yf = P * 0.5 + 0.005
    for x, h in ((0.27, 0.46), (0.2, 0.43), (0.13, 0.38), (0.06, 0.3), (-0.01, 0.17), (-0.08, 0.12), (-0.15, 0.1), (-0.22, 0.16), (-0.27, 0.28)):
        p.append(caixa("Franja", (0.074, 0.06, h), (x, yf, 0.03 - h / 2), cab))
    exportar(p, "cabelos", "cabelo_sanji")


def rosto_sanji():
    """Sobrancelha enrolada, cavanhaque ralo e o cigarro. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo = mat("Barba", (0.2, 0.1, 0.02), 0.0, 0.95)
    papel, brasa = mat("Papel", (0.85, 0.83, 0.78), 0.0, 0.8), mat("Brasa", (0.7, 0.12, 0.01), 0.0, 0.6)
    p = []
    x, z = -0.11, 0.13                                       # a sobrancelha visível (lado −X): traço com o caracol na ponta
    p.append(caixa("Sobrancelha", (0.11, 0.015, 0.018), (x, 0.022, z), pelo))
    for dx, dz, w, h in ((-0.07, 0.0, 0.018, 0.06), (-0.095, 0.025, 0.06, 0.018), (-0.12, 0.0, 0.018, 0.05), (-0.103, -0.016, 0.032, 0.016)):
        p.append(caixa("Caracol", (w, 0.015, h), (x + dx, 0.022, z + dz), pelo))
    for k in range(5):
        p.append(caixa("Cavanhaque", (0.016, 0.012, 0.028), (-0.05 + k * 0.025, 0.02, -0.24), pelo))
    p.append(caixa("Cigarro", (0.028, 0.15, 0.028), (-0.08, 0.09, -0.15), papel))
    p.append(caixa("Brasa", (0.03, 0.025, 0.03), (-0.08, 0.175, -0.15), brasa))
    exportar(p, "acessorios", "rosto_sanji")


def paleto_sanji():
    """Gola amarela da camisa, gravata escura e as duas fileiras de botões. Origem no nó Chest."""
    limpar()
    camisa, gravata = mat("Camisa", (0.8, 0.45, 0.03), 0.0, 0.85), mat("Gravata", (0.05, 0.015, 0.01), 0.0, 0.8)
    ouro, lapela = mat("Botao", OURO, 0.4, 0.4), mat("Lapela", (0.03, 0.03, 0.04), 0.0, 0.8)
    p = []
    for i, (w, z) in enumerate(((0.22, 0.23), (0.17, 0.165), (0.12, 0.1), (0.07, 0.035))):
        p.append(caixa("V%d" % i, (w, 0.012, 0.07), (0, 0.194, z), camisa))
    p.append(caixa("Gravata", (0.055, 0.018, 0.24), (0, 0.204, 0.12), gravata))
    for s in (1, -1):
        for k in range(5):
            p.append(caixa("Lapela", (0.05, 0.02, 0.075), (s * (0.155 - k * 0.026), 0.202, 0.24 - k * 0.062), lapela))
        for k in range(3):
            p.append(caixa("Botao", (0.045, 0.025, 0.045), (s * 0.085, 0.208, -0.09 - k * 0.12), ouro))
    exportar(p, "acessorios", "paleto_sanji")


def toque_zeff():
    """O chapéu de cozinheiro altíssimo, canelado. Origem no TOPO do crânio."""
    limpar()
    pano, vinco = mat("Toque", (0.86, 0.85, 0.82), 0.0, 0.9), mat("ToqueVinco", (0.66, 0.65, 0.62), 0.0, 0.9)
    larg, prof = L - 0.02, 0.5
    p = [caixa("Banda", (larg + 0.08, prof + 0.12, 0.17), (0, 0, 0.0), pano), caixa("Tubo", (larg - 0.1, prof - 0.08, 0.95), (0, 0, 0.55), pano),
         caixa("Copa", (larg - 0.02, prof, 0.13), (0, 0, 1.08), pano), caixa("Tampa", (larg - 0.12, prof - 0.1, 0.05), (0, 0, 1.16), vinco)]
    for x in (-0.12, 0.0, 0.12):
        for s in (1, -1):
            p.append(caixa("Vinco", (0.028, 0.014, 0.9), (x, s * (prof - 0.08) * 0.5, 0.55), vinco))
    for y in (-0.1, 0.1):
        for s in (1, -1):
            p.append(caixa("VincoLado", (0.014, 0.028, 0.9), (s * (larg - 0.1) * 0.5, y, 0.55), vinco))
    exportar(p, "acessorios", "toque_zeff")


def bigode_zeff():
    """Bigodão loiro com as duas tranças compridas, cavanhaque e sobrancelhas. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo, sombra = mat("Barba", (0.75, 0.5, 0.08), 0.0, 0.95), mat("BarbaSombra", (0.5, 0.3, 0.04), 0.0, 0.95)
    laco = mat("Laco", (0.02, 0.07, 0.3), 0.0, 0.8)
    p = [caixa("Meio", (0.13, 0.055, 0.065), (0, 0.042, -0.075), pelo), caixa("Cavanhaque", (0.07, 0.045, 0.13), (0, 0.035, -0.26), pelo)]
    for s in (1, -1):
        p.append(caixa("Asa", (0.13, 0.05, 0.065), (s * 0.12, 0.04, -0.09), pelo))
        p.append(caixa("Sobrancelha", (0.15, 0.03, 0.04), (s * 0.115, 0.022, 0.12), pelo))
        for i in range(7):                                   # a trança: gomos alternados que caem para fora
            r = 0.085 - i * 0.004
            p.append(caixa("Tranca", (r, r * 0.8, 0.075), (s * (0.2 + i * 0.022 + (0.012 if i % 2 else -0.012)), 0.05 + (0.02 if i > 2 else 0.0), -0.13 - i * 0.068),
                           pelo if i % 2 == 0 else sombra))
        p.append(caixa("Laco", (0.065, 0.065, 0.035), (s * 0.35, 0.07, -0.6), laco))
        p.append(caixa("Ponta", (0.05, 0.045, 0.06), (s * 0.36, 0.07, -0.645), pelo))
    exportar(p, "acessorios", "bigode_zeff")


def dolma_zeff():
    """Dólmã de botões dourados, lenço azul no pescoço e o avental amarrado. Origem no nó Chest."""
    limpar()
    pano, vinco = mat("Avental", (0.86, 0.85, 0.82), 0.0, 0.9), mat("AventalVinco", (0.66, 0.65, 0.62), 0.0, 0.9)
    lenco, ouro = mat("Lenco", (0.02, 0.08, 0.35), 0.0, 0.85), mat("Botao", OURO, 0.4, 0.4)
    p = [caixa("Gola", (0.34, 0.42, 0.055), (0, 0, 0.29), lenco), caixa("No", (0.09, 0.05, 0.07), (0, 0.215, 0.22), lenco),
         caixa("Faixa", (0.5, 0.45, 0.075), (0, 0, -0.35), vinco), caixa("Avental", (0.42, 0.035, 0.38), (0, 0.222, -0.57), pano)]
    for s in (1, -1):
        p.append(caixa("PontaDoLenco", (0.05, 0.02, 0.13), (s * 0.04, 0.22, 0.13), lenco))
        for k in range(3):
            p.append(caixa("Botao", (0.04, 0.022, 0.04), (s * 0.11, 0.2, 0.08 - k * 0.14), ouro))
        p.append(caixa("Dobra", (0.02, 0.012, 0.34), (s * 0.11, 0.243, -0.57), vinco))
    exportar(p, "acessorios", "dolma_zeff")


if __name__ == "__main__":
    for fn in (cabelo_sanji, rosto_sanji, paleto_sanji, toque_zeff, bigode_zeff, dolma_zeff):
        fn()
    print("[baratie] 6 peças exportadas")
