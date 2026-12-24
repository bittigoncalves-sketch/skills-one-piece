"""Retratos dos Stands para a loja e a flecha na cor de cada um. blender -b --factory-startup -P art_src/stands/retratos.py  (depois: python3 -I art_src/stands/flechas.py)"""
import bpy, math, os, sys
ALVOS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['the_world', 'hierophant_green']          # -- <id> <id>: só estes
R = os.getcwd()
ARQUIVO = {'sex_pistols': 'sex_pistol'}
OBJETO = {'emperor': (100, .76, .02), 'sex_pistols': (156, .46, .19), 'aerosmith': (145, 2.35, .02)}          # Stand sem corpo: giro, largura do quadro, altura do centro
VESTE = {'Torso': (0, .72, 0), 'SpineMid': (0, 1.02, 0), 'Chest': (0, 1.2, 0), 'Head': (0, 1.44, 0), 'elmo': (0, 1.44, 0)}
for q, l in ((1, 'd'), (-1, 'e')): VESTE.update({'UpperArm_' + l: (.36 * q, 1.44, 0), 'ForeArm_' + l: (.36 * q, 1.14, 0), 'Thigh_' + l: (.12 * q, .72, 0), 'Shin_' + l: (.12 * q, .36, 0), 'Foot_' + l: (.12 * q, .09, 0)})
for n in ALVOS:
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=R + '/assets/models/stands/' + ARQUIVO.get(n, n) + '.glb')
    raiz = bpy.data.objects.new('r', None); bpy.context.collection.objects.link(raiz)
    for o in list(bpy.data.objects):
        if n == 'white_album' and o.name.split('.')[0] in VESTE: x, y, z = VESTE[o.name.split('.')[0]]; o.location = (x, -z, y + .42)          # a armadura vem em peças soltas
        if o.parent is None and o is not raiz: o.parent = raiz
    giro, quadro, meio = OBJETO.get(n, (180 - 24, 1.12, None))
    raiz.location.x = .22 if n == 'emperor' else 0
    raiz.rotation_euler.z = math.radians(giro)
    s = bpy.context.scene; s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.color_type = 'VERTEX'; s.display.shading.show_cavity = True
    s.display.shading.show_object_outline = True; s.view_settings.view_transform = 'Standard'; s.view_settings.exposure = .7
    s.render.film_transparent = True; s.render.resolution_x = s.render.resolution_y = 128; s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = quadro; k = bpy.data.objects.new('c', c); bpy.context.collection.objects.link(k)
    k.location = (0, -5, 2.36) if meio is None else (0, -5, meio + 1.34); k.rotation_euler = (math.radians(86 if meio is None else 75), 0, 0); s.camera = k; s.render.filepath = R + '/assets/ui/frutas/' + n + '.png'; bpy.ops.render.render(write_still=True)
