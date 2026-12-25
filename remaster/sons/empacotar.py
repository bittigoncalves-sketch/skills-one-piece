"""Executar em segundo plano com o .blend do kit aberto. Preserva as coleções e as ações."""
import bpy, json, os, sys, traceback
from pathlib import Path
def montar():
    assert bpy.app.background
    s=bpy.context.scene
    caminho=Path(bpy.data.filepath)
    kit=caminho.parent
    lento=caminho.stem.split('.')[0]=='cortes_z_x'
    if lento:kit=kit.parent
    clips=json.loads((kit/'clipes.json').read_text())
    if lento:
        clips=[dict(c,tecla=c['tecla']+'_lento',quadros=108 if c['tecla']=='Z' else 120) for c in clips if c['tecla'] in 'ZX']
    seq=s.sequence_editor_create()
    checar=os.environ.get('CONFERIR_SOM')
    prefixo='SFX • '
    if not checar:
        for st in list(seq.strips):
            if st.type=='SOUND' and st.name.startswith(prefixo):
                som=st.sound
                seq.strips.remove(st)
                if som.users==0:bpy.data.sounds.remove(som)
        assert not len(seq.strips),'Há outras faixas no sequenciador'
        s.sync_mode='AUDIO_SYNC'
        s.render.ffmpeg.audio_codec='AAC'
        s.render.ffmpeg.audio_bitrate=256
        s.render.ffmpeg.audio_mixrate=48000
        s.render.ffmpeg.audio_channels='STEREO'
        texto=bpy.data.texts.get('01 • Som') or bpy.data.texts.new('01 • Som')
        texto.clear()
        texto.write('Espaço reproduz a cena. No Sequenciador, cada golpe tem sua própria faixa estéreo empacotada. Os WAVs também estão na pasta sons.\n')
    for i,c in enumerate(clips):
        k=c['tecla'];f=c['inicio'];n=c['quadros']+1
        wav=kit/'sons'/(k+'.wav')
        nome=prefixo+k+' • '+c['titulo']
        if not checar:
            st=seq.strips.new_sound(nome,str(wav),i+1,f)
            st.sound.pack()
            st.sound.filepath=bpy.path.relpath(str(wav))
            st.show_waveform=True
            texto.write(f"{f}–{f+n-1}  {k}  {c['titulo']}\n")
        st=seq.strips[nome]
        print(k,st.frame_final_start,st.frame_final_duration,n,flush=True)
        assert st.sound.packed_file and st.sound.packed_file.data==wav.read_bytes()
        assert (st.frame_final_start,st.frame_final_duration)==(f,n)
    assert len(seq.strips)==len(clips)
    if not checar:
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(caminho.with_suffix('.som.blend')),compress=True)
    else:
        mix=Path(checar)/(caminho.stem.split('.')[0]+'.wav')
        assert 'FINISHED' in bpy.ops.sound.mixdown(filepath=str(mix),container='WAV',codec='PCM',format='S16',channels='STEREO',mixrate=48000,accuracy=64)
        import time
        esperado=(s.frame_end-s.frame_start+1)*48000//s.render.fps
        for _ in range(200):
            time.sleep(.05)
            if mix.exists() and mix.stat().st_size>=esperado*4:
                time.sleep(.16)
                break
        print('Mixagem',mix,flush=True)
try:montar()
except Exception:
    traceback.print_exc()
    sys.stderr.flush()
    os._exit(1)
