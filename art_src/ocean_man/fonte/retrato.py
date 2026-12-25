"""Pôster quadrado da pose, com a geometria do arquivo animado."""
import bpy
from pathlib import Path
sc=bpy.context.scene
sc.frame_set(26)
sc.camera.data.animation_data_clear()
sc.camera.data.ortho_scale=3.75
sc.render.resolution_x=sc.render.resolution_y=1600
sc.cycles.samples=24
sc.render.filepath=str(Path(bpy.data.filepath).parent/'previas'/'dupla.png')
bpy.ops.render.render(write_still=True)
