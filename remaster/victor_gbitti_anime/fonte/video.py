"""Edição com capítulos do duelo. Títulos só no vídeo para permitir remontagem da cena."""
import os,sys,subprocess as sp,json
from pathlib import Path
out=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(out/'fonte'))
from plano import *
tmp=Path(os.environ.get('VG','/tmp/victor_anime'))
# Os nomes dos rigs continuam válidos no Blender e no GLB.
def nome_em_tela(quem):
    return quem.replace('Victor','Azul').replace('Gbitti','Verde')
meta=';FFMETADATA1\ntitle=O último segundo • Azul × Verde\n'
ass="""[Script Info]
ScriptType: v4.00+
PlayResX: 1280
PlayResY: 720
ScaledBorderAndShadow: yes
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Nome,Noto Sans,37,&H00FFFFFF,&H00FFFFFF,&H00171113,&H601A1115,-1,-1,0,0,100,100,0,0,1,1.2,2,7,0,0,0,1
Style: Quem,Noto Sans,23,&H00FFFFFF,&H00FFFFFF,&H00171113,&H801A1115,-1,0,0,0,100,100,2,0,1,1,1,7,0,0,0,1
Style: Fim,Noto Sans,81,&H00ECFAFF,&H00FFFFFF,&H00171113,&H501A1115,-1,-1,0,0,100,100,5,0,1,1,3,5,0,0,0,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
def momento(t):
    cs=round((t-1)*100/30)
    return f'0:{cs//6000:02}:{cs//100%60:02}.{cs%100:02}'
def titulo(a,b,style,txt):
    global ass
    ass+=f'Dialogue: 1,{momento(a)},{momento(b)},{style},,0,0,0,,{txt}\n'
for j,(a,quem,nome) in enumerate(partes):
    quem=nome_em_tela(quem)
    b=partes[j+1][0] if j+1<len(partes) else TOTAL+1
    meta+=f'[CHAPTER]\nTIMEBASE=1/30\nSTART={a-1}\nEND={b-1}\ntitle={quem} • {nome}\n'
    cor='FFCE72' if quem.startswith('Azul ') else '99FF77'
    if '×' in quem:cor='80D7FF'
    if j==len(partes)-1:
        titulo(a,b,'Fim',r'{\pos(640,335)\fad(140,60)}EMPATE')
        titulo(a,b,'Quem',r'{\an5\pos(640,394)\c&H80D7FF&\fad(160,60)}AZUL   ×   VERDE')
    else:
        h=min(a+47,b)
        titulo(a,h,'Quem',r'{\move(26,593,50,593,0,180)\fad(85,137)\c&H'+cor+'&}'+quem.upper())
        titulo(a,h,'Nome',r'{\move(20,618,48,618,0,200)\fad(85,137)}'+nome)
# O espaço negativo no centro permanece livre durante o impacto.
from math import cos,sin,pi
import random
rng=random.Random(33)
def velocidade(f,duracao,n,cor):
    for k in range(0,duracao,2):
        path=[]
        for j in range(n):
            a=(j+rng.random())*2*pi/n
            dx,dy=cos(a),sin(a)
            limite=min(647/max(.0001,abs(dx)),367/max(.0001,abs(dy)))
            r=limite*rng.uniform(.50,.89)
            w=rng.uniform(1.1,4.)
            x,y=640+dx*limite,360+dy*limite
            path.append(f'm {int(x-dy*w)} {int(y+dx*w)} l {int(640+dx*r)} {int(360+dy*r)} {int(x+dy*w)} {int(y-dx*w)}')
        texto=r'{\an7\pos(0,0)\p1\bord0\shad0\i0\alpha&HA9&\c&H'+cor+'&}'+' '.join(path)
        titulo(f+k,min(f+k+2,f+duracao),'Nome',texto)
for t in [-57,44,126,212,236,281,421,499,522,553,780,937,1051,1134]:
    for f in eventos(t):
        cor='FFFFB8' if t in [553,780,421,212] else 'DCEFFF'
        velocidade(f-1,7 if t in [499,780,212,236,522] else 4,31 if t in [499,522,780] else 19,cor)
# As três quebras mostram a retomada dos projéteis no instante da saída.
for j,(ini,fim) in enumerate(zip(eventos(397),eventos(499))):
    titulo(ini+1,fim,'Quem',r'{\an9\pos(1230,40)\fad(90,50)\c&HFFF2A7&}TEMPO PARADO')
    for k,t in enumerate(socos):
        a=eventos(t)[j]
        b=eventos(socos[k+1])[j] if k<11 else fim+12
        titulo(a,b,'Nome',r'{\an9\pos(1230,73)\fs42\c&H78CEFF&}'+f'{k+1:02}  HITS' if k else r'{\an9\pos(1230,73)\fs42\c&H78CEFF&}01  HIT')
for t in [1,670,2170]:
    titulo(t,t+45,'Quem',r'{\an9\pos(1232,40)\fs19\fad(130,225)\c&HE8DAAC&}'+{1:'I     /     PÁTIO',670:'II     /     GALERIA',2170:'III     /     ÚLTIMO ASSALTO'}[t])
(tmp/'duelo.ass').write_text(ass)
(tmp/'partes.txt').write_text(meta)
if os.getenv('SO_TITULOS'):sys.exit()
sp.run(['g++','-O3','-march=native','-fopenmp',str(out/'fonte/calor.cpp'),'-o',str(tmp/'calor')],check=True)
leitor=sp.Popen(['ffmpeg','-nostdin','-v','error','-threads','3','-i','base.mp4','-pix_fmt','rgb24','-f','rawvideo','-'],stdout=sp.PIPE,cwd=tmp)
efeito=sp.Popen([str(tmp/'calor')],stdin=leitor.stdout,stdout=sp.PIPE,env=dict(os.environ,OMP_NUM_THREADS='4'))
leitor.stdout.close()
sp.run(['ffmpeg','-nostdin','-v','error','-y','-s','1280x720','-pix_fmt','rgb24','-r','30','-f','rawvideo','-i','-','-i',str(out/'duelo.wav'),'-f','ffmetadata','-i','partes.txt','-map','0:v','-map','1:a','-map_metadata','2','-map_chapters','2','-vf','ass=duelo.ass,fade=in:d=0.21,fade=out:st=89.74:d=0.26','-af','volume=-0.6dB,afade=t=out:st=89.58:d=0.42','-c:v','libx264','-crf','15','-preset','fast','-threads','8','-pix_fmt','yuv420p','-c:a','aac','-ar','48000','-aac_coder','fast','-b:a','320k','-movflags','+faststart',str(out/'duelo.mp4')],cwd=tmp,stdin=efeito.stdout,check=True)
efeito.stdout.close()
assert efeito.wait()==leitor.wait()==0
info=sp.check_output(['ffprobe','-v','error','-count_frames','-show_streams','-show_chapters','-of','json',str(out/'duelo.mp4')])
d=json.loads(info)
(out/'validacao').mkdir(exist_ok=True)
(out/'validacao/video.json').write_bytes(info)
v,a=d['streams'][:2]
assert (v['width'],v['height'],int(v['nb_read_frames']),a['channels'])==(1280,720,TOTAL,2)
assert abs(float(a['duration'])-90)<.05 and len(d['chapters'])==len(partes)
print('Filme verificado',v['duration'],a['duration'],len(d['chapters']))
