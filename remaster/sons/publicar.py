"""Reaplica o áudio aos kits, conferindo cenas temporárias e vídeo antes da substituição."""
from pathlib import Path
import os, sys, json, subprocess as sp, tempfile, shutil
from sintese import *
here=Path(__file__).resolve().parent
def hash_video(path):
    return sp.check_output(['ffmpeg','-v','error','-i',path,'-map','0:v:0','-c','copy','-f','hash','-hash','sha256','-'])
def aplicar_video(path,x):
    wav=dest/'mix.wav'
    gravar(wav,x)
    tmp=path.with_suffix('.som.mp4')
    sp.run(['ffmpeg','-v','error','-y','-i',path,'-i',wav,'-map','0:v:0','-map','1:a:0','-c:v','copy','-c:a','aac','-b:a','256k','-movflags','+faststart',tmp],check=True)
    assert hash_video(path)==hash_video(tmp)
    info=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',tmp]))
    v,a=info['streams']
    assert v['r_frame_rate']=='30/1' and int(v['nb_frames'])*1600==len(x),(path,len(x),v['nb_frames'])
    assert a['channels']==2 and int(a['sample_rate'])==FS and abs(float(a['duration'])-len(x)/FS)<.0011
    dec=np.frombuffer(sp.check_output(['ffmpeg','-v','error','-i',tmp,'-map','0:a:0','-f','f32le','-']),'<f4').reshape(-1,2)
    corr=np.corrcoef(x.ravel(),dec[:len(x)].ravel())[0,1]
    print(path.name,'quadros',v['nb_frames'],'correlação AAC',round(corr,5),'pico',round(float(np.max(np.abs(dec))),3),flush=True)
    assert corr>.98 and np.max(np.abs(dec))<1
    trocas.append((tmp,path))
def cena(path,faixas):
    tmp=path.with_suffix('.som.blend')
    for f,checar in [(path,''),(tmp,str(dest))]:
        sp.run(['blender','-b','--factory-startup','-t','5','-setaudio','Default','--python-exit-code','1',f,'-P',here/'empacotar.py','--python-expr','import os,sys;sys.stdout.flush();sys.stderr.flush();os._exit(0)'],env=dict(os.environ,CONFERIR_SOM=checar,ALSOFT_DRIVERS='null',SDL_AUDIODRIVER='dummy'),check=True,timeout=75)
    x=np.concatenate(faixas)
    y=ler(dest/(path.stem+'.wav'))
    assert abs(len(x)-len(y))<=128,(len(x),len(y))
    n=min(len(x),len(y))
    corr=np.corrcoef(x[:n].ravel(),y[:n].ravel())[0,1]
    print('Mixagem Blender',path.name,corr,flush=True)
    assert corr>.9999
    trocas.append((tmp,path))
def produzir(nome):
    kit=here.parent/'0.1'/nome/'novo_kit'
    clipes=json.loads((kit/'clipes.json').read_text())
    grupos=[(nome,[c['tecla'] for c in clipes],kit)]
    if nome=='bara_bara':grupos.append(('cortes_z_x',['Z_lento','X_lento'],kit/'previas'))
    for filme,teclas,pasta in grupos:
        faixas=[ler(kit/'sons'/(k+'.wav')) for k in teclas]
        cena(pasta/(filme+'.blend'),faixas)
        mp4=[]
        for k,x in zip(teclas,faixas):
            # As prévias a 30 fps incluem o último quadro. No original a 60 fps
            # um clipe ímpar exige mais meia amostra de vídeo antes do próximo.
            y=np.pad(x,((0,(-len(x))%1600),(0,0)))
            aplicar_video(kit/'previas'/(k+'.mp4'),y)
            mp4.append(y)
        aplicar_video(kit/(filme+'.mp4'),np.concatenate(mp4))
if __name__=='__main__':
    trocas=[]
    with tempfile.TemporaryDirectory() as tmp:
        dest=Path(tmp)
        for nome in ['mochi_mochi','bara_bara','susu_susu']:
            if len(sys.argv)==1 or nome in sys.argv[1:]:produzir(nome)
        backup=Path(tempfile.mkdtemp(prefix='antes_do_som_'))
        print('Cópias anteriores em',backup,flush=True)
        for origem,caminho in trocas:
            copia=backup/caminho.relative_to(here.parent)
            copia.parent.mkdir(exist_ok=True,parents=True)
            shutil.copy2(caminho,copia)
        for origem,caminho in trocas:origem.replace(caminho)
        print('Arquivos atualizados',len(trocas))
