"""Exportar uma faixa contínua incluindo os lutadores, ecos e efeitos."""
import bpy,json,struct,sys
from pathlib import Path
out=Path(__file__).resolve().parents[1]
s=bpy.context.scene
s.frame_set(1)
for o in s.objects:o.select_set(o.type in ('MESH','ARMATURE') and o.users_collection[0].name[:2]!='00')
dest=out/'duelo.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_format='GLB',use_selection=True,export_apply=True,export_all_influences=True,export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True,export_optimize_animation_size=True)
sys.path.insert(0,str(out/'fonte'))
from unir import unir
unir(dest)
