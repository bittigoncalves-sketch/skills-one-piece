# -*- coding: utf-8 -*-
"""
Visual de GENZO e NOJIKO (Vila Cocoyasi) — peças do sistema de aparência do Modo História (10/12/2026).
Referências do Codex: art_src/references/arlong_codex/{genzo,nojiko}_tres_vistas.png.

    blender --background --python tools/blender/arlong_visual.py

Saída: assets/models/acessorios/{quepe,rosto}_genzo.glb e faixa_nojiko.glb. Convenções de `customizacao_codex.py`. Só NPC.
"""
import math
import os

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
L, P = _base["L"], _base["P"]


def quepe_genzo():
    """Quepe azul de guarda com a aba, o distintivo e o cata-vento no alto. Origem no TOPO do crânio."""
    limpar()
    azul, escuro = mat("Quepe", (0.025, 0.04, 0.16, 1), 0.0, 0.9), mat("Aba", (0.012, 0.014, 0.03), 0.2, 0.5)
    ouro, madeira = mat("Ouro", (0.75, 0.45, 0.05), 0.5, 0.4), mat("Madeira", (0.35, 0.18, 0.05), 0.0, 0.8)
    pano, ponta = mat("Pa", (0.85, 0.78, 0.6), 0.0, 0.9), mat("PaPonta", (0.55, 0.03, 0.02), 0.0, 0.9)
    larg, prof = L + 0.09, P + 0.06
    p = [caixa("Banda", (larg, prof, 0.09), (0, 0, 0.0), escuro), caixa("Copa", (larg + 0.08, prof + 0.04, 0.12), (0, 0, 0.1), azul),
         caixa("Tampa", (larg - 0.04, prof - 0.1, 0.04), (0, 0, 0.18), azul), caixa("Aba", (larg - 0.12, 0.16, 0.03), (0, prof * 0.5 + 0.06, -0.04), escuro),
         caixa("Distintivo", (0.09, 0.025, 0.09), (0, prof * 0.5 + 0.025, 0.07), ouro),
         caixa("Haste", (0.04, 0.04, 0.2), (0, 0, 0.29), madeira), caixa("Pe", (0.12, 0.12, 0.04), (0, 0, 0.21), madeira),
         caixa("Miolo", (0.07, 0.07, 0.07), (0, 0.035, 0.4), ouro)]
    for ang in (45, 135, 225, 315):                          # as quatro pás, de frente
        c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        for k in range(1, 6):
            r = k * 0.05
            p.append(caixa("Pa", (0.06, 0.025, 0.06), (c * r, 0.03, 0.4 + s * r), ponta if k == 5 else pano))
    exportar(p, "acessorios", "quepe_genzo")


def rosto_genzo():
    """Bigode preto caído, sobrancelhas pesadas e as cicatrizes em X. Origem no centro da FACE FRONTAL."""
    limpar()
    pelo, cicatriz = mat("Barba", (0.012, 0.01, 0.01), 0.0, 0.95), mat("Cicatriz", (0.3, 0.07, 0.04), 0.0, 0.7)
    p = [caixa("Meio", (0.14, 0.045, 0.06), (0, 0.032, -0.08), pelo)]
    for s in (1, -1):
        p.append(caixa("Asa", (0.1, 0.04, 0.055), (s * 0.1, 0.03, -0.095), pelo))
        p.append(caixa("Ponta", (0.04, 0.035, 0.07), (s * 0.15, 0.028, -0.13), pelo))
        p.append(caixa("Sobrancelha", (0.15, 0.025, 0.045), (s * 0.115, 0.02, 0.12), pelo))
    for cz in (0.0, -0.09):                                  # dois X na bochecha de −X
        for k in range(-2, 3):
            for sinal in (1, -1):
                p.append(caixa("X", (0.018, 0.01, 0.018), (-0.17 + k * 0.016, 0.014, cz + sinal * k * 0.016), cicatriz))
    exportar(p, "acessorios", "rosto_genzo")


def faixa_nojiko():
    """Faixa vermelha na testa com os arcos claros. Origem no TOPO do crânio."""
    limpar()
    pano, risco = mat("Faixa", (0.35, 0.025, 0.015), 0.0, 0.9), mat("FaixaRisco", (0.8, 0.6, 0.4), 0.0, 0.9)
    larg, prof = L + 0.095, P + 0.085
    p = [caixa("Frente", (larg, 0.03, 0.1), (0, prof * 0.5, -0.12), pano), caixa("Tras", (larg, 0.03, 0.1), (0, -prof * 0.5, -0.12), pano)]
    for s in (1, -1):
        p.append(caixa("Lado", (0.03, prof, 0.1), (s * larg * 0.5, 0, -0.12), pano))
    for k in range(6):
        x = -0.24 + k * 0.096
        for dx, dz in ((-0.026, -0.018), (0.0, 0.016), (0.026, -0.018)):
            p.append(caixa("Arco", (0.026, 0.012, 0.022), (x + dx, prof * 0.5 + 0.018, -0.12 + dz), risco))
    exportar(p, "acessorios", "faixa_nojiko")


if __name__ == "__main__":
    for fn in (quepe_genzo, rosto_genzo, faixa_nojiko):
        fn()
    print("[arlong] 3 peças exportadas")
