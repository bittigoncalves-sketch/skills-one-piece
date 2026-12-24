"""Gerador do pacote de arte de Ocean Man. Executar em Blender background."""
import sys,os
from pathlib import Path
src=Path(__file__).resolve().parent
for modulo in ['dupla','estudio','arsenal','movimento','balanco','correnteza','referencias','tecnicas','direcao','onda_final']:
    arquivo=src/(modulo+'.py')
    exec(compile(arquivo.read_text(),str(arquivo),'exec'))
bpy.context.preferences.filepaths.save_version=0
clips=[]
inicio=1
def flutua(t):
    return (.14*sin(pi*t/N) if aereo else 0)
def trecho(acao,n,func,pico,ar=False):
    global inicio,N,alt,aereo,contatos,travas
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
        if func not in (passagem,onda_final):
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
    trecho('C_Prisao_das_Profundezas'+sufixo,104,prisao_das_profundezas,55,ar)
    if not ar:trecho('V_Dominio_dos_Sete_Mares',145,dominio,87)
    trecho('F_Passagem_das_Mares'+sufixo,62,passagem,21,ar)
trecho('Z_Puxao_sem_marca',67,z_simples,42)
trecho('Z_Impacto_no_solo',55,z_erro,31)
trecho('G_Onda_Final',171,onda_final,84)
cena.frame_start=1
cena.frame_end=inicio-1
(RAIZ/'clipes.json').write_text(json.dumps(clips,indent=2)+'\n')
# Interpolação linear para elos e desaparecimentos, sem extrapolação de escala.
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
cena.frame_set(clips[-1]["inicio"]+84)
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ/'ocean_man.blend'),compress=True)
print('Pronto',flush=True)
