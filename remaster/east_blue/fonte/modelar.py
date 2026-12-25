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
    bs=m.node_tree.nodes['Principled BSDF']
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
small=False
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
def limb(p,n,k,a,b,s):
    # Seções no plano YZ, orientadas ao longo do braço
    return loft(p,n,k,[[(s*x,y,solo-v+z) for y,z in profile(d/2,h/2,c)] for x,v,h,d,c in [a,b]],1.2)
def arm(t,s,side,Z):
    v=291
    a=g(t,'Braço.'+side,s*(88 if Z else 65),v)
    f=g(a,'Antebraço.'+side,s*(234 if Z else 222),v)
    limb(a,'Bíceps','Pele',(120,v,69 if Z else 50,58,9),(241 if Z else 228,v,55 if Z else 47,54,8),s)
    limb(f,'Antebraço','Pele',(236 if Z else 222,v,56 if Z else 48,54,9),(358 if Z else 327,v,54 if Z else 45,49,7),s)
    if Z:
        limb(a,'Manga','Neve',(77,v,82,106,18),(126,v,96,112,19),s)
        limb(a,'Bainha da manga','Neve',(123,v,96,113,17),(160,v,95,112,17),s)
        limb(a,'Braçadeira' if s==-1 else 'Ombro','Pele',(158,v,78,80,12),(210,v,74,74,10),s)
    else:
        limb(a,'Manga','Neve',(56,v,74,92,14),(144,v,63,76,12),s)
        for x in ([120,149] if s==-1 else [120]):
            limb(a,'Galão','Mar',(x-8,v,66,82,12),(x+7,v,65,82,12),s)
        if s==1:
            for pts in [[(153,266),(153,272),(157,278),(164,279),(171,274),(169,267),(164,266),(162,269),(164,272)],[(171,274),(179,269),(184,269)],[(171,274),(178,275),(187,277),(190,282),(187,287),(182,287),(181,284)],[(173,273),(168,264)]]:
                line(a,'Tatuagem','Tatuagem',pts,-30.1,4.3)
    x=354 if Z else 326
    hand=g(f,'Mão.'+side,s*x,v)
    B(hand,'Palma','Pele',s*(x+28),294,0,61,66,66,4)
    for j in range(3):B(hand,'Dedos','Pele',s*(x+47),281+j*21,-17,37,21,41,2)
    B(hand,'Polegar','Pêssego',s*(x+14),295,-34,27,48,26,3)
def leg(hip,s,side,Z):
    x=53 if Z else 44
    a=g(hip,'Coxa.'+side,s*x,498)
    f=g(a,'Canela.'+side,s*(62 if Z else 49),650)
    if Z:
        form(a,'Calça','Preto',[(490,s*47,0,96,122,20),(537,s*49,0,101,126,19),(538,s*53,0,103,128,18),(648,s*59,0,106,119,20),(667,s*61,0,106,127,18)])
        form(f,'Bombacha','Preto',[(642,s*63,0,116,126,18),(725,s*71,0,118,122,18),(732,s*71,0,83,99,14),(765,s*69,0,81,90,12)])
        P(a,'Vinco','Dobra',[(54,504),(71,504),(71,538),(83,538),(91,619),(69,619),(65,559),(55,559)],-65,9,s)
        P(f,'Vinco','Dobra',[(44,646),(79,646),(79,680),(99,680),(99,694),(62,694),(62,670),(44,670)],-65,11,s)
    else:
        form(a,'Coxa','Pele',[(516,s*x,0,67,76,12),(632,s*48,0,57,62,12),(656,s*49,0,56,59,12)])
        form(a,'Short','Sola',[(491,s*x,0,81,99,18),(569,s*46,0,77,100,15)])
        form(f,'Canela','Pele',[(631,s*48,0,57,62,12),(662,s*49,0,56,60,12),(751,s*52,0,57,62,10)])
    x=69 if Z else 54
    k='Noite' if Z else 'Bota'
    trim='Bota preta' if Z else 'Cacau'
    w=77 if Z else 65
    foot=g(f,'Pé.'+side,s*x,813)
    B(f,'Cano',k,s*x,791,0,w,77,78,3)
    B(f,'Punho',trim if Z else 'Bota',s*x,765 if Z else 750,0,w+14,33 if Z else 45,92,2)
    B(foot,'Calcanhar',k,s*x,844,1,w+4,54,83,3)
    form(foot,'Biqueira',k,[(819,s*x,-30,w,103,8),(835,s*x,-41,w+5,129,8),(865,s*x,-42,w+6,132,7)])
    B(foot,'Sola',trim,s*x,872,-33,w+13,22,160,2)
    foot.rotation_euler.z=s*.14
def head(t,Z):
    h=g(t,'Cabeça',0,229)
    B(t,'Pescoço','Pele',0,243,0,87 if Z else 48,78,71,4)
    form(h,'Rosto','Pele',[(62,0,0,174,153,16),(131,0,0,185,161,19),(209,0,0,176,161,18),(222,0,0,145,155,18),(232,0,0,57,133,14)])
    c=g(h,'Cabelo',0,80)
    for s,side in sides:
        B(h,'Orelha.'+side,'Pele',s*90,181,0,25,53,51,5)
        B(h,'Concha','Sombra pele',s*91,177,-26,11,23,4,1)
    B(h,'Nariz','Pêssego',0,175 if Z else 182,-84,9 if Z else 8,26 if Z else 20,13,1)
    if Z:
        line(h,'Boca','Tinta',[(-22,208),(-15,206),(0,205),(15,206),(22,208)],-82.1,2.4)
        line(h,'Cicatriz','Ruga',[(36,110),(38,151),(38,187)],-82.4,4.6)
        P(h,'Olho aberto','Branco',[(-59,149),(-18,152),(-19,167),(-53,167)],-83,4)
        B(h,'Íris','Tinta',-34,157,-84,15,15,3,2)
        B(h,'Brilho','Brilho',-37,155,-86,4,4,1,.35)
        line(h,'Pálpebra','Tinta',[(-60,149),(-36,149),(-16,152)],-86,3.5)
        line(h,'Olho fechado','Tinta',[(17,157),(38,157),(58,152)],-85,3.6)
        for s,side in sides:line(h,'Sobrancelha','Tinta',[(10,153),(51,130),(63,135)],-84,3.8,s)
        for i in range(3):
            x=74+i*10
            B(h,'Argola','Ouro',x,199,-27,7,14,9,2)
            B(h,'Pendente','Metal',x+1,217-i,-29,7,26,8,1.5)
            B(h,'Luz','Trigo',x,215-i,-33,2,19,1,.4)
        suit(c,'Nuca','Floresta',[(42,177,143,23),(79,212,181,32),(85,198,147,30)])
        B(c,'Nuca','Floresta',0,131,67,171,132,51,7)
        for i in range(-4,5):
            B(c,'Degradê','Grama',19*i,114,90,23,94-abs(i)*6,27,2)
            B(c,'Mecha','Floresta',19*i,168,85,21,48-(i%3)*8,24,2)
        for s,side in sides:
            B(c,'Costeleta','Floresta',s*85,143,-53,13,68,43)
            for j in range(5):
                B(c,'Espinho lateral', ['Folha','Grama','Floresta'][j%3],s*(97-abs(2-j)*6),75+11*(j%2),-70+j*36,38,64,37,1)
                B(c,'Espinho lateral','Grama',s*(101-abs(2-j)*5),103,-62+j*34,32,38,33)
        for i in range(-3,4):
            for j in range(-3,4):
                if abs(i)+abs(j)>5:continue
                z=18+3*i*i+j*j+rnd.randint(-3,9)
                B(c,'Mecha',rnd.choice(['Grama','Folha','Broto']),30*i,39+z*.5,27*j,31,78-z,32)
                B(c,'Ponta',rnd.choice(['Grama','Folha']),32*i,z-3,29*j,23,23,24)
        for i in [-1,1]:
            B(c,'Franja','Grama',i*27,77,-93,16,37,20)
            B(c,'Franja','Folha',i*47,62,-88,38,21,21)
        B(c,'Topete','Folha',0,48,-93,22,50,28)
    else:
        line(h,'Sorriso','Café',[(-19,205),(-11,209),(-2,210),(9,209),(16,207),(20,203)],-82.6,2.4)
        for s,side in sides:
            e=g(h,'Olho.'+side,s*40,162,-80)
            B(e,'Esclera','Branco',s*40,163,-81.2,38,37,3,1)
            B(e,'Íris','Cacau',s*34,163,-83,21,37,3,1.4)
            B(e,'Pupila','Tinta',s*34,156,-84.5,19,22,2,1)
            B(e,'Ponto de luz','Brilho',s*34-5,154,-86,6.8,8,2,.8)
            line(e,'Cílios','Tinta',[(20,151),(24,146),(44,145),(60,145),(60,163)],-87,3.4,s)
            for x in [50,56]:line(e,'Cílio','Tinta',[(x,146),(x+1,140)],-86,1.7,s)
            line(e,'Sobrancelha','Café',[(18,144),(53,130),(61,129)],-83,3,s)
        form(c,'Volume posterior','Abóbora',[(38,0,39,153,94,15),(113,0,75,224,84,17),(225,0,77,213,83,16),(345,0,86,191,62,12)])
        for i in range(-5,6):
            y=112-i*i*1.4
            form(c,'Madeixa',rnd.choice(['Tangerina','Abóbora','Ruivo']),[(58,16*i,y-24,25,53,4),(157,20*i,y,27,48,6),(246,19*i,y+5,27,47,6),(337+rnd.randrange(45),17*i,y+9,21,39,4)])
        suit(c,'Coroa','Tangerina',[(8,97,95,13),(19,146,141,22),(38,146,141,22),(39,192,176,26),(68,193,183,26),(69,228,189,27),(84,228,191,26)])
        for s,side in sides:
            B(c,'Têmpora','Abóbora',s*98,109,-4,44,88,142)
            B(c,'Mecha','Tangerina',s*119,133,-10,22,62,71)
            B(c,'Mecha','Ruivo',s*98,194,36,38,115,51)
            P(c,'Franja lateral','Tangerina',[(40,41),(75,41),(75,65),(91,65),(91,160),(81,160),(81,241),(64,241),(64,132),(46,132)],-102,45,s)
            B(c,'Franja','Mecha',s*71,188,-96,14,89,19)
            B(c,'Franja','Tangerina',s*77,239,-91,26,19,30)
            B(c,'Mecha','Tangerina',s*100,100,-61,23,71,40)
        P(c,'Franja central','Tangerina',[(-45,34),(39,34),(39,98),(22,98),(22,73),(8,73),(8,132),(-6,132),(-6,116),(-19,116),(-19,64),(-44,64)],-104,39)
        B(c,'Mecha','Tangerina',-6,76,-101,27,79,20)
    return h
def duo(Z):
    global solo
    solo=883
    r=begin('zoro' if Z else 'nami',.0021 if Z else .00199)
    hip=g(r,'Quadril',0,461)
    t=g(hip,'Tronco',0,429)
    head(t,Z)
    if Z:
        suit(hip,'Calça','Preto',[(462,181,115,16),(540,188,120,18),(567,156,120,17)])
        suit(t,'Camisa','Neve',[(249,151,101,15),(268,200,125,21),(363,192,125,20),(364,179,115,18),(437,174,116,18)])
        P(t,'Gola aberta','Pele',[(-50,261),(0,267),(50,261),(50,277),(27,281),(26,300),(-26,300),(-27,281),(-50,277)],-64,32)
        for s,_ in sides:
            P(t,'Gola','Neve',[(1,302),(9,302),(10,273),(62,264),(62,282),(25,285),(25,318),(1,318)],-73,26,s)
        B(t,'Vista','Neve',0,360,-62,17,83,5)
        for v in [326,355,385]:B(t,'Botão','Bege',0,v,-65,18,11,4,.8)
        for v,h,w in [(423,48,193),(453,21,183),(476,35,201)]:
            suit(hip,'Haramaki','Faixa',[(v-h/2,w,147,18),(v+h/2,w,147,18)])
            for s,_ in sides:
                for i in range(3):B(hip,'Canelado','Canelado',s*(18+i*32),v,0,13,h-1,149,1)
                for y in [-36,0,36]:B(hip,'Canelado','Canelado',s*w*.5,v,y,3,h-1,14,.7)
    else:
        suit(t,'Blusa','Neve',[(258,124,85,17),(278,141,105,18),(322,150,132,20),(342,149,131,20),(362,128,104,16),(399,106,88,13),(448,155,124,26)])
        suit(t,'Faixa azul','Mar',[(339,153,137,21),(361,137,118,18)])
        suit(t,'Cintura','Mar',[(382,112,97,14),(403,111,96,14)])
        suit(t,'Barra','Mar',[(422,135,111,17),(434,148,122,20)])
        P(t,'Decote','Pele',[(-42,259),(42,259),(41,286),(0,316),(-41,286)],-68,46)
        for s,_ in sides:
            P(t,'Debrum','Mar',[(0,311),(38,285),(38,259),(48,259),(48,291),(0,326)],-71,39,s)
        suit(hip,'Saia','Saia',[(442,149,110,20),(465,161,127,21),(466,177,135,22),(540,211,159,32)])
        P(hip,'Faixa dourada','Relevo',[(-39,448),(-22,448),(-34,542),(-52,542),(-49,519),(-84,519),(-74,467),(-59,467),(-65,502),(-46,502)],-82,31)
    for s,side in sides:
        leg(hip,s,side,Z)
        arm(t,s,side,Z)
    save(1460,(0,0,443))
for who in ('nami','zoro'):
    if not args or who in args:duo(who=='zoro')
def clown_head(t):
    h=g(t,'Cabeça',0,431)
    hair=g(h,'Cabelo',0,250)
    B(h,'Nuca','Royal',0,300,99,258,183,122,13)
    form(h,'Rosto','Pêssego',[(189,0,0,195,198,18),(226,0,0,214,214,18),(397,0,0,197,214,18),(405,0,0,162,214,18),(420,0,0,154,210,15),(421,0,0,116,204,13),(436,0,0,115,203,10)])
    for s,side in sides:
        B(h,'Orelha','Pele',s*114,343,0,43,65,55,6)
        B(h,'Concha','Sombra pele',s*112,341,-30,22,31,9,3)
        for j,(x,v,w,l) in enumerate([(121,280,35,86),(138,343,32,101),(154,362,39,98),(121,388,27,53)]):
            B(hair,'Cachos','Royal' if j%2 else 'Azul luz',s*x,v,52+j*11,w,l,75,3)
        P(hair,'Costeleta','Royal',[(96,218),(130,208),(137,277),(113,289),(100,350)],-93,124,s)
        eye=g(h,'Olho.'+side,s*47,301,-107)
        for pts in [[(34,297),(47,259),(56,275),(69,296)],[(48,312),(71,307),(62,351)]]:
            P(eye,'Maquiagem','Royal',pts,-110,6,s,.7)
        P(eye,'Contorno','Pupila',[(21,300),(84,276),(82,306),(76,318),(64,322),(41,322)],-114,7,s)
        P(eye,'Esclera','Neve',[(27,302),(80,281),(79,306),(73,315),(63,318),(42,318)],-116,7,s)
        B(eye,'Pupila','Pupila',s*53,299,-117,10,19,5)
        line(eye,'Sobrancelha','Tinta',[(14,302),(69,282),(94,272)],-120,5,s)
        line(eye,'Pintura','Neve',[(76,315),(84,324),(83,330)],-111,7,s)
    for s in [-1,1]:
        line(h,'Ossos','Neve',[(-46,240),(46,280)],-112-s*3,9,s)
        for x,v in [(-46,240),(46,280)]:
            line(h,'Extremidade','Neve',[(x-4,v+10),(x+4,v-10)],-113-s*3,10,s)
    B(h,'Nariz','Batom',0,333,-129,63,47,53,6)
    B(h,'Nariz','Nariz',0,319,-146,40,46,54,6)
    B(h,'Nariz','Batom',0,352,-132,39,24,33,4)
    P(h,'Batom','Batom',[(-76,353),(-43,365),(43,365),(76,353),(54,399),(48,399),(48,408),(-48,408),(-48,399),(-54,399)],-114,12)
    P(h,'Sorriso','Neve',[(-60,370),(-45,375),(45,375),(60,370),(47,397),(-47,397)],-116,6)
    for j in range(-2,3):
        B(h,'Dentes','Café',20*j,386,-116,1,22,1,.2)
        B(h,'Barba','Tinta',19*j,428,-104,3,17,7,.5)
    B(h,'Sorriso','Café',0,386,-116,105,1,1,.2)
    hat=g(h,'Bicorne',0,209)
    for i in [*range(0,8),*range(17,24)]:
        a=i*pi/12
        o=B(hat,'Bandana','Neve' if i%2 else 'Pano',143*sin(a),246-38*cos(a),-136*cos(a),39,36,45,2)
        o.rotation_euler.z=a
        o.rotation_euler.y=-.25*sin(a)
    outline=[(0,5),(81,5),(81,22),(111,22),(111,41),(135,41),(135,90),(180,90),(180,132),(249,132),(249,155),(317,155),(317,182),(289,224),(259,224),(259,242),(231,242),(231,266),(207,266),(197,294),(147,294),(143,239),(111,210),(65,190),(0,185)]
    shape=outline[:-1]+[(-x,v) for x,v in reversed(outline[1:])]
    for y in [-162,85]:
        P(hat,'Aba','Chapéu',shape,y,77,1,3)
        rim=outline[:12]+[(317,181),(224,181),(224,157),(155,157),(155,115),(110,115),(110,66),(86,66),(86,47),(56,47),(56,30),(0,30)]
        for s,_ in sides:
            P(hat,'Galão dourado','Borda',[(x+(.9 if x>0 else 0),v-.9) for x,v in rim],y-7,91,s,2)
    suit(hat,'Copa','Casaca',[(34,158,200,16),(109,244,251,35),(212,351,266,47)])
    for s,_ in sides:
        B(hat,'Ponta','Casaca',s*257,199,0,69,45,200,4)
        B(hat,'Friso','Borda',s*282,168,0,69,24,220,2)
        for i in range(-1,2):
            B(hair,'Borla','Royal' if i else 'Azul luz',s*(291+17*i),303,0,39,212-56*abs(i),82-22*abs(i),4)
        B(hair,'Ponta da borla','Royal',s*290,397,0,27,66,50,3)
        line(hat,'Tíbias','Neve',[(-56,54),(56,151)],-178,13,s)
        for x,v in [(-56,54),(56,151)]:
            for j in [-1,1]:B(hat,'Ossos','Neve',s*(x+j*6),v-j*6,-173,15,19,13)
    P(hat,'Caveira','Neve',[(-39,74),(-26,74),(-26,61),(26,61),(26,74),(39,74),(39,123),(26,123),(26,160),(-26,160),(-26,123),(-39,123)],-194,36)
    for s in [-1,1]:
        B(hat,'Órbita','Pupila',s*17,93,-195,16,25,5)
        B(hat,'Dentes','Pupila',s*11,139,-195,8,9,5)
    B(hat,'Nariz','Pupila',0,114,-195,11,9,4)
    for v in [134,145]:B(hat,'Maxilar','Sola',0,v,-194,51,1.5,3,.4)
def clown():
    global solo
    solo=1289
    r=begin('buggy',.00168)
    hip=g(r,'Quadril',0,763)
    t=g(hip,'Tronco',0,703)
    clown_head(t)
    B(t,'Pescoço','Pele',0,430,0,112,80,129)
    for i in range(8):
        v=440+i*33
        suit(t,'Camiseta','Pano' if i%2==0 else 'Neve',[(v,225,200,19),(v+33,225,200,19)])
    B(hip,'Calça','Água',0,802,0,242,109,162,6)
    B(hip,'Faixa','Turquesa',0,737,0,250,85,216,7)
    P(hip,'Dobra','Turquesa',[(-129,745),(128,718),(128,755),(-129,781)],-121,28)
    B(hip,'Nó','Turquesa',67,787,-136,45,202,55,4)
    P(hip,'Faixa solta','Turquesa',[(78,697),(122,697),(140,916),(87,916)],-133,62)
    coat=g(t,'Sobretudo',0,434)
    form(coat,'Costas','Casaca',[(411,0,87,287,82,11),(517,0,111,436,90,14),(1051,0,133,542,94,18)])
    form(coat,'Forro','Forro',[(449,0,71,289,29,8),(555,0,70,414,34,9),(1048,0,91,528,56,8)])
    B(coat,'Bainha','Neve',0,1040,128,554,33,104,3)
    for s,side in sides:
        a=g(t,'Braço.'+side,s*163,517)
        f=g(a,'Antebraço.'+side,s*296,517)
        for p,x,w in [(a,226,153),(f,364,144)]:limb(p,'Manga','Casaca',(x-w/2,518,106,127,19),(x+w/2,518,104,124,18),s)
        B(f,'Punho','Borda',s*438,517,0,39,119,136,4)
        B(f,'Luva','Neve',s*475,514,0,39,83,97,4)
        hand=g(f,'Mão.'+side,s*493,515)
        B(hand,'Palma','Neve',s*537,511,0,82,101,96,5)
        for j in range(2):B(hand,'Dedos','Neve',s*562,492+34*j,-35,58,34,60,3)
        B(hand,'Dedos','Neve',s*537,559,-31,62,34,63,3)
        B(hand,'Polegar','Neve',s*510,515,-54,31,84,39,3)
        B(a,'Dragonas','Limão',s*191,446,-49,116,24,164,2)
        B(a,'Dragonas','Limão',s*189,429,-45,78,16,123,2)
        B(a,'Fivela','Borda',s*124,441,-56,18,43,171,2)
        for i in range(4):
            x=151+i*33
            P(a,'Franja','Limão',[(x-8,455),(x+15,455),(x+21,514),(x-2,514)],-135,26,s)
        form(coat,'Aba lateral','Casaca',[(424,s*133,-18,66,167,8),(514,s*166,0,100,204,10),(1042,s*237,12,75,250,9)])
        for i in range(6):
            x=190+18*i
            B(coat,'Recorte','Casaca',s*x,553+i*87,3,39,129,195+i*2,2)
        P(coat,'Lapela','Neve',[(79,418),(116,418),(116,451),(102,451),(102,487),(131,487),(215,1030),(275,1030),(275,1064),(201,1064),(105,513),(79,513)],-123,39,s,2)
        for i in range(4):B(coat,'Lapela','Neve',s*(151+20*i),555+98*i,-103,52,34,43)
        B(t,'Laço','Feltro',s*42,464,-113,75,35,45).rotation_euler.y=-s*.14
        B(t,'Lenço','Lenço',s*22,527,-127,54,114,52,3)
        legp=g(hip,'Coxa.'+side,s*89,778)
        form(legp,'Bombacha','Água',[(774,69*s,0,118,134,19),(943,85*s,0,148,181,19),(1055,96*s,0,169,182,26),(1057,96*s,0,152,160,29),(1095,96*s,0,128,119,18)])
        P(legp,'Prega','Água',[(13,782),(51,782),(51,885),(71,885),(71,942),(91,942),(91,970),(116,970),(116,1025),(136,1025),(136,1059),(55,1059),(55,1030),(33,1030),(33,940),(13,940)],-103,71,s,3)
        shin=g(legp,'Canela.'+side,s*96,1013)
        for i in range(3):B(shin,'Meia','Pano' if i==1 else 'Neve',s*96,1105+20*i,0,72,20,73)
        B(shin,'Cano','Bota preta',s*98,1205,0,95,105,104,4)
        B(shin,'Punho','Bota preta',s*98,1171,0,120,45,126,4)
        foot=g(shin,'Pé.'+side,s*101,1231)
        B(foot,'Bota','Bota preta',s*106,1254,-40,121,63,197,8)
        B(foot,'Sola','Sola',s*106,1277,-40,122,24,198,3)
        B(foot,'Biqueira','Bota preta',s*106,1233,-89,98,32,99,3)
        foot.rotation_euler.z=s*.24
    B(t,'Gravata','Lenço',0,505,-156,47,127,57,5)
    save(2060,(0,0,644))
if not args or 'buggy' in args:clown()

# Estaleiro. As peças de cada subconjunto compartilham malha por material.
# A proa aponta para -X. O costado em -Y sai inteiro na vista em corte.
colors.update({'Anil':'1d305f','Ultramar':'284485','Piche':'201c20','Bordô':'812132','Damasco':'ffdca2',
    'Casco':'ffebc7','Pérola':'fff1da','Linho':'ffeacf','Siena':'673325','Vinho':'522421','Tábua':'935336',
    'Tecido':'fce4c6','Cabo':'b47c47','Canhão':'35323a','Bronze':'dc8c2c','Âmbar':'ffb62e','Cristal':'ffcb62'})
colors['Luz']='ffdb88'
def pacote(p,k,pts,faces,b=.018):
    vs,fs=batches.setdefault((p,k,b),([],[]))
    offset=len(vs)
    vs.extend(pts)
    fs.extend(tuple(offset+i for i in f) for f in faces)
def bloco(p,k,x,y,z,w,d,h,b=.018,rot=None):
    assert min(w,d,h)>0,(p.name,k,x,y,z,w,d,h)
    pts=[]
    for i in range(8):
        v=Vector(((i%2-.5)*w,((i//2)%2-.5)*d,(i//4-.5)*h))
        pts.append((rot@v if rot else v)+Vector((x,y,z)))
    pacote(p,k,pts,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],b)
def bar(p,k,a,c,w,d=None,b=.009):
    a,c=Vector(a),Vector(c)
    bloco(p,k,*((a+c)*.5),w,d or w,(c-a).length,b,(c-a).to_track_quat('Z','Y'))
def flush():
    for (p,k,b),(vs,fs) in batches.items():
        part(p,p.name+' • '+k,k,vs,fs,b)
    batches.clear()
def rail(p,a,c,z,count,high=1):
    a,c=Vector((*a,z)),Vector((*c,z))
    bar(p,trim if pirate else 'Anil' if compact else 'Couro',a+Vector((0,0,high)),c+Vector((0,0,high)),.21,.22)
    for i in range(count+1):
        x,y,_=a.lerp(c,i/count)
        bloco(p,'Couro' if pirate else 'Anil',x,y,z+high/2,.26,.26,high)
        bloco(p,trim,x,y,z+high+.07,.31,.31,.16)
def lamp(p,x,y,z):
    bloco(p,'Luz',x,y,z,.39,.39,.65)
    for i in [-1,1]:
        for j in [-1,1]:bloco(p,'Couro',x+.2*i,y+.2*j,z,.058,.058,.66,.005)
        bloco(p,trim,x,y,z+i*.36,.56,.56,.12)
    bloco(p,'Bronze',x,y,z+.49,.26,.26,.19)
def hatch(p,x,y,z,r):
    bloco(p,'Breu',x,y,z+.032,r,r,.064)
    for s in [-1,1]:
        bloco(p,'Couro',x+s*r*.5,y,z+.1,.17,r+.21,.2)
        bloco(p,'Couro',x,y+s*r*.5,z+.1,r,.17,.2)
    for j in range(-3,4):
        bloco(p,'Teca',x+r*j/8,y,z+.11,.079,r,.11,.009)
        bloco(p,'Teca',x,y+r*j/8,z+.09,r,.079,.11,.009)
def stair(p,x,y,z,h,w):
    count=math.ceil(h/.27)
    for i in range(count):
        bloco(p,'Teca',x+(i+.5)*.31,y,z+(i+.5)*h/count,.318,w,h/count)
    for s in [-1,1]:bar(p,'Nogueira',(x,y+s*(w/2-.08),z-.15),(x+count*.31,y+s*(w/2-.08),z+h-.15),.18,.21)
def crate(p,x,y,z):
    bloco(p,'Teca',x,y,z+.56,1.13,1.1,1.12)
    for s in [-1,1]:
        bloco(p,'Nogueira',x+s*.52,y,z+.56,.115,1.21,1.12)
        bloco(p,'Nogueira',x,y,z+.56+s*.506,.98,1.21,.11)
        bar(p,'Carvalho',(x-.45,y-.584,z+.56-s*.45),(x+.45,y-.584,z+.56+s*.45),.112,.097)
def barrel(p,x,y,z):
    for j in range(12):
        a=j*pi/6
        bloco(p,'Teca' if j%2 else 'Cedro',x+.51*cos(a),y+.51*sin(a),z+.77,.135,.28,1.5,.013,Quaternion((0,0,1),a))
    for h in [.16,.78,1.39]:
        for j in range(12):
            a=j*pi/6
            bloco(p,'Grafite',x+.564*cos(a),y+.564*sin(a),z+h,.11,.32,.128,.008,Quaternion((0,0,1),a))
    for i in range(-2,3):bloco(p,'Teca',x+.19*i,y,z+1.49,.19,1.04-.085*i*i,.08)
def cot(p,x,y,z):
    for i in [-1,1]:
        bloco(p,'Couro',x+i*1.1,y,z+.51,.15,1.32,1.02)
    bloco(p,'Nogueira',x,y,z+.4,2.2,1.24,.3)
    bloco(p,'Neve',x,y,z+.64,2.1,1.18,.21)
    bloco(p,flag,x+.24,y,z+.74,1.49,1.2,.29)
    bloco(p,'Neve',x-.78,y,z+.84,.45,1,.18)
def door(p,x,y,z,axis=False):
    def slat(k,u,v,w,d,h,t=0):bloco(p,k,*((x+u,y+t) if axis else (x+t,y+u)),z+v,*((w,d) if axis else (d,w)),h)
    for i in range(5):slat('Cerejeira',.28*(i-2),1,.28,.16,2)
    for s in [-1,1]:
        slat('Couro',.75*s,1,.13,.24,2.15)
        slat('Grafite',-.45,1+.57*s,.5,.24,.1)
    slat('Couro',0,2.12,1.6,.24,.17)
    slat('Ouro',.45,.98,.16,.3,.22,-.09)
def gun(p,x,y,z,s):
    q=group(p,'Canhão',(x,y,z))
    bloco(q,'Nogueira',x,y-s*.98,z+.45,.96,1.91,.48)
    for i in [-1,1]:
        bloco(q,'Carvalho',x+.45*i,y-s*1.04,z+.7,.15,1.68,.65)
        for j in [.47,1.56]:
            bloco(q,'Couro',x+i*.51,y-s*j,z+.23,.27,.46,.46)
            bloco(q,'Bronze',x+i*.64,y-s*j,z+.23,.06,.17,.17)
    bloco(q,'Canhão',x,y-s*.42,z+1.06,.71,3.14,.68,.065)
    for j in [-1.74,-1.4,.94]:
        bloco(q,'Piche',x,y+s*j,z+1.06,.79,.18,.77,.05)
    for i in [-1,1]:
        bloco(q,'Canhão',x+i*.29,y+s*1.18,z+1.06,.15,.32,.72)
        bloco(q,'Canhão',x,y+s*1.18,z+1.06+i*.285,.45,.32,.15)
    bloco(q,'Sombra',x,y+s*1.15,z+1.06,.455,.08,.44,.005)
    return q
def span(j):
    # Cada fiada ganha boca e comprimento até a amurada.
    fraction=min(1,j/(rows-1))
    return -L+round((1-fraction)*L*.24,2),L-round((1-fraction)*L*.19,2),W*min(1,.59+.08*j)
def stations(j):
    a,c,w=span(j)
    left,right=-L*.64,L*.62
    result=[]
    for n,lo,hi,fore in [(9,a,left,True),(6,right,c,False)]:
        for i in range(n):
            f=(i+.5)/n if fore else 1-(i+.5)/n
            u=w*(.11+.89*f**.64 if fore else .69+.31*f**.56)
            result.append((lo+(hi-lo)*i/n,lo+(hi-lo)*(i+1)/n,u))
    return sorted(result+[(left,right,w)])
def deck(p,j,z,holes=()):
    for a,c,w in stations(j):
        for i in range(-10,10):
            y=(i+.5)*W/10
            if abs(y)+W/20>w+.01:continue
            limits=[(a,c)]
            for x1,x2,y1,y2 in holes:
                if y1<y<y2:
                    limits=[(l,r) for u,v in limits for l,r in [(u,min(x1,v)),(max(x2,u),v)] if r>l+.01]
            for l,r in limits:
                n=max(1,math.ceil((r-l)/6))
                for t in range(n):
                    bloco(p,rnd.choice(['Teca','Teca','Pinho'] if z==D else ['Carvalho','Tábua']),(r-l)*(t+.5)/n+l,y,z-.115,(r-l)/n,W/10,.23,.011)
def hull(root):
    keel=group(root,'Quilha e cavernas')
    bloco(keel,'Couro' if pirate else 'Anil',.02*L,0,.35,L*1.57,W*1.02,.69)
    for j in range(rows):
        z=(j+.5)*H/6
        a,c,w=span(j)
        k=('Vinho' if pirate else 'Anil') if j<2 else ('Siena' if pirate else 'Casco')
        if j==rows-1 or j==2 or (not compact and j==11):k='Nogueira' if pirate else 'Anil' if j!=2 or not compact else 'Ouro'
        if j in [2,rows-1] and pirate:k='Ouro' if j==rows-1 else 'Siena'
        for X,depth in [(a,stations(j)[0][2]),(c,stations(j)[-1][2])]:
            bloco(keel,k,X,0,z,.46,depth*2,H/6)
        for s,p in walls:
            for l,r,u in stations(j):
                n=max(1,math.ceil((r-l)/3.6))
                for i in range(n):
                    wood=rnd.choice([k,k,k,'Mogno' if pirate else 'Linho']) if k in ('Siena','Casco') else k
                    bloco(p,wood,l+(i+.5)*(r-l)/n,s*(u-.348),z,(r-l)/n,.83,H/6,.013)
                if r<c-.0001:
                    un=next(v for l2,r2,v in stations(j) if abs(l2-r)<.0001)
                    if abs(un-u)>.11:bloco(p,k,r,s*((u+un)/2-.3),z,.4,abs(un-u)+.12,H/6,.01)
                if (j in [6,12,rows-1] and pirate) or (not pirate and j in [2,rows-1]):
                    bloco(p,trim if pirate or compact and j==2 else 'Anil',(l+r)/2,s*u,z+.09,r-l,.25,.23)
    for s,p in walls:
        for level in range(1,rows//6):
            z=level*H
            guns=4 if compact else 10 if pirate else 11
            span_x=L*(1.01 if level==1 else 1.12)
            for i in range(guns):
                x=span_x*(i/(guns-1)-.5)
                u=span(level*6+2)[2]
                bloco(p,'Sombra',x,s*(u+.1),z+1.07,1.36,.14,1.36)
                for a in [-1,1]:
                    bloco(p,'Couro' if pirate else 'Anil',x+.691*a,s*(u+.12),z+1.05,.13,.21,1.43)
                    bloco(p,trim if a==1 and (pirate or compact) else 'Couro' if pirate else 'Anil',x,s*(u+.16),z+1.05+.72*a,1.52,.4,.19)
                gun(p,x,u*s,z,s)
        rail(p,(-.64*L,s*(W-.2)),(.64*L,s*(W-.2)),D,11 if compact else 21)
        for l,r,u in stations(rows-1)[:9]:
            bloco(p,'Couro' if pirate else 'Anil',(l+r)/2,s*(u-.17),D+.25,r-l+.15,.53,.5)
            bloco(p,trim,(l+r)/2,s*(u-.17),D+.54,r-l+.18,.56,.12)
    for s,p in walls:
        for l,r,u in stations(rows-1)[10:]:
            bloco(p,edging,(l+r)/2,s*(u-.15),D+.05,r-l+.016,.46,.36)
            bloco(p,trim,(l+r)/2,s*(u-.15),D+.27,r-l+.02,.5,.13)
    for j in [2,5]:
        bloco(keel,'Couro',L-2.04,0,j*.63,5.4,.52,.39)
    bloco(keel,'Nogueira',L+.49,0,2.18,1.12,.58,4.12)
    for v in [1.2,3.1]:bloco(keel,trim,L+.49,0,v,1.2,.64,.18)
    for i in range(1,rows//6+1):
        z=i*H
        p=group(root,'Convés' if z==D else 'Bateria '+str(i))
        deck(p,i*6-1,z,[(L*.55-3.4,L*.55,-W*.8,-W*.42)])
        height=H if i>1 else H-.77
        stair(p,L*.55-math.ceil(height/.27)*.31,-W*(.58 if i>1 else .436),z-height,height,W*.30)
    p=group(root,'Porão e carga')
    deck(p,1,.77)
    for x in ([-7.6,-4,5.5] if compact else [-15,-11,-3,5,12,16]):
        for i in [-1,0,1]:
            crate(p,x+i*1.18,-1.21,.77)
            if i==0:crate(p,x,-1.21,1.89)
    for x in ([-1.71,0,1.71] if compact else [-8,-6,0,2,8,10]):
        for y in [-1.14,.25,1.6]:barrel(p,x,y,.77)
    for level in range(rows//6):
        z=level*H if level else .77
        p=group(root,'Alojamento '+str(level) if level else 'Estrutura do porão')
        for i in range(-3,4):
            x=L*i*.225
            bloco(p,'Couro',x,1.47,z+1.35,.31,.32,2.7)
            bloco(p,'Mogno',x,0,(level+1)*H-.33,.35,W*1.65,.26)
            if i%2==0:
                lamp(p,x+.68,.19,(level+1)*H-.83)
                bloco(p,'Couro',x+.68,.19,(level+1)*H-.32,.1,.1,.22)
        if not level:continue
        # Canhões de reserva em reparos, ao longo da bateria.
        for x in ([-7.8,-2.74,1.05] if compact else [-15.7,-9.1,-4.4,2.75,7.24]):
            q=gun(p,x,-1.28,z,-1)
            q.rotation_euler.z=-pi/2
        for x in ([-4,2.7] if compact else [-12.5,-6.7,-1.3,5.5,11.7]):
            bloco(p,'Couro',x,.91,z+1.41,.31,.31,2.85)
            lamp(p,x,-.02,z+2.35)
        for x in ([L*.69] if compact else [L*.59,L*.705]):
            cot(p,x,-.72,z)
            if not pirate and not compact:
                cot(p,x,-.72,z+1.16)
                for a in [-1,1]:bloco(p,'Couro',x+a*1.1,-.72,z+1.09,.144,1.28,.24)
        door(p,.38*L,.54,z,True)
        for i in range(7):
            bloco(p,'Nogueira',L*(.565+.041*i),1.45,z+1.36,L*.041,.16,2.72)
    # Cabeços, cabrestante e timão no convés.
    for s in [-1,1]:
        for x in [-.57*L,-.15*L,.39*L]:
            y=s*(W-.83)
            bloco(keel,'Couro',x,y,D+.39,.39,.39,.78)
            bloco(keel,'Ouro',x,y,D+.66,.44,.44,.12)
            bloco(keel,'Noite',x,y,D+.82,.53,.53,.17)
    x=-L*.77
    z=D+(0 if compact else 1.5)
    bloco(keel,'Couro',x,0,z+.43,.79,.79,.86)
    for i in range(3):
        bloco(keel,'Corda',x,0,z+.23+i*.13,.87,.88,.115)
    for a in [0,pi/2]:bloco(keel,'Teca',x,0,z+.83,2.24,.142,.158,.01,Quaternion((0,0,1),a))
    x=.52*L
    bloco(keel,'Couro',x,.08,D+.72,.35,.32,1.44)
    for i in range(8):
        a=i*pi/4
        c=(x-.235,.08,D+1.23)
        def spoke(t,r):return (c[0],c[1]+r*cos(t),c[2]+r*sin(t))
        bar(keel,'Nogueira',c,spoke(a,.87),.094)
        bar(keel,'Bronze',spoke(a,.63),spoke(a+pi/4,.63),.128)
    bloco(keel,'Ouro',x-.22,.08,D+1.23,.37,.26,.26)
    for x in ([.1] if compact else [-6.3,6.6]):hatch(keel,x,0,D,2.59)

def window(p,x,y,z,side,s):
    def pane(k,u,v,w,h,d,f):
        bloco(p,k,x+(u if side else s*f),y+(s*f if side else u),z+v,w if side else d,d if side else w,h)
    pane('Luz',0,0,1.01,1.25,.14,.12)
    for i in [-1,0,1]:
        pane('Couro',.53*i,0,.1,1.49,.11,.211)
        pane('Couro',0,.661*i,1.15,.103,.12,.217)
    pane(trim,0,-.763,1.3,.16,.29,.178)
    if pirate:pane('Ouro',0,.774,.83,.15,.2,.15)
def quarters(root):
    p=group(root,'Castelo de popa')
    front=L*(.61 if compact else .687)
    end=L+.31
    half=W*.76
    decks=2 if pirate else 1
    top=D+decks*H
    for i in range(decks):
        z=D+i*H
        for j in range(6):
            zz=z+H*(j+.5)/6
            bloco(p,'Carvalho',front,0,zz,.28,2*half,H/6)
            bloco(p,main,end,0,zz,.34,2*half,H/6)
            for s,q in sideship:
                bloco(q,main,(front+end)/2,s*half,zz,end-front,.29,H/6)
        for s,q in sideship:
            for j in range(2 if compact else 3):
                window(q,front+(end-front)*(j+.5)/(2 if compact else 3),s*half,z+1.58,True,s)
            for x in [front,end]:bloco(q,edging,x,s*half,z+H*.5,.4,.44,H)
            for dz in [.16,H-.22]:bloco(q,edging,(front+end)/2,s*half,z+dz,end-front+.46,.68,.36)
            bloco(q,trim,(front+end)/2,s*half,z+H-.03,end-front+.6,.73,.113)
        for j in range(-1,2):window(p,end,half*.61*j,z+1.55,False,1)
        for dz in [.15,H-.14]:bloco(p,edging,end,0,z+dz,.6,2*half+.4,.32)
        for j in range(12):
            bloco(p,'Teca',(front+end)/2,(j-5.5)*half/6,z+H-.12,end-front+.45,half/6,.24)
        door(p,front-.16,-1,z)
        for j in [-1,1]:lamp(p,front-.41,-1+j*1.41,z+1.85)
        # Mesa de cartas, livros, cama, mapa e cadeiras, visíveis no corte.
        x=(front+end)*.5
        bloco(p,'Cerejeira',x,0,z+.95,2.72,1.38,.19)
        for a in [-1,1]:
            for b in [-1,1]:bloco(p,'Couro',x+a*1.2,b*.5,z+.45,.16,.16,.9)
        bloco(p,'Lona',x-.2,0,z+1.068,1.56,.93,.055)
        for j in range(3):bloco(p,['Anil','Bordô','Musgo'][j],x+.99,.23,z+1.14+.15*j,.44,.63,.14)
        if not compact:
            cot(p,end-1.6,-.91,z)
            for n in range(4):
                bloco(p,'Nogueira',front+1.07,.39,z+.22+n*.67,1.55,.59,.12)
                if n<3:
                    for j in range(7):bloco(p,rnd.choice(['Carmim','Verde','Corda','Couro','Anil']),front+.45+j*.21,.38,z+.52+n*.67,.192,.46,.46)
            for a in [-1,1]:bloco(p,'Couro',front+1.07+a*.79,.39,z+1.2,.14,.62,2.4)
        bloco(p,'Couro',x,1.44,z+1.92,2.16,.17,1.3)
        bloco(p,'Damasco',x,1.32,z+1.92,1.92,.16,1.08)
        for a,b,w in [(-.46,.15,.52),(-.35,-.11,.22),(.37,.23,.71),(.52,-.12,.33)]:
            bloco(p,'Teca',x+a,1.23,z+1.92+b,w,.027,.27,.004)
        stair(p,front-3.4,half-.95,z,H,1.68)
        if i:
            bloco(p,'Carvalho',front-1.8,half-.95,z-.17,3.7,1.99,.32)
            for a in [-1,1]:
                bloco(p,'Couro',front-3.48,half-.95+a*.87,z-H/2,.25,.23,H)
            rail(p,(front-3.5,half-2),(front,half-2),z,3,.81)
    for s in [-1,1]:
        rail(p,(front,s*half),(end,s*half),top,4)
        lamp(p,end,s*half,top+1.55)
        if not compact:
            bloco(p,'Couro',end-.31,s*(half-.53),D-.55,.57,.8,1.13)
    rail(p,(end,-half),(end,half),top,6)
    rail(p,(front,-half),(front,half-2),top,4)
    if not compact:
        for j in range(4):
            bloco(p,main,-L*.76,0,D+.18+j*.34,L*.22,W*1.23,.34)
        bloco(p,'Teca',-L*.76,0,D+1.4,L*.23,W*1.25,.2)
        for s in [-1,1]:rail(p,(-L*.87,s*W*.6),(-L*.65,s*W*.6),D+1.5,5)
        for i in range(6):bloco(p,'Teca',-L*.65+(5.5-i)*.29,-1,D+.25*i+.125,.3,1.68,.25)
def insignia(p,at,n,t,w,h):
    # Motivos em relevo acompanham a curvatura do pano.
    skull=['00011111000','00111111100','01111111110','01100110010','01100110010','00111011100','00011111000','00010101000','10000000001','11000000011','01110001110','00011111000','00111111100','11100000111','01000000010']
    anchor=['0000011100000','0000100010000','0000100010000','0000011100000','0000001000000','0001111111000','0000001000000','0000001000000','1000001000001','1110001000111','1100001000011','0110001000110','0011101011100','0001111111000','0000011100000','0000001000000']
    data=skull if pirate else anchor
    size=min(w*.39/len(data[0]),h*.64/len(data))
    for j,row in enumerate(data):
        for i,c in enumerate(row):
            if c=='0':continue
            u=(i-(len(row)-1)/2)*size
            f=.5+(j-(len(data)-1)/2)*size/h
            a=at(u,f)+n*.095
            bloco(p,'Bordô' if pirate else 'Ouro',*a,size*1.012,.155,size*1.01,.008,Quaternion((0,0,1),t))
def sail(p,x,z,w,h,emblem):
    t=math.radians(-43 if not compact else -46)
    ax=Vector((cos(t),sin(t),0))
    n=Vector((sin(t),-cos(t),0))
    o=Vector((x,0,z))+n*.55
    def at(u,f):return o+ax*u+n*(.21+sin(pi*f*.91)*h*.202)+Vector((0,0,-f*h))
    bar(p,'Couro',o-ax*(w*.5+.57),o+ax*(w*.5+.57),.36,.37)
    for i in range(-2,3):
        a=o+ax*(i*w*.242)
        bar(p,trim if compact else 'Cabo',a-ax*.12,a+ax*.12,.431,.43)
        bar(p,'Ouro' if compact else 'Corda',a+n*.17,a+n*.46+Vector((0,0,-.4)),.113)
    cols=14 if compact else 18
    cuts=[0,.08,.17,.35,.51,.69,.84,.93,1] if compact else [0,.155,.32,.49,.65,.83,1]
    for i in range(cols):
        a,b=[(v/cols-.5)*w for v in [i,i+1]]
        edge=min(i,cols-1-i)
        for j,(f,g) in enumerate(zip(cuts,cuts[1:])):
            if compact:stripe=(j in [1,6] or edge==0 and j in [2,5])
            else:stripe=edge in ([2,3] if pirate else [2])
            k=flag if stripe else rnd.choice(['Linho','Tecido','Linho','Lona'])
            def hem(u,v):
                return at(u,v)+Vector((0,0,-h*.055*(abs(u)/(w/2))**3*v))
            pts=[hem(u,v)+n*d for d in [-.055,.055] for v in [f,g] for u in [a,b]]
            pacote(p,k,pts,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],.012)
    if emblem:insignia(p,at,n,t,w,h)
    if compact:
        for i in [-1,1]:bloco(p,'Ouro',*at(i*w/2,1),.46,.45,.45)
def rig(root):
    vel=group(root,'Velame')
    for j,(x,top,w) in enumerate(masts):
        q=group(root,'Mastro '+str(j+1),(x,0,D))
        p=group(vel,'Aparelho '+str(j+1),(x,0,D))
        bloco(q,'Mogno',x,0,(D+.71)/2,.78,.78,D-.71)
        bloco(q,'Nogueira',x,0,D+1.1,.81,.81,2.2)
        bloco(p,'Cerejeira',x,0,(D+top-.95)/2,.705,.705,top-D-4.61)
        for z in [D+.19,D+1.83,top-4.09]:
            bloco(q if z<D+2 else p,trim,x,0,z,.94,.94,.23)
        crow=top-3.07
        if not compact or not j:
            bloco(p,'Couro',x,0,crow-.37,2.1,2.1,.46)
            bloco(p,edging,x,0,crow,2.94,2.94,.42)
            for i in [-1,1]:
                rail(p,(x-1.35,i*1.34),(x+1.35,i*1.34),crow+.19,3,.84)
                rail(p,(x+1.34*i,-1.35),(x+1.34*i,1.35),crow+.19,3,.84)
        bloco(p,'Couro',x,0,top-1.51,.318,.318,3.2)
        bloco(p,'Ouro',x,0,top,.42,.42,.32)
        for i in range(8 if not compact else 5):
            bloco(p,flag,x+.25+i*.45,.175*sin(i*1.32),top-.59-.13*(i//2),.48,.26,max(.28,1.02-.19*max(0,i-4 if not compact else i-2)))
        if compact:sail(p,x,top-4.52,w,6.37 if j==0 else 5.6,True)
        else:
            sail(p,x,top-4.59,w*.89,4.24 if pirate else 3.86,False)
            sail(p,x,top-9.46 if pirate else top-9.12,w,7.26 if j==1 else 5.8,not pirate or j==1)
        for s in [-1,1]:
            runoff=(3.9 if compact else 5.65) if s<0 else -1.65
            narrow=compact and j==1 and s<0
            if narrow:runoff=2.64
            a=Vector((x+runoff,s*(W-.18),D+.21))
            b=Vector((x+(.72 if s<0 else -.24),s*.42,crow-.3))
            if compact and j:
                b=Vector((x+.16,s*.19,crow-.23))
                bloco(p,'Ouro',x,0,crow-.23,1.37,.94,.21)
            num=3 if compact else 4
            spread=1.18 if narrow else 2.68
            for i in range(num):
                u=i/(num-1)-.5
                c=a+Vector((u*spread,0,0))
                bar(p,'Cabo',c,b+Vector((u*.91,0,0)),.099 if compact else .117)
                bloco(p,'Ouro' if compact else 'Nogueira',*c,.29,.53,.54)
            count=int((b-a).length/.74)
            for i in range(1,count):
                f=i/count
                v=a.lerp(b,f)
                dx=Vector(((spread*(1-f)+.91*f)*.5+.036,0,0))
                bar(p,'Corda',v-dx,v+dx,.079)
    p=group(root,'Gurupés')
    a=Vector((-L+2.3,0,D+.22))
    b=Vector((-L*1.31,0,D+(3.38 if compact else 4.3)))
    bar(p,'Nogueira',a,b,.62,.63)
    for i in range(7):
        v=a.lerp(b,i/6)
        bar(p,trim if i==6 else 'Couro',v-(b-a).normalized()*.13,v+(b-a).normalized()*.13,.73,.74)
    bar(p,trim,(-L+1,0,D-1),b,.125)
    start=Vector((masts[0][0],0,masts[0][1]-3.38))
    bar(vel,'Cabo',b,start,.108)
    if compact:bar(vel,'Cabo',b.lerp(a,.38),(-5.3,0,D+.58),.11)
    else:
        u=b.lerp(start,.14)
        v=b.lerp(start,.72)
        end=Vector((v.x-1.6,0,u.z-.72))
        bar(vel,'Cabo',end,b.lerp(a,.41),.098)
        if not pirate:
            v1=b.lerp(a,.17)
            v2=b.lerp(a,.68)
            for j in range(8):
                pt=v1.lerp(v2,(j+.5)/8)
                length=.4+j*.26
                bloco(vel,flag if j==5 else 'Linho',pt.x,0,pt.z-length/2,(v2.x-v1.x)/8,.194,length)
            bar(vel,'Cabo',v2-Vector((0,0,2.19)),a,.09)
        for i in range(12):
            left=u.lerp(v,i/12)
            right=u.lerp(v,(i+1)/12)
            d=u.lerp(end,i/12)
            e=u.lerp(end,(i+1)/12)
            if i==0:d.z-=.045
            poly(vel,'Vela de estai',flag if i in [9,10] else 'Lona',[(m.x,m.z) for m in (left,right,e,d)],0,.116,.015)
    bar(vel,'Cabo',(masts[-1][0],0,masts[-1][1]-3.1),(L,0,D+3.4),.104)
    for (x,h,_),(x2,h2,_) in zip(masts,masts[1:]):bar(vel,'Cabo',(x,0,h-3.5),(x2,0,h2-2),.094)
def vessel(n):
    global pirate,compact,L,W,H,rows,D,flag,main,edging,trim,masts,batches,small,walls,sideship
    batches={}
    pirate=n=='galeao_pirata'
    compact=n=='navio_creme'
    small=True
    L,W,H,rows=(13.5,4.6,3.1,12) if compact else (24.6,6.25,3.14,18)
    D=H*(rows//6)
    flag='Bordô' if pirate else 'Ultramar'
    main='Siena' if pirate else 'Casco'
    edging='Ouro' if pirate else 'Anil'
    trim='Ouro'
    masts=[(-5.3,21,9.27),(4.7,19.73,8.43)] if compact else [(-12.95,31,10.75),(0,33.67,12.92),(12.45,30.16,10.15)]
    root=begin(n,1)
    walls=[(-1,group(root,'Lateral removível')),(1,group(root,'Costado de bombordo'))]
    sideship=[(-1,group(root,'Cabine removível')),(1,group(root,'Galeria de popa'))]
    hull(root)
    quarters(root)
    rig(root)
    flush()
    # Oculte as três coleções no Outliner para ver a seção longitudinal.
    for idx,title in enumerate(['Velame','Lateral removível','Cabine removível'],1):
        section=bpy.data.objects[title]
        layer=bpy.data.collections.new(f'{idx:02d} • {title}')
        col.children.link(layer)
        for ob in [section,*section.children_recursive]:
            layer.objects.link(ob)
            col.objects.unlink(ob)
    save(L*2.24,(-L*.126,0,masts[0][1]/2),-21,11)
for n in ['navio_creme','galeao_naval','galeao_pirata']:
    if not args or n in args:vessel(n)
