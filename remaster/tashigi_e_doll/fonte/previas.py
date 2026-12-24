"""Captura a malha deformada pelo Blender e combina o áudio da mesma tomada."""
from pathlib import Path
import os,sys,json,subprocess,bpy
out=Path(__file__).resolve().parents[1]
pasta=Path(bpy.data.filepath).parent
sys.path[:0]=[str(out/'fonte'),str(out.parent/'frutas_12/fonte')]
from render import render
s=bpy.context.scene
class Camera:
    def __getitem__(self,i):return 1
    def __iter__(self):
        cam=s.objects['Câmera | terceira pessoa'] if os.getenv('OMBRO') else s.camera
        return iter([v for col in cam.matrix_world.col for v in col[:3]]+[cam.data.lens,0,.022])
dest=out/'previas'/pasta.name
if os.getenv('OMBRO'):dest=dest/'terceira_pessoa'
dest.mkdir(exist_ok=True,parents=True)
clips=json.loads((pasta/'clipes.json').read_text())
for c in clips:
    tecla=c['tecla'];inicio=c['inicio']
    if os.getenv('FILTRO') and tecla not in os.environ['FILTRO']:continue
    objetos=[o for o in s.objects if o.type=='MESH' and (o.modifiers or o.name.startswith((tecla+' | ','Pátio')))]
    nome=tecla+'_'+c['acao']
    if os.getenv('VIDEO'):
        temp=dest/(nome+'.temp.mp4')
        render(objetos,range(inicio,inicio+c['quadros']+1),Camera(),temp)
        subprocess.run(['ffmpeg','-v','error','-y','-i',temp,'-i',pasta/'sons'/(c['acao']+'.wav'),'-c:v','copy','-c:a','aac','-b:a','192k','-movflags','+faststart',dest/(nome+'.mp4')],check=True)
        temp.unlink()
    else:render(objetos,[inicio+c['previas'][0]],Camera(),dest/(nome+'.png'))
    print('OK',nome,flush=True)
