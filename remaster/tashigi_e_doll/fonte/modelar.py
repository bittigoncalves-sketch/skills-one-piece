"""Monta os dois rigs em pose A. Coordenadas de desenho medidas nas fichas, +Z para cima, frente em -Y."""
from pathlib import Path
import os,sys,json,math,bpy
src=Path(__file__).resolve().parent
out=src.parent
base=out.parent
sys.path.insert(0,str(base/'frutas_12/fonte'))
from corpo import *
sys.path.insert(0,str(src))
from shigure import *
def run(nome):exec(compile((src/nome).read_text(),nome,'exec'),globals())
assert bpy.app.background
def grupo(n):
    if n not in cols:
        cols[n]=bpy.data.collections.new(n)
        s.collection.children.link(cols[n])
    return cols[n]
def parte(nome,osso,secao='02 • Uniforme'):
    global g,atual
    if nome not in partes:partes[nome]=(G(),osso,secao)
    g=partes[nome][0];atual=osso

def caixa(c,x,y,z,w,d,h,q=Q(),b=.044):
    g.box((x,y,z),(w,d,h),c,q,b)
def viga(c,a,b,w,d=None):
    a,b=V(a),V(b);v=b-a
    g.box((a+b)*.5,(w,d or w,v.length),c,Z.rotation_difference(v.normalized()),.039)
def forma(c,*linhas):
    v=[]
    for z,x,y,w,d in linhas:
        h=w/2;l=d/2;m=min(h,l)*.1
        v.extend(V((x+i,y+j,z)) for i,j in [(-h+m,-l),(h-m,-l),(h,-l+m),(h,l-m),(h-m,l),(-h+m,l),(-h,l-m),(-h,-l+m)])
    g.grid(v,8,len(linhas),c)
def recorte(c,pts,y,d):
    g.put(G().prism(pts,d,c),Y*y)
def disco(c,x,y,z,r):
    g.line((x,y+.7,z),(x,y-.7,z),r,c,10)
def cravar(nome,v):P[nome]=V(v)
def juntas():
    for nome,z in [('Raiz',0),('Torso',quadril),('SpineLower',cinto+6),('SpineMid',cinto+36),('Chest',ombro-54),('Neck',ombro+12),('NeckUpper',queixo-8),('Head',queixo)]:
        cravar(nome,(0,0,z))
    for k,suf in lados:
        a=V((k*57,0,ombro))
        e=a+V((k*32,0,-57))
        w=e+V((k*38,-3,-61))
        q=rot(0,-k*29)
        for n,p in [('Clavicle',V((k*21,0,ombro))),('UpperArm',a),('Elbow',e),('ForeArm',e),('ForeArmTwist',(e+w)/2),('Wrist',w),('Hand',w-q@Z*4),('Scapula',V((k*19,15,ombro-11))),('Grip',w+q@V((0,-6 if doll else -13,-17))),('Weapon',w+q@V((0,-6,-17)))]:
            cravar(n+suf,p)
        cravar('_Node3D_7' if k>0 else '_Node3D_8',w)
        for i,dig in enumerate(['Index','Middle','Ring','Little','Thumb']):
            p=w+q@V((k*(i-1.5)*6.45,-1,-20)) if i<4 else w+q@V((-k*12,-6,-7))
            for j in range(3):cravar(dig+str(j+1)+suf,p+q@V((0,-1,-5.65*j)))
        a=V((k*30,0,quadril))
        rod=V((k*(46 if doll else 35),-1,joelho))
        pe=V((k*(58 if doll else 40),0,31))
        for n,p in [('Thigh',a),('Knee',rod),('Shin',rod),('Foot',pe),('Ball',pe+V((0,-17,-17)))]:cravar(n+suf,p)
    if doll:
        cravar('Capa',(0,21,ombro+7));cravar('BarraCapa',(0,62,318))
    else:
        cravar('Weapon_R',punho)
    bpy.context.view_layer.objects.active=rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    ed=rig.data.edit_bones
    if doll:
        for n,pai in [('Capa','Chest'),('BarraCapa','Capa')]:
            b=ed.new(n);b.parent=ed[pai]
    for b in ed:
        if b.name not in P:cravar(b.name,(0,0,quadril))
        b.head=P[b.name]*S
        b.tail=b.head+Z*S*(4 if any(i in b.name for i in ('Thumb','Little','Index','Middle','Ring')) else 13)
        b.roll=0
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()
def construir():
    # Cada conjunto permanece selecionável. Os pesos rígidos mantêm as quinas do desenho.
    for nome,(geo,n,secao) in partes.items():
        geo.v=[V(v)*S for v in geo.v]
        ob=geo.make(nome,grupo(secao))
        ob.parent=rig
        mod=ob.modifiers.new('Esqueleto','ARMATURE')
        mod.object=rig
        vg=ob.vertex_groups.new(name=n)
        if n=='Capa':
            vb=ob.vertex_groups.new(name='BarraCapa')
            for i,v in enumerate(geo.v):
                f=1-e(v.z/S,260,367)
                if f<1:vg.add([i],1-f,'REPLACE')
                if f>0:vb.add([i],f,'REPLACE')
        else:vg.add(list(range(len(geo.v))),1,'REPLACE')
        ob['junta']=n
        ob['edicao']=secao
    for m in bpy.data.materials:
        if not doll and m.use_nodes:
            bs=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
            if bs and m.name in (casaco,calca,lapela,marfim):bs.inputs['Roughness'].default_value=.82
            if bs and m.name in (vinho,'1e5940','faf6ed'):bs.inputs['Roughness'].default_value=.24
        if m.name in [ouro,latao,prata,luz,aco]:
            bs=m.node_tree.nodes.get('Principled BSDF')
            bs.inputs['Metallic'].default_value=.54
            bs.inputs['Roughness'].default_value=.31
    bpy.context.view_layer.update()
def salvar():
    s.name=id.title()+' • modelo'
    rig.data.display_type='STICK'
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active;sp.overlay.show_overlays=False
            sp.shading.type='SOLID';sp.shading.color_type='MATERIAL';sp.shading.show_cavity=True
            sp.region_3d.view_location=Z*.9;sp.region_3d.view_distance=3
            sp.region_3d.view_rotation=rot(87,0,8);sp.region_3d.view_perspective='ORTHO'
    s.timeline_markers.clear();s.frame_start=1;s.frame_end=1;s.frame_set(1)
    bpy.data.texts.new('00 • Modelo').write((out/'LEIA.md').read_text())
    bpy.ops.wm.save_as_mainfile(filepath=str(pasta/(id+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(pasta/(id+'.glb')),export_format='GLB',export_animations=False,export_all_influences=True)
    if not doll:
        for nome,ancora in [('Shigure',punho),('Bainha',boca)]:
            g=partes[nome][0]
            g.v=[qi.inverted()@(v-ancora*S) for v in g.v]
            ob=g.make(nome+' • peça solta',s.collection)
            bpy.ops.object.select_all(action='DESELECT');ob.select_set(True)
            bpy.ops.export_scene.gltf(filepath=str(pasta/(nome.lower()+'.glb')),export_format='GLB',use_selection=True,export_animations=False)
            bpy.data.objects.remove(ob,do_unlink=True)
lados=[(1,'_R'),(-1,'_L')]
pele='ffc197';sombra='e58f69';branco='fff9f2';tinta='18141d';ouro='e5aa34';latao='a97222';luz='ffdd81';prata='d8d6e4';aco='8696b0'
for id in ['tashigi','doll']:
    if os.getenv('SOMENTE') and id!=os.environ['SOMENTE']:continue
    doll=id=='doll'
    pasta=out/id
    S=.00295 if doll else .003
    queixo,ombro,cinto,quadril,joelho=(520,469,360,325,203) if doll else (471,429,307,275,149)
    boca=V((64,-27,307))
    qi=bainha_q
    punho=boca+qi@Z*(frente/S)
    bpy.ops.wm.open_mainfile(filepath=str(base/'corpo_original/corpo_original.blend'))
    s=bpy.context.scene
    bpy.context.preferences.filepaths.save_version=0
    rig=bpy.data.objects['Jogador_masculino']
    rig.name=id.title()+' Rig';rig.data.name=id.title()+' • Esqueleto'
    rig.animation_data_clear()
    bpy.data.objects.remove(bpy.data.objects['Corpo'],do_unlink=True)
    for pb in rig.pose.bones:pb.matrix_basis=M.Identity(4)
    for a in list(bpy.data.actions):bpy.data.actions.remove(a)
    bpy.ops.outliner.orphans_purge(do_recursive=True)
    P={};partes={};cols={}
    juntas()
    run('rosto.py');run('membros.py')
    run('doll.py' if doll else 'tashigi.py')
    construir()
    salvar()
