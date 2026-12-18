"""Materiais, malhas e animação de objetos das demonstrações."""
demo=bpy.data.collections.new('Treino e efeitos')
s.collection.children.link(demo)
def material(n,hexcode,glow=0):
    m=bpy.data.materials.new(n)
    m.use_nodes=True
    col=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(hexcode))+(1,)
    m.use_backface_culling=False
    m.diffuse_color=col
    sh=next(node for node in m.node_tree.nodes if node.type=='BSDF_PRINCIPLED')
    sh.inputs['Base Color'].default_value=col
    sh.inputs['Emission Color'].default_value=col
    sh.inputs['Emission Strength'].default_value=glow
    return m
aqua=material('Turquesa','03e9e1',2.6)
white=material('Centro do corte','daffff',3)
blue=material('Rastro','087ba5',1.2)
wood=material('Madeira','ad6a3c')
dark=material('Couro','5c3425')
cap=material('Latão velho','e79e55')
floor=material('Tablado','243748')
grid=material('Juntas','456277')
def mesh(n,m,vs,fs,parent=None):
    data=bpy.data.meshes.new(n)
    data.from_pydata(vs,[],fs)
    assert not data.validate(),n
    data.materials.append(m)
    o=bpy.data.objects.new(n,data);demo.objects.link(o);o.parent=parent
    return o
def empty(n):
    o=bpy.data.objects.new(n,None);demo.objects.link(o);return o
def cube(n,m,p,size,parent=None):
    vs=[V([size[j]*((i>>j&1)-.5) for j in range(3)]) for i in range(8)]
    o=mesh(n,m,vs,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],parent)
    o.location=p
    return o
def key(o,f,p=None,rot=None,k=None):
    if p is not None:o.location=p;o.keyframe_insert('location',frame=f)
    if rot is not None:o.rotation_euler=rot;o.keyframe_insert('rotation_euler',frame=f)
    if k is not None:o.scale=(k,)*3;o.keyframe_insert('scale',frame=f)
def visible(o,a,b,scale=1):
    for f,k in [(a-1,0),(a,scale),(b,scale),(b+1,0)]:key(o,f,k=k)
def ribbon(n,m,rows,parent=None):
    vs=[pt for row in rows for pt in row]
    faces=[]
    for j in range(0,len(vs)-2,2):
        faces.append((j,j+1,j+3,j+2))
    return mesh(n,m,vs,faces,parent)
def arc(n,parent,rad,w,v):
    samples=[]
    for i in range(49):
        a=2*pi*i/48
        u=V((cos(a),sin(a),0))
        samples.append((u*rad+Z*v,u*(rad+w)+Z*v))
    return ribbon(n,aqua,samples,parent)
# Pista, alvos e impactos para os treinos de tiro e machado.
def treino(dist):
    cube('Pista',floor,(0,-dist/2,-.057),(6,dist+4,.1))
    for j in range(-3,int(2*dist)+4):cube('Graduação',grid,(0,-.5*j,-.004),(6,.009,.003))
def alvo(n,p):
    o=empty(n);o.location=p
    cube('Base',dark,(0,0,.034),(.36,.45,.068),o)
    cube('Eixo',wood,(0,0,.45),(.125,.125,.85),o)
    cube('Boneco',dark,(0,0,.88),(.45,.23,.58),o)
    cube('Cabeça',wood,(0,0,1.34),(.31,.28,.31),o)
    cube('Ombros',dark,(0,0,1.06),(.67,.25,.14),o)
    for i in (-1,1):cube('Marca',white,(-.234,0,.91),(.025,.045,.31),o).rotation_euler.x=i*.8
    return o
def choque(o,t,p,k=1,col=None):
    p=V(p)
    for j,a,h in [(-1,0,0),(3,.54,.15),(6,.24,.06),(10,0,0)]:
        key(o,t+j,p+Z*h*k,(a*k,0,0))
    for j in range(15):
        v=V((.4*sin(j*1.7),sin(2.4*j),cos(2.4*j)))
        ob=cube('Faísca',white if j%3==0 else col or aqua,p,(.035,.035,.21))
        ob.rotation_euler=v.to_track_quat('Z','Y').to_euler()
        for dt,d,r in [(-1,.08,0),(1,.22,1),(4,.59,.56),(8,.91,0)]:
            key(ob,t+dt,p+Z*.97+v*d*k,k=r*k)
def fita(n,col,pts,w,a,b,pai=None):
    o=ribbon(n,col,[(V(p),V(p)+Z*(w*(.02+sin(pi*j/(len(pts)-1))))) for j,p in enumerate(pts)],pai)
    visible(o,a,b);return o
def tela(d,n):
    for a in bpy.context.screen.areas:
        if a.type!='VIEW_3D':continue
        sp=a.spaces.active;sp.shading.type='SOLID';sp.shading.color_type='MATERIAL'
        sp.overlay.show_overlays=False
        v=sp.region_3d;v.view_perspective='ORTHO';v.view_rotation=yaw(-72)@lean(71)
        v.view_location=(0,-d/2,d*.26);v.view_distance=d*1.54
    s.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(n+'.blend')),compress=True)
