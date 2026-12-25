"""Gera uma comparação a meia velocidade. Informe o MP4 anterior como argumento."""
import json, subprocess, sys
from pathlib import Path

raiz=Path(__file__).resolve().parents[1]
clipes=json.loads((raiz/'clipes.json').read_text())
# Trechos locais, com o recuo da última batida antes de cada corte.
tempos=[(1,3,58),(2,4,66),(3,0,65),(4,4,64),(5,60,128),(6,2,54),(14,10,149)]
faixas=[]
for indice,a,b in tempos:
    inicio=clipes[indice]['inicio']-1
    faixas.append(f'between(n,{inicio+a},{inicio+b})')
selecao='+'.join(faixas)
fonte='/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf'
filtros=[]
for i,titulo,cor in [(0,'ANTES','b8c7d0'),(1,'REVISÃO','66f4df')]:
    filtros.append(f"[{i}:v]select='{selecao}',setpts=2*N/(30*TB),fps=30,scale=960:606,"
        f"pad=960:664:0:58:color=0x081624,drawtext=fontfile={fonte}:text='{titulo}':"
        f"fontcolor=0x{cor}:fontsize=23:x=27:y=17,"
        f"drawtext=fontfile={fonte}:text='0,5×':fontcolor=0xf8cd7c:fontsize=20:x=w-tw-30:y=18[l{i}]")
filtros.append('[l0][l1]hstack=inputs=2:shortest=1,drawbox=x=959:y=0:w=2:h=ih:c=0x335468:t=fill,format=yuv420p[filme]')
subprocess.run(['ffmpeg','-loglevel','error','-y','-i',sys.argv[1],'-i',str(raiz/'ocean_man.mp4'),
                '-filter_complex',';'.join(filtros),'-map','[filme]','-map_chapters','-1','-an',
                '-c:v','libx264','-threads','7','-crf','16','-preset','fast','-movflags','+faststart',
                str(raiz/'previas/balanco_lento.mp4')],check=True)
