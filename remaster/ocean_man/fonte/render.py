"""Render de prova ou sequência inteira. Usa câmera e meshes avaliadas da cena."""
from pathlib import Path
import sys,bpy,os
saida=Path(os.environ.get('OM_TMP','/tmp/om'))
saida.mkdir(exist_ok=True)
sc=bpy.context.scene
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGB'
sc.render.image_settings.compression=15
args=sys.argv[sys.argv.index('--')+1:]
if args[0]=='filme':
    sc.render.image_settings.file_format='JPEG'
    sc.render.image_settings.quality=97
    sc.cycles.samples=3
    sc.cycles.use_adaptive_sampling=False
    sc.render.filepath=str(saida/'filme_')
    sc.frame_start=int(args[1]) if len(args)>1 else 1
    if len(args)>2:sc.frame_end=int(args[2])
    bpy.ops.render.render(animation=True)
else:
    for f in map(int,args):
        sc.frame_set(f)
        sc.render.filepath=str(saida/f'q{f}.png')
        bpy.ops.render.render(write_still=True)
