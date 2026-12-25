# -*- coding: utf-8 -*-
"""
Peças de aparência dos personagens de Shells Town (05/12/2026), a partir das folhas do Codex em
art_src/references/shells_town_codex/ (zoro_amarrado_e_de_pe.png, coby_tres_vistas.png):
  - bandana PRETA do Zoro, amarrada cobrindo o alto da cabeça, nó atrás com duas pontas caídas;
  - óculos REDONDOS de aro preto fino do Coby (lentes claras: o olho aparece).
O resto dos dois sai do catálogo e das cores da ficha: cabelo verde (exclusivo de NPC), as 3 espadas (`espadas_zoro`), brincos,
haramaki = a barriga pintada de verde (`VisualDeMorador`, chave `barriga`).

Rodar:
    blender --background --python tools/blender/shells_town_visual.py

Saída (encaixes em `DetalhesHistoria.ENCAIXE_DE_ACESSORIOS`; liberadas só para NPC em `AparenciaHistoria.EXCLUSIVAS_DE_NPC`):
    assets/models/acessorios/bandana_zoro.glb   (origem no TOPO do crânio, como os cabelos e a bandana_faixa)
    assets/models/acessorios/oculos_coby.glb    (origem no TOPO do crânio, como oculos_escuros_grandes)

Convenções e auxiliares vêm de customizacao_codex.py: X = largura, Y = FRENTE, Z = para cima.
"""
import os

import bpy

_AQUI = os.path.dirname(os.path.abspath(__file__))
_base = {"__name__": "customizacao_codex_base", "__file__": os.path.join(_AQUI, "customizacao_codex.py")}
exec(open(_base["__file__"], encoding="utf-8").read(), _base)        # só as definições
limpar, mat, caixa, exportar = _base["limpar"], _base["mat"], _base["caixa"], _base["exportar"]
CAB_L, CAB_P = _base["CAB_L"], _base["CAB_P"]


def bandana_zoro():
    """Faixa na testa na altura da bandana_faixa (z −0,185…−0,055), tampa por cima do cabelo e nó atrás com duas pontas longas."""
    limpar()
    pano = mat("Bandana", (0.06, 0.06, 0.07), 0.0, 0.85)
    dobra = mat("BandanaDobra", (0.12, 0.12, 0.14), 0.0, 0.85)
    p = []
    g = 0.03
    larg, prof = CAB_L + g * 2, CAB_P + g * 2
    zc, h = -0.12, 0.15
    p.append(caixa("Frente", (larg, 0.035, h), (0, prof * 0.5 - 0.017, zc), pano))
    p.append(caixa("Tras", (larg, 0.035, h + 0.06), (0, -(prof * 0.5 - 0.017), zc + 0.03), pano))
    for s in (1, -1):
        p.append(caixa("Lado", (0.035, prof, h), (s * (larg * 0.5 - 0.017), 0, zc), pano))
        p.append(caixa("LadoAlto", (0.035, prof * 0.9, 0.06), (s * (larg * 0.5 - 0.03), -0.01, -0.02), pano))
    p.append(caixa("Tampa", (larg - 0.04, prof - 0.04, 0.05), (0, -0.01, 0.015), pano))   # cobre o alto do cabelo
    p.append(caixa("Dobra", (larg + 0.004, 0.02, 0.03), (0, prof * 0.5 - 0.005, zc - 0.06), dobra))   # barra dobrada na testa
    yk = -prof * 0.5 - 0.035
    p.append(caixa("No", (0.13, 0.08, 0.10), (0, yk, zc + 0.01), dobra))
    for s in (1, -1):
        for i in range(4):
            p.append(caixa("Ponta%d" % i, (0.06, 0.035, 0.08), (s * (0.05 + i * 0.025), yk - 0.03 - i * 0.015, zc - 0.06 - i * 0.07), pano))
    exportar(p, "acessorios", "bandana_zoro")


def oculos_coby():
    """Dois aros quadrados-arredondados (voxel) com lente clara, ponte e hastes até as orelhas, no gabarito de oculos_escuros_grandes
    (X ±0,285, frente em Y ≈ 0,40–0,45, Z −0,145…0)."""
    limpar()
    aro = mat("Aro", (0.04, 0.04, 0.05), 0.2, 0.5)
    p = []
    y = CAB_P * 0.5 + 0.03
    zc, lado, esp = -0.235, 0.15, 0.022            # na altura dos olhos (a 1ª, em −0,075, ficava na testa: vitrine de 05/12)
    for s in (1, -1):
        xc = s * 0.12
        p.append(caixa("AroCima", (lado - 0.04, 0.02, esp), (xc, y, zc + lado / 2 - esp / 2), aro))
        p.append(caixa("AroBaixo", (lado - 0.04, 0.02, esp), (xc, y, zc - lado / 2 + esp / 2), aro))
        p.append(caixa("AroFora", (esp, 0.02, lado - 0.04), (xc + s * (lado / 2 - esp / 2), y, zc), aro))
        p.append(caixa("AroDentro", (esp, 0.02, lado - 0.04), (xc - s * (lado / 2 - esp / 2), y, zc), aro))
        for cx, cz in ((1, 1), (1, -1), (-1, 1), (-1, -1)):                                   # cantos recuados = aro "redondo" em voxel
            p.append(caixa("Canto", (0.025, 0.02, 0.025), (xc + cx * (lado / 2 - 0.03), y, zc + cz * (lado / 2 - 0.03)), aro))
        # sem lente: uma lente opaca (o glTF daqui não exporta transparência) escondia os olhos — vitrine de 05/12
        p.append(caixa("Haste", (0.018, y - 0.05, 0.02), (s * (0.12 + lado / 2 + 0.005), (y + 0.05) / 2, zc + 0.03), aro))
    p.append(caixa("Ponte", (0.07, 0.02, 0.02), (0, y, zc + 0.02), aro))
    exportar(p, "acessorios", "oculos_coby")


if __name__ == "__main__":
    bandana_zoro()
    oculos_coby()
    print("[shells_town_visual] 2 peças exportadas")
