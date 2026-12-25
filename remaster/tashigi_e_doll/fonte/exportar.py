"""Exporta as animações avaliadas da cena editada, sem as luzes, alvos nem o cenário."""
import bpy,sys,json
from pathlib import Path
out=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(out.parent/'frutas_12/fonte'))
sys.path.insert(0,str(Path(__file__).resolve().parent))
from clipes_fps import dividir
from escala import proteger
assert bpy.app.background
s=bpy.context.scene
stage=next(c for c in s.collection.children if c.name.startswith('Estúdio'))
pasta=Path(bpy.data.filepath).parent
clips=json.loads((pasta/'clipes.json').read_text())
s.frame_set(1)
for o in s.objects:o.select_set(o.name not in stage.objects)
path=Path(bpy.data.filepath).with_suffix('.glb')
bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True,export_optimize_animation_size=True)
dividir(path,clips)
proteger(path)
print('Exportação OK',flush=True)
