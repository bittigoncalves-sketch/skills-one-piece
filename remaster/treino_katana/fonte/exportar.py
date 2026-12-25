"""Versão GLB da sequência inteira, com alvo, deslocamento e efeitos animados."""
import bpy,sys
item=next((n for n in ['morgan','mosquete'] if n in sys.argv),'katana')
from pathlib import Path
out=Path(__file__).resolve().parents[1]
assert bpy.app.background
bpy.ops.wm.open_mainfile(filepath=str(out/f'visualizar_{item}.blend'))
# Uma escala exatamente nula durante o repouso impede a decomposição da rotação no Godot.
# A cena editável continua intacta. Só a cópia exportada usa um tamanho residual.
for ob in bpy.context.scene.objects:
    ad=ob.animation_data
    if not ad or not ad.action:continue
    for fc in ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves:
        if fc.data_path!='scale':continue
        for pt in fc.keyframe_points:
            pt.co.y=max(.0001,pt.co.y)
        fc.update()
bpy.context.scene.frame_set(1)
bpy.ops.export_scene.gltf(filepath=str(out/f'visualizar_{item}.glb'),export_format='GLB',
    export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True)
