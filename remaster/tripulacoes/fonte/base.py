"""Gerador de arte voxel para Blender 5.2. Execute em segundo plano."""
# A geração substitui os arquivos .blend e .glb deste lote. Guarde as edições manuais à parte.
import bpy, bmesh, sys, math, random
from mathutils import Vector,Quaternion
from pathlib import Path
from math import sin,cos,pi
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
colors={
 'Ferro':'90909f','Reflexo':'bcbccb','Aço':'7c7c8c','Grafite':'44424b','Aro':'504e57','Noite':'23212a','Sombra':'100f15',
 'Ouro':'e9a644','Latão':'bc7625','Trigo':'ffcc69','Nogueira':'844529','Mel':'a85a2e','Terra':'663520','Couro':'522d20','Escuro':'42261b',
 'Cerejeira':'774122','Cedro':'99552e','Carvalho':'8b4929','Mogno':'60331e','Breu':'321d15','Pinho':'c8894a','Teca':'b47339','Corda':'ce9455','Fibra':'edbc79',
 'Lona':'ffe4b5','Costura':'edca91','Carmim':'bc2724','Rubro':'d5372e','Luz':'ffd58d','Carvão':'292628','Vão':'1e1311'}
# A chave combina cor e variação de tom. Faces com o mesmo acabamento reutilizam o material.
def material(k,shade=0):
    key=(k,shade)
    if key in mats:return mats[key]
    m=bpy.data.materials.new(k+('' if not shade else ' %+.1f'%shade))
    m.use_nodes=True
    metal=k in ['Ferro','Reflexo','Aço','Grafite','Aro','Noite','Ouro','Latão','Trigo']
    col=tuple(min(1,((v/255+.055)/1.055)**2.4*(1+.133*shade)) for v in bytes.fromhex(colors[k]))+(1,)
    m.diffuse_color=col
    bs=next(node for node in m.node_tree.nodes if node.type=='BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value=col
    bs.inputs['Roughness'].default_value=.37 if metal else .73
    bs.inputs['Metallic'].default_value=.48 if metal else 0
    bs.inputs['Specular IOR Level'].default_value=.38 if metal else .22
    if k=='Luz':
        bs.inputs['Emission Color'].default_value=col
        bs.inputs['Emission Strength'].default_value=1.65
    mats[key]=m
    return m

# Cada arquivo começa em uma cena vazia. A semente fixa torna a variação de tons reproduzível.
def begin(n,unit):
    global mats,org,scale,name,rnd,col
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    name=n
    scale=unit
    org={None:Vector()}
    mats={}
    col=bpy.context.scene.collection
    rnd=random.Random(413)
    return group(None,n)
# As origens em org usam as unidades do desenho. A escala entra uma vez, na posição relativa ao pai.
def obj(p,n,c,data=None):
    o=bpy.data.objects.new(n,data)
    col.objects.link(o)
    o.parent=p
    org[o]=c
    o.location=(c-org[p])*scale
    if data is None:
        o.empty_display_size=scale*.5
        o.empty_display_type='PLAIN_AXES'
    return o
# O objeto vazio define um pivô comum às peças que receber.
def group(p,n,c=(0,0,0)):return obj(p,n,Vector(c))
# Os pontos chegam em coordenadas do modelo e passam a ser relativos ao centro da peça.
def part(p,n,k,points,faces,b=.035):
    m=bpy.data.meshes.new(n)
    ctr=sum(map(Vector,points),Vector())/len(points)
    m.from_pydata([(Vector(q)-ctr)*scale for q in points],[],faces)
    assert not m.validate(),n
    bm=bmesh.new()
    bm.from_mesh(m)
    # Interrompa a geração se houver bordas abertas ou volume orientado inválido.
    # A validação ocorre antes de aplicar o chanfro.
    assert all(e.is_manifold for e in bm.edges),n
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    assert bm.calc_volume(signed=True)>0,n
    bm.to_mesh(m)
    bm.free()
    m.update()
    o=obj(p,n,ctr,m)
    m.materials.append(material(k))
    if b:
        mod=o.modifiers.new('Chanfro','BEVEL')
        mod.width=b*scale
        mod.segments=1 if small else 2
        mod.limit_method='ANGLE'
        mod.angle_limit=.24
        mod.harden_normals=True
    return o
# Cada seção deve manter a quantidade e a ordem dos pontos para ligar as faces sem torção.
def loft(p,n,k,rows,b=.035):
    w=len(rows[0]);end=w*(len(rows)-1)
    faces=[list(range(w)),list(range(end,end+w))]
    for i in range(0,end,w):
        for j in range(w):
            a=i+j;d=i+(j+1)%w
            faces.append((a,d,d+w,a+w))
    return part(p,n,k,sum(rows,[]),faces,b)
# Repete o contorno XZ dos dois lados de y para dar profundidade ao desenho.
def poly(p,n,k,coords,y,d,b=.035):
    return loft(p,n,k,[[(x,v,z) for x,z in coords] for v in (y-d/2,y+d/2)],b)
# A posição é o centro. Largura, profundidade e altura seguem X, Y e Z.
def box(p,n,k,x,y,z,w,d,h,b=.035):
    assert min(w,h,d)>0,n
    return poly(p,n,k,[(x+i*w/2,z+j*h/2) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],y,d,b)
# As meias dimensões a e h delimitam um retângulo com os cantos recuados em c.
def profile(a,h,c):
    return [(-a+c,-h),(a-c,-h),(a,-h+c),(a,h-c),(a-c,h),(-a+c,h),(-a,h-c),(-a,-h+c)]
# O centro e a distância ajustam a vista inicial do Blender, sem deslocar o modelo.
def save(distance,center,angle=0,elev=0):
    for a in bpy.context.screen.areas:
        if a.type=='VIEW_3D':
            sp=a.spaces.active
            sp.shading.type='SOLID'
            sp.shading.color_type='MATERIAL'
            sp.shading.show_cavity=True
            sp.overlay.show_overlays=False
            r=sp.region_3d
            r.view_distance=distance*scale
            r.view_location=Vector(center)*scale
            r.view_rotation=Quaternion((0,0,1),math.radians(angle))@Quaternion((1,0,0),math.radians(90-elev))
            r.view_perspective='ORTHO'
    bpy.context.view_layer.update()
    # O Blender guarda os modificadores editáveis. A exportação incorpora o acabamento à malha.
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_apply=True,export_animations=False)
small=True
colors.update({
 'Pele':'ffbb88','Pêssego':'ffc291','Sombra pele':'d2835c','Ruga':'b66d4a','Sarda':'d57955','Bochecha':'ff8d78',
 'Creme':'ffefce','Baunilha':'f6dfb7','Marfim':'fff2d4','Bege':'d4b78c','Lábio':'af5652','Boca':'783738',
 'Branco':'fff9ed','Tinta':'211619','Pupila':'180f10','Brilho':'ffffff','Cacau':'49281e','Café':'3d2018','Canela':'583124',
 'Cobre':'ca500c','Ruivo':'df6518','Laranja':'ed761e','Ferrugem':'9b3e13','Fogo':'b34812','Sobrancelha':'984420',
 'Ocre':'a57722','Loiro':'ffdf61','Sol':'ffe775','Palha':'f3cc4b','Sombra ouro':'c49129','Avelã':'78542b',
 'Granada':'a42234','Cereja':'c93644','Coral':'df5052','Verde':'63602f','Oliva':'504c27','Musgo':'43401e',
 'Prata':'ad9e87','Azul':'56628b','Índigo':'424c73','Ardósia':'646f96','Violeta':'b793c7','Lilás':'c6a3d8',
 'Alfazema':'af85c1','Ameixa':'51215f','Orquídea':'652c77','Pesponto':'905ca0','Sapato':'311f32','Sola':'261b29',
 'Sola marrom':'492d23','Bota':'71432b','Caramelo':'ae7247','Fivela':'d3a459'})
sides=[(-1,'R'),(1,'L')]
# A linha solo coincide com o chão comum. A coordenada v cresce para baixo na imagem.
def g(p,n,x,v,y=0):return group(p,n,(x,y,solo-v))
# Caixa centrada na linha v do desenho, com profundidade ao longo de Y.
def B(p,n,k,x,v,y,w,h,d,b=1.5):return box(p,n,k,x,y,solo-v,w,d,h,b)
# O sinal s espelha o contorno. O deslocamento de meia profundidade mantém a face frontal em y.
def P(p,n,k,pts,y,d,s=1,b=1.2):
    return poly(p,n,k,[(s*x,solo-v) for x,v in pts],y+d*.5,d,b)
# Cada linha descreve posição e dimensões de uma seção horizontal de oito pontos.
def form(p,n,k,rows,b=1.8):
    return loft(p,n,k,[[(x+u,y+w,solo-v) for u,w in profile(a/2,d/2,c)] for v,x,y,a,d,c in rows],b)
# A direção entre os vizinhos orienta a largura do traço, inclusive nas curvas do sorriso.
def line(p,n,k,pts,y,w=1.6,s=1):
    rows=[]
    for j,(x,v) in enumerate(pts):
        a,h=pts[max(0,j-1)];c,z=pts[min(len(pts)-1,j+1)]
        f=w*.5/math.hypot(c-a,z-h)
        rows.append([((x+(z-h)*f*i)*s,y+r,solo-v+(c-a)*f*i) for i,r in [(-1,0),(1,0),(1,2.7),(-1,2.7)]])
    return loft(p,n,k,rows,.23)
colors.update({
'Neve':'fff9f5','Mar':'314ca0','Tatuagem':'29469c','Tangerina':'ff8012','Abóbora':'e65a06','Mecha':'ff9826','Saia':'c75a0b','Relevo':'ffab28',
'Grama':'47963d','Folha':'59ae48','Broto':'68ba50','Floresta':'327436','Faixa':'54762b','Canelado':'345019','Preto':'222323','Dobra':'363931',
'Casaca':'ff6104','Forro':'a41013','Pano':'e11a27','Batom':'c00919','Nariz':'fa0817','Royal':'1b61b2','Azul luz':'2f82da','Água':'83ded3','Turquesa':'08947e','Limão':'abe352','Lenço':'8933ae','Feltro':'591976','Chapéu':'ff6500','Borda':'ffc62b','Bota preta':'35232b','Metal':'edac1e'})
def suit(p,n,k,rows,b=1.4):
    return form(p,n,k,[(v,0,0,w,d,c) for v,w,d,c in rows],b)
