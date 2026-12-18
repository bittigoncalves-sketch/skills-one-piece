#!/usr/bin/env python3
"""Aldeões (18/12), bandos de Krieg e Kuro e a Doll (17/12) do Codex → corpos animados `pi_<nome>_ref.glb`.
Uso: python3 -I tools/mine_piece/montar_aldeoes_e_bandos.py
A escala é COMUM a todos (1,80 m do remaster = 2,45 do rig, a altura de um adulto), para criança sair criança e Krieg sair grande.
"""
from pathlib import Path
import math
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import montar_remaster_humanoide as H

RAIZ = Path(__file__).resolve().parents[2]
A = RAIZ / 'remaster/treino_katana/aldeoes'
B = RAIZ / 'remaster/mercado_fauna_e_bandos'
ADULTO = 1.80

LOTE = {  # origem: (sexo do rig, nome, abertura) — π/2 = o modelo já vem de braços abaixados
    A / '01_makino': ('f', 'makino', math.pi / 2), A / '02_higuma': ('m', 'higuma', math.pi / 2),
    A / '03_woop_slap': ('m', 'woop_slap', math.pi / 2), A / '04_boodle': ('m', 'boodle', math.pi / 2),
    A / '05_kaya': ('f', 'kaya', math.pi / 2), A / '06_ninjin': ('m', 'ninjin', math.pi / 2),
    A / '07_piiman': ('m', 'piiman', math.pi / 2), A / '08_tamanegi': ('m', 'tamanegi', math.pi / 2),
    B / 'bando_krieg/01_don_krieg': ('m', 'krieg', math.pi / 2), B / 'bando_krieg/02_gin': ('m', 'gin', math.pi / 2),
    B / 'bando_krieg/03_pearl': ('m', 'pearl', math.pi / 2), B / 'bando_kuro/01_kuro': ('m', 'kuro', math.pi / 2),
    B / 'bando_kuro/02_jango': ('m', 'jango', math.pi / 2), B / 'bando_kuro/03_sham': ('m', 'sham', math.pi / 2),
    B / 'bando_kuro/04_buchi': ('m', 'buchi', math.pi / 2), B / 'doll/01_doll': ('f', 'doll', 0.0),
}


def altura(glb):
    doc, _ = H.ler(glb)
    _, mundo = H.mundos(doc)
    ys = []
    for i, n in enumerate(doc['nodes']):
        if 'mesh' not in n:
            continue
        for p in doc['meshes'][n['mesh']]['primitives']:
            a = doc['accessors'][p['attributes']['POSITION']]
            for x in (a['min'][0], a['max'][0]):
                for y in (a['min'][1], a['max'][1]):
                    for z in (a['min'][2], a['max'][2]):
                        ys.append(H.ponto(mundo(i), (x, y, z))[1])
    return max(ys) - min(ys)


for origem, (sexo, nome, abertura) in LOTE.items():
    glb = f'{origem}.glb'
    h = altura(glb)
    H.main(glb, str(RAIZ / f'tools/mine_piece/rig_humanoide_{sexo}.glb'), str(RAIZ / f'mapas/modelos/pi_{nome}_ref.glb'),
           2.45 * h / ADULTO, com_sabre=False, abertura=abertura)
    print(f'pi_{nome}_ref {h:.2f} m')
