# -*- coding: utf-8 -*-
"""
Prancha de conferência dos chefes JÁ CONVERTIDOS, numa imagem só (até 768 px), sem abrir janela.

    blender -b -P tools/blender/prancha_de_chefe.py -- <saida.png> <colunas> <item> [<item> ...]

Item = `modelo[@giro[@clipe:quadro[@escala]]]`. Giro em graus: 0 = de frente, 180 = de costas, 90 = de lado. Clipe `-` = pose de repouso.
`ArmaGuardada` vai para a mão nos clipes de arma, como no jogo (src/historia/east_blue/arma_guardada.gd). Ex.:
    [FOCO=2.2,1.0] ... -- p.png 4 pi_smoker_ref pi_smoker_ref@180 pi_arlong_ref pi_smoker_ref@30@sword_overhead:6
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

assert bpy.app.background
MODELOS = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "mapas", "modelos"))
ARMA = ("sword", "right_arm_up")
PASSO_X, PASSO_Z = 1.95, 3.15
saida, colunas, itens = (lambda a: (a[0], int(a[1]), a[2:]))(sys.argv[sys.argv.index("--") + 1:])
bpy.ops.wm.read_factory_settings(use_empty=True)
cena = bpy.context.scene
linhas = math.ceil(len(itens) / colunas)
for i, item in enumerate(itens):
    ident, giro, clipe, escala = (item.split("@") + ["0", "-", "1"][item.count("@"):])[:4]
    antes = set(cena.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELOS, ident + ".glb"))
    novos = [o for o in cena.objects if o not in antes]
    raiz = next(o for o in novos if o.parent is None)
    raiz.location = ((i % colunas) * PASSO_X, 0, (linhas - 1 - i // colunas) * PASSO_Z)
    raiz.rotation_mode = "XYZ"
    raiz.rotation_euler.z = math.radians(180 + float(giro))
    raiz.scale = [float(escala)] * 3
    nome, _, quadro = clipe.partition(":")
    for o in novos:
        d = o.animation_data
        if d is None:
            continue
        d.action = None
        faixas = {t.name: t for t in d.nla_tracks}
        for t in d.nla_tracks:
            t.mute = True
        if nome in faixas:                                   # congela o quadro pedido: cada item tem o seu
            f = faixas[nome].strips[0]
            f.action_frame_start, f.action_frame_end = float(quadro), float(quadro) + 0.01
            f.frame_start, f.frame_end = 0, 1
            f.extrapolation = "HOLD"
            faixas[nome].mute = False
    if nome.startswith(ARMA):
        arma = next((o for o in novos if o.name.startswith("ArmaGuardada")), None)
        mao = next((o for o in novos if o.name.startswith("itemMainHand")), None)
        if arma and mao:
            arma.parent = mao
            arma.matrix_basis = arma.matrix_parent_inverse = Matrix()
cena.frame_set(0)
mundo = bpy.data.worlds.new("Fundo")
mundo.use_nodes = True
next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND").inputs["Color"].default_value = (.62, .64, .68, 1)
cena.world = mundo
centro = Vector(((colunas - 1) * PASSO_X / 2, 0, (linhas - 1) * PASSO_Z / 2 + 1.35))
cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
cena.collection.objects.link(cam)
cena.camera = cam
cam.data.type, larg, alt = "ORTHO", colunas * PASSO_X, linhas * PASSO_Z
cam.location = centro + Vector((0, -30, 2.0))
cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.data.ortho_scale = max(larg, alt)
for onde, forca, tam in (((-9, -18, 18), 4200, 14), ((15, -12, 9), 1900, 12), ((0, 18, 15), 2300, 14)):
    d = bpy.data.lights.new("Luz", "AREA")
    d.energy, d.size = forca, tam
    luz = bpy.data.objects.new("Luz", d)
    cena.collection.objects.link(luz)
    luz.location = centro + Vector(onde)
    luz.rotation_euler = (centro - luz.location).to_track_quat("-Z", "Y").to_euler()
r = cena.render
r.engine, cena.cycles.samples, cena.cycles.use_denoising = "CYCLES", 32, True
f = 768 / max(larg, alt)
r.resolution_x, r.resolution_y = round(larg * f), round(alt * f)
cena.view_settings.view_transform = "Standard"
if "FOCO" in os.environ:                                     # FOCO=altura,tamanho (m): aproxima no detalhe (use um item só)
    z, tam = map(float, os.environ["FOCO"].split(","))
    cam.location.z += z - centro.z
    cam.data.ortho_scale, r.resolution_x, r.resolution_y = tam, 640, 640
r.filepath = os.path.abspath(saida)
bpy.ops.render.render(write_still=True)
print("PRANCHA", saida, r.resolution_x, r.resolution_y)
