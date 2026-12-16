"""Amostra as fases das seis tomadas para revisão visual, sem salvar a cena."""
from pathlib import Path
import bpy

scene = bpy.context.scene
out = Path(bpy.path.abspath('//../../../art_src/validation/seiryu_blender/movimento')).resolve()
out.mkdir(parents=True, exist_ok=True)
scene.render.resolution_x, scene.render.resolution_y = 640, 360
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.use_sequencer = False
scene.eevee.taa_render_samples = 16
frames = {
    'z': [1, 6, 10, 14, 20, 30],
    'x': [121, 126, 132, 138, 145, 155],
    'c': [241, 248, 255, 265, 275, 285],
    'v': [361, 370, 380, 390, 410, 430],
    'b': [481, 493, 505, 510, 515, 525],
    'n': [601, 615, 640, 645, 650, 660],
}
for nome, quadros in frames.items():
    for quadro in quadros:
        scene.frame_set(quadro)
        scene.render.filepath = str(out / f'{nome}_{quadro:03}.png')
        bpy.ops.render.render(write_still=True)
        print('SEIRYU_MOVIMENTO', nome, quadro, flush=True)
