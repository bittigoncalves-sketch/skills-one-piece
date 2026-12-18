"""Executar em processo Blender de fundo. Uma cópia independente por fruta."""
import os,sys,traceback,json,unicodedata
from pathlib import Path
src=Path(__file__).resolve().parent
sys.path.insert(0,str(src))
from catalogo import *
from corpo import *
from frutos import fruta,cristal,asa
from render import render
from clipes import dividir
import formas
from ajustes import AJUSTES
assert bpy.app.background
raiz=src.parents[0]      # rework/: a saída vai para rework/0.1, o original não é tocado
base=Path(os.environ.get('BASE',src.parents[1]/'corpo_original/corpo_original.blend'))
def colecao(n):
    c=bpy.data.collections.new(n);bpy.context.scene.collection.children.link(c);return c
TAM=[1.0]
def anim(nome,g,fn,peca=True):
    ob=g.make(tecla+' '+nome,col)
    ob.rotation_mode='QUATERNION';prev=None
    for t in range(N+1):
        pos,size,q=fn(t)
        if peca:size=vec(size)*TAM[0]
        ob.location=pos;ob.scale=tuple(max(.0001,a) for a in vec(size)) if 0<t<N else (.0001,)*3
        q=q.copy()
        if prev is not None and q.dot(prev)<0:q.negate()
        ob.rotation_quaternion=q;prev=q
        for k in ('location','scale','rotation_quaternion'):ob.keyframe_insert(k,frame=inicio+t)
    return ob
def fx(label,g,p=O,r=1,q=Q(),a=12,b=21,c=None,d=None):
    c=N-17 if c is None else c;d=N-5 if d is None else d
    return anim(label,g,lambda t:(p,vec(r)*janela(t,a,b,c,d),q))
def osso(t,n='Wrist_R',off=O):
    D,H=poses[t];return D[n]@(H[n]+V(off))
def prender(label,g,n,off=O,r=1,a=11,b=23,q=Q()):
    return anim(label,g,lambda t:(osso(t,n,off),vec(r)*janela(t,a,b,N-17,N-6),poses[t][0][n].to_quaternion()@q))
def mao(t):return osso(t,'Wrist_R',(0,0,-.12))
def linha(label,g,origem,fim,raio=1,a=15,b=20,c=None,d=None):
    def pos(t):
        p=V(origem(t));v=V(fim(t))-p;s=janela(t,a,b,c or N-18,d or N-9)
        return p,(raio*s,raio*s,max(.001,v.length)*s),Z.rotation_difference(v) if v.length>.0001 else Q()
    def grossa(t):
        p,s,q=pos(t);return p,(s[0]*TAM[0],s[1]*TAM[0],s[2]),q      # linha esticada: só engrossa, não alonga
    return anim(label,g,grossa,False)
def efeito():
    exec(compile((src/'efeitos.py').read_text(),'efeitos.py','exec'),globals())
def cena(nome_arg):
    global nome,col,tecla,inicio,N,poses,i,gesto,A,B,C,L,MID,H,rng,cam,pico
    nome=nome_arg;id=slug(nome)
    pasta=raiz/'0.1'/id;prev=pasta/'previas';prev.mkdir(exist_ok=True,parents=True)
    bpy.ops.wm.open_mainfile(filepath=str(base))
    bpy.context.preferences.filepaths.save_version=0
    s=bpy.context.scene;s.timeline_markers.clear();s.render.fps=30;s.render.fps_base=1;s.name=nome.title()+' • Técnicas'
    rig=bpy.data.objects['Jogador_masculino'];corpo=bpy.data.objects['Corpo']
    print(nome,len(rig.data.bones),len(corpo.data.vertices),[m.name for m in corpo.data.materials],flush=True)
    rig.animation_data_clear()
    for pb in rig.pose.bones:pb.matrix_basis=M.Identity(4)
    for ac in list(bpy.data.actions):bpy.data.actions.remove(ac)
    corpo.data.materials.clear();corpo.data.materials.append(mat('b9c2d4'))
    for p in corpo.data.polygons:p.material_index=0
    cfr=colecao('Fruta • modelo isolado')
    obs=fruta(nome,cfr)
    bpy.ops.object.select_all(action='DESELECT')
    for ob in obs:ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(pasta/'fruta.glb'),export_format='GLB',use_selection=True,export_animations=False)
    render(obs,[1],(-19,12,1.05 if nome=='bara' else .91,0,.088 if nome=='bara' else .05),prev/'fruta.png')
    bpy.ops.object.select_all(action='DESELECT')
    cfr.hide_viewport=True;cfr.hide_render=True
    A,B,C=fichas[nome][2].split();L=A+'+1.3';MID=B+'+1.7';H=C+'+2.8'
    inicio=1;clips=[];campos=[]
    for i,(tecla,titulo,gesto) in enumerate(lista(nome)):
        rng=random.Random(160+i)
        N=90 if tecla=='F' or gesto in ('combo','mergulho','canhao','evocar','gigante') else 72 if i>=2 else 60
        tag=tecla+('_etapa_'+str(1 if i==0 else 2) if nome=='shiro' and tecla=='F' else '')
        acao=id+'_'+tag+'_'+unicodedata.normalize('NFD',titulo).encode('ascii','ignore').decode().replace(' ','_')
        col=colecao(tag+' • '+titulo)
        s.timeline_markers.new(tag+' • '+titulo,frame=inicio)
        poses=animar(rig,nome,gesto,inicio,N)
        cam=(-68,14,5.95,1.55,.92);pico=round(N*.54)
        formas.GROSSO[0],TAM[0]=AJUSTES.get((nome,tag),(1.0,1.0))
        efeito()
        formas.GROSSO[0],TAM[0]=1.0,1.0
        clips.append(dict(tecla=tecla,titulo=titulo,acao=acao,inicio=inicio,quadros=N,previa=tag,amostra=pico,camera=cam))
        campos.append(list(col.objects))
        inicio+=N+1
    s.frame_start=1;s.frame_end=inicio-1
    for ob in s.objects:
        ad=ob.animation_data
        if ad and ad.action:
            ad.action.name=id+' • '+ob.name
            for fc in ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves:
                for k in fc.keyframe_points:k.interpolation='LINEAR'
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active;sp.shading.color_type='MATERIAL';sp.shading.show_cavity=True;sp.overlay.show_overlays=False
            v=sp.region_3d;v.view_rotation=rot(75,0,-49);v.view_location=V((0,-1.06,.95));v.view_distance=5.8;v.view_perspective='ORTHO'
    bpy.context.view_layer.objects.active=rig;rig.select_set(True)
    s.frame_set(clips[0]['amostra']+1)
    (pasta/'clipes.json').write_text(json.dumps(clips,ensure_ascii=False,indent=2))
    # Salvar a documentação das ações junto com a cena e preservá-la nas próximas gerações.
    from fichas import gravar_textos
    gravar_textos(bpy,nome,clips)
    bpy.ops.wm.save_as_mainfile(filepath=str(pasta/(id+'.blend')),compress=True)
    s.frame_set(1)
    path=pasta/(id+'.glb')
    for o in obs:bpy.data.objects.remove(o,do_unlink=True)
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_animation_mode='SCENE',export_frame_range=True,export_anim_slide_to_zero=True,export_optimize_animation_size=True)
    dividir(path,clips)
    from escala import proteger
    proteger(path)
    for c,objs in zip(clips,campos):
        f=c['inicio'];t=c['amostra'];cam=c['camera']
        print('Prévia',c['acao'],len(objs),flush=True)
        render([corpo]+objs,[f+t],cam,prev/(c['previa']+'.png'))
        if 'rapido' not in sys.argv:render([corpo]+objs,range(f,f+c['quadros']+1),cam,prev/(c['previa']+'.mp4'))
    print('Concluído',nome,flush=True)
try:
    for item in sys.argv[sys.argv.index('--')+1:]:
        if item in fichas:cena(item)
    sys.stdout.flush();os._exit(0)
except BaseException:
    traceback.print_exc();sys.stderr.flush();os._exit(1)
