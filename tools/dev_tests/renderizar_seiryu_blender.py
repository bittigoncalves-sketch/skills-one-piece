"""Salva seis quadros da cena principal sem alterar o arquivo autoral."""
from pathlib import Path
import bpy

s=bpy.context.scene
saida=Path(bpy.path.abspath('//../../../art_src/validation/seiryu_blender')).resolve()
saida.mkdir(parents=True,exist_ok=True)
s.render.resolution_x=1280
s.render.resolution_y=720
s.render.resolution_percentage=100
s.render.image_settings.file_format='PNG'
s.render.use_sequencer=False
s.eevee.taa_render_samples=32
for nome,frame in [('z',14),('x',138),('c',265),('v',390),('b',515),('n',651)]:
    s.frame_set(frame)
    s.render.filepath=str(saida / (nome+'.png'))
    bpy.ops.render.render(write_still=True)
    print('SEIRYU_RENDER',nome,frame,s.render.filepath)
