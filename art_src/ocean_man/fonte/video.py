"""Monta o MP4 de apresentação com legendas e capítulos, sem áudio."""
import json,os,sys,subprocess
from pathlib import Path
raiz=Path(__file__).resolve().parents[1]
tmp=Path(os.getenv('OM_TMP','/tmp/om'))
clips=json.loads((raiz/'clipes.json').read_text())
titulos={'Pose':'Capitão das Marés','X':'Maré de Canhões','Z':'Âncora Fantasma','Clique':'Rajada do Capitão',
         'C':'Metralhadora das Profundezas','V':'Domínio dos Sete Mares','F':'Passagem das Marés','G':'Onda Final'}
detalhes=['','Três acertos aplicam a marca','Puxão com soco extra','Quatro golpes e uma marca',
          'Correntes e dano contínuo','Redemoinho e golpe final','Avanço através da marca',
          'Bateria em suspensão','Lançamento para baixo','Finalização para baixo','Mergulho e captura',
          'Impulso na direção da mira','Puxão sem marca','Impacto no solo','A onda captura e carrega o inimigo']
fonte='/usr/share/fonts/truetype/noto/Noto'
filtros=['format=yuv444p','pad=1280:808:0:0:color=0x081624','drawbox=x=0:y=720:w=iw:h=2:c=0x315068:t=fill',
         'drawbox=x=144:y=741:w=2:h=46:c=0xefbb62:t=fill']
meta=';FFMETADATA1\ntitle=OCEAN MAN • Capitão das Marés\n'
for j,c in enumerate(clips):
    a=c['inicio']-1
    b=a+c['quadros']
    tecla=c['acao'].split('_')[0]
    nome=titulos[tecla]
    ar=c['acao'].endswith('_Ar')
    titulo=nome+(' • No ar' if ar else '')
    if j in (12,13):titulo+=' • '+detalhes[j]
    meta+=f'[CHAPTER]\nTIMEBASE=1/30\nSTART={a}\nEND={b+1}\ntitle={titulo}\n'
    def texto(txt,x,y,tam,cor,estilo='Sans-Bold'):
        filtros.append(f"drawtext=fontfile={fonte}{estilo}.ttf:text='{txt}':fontcolor=0x{cor}:fontsize={tam}:x={x}:y={y}:enable='between(n,{a},{b})'")
    texto('DUPLA' if j==0 else tecla.upper(),'74-tw/2','765-th/2',21,'ffce7a')
    texto(titulo if j<12 else nome,173,'763-th/2',34,'f2f6f2','Serif-BoldItalic')
    if c.get('paralisia'):
        texto('Sob o efeito, o inimigo fica paralisado até o fim da ação.','w-34-tw',739,17,'5de9db')
    else:
        texto('O C E A N   M A N','w-34-tw',740,16,'5de9db')
    if j: texto(detalhes[j],'w-34-tw',766,19,'e4e9ee','Sans-Regular')
    else: texto('Técnicas do Stand','w-34-tw',766,19,'e4e9ee','Sans-Regular')
(tmp/'capitulos.txt').write_text(meta)
total=clips[-1]['inicio']+clips[-1]['quadros']
if 'teste' not in sys.argv:
    for f in range(1,total+1):
        assert (tmp/f'filme_{f:04}.jpg').stat().st_size>10000,f
filtros.append('format=yuv420p')
cmd=['ffmpeg','-loglevel','error','-y','-framerate','30','-start_number','1','-i',str(tmp/'filme_%04d.jpg'),
     '-f','ffmetadata','-i',str(tmp/'capitulos.txt'),'-map_metadata','1','-map_chapters','1','-vf',','.join(filtros),
     '-frames:v',str(15 if 'teste' in sys.argv else total),'-an','-c:v','libx264','-crf','15','-preset','fast',
     '-threads','7','-movflags','+faststart',str(tmp/'teste.mp4' if 'teste' in sys.argv else raiz/'ocean_man.mp4')]
subprocess.run(cmd,check=True)
if 'teste' not in sys.argv:
    inicio_g=(clips[-1]['inicio']-1)/30
    subprocess.run(['ffmpeg','-loglevel','error','-y','-ss',f'{inicio_g:.3f}','-i',str(raiz/'ocean_man.mp4'),
                    '-map_chapters','-1','-c:v','libx264','-crf','15','-an','-movflags','+faststart',
                    str(raiz/'previas'/'onda_final.mp4')],check=True)
