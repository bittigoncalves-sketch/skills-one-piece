"""Enquadra o contato das mãos com o kanabo para revisão artística."""
import bpy
from pathlib import Path
from mathutils import Vector

s=bpy.context.scene
r=bpy.data.objects['Jogador - Seiryu']
cam=s.camera
cam.animation_data_clear()
cam.data.animation_data_clear()
cam.data.lens=48
s.render.resolution_x=1280
s.render.resolution_y=720
s.eevee.taa_render_samples=48
s.render.image_settings.file_format='PNG'
s.render.use_sequencer=False
out=Path(bpy.path.abspath('//../../../art_src/validation/seiryu_cinematico')).resolve()
out.mkdir(parents=True,exist_ok=True)
for nome, frame in [('pegada_x',134),('pegada_j',760),('pegada_b',508)]:
    s.frame_set(frame)
    pos=r.matrix_world.translation
    cam.location=pos+Vector((2.7,2.0,1.9))
    alvo=pos+Vector((0,-.48,1.0))
    cam.rotation_euler=(alvo-cam.location).to_track_quat('-Z','Y').to_euler()
    s.render.filepath=str(out/(nome+'.png'))
    bpy.ops.render.render(write_still=True)
    print('PEGADA_RENDER',nome,flush=True)
