"""Cena de trailer. Execute no Blender em segundo plano."""
import sys,os,traceback
from pathlib import Path
local=Path(__file__).resolve().parent
destino=local.parent
src=destino.parent/'fonte'
sys.path.insert(0,str(local))
from roteiro import *
def ler(p,nome):
    arq=p/(nome+'.py')
    exec(compile(arq.read_text(),str(arq),'exec'),globals())
__file__=str(src/'gerar.py')
import bpy
assert bpy.app.background
for modulo in ('dupla','estudio','arsenal','movimento','balanco','correnteza','referencias','tecnicas','onda_final'):
    ler(src,modulo)
bpy.context.preferences.filepaths.save_version=0
cena.frame_start=1;cena.frame_end=TOTAL
cena.name='OCEAN MAN • Combate'
def flutua(t):return 0.
def linear():
    for act in bpy.data.actions:
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for pt in fc.keyframe_points:pt.interpolation='LINEAR'
ler(local,'combate')
# O alvo antigo não participa do trailer. A marca segue o adversário.
def alvo(*args,**kwargs):pass
def marca_alvo(*args,**kwargs):pass
bpy.data.objects.remove(boneco,do_unlink=True)
for fase in CAPITULOS:etapa(*fase)
linear()
if not os.getenv('RASCUNHO'):
    print('Elos da armadura',flush=True)
    ultimo_meio.clear()
    for f in range(1,TOTAL+1):
        cena.frame_set(f)
        correntes_do_corpo(f)
else:
    for _,_,_,_,_,grupo in correntes:
        for elo_ in grupo:elo_.hide_render=True
ler(local,'rival')
ler(local,'manoplas')
ler(local,'porto')
ler(local,'diretor')
linear()
ler(local,'tela')
linear()
acabamento()
for m in bpy.data.materials:
    if m.node_tree:
        for node in m.node_tree.nodes:
            if node.type=="TEX_IMAGE":m.node_tree.nodes.active=node
for s in bpy.data.screens:
    for area in s.areas:
        if area.type=='VIEW_3D':
            esp=area.spaces.active
            esp.overlay.show_overlays=False
            esp.region_3d.view_perspective='CAMERA'
            esp.shading.type='SOLID'
            esp.shading.color_type='TEXTURE'
            esp.shading.light='FLAT'
            esp.shading.show_backface_culling=True
if (destino/'mare.wav').exists():
    trilha=cena.sequence_editor_create().strips.new_sound('Maré • impactos e trilha',str(destino/'mare.wav'),1,1)
    trilha.sound.pack()
    cena.render.use_sequencer=False
    cena.sync_mode='FRAME_DROP'
cena.frame_set(1)
pasta=Path(os.getenv('OM_TMP','/tmp/om4')) if os.getenv('RASCUNHO') else destino
bpy.ops.wm.save_as_mainfile(filepath=str(pasta/'trailer.blend'),compress=True)
print('Gravado',pasta,flush=True)
