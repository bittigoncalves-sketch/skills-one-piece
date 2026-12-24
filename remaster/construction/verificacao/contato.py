"""Mede a menor altura de cada sola ou bota em relação ao patamar da cidade.
Use em uma sessão nova do Blender. Após -- informe pasta das cenas e CSV novo.
Nada é salvo nas cenas. A unidade adotada é um metro por unidade do Blender.
"""
import csv
import sys
from pathlib import Path

import bpy
from mathutils import Vector


def medir(caminho, saida):
    bpy.ops.wm.open_mainfile(filepath=str(caminho))
    cena = bpy.context.scene
    if caminho.name == "salto_personagem.blend":
        alvos = ["Base sola", "Base sola.001"]
    else:
        alvos = ["Leme pirata bota_d", "Leme pirata bota_e"]
    solo, = [o for o in cena.objects if "patamar_00" in o.name and "Maciço" in o.name]
    # O alvo é a superfície fixa, sem os efeitos e as pedras sobre o piso.
    for col in bpy.data.collections:
        if col.name in {"Mar", "Aura e onomatopeias", "Impacto"}:
            col.hide_viewport = True
    for quadro in range(130, cena.frame_end + 1):
        cena.frame_set(quadro)
        inversa = solo.matrix_world.inverted()
        vertical = inversa.to_3x3() @ Vector((0, 0, -1))
        linha = [caminho.name, quadro]
        for alvo in alvos:
            objeto = cena.objects[alvo]
            # As botas são rígidas. Ignorar a casca do contorno desenhado.
            baixo = min((objeto.matrix_world @ v.co for v in objeto.data.vertices),
                        key=lambda ponto: ponto.z)
            origem = inversa @ Vector((baixo.x, baixo.y, 20))
            acerto, local, *_ = solo.ray_cast(origem, vertical)
            if not acerto:
                raise RuntimeError(f"Sem piso sob {alvo} em {caminho.name}, quadro {quadro}")
            delta = baixo.z - (solo.matrix_world @ local).z
            linha.append(f"{100 * delta:.3f}")
        saida.writerow(linha)


pasta, destino = [Path(x).resolve() for x in sys.argv[sys.argv.index("--") + 1:]]
with destino.open("x", encoding="utf-8", newline="") as arquivo:
    saida = csv.writer(arquivo, lineterminator="\n")
    saida.writerow(["arquivo", "quadro", "sola_ou_bota_d_cm", "sola_001_ou_bota_e_cm"])
    for nome in ("salto_personagem.blend", "salto_pirata_v4.blend", "salto_pirata_v5.blend"):
        medir(pasta / nome, saida)
