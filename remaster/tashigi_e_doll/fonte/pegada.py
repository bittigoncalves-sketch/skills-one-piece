"""Capturas de controle com a câmera centrada entre as duas mãos."""
import sys,bpy,tempfile,subprocess
from pathlib import Path
out=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(out/'fonte'),str(out.parent/'frutas_12/fonte')]
from render import render
from formas import *
s=bpy.context.scene
r=bpy.data.objects['Tashigi Rig']
class Cam:
    def __getitem__(self,i):return 1
    def __iter__(self):
        p=r.pose.bones['Grip_L'].head.lerp(r.pose.bones['Grip_R'].head,.5)
        eye=p+V((-.86,-.38,.39))
        m=M.Translation(eye)@(p-eye).to_track_quat('-Z','Y').to_matrix().to_4x4()
        return iter([v for col in m.col for v in col[:3]]+[54,0,.03])
with tempfile.TemporaryDirectory() as tmp:
    for i,f in enumerate([1,13,91,93]):
        render(list(r.children)+[s.objects['Pátio | Cais']],[f],Cam(),Path(tmp)/f'{i}.png')
    subprocess.run(['ffmpeg','-v','error','-y','-i',tmp+'/%d.png','-vf','scale=768:432,tile=2x2','-frames:v','1',out/'previas/pegada_tashigi.png'],check=True)
