#!/usr/bin/env python3
"""Variantes PRÓPRIAS de pirata, marinheiro e bandido (26/11/2026, pedido do dono).

    python3 -I tools/mine_piece/variantes_humanoides.py [--so pirate marine bandit] [--ids pirate_m1 ...]

5 variantes por facção: 3 masculinas (`_m1.._m3`) e 2 femininas (`_f1`, `_f2`). Mesmo esqueleto e mesmas animações do
`PIRATA` de `reconstruir_primeira_ilha.py` (os pivôs são os que as animações do mod giram); a MALHA é nossa (cubos
próprios) e a TEXTURA é do Codex em `art_src/reconstrucao/texturas/<id>.png` (sem ela, entra a provisória lisa que o
gerador desenha com as cores sugeridas aqui). Saída: `mapas/modelos/pi_<id>.glb` + briefing de UV em `art_src/reconstrucao/`.

Armas (osso `itemMainHand`, cubos próprios):
  pirata    sabre reto de guarda dourada (o mesmo do pirata original);
  marinheiro espada reta de cabo branco e guarda azul;
  bandido   TERÇADO CURVO enferrujado (lâmina em degraus, com dentes) — só nas variantes de espada;
            MOSQUETE de cano longo, coronha e fecho de pederneira — só em `bandit_m3` e `bandit_f2` (os atiradores).
Quem atira: `src/historia/bandidos/atirador_de_mosquete.gd` (recarga e animação de recarregar).
"""
import argparse
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import reconstruir_primeira_ilha as R  # noqa: E402

_empacotar_original = R.empacotar


def _atlas_128(cubos):
    """Todas as variantes usam atlas 128x128 (o Codex pinta sempre o mesmo tamanho); falha se algum não couber."""
    w, h, pos = _empacotar_original(cubos)
    if (w, h) != (128, 128):
        # reempacota no atlas grande: o mesmo algoritmo, começando em 128x128
        ordem = sorted(range(len(cubos)), key=lambda i: -R.tam_caixa(cubos[i][2])[1])
        x = y = alt = 0
        novo = {}
        for i in ordem:
            cw, ch = R.tam_caixa(cubos[i][2])
            if x + cw > 128:
                x, y, alt = 0, y + alt, 0
            if y + ch > 128:
                raise SystemExit("variante não coube em 128x128")
            novo[i] = (x, y)
            x += cw
            alt = max(alt, ch)
        return 128, 128, [novo[i] for i in range(len(cubos))]
    return w, h, pos


R.empacotar = _atlas_128
OSSOS = R.PIRATA["ossos"]
PELES = {"claro": "#e0b08a", "medio": "#c08a5e", "escuro": "#7a4e32", "palido": "#efd0b4"}


def cubo(osso, o, s, cor, nome):
    return (osso, list(o), list(s), cor, nome)


# ----------------------------------------------------------------------------- peças reutilizáveis

def corpo(sexo, pele, camisa, calca, bota):
    """Cabeça, tronco, braços, pernas. Mulher: tronco e braços mais finos, cabeça 7x7x7."""
    c = []
    if sexo == "m":
        c += [cubo("head", [-4, 24, -4], [8, 7, 8], pele, "cabeca"), cubo("head", [-0.5, 24.5, -5], [1, 2, 1], pele, "nariz"),
              cubo("torso", [-4.5, 12, -2.5], [9, 12, 5], camisa, "camisa"),
              cubo("right_arm", [-8, 12, -2], [4, 12, 4], camisa, "braco_d"), cubo("right_arm", [-8.5, 12, -2.5], [5, 3, 5], pele, "punho_d"),
              cubo("left_arm", [4, 12, -2], [4, 12, 4], camisa, "braco_e"), cubo("left_arm", [3.5, 12, -2.5], [5, 3, 5], pele, "punho_e")]
    else:
        c += [cubo("head", [-3.5, 24, -3.5], [7, 7, 7], pele, "cabeca"), cubo("head", [-0.5, 24.5, -4.5], [1, 1, 1], pele, "nariz"),
              cubo("torso", [-4, 12, -2], [8, 12, 4], camisa, "camisa"), cubo("torso", [-4.5, 11, -2.5], [9, 3, 5], camisa, "quadril"),
              cubo("right_arm", [-7, 12, -1.5], [3, 12, 3], camisa, "braco_d"), cubo("right_arm", [-7.5, 12, -2], [4, 3, 4], pele, "punho_d"),
              cubo("left_arm", [4, 12, -1.5], [3, 12, 3], camisa, "braco_e"), cubo("left_arm", [3.5, 12, -2], [4, 3, 4], pele, "punho_e")]
    c += [cubo("right_leg", [-4, 0, -2], [4, 12, 4], calca, "perna_d"), cubo("right_leg", [-4.5, 0, -3.5], [5, 4, 6], bota, "bota_d"),
          cubo("left_leg", [0, 0, -2], [4, 12, 4], calca, "perna_e"), cubo("left_leg", [-0.5, 0, -3.5], [5, 4, 6], bota, "bota_e")]
    return c


def olhos(cor="#1c1c1c"):
    return [cubo("head", [-3, 27, -4.6], [2, 1, 1], cor, "olho_d"), cubo("head", [1, 27, -4.6], [2, 1, 1], cor, "olho_e")]


def cabelo_curto(cor, f=False):
    if f:
        return [cubo("head", [-4, 30, -4], [8, 2, 8], cor, "cabelo_topo"), cubo("head", [-4, 24, 3.5], [8, 6, 1], cor, "cabelo_nuca")]
    return [cubo("head", [-4.5, 30, -4.5], [9, 2, 9], cor, "cabelo_topo"), cubo("head", [-4.5, 25, 4], [9, 5, 1], cor, "cabelo_nuca")]


def cabelo_longo(cor):
    return [cubo("head", [-4, 30, -4], [8, 2, 8], cor, "cabelo_topo"), cubo("head", [-4, 17, 3.5], [8, 13, 2], cor, "cabelo_costas"),
            cubo("head", [-4.5, 24, -3], [1, 6, 6], cor, "cabelo_lado_d"), cubo("head", [3.5, 24, -3], [1, 6, 6], cor, "cabelo_lado_e")]


def rabo_de_cavalo(cor):
    return [cubo("head", [-4, 30, -4], [8, 2, 8], cor, "cabelo_topo"), cubo("head", [-4, 24, 3.5], [8, 6, 1], cor, "cabelo_nuca"),
            cubo("head", [-1, 22, 4.5], [2, 9, 2], cor, "rabo")]


def coque(cor):
    return [cubo("head", [-4, 30, -4], [8, 2, 8], cor, "cabelo_topo"), cubo("head", [-4, 24, 3.5], [8, 6, 1], cor, "cabelo_nuca"),
            cubo("head", [-2, 30, 2], [4, 4, 4], cor, "coque")]


def barba(cor, m=True):
    return [cubo("head", [-4.5, 21, -4.6], [9, 4, 1], cor, "barba_frente"), cubo("head", [-4.5, 21, -4], [1, 4, 8], cor, "barba_lado_d"),
            cubo("head", [3.5, 21, -4], [1, 4, 8], cor, "barba_lado_e")]


def tapa_olho(cor="#1c1c1c"):
    return [cubo("head", [1, 27, -5], [2, 2, 1], cor, "tapa_olho"), cubo("head", [-4.5, 29, -4.5], [9, 1, 9], cor, "tira_tapa")]


def cinto(cor="#5a3a1e", fivela="#c9a227"):
    return [cubo("torso", [-5, 13, -3], [10, 2, 6], cor, "cinto"), cubo("torso", [-1, 13, -3.5], [2, 2, 1], fivela, "fivela")]


def bandana(cor, nó=True):
    c = [cubo("head", [-4.5, 29, -4.5], [9, 2, 9], cor, "bandana")]
    if nó:
        c += [cubo("head", [-1, 26, 4.5], [2, 4, 1], cor, "bandana_no"), cubo("head", [0.5, 24, 4.5], [2, 3, 1], cor, "bandana_ponta")]
    return c


def chapeu_de_pirata(copa, aba):
    return [cubo("head", [-4.5, 31, -4.5], [9, 3, 9], copa, "chapeu_copa"), cubo("head", [-6, 30.5, -6], [12, 1, 12], aba, "chapeu_aba")]


def tricornio(cor, pena):
    return [cubo("head", [-4.5, 31, -4.5], [9, 3, 9], cor, "tricornio_copa"), cubo("head", [-6, 30.5, -4.5], [12, 1, 9], cor, "tricornio_aba"),
            cubo("head", [-4.5, 30.5, -6.5], [9, 1, 2], cor, "tricornio_frente"), cubo("head", [4.5, 32, 0], [1, 5, 2], pena, "pena")]


def bone_marinha(cor, faixa, emblema):
    return [cubo("head", [-4.5, 30, -4.5], [9, 3, 9], cor, "bone_copa"), cubo("head", [-4.5, 29, -4.5], [9, 1, 9], faixa, "bone_faixa"),
            cubo("head", [-4, 29, -6.5], [8, 1, 2], faixa, "bone_pala"), cubo("head", [-1.5, 30, -5], [3, 3, 1], emblema, "bone_emblema")]


def quepe(cor, faixa, emblema):
    return [cubo("head", [-4.5, 30, -4.5], [9, 4, 9], cor, "quepe_copa"), cubo("head", [-5, 29, -5], [10, 1, 10], faixa, "quepe_faixa"),
            cubo("head", [-4, 29, -7], [8, 1, 2], "#1c1c24", "quepe_pala"), cubo("head", [-1.5, 30.5, -5.5], [3, 3, 1], emblema, "quepe_emblema")]


def colarinho_marinha(cor_gola, cor_lenco):
    return [cubo("torso", [-5, 22, -3], [10, 2, 6], cor_gola, "gola"), cubo("torso", [-1.5, 17, -3.2], [3, 6, 1], cor_lenco, "lenco")]


def casaco_longo(cor, debrum):
    return [cubo("torso", [-5, 3, -3], [10, 9, 6], cor, "casaco_saia"), cubo("torso", [-5, 12, -3], [10, 12, 6], cor, "casaco_peito"),
            cubo("torso", [-0.5, 3, -3.5], [1, 21, 1], debrum, "casaco_botoes"), cubo("right_arm", [-8.5, 15, -2.5], [5, 9, 5], cor, "casaco_manga_d"),
            cubo("left_arm", [3.5, 15, -2.5], [5, 9, 5], cor, "casaco_manga_e")]


def colete(cor):
    return [cubo("torso", [-5, 12, -3], [10, 11, 6], cor, "colete")]


def saia(cor):
    return [cubo("torso", [-5, 6, -3], [10, 6, 6], cor, "saia")]


def mascara(cor):
    return [cubo("head", [-4.5, 24, -4.8], [9, 3, 1], cor, "mascara_baixo"), cubo("head", [-4.5, 24, -4], [1, 3, 8], cor, "mascara_lado_d"),
            cubo("head", [3.5, 24, -4], [1, 3, 8], cor, "mascara_lado_e")]


def capuz(cor, dentro):
    return [cubo("head", [-5, 29, -5], [10, 3, 10], cor, "capuz_topo"), cubo("head", [-5, 22, 4], [10, 10, 1], cor, "capuz_costas"),
            cubo("head", [-5, 24, -5], [1, 7, 9], cor, "capuz_lado_d"), cubo("head", [4, 24, -5], [1, 7, 9], cor, "capuz_lado_e"),
            cubo("torso", [-5.5, 8, 3], [11, 16, 1], dentro, "capa_costas")]


def chapeu_largo(cor, faixa):
    return [cubo("head", [-4.5, 31, -4.5], [9, 2, 9], cor, "chapeu_copa"), cubo("head", [-7, 30, -7], [14, 1, 14], cor, "chapeu_aba"),
            cubo("head", [-4.5, 30, -4.5], [9, 1, 9], faixa, "chapeu_faixa")]


def cartucheira(cor, bolsa):
    return [cubo("torso", [-5, 18, -3], [10, 2, 6], cor, "bandoleira"), cubo("torso", [-5, 14, -3.5], [3, 4, 1], bolsa, "bolsa_cartucho")]


def lenço_pescoco(cor):
    return [cubo("torso", [-4.5, 22, -3], [9, 2, 6], cor, "lenco_pescoco")]


def brinco(cor="#d4af37"):
    return [cubo("head", [-4.7, 25, -0.5], [1, 2, 1], cor, "brinco")]


# ----------------------------------------------------------------------------- armas (osso itemMainHand)

def sabre_de_pirata():
    return [cubo("itemMainHand", [-6.5, 11.5, -1.5], [1, 1, 3], "#5a3a1e", "sabre_cabo"), cubo("itemMainHand", [-8, 10.5, -2.5], [4, 3, 1], "#c9a227", "sabre_guarda"),
            cubo("itemMainHand", [-6.5, 11, -14.5], [1, 2, 12], "#c4ccd4", "sabre_lamina"), cubo("itemMainHand", [-6.5, 11.5, -16.5], [1, 1, 2], "#e8eef2", "sabre_ponta")]


def espada_de_marinheiro():
    return [cubo("itemMainHand", [-6.5, 11.5, -1.5], [1, 1, 3], "#f1f1f1", "espada_cabo"), cubo("itemMainHand", [-8, 10.5, -2.5], [4, 3, 1], "#2f5fa8", "espada_guarda"),
            cubo("itemMainHand", [-6.5, 11, -15.5], [1, 2, 13], "#d8e0e8", "espada_lamina"), cubo("itemMainHand", [-6.5, 11.5, -17.5], [1, 1, 2], "#f4f8fb", "espada_ponta")]


def tercado_curvo():
    """Terçado de bandido: lâmina larga e CURVA em três degraus (sobe na ponta), costas denteadas, cabo enrolado em couro."""
    return [cubo("itemMainHand", [-6.5, 11.5, -1.5], [1, 1, 4], "#3a2a1a", "tercado_cabo"), cubo("itemMainHand", [-7.5, 10.5, -3], [3, 3, 1], "#6b6258", "tercado_guarda"),
            cubo("itemMainHand", [-6.5, 10.5, -8], [1, 3, 5], "#8d8f93", "tercado_lamina_1"), cubo("itemMainHand", [-6.5, 11, -12], [1, 3, 4], "#9aa0a6", "tercado_lamina_2"),
            cubo("itemMainHand", [-6.5, 12, -15], [1, 3, 3], "#a9b0b6", "tercado_lamina_3"), cubo("itemMainHand", [-6.5, 13.5, -17], [1, 2, 2], "#c4ccd4", "tercado_ponta"),
            cubo("itemMainHand", [-6.5, 8.5, -9], [1, 2, 2], "#7a5a3a", "tercado_dente_1"), cubo("itemMainHand", [-6.5, 9, -12], [1, 2, 2], "#7a5a3a", "tercado_dente_2"),
            cubo("itemMainHand", [-6.5, 8, -8], [1, 1, 3], "#5a3a1e", "tercado_ferrugem")]


def mosquete():
    """Mosquete de pederneira: cano longo e fino com boca alargada, coronha de madeira, fecho/cão e vareta de socar sob o cano.
    Aponta para −Z (frente) com a mão no meio; a coronha fica atrás da mão. A vareta é um cubo próprio (`mosquete_vareta`) para a animação de recarga."""
    return [cubo("itemMainHand", [-6.5, 11, -17], [1, 1, 15], "#4a4d52", "mosquete_cano"), cubo("itemMainHand", [-7, 10.5, -19], [2, 2, 2], "#2f3135", "mosquete_boca"),
            cubo("itemMainHand", [-6.5, 10, -15], [1, 1, 13], "#6a4a2a", "mosquete_vareta"), cubo("itemMainHand", [-7, 9.5, -3], [2, 3, 5], "#7a4e2a", "mosquete_madeira"),
            cubo("itemMainHand", [-6.5, 8.5, 2], [1, 4, 5], "#6a3f1f", "mosquete_coronha"), cubo("itemMainHand", [-6.5, 12, -3], [1, 2, 2], "#b8b8bc", "mosquete_cao"),
            cubo("itemMainHand", [-6.5, 11, -4], [1, 1, 1], "#c9a227", "mosquete_panela")]


# ----------------------------------------------------------------------------- as 15 variantes

def pirata(v):
    P = PELES
    if v == "m1":      # o pirata original (camisa vermelha, chapéu preto, tapa-olho, sabre) — mantém `pi_pirate` como referência
        c = corpo("m", "#d9a074", "#b8322f", "#3b3f5c", "#2b1d12") + cinto() + [cubo("torso", [-5, 22, -3], [10, 2, 6], "#e8e0c8", "gola")]
        c += tapa_olho() + chapeu_de_pirata("#2a2a33", "#1f1f27") + sabre_de_pirata()
    elif v == "m2":    # barbudo de bandana e camisa listrada
        c = corpo("m", P["medio"], "#e8e2cf", "#4a3b2a", "#2b1d12") + cinto("#3a2616") + olhos() + bandana("#2f4f8f") + barba("#2a1a10") + brinco() + sabre_de_pirata()
    elif v == "m3":    # careca, peito à mostra, colete aberto e lenço
        c = corpo("m", P["escuro"], P["escuro"], "#6b5b3a", "#2b1d12") + colete("#7a2a22") + cinto("#2a1a10") + olhos("#f0f0f0") + brinco() + lenço_pescoco("#c9a227") + sabre_de_pirata()
    elif v == "f1":    # capitã: tricórnio com pena, cabelo longo, blusa branca e corselete
        c = corpo("f", P["claro"], "#e8e0c8", "#2f2f45", "#2b1d12") + colete("#8a2a2a") + cinto("#3a2616") + olhos() + cabelo_longo("#a8431f") + tricornio("#2a2430", "#c8202a") + sabre_de_pirata()
    else:              # f2: bandana vermelha, rabo de cavalo, calça listrada e saia curta
        c = corpo("f", P["medio"], "#3f7f8f", "#2f3a4a", "#3a2616") + saia("#7a3a22") + cinto("#2a1a10") + olhos() + rabo_de_cavalo("#1c1410") + bandana("#b8322f", False) + sabre_de_pirata()
    return c


def marinheiro(v):
    P = PELES
    BRANCO, AZUL, ESC = "#f2f2f2", "#2f5fa8", "#1c2a4a"
    if v == "m1":      # recruta: camisa branca de gola azul e boné
        c = corpo("m", P["claro"], BRANCO, "#e8e8ee", "#1c1c24") + colarinho_marinha(AZUL, "#c8202a") + cinto("#1c1c24") + olhos() + cabelo_curto("#3a2a1a") + bone_marinha(BRANCO, AZUL, "#c9a227")
    elif v == "m2":    # oficial: casaco longo azul-marinho e quepe
        c = corpo("m", P["medio"], ESC, "#1c2a4a", "#101018") + casaco_longo(ESC, "#c9a227") + olhos() + cabelo_curto("#1c1410") + quepe(BRANCO, "#1c1c24", "#c9a227")
    elif v == "m3":    # sargento: barbudo, colete e boné, cartucheira
        c = corpo("m", P["escuro"], BRANCO, "#2f3a5a", "#1c1c24") + colete(AZUL) + cartucheira("#3a2616", "#5a3a1e") + olhos("#f0f0f0") + barba("#2a1a10") + bone_marinha(BRANCO, ESC, "#c9a227")
    elif v == "f1":    # recruta: coque e boné
        c = corpo("f", P["claro"], BRANCO, "#e8e8ee", "#1c1c24") + colarinho_marinha(AZUL, "#c8202a") + saia("#2f5fa8") + cinto("#1c1c24") + olhos() + coque("#7a4a22") + bone_marinha(BRANCO, AZUL, "#c9a227")
    else:              # f2: oficial de cabelo longo, casaco longo e quepe
        c = corpo("f", P["palido"], ESC, "#1c2a4a", "#101018") + casaco_longo(ESC, "#c9a227") + olhos() + cabelo_longo("#d8c27a") + quepe(BRANCO, "#1c1c24", "#c9a227")
    return c + espada_de_marinheiro()


def bandido(v):
    P = PELES
    if v == "m1":      # espadachim: bandana vermelha, máscara e colete de couro
        c = corpo("m", P["medio"], P["medio"], "#3a3a44", "#2a1a10") + colete("#5c3d22") + cinto("#2a1a10", "#8a8a8a") + olhos() + bandana("#a8201a") + mascara("#2a2a2e") + tercado_curvo()
    elif v == "m2":    # espadachim encapuzado: capuz e capa
        c = corpo("m", P["claro"], "#4a4538", "#2f2f2a", "#2a1a10") + cinto("#2a1a10", "#8a8a8a") + olhos() + capuz("#3f3b30", "#2a2720") + mascara("#1c1c1c") + tercado_curvo()
    elif v == "m3":    # ATIRADOR: chapéu largo, barba e cartucheira cruzada
        c = corpo("m", P["escuro"], "#6a5a3a", "#3a3326", "#2a1a10") + colete("#4a3a22") + cartucheira("#2a1a10", "#5a3a1e") + cinto("#2a1a10", "#8a8a8a") + olhos("#f0f0f0") + barba("#1c1410") + chapeu_largo("#4a3a22", "#a8201a") + mosquete()
    elif v == "f1":    # espadachim: rabo de cavalo, lenço no rosto, corselete de couro
        c = corpo("f", P["claro"], "#7a2a2a", "#3a3a44", "#2a1a10") + colete("#4a3022") + saia("#3a3a44") + cinto("#2a1a10", "#8a8a8a") + olhos() + rabo_de_cavalo("#1c1410") + mascara("#7a1a1a") + tercado_curvo()
    else:              # f2: ATIRADORA: chapéu largo, cabelo curto, cartucheira
        c = corpo("f", P["medio"], "#5a6a4a", "#3a3326", "#2a1a10") + colete("#3a2c1c") + cartucheira("#2a1a10", "#5a3a1e") + cinto("#2a1a10", "#8a8a8a") + olhos() + cabelo_curto("#3a1c10", True) + chapeu_largo("#3a3326", "#7a1a1a") + mosquete()
    return c


FAMILIAS = {"pirate": pirata, "marine": marinheiro, "bandit": bandido}
VARIANTES = ["m1", "m2", "m3", "f1", "f2"]


def spec_de(familia, v):
    return {"animacao": R.PIRATA["animacao"], "ossos": OSSOS, "cubos": FAMILIAS[familia](v)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so", nargs="*", choices=list(FAMILIAS))
    ap.add_argument("--ids", nargs="*")
    a = ap.parse_args()
    for fam in FAMILIAS:
        if a.so and fam not in a.so:
            continue
        for v in VARIANTES:
            mid = f"{fam}_{v}"
            if a.ids and mid not in a.ids:
                continue
            R.gerar(mid, spec_de(fam, v))


if __name__ == "__main__":
    main()
