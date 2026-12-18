"""Roupa articulada e armamento. Medidas em cm sobre o repouso da base."""
import formas as g
from formas import box,body,group,line,plaque,disc,tube,ball,ring,chain,S,pele,sombra,branco,preto,tinta,ouro,aco,prata,ferro,neve,vinho,rubi,couro,cedro
from math import sin,cos,pi
import bpy

def katana():
    # Desenho local com eixo -Y. O gume fica em -Z, a pega na origem.
    group('Weapon_R')
    for j in range(15):
        y=-8.7+j*2.12
        tube('142037',(0,y,0),(0,y+2.16,0),3.78)
        for i in S:
            line('465971',(1.8*i,y,-.98),(1.8*i,y+1.86,.98),.44)
    for y,w,k in [(-10,4.1,ouro),(23,4.4,ouro),(-11,13,ferro),(-11.55,12.7,prata),(-12.4,5.2,ouro)]:
        disc(k,0,y,0,w,1.25,12)
    group('Katana • aço temperado',(0,0,0),'Weapon_R')
    # Seção em cunha, shinogi, fio branco e kissaki afilado.
    for k,h1,h2,w1,w2 in [('4b6082',1.8,.74,.54,.86),('a6ceeb',.74,-.74,.86,.55),('f5ffff',-.74,-1.9,.55,.07)]:
        rows=[]
        for j in range(18):
            t=j/17
            y=-12.8-65*t
            z=4.5*t*t
            f=1 if j<=15 else .83 if j==16 else .035
            rows.append([(w*f,y,z+h*f+1.7*(1-f)) for w,h in [(-w1,h1),(-w2,h2),(w2,h2),(w1,h1)]])
        g.loft(k,rows)

def arma():
    group('Weapon_R')
    line('663120',(0,32,-7),(0,8,-1),8,13,end=.68)
    box(ouro,0,32,-7,8.4,2,13)
    line(cedro,(0,9,-1),(0,-62,1),6,7,end=.7)
    tube(ferro,(0,2,4),(0,-83,4),5.4)
    for y in [2,-11,-41,-60,-81]:disc(ouro,0,y,4,6.1,2)
    disc(tinta,0,-82.9,4,4,.8)
    for i in S:
        box(ouro,i*3,-5,2,1,11,3)
        line(ferro,(i*3,-6,3),(i*3,-3,10),2)
    tube(prata,(0,-68,0),(0,-86,-1),2)
    line(prata,(0,-85,-1),(0,-102,-1),1.8,4,end=.05)

def vestir(rig,rifle=False):
    g.unit=.01;g.objs={};g.paints={};g.root=rig
    rig.data.pose_position='REST'
    bpy.context.view_layer.update()
    bpy.data.objects.remove(bpy.data.objects['Corpo'],do_unlink=True)
    azul='174c64' if not rifle else '44243a'
    dobra='103148' if not rifle else '331c31'
    fita='e4eaff' if not rifle else 'bc2433'
    bota='192036';cabelo='151a30' if not rifle else '402431'
    group('Torso')
    box(dobra,0,0,60,36,23,20)
    group('SpineLower')
    body(azul,(61,0,0,35,23),(80,0,0,38,24))
    box(fita,0,0,71,40,26,7)
    box('b2c9eb' if not rifle else ouro,0,-14,71,9,4,8)
    for i in S:
        line(fita,(0,-14,71),(6*i,-17,49 if i>0 else 55),6,2)
    group('SpineMid')
    box(azul,0,0,85,37,23,21)
    group('Chest')
    body(azul,(87,0,0,37,23),(105,0,0,42,24),(112,0,0,36,22))
    plaque(pele,-12,2,[(-10,112),(10,112),(0,97)])
    for i in S:
        line(dobra if not rifle else ouro,(i*11,-13,112),(-i*4,-14,91 if i>0 else 98),5,2)
    group('Head')
    box(pele,0,-1,129,34,31,34)
    box(cabelo,0,4,138,38,31,25)
    box(cabelo,0,0,146,39,38,10)
    for j in range(-2,3):
        line(cabelo,(6*j,9,147),(7*j,17,127+abs(j)*2),8,8,end=.62)
        line('232943' if not rifle else '502d36',(6*j,7,150),(6*j+4,-17,146),7,8,end=.84)
    for i in S:
        box(cabelo,i*17,-6,135,5,24,19)
        box(pele,i*17,-3,126,5,6,8)
        box(neve,i*8,-16.7,126,7,1,8)
        box(tinta,i*7,-17.35,126,4,.8,8)
        box('8bdff1',i*7,-17.9,124,2,.5,2)
        line(tinta,(i*4,-17.5,130),(i*13,-17.5,133),1.85,1.8)
        for j in range(2):
            line(cabelo,(i*(10+4*j),-13,146),(i*(7+7*j),-19,136-6*j),9,6,end=.48)
    box('9a4e49',0,-17,118,6,1,1)
    if rifle:
        body(cabelo,(145,0,0,50,43),(162,0,0,36,33))
        for i in S:
            line(cabelo,(0,-23,150),(i*30,-10,159),12,16)
            line(ouro,(0,-23,158),(i*30,-10,167),2,2)
        disc(branco,0,-30,152,9,1)
    else:
        box(cabelo,0,12,153,15,15,11)
        box(azul,0,12,156,15.7,15.7,3)
        box(cabelo,0,16,162,16,18,10)
    for i,l in zip(S,['_L','_R']):
        x=i*9.375
        group('Thigh'+l)
        body(dobra,(26,x,0,21,24),(45,x,0,23,24),(58,x,0,19,20))
        body(azul,(31,x+i*4,0,25,28),(58,x,0,19,24))
        group('Shin'+l)
        box(bota,x,0,18,14,16,26)
        box(ferro,x,0,11,15,17,4)
        group('Foot'+l)
        box(bota,x,-3,6,17,25,11)
        box('101421',x,-3,1.5,18,26,3)
        x=i*28.125
        group('UpperArm'+l)
        body(azul,(87,x,0,19,20),(106,x,0,19,21),(114,x,0,16,17))
        box(dobra,x,0,90,20,21,5)
        group('ForeArm'+l)
        box(pele,x,0,82,13,14,19)
        box(bota,x,0,75,15,16,10)
        box(aco if not rifle else ouro,x,0,79,15.5,16.6,2)
        group('Wrist'+l)
        box(pele,x,-.5,66.5,14,8,13)
        for j in range(4):
            box(pele,x+(j-1.5)*3.5,4.4,61,3.32,10,6.1)
            box(pele,x+(j-1.5)*3.5,8.4,65,3.32,4,7.2)
        line(pele,(x-6*i,0,69),(x-5*i,7,66.8),5)
    if rifle:arma()
    else:katana()
    nodes=g.save(rig=rig)
    for n,ob in nodes.items():
        if n in rig.data.bones:ob.name="Equipamento "+n
    if not rifle:
        # Filete branco mesmo quando a lâmina está imóvel.
        fio=g.mat("f5ffff")
        sh=next(n for n in fio.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
        sh.inputs["Emission Color"].default_value=(1,1,1,1)
        sh.inputs["Emission Strength"].default_value=3.8
    rig.data.pose_position="POSE"
    bpy.context.view_layer.update()
    return nodes
