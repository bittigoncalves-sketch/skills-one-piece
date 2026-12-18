# -*- coding: utf-8 -*-
"""
Visual do HIGUMA (bandido da montanha, Dawn Island) — peças do sistema de aparência do Modo História (03/12/2026).

Referência: as duas imagens do personagem no MyAnimeList (anime, ep. 4 e Episode of Luffy), guardadas em
art_src/references/higuma/. O que elas mostram e virou forma aqui:
  - cabelo PRETO LONGO até os ombros, repartido no meio, mechas soltas emoldurando o rosto, COQUE no alto atrás;
  - bigode FINO caído nos cantos + CAVANHAQUE longo e pontudo (preto);
  - casaco aberto (a cor bordô vem do NPC: `capa`), PEITO à mostra e COLAR de contas GRANDES laranja.

Rodar:
    blender --background --python tools/blender/higuma_visual.py

Saída:
    assets/models/cabelos/cabelo_higuma.glb            (cor neutra: o catálogo tinge com `cor_cabelo`)
    assets/models/acessorios/cavanhaque_higuma.glb     (preto; origem no centro da FACE FRONTAL, como barba_cheia_bigode)
    assets/models/acessorios/peito_aberto_higuma.glb   (pele "moreno" + contas laranja; origem no nó Chest, como colar_contas)

Convenções e auxiliares (limpar, mat, caixa, exportar, L, P, NEUTRO) vêm de customizacao_codex.py:
Blender X = largura, Y = FRENTE, Z = para cima; cabeça 0,50 × 0,50 × 0,74.
"""
import os
import sys

import bpy

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)        # só as definições: o bloco __main__ de lá não roda
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
L, P, NEUTRO = _base["L"], _base["P"], _base["NEUTRO"]

PRETO = (0.05, 0.045, 0.045)
PELE_MORENO = (0x64 / 255.0, 0x34 / 255.0, 0x1d / 255.0)   # #a56c49 em linear aproximado (tons.json "moreno"), escurecido p/ casar com a skin
CONTA = (0.95, 0.42, 0.05)
CONTA_ESCURA = (0.55, 0.18, 0.02)


def cabelo_higuma():
    """Longo até os ombros, repartido no meio, mechas na frente das orelhas, coque no alto atrás. Origem no TOPO do crânio."""
    limpar()
    cab = mat("Cabelo", NEUTRO, 0.0, 0.95)
    fita = mat("Fita", (0.20, 0.10, 0.06), 0.0, 0.8)
    p = [caixa("Calota", (L, P, 0.10), (0, 0, -0.05), cab)]
    # Nuca: cai até os ombros em três degraus que alargam um pouco (o volume do cabelo solto).
    p.append(caixa("Nuca1", (L + 0.02, 0.09, 0.42), (0, -(P * 0.5 - 0.02), -0.21), cab))
    p.append(caixa("Nuca2", (L + 0.06, 0.10, 0.26), (0, -(P * 0.5 - 0.01), -0.55), cab))
    p.append(caixa("Nuca3", (L - 0.04, 0.08, 0.12), (0, -(P * 0.5 - 0.02), -0.72), cab))
    for sx in (1, -1):
        # Laterais longas (cobrem a orelha) e a mecha da frente, que desce rente ao rosto além do queixo, em pontas desiguais.
        p.append(caixa("Lado", (0.065, P * 0.75, 0.50), (sx * (L * 0.5 - 0.02), -P * 0.12, -0.25), cab))
        p.append(caixa("LadoBaixo", (0.075, P * 0.55, 0.24), (sx * (L * 0.5 - 0.01), -P * 0.20, -0.60), cab))
        p.append(caixa("MechaFrente", (0.08, 0.10, 0.62), (sx * (L * 0.5 - 0.03), P * 0.36, -0.31), cab))
        p.append(caixa("PontaFrente", (0.06, 0.08, 0.12), (sx * (L * 0.5 - 0.05), P * 0.38, -0.68), cab))
        # Franja repartida no meio: duas abas que caem pelas têmporas (o centro da testa fica livre, como na referência).
        p.append(caixa("Franja", (0.17, 0.07, 0.20), (sx * 0.15, P * 0.5 - 0.025, -0.10), cab))
        p.append(caixa("FranjaPonta", (0.09, 0.06, 0.10), (sx * 0.19, P * 0.5 - 0.02, -0.24), cab))
    # Coque no alto, puxado para trás, com uma amarração escura.
    # Pequeno e baixo, no alto de TRÁS da cabeça (a 1ª versão, alta no meio, lia como cartola).
    p.append(caixa("Coque", (0.15, 0.13, 0.10), (0, -0.24, 0.045), cab))
    p.append(caixa("Amarra", (0.17, 0.15, 0.03), (0, -0.23, 0.005), fita))
    exportar(p, "cabelos", "cabelo_higuma")


def cavanhaque_higuma():
    """Bigode fino que cai nos cantos da boca + cavanhaque longo e pontudo. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo = mat("Barba", PRETO, 0.0, 0.95)
    # Fino (a 1ª versão, 0,035 de altura + cantos largos, virava um bloco escuro na boca).
    p = [caixa("BigodeE", (0.10, 0.03, 0.022), (-0.06, 0.03, -0.075), pelo),
         caixa("BigodeD", (0.10, 0.03, 0.022), (0.06, 0.03, -0.075), pelo)]
    for sx in (1, -1):
        p.append(caixa("BigodeCai", (0.025, 0.03, 0.07), (sx * 0.115, 0.03, -0.11), pelo))
    # Cavanhaque: estreito no queixo e afinando em degraus até a ponta, bem abaixo do queixo (como no anime).
    p.append(caixa("Queixo", (0.10, 0.05, 0.08), (0, 0.035, -0.24), pelo))
    p.append(caixa("Cav1", (0.08, 0.05, 0.10), (0, 0.04, -0.33), pelo))
    p.append(caixa("Cav2", (0.055, 0.045, 0.09), (0, 0.045, -0.42), pelo))
    p.append(caixa("Cav3", (0.03, 0.04, 0.08), (0, 0.05, -0.50), pelo))
    exportar(p, "acessorios", "cavanhaque_higuma")


def peito_aberto_higuma():
    """O casaco ABERTO: um V de pele por cima do peito (o casaco bordô é a `capa` do NPC) e o colar de contas laranja grandes.
    Origem no nó Chest (mesma de colar_contas: anel do pescoço em z ≈ 0,26, frente em y ≈ 0,19)."""
    limpar()
    pele = mat("Pele", PELE_MORENO, 0.0, 0.7)
    conta = mat("Conta", CONTA, 0.0, 0.45)
    escura = mat("ContaEscura", CONTA_ESCURA, 0.0, 0.5)
    p = []
    # V de pele em degraus (voxel), rente à frente do tronco.
    for i, (largura, z) in enumerate(((0.30, 0.25), (0.26, 0.18), (0.21, 0.11), (0.16, 0.04), (0.10, -0.03), (0.05, -0.09))):
        p.append(caixa("PeitoV%d" % i, (largura, 0.012, 0.075), (0, 0.192, z), pele))
    # Colar: contas grandes em volta do pescoço e caindo em U sobre o peito (a referência mostra contas do tamanho de um polegar).
    import math
    for i in range(14):
        a = i / 14 * 2 * math.pi
        if math.sin(a) > 0.35:          # a frente do anel é a parte que desce em U (abaixo)
            continue
        p.append(caixa("ContaAnel", (0.075, 0.075, 0.075), (0.20 * math.cos(a), 0.17 * math.sin(a), 0.27), conta))
    for k in range(9):
        t = k / 8.0
        x = (t - 0.5) * 0.34
        z = 0.24 - 0.13 * (1.0 - (2.0 * t - 1.0) ** 2)
        p.append(caixa("ContaU", (0.08, 0.06, 0.08), (x, 0.215, z), conta if k % 2 == 0 else escura))
    exportar(p, "acessorios", "peito_aberto_higuma")


if __name__ == "__main__":
    cabelo_higuma()
    cavanhaque_higuma()
    peito_aberto_higuma()
    print("[higuma] 3 peças exportadas")
