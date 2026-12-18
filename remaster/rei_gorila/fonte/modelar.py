"""Rei Gorila • executar no Blender em segundo plano."""
import bpy, bmesh, sys, math, random
from math import radians as rad, sin, cos, pi, sqrt
from mathutils import Vector as V, Quaternion as Q, Matrix as M
from pathlib import Path
from collections import defaultdict
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
asset='rei_gorila'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
sc=bpy.context.scene
sc.render.fps=60
sc.name='Rei Gorila'
sc.frame_start=1
sc.frame_end=180
palette=dict(ambar='ee8515',laranja='ff9f1a',cobre='c75c12',telha='a64715',terra='733810',
             palha='ffdfa5',garganta='ffe9bc',mel='e7ac65',malte='a26530',cafe='48211c',
             bico='ffa817',gema='ffc320',ouro='ffb00c',lima='ffdd35',trigo='ffea7f',
             couro='453034',banda='574149',sombra='2c2027',aço='635359',metal='82737a',
             casco='453535',marfim='ffedce',preto='1b1117',branco='fff9e4',boca='691733',lingua='ca3744',
             rocha='b05720',pedra='6a3925',fumo='d7ccbf',faisca='ff9a11',sol='fff564',lava='fe4306',
             violeta='9b0aff',uva='42029c',orbe='250436',lilas='f060ff',rosa='ff0760',flor='ff75cc',luz='fff4fb')
emission=dict(faisca=3.6,sol=5,lava=2.6,violeta=2.8,uva=1.1,lilas=4.5,rosa=4,flor=3.4,luz=6,orbe=.14)
mats={}
def mat(k):
    if k in mats:return mats[k]
    m=bpy.data.materials.new(k)
    m.use_nodes=True
    node=m.node_tree.nodes.get('Principled BSDF')
    color=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(palette[k]))+(1,)
    m.diffuse_color=color
    node.inputs['Base Color'].default_value=color
    metal=k in ('ouro','banda','aço','metal','sombra','casco')
    node.inputs['Metallic'].default_value=.42 if metal else 0
    node.inputs['Roughness'].default_value=.35 if metal else .68
    node.inputs['Specular IOR Level'].default_value=.32 if metal else .19
    if k in emission:
        node.inputs['Emission Color'].default_value=color
        node.inputs['Emission Strength'].default_value=emission[k]
    mats[k]=m
    return m

X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
I=Q()
O=V((0,0,0))
def pitch(d):return Q(Y,-rad(d))
def yaw(d):return Q(Z,rad(d))
def roll(d):return Q(X,rad(d))
def cf(v,q=I):return M.LocRotScale(V(v),q,(1,1,1))
def along(a):return pitch(a)@X
bones={}
parts=defaultdict(list)
def bone(n,parent,a,b):
    assert n not in bones and (parent in bones or not parent)
    bones[n]=(parent,V(a),V(b))
    return n
def box(n,k,c,d,q=I,b=.017):
    assert n in bones and min(d)>0
    pts=[V(c)+q@V(tuple(t*((i>>j&1)-.5) for j,t in enumerate(d))) for i in range(8)]
    faces=[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)]
    parts[n].append((k,pts,faces,b))
def rod(n,k,a,b,w,h=None,bevel=.01):
    a,b=V(a),V(b)
    box(n,k,(a+b)/2,((b-a).length,w,h or w),X.rotation_difference((b-a).normalized()),bevel)
def section(n,k,c,d,cut=.14,q=I,b=.018):
    # Prisma de oito lados, longitudinal em X.
    l,w,h=d
    a=w/2
    z=h/2
    r=min(w,h)*cut
    profile=[(-a+r,-z),(a-r,-z),(a,-z+r),(a,z-r),(a-r,z),(-a+r,z),(-a,z-r),(-a,-z+r)]
    pts=[V(c)+q@V((s*l/2,y,u)) for s in [-1,1] for y,u in profile]
    faces=[tuple(reversed(range(8))),tuple(range(8,16))]+[(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)]
    parts[n].append((k,pts,faces,b))
def block(n,k,c,d,q=I,b=.018):
    section(n,k,c,(d[2],d[1],d[0]),.15,q@pitch(90),b)
def mesh(title,groups):
    verts=[];faces=[];materials=[];which=[];weights=defaultdict(list);sizes=[]
    for n in groups:
        for k,vs,fs,bev in parts[n]:
            idx=len(verts)
            verts.extend(v+bones[n][1] for v in vs)
            weights[n].extend(range(idx,len(verts)))
            sizes.extend([bev]*len(vs))
            if k not in materials:materials.append(k)
            for col in shades.get(id(vs),[k]*len(fs)):
                if col not in materials:materials.append(col)
                which.append(materials.index(col))
            faces.extend(tuple(idx+i for i in f) for f in fs)
    me=bpy.data.meshes.new(title)
    me.from_pydata(verts,[],faces)
    assert not me.validate()
    for k in materials:me.materials.append(mat(k))
    me.polygons.foreach_set('material_index',which)
    ob=bpy.data.objects.new(title,me)
    sc.collection.objects.link(ob)
    for n,indices in weights.items():ob.vertex_groups.new(name=n).add(indices,1,'REPLACE')
    bm=bmesh.new()
    bm.from_mesh(me)
    assert all(e.is_manifold for e in bm.edges)
    bm.verts.ensure_lookup_table()
    by_size=defaultdict(list)
    for e in bm.edges:by_size[sizes[e.verts[0].index],e.link_faces[0].material_index].append(e)
    for (size,material),edges in by_size.items():
        if size==0:continue
        if edges:bmesh.ops.bevel(bm,geom=edges,material=material,offset=size,segments=1,affect='EDGES',clamp_overlap=True)
    bm.to_mesh(me)
    bm.free()
    me.update()
    assert all(len(v.groups)==1 for v in me.vertices),title
    ob.parent=rig
    ob.modifiers.new('Ossos','ARMATURE').object=rig
    return ob

root=bone('Root',None,O,.7*X)
palette.update(pelo='47282a',escuro='321d21',castanho='593031',crina='73362e',ruivo='914634',pele='bc7b5d',luzpele='de9972',tan='925946',scar='c83d37',vinho='731427',rubi='c32239',pano='aa1d2b',dobra='e03b39',ouro='ffb62a',bronze='ce7113',po='f0bd88',granito='905035',barro='bd7044')
rng=random.Random(14)
groups=defaultdict(list)
def joint(n,parent,p,group,axis=-Z):
    groups[group].append(n)
    return bone(n,parent,p,V(p)+axis)
# Seções esculpidas com faces planas e variações de pelo.
def sculpt(n,colors,rows,N=10,rough=0):
    vs=[]
    for z,x,y,a,b in rows:
        for i in range(N):
            t=2*pi*(i+.5)/N
            r=1+rng.uniform(-rough,rough)
            vs.append(V((x+a*r*cos(t),y+b*r*sin(t),z)))
    fs=[tuple(reversed(range(N))),tuple(range(len(vs)-N,len(vs)))]
    for j in range(len(rows)-1):
        for i in range(N):
            a=j*N+i;b=j*N+(i+1)%N
            fs.extend([(a,b,b+N),(a,b+N,a+N)])
    parts[n].append((colors[0],vs,fs,0))
    shades[id(vs)]=[rng.choice(colors) for _ in fs]
shades={}
hip=joint('Quadril',root,(0,0,1.34),'Faixa',Z*.32)
body=joint('Torax',hip,(0,0,1.34),'Tronco',Z*1.75)
head=joint('Cabeca',body,(.65,0,3.36),'Rosto',Z*.75)
jaw=joint('Mandibula',head,(.95,0,3.15),'Rosto',X*.61)
sculpt(body,['pelo','pelo','castanho'],[(-.24,0,0,.51,.66),(.34,0,0,.65,.83),(1.24,0,0,.91,1.45),(1.89,-.09,0,.97,1.57),(2.27,-.16,0,.72,.94)],12,.035)
sculpt(body,['tan','pele','pele'],[(.23,.55,0,.14,.44),(.94,.75,0,.2,.91),(1.56,.82,0,.22,1.12),(1.81,.76,0,.16,.93)])
for i in range(3):
    block(hip,['vinho','pano','rubi'][i],(0,0,i*.1), (1.35,1.68,.18),roll((i-1)*9),.035)
flap=joint('Faixa',hip,(.66,0,1.42),'Faixa',-Z*.53)
sculpt(flap,['pano','vinho'],[(-.69,0,0,.052,.06),(-.45,0,0,.09,.37),(0,0,0,.11,.43)],8)
for s in [-1,1]:
    rod(flap,'rubi',(.11,0,-.27),(.09,s*.36,-.09),.078)
    box(hip,'pano',(-.81,s*.23,-.12),(.62,.29,.13),yaw(-s*27)@pitch(24))
block(head,'pelo',(0,0,.04),(1.39,1.52,1.52),b=.105)
block(head,'castanho',(.44,0,-.04),(.69,1.43,1.21),b=.09)
for s in [-1,1]:
    block(head,'pelo',(.04,s*.785,.12),(.38,.25,.46),b=.067)
    box(head,'escuro',(.22,s*.834,.12),(.08,.145,.23))
    def face(k,x,y,z,d,w,h,q=I,b=.012):box(head,k,(x,s*y,z),(d,w,h),q,b)
    face('escuro',.798,.327,.171,.105,.49,.34)
    face('ouro',.862,.314,.15,.06,.305,.191)
    face('preto',.898,.267,.15,.043,.105,.163)
    face('branco',.925,.24,.19,.02,.046,.047,b=.004)
    face('pele',.886,.339,.325,.22,.58,.174,roll(s*19),.024)
    for a in [46,-46]:face('scar',.79,.594,-.087,.047,.249,.049,roll(a),.006)
    face('preto',1.135,.17,-.132,.052,.183,.107,roll(9*s))
    face('tan',.918,.442,-.415,.24,.12,.431,pitch(-9))
    for n,x,z,direction in [(head,1.093,-.277,-1),(jaw,.788,-.232,1)]:
        sculpt(n,['marfim'],sorted([(z,x,s*.29,.086,.072),(z+.17*direction,x,s*.287,.029,.023)]),6)
block(head,'pele',(.922,0,-.127),(.411,.78,.28),b=.053)
box(head,'luzpele',(1.017,0,-.249),(.304,1.015,.136),b=.034)
box(jaw,'pele',(.592,0,-.318),(.839,1.033,.19),b=.055)
box(jaw,'lingua',(.722,0,-.175),(.34,.53,.116),b=.051)
box(head,'boca',(.819,0,-.388),(.109,.81,.321))
# Aro e pontas da coroa com gema central.
for i in range(12):
    a=yaw(i*30)
    for k,z,h in [('bronze',.784,.09),('ouro',.897,.191)]:
        box(head,k,a@V((.752,0,z)),(.124,.435,h),a,.021)
    if i%2==0:
        box(head,'ouro',a@V((.807,0,1.122)),(.158,.304,.47 if i==0 else .367),a@pitch(-16),.028)
        box(head,'gema',a@V((.85,0,1.10)),(.164,.194,.214),a@pitch(-16),.038)
box(head,'vinho',(.856,0,.886),(.144,.421,.324),b=.037)
box(head,'rubi',(.945,0,.896),(.117,.346,.278),b=.05)
for s in [-1,1]:
    l='E' if s>0 else 'D'
    u=joint('Braco'+l,body,(0,1.36*s,3.09),'Braços')
    f=joint('Antebraco'+l,u,(0,1.36*s,2.09),'Braços')
    h=joint('Punho'+l,f,(0,1.36*s,1.09),'Mãos',-Z*.52)
    sculpt(u,['castanho','pelo','pelo'],[(-1.19,0,0,.462,.443),(-.45,0,0,.631,.612),(.23,0,0,.59,.574),(.51,0,0,.311,.254)],10,.048)
    sculpt(u,['crina','castanho','crina','ruivo'],[(-.35,0,0,.68,.663),(.13,0,0,.69,.651),(.472,0,0,.486,.375),(.584,0,-s*.15,.24,.214)],10,.079)
    sculpt(f,['pelo','pelo','castanho'],[(-1.056,0,0,.526,.53),(-.568,0,0,.623,.613),(-.03,0,0,.537,.5),(.234,0,0,.371,.35)],10,.044)
    block(h,'tan',(0,0,-.168),(.805,.914,.536),b=.077)
    for i in range(4):
        y=s*(i-1.5)*.206
        n=joint('Dedo'+l+str(i),h,(.249,1.36*s+y,.88),'Mãos',-Z*.36)
        box(n,'pele',(-.046,0,-.15),(.394,.204,.476),b=.034)
        tip=joint('Falange'+l+str(i),n,(.203,1.36*s+y,.596),'Mãos',-X*.31)
        box(tip,'tan',(-.224,0,0),(.299,.204,.204),b=.034)
    box(h,'pele',(.077,-s*.425,-.237),(.493,.262,.311),pitch(-31),.049)
    a=joint('Coxa'+l,hip,(0,.47*s,1.34),'Pernas',-Z*.73)
    b=joint('Canela'+l,a,(0,.47*s,.61),'Pernas',-Z*.73)
    p=joint('Pe'+l,b,(0,.47*s,-.12),'Pernas',X*.45)
    block(a,'castanho',(0,0,-.355),(.818,.799,1.041),b=.095)
    block(b,'pelo',(0,0,-.306),(.672,.66,.878),b=.086)
    block(p,'tan',(.104,0,-.046),(.97,.818,.327),b=.048)
    for j in range(4):box(p,'pele',(.49,(j-1.5)*.199,-.07),(.421,.198,.281),b=.034)
def setup():
    global rig,rest,local
    arm=bpy.data.armatures.new('Esqueleto • Rei Gorila')
    rig=bpy.data.objects.new('Rei Gorila',arm)
    sc.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for n,(parent,a,b) in bones.items():
        eb=arm.edit_bones.new(n)
        eb.head=a;eb.tail=b
        if parent:
            eb.parent=arm.edit_bones[parent]
            eb.use_connect=False
    bpy.ops.object.mode_set(mode='OBJECT')
    arm.display_type='STICK'
    rest={b.name:b.matrix_local.copy() for b in arm.bones}
    local={n:(rest[p].inverted()@rest[n] if p else rest[n]) for n,(p,_,_) in bones.items()}
    collections={}
    for n in bones:
        key='Efeitos' if n in fx else next((k for k,g in groups.items() if n in g),'Base')
        if key not in collections:collections[key]=arm.collections.new(key)
        collections[key].assign(arm.bones[n])
    if 'Efeitos' in collections:collections['Efeitos'].is_visible=False
    for title,g in groups.items():mesh(title,g)
    for code in 'IRPT':mesh('Efeito '+code,[n for n in fx if n.startswith(code+'_')])
    rig.animation_data_create()
fx=[]

rand=random.Random(914)
def effect(n):
    bone(n,root,O,Y*.13)
    fx.append(n)
    return n
def ring(n,k,r,w,vertical=False):
    for i in range(24):
        a=360*i/24
        q=roll(a)@pitch(90) if vertical else yaw(a)
        box(n,k,q@X*r,(w,r*.27,w),q,.003)
def stone(n,c=1,colors=['granito','barro','pedra']):
    sculpt(n,colors,[(z*c,0,0,a*c,a*c) for z,a in [(-.81,.44),(-.29,.93),(.39,.86),(.87,.41)]],8,.18)
stone(effect('R_Rocha'))
for i in range(12):
    stone(effect('I_Po'+str(i)),.27,['po','po','pele'])
    box(effect('I_Risco'+str(i)),'faisca',O,(1,.027,.037),b=.004)
    stone(effect('T_Pedra'+str(i)),.31)
    box(effect('P_Risco'+str(i)),'faisca',O,(.042,.036,1),b=.004)
for i in range(8):
    stone(effect('R_Lasca'+str(i)),.16)
    box(effect('R_Arco'+str(i)),'faisca',O,(1,.048,.063),b=.01)
ring(effect('P_Alvo'),'faisca',1,.044)
for i in range(4):
    for sign in [-1,1]:
        rod('P_Alvo','sol',yaw(i*90)@X*.78,yaw(i*90)@V((1,sign*.12,0)),.045,.025,.003)
ring(effect('P_Onda'),'sol',1,.04)
ring(effect('T_Onda'),'faisca',1,.035)
ring(effect('T_Eco'),'sol',1,.028)
n=effect('T_Fendas')
for j in range(10):
    a=yaw(36*j)
    pt=O
    for i in range(5):
        end=a@V((.9*(i+1),(-1)**i*rng.uniform(.08,.31),0))
        rod(n,'escuro',pt,end,.138-i*.018,.026,.001)
        pt=end
for s in [-1,1]:
    n=effect('T_Flash'+str(s))
    for i in range(11):
        q=yaw(33*i)@pitch(rand.uniform(3,47))
        box(n,'sol',q@X*.59,(1.14,.088,.057),q)
setup()
def sat(x):return max(0,min(1,x))
def ease(a,b,t):
    x=sat((t-a)/(b-a))
    return x*x*(3-2*x)
def pulse(t,a,b,c,d):return ease(a,b,t)*(1-ease(c,d,t))
def to(n,pt,q=I):
    D[n]=cf(pt,q)@M.Translation(-bones[n][1])
def show(n,pt,q=I,k=1.):
    v=(k,)*3 if isinstance(k,(float,int)) else k
    D[n]=M.LocRotScale(pt,q,tuple(max(.00001,a) for a in v))
# Os braços giram nos ombros. Os joelhos são resolvidos a partir dos pés.
def pose(key,t):
    global D
    D={root:M.Identity(4)}
    for n in fx:show(n,O,I,.00001)
    def e(a,b):return ease(a,b,t)
    def p(*args):return pulse(t,*args)
    run=prep=rise=air=slam=throw=load=travel=up=flight=stride=0
    breath=sin(2*pi*t/120) if key=='A' else 0
    if key=='I':
        prep=p(0,20,22,32)+.71*p(79,90,92,114)
        run=p(19,33,80,101)
        travel=8*sat((t-24)/60)
        stride=2*pi*(t-24)/24
        up=.146*run*abs(sin(stride))
    if key=='R':
        load=p(0,32,44,57)
        throw=p(41,59,81,119)
        prep=p(0,16,17,36)+.42*throw
    if key=='P':
        prep=p(0,22,23,32)+p(82,90,96,125)
        rise=p(18,38,71,89)
        flight=sat((t-32)/54)
        up=11*flight*(1-flight)
        air=p(32,47,69,86)
        travel=3.5*flight
    if key=='T':
        rise=p(2,41,55,68)
        slam=p(54,68,84,119)
        prep=.54*p(0,12,14,31)
    lean=6+29*run+16*prep+17*throw-15*load-12*rise+24*slam
    twist=run*12*sin(stride)+34*load-32*throw
    pos=V((travel-.24*prep,0,1.34+up-.294*prep-.467*slam+.079*rise+.038*breath))
    rot=yaw(twist)@pitch(-lean)
    to(hip,pos)
    to(flap,pos+V((.66,0,.08)),pitch(12+air*27-run*49+breath*3))
    to(body,pos,rot)
    hp=pos+rot@V((.65,0,2.02))
    hq=yaw(twist*.32)@pitch(-lean*.29+rise*8+3*breath)
    to(head,hp,hq)
    roar=max(run,rise,slam,throw)
    to(jaw,hp+hq@V((.30,0,-.276)),hq@pitch(7-22*roar))
    for s in [-1,1]:
        l='E' if s>0 else 'D'
        ankle=V((travel+run*s*.78*cos(stride)+.33*air,.999*s-.32*s*air,.212+up+.44*air+run*.34*max(0,-s*sin(stride))))
        thigh=pos+V((0,.47*s,0))
        d=ankle-thigh
        pole=V((.91,s*.64,0))
        pole=(pole-d*pole.dot(d)/d.length_squared).normalized()
        knee=thigh+d*.5+pole*sqrt(max(0,.776**2-d.length_squared*.25))
        to('Coxa'+l,thigh,(-Z).rotation_difference(knee-thigh))
        to('Canela'+l,knee,(-Z).rotation_difference(ankle-knee))
        to('Pe'+l,ankle,yaw(12*s)@pitch(21*air))
        sh=pos+rot@V((0,s*1.36,1.75))
        swing=run*s*sin(stride)
        a=-13+breath*2+125*rise-17*prep+58*swing+23*slam
        b=31+breath*3+116*rise+11*prep+52*swing
        spread=27+rise*10
        if s==1:
            a+=160*load+108*throw
            b+=147*load+74*throw
            spread+=12*load-14*throw
        else:
            a+=41*load-21*throw
            b+=30*load+23*throw
        qa=pitch(a)@roll(s*spread)
        qb=pitch(b)@roll(-s*(9+4*rise))
        elbow=sh-qa@Z
        wrist=elbow-qb@Z
        if slam:
            target=V((1.84,1.55*s,.598))
            wrist=wrist.lerp(target,slam)
            d=wrist-sh
            pole=V((-.48,s,0))
            pole=(pole-d*pole.dot(d)/d.length_squared).normalized()
            elbow=sh+d*.5+pole*sqrt(max(0,1-d.length_squared*.25))
            qa=(-Z).rotation_difference(elbow-sh)
            qb=(-Z).rotation_difference(wrist-elbow)
        to('Braco'+l,sh,qa)
        to('Antebraco'+l,elbow,qb)
        hand=qb.slerp(I,slam)
        to('Punho'+l,wrist,hand)
        for j in range(4):
            openhand=p(55,62,83,110) if s==1 else 0
            if key!='R':openhand=0
            knuckle=wrist+hand@V((.249,s*(j-1.5)*.206,-.21))
            finger=hand@roll(s*(j-1.5)*23*openhand)@pitch(openhand*(23-j*9))
            to('Dedo'+l+str(j),knuckle,finger)
            to('Falange'+l+str(j),knuckle+finger@V((-.046,0,-.284)),finger@pitch(-90*openhand))
        if key=='R' and s==1:
            if t<=57:
                pt=wrist+hand@V((.21,0,-1.135))
                if t==57:pose.release=pt.copy()
            else:
                u=sat((t-57)/41)
                pt=pose.release.lerp(V((10,0,.84)),u)+Z*(5.2*u*(1-u))
                for i in range(8):
                    v=u-i*.032
                    if v>0 and t<105:
                        vec=V((10,0,.84))-pose.release+Z*(5.2-10.4*v)
                        mid=pose.release.lerp(V((10,0,.84)),v)+Z*(5.2*v*(1-v))
                        show('R_Arco'+str(i),mid,X.rotation_difference(vec.normalized()),(.39,p(57,62,96,105),p(57,62,96,105)))
                        show('R_Lasca'+str(i),mid+V((0,cos(i*4),sin(i*4)))*.53,yaw(t*6),p(57,67,97,108))
            show('R_Rocha',pt,roll(t*4)@pitch(t*3),.89*p(8,22,98,111))
    if key=='I':
        for i in range(12):
            u=((t+i*7)%25)/25
            show('I_Po'+str(i),V((travel-u*4,(-1)**i*(.5+u),.18+u*.69)),yaw(i*75),run*sin(pi*u)*1.56)
            show('I_Risco'+str(i),V((travel-1-u*2,(-1)**i*1.13,1+i*.225)),I,(run*3*sin(pi*u),run,run))
    if key=='P':
        show('P_Alvo',V((3.5,0,.049)),I,1.91*p(0,17,84,89))
        if 86<t<111:show('P_Onda',V((3.5,0,.076)),I,(4*e(86,111),4*e(86,111),3*p(86,89,98,111)))
        for i in range(12):
            show('P_Risco'+str(i),V((travel+cos(i*2.62)*1.28,sin(i*2.62)*2.38,up+.47+(t+i*4)%18/9)),I,(air,air,air*1.57))
    if key=='T':
        for i in range(12):
            u=sat((t-68-i%4)/36)
            show('T_Pedra'+str(i),yaw(i*30)@X*(1.9+3.1*u)+V((1.39,0,(3+i%5)*u*(1-u)+.14)),pitch(i*46+t*7),p(68,74,91,105))
        for s in [-1,1]:show('T_Flash'+str(s),V((1.84,1.55*s,.06)),I,p(67,71,75,86))
        for n,i in [('T_Onda',0),('T_Eco',7)]:
            r=5.42*ease(67+i,96+i,t)
            if t<96+i:show(n,V((1.55,0,.07)),I,(r,r,3.4*p(67+i,72+i,87+i,96+i)))
        show('T_Fendas',V((1.55,0,.023)),I,p(67,79,94,118))
clips=[('A_Repouso',120),('I_Investida',114),('R_Lancamento_de_Rocha',126),('P_Pulo',132),('T_Terremoto',128)]
actions=[]
for name,last in clips:
    key=name[0]
    ac=bpy.data.actions.new(name)
    ac.use_fake_user=True
    rig.animation_data.action=ac
    previous={}
    poses=[]
    for t in range(last+1):
        try:pose(key,t)
        except Exception:
            print(name,t,flush=True)
            raise
        poses.append(D)
    # Não interpolar o efeito entre o centro do corpo e o ponto de disparo.
    for n in fx:
        if not n.startswith(key+'_'):continue
        for i,posemap in enumerate(poses):
            if max(posemap[n].to_scale())>.0001:continue
            for j in (i-1,i+1):
                if 0<=j<len(poses) and max(poses[j][n].to_scale())>.0001:
                    pos,rot,_=poses[j][n].decompose()
                    posemap[n]=M.LocRotScale(pos,rot,(.00001,)*3)
                    break
    for t,D in enumerate(poses):
        for n,(parent,_,_) in bones.items():
            if not parent:continue
            ob=rig.pose.bones[n]
            transform=rest[n].inverted()@D[parent].inverted()@D[n]@rest[n]
            pos,qu,sz=transform.decompose()
            if n in previous and qu.dot(previous[n])<0:qu.negate()
            previous[n]=qu.copy()
            ob.location=pos
            ob.rotation_quaternion=qu
            ob.scale=sz
            if n not in fx or n.startswith(key+'_') or t in (0,last):
                for prop in ['location','rotation_quaternion']+(['scale'] if n in fx else []):
                    ob.keyframe_insert(prop,frame=t+1,group=n)
    slot=rig.animation_data.action_slot
    for fc in ac.layers[0].strips[0].channelbag(slot).fcurves:
        for k in fc.keyframe_points:k.interpolation='LINEAR'
    actions.append((ac,slot,last))
    rig.animation_data.action=None
    print('Clipe',name,last,flush=True)
# Linha do tempo de apresentação. Cada tira usa apenas os quadros da própria ação.
at=1
for ac,slot,last in actions:
    tr=rig.animation_data.nla_tracks.new()
    tr.name=ac.name
    st=tr.strips.new(ac.name,at,ac)
    st.action_slot=slot
    st.extrapolation='NOTHING'
    sc.timeline_markers.new(ac.name,frame=at)
    at+=last+1
sc.frame_end=at-1
sc.frame_set(1)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.overlay.show_overlays=False
        sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True
        r=sp.region_3d
        r.view_distance=10.4
        r.view_rotation=yaw(59)@roll(79)
        r.view_location=V((1.9,0,3.4))
        r.view_perspective='ORTHO'
bpy.context.view_layer.objects.active=rig
bpy.ops.wm.save_as_mainfile(filepath=str(out/(asset+'.blend')),compress=True)
for tr in rig.animation_data.nla_tracks:tr.mute=True
rig.animation_data.action=actions[0][0]
sc.frame_set(1)
bpy.ops.export_scene.gltf(filepath=str(out/(asset+'.glb')),export_format='GLB',export_animations=True,
    export_animation_mode='ACTIONS',export_force_sampling=True,export_frame_range=False,export_skins=True,
    export_anim_slide_to_zero=True,export_yup=True,export_apply=False,export_rest_position_armature=False)
print('Concluído',len(bones),'ossos')

