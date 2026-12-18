# -*- coding: utf-8 -*-
"""
Visual do PREFEITO BOODLE (Orange Town) — peças do sistema de aparência do Modo História (10/12/2026).
Referência do Codex: art_src/references/orange_town_codex/npcs_boodle_nami_mohji.png (1ª fileira).

    blender --background --python tools/blender/orange_town_visual.py

Saída: assets/models/acessorios/{elmo,bigode,couraca}_boodle.glb. Convenções de `customizacao_codex.py` (como `higuma_visual.py`).
Só NPC (EXCLUSIVAS_DE_NPC).
"""
import os

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
L, P = _base["L"], _base["P"]

ACO, ACO_ESCURO, FERRUGEM = (0.27, 0.28, 0.3), (0.12, 0.12, 0.14), (0.28, 0.1, 0.03)


def elmo_boodle():
    """Elmo de aço remendado com a plaqueta na frente e rebites. Origem no TOPO do crânio."""
    limpar()
    aco, escuro = mat("Elmo", ACO, 0.5, 0.5), mat("ElmoEscuro", ACO_ESCURO, 0.5, 0.55)
    ferrugem, latao = mat("Ferrugem", FERRUGEM, 0.2, 0.8), mat("Latao", (0.4, 0.24, 0.05), 0.5, 0.45)
    larg, prof = L + 0.09, P + 0.07
    p = [caixa("Cupula", (larg - 0.14, prof - 0.18, 0.09), (0, 0, 0.14), aco), caixa("Corpo", (larg, prof, 0.16), (0, 0, 0.02), aco),
         caixa("Aba", (larg + 0.06, prof + 0.06, 0.045), (0, 0, -0.07), escuro), caixa("Crista", (0.07, prof - 0.2, 0.03), (0, 0, 0.19), escuro),
         caixa("Plaqueta", (0.14, 0.03, 0.17), (0, prof * 0.5 + 0.01, 0.07), latao), caixa("PlaquetaVao", (0.06, 0.012, 0.08), (0, prof * 0.5 + 0.028, 0.07), escuro),
         caixa("Mancha", (0.11, 0.012, 0.08), (0.17, prof * 0.5 + 0.002, 0.04), ferrugem)]
    for x in (-0.24, -0.14, 0.14, 0.24):
        p.append(caixa("Rebite", (0.035, 0.02, 0.035), (x, prof * 0.5 + 0.008, -0.025), escuro))
    for s in (1, -1):
        for y in (-0.2, 0.0, 0.2):
            p.append(caixa("RebiteLado", (0.02, 0.035, 0.035), (s * (larg * 0.5 + 0.006), y, -0.025), escuro))
    exportar(p, "acessorios", "elmo_boodle")


def bigode_boodle():
    """Bigodão branco de pontas caídas, sobrancelhas grossas e as costeletas. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo = mat("Barba", (0.82, 0.8, 0.76), 0.0, 0.95)
    p = [caixa("Meio", (0.14, 0.06, 0.07), (0, 0.045, -0.075), pelo)]
    for s in (1, -1):
        p.append(caixa("Asa", (0.12, 0.055, 0.08), (s * 0.11, 0.042, -0.095), pelo))
        p.append(caixa("Ponta", (0.07, 0.045, 0.07), (s * 0.19, 0.035, -0.13), pelo))
        p.append(caixa("Fim", (0.04, 0.035, 0.05), (s * 0.225, 0.03, -0.17), pelo))
        p.append(caixa("Sobrancelha", (0.15, 0.03, 0.045), (s * 0.115, 0.022, 0.125), pelo))
        p.append(caixa("Costeleta", (0.06, 0.12, 0.2), (s * (L * 0.5), -0.07, -0.05), pelo))
    exportar(p, "acessorios", "bigode_boodle")


def couraca_boodle():
    """Peitoral rebitado, ombreiras, cinto com fivela, tassetes e a capa vermelha remendada. Origem no nó Chest."""
    limpar()
    aco, escuro = mat("Couraca", ACO, 0.5, 0.5), mat("CouracaEscura", ACO_ESCURO, 0.5, 0.55)
    ferrugem, latao = mat("Ferrugem", FERRUGEM, 0.2, 0.8), mat("Latao", (0.55, 0.33, 0.05), 0.5, 0.45)
    capa, sombra = mat("Capa", (0.22, 0.015, 0.02), 0.0, 0.9), mat("CapaSombra", (0.13, 0.008, 0.012), 0.0, 0.9)
    remendo, couro = mat("Remendo", (0.3, 0.17, 0.06), 0.0, 0.9), mat("Couro", (0.09, 0.04, 0.015), 0.0, 0.85)
    p = [caixa("Peitoral", (0.44, 0.07, 0.34), (0, 0.215, 0.02), aco), caixa("Barriga", (0.38, 0.06, 0.14), (0, 0.215, -0.22), aco),
         caixa("Vinco", (0.025, 0.012, 0.3), (0, 0.253, 0.02), escuro), caixa("Mancha", (0.1, 0.012, 0.09), (0.11, 0.252, -0.07), ferrugem),
         caixa("Cinto", (0.52, 0.47, 0.085), (0, 0.0, -0.36), couro), caixa("Fivela", (0.13, 0.035, 0.11), (0, 0.245, -0.36), latao),
         caixa("FivelaVao", (0.065, 0.012, 0.05), (0, 0.266, -0.36), couro)]
    for s in (1, -1):
        for z in (0.15, -0.11):
            p.append(caixa("Rebite", (0.035, 0.02, 0.035), (s * 0.18, 0.255, z), escuro))
        p.append(caixa("Tira", (0.055, 0.02, 0.16), (s * 0.15, 0.222, 0.25), couro))
        p.append(caixa("Ombreira", (0.2, 0.36, 0.1), (s * 0.33, 0.0, 0.24), aco))
        p.append(caixa("OmbreiraAba", (0.12, 0.38, 0.05), (s * 0.4, 0.0, 0.17), escuro))
        p.append(caixa("Tassete", (0.17, 0.05, 0.17), (s * 0.16, 0.235, -0.48), aco))
        p.append(caixa("TasseteRebite", (0.04, 0.012, 0.04), (s * 0.16, 0.265, -0.46), escuro))
        p.append(caixa("CapaGola", (0.09, 0.3, 0.07), (s * 0.2, -0.04, 0.3), capa))
    for i, (larg, z) in enumerate(((0.52, 0.17), (0.58, -0.04), (0.64, -0.25), (0.68, -0.46))):
        p.append(caixa("Capa%d" % i, (larg, 0.035, 0.22), (0, -0.245 - i * 0.012, z), capa if i % 2 == 0 else sombra))
    for i in range(6):                                   # barra rasgada
        p.append(caixa("Farrapo", (0.08, 0.035, 0.06 + 0.04 * (i % 2)), (-0.27 + i * 0.108, -0.285, -0.59 - 0.02 * (i % 2)), capa))
    for x, z, w in ((-0.12, -0.1, 0.17), (0.17, -0.43, 0.14)):
        p.append(caixa("Remendo", (w, 0.012, w), (x, -0.285, z), remendo))
        for k in (-1, 1):
            p.append(caixa("Ponto", (0.025, 0.012, 0.025), (x + k * w * 0.55, -0.292, z), couro))
    exportar(p, "acessorios", "couraca_boodle")


if __name__ == "__main__":
    elmo_boodle()
    bigode_boodle()
    couraca_boodle()
    print("[orange] 3 peças exportadas")
