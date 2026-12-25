"""NINHO GIGANTE da mini ilha do pássaro (24/12/2026): anel de galhos em blocos, forro de penas e três ovos. Marco da ilha, 7 m de largura.
    blender -b --python tools/blender/ninho_gigante.py      ->  mapas/modelos/ninho_gigante.glb (z = 0 no chão)
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402

PASTA = os.path.join(D.RAIZ, "art_src", "blender", "feras_raras")
D.PASTA_TEX_PROV = os.path.join(PASTA, "azulejos")

D.limpar()
b = D.Bicho("ninho_gigante", 0.09)
b.osso("corpo", "root", (0, 0, 0))
b.mat("galho", "#7a5534", "pelo"); b.mat("galho2", "#563920", "pelo"); b.mat("palha", "#c9a45c", "pelo")
b.mat("pena", "#e8799c", "penas", "#c9557c"); b.mat("ovo", "#f6ead2"); b.mat("pinta", "#c9557c")
r = random.Random(8)
for andar in range(6):                                                         # anel que abre para cima
    raio, z = 2.55 + 0.12 * andar, 0.16 + 0.27 * andar
    n = 20
    for k in range(n):
        a = math.tau * (k + 0.5 * (andar % 2)) / n
        x, y = math.cos(a) * raio, math.sin(a) * raio
        comp = r.uniform(0.95, 1.5)
        deitado = abs(math.sin(a)) > abs(math.cos(a))                          # o galho acompanha a volta do anel
        b.caixa("corpo", (x, y, z + r.uniform(-0.04, 0.04)), (comp, 0.34, 0.28) if deitado else (0.34, comp, 0.28), r.choice(("galho", "galho2", "galho")))
for k in range(12):                                                            # pontas soltas para fora
    a = math.tau * k / 12 + 0.13
    x, y = math.cos(a) * 3.2, math.sin(a) * 3.2
    b.caixa("corpo", (x, y, r.uniform(0.7, 1.7)), (0.9, 0.16, 0.16) if abs(math.cos(a)) > 0.7 else (0.16, 0.9, 0.16), "galho2")
b.caixa("corpo", (0, 0, 0.3), (4.4, 3.0, 0.42), "palha"); b.caixa("corpo", (0, 0, 0.29), (3.0, 4.4, 0.42), "palha")
for x, y, s in ((-0.85, 0.35, 1.0), (0.8, 0.55, 0.92), (0.1, -0.85, 1.06)):
    for z, w, h in ((0.2, 0.86, 0.4), (0.62, 1.12, 0.5), (1.06, 0.96, 0.42), (1.38, 0.62, 0.26)):
        b.caixa("corpo", (x, y, 0.5 + z * s), (w * s, w * s, h * s), "ovo")
    for dx, dz in ((0.3, 0.6), (-0.25, 0.85), (0.05, 0.4)):
        b.caixa("corpo", (x + dx * s, y, 0.5 + dz * s), (0.2, 1.16 * s, 0.2), "pinta")
for x, y in ((1.5, -1.3), (-1.6, -0.9), (-0.2, 1.7)):
    b.caixa("corpo", (x, y, 0.55), (0.28, 0.95, 0.06), "pena")
rig, corpo = b.montar()
corpo.parent = None
corpo.modifiers.clear()
corpo.vertex_groups.clear()
bpy.data.objects.remove(rig)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PASTA, "ninho_gigante.blend"), compress=True)
bpy.ops.object.select_all(action="DESELECT")
corpo.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(D.PASTA_GLB, "ninho_gigante.glb"), export_format="GLB", use_selection=True, export_yup=True, export_animations=False)
print("OK ninho", len(b.caixas), "caixas", tuple(round(v, 2) for v in corpo.dimensions))
