"""Monta vídeos de revisão sem mudar o tempo dos clipes ou ressintetizar o áudio."""
from pathlib import Path
import json, subprocess as sp, wave, array
pasta=Path(__file__).resolve().parents[1]
prev=pasta/'previas'
font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def testar(path,n,fps):
    dados=json.loads(sp.check_output(['ffprobe','-v','error','-count_frames','-show_streams','-of','json',path]))
    video,som=dados['streams']
    assert int(video['nb_read_frames'])==n and video['r_frame_rate']==str(fps)+'/1',(path,video['nb_read_frames'],n)
    assert som['channels']==2 and abs(float(som['duration'])-n/fps)<.025
    sp.run(['ffmpeg','-xerror','-v','error','-i',path,'-f','null','-'],check=True)
    print(path.name,n,fps,flush=True)
def legenda(txt,x,y,tam,cor):
    return f"drawtext=fontfile={font}:text='{txt}':x={x}:y={y}:fontsize={tam}:fontcolor={cor}"
import tempfile,sys
ff=['ffmpeg','-loglevel','error','-y','-filter_complex_threads','2','-filter_threads','2']
encode=['-c:v','libx264','-crf','16','-threads','4','-preset','veryfast','-pix_fmt','yuv420p','-movflags','+faststart','-c:a','aac','-b:a','192k']
def painel(filme,quadros,grade):
    filtro='select='+'+'.join(f'eq(n\\,{i})' for i in quadros)+','+grade
    sp.run([*ff,'-i',filme,'-vf',filtro,'-frames:v','1',filme.with_suffix('.png')],check=True)
def montar(id):
    dupla=id=='tashigi'
    largura=1920 if dupla else 960
    cor='0x75DCFF' if dupla else '0xDBB3FF'
    filme=prev/('tashigi_duas_cameras.mp4' if dupla else 'doll_movimentos.mp4')
    temp=filme.with_suffix('.temp.mp4')
    clips=json.loads((pasta/id/'clipes.json').read_text())
    fps=clips[0]['fps']
    total=0;quadros=[]
    with tempfile.TemporaryDirectory() as tmp:
        trilha=str(Path(tmp)/'audio.wav')
        with wave.open(trilha,'wb') as saida:
            saida.setparams((2,2,48000,0,'NONE',''))
            for c in clips:
                n=c['quadros']+1
                with wave.open(str(pasta/id/'sons'/(c['acao']+'.wav')),'rb') as w:
                    assert w.getnframes()==48000*n//fps and w.getframerate()==48000
                    audio=w.readframes(w.getnframes())
                    assert max(array.array('h',audio))>2000,c['acao']
                    saida.writeframesraw(audio)
        # Uma tomada por vez para limitar a memória mesmo com muitos clipes.
        with sp.Popen([*ff,'-f','rawvideo','-pix_fmt','yuv420p','-s',str(largura)+'x600','-r',str(fps),'-i','-','-i',trilha,*encode,temp],stdin=sp.PIPE) as destino:
            for c in clips:
                num=c['tecla'];n=c['quadros']+1
                arquivo=prev/id/(num+'_'+c['acao']+'.mp4')
                testar(arquivo,n,fps)
                args=['-threads','2','-i',arquivo]
                base='[0:v]'
                textos=[legenda(id.upper(),27,19,21,cor),legenda(c['titulo'],211,19,21,'white'),legenda(num+f" / {len(clips):02}",848,21,17,cor)]
                if dupla:
                    ombro=arquivo.parent/'terceira_pessoa'/arquivo.name
                    testar(ombro,n,fps)
                    args+=['-threads','2','-i',ombro]
                    base+='[1:v]hstack=inputs=2,'
                    textos.extend([legenda('TERCEIRA PESSOA',987,19,21,cor),legenda('Ombro direito',1280,19,21,'white')])
                filtro=base+f'pad=iw:600:0:60:color=0x101B31,drawbox=x=0:y=0:w=7:h=60:color={cor}:t=fill,'+','.join(textos)+'[v]'
                raw=sp.check_output([*ff,*args,'-filter_complex',filtro,'-map','[v]','-pix_fmt','yuv420p','-f','rawvideo','-'])
                assert len(raw)==n*largura*900,arquivo
                destino.stdin.write(raw)
                quadros.append(total+c['previas'][0])
                total+=n
            destino.stdin.close()
            assert destino.wait()==0
    testar(temp,total,fps)
    temp.replace(filme)
    painel(filme,quadros,'scale=1152:360,tile=1x8' if dupla else 'scale=384:240,tile=4x13')
def juntar():
    # A 90 fps cada quadro real permanece duas ou três amostras na tela.
    args=[];filtros=[];quadros=[];total=0
    for i,(id,video) in enumerate([('tashigi','tashigi_duas_cameras'),('doll','doll_movimentos')]):
        args.extend(['-i',prev/(video+'.mp4')])
        inicio=total
        for c in json.loads((pasta/id/'clipes.json').read_text()):
            mult=90//c['fps']
            quadros.append(total+c['previas'][0]*mult)
            total+=(c['quadros']+1)*mult
        n=total-inicio
        filtros.extend([f'[{i}:v]crop=960:600:0:0,tpad=stop_mode=clone:stop_duration=0.12,fps=90,trim=end_frame={n},setpts=N/(90*TB)[v{i}]',
                        f'[{i}:a]atrim=end_sample={n*48000//90},asetpts=N/SR/TB[a{i}]'])
    filtros.append('[v0][a0][v1][a1]concat=n=2:v=1:a=1[seq][a];[seq]settb=1/90,setpts=N[v]')
    filme=prev/'combate.mp4'
    temp=filme.with_suffix('.temp.mp4')
    sp.run([*ff,*args,'-filter_complex',';'.join(filtros),'-map','[v]','-map','[a]','-r','90',*encode,temp],check=True)
    testar(temp,total,90)
    temp.replace(filme)
    painel(filme,quadros,'scale=384:240,tile=5x12')
def lenta():
    # Somente os quatro lançamentos, com todos os quadros de origem.
    destino=prev/'tashigi_lancamentos_lento.mp4'
    clips=json.loads((pasta/'tashigi'/'clipes.json').read_text())
    corte=clips[4]['inicio']-1
    n=sum(c['quadros']+1 for c in clips[4:])
    video=f'trim=start_frame={corte},setpts=N/(15*TB),'+legenda('1/3 x',1770,20,18,'0x75DCFF')
    audio=f'atrim=start_sample={corte*48000//45},asetpts=N/SR/TB,atempo=0.5,atempo=0.66666667,apad,atrim=end_sample={n*3200}'
    sp.run([*ff,'-i',prev/'tashigi_duas_cameras.mp4','-vf',video,'-af',audio,'-r','15',*encode,destino],check=True)
    testar(destino,n,15)
for item in sys.argv[1:] or ['tashigi','lenta','doll','juntar']:
    if item=='juntar':juntar()
    elif item=='lenta':lenta()
    else:montar(item)
