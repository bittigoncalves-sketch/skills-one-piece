"""Gerador de arte voxel para Blender 5.2. Execute em segundo plano."""
# Guia do lote em remaster/comentarios/going_merry.md.
# A geração substitui os arquivos .blend e .glb deste lote. Guarde as edições manuais à parte.
import bpy, bmesh, sys, json, math, struct, random
from mathutils import Vector,Quaternion
from pathlib import Path
from math import sin,cos,pi
assert bpy.app.background
out=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
colors={
 'Marfim':'fff6e3','Folha':'387630','Lima':'79af2d','Tangerina':'ff8814','Anil':'276ba4','Preto':'201d25',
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
    bs=next(a for a in m.node_tree.nodes if a.type=='BSDF_PRINCIPLED')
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
def part(p,n,k,points,faces,b=.035,grain=False):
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
    # Os tons são atribuídos às faces e dispensam uma imagem de textura externa.
    if grain:
        for v in (-1,1,-2,2):m.materials.append(material(k,v))
        for f in m.polygons:f.material_index=rnd.choice([0,0,0,0,1,2,1,2,3,4])
    if b:
        mod=o.modifiers.new('Chanfro','BEVEL')
        mod.width=b*scale
        mod.segments=1 if small else 2
        mod.limit_method='ANGLE'
        mod.angle_limit=.24
        mod.harden_normals=True
    return o
# Cada seção deve manter a quantidade e a ordem dos pontos para ligar as faces sem torção.
def loft(p,n,k,rows,b=.035,grain=False):
    w=len(rows[0]);end=w*(len(rows)-1)
    faces=[list(range(w)),list(range(end,end+w))]
    for i in range(0,end,w):
        for j in range(w):
            a=i+j;d=i+(j+1)%w
            faces.append((a,d,d+w,a+w))
    return part(p,n,k,sum(rows,[]),faces,b,grain)
# Repete o contorno XZ dos dois lados de y para dar profundidade ao desenho.
def poly(p,n,k,coords,y,d,b=.035,grain=False):
    return loft(p,n,k,[[(x,v,z) for x,z in coords] for v in (y-d/2,y+d/2)],b,grain)
# A posição é o centro. Largura, profundidade e altura seguem X, Y e Z.
def box(p,n,k,x,y,z,w,d,h,b=.035):
    assert min(w,h,d)>0,n
    return poly(p,n,k,[(x+i*w/2,z+j*h/2) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],y,d,b)
# As meias dimensões a e h delimitam um retângulo com os cantos recuados em c.
def profile(a,h,c):
    return [(-a+c,-h),(a-c,-h),(a,-h+c),(a,h-c),(a-c,h),(-a+c,h),(-a,h-c),(-a,-h+c)]
# O eixo Z local acompanha o segmento. A origem permanece no ponto médio.
def beam(p,n,k,a,b,w,d=None,bevel=.025):
    a,b=Vector(a),Vector(b)
    l=(b-a).length
    ob=box(p,n,k,*((a+b)/2),w,d or w,l,bevel)
    ob.rotation_mode='QUATERNION'
    ob.rotation_quaternion=(b-a).to_track_quat('Z','Y')
    return ob
# A grade cobre a união dos retângulos e permite variar o tom de cada célula.
def pixels(p,n,k,rects,y,depth,step=1,b=.037):
    cuts=[]
    for axis in range(2):
        edges=sorted({r[a] for r in rects for a in (axis,axis+2)})
        cuts.append([a+(z-a)*i/m for a,z in zip(edges,edges[1:]) for m in [max(1,round((z-a)/step))] for i in range(m)]+[edges[-1]])
    X,Z=cuts
    Y=[y-depth/2,y+depth/2]
    cells={(i,j) for i,x in enumerate(X[:-1]) for j,z in enumerate(Z[:-1]) if any(a<=x<c and h<=z<l for a,h,c,l in rects)}
    verts={};faces=[]
    # Células vizinhas reutilizam o mesmo índice de vértice na borda comum.
    def vertex(i,j,s):return verts.setdefault((X[i],Y[s],Z[j]),len(verts))
    for i,j in sorted(cells):
        corners=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
        for s in (0,1):faces.append([vertex(*q,s) for q in corners])
        for t,adj in enumerate([(i,j-1),(i+1,j),(i,j+1),(i-1,j)]):
            # Só o perímetro precisa de faces laterais. As divisões internas ficam abertas entre vizinhos.
            if adj in cells:continue
            a=corners[t];z=corners[(t+1)%4]
            faces.append([vertex(*a,0),vertex(*z,0),vertex(*z,1),vertex(*a,1)])
    return part(p,n,k,list(verts),faces,b,True)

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
root=begin('going_merry',.54)
# As próximas peças entram nesta coleção do Blender. A hierarquia exportada depende de obj.
def collection(n):
    global col
    col=bpy.data.collections.new(n)
    bpy.context.scene.collection.children.link(col)
# Atalho para repetir tábuas com o material antes das coordenadas.
def B(p,k,x,y,z,w,d,h,n='Tábua',b=.028):
    return box(p,n,k,x,y,z,w,d,h,b)
posts=set()
# O conjunto posts evita duplicar os balaústres nos encontros de dois trechos.
def rail(p,x0,y0,x1,y1,z,count,high=1.45,dual=False):
    for i in range(count+1):
        f=i/count
        key=(round(x0+(x1-x0)*f,3),round(y0+(y1-y0)*f,3),z)
        if key in posts: continue
        posts.add(key)
        B(p,'Marfim',key[0],key[1],z+high*.5,.42,.42,high+.16,'Balaústre')
    for v in ([.44,.92] if dual else [.77]):
        beam(p,'Corrimão','Marfim',(x0,y0,z+v*high),(x1,y1,z+v*high),.28,.28)
# Distribui os degraus entre os dois pisos e acompanha a inclinação com as longarinas.
def step(p,a,z,b,h,y,w,n):
    for i in range(n):
        B(p,'Teca',a+(i+.5)*(b-a)/n,y,z+(h-z)*(i+.5)/n,abs(b-a)/n+.055,w,(h-z)/n+.06,'Degrau')
    for i in (-1,1):
        beam(p,'Longarina','Carvalho',(a,y+i*(w-.34)/2,z-.06),(b,y+i*(w-.34)/2,h-.43),.31,.32)
# Varia as emendas internas, mantendo as extremidades do trecho nas posições recebidas.
def boards(p,k,x0,x1,y,z,depth,height,n='Prancha'):
    count=max(1,round((x1-x0)/5.65))
    a=x0
    for i in range(count):
        b=x1 if i==count-1 else x0+(x1-x0)*(i+1)/count+rnd.uniform(-.88,.88)
        B(p,rnd.choice(k),(a+b)/2,y,z,b-a,depth,height,n)
        a=b

ports=[-10.75,-5.25,.25,5.75]
# Perfil de cada fiada do casco, acima da quilha.
def hull(j):
    a=-14.2-.73*j
    b=14.6+.64*j
    w=min(5.61,2.9+.38*j)
    return [(a,1.05),(a+1.6,w*.43),(a+3.42,w*.64),(a+5.15,w*.83),(a+7,w),(b-5.1,w),(b-3.42,w*.88),(b-1.46,w*.78),(b,w*.54)]
# O sinal s escolhe o lado do casco. A lista de intervalos reserva as janelas nas fiadas centrais.
def wall(p,s,j):
    pts=hull(j);z=.4+.8*j
    woods=['Escuro','Mogno','Mogno'] if j<=2 else ['Carvalho','Cerejeira','Mogno','Cerejeira']
    if 7<=j<=9:woods=['Noite','Grafite']
    if j in (6,10):woods=['Marfim']
    for i,((a,w),(b,h)) in enumerate(zip(pts,pts[1:])):
        spans=[(a,b)]
        if i==4 and 7<=j<=9:
            spans=list(zip([a]+[x+1.06 for x in ports],[x-1.06 for x in ports]+[b]))
        for l,r in spans:
            boards(p,woods,l,r,s*(w-.27),z,.56,.8)
        if i!=4:
            B(p,rnd.choice(woods),b-.12,s*(w+h-.54)/2,z,.52,abs(h-w)+.55,.807,'Encaixe')
        if j<11 and (i!=4 or j<7):
            # Fechamento horizontal sob o próximo degrau.
            if i<4:
                B(p,'Mogno',(a+b)/2-.28,s*(w-.28),z+.387,b-a+1.03,1.35,.14,'Forro')
            elif i>4:
                B(p,'Mogno',(a+b)/2+.21,s*(w-.38),z+.387,b-a+.93,1.37,.14,'Forro')
            else:
                B(p,'Mogno',(a+b)/2,s*(w-.28),z+.387,b-a+.2,1.09,.14,'Forro')
    for x,w in (pts[0],pts[-1]):
        B(p,rnd.choice(woods),x,s*w*.5,z,.57,w,.8,'Fecho')
        if j<11:B(p,'Cerejeira',x+(-.38 if x<0 else .31),s*w*.5,z+.38,1.12,w+.38,.16,'Forro')
# Pisos em tábuas com recortes reais.
def deck(p,j,z,holes=(),exterior=False):
    pts=hull(j)
    for row in range(-8,8):
        y=(row+.5)*.692
        pairs=[(a[0],b[0]) for a,b in zip(pts,pts[1:]) if a[1]+.13>=abs(y)]
        if not pairs: continue
        spans=[(pairs[0][0],pairs[-1][1])]
        # Subtraia de cada fileira somente as aberturas que cruzam sua largura.
        for x0,x1,y0,y1 in holes:
            if y0<=y<=y1:
                spans=[v for a,b in spans for v in [(a,min(b,x0)),(max(a,x1),b)] if v[1]-v[0]>.1]
        for a,b in spans:
            boards(p,['Pinho','Teca','Pinho'] if exterior else ['Cedro','Carvalho'],a,b,y,z-.17,.692,.34,'Soalho')
collection('01 • Estrutura e pisos')
frame=group(root,'Estrutura')
B(frame,'Mogno',0,0,.15,28,5.72,.3,'Quilha')
deck(frame,1,1)
deck(frame,6,5.1,[(11.6,15.9,-2.76,0)])
deck(frame,11,9.8,[(-3.6,1.18,-2.07,2.07),(9.4,14,1.38,3.46)],True)
# Aros e ripas da escotilha.
gr=group(root,'Escotilha',(-1.21,0,9.8))
for s in (-1,1):
    B(gr,'Mogno',-1.21,s*2.15,9.88,5.16,.35,.34,'Moldura')
    B(gr,'Mogno',-1.21+s*2.42,0,9.894,.35,4.23,.34,'Moldura')
for i in range(-3,4):B(gr,'Carvalho',-1.21+i*.61,0,9.83,.16,4.21,.18,'Grade')
for i in range(-3,4):B(gr,'Carvalho',-1.21,i*.56,9.78,4.7,.15,.19,'Grade')
for x in [-11.6,-3.35,3.46,11.1]:
    r=1.1 if x< -10 else 1.81
    for y in [-r,r]:
        B(frame,'Cedro',x,y,3,.41,.41,4.06,'Coluna')
    B(frame,'Cerejeira',x,0,4.72,.52,4.22 if x< -10 else 6.88,.4,'Viga')
step(frame,11,1,15.35,5.1,-1.11,2.07,8)
step(frame,8.9,5.1,14,9.8,2.42,1.97,9)
for j in range(5):B(frame,'Cerejeira',13,0,5.55+j*.82,.37,3.25,.82,'Antepara')
for ix in range(4):B(frame,'Carvalho',12.78,-1.13+.48*ix,6.7,.18,.47,3.15,'Porta inferior')
B(frame,'Grafite',12.62,-.52,6.7,.2,.2,.22,'Puxador')
rudder=group(root,'Leme',(20,0,4))
B(rudder,'Carvalho',21.6,0,3.5,1.44,1,5.02,'Pá')
for v in [2.7,4.85]:B(rudder,'Mogno',18.47,0,v,6.27,.6,.65,'Travessa')
# Silhuetas ornamentais nas janelas inferiores.
def decoration(p,s,x):
    a=group(p,'Ornamento',(x,s*4.4,5.1))
    B(a,'Carvalho',x,s*4.2,5.75,1.56,2.65,.66,'Base')
    for dx in [-.79,.79]:
        for y in [3.45,4.94]:
            poly(a,'Roda','Couro',[(x+dx+.44*cos(i*pi/4),5.52+.44*sin(i*pi/4)) for i in range(8)],s*y,.38,.024)
            B(a,'Latão',x+dx,s*(y+.21),5.52,.27,.11,.27,'Tacha')
    B(a,'Mogno',x,s*4.3,6.15,1.39,1.86,.45,'Suporte')
    B(a,'Grafite',x,s*5.47,6.84,1.02,4.5,1.04,'Volume')
    B(a,'Aro',x,s*7.55,6.84,1.15,.43,1.18,'Aro')
    B(a,'Sombra',x,s*7.78,6.84,.59,.042,.61,'Detalhe',.01)
    for dx in [-1.12,1.12]:B(a,'Carvalho',x+dx,s*5.61,6.8,.28,.54,2.78,'Moldura')
    B(a,'Carvalho',x,s*5.61,5.51,2.54,.54,.35,'Moldura')
    B(a,'Teca',x,s*5.94,8.21,2.95,1.15,.31,'Cobertura')
    for dx in [-.96,.96]:B(a,'Pinho',x+dx,s*5.98,8.36,.32,1.25,.13,'Travessa')
for s in (-1,1):
    # O lado voltado para a câmera pode ser ocultado sem remover os pisos.
    collection('02 • Lateral removível' if s<0 else '03 • Lateral oposta')
    p=group(root,'Lateral removível' if s<0 else 'Lateral oposta')
    for j in range(12):wall(p,s,j)
    # Revestimento interno que acompanha a subida da proa.
    for j in range(11):
        a,w=hull(j)[0]
        B(p,'Mogno',a+2.68,s*.87,j*.8+.77,5.9,1.74,.18,'Forro interno')
    for x in ports:decoration(p,s,x)
    for (a,w),(b,h) in zip(hull(11),hull(11)[1:]):
        B(p,'Marfim',(a+b)/2,s*w,9.76,b-a+.06,.72,.46,'Borda')
        B(p,'Marfim',b,s*(w+h)/2,9.796,.68,abs(w-h)+.55,.46,'Borda')
    rail(p,-15.5,s*5.48,-9.3,s*5.48,9.95,3)
    rail(p,-6.6,s*5.48,1.6,s*5.48,9.95,4)
    rail(p,4,s*5.48,11.95,s*5.48,9.95,4)
    rail(p,-20.43,s*2.16,-15.5,s*5.48,9.95,3)
collection('04 • Carga e porão')
cargo=group(root,'Porão')
# O grupo de cada caixote mantém as ripas juntas ao reorganizar o porão.
def crate(x,y,z):
    g=group(cargo,'Caixote',(x,y,z))
    B(g,'Teca',x,y,z+.77,1.53,1.48,1.55,'Caixa')
    for s in (-1,1):
        B(g,'Pinho',x+s*.7,y-.76,z+.78,.14,.13,1.56,'Ripa')
        B(g,'Pinho',x,y-.76,z+.78+.71*s,1.53,.13,.15,'Ripa')
        beam(g,'Diagonal','Pinho',(x-.62*s,y-.82,z+.15),(x+.62*s,y-.82,z+1.4),.115,.115,.012)
for x in (-9.45,5.84,9.10):
    for dx in [-.8,.8]:crate(x+dx,-.51,1)
    crate(x,-.51,2.55)
for x in (-1.66,.62):
    g=group(cargo,'Barril',(x,-1.3,1))
    for k,z0,z1,w,l in [('Teca',1,2.09,.87,1.02),('Teca',2.09,3.2,1.02,.87),('Grafite',1.25,1.53,.979,1.01),('Grafite',2.67,2.94,1.01,.979)]:
        loft(g,'Aduelas' if k=='Teca' else 'Cinta',k,[[(x+r*cos(i*pi/8),-1.3+r*sin(i*pi/8),z) for i in range(16)] for z,r in [(z0,w),(z1,l)]],.022,True)
collection('05 • Cabine e popa')
cabin=group(root,'Cabine')
# Passagem lateral com a escada para a cobertura.
for k in range(10):
    B(cabin,'Teca' if k%3 else 'Pinho',17.36,-3.84+.85*k,15.19,8.7,.85,.38,'Terraço')
for z in [10.084,15.18]:
    for s in [-1,1]:B(cabin,'Cedro',17.29,s*4.33,z,9.16,.46,.61,'Cornija')
    B(cabin,'Cedro',21.68,0,z,.51,8.75,.6,'Cornija')
for j in range(7):
    B(cabin,'Carvalho',21.12,0,10.26+j*.73,.55,8.4,.735,'Parede de popa')
    B(cabin,'Cerejeira',13.45,0,10.26+j*.73,.55,8.4,.735,'Fachada')
for y in [-3.96,3.96]:
    for x in [13.41,21.14]:B(cabin,'Mogno',x,y,12.49,.7,.71,5.29,'Pilar')
    rail(cabin,13.17,y,21.55,y,15.42,4,1.41,True)
rail(cabin,21.55,-3.96,21.55,3.96,15.42,4,1.41,True)
rail(cabin,13.17,-.58,13.17,3.96,15.42,2,1.41,True)
rail(cabin,13.17,-3.96,13.17,-3.32,15.42,1,1.41,True)
step(cabin,8.86,9.8,13.18,15.4,-2.01,2.44,10)
for i in range(9):
    B(cabin,'Cerejeira',9.14+i*.43,-2.01,9.77+.257*(i+1),.45,2.16,.513*(i+1),'Junto à escada')
door=group(cabin,'Porta',(13.13,1.35,9.8))
for j in range(5):B(door,'Cerejeira',13.07,.34+j*.51,11.61,.27,.504,3.57,'Folha')
for y in [.02,2.69]:B(door,'Teca',12.89,y,11.73,.43,.32,3.83,'Batente')
B(door,'Teca',12.89,1.36,13.58,.45,3.07,.39,'Verga')
for z in [10.46,12.74]:B(door,'Grafite',12.86,2.32,z,.13,.64,.17,'Ferragem')
B(door,'Latão',12.74,.74,11.46,.26,.21,.28,'Puxador')
for s in (1,-1):
    if s==-1:
        # O corte lateral também oculta este grupo para revelar o interior da cabine.
        collection('06 • Cabine removível')
        win=group(cabin,'Cabine removível')
    else:win=group(cabin,'Parede interna')
    for j in range(7):B(win,'Carvalho' if j%3 else 'Cerejeira',17.25,s*4,10.26+j*.73,7.62,.44,.735,'Parede')
    for x in (15.52,18.94):
        for y in [s*4.24,s*3.76]:
            B(win,'Luz',x,y,12.55,1.74,.12,1.87,'Vidro')
            for i in [-1,0,1]:
                B(win,'Mogno',x+i*.85,y,12.55,.17 if i else .097,.25,2.06,'Caixilho')
                B(win,'Mogno',x,y,12.55+i*.937,1.82,.25,.17 if i else .097,'Caixilho')
# Alçapão elevado no terraço da cabine.
hatch=group(cabin,'Alçapão',(16.9,.4,15.4))
for i in range(5):B(hatch,'Cerejeira' if i%2 else 'Carvalho',16.9,.4+(i-2)*.47,15.48,2.94,.47,.18,'Prancha')
for s in [-1,1]:
    B(hatch,'Mogno',16.9+s*1.48,.4,15.59,.23,2.6,.28,'Moldura')
    B(hatch,'Mogno',16.9,.4+s*1.21,15.59,2.95,.22,.26,'Moldura')
    B(hatch,'Grafite',17.98,.4+s*.64,15.69,.69,.17,.12,'Ferragem')
B(hatch,'Grafite',15.93,.4,15.72,.22,.42,.22,'Puxador')
collection('07 • Mobiliário')
desk=group(cabin,'Mesa e lanterna')
for x in [15.59,18.86]:
    for y in [1.47,2.69]:B(desk,'Mogno',x,y,10.58,.29,.29,1.5,'Pé')
B(desk,'Cedro',17.21,2.08,11.38,4,1.73,.26,'Tampo')
B(desk,'Luz',17.22,2,12.04,.48,.51,1.03,'Lanterna')
for z in [11.55,12.57]:B(desk,'Grafite',17.22,2,z,.68,.63,.13,'Armação')
for dx in [-.26,.26]:B(desk,'Latão',17.22+dx,1.72,12.03,.075,.084,.99,'Montante',.01)
B(desk,'Cedro',19.93,1.13,10.37,1.23,1.16,1.1,'Banqueta')
B(desk,'Cerejeira',20.46,1.13,11.41,.18,1.16,1.31,'Encosto')
# Figura de proa. As duas volutas ficam fora das faces do carneiro.
collection('08 • Carneiro')
bow=group(root,'Carneiro')
for j in range(7):
    B(bow,'Marfim',-21.6-.42*j,0,9.8+j*.68,2.4,2.7,.86,'Pescoço')
for j,(w,d) in enumerate([(3.2,3.1),(4.6,4.3),(5.1,4.8),(4.6,4.25),(3.4,3.3)]):
    B(bow,'Marfim',-24.6,0,13.32+j*.81,w,d,.86,'Lã',.14)
B(bow,'Marfim',-26.95,0,14.24,2.85,3.5,2.36,'Focinho',.36)
B(bow,'Preto',-28.37,0,13.97,.15,2.56,.2,'Sorriso')
for s in [-1,1]:
    B(bow,'Preto',-26.1,s*2.25,15.13,.66,.39,.89,'Olho',.1)
    B(bow,'Marfim',-26.27,s*2.45,15.35,.16,.09,.18,'Reflexo')
    B(bow,'Preto',-28.25,s*1.21,14.14,.39,.31,.54,'Canto')
    for j in range(22):
        a=2.67+j*.387;r=2.02-j*.083
        B(bow,'Teca' if j<13 else 'Carvalho',-22.65+r*cos(a),s*(2.21+.032*j),15.6+r*sin(a),1.08,1.21,1.05,'Chifre',.117)
    for j in range(12):
        x,w=hull(j)[0]
        B(bow,'Marfim',x-.38,s*.71,.61+j*.8,1.3,1.61,.94,'Talha')
    for j in range(23):
        a=.48+j*.358;r=2.2-.087*j
        B(bow,'Marfim',-15.34+r*cos(a),s*4.87,8.55+r*sin(a),1.02,.92,1,'Espiral',.07)
    beam(bow,'Âncora','Grafite',(-18.1,s*4.11,9.12),(-18.1,s*4.11,5.52),.36)
    for d in [-1,1]:
        beam(bow,'Unha','Grafite',(-18.1,s*4.11,5.52),(-18.1+d*1.4,s*4.11,6.1),.33)
        B(bow,'Grafite',-18.1+d*1.4,s*4.11,6.35,.43,.45,.89)
    for x in [-14,-7.7,.91,8.05,13.4,19]:
        for z in [3.1,7.55,10.93]:
            B(frame,'Grafite',x,s*2.3,z,.66,.65,.17,'Lampiões')
            B(frame,'Luz',x,s*2.3,z+.36,.51,.51,.66,'Vidro')
            B(frame,'Grafite',x,s*2.3,z+.77,.66,.65,.19,'Tampa')
# Alojamentos com camas sobrepostas e armários. A câmera de corte olha de -Y.
collection('09 • Alojamento e cozinha')
for x in [-4.5,3.42]:
    bed=group(cabin,'Beliche',(x,1.64,5.1))
    for s in [-1,1]:
        for t in [-1,1]:B(bed,'Carvalho',x+s*2.48,1.64+1.26*t,7.26,.24,.25,4.33,'Pilar')
    for z in [5.5,7.47]:
        B(bed,'Teca',x,1.64,z,5.23,2.82,.32,'Estrado')
        B(bed,'Anil',x+.6,1.64,z+.34,3.64,2.53,.41,'Manta')
        B(bed,'Marfim',x-1.75,1.64,z+.47,1.12,2.36,.52,'Travesseiro')
galley=group(cabin,'Copa')
B(galley,'Teca',-11,1.75,5.95,5.53,2,1.75,'Balcão')
B(galley,'Pinho',-11,1.75,6.92,5.86,2.17,.22,'Tampo')
B(galley,'Aço',-15,1.62,6.31,2.25,2.1,2.38,'Fogão')
B(galley,'Preto',-15,.5,6.32,1.56,.22,1.44,'Forno')
B(galley,'Grafite',-15,1.62,8.54,.88,.92,2.34,'Chaminé')
for x in [-12,-10,-9.4]:B(galley,'Folha',x,1.42,7.39,.46,.46,.79,'Garrafa')
for x in [15.5,20.22]:
    for j in range(4):B(cabin,'Pinho',x,2.92,10.3+j*1.14,2.37,1.12,.18,'Estante')
    for j in range(12):B(cabin,['Carmim','Anil','Folha','Carvalho'][j%4],x-.8+(j%4)*.48,2.83,10.88+j//4*1.14,.4,.83,.94,'Livro')
# Convés de popa. Roda do leme, tangerineira e vigia.
collection('10 • Convés superior')
wheel=group(cabin,'Timão',(14.54,0,17))
B(wheel,'Carvalho',14.54,0,16.28,.49,.49,2)
for j in range(12):
    a=j*pi/6
    def ponto(a,r):return (14.37,r*cos(a),17.18+r*sin(a))
    beam(wheel,'Aro','Teca',ponto(a,1.1),ponto(a+pi/6,1.1),.21)
    beam(wheel,'Raio','Mogno',ponto(a,0),ponto(a,1.56),.15)
B(wheel,'Latão',14.3,0,17.18,.65,.54,.54,'Cubo')
tree=group(cabin,'Tangerineira',(19.33,-1.69,15.4))
B(tree,'Carvalho',19.33,-1.69,16.96,.68,.68,3.32,'Tronco')
for j in range(41):
    a=2.4*j
    z=17.72+j*.069
    r=1.71*(1-(j/42)**2)
    B(tree,rnd.choice(['Folha','Folha','Lima']),19.33+r*cos(a),-1.69+r*sin(a),z,1.29,1.32,1.23,'Copa',.13)
    if j%3==0:B(tree,'Tangerina',19.33+(r+.65)*cos(a),-1.69+(r+.65)*sin(a),z,.53,.52,.51,'Fruta',.1)
collection('11 • Velame e cordas')
sails=group(root,'Velame')
# A marca é construída em células na superfície curva. Os painéis largos continuam editáveis.
def desenho(x,y):
    a,b=abs(x),abs(y)
    k=None
    if abs(a-b)<1.65 and a<14 or min((a-14)**2+(b-12)**2,(a-12)**2+(b-14)**2)<6:k='Preto'
    if abs(a-b)<.86 and a<14 or min((a-14)**2+(b-12)**2,(a-12)**2+(b-14)**2)<2.8:k='Marfim'
    if a<=5 and -11<=y<=-3:k='Preto' if a==5 or y in (-11,-8) or y>-8 and x%2==0 else 'Marfim'
    if x*x+y*y<=74:k='Preto' if x*x+y*y>=57 else 'Marfim'
    if (a-3)**2+(y+1)**2<=4 or (a<1 and -5<y<-2):k='Preto'
    if y>=3 and x*x+(y-3)**2<=89:k='Preto' if x*x+(y-3)**2>72 else 'Ouro' if y>=7 else 'Carmim'
    if 2<=y<=4 and a<=12:k='Preto' if y!=3 or a==12 else 'Ouro'
    return k
for j,(x,top,width,height,z) in enumerate([(-7.75,35,18,14,29),(16.77,26.7,9,7.2,24)]):
    mast=group(root,'Mastro '+str(j+1),(x,0,10))
    B(mast,'Carvalho',x,0,(9.74+top)/2,1.24,1.24,top-9.74,'Poste')
    for h in [11,14,17,21,24,top-2]:
        B(mast,'Teca',x,0,h,1.46,1.46,.35,'Aro')
    if not j:
        B(mast,'Carvalho',x,0,30.28,4.3,4.3,.47,'Gávea')
        for sign in [-1,1]:
            rail(mast,x+2*sign,-2,x+2*sign,2,30.55,4)
            rail(mast,x-2,2*sign,x+2,2*sign,30.55,4)
    v=group(sails,'Vela '+str(j+1),(x,0,z))
    for i in range(6):B(v,'Preto',x+.6+.5*i,.21*sin(i*1.22),top-.84-.28*sin(i),.54,.29,1.48,'Flâmula')
    ang=math.radians(-37 if not j else 25)
    def xyz(u,d,h):return (x+cos(ang)*u+sin(ang)*d,sin(ang)*u-cos(ang)*d,h)
    beam(v,'Verga','Teca',xyz(-width/2-.65,.89,z),xyz(width/2+.65,.89,z),.68,.65)
    def at(u,t,d):return xyz(u*width*(1-.034*t),.91+height*.17*sin(pi*t*.84)+.65*t+d,z-.23-t*height)
    def painel(k,l,r,a,b,fundo,frente,nome):
        rows=[[at(l,t,fundo),at(r,t,fundo),at(r,t,frente),at(l,t,frente)] for t in (a,b)]
        loft(v,nome,k,rows,.012 if fundo==0 else 0)
    for i in range(11):
        for h in range(15):
            painel('Lona' if not j or i%2 else 'Carmim',i/11-.5,(i+1)/11-.5,h/15,(h+1)/15,0,.16,'Pano')
        beam(v,'Laço','Corda',at(i/11-.5,0,-.26),at(i/11-.5,0,.51),.22)
    if not j:
        for y in range(-16,17):
            for q in range(-16,17):
                k=desenho(q,y)
                if k:painel(k,(q-.51)/42,(q+.51)/42,.5-(y+.51)/34,.5-(y-.51)/34,.154,.21,'Bandeira')
    for s in [-1,1]:
        g=group(sails,'Escada de cordas')
        def rat(t,f):return (x+2.06+f*1.5-t*(2.1+f*1.11),s*(4.63-t*4.14),(15.39 if j else 9.89)*(1-t)+t*(z+.34))
        for f in [-1,1]:beam(g,'Cabo','Mogno',rat(0,f),rat(1,f),.16)
        for h in range(1,14):beam(g,'Travessa','Teca',rat(h/14,-1.09),rat(h/14,1.09),.17)
beam(sails,'Estai','Mogno',(-20,0,11.21),(-7.75,0,30.33),.16)
beam(sails,'Estai','Mogno',(-7.75,0,30.33),(16.77,0,24.94),.16)
save(72,(-3,0,16),-32,13)
