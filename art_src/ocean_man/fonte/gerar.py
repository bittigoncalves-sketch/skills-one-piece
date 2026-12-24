"""Gerador do pacote de arte de Ocean Man. Executar em Blender background."""
import sys,os
from pathlib import Path
src=Path(__file__).resolve().parent
for modulo in ['dupla','estudio','arsenal','movimento','balanco','correnteza','referencias','tecnicas','direcao','onda_final','socos_doll','voo']:
    arquivo=src/(modulo+'.py')
    exec(compile(arquivo.read_text(),str(arquivo),'exec'))
bpy.context.preferences.filepaths.save_version=0
clips=[]
inicio=1
def flutua(t):
    return (.14*sin(pi*t/N) if aereo else 0)
def trecho(acao,n,func,pico,ar=False):
    global inicio,N,alt,aereo,contatos,travas
    if not acao.startswith(os.environ.get('OM_SO','')):return          # ensaio de um golpe só
    iniciar_poses()
    contatos=set()
    travas=[]
    print('Preparando',acao,flush=True)
    aereo=ar
    N=n
    alt=1.18 if ar else 0
    clips.append(dict(acao=acao,inicio=inicio,quadros=n,amostra=pico))
    cena.timeline_markers.new(acao,frame=inicio)
    if func!=retrato:
        pirata(0,z=alt)
        maos(0,False)
        stand(0,z=alt+.21)
        if func!=onda_final:
            stand(N,z=alt+.21)
            pirata(N,z=alt)
            maos(N-6,func in (dominio,z_acerto,z_erro,z_simples))
            maos(N-5,False)
            maos(N,False)
        if func!=dominio:fx(timao_obj,0,r=O);fx(timao_obj,N,r=O)
    func()
    direcao(clips[-1])
    if func==canhoes and ar:
        for t in range(12,60,3):pirata(t,'pose' if t<55 else 'chama',z=alt+flutua(t),k=sin(t*.23))
    finalizar_poses()
    inicio+=N+1

def z_acerto():ancora_fantasma('marcado')
def z_simples():ancora_fantasma('normal')
def z_erro():ancora_fantasma('parede')
trecho('Pose_Capitao_das_Mares',48,retrato,26)
for ar in [False,True]:
    sufixo='_Ar' if ar else ''
    trecho('X_Mare_de_Canhoes'+sufixo,79,canhoes,26,ar)
    trecho('Z_Ancora_Fantasma'+sufixo,75,z_acerto,26,ar)
    trecho('Clique_Rajada_do_Capitao'+sufixo,70,rajada,48,ar)
    trecho('C_Metralhadora_das_Profundezas'+sufixo,96,metralhadora,40,ar)
    if not ar:trecho('V_Dominio_dos_Sete_Mares',145,dominio,87)
    if not ar:trecho('F_Corrente_do_Stand',92,voo_do_stand,42)
trecho('Z_Puxao_sem_marca',67,z_simples,42)
trecho('G_Onda_Final',171,onda_final,84)
cena.frame_start=1
cena.frame_end=inicio-1
(RAIZ/'clipes.json').write_text(json.dumps(clips,indent=2)+'\n')
# Interpolação linear para elos e desaparecimentos, sem extrapolação de escala.
def acelerar():
    # 23/12/2026, pedido do dono: Z no dobro da velocidade e X em 1,5x. Todas as chaves do trecho andam juntas (corpo, efeitos, câmera).
    import math
    global fim_da_cena
    mapa=[];novo=1
    for c in clips:
        r=2 if c['acao'].startswith('Z_') else 1.5 if c['acao'].startswith('X_') else 1
        n=math.ceil(c['quadros']/r)
        mapa.append((c['inicio'],c['quadros'],r,novo,n))
        c.update(inicio=novo,quadros=n,amostra=round(c['amostra']/r),paralisia=[[round(a/r),round(b/r)] for a,b in c['paralisia']])
        for q in c['tomadas']:q['quadro']=math.ceil(q['quadro']/r)
        if 'contatos' in c:c['contatos']=[x/r for x in c['contatos']]
        novo+=n+1
    def onde(f):
        for ini,q,r,ni,n in mapa:
            if f<=ini+q+.5 or ini==mapa[-1][0]:
                t=f-ini
                return ni+(n if t==q else t/r if t<=q else n+t-q)
    for act in bpy.data.actions:
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for pt in fc.keyframe_points:
                            x=onde(pt.co.x);pt.co.x=x;pt.handle_left.x=x-.1;pt.handle_right.x=x+.1
                        fc.update()
    for m in cena.timeline_markers:m.frame=round(onde(m.frame))
    cena.frame_end=novo-1
    (RAIZ/'clipes.json').write_text(json.dumps(clips,indent=2)+'\n')
def linear():
    for act in bpy.data.actions:
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for pt in fc.keyframe_points:pt.interpolation='LINEAR'
linear()
print('Calculando correntes',flush=True)
for c in clips:
    ultimo_meio.clear()
    a=c['inicio'];b=a+c['quadros']
    for f in range(a,b+1):
        cena.frame_set(f)
        correntes_do_corpo(f)
linear()
cena.frame_set(1)
# Marcações do convés e sombra curta, só para o vídeo e o arquivo de trabalho.
exec((src/'palco.py').read_text())
acelerar()
painel_controle()
linear()
acabamento()
for m in bpy.data.materials:
    if m.node_tree:
        for node in m.node_tree.nodes:
            if node.type=="TEX_IMAGE":m.node_tree.nodes.active=node
for s in bpy.data.screens:
    for area in s.areas:
        if area.type=='VIEW_3D':
            a=area.spaces.active
            a.overlay.show_overlays=False
            a.region_3d.view_perspective='CAMERA'
            a.shading.type='SOLID'
            a.shading.color_type='TEXTURE'
            a.shading.light='FLAT'
            a.shading.show_backface_culling=True
cena.frame_set(next((c["inicio"] for c in clips if c["acao"]=="Clique_Rajada_do_Capitao"),1))
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ/'ocean_man.blend'),compress=True)
print('Pronto',flush=True)
