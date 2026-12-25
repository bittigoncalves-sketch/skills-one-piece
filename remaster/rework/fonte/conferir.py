"""Confere arquivos salvos, base, remapeamento de teclas e consistência de cada vídeo."""
import bpy,sys,os,traceback,json,subprocess
from pathlib import Path
src=Path(__file__).resolve().parent
sys.path.insert(0,str(src))
from catalogo import *
from fichas import internos
try:
    raiz=src.parents[1]
    bpy.ops.wm.open_mainfile(filepath=os.environ.get('BASE',str(raiz/'corpo_original/corpo_original.blend')))
    def ossos():return {b.name:tuple(tuple(row) for row in b.matrix_local) for b in bpy.data.objects['Jogador_masculino'].data.bones}
    base=ossos();qtd=0;frames=0
    for nome in fichas:
        p=raiz/'0.1'/slug(nome)
        bpy.ops.wm.open_mainfile(filepath=str(p/(slug(nome)+'.blend')))
        s=bpy.context.scene
        assert ossos()==base
        clips=json.loads((p/'clipes.json').read_text())
        # A escrita dos textos deve sobreviver a uma reabertura sem arquivos externos.
        for titulo_guia,conteudo in internos(nome,clips).items():
            guia=bpy.data.texts[titulo_guia]
            assert not guia.filepath and guia.as_string()==conteudo, titulo_guia
        assert len(s.timeline_markers)==len(clips)==len(list(lista(nome)))
        assert len(bpy.data.collections['Fruta • modelo isolado'].objects)>=2
        assert bpy.data.objects['Corpo'].data.vertices and s.render.fps==30
        for c,(tecla,titulo,gesto) in zip(clips,lista(nome)):
            assert c['tecla']==tecla and c['titulo']==titulo
            assert any(m.frame==c['inicio'] and titulo in m.name for m in s.timeline_markers)
            for k in [0,c['amostra'],c['quadros']]:
                s.frame_set(c['inicio']+k)
                ativos=[o for o in s.objects if o.type=='MESH' and o.name!='Corpo' and not o.users_collection[0].hide_viewport and o.scale.length>.01]
                if k==c['amostra']:
                    assert ativos and all(o.name.startswith(tecla+' ') for o in ativos)
                else:assert not ativos
            for pasta in (p/'previas',p/'previas'/'costas'):
                v=pasta/(c['previa']+'.mp4')
                info=subprocess.check_output(['ffprobe','-v','error','-count_frames','-select_streams','v:0','-show_entries','stream=width,height,nb_read_frames,r_frame_rate','-of','json',str(v)])
                dados=json.loads(info)['streams'][0]
                assert (dados['width'],dados['height'],dados['r_frame_rate'],int(dados['nb_read_frames']))==(960,540,'30/1',c['quadros']+1)
                assert v.with_suffix('.png').stat().st_size>1000
                qtd+=1;frames+=c['quadros']+1
        print('OK',nome,len(clips),s.frame_end,flush=True)
    print('Validados',len(fichas),'Blenders,',len(base),'ossos,',qtd,'vídeos,',frames,'quadros',flush=True)
    os._exit(0)
except BaseException:
    traceback.print_exc();sys.stderr.flush();os._exit(1)
