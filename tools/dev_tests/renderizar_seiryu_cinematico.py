"""Renderiza quadros de revisão sem salvar modificações no arquivo autoral."""
import bpy
from pathlib import Path

s = bpy.context.scene
out = Path(bpy.path.abspath('//../../../art_src/validation/seiryu_cinematico')).resolve()
out.mkdir(parents=True, exist_ok=True)
s.render.resolution_x = 1280
s.render.resolution_y = 720
s.render.resolution_percentage = 100
s.eevee.taa_render_samples = 32
s.render.image_settings.file_format = 'PNG'
s.render.use_sequencer = False
for nome, quadro in [('z',14),('x',134),('c',265),('v',390),('b',508),('n',650),('j',760)]:
    s.frame_set(quadro)
    s.render.filepath = str(out / (nome + '.png'))
    bpy.ops.render.render(write_still=True)
    print('CINEMA_RENDER', nome, quadro, flush=True)
