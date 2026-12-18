"""Blender em segundo plano. Unidades de desenho em cm, +Z para cima e −Y para frente."""
import bpy,sys,math,random,json
from math import sin,cos,pi,sqrt,radians as rad
from mathutils import Vector as V,Quaternion as Q
from pathlib import Path
assert bpy.app.background
src=Path(__file__).resolve().parent
out=src.parent
filtro=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
filtro=[k for k in filtro if not k.endswith('.py')]
S=(-1,1)
preto='211d29'; tinta='15121c'; branco='fff6df'; neve='fffafa'; pele='ffb17c'; sombra='c16a48'; bronze='ba6141'
ouro='f7ad26'; luz='ffda6c'; latao='bd701f'; cobre='ae4a21'; prata='b5bbcf'; aco='6b6574'; ferro='494352'; chumbo='322d3b'
mar='233c77'; azul='315ca6'; ceu='74c7e8'; turq='179889'; folha='669133'; verde='385328'; lima='95b936'
vinho='831833'; rubi='bc2033'; vermelho='e13b28'; rosa='fc7886'; laranja='f28119'; creme='ffdb9e'; areia='d79957'
madeira='914524'; cedro='b75e2b'; pinho='d1803c'; couro='60311e'; cafe='3a211c'; sola='30202a'; uva='632e69'
def cor(k,f):
    return ''.join('%02x'%min(255,round(int(k[i:i+2],16)*f)) for i in (0,2,4))
def begin(lote,n,escala=1):
    global objs,root,rng,unit,path,paints
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    unit=.01*escala
    path=out/lote/n
    path.parent.mkdir(parents=True,exist_ok=True)
    objs={};paints={};rng=random.Random(711)
    root=bpy.data.objects.new(n,None)
    bpy.context.scene.collection.objects.link(root)
    group('Base')
def group(n,pivot=(0,0,0),pai=None):
    global current
    current=n
    if n not in objs:objs[n]=[V(pivot),pai,[],[],[]]
    return n
def mat(k):
    if k in paints:return paints[k]
    metal=k in [ouro,luz,latao,prata,aco,ferro,chumbo]
    m=bpy.data.materials.new(('Metal ' if metal else 'Pigmento ')+k)
    m.use_nodes=True
    c=tuple(((a/255+.055)/1.055)**2.4 for a in bytes.fromhex(k))+(1,)
    m.diffuse_color=c
    bs=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value=c
    bs.inputs['Roughness'].default_value=.35 if metal else .74
    bs.inputs['Metallic'].default_value=.52 if metal else 0
    if k in ('ffaf33','fff589'):
        bs.inputs['Emission Color'].default_value=c
        bs.inputs['Emission Strength'].default_value=2
    paints[k]=m
    return m
# Seções anti-horárias. Cada sólido é fechado, com faces internas independentes entre peças.
def loft(k,rows):
    p,_,vs,fs,ks=objs[current]
    n=len(rows[0]);i=len(vs)
    for row in rows:
        assert len(row)==n
        vs.extend([(V(v)-p)*unit for v in row])
    fs.append(tuple(range(i+n-1,i-1,-1)))
    for j in range(len(rows)-1):
        a=i+j*n
        for h in range(n):
            b=a+(h+1)%n
            fs.append((a+h,b,b+n,a+h+n))
    fs.append(tuple(range(len(vs)-n,len(vs))))
    ks.extend([k]*(len(fs)-len(ks)))
def corners(w,d,c=.14):
    a=w/2;b=d/2;c=min(w,d)*c
    return [(-a+c,-b),(a-c,-b),(a,-b+c),(a,b-c),(a-c,b),(-a+c,b),(-a,b-c),(-a,-b+c)]
def body(k,*rows,c=.14):
    loft(k,[[(x+i,y+j,z) for i,j in corners(w,d,c)] for z,x,y,w,d in rows])
def box(k,x,y,z,w,d,h,c=.10):
    assert min(w,d,h)>0
    body(k,(z-h/2,x,y,w,d),(z+h/2,x,y,w,d),c=c)
def line(k,a,b,w,d=None,end=1,n=0):
    a,b=V(a),V(b)
    assert (a-b).length>0
    q=V((0,0,1)).rotation_difference((b-a).normalized())
    d=d or w
    pts=corners(w,d) if not n else [(w/2*cos(2*pi*i/n),d/2*sin(2*pi*i/n)) for i in range(n)]
    loft(k,[[v+q@V((x*r,y*r,0)) for x,y in pts] for v,r in [(a,1),(b,end)]])
def tube(k,a,b,w,end=1,n=10):line(k,a,b,w,None,end,n)
def ball(k,x,y,z,w,d=None,h=None,n=10):
    d=d or w;h=h or w
    loft(k,[[(x+.5*w*r*cos(i*2*pi/n),y+.5*d*r*sin(i*2*pi/n),z+.5*h*v) for i in range(n)] for v,r in [(-1,.42),(-.68,.82),(-.19,1),(.3,.98),(.75,.74),(1,.33)]])
def disc(k,x,y,z,w,d=2,n=12):tube(k,(x,y+d/2,z),(x,y-d/2,z),w,1,n)
def ring(k,x,y,z,r,w,flat=False,n=12,span=2*pi,start=0):
    def pt(a):
        u,v=r*cos(a),r*sin(a)
        return (x+u,y+v,z) if flat else (x+u,y,z+v)
    for j in range(n):tube(k,pt(start+j*span/n),pt(start+(j+1)*span/n),w,1,6)
def chain(k,pts,w,end=1):
    for a,b in zip(pts,pts[1:]):line(k,a,b,w,end=end)
def plaque(k,y,d,pts):
    # Polígono frontal extrudado, útil em brasões, cabelos e tecido recortado.
    if sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(pts,pts[1:]+pts[:1]))<0:pts=pts[::-1]
    loft(k,[[(x,t,z) for x,z in pts] for t in (y+d/2,y-d/2)])
def save(angle=20,elev=10,rig=None):
    nodes={}
    for n,(p,pai,vs,fs,ks) in objs.items():
        if not vs and not any(a[1]==n for a in objs.values()):continue
        m=None
        if vs:
            m=bpy.data.meshes.new(n)
            m.from_pydata(vs,[],fs)
            assert not m.validate(),(path,n)
            lut={k:j for j,k in enumerate(dict.fromkeys(ks))}
            for k in lut:m.materials.append(mat(k))
            m.polygons.foreach_set('material_index',[lut[k] for k in ks])
            m.update()
        o=bpy.data.objects.new(n,m);nodes[n]=o
        bpy.context.scene.collection.objects.link(o)
        o.parent=nodes[pai] if pai else root
        o.location=(p-(objs[pai][0] if pai else V()))*unit
    bpy.context.view_layer.update()
    if rig:
        for n,o in nodes.items():
            name=objs[n][1] or n
            p=o.matrix_world.copy()
            if name=="Weapon_R":p=__import__("mathutils").Matrix.Translation(rig.data.bones[name].head_local)
            o.parent=rig; o.parent_type='BONE';o.parent_bone=name
            bpy.context.view_layer.update();o.matrix_world=p
        bpy.context.view_layer.update()
        return nodes
    pts=[o.matrix_world@V(c) for o in nodes.values() if o.type=='MESH' for c in o.bound_box]
    lo,hi=[V([func(d) for d in zip(*pts)]) for func in (min,max)]
    assert lo.z>-.025,(path,lo)
    for a in bpy.context.screen.areas:
        if a.type!='VIEW_3D':continue
        sp=a.spaces.active
        sp.shading.color_type='MATERIAL';sp.shading.show_cavity=True
        sp.overlay.show_overlays=False
        v=sp.region_3d
        v.view_distance=max(hi-lo)*1.38;v.view_location=(hi+lo)/2
        v.view_rotation=Q((0,0,1),rad(angle))@Q((1,0,0),rad(90-elev))
        v.view_perspective='ORTHO'
    bpy.ops.wm.save_as_mainfile(filepath=str(path)+'.blend',compress=True)
    bpy.ops.export_scene.gltf(filepath=str(path)+'.glb',export_format='GLB',export_animations=False)
    print('EXPORTADO',path,flush=True)
