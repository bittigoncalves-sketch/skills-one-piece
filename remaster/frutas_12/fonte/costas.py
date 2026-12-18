"""Gera as prévias por trás, sem escrever nas cenas ou nos arquivos de combate."""
import json, os, sys
from pathlib import Path
src=Path(__file__).resolve().parent
sys.path.insert(0,str(src))
from catalogo import fichas, slug
from render import render
import bpy

assert bpy.app.background
# Câmera parada em espaço livre, escala original da cena. O ombro direito
# corresponde a -X porque a frente da base no Blender é -Y.
cam=(4, .25, -68, 1.1, 1.8)
nomes=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for nome in nomes or fichas:
    pasta=src.parents[1]/'0.1'/slug(nome)
    bpy.ops.wm.open_mainfile(filepath=str(pasta/(slug(nome)+'.blend')))
    destino=pasta/'previas'/'costas'
    destino.mkdir(exist_ok=True)
    for clip in json.loads((pasta/'clipes.json').read_text()):
        tag=clip['previa']
        col=bpy.data.collections[tag+' • '+clip['titulo']]
        obs=[bpy.data.objects['Corpo'], *col.objects]
        f=clip['inicio']
        print(nome,tag,flush=True)
        # Um quadro por vez passa do Blender ao rasterizador e ao codificador.
        render(obs,range(f,f+clip['quadros']+1),cam,destino/(tag+'.mp4'),
               medidas=destino/(tag+'.json'))
        render(obs,[f+clip['amostra']],cam,destino/(tag+'.png'))
sys.stdout.flush()
os._exit(0)
