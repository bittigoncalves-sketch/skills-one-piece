"""Reconstrução modular de Shells Town. Rodar no Blender em segundo plano."""
import bpy, sys, math, random, json
from pathlib import Path
from math import sin, cos, pi, sqrt, atan2, radians
from mathutils import Vector

# Shells Town, 20/12/2026. Consulte ../PROCESSO.md para comparar as três vistas de origem.
# A leitura das imagens foi visual. As dimensões abaixo são escolhas de modelagem em metros.
# Este gerador substitui os modelos e grava a ilha antes da inclusão do mar por mar.py.
assert bpy.app.background
ROOT=Path(__file__).resolve().parents[1]
# A semente fixa a sequência inteira. Uma nova chamada a R ou pick também altera
# as escolhas posteriores, inclusive a posição das árvores e a cor das casas.
random.seed(153)
R=random.uniform
pick=random.choice
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.view_settings.view_transform='Standard'
scene.world=bpy.data.worlds.new('Luz do céu')
scene.world.color=(.65,.77,1)
library={}
materials={}
# As cores ficam nos vértices, inclusive no GLB. Um material por acabamento.
def material(name):
    if name not in materials:
        m=bpy.data.materials.new(name)
        m.use_nodes=True
        nt=m.node_tree
        shader=nt.nodes.get('Principled BSDF')
        shader.inputs['Roughness'].default_value={'Metal':.43,'Vidro':.24,'Madeira':.72}.get(name,.93)
        shader.inputs['Specular IOR Level'].default_value=.25
        col=nt.nodes.new('ShaderNodeVertexColor')
        col.layer_name='Cor'
        col.location=(-530,300)
        nt.links.new(col.outputs[0],shader.inputs['Base Color'])
        materials[name]=m
    return materials[name]

# Os códigos hexadecimais aproximam a paleta das imagens. A conversão linear
# permite modular a luminosidade antes de gravar a cor nos cantos das faces.
def rgb(color):
    if isinstance(color,str):
        return tuple(((int(color[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))
    return color
def tone(c,k):
    return tuple(min(1,v*k) for v in rgb(c))
def jitter(c,a=.1):
    return tone(c,R(1-a,1+a))
# Cada modelo tem uma coleção de destino. Dentro dele, part reúne volumes do
# mesmo acabamento em uma malha editável, por exemplo todas as tábuas da porta.
def asset(name,category):
    global parts
    parts={}
    library[name]=(category,parts)
def part(name,finish='Pedra'):
    global verts,faces,colors
    verts,faces,colors=parts.setdefault((name,finish),([],[],[]))
# Os índices de cada sólido são locais. O deslocamento mantém as faces ligadas
# aos seus próprios vértices quando vários sólidos se juntam na mesma parte.
def solid(points,polys,c,shades=None):
    offset=len(verts)
    verts.extend(points)
    for i,f in enumerate(polys):
        faces.append(tuple(offset+v for v in f))
        colors.extend([(*tone(c,shades[i] if shades else 1),1)]*len(f))
# Os dois contornos precisam da mesma ordem e quantidade de pontos. Inverter a
# tampa inferior mantém as normais das duas tampas apontadas para fora.
def loft(a,b,c,noise=0):
    n=len(a)
    solid(a+b,[tuple(reversed(range(n))),tuple(range(n,2*n))]+
          [(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,
          [.73,1.05]+[R(1-noise,1+noise) if noise else 1 for _ in range(n)])
# cut corta os quatro cantos em planta. ratio em box regula a largura do topo.
# O recorte substitui quinas muito duras em falésias, copas, paredes e parapeitos.
def rect(x,y,z,w,d,angle=0,cut=0):
    a,b=w/2,d/2
    k=min(a*.95,b*.95,cut)
    xy=[(-a,-b),(a,-b),(a,b),(-a,b)] if not k else [
        (-a+k,-b),(a-k,-b),(a,-b+k),(a,b-k),(a-k,b),(-a+k,b),(-a,b-k),(-a,-b+k)]
    return [(x+u*cos(angle)-v*sin(angle),y+u*sin(angle)+v*cos(angle),z) for u,v in xy]
def box(x,y,z,w,d,h,c,angle=0,cut=0,ratio=1):
    # z é sempre a cota inferior
    loft(rect(x,y,z,w,d,angle,cut),rect(x,y,z+h,w*ratio,d*ratio,angle,cut),c)
def pole(x,y,z,r,h,c,n=10,r2=None):
    def ring(z,r):return [(x+r*cos(i*2*pi/n),y+r*sin(i*2*pi/n),z) for i in range(n)]
    loft(ring(z,r),ring(z+h,r if r2 is None else r2),c,.06)
# Construí a seção transversal com dois vetores perpendiculares ao eixo da viga.
# Para uma viga quase vertical, uso X como referência para evitar produto vetorial nulo.
def beam(a,b,w,c,d=None):
    a,b=Vector(a),Vector(b)
    v=(b-a).normalized()
    u=v.cross(Vector((0,0,1)) if abs(v.z)<.98 else Vector((1,0,0))).normalized()
    t=v.cross(u)
    u*=w/2
    t*=(d or w)/2
    loft([tuple(p) for p in (a-u-t,a+u-t,a+u+t,a-u+t)],
         [tuple(p) for p in (b-u-t,b+u-t,b+u+t,b-u+t)],c)

wood='865039'
dark='443134'
ink='17273b'
glass='244055'
gold='da9f49'
cream='fff0c9'
stone='b9a784'
# Fachadas nos quatro lados, porta voltada para -Y.
# Na frente, out positivo aponta para o mar. Ao rodar o conjunto, a mesma janela
# serve nas laterais e nos fundos sem recalcular cada posição manualmente.
def facade(angle,dist):
    def put(x,out,z,w,d,h,c):
        box(x*cos(angle)+(dist+out)*sin(angle),x*sin(angle)-(dist+out)*cos(angle),z,w,d,h,c,angle)
    return put
def window(f,x,z,w,h,trim,shutter=False):
    f(x,.025,z-.12,w+.27,.10,h+.23,trim)
    f(x,.084,z,w,.08,h,ink)
    f(x,.129,z+.07,w-.15,.03,h-.14,glass)
    f(x,.16,z-.12,w+.42,.38,.15,tone(trim,1.15))
    f(x,.16,z+h,w+.27,.19,.11,tone(trim,.82))
    f(x,.16,z,.065,.07,h,trim)
    f(x,.16,z+h*.66,w,.07,.065,trim)
    if shutter:
        for s in [-1,1]:
            for i in range(3):
                f(x+s*(w/2+.25),.10,z+i*h/3,.32,.10,h/3-.03,'447877')
def door(f,x,trim):
    f(x,.04,.05,1.88,.18,2.93,trim)
    f(x,.14,.08,1.56,.12,2.68,dark)
    for i in range(6):
        f(x+(i-2.5)*.235,.208,.16,.224,.075,2.5,jitter(wood,.24))
    for z in [.4,2.34]:
        f(x,.265,z,1.42,.08,.12,dark)
    f(x+.43,.32,1.29,.14,.14,.17,gold)
    f(x,.24,0,2.06,.72,.17,tone(trim,.86))
    f(x,.21,2.87,2.15,.56,.17,trim)

# Campos de cada variante em ordem de leitura
# nome, parede, telhado, largura, profundidade, altura da parede e tipo de cobertura.
# 0 recebe platibanda, 1 recebe um volume recuado e 2 tem planos inclinados com nervuras.
# As dimensões totais, incluindo saliências e chaminés, estão em ../INVENTARIO.md.
houses=[
 ('casa_marfim','fff3d6','80736a',8.2,7.2,5.7,0),
 ('casa_lima','e2e79d','b38a53',7.7,7.1,5.1,1),
 ('casa_rosa','f8d8c6','c45031',8.5,7.4,6.1,2),
 ('casa_menta','c7e3cd','637780',7.4,7.1,6.6,0),
 ('casa_ocre','f4d479','dd7135',7.9,7.5,5.9,2),
 ('casa_perola','ecece2','ae6044',7.6,7,4.9,1),
 ('sobrado_celeste','d9e8e7','708086',8.4,7.3,8.3,0),
 ('sobrado_palha','f8e6aa','ac4833',7.6,7.2,8,2),
 ('casa_do_cais','f6e4c5','997a65',6.4,6,4.4,1)]
for idx,(name,wall,roof,w,d,h,style) in enumerate(houses):
    asset(name,'Casario')
    trim=tone(wall,.74)
    part('Reboco')
    box(0,0,0,w,d,h,wall,cut=.095)
    box(0,0,0,w+.17,d+.17,.34,trim,cut=.1)
    box(0,0,h-.24,w+.21,d+.21,.23,trim)
    for a in range(4):
        span,dist=(w,d/2) if a%2==0 else (d,w/2)
        f=facade(a*pi/2,dist)
        part('Cantaria')
        for s in [-1,1]:
            for i in range(4):
                f(s*(span/2-.32),.012,.36+i*.38,.58 if i%2 else .42,.055,.345,jitter(trim))
        for i in range(9):
            f(R(-span*.42,span*.42),.004,R(.4,h-.55),R(.21,.63),.016,R(.12,.34),jitter(wall,.15))
        part('Esquadrias','Vidro')
        for x in [-span*.29,span*.29]:
            window(f,x,h-2.49,1.01,1.41,trim,idx in (1,5,7) and a==0)
        # Uma segunda faixa de janelas diferencia os sobrados quando vistos do mar.
        if h>7:
            for x in [-span*.31,span*.31]:window(f,x,1.46,.94,1.24,trim)
        if a==0:
            part('Porta','Madeira')
            door(f,0,trim)
            if h>7:window(f,0,h-2.49,1.03,1.41,trim)
    part('Cobertura')
    box(0,0,h,w+.62,d+.62,.22,tone(roof,.66),cut=.08)
    box(0,0,h+.22,w+.67,d+.67,.26,roof,cut=.075)
    box(0,0,h+.48,w-.16,d-.16,.12,tone(roof,1.32))
    if style==2:
        box(0,0,h+.58,w-.82,d-.82,.57,roof,ratio=.78)
        box(0,0,h+1.15,w-2.31,d-2.31,.12,tone(roof,1.13))
        for i in range(-9,10):
            for s in [-1,1]:
                beam((i*.38,s*(d-.83)/2,h+.59),(i*.29,s*(d-.83)*.39,h+1.14),.057,jitter(roof,.27))
    elif style:
        box(-.7,.42,h+.57,w*.46,d*.59,.42,roof)
        box(-.7,.42,h+.99,w*.46+.12,d*.59+.12,.1,tone(roof,1.17))
    if idx in [0,2,6]:
        part('Chaminé')
        box(w*.3,2,h+.52,.78,.86,1.36,wall)
        box(w*.3,2,h+1.88,.97,1.06,.2,trim)
        box(w*.3,2,h+2.08,.56,.63,.014,dark)

def flag(x,y,z,s=1):
    part('Bandeira','Madeira')
    pole(x,y,z,.093*s,3.85*s,dark)
    pole(x,y,z+3.84*s,.14*s,.16*s,gold)
    for i in range(6):
        a=i*.38*s
        beam((x+a,y+.18*sin(i*1.3)*s,z+(3.11-.027*i)*s),
             (x+a+.38*s,y+.18*sin((i+1)*1.3)*s,z+(3.11-.027*(i+1))*s),
             .071*s,'203754',1.17*s)

def barracks(name,w,d,h):
    asset(name,'Fortaleza')
    part('Alojamentos')
    box(0,0,0,w,d,h,'e4e5d9',cut=.38)
    box(0,0,0,w+.2,d+.2,.6,'a7a58f')
    box(0,0,h,w+.5,d+.5,.35,'516779')
    box(0,0,h+.35,w+.13,d+.13,.3,'adbcbf')
    for i in range(4):
        span,dist=(w,d/2) if i%2==0 else (d,w/2)
        f=facade(i*pi/2,dist)
        part('Vigias')
        n=round(span/3)
        for j in range(n):window(f,span*((j+.5)/n-.5),h-2.77,1.06,1.44,'aebcbf')
        if not i:door(f,0,'b6b39e')
    part('Posto de vigia')
    box(0,0,h+.65,4.6,4.6,2.85,'ede9d5')
    box(0,0,h+3.5,4.98,4.98,.35,'687b83')
    for i in range(4):
        facade(i*pi/2,2.3)(0,.01,h+1.4,1.1,.08,1.38,ink)
    flag(0,0,h+3.85)
barracks('quartel',18,10,6)
barracks('guarita',7,7,5.7)

# O perfil afunilado e as varandas foram lidos sobretudo na referência oblíqua.
# b e top são raios. h mede o corpo sem mirante e n_gallery conta pares de passarelas.
def tower(name,b,top,h,n_gallery):
    asset(name,'Fortaleza')
    N=40
    scale=h/35
    # A potência 1,53 estreita mais a base que o topo. O mesmo perfil posiciona
    # blocos, vigias, passarelas e relevo, evitando um cilindro de raio constante.
    def radius(z):return top+(b-top)*(1-z/h)**1.53 if z<h else top
    def pt(a,z,o=0):
        r=radius(z)+o
        return (r*sin(a),-r*cos(a),z)
    def wedge(a,t,z,q,c,off=0):
        # Dois arcos no plano horizontal delimitam a faixa da parede.
        def row(v):
            return [pt(a,v,off),pt(t,v,off),pt(t,v,-1.35),pt(a,v,-1.35)]
        loft(row(z),row(q),c)
    part('Alvenaria azul')
    levels=round(h/1.58)
    for j in range(levels):
        z=h*j/levels
        q=h*(j+1)/levels
        for i in range(N):
            a,t=(i-.5)*2*pi/N,(i+.5)*2*pi/N
            color=jitter(pick(['5794ae','609fb4','609fb4','65a1b8','528aa9','5494b1']),.09)
            wedge(a,t,z,q,color)
        if j%3==0:
            pole(0,0,z,radius(z)-.97,.25,'426481',N)
    part('Embasamento')
    pole(0,0,0,b+.55,1.13,'456080',N,b+.24)
    pole(0,0,1.12,b+.24,.26,'77a7b8',N)
    part('Vigias','Vidro')
    for i in range(0,N,4):
        for j in range(3 if n_gallery==3 else 2):
            z=4+j*h*.225+((i//4)%3)*.73
            f=facade(i*2*pi/N,radius(z))
            f(0,-.25,z,1.29,.61,1.91,'34617c')
            f(0,.062,z+.13,.98,.095,1.63,ink)
            f(0,.155,z,1.31,.27,.18,'abc1bb')
            f(0,.127,z+.14,.094,.085,1.48,'4b788c')
    part('Entrada','Madeira')
    door(facade(0,b),0,'61839a')
    # Passarelas escalonadas, com guarda-corpo e mãos francesas.
    for j in range(n_gallery):
        for side in (-1,1):
            z=(.13+j*.249+(.093 if side==1 else 0))*h
            a0=.13 if side<0 else .33
            count=19
            def walkway(k,o,up=0):
                return pt(side*(a0+2.45*k/count),z+k*.131+up,o)
            part('Passarela %d%s'%(j+1,'E' if side<0 else 'D'),'Madeira')
            for k in range(count):
                xy=[(k,-.42),(k,1.68),(k+1,1.68),(k+1,-.42)][::side]
                # Os montantes sobem a partir da superfície inclinada.
                loft([walkway(i,o) for i,o in xy],[walkway(i,o,.38) for i,o in xy],jitter('674136'))
                for u in [.47,1.46]:
                    beam(walkway(k,1.58,u),walkway(k+1,1.58,u),.115,'4c3430')
                for m in range(3):
                    v=k+m/3
                    beam(walkway(v,1.58,.36),walkway(v,1.58,1.48),.084,'3d3030')
                if k%2==0:
                    beam(walkway(k,-.57,-1.41),walkway(k,1.42,.05),.23,dark)
            beam(walkway(count,1.58,.35),walkway(count,1.58,1.48),.1,dark)
            for v in (0,count):
                beam(walkway(v,-.18,1.46),walkway(v,1.58,1.46),.11,dark)
    part('Coroa verde')
    pole(0,0,h-.52,top+.51,.6,'48725b',N)
    pole(0,0,h,top+.7,1.21,'9ccd75',N)
    for i in range(20):
        a=i*pi/10
        box((top-.28)*sin(a),-(top-.28)*cos(a),h+1.2,top*.19,1.96,.54,jitter('a7d775'),a)
    part('Mirante dourado')
    for z,w,depth,c in [(0,5.9,2.92,'f3c569'),(2.92,6.13,.27,'9b6932'),(3.19,3.78,1.32,'ffd574'),(4.51,4,.24,gold)]:
        box(0,0,h+1.21+z*scale,w*scale,w*scale,depth*scale,c,cut=.11)
    for i in range(4):
        facade(i*pi/2,2.95*scale)(0,.01,h+1.21,1.3*scale,.08,1.87*scale,ink)
    flag(0,0,h+1.21+4.75*scale,scale*1.1)
    part('Insígnia','Metal')
    # Converto o deslocamento horizontal em ângulo para a insígnia acompanhar a curva.
    # Os dois afastamentos dão um contorno escuro e um segundo traço azul em relevo.
    def emblem(x,z,offset):
        z=h*(.86+z/35)
        return pt(x*scale/top,z,offset)
    for s in [-1,1]:
        for offset,th,col in [(.15,.61,'133258'),(.39,.31,'2077a4')]:
            def line(x,z,u,v):
                beam(emblem(x*s,z,offset),emblem(u*s,v,offset),th*scale,col)
            for i in range(12):
                def arc(t):return (t*4.1,1.94*4*t*(1-t))
                line(*arc(i/12),*arc((i+1)/12))
            line(0,0,0,-1)
            line(0,-.76,1.83,-.76)
            line(1.83,-.76,2.22,-1.24)
            line(1.04,-.76,1.04,-1.65)
            line(.79,-1.65,1.29,-1.65)
tower('torre_principal',19.4,11.2,35,3)
tower('torre_leste',12.3,7.1,20.7,2)

# A faixa de mata molda a silhueta nas duas encostas. Cada variante altera
# os três tons, o número de agrupamentos periféricos e a altura do volume central.
for k,(name,base,leaf,light) in enumerate([
        ('arvore_turquesa','145662','228b87','48c697'),
        ('arvore_esmeralda','125463','258f7b','6ecc91'),
        ('arvore_azul','164c60','187589','3eb5a3')]):
    asset(name,'Vegetação')
    part('Tronco','Madeira')
    pole(0,0,0,.55,4.4,wood,8,.32)
    for i in range(5):
        a=i*pi*.4
        beam((0,0,1.98),(1.9*cos(a),1.9*sin(a),4.38),.32,jitter(wood))
        beam((0,0,.22),(.87*cos(a),.87*sin(a),.17),.31,dark)
    part('Copa','Folhagem')
    # Volumes em degraus com folhagem mais clara no topo.
    for i in range(7+k):
        a=i*2*pi/(7+k)
        r=R(1.69,2.48)
        x,y=r*cos(a),r*sin(a)
        z=R(3.05,3.95)
        box(x,y,z,2.82,2.72,1.53,jitter(base,.22),cut=.32)
        box(x*.95,y*.95,z+1.29,2.71,2.49,R(1.14,1.85),jitter(leaf,.24),cut=.27)
        box(x*.88,y*.88,z+2.41,2.03,2.12,R(.73,1.23),jitter(light,.25),cut=.21)
    box(0,0,3.61,4.72,4.18,3.94,leaf,cut=.39)
    box(.41,-.24,6.65,3.53,3.61,1.63+k*.34,light,cut=.26)
    box(-.9,.83,7.34,1.98,2.3,1.42,jitter(light),cut=.21)

asset('arbusto','Vegetação')
part('Folhas','Folhagem')
for i in range(7):
    x,y=R(-1.3,1.3),R(-1,1)
    box(x,y,0,1.6,1.48,R(.8,2.1),jitter(pick(['799a44','98b849','57975b']),.22),cut=.24)
asset('rochedo','Costa')
part('Afloramento')
for x,y,z in [(0,0,3.2),(-2,-.3,2.5),(2,-1.3,1.5),(-.8,-2,1.4)]:
    box(x,y,0,3.61,3.81,z,jitter(stone),R(-.18,.18),.53,.84)

asset('bastiao','Fortaleza')
part('Torre de pedra')
box(0,0,0,8,8,8.4,'c3b28b',cut=.44,ratio=.94)
box(0,0,8.4,8.05,8.05,1,'decca3',cut=.26)
for i in range(4):
    f=facade(i*pi/2,3.83)
    f(0,.042,5.05,.6,.27,1.62,'514f43')
    f(0,.176,5.05,.31,.04,1.52,ink)
box(0,0,9.4,3.3,3.3,1.37,'e4dfc7')
flag(0,0,10.77)

asset('muralha','Fortaleza')
part('Muro de guarda')
box(0,0,0,10,2.84,5.14,'b9ac81',ratio=.99)
box(0,0,5.14,10,3.1,.39,'dfcfa5')
for s in [-1,1]:
    for j in range(4):
        for i in range(5):
            box((i-2)*2,s*1.42,j*1.27,1.99,.08,1.25,jitter('c5bb94'))
    for i in range(3):
        box((i-1)*3.5,s*1.18,5.53,1.95,.65,.85,'b4ab7e')
asset('portal','Fortaleza')
part('Pórtico')
for s in [-1,1]:
    box(s*4.1,0,0,2.76,4.18,6.38,'cec29e',cut=.21)
    box(s*4.1,0,6.38,3.12,4.44,.65,'e4d299')
    for i in range(6):box(s*2.86,-1.97,i*.77,.63,.4,.74,jitter('e8daab'))
box(0,0,4.62,6.23,4,1.86,'94805c')
box(0,0,6.48,6.84,4.3,.51,'dcc598')
box(0,-2.01,4.96,3.3,.22,1.15,'224359')
for x in [-1,0,1]:box(x,-2.2,5.29,.35,.23,.43,gold)
# Cada módulo liga duas ruas. O pivô marca o centro do primeiro espelho.
rise,run=5.5,10.65
for name,dx in [('escada_oeste',-4),('escada_leste',4),('escada_reta',0)]:
    asset(name,'Vias')
    part('Degraus')
    # Os degraus permanecem paralelos à fachada. Variar o centro X com t produz
    # o desvio de 4 m sem alterar a chegada ao próximo piso em Y e Z.
    length=run
    ang=0
    for j in range(26):
        t=(j+.5)/26
        h=(j+1)*rise/26
        box(dx*t,run*t,0,4.41,length/26+.007,h-.105,jitter('c8b58f'),ang)
        box(dx*t,run*t,h-.105,4.49,length/26+.044,.105,jitter('f4dfbb'),ang)
        if j%2==0:
            for s in [-1,1]:
                u=(j+1)/26
                box(dx*u+s*2.37*cos(ang),run*u+s*2.37*sin(ang),0,.56,length/13,h+.36,jitter('cbb793'),ang)
# Batel da vista costeira com quilha, dois panos curvos e cordame.
asset('batel','Costa')
part('Casco','Madeira')
for i in range(4):
    def hull(j):
        w=.72+j*.247
        return [(u*w,v*(2.1+.34*j),.34*j+.28*abs(v)**3) for u,v in
                [(0,-1),(.83,-.69),(1,.18),(.76,.87),(-.76,.87),(-1,.18),(-.83,-.69)]]
    loft(hull(i),hull(i+1),[dark,wood,'9d6138',dark][i])
part('Convés','Madeira')
for j in range(9):
    box(0,-2.1+j*.565,1.65,2.06 if j in [0,8] else 2.68,.56,.09,jitter('b67c48'))
part('Mastro e cabos','Madeira')
pole(0,0,1.59,.133,7.5,wood)
for h in [3,8]:beam((-3,0,h),(3,0,h),.18,dark)
for s in (-1,1):
    beam((s*1.15,.1,1.7),(0,0,9),.051,dark)
    beam((s*2.93,0,7.99),(s*1.25,.2,1.75),.036,wood)
part('Velas','Tecido')
for s in (-1,1):
    for i in range(9):
        # A senoide retorna a zero nas vergas e desloca o centro da vela para a frente.
        def sail(j):
            v=j/9
            return rect(s*1.41,-.93*sin(pi*v),3.09+4.84*v,2.53-.23*v,.071)
        loft(sail(i),sail(i+1),cream)
flag(0,0,8.46,.49)

# Contorno fechado por nível. O lado norte prolonga os cortes da fachada.
# (oeste, leste, largura do trecho urbano oeste/leste, fundo)
bounds=[(-95,116,-71,77,101),(-91,105,-67,70,98),(-88,93,-66,68,95),
        (-84,85,-63,62,92),(-80,81,-59,59,89),(-76,77,-56,57,86),
        (-71,71,-54,54,83),(-66,66,-53,53,80)]
# A frente e o piso de cada patamar são referências para casas e escadas.
# O maciço começa 5 cm dentro do nível anterior, exceto na base submersa.
def platform(j):
    left,right,x1,x2,back=bounds[j]
    y=-56+12*j
    z=4+rise*j
    low=-3 if not j else z-rise-.05
    color=['9a896d','bba681','bfab82','b8a476','bbaa78','bcac7e','bdae7f','b6aa79'][j]
    asset('patamar_%02d'%j,'Relevo')
    part('Maciço')
    ring=[(x1,y),(x2,y),(right-9,y+10),(right,y+23),(right,back-20),
          (right-18,back), (left+19,back),(left,back-18),(left,y+22),(left+7,y+9)]
    # A primeira versão deixava quinas de seis bastiões sem apoio. O contorno
    # específico do planalto alcança os cantos das bases medidos por apoio.py.
    if j==7:
        ring=[(-60,y),(60,y),(65.8,33),(66,44),(66,72),(60,80),
              (-60,80),(-66,72),(-66,44),(-65.8,33)]
    loft([(x,v,0) for x,v in ring],[(x,v,z-low) for x,v in ring],color,.09)
    part('Pavimento')
    h=z-low
    surface='cdba94' if j==7 else 'd4c295'
    for k,((x,v),(u,w)) in enumerate(zip(ring,ring[1:]+ring[:1])):
        a=atan2(w-v,u-x)
        length=math.hypot(w-v,u-x)
        n=round(length/(2.79 if k==0 else 5.2))
        if k==0:
            for i in range(n):
                t=(i+.5)/n
                box(x+t*(u-x),v+.26,h-.37,length/n-.018,.61,.386,jitter('e3cca1'))
                box(x+t*(u-x),v+.81,h-.14,length/n-.018,.52,.145,jitter(surface))
                for m in range(3):
                    box(x+t*(u-x),v-.003,h-.4-(m+1)*1.49,length/n-.016,.054,1.46,jitter(color,.17))
            continue
        part('Falésia')
        for i in range(n):
            t=(i+.5)/n
            d=R(3.45,7)
            xx,yy=x+t*(u-x),v+t*(w-v)
            height=h+R(-.76,.41)
            box(xx,yy,-.09,length/n*1.31,d,height,jitter(color,.24),a,.41,R(.74,.96))
            if i%2:
                box(xx+d*.38*sin(a),yy-d*.38*cos(a),-.03,length/n*.87,d*.57,height*.62,jitter(color,.25),a,.23,.77)
            for m in range(3):
                off=d*.421
                box(xx+off*sin(a),yy-off*cos(a),R(.2,height-.76),R(.63,1.59),.27,.48,jitter(color,.26),a)
    if j:
        part('Caminho')
        for i in range(100):
            box(R(x1+1,x2-1),R(y+1.22,y+11.66),h-.026,R(.41,1.23),R(.33,.78),.03,jitter(surface,.27),cut=.047)
    return low
lows=[platform(j) for j in range(8)]

# Distribuição em metros. Cada linha vira uma raiz independente na montagem.
places=[]
def add(name,x,y,z,angle=0,size=1):
    places.append((name,x,y,z,angle,(size,)*3 if isinstance(size,(float,int)) else size))
for j,low in enumerate(lows):add('patamar_%02d'%j,0,0,low)
for j in range(7):
    y,z=-50+j*12,4+rise*j
    # Ruas desencontradas, com patamares que permitem mudar a direção da subida.
    # Cada tripla dá o centro X das vias oeste, central e leste. Mudar a tripla
    # também redistribui os lotes, pois o intervalo livre é calculado entre vias.
    lanes=[(-34,-4,37),(-38,-2,32),(-35,4,34),(-31,1,38),
           (-33,-4,34),(-36,-2,31),(-33,0,34)][j]
    for k,center in enumerate(lanes):
        s=1 if (j+k)%2 else -1
        straight=(j,k) in [(6,1),(2,2),(4,0),(1,1)]
        add('escada_reta' if straight else ('escada_leste' if s>0 else 'escada_oeste'),
            center if straight else center-2*s,y+6-run,z)
    # Os vazios entre as vias acomodam de uma a três fachadas.
    left,right=bounds[j][2:4]
    edges=[(left+.3,lanes[0]-5),(lanes[0]+5,lanes[1]-5),
           (lanes[1]+5,lanes[2]-5),(lanes[2]+5,right-.3)]
    for i,(start,end) in enumerate(edges):
        length=end-start
        count=int(length/9.05)
        if length/count>=12.5 and length/(count+1)>8.6:count+=1
        span=length/count
        for k in range(count):
            pool=[0,1,2,2,3,4,5,6,7] if j<4 else [0,0,1,1,3,3,5,6]
            idx=pick(pool) if span>=9.2 else pick([1,3,5,7,8])
            if j==0 and i==1 and k==1:idx=2
            if j==1 and i==2 and k==0:idx=6
            # Quebra repetições na frente sem mudar a distribuição da rua.
            idx={(0,0,0):1,(0,2,0):5,(0,3,0):4,(1,1,1):3,(1,1,2):5,
                 (1,3,2):1,(2,3,1):6,(4,1,1):5,(6,1,0):1,(6,2,0):3}.get((j,i,k),idx)
            if k>0 and idx==anterior:
                idx=(idx+3)%8
            anterior=idx
            x=start+(k+.5)*span
            w=houses[idx][3]
            # O lote limita a largura. A folga acomoda a projeção do telhado e o pequeno
            # giro da casa. O teste de interseção é feito depois com as malhas inteiras.
            sx=min((span-1.23)/w,R(.98,1.16))
            sy=R(.87,.98)
            add(houses[idx][0],x,y+R(-.62,1.35),z,R(-.062,.062),(sx,sy,R(.91,1.17)))
            if k>0 and R(0,1)<.63:
                add('arbusto',x-.5*span,y+R(-3,3),z,R(-.5,.5),.37)
# Fortificação no planalto
add('torre_principal',-10.4,52.6,42.5)
add('torre_leste',21.7,59.95,42.5)
add('portal',0,30.12,42.5)
for s in [-1,1]:
    for i in range(5):add('muralha',s*(10.31+i*9.94),30.14,42.5)
    for x,y in [(55,34.3),(61,49),(56,71)]:
        add('bastiao',x*s,y,42.5)
    for x,y,a,l in [(58,41.65,68,1.18),(61,57,90,1.2),(59,65,117,.9)]:
        add('muralha',x*s,y,42.5,s*radians(a),(l,1,1))
    add('quartel',s*40.9,43.6,42.5)
    add('guarita',s*44,61,42.5,-s*pi*.5)
    for i in range(5):add('muralha',s*(5.12+i*10.18),74.5,42.5,pi,(1.025,1,1))
    for i in range(5):add('arbusto',s*(8+9*i),28.34,42.5,R(-1,1),R(1.03,1.48))

# Bosques nas faixas de terra visíveis entre níveis sucessivos
trees=['arvore_turquesa','arvore_esmeralda','arvore_azul']
for s in [-1,1]:
    for j in [3,4,5,6]:
        # Na diagonal do penhasco, as árvores se alinham à borda de cada corte.
        x1=abs(bounds[j][2 if s<0 else 3])
        x2=abs(bounds[j][0 if s<0 else 1])-9
        for i in range(3):
            x=x1+1.85+i*5.14
            if x>x2-1:continue
            y=-56+j*12+10*(x-x1)/(x2-x1)+R(1,2.2)
            add(pick(trees),s*x,y,4+j*rise,R(-1,1),R(.87,1.25))
    for j in range(2,7):
        x=bounds[j][1 if s==1 else 0]
        for k in range(4):
            # O ponto inicial foi recuado até Y = 39 para os troncos do sexto nível
            # assentarem na diagonal do penhasco, conforme o teste de apoio.
            y=39+7*k+j%2*3
            if j in [2,4,6] or k==0:
                add(pick(trees),x-s*1.07,y,4+j*rise,R(-1,1),R(.76,1.22))
for x,y,j in [(77,-37,1),(82,-33,1),(88,-31,1),(76,-24,2),(81,-22,2),(104,-38,0)]:
    add(pick(trees),x,y,4+rise*j,0,.83)
for i in range(30):
    j=[0,1,2,4,5,6][i%6]
    x=R(-50,50)
    add(pick(trees),x,99.6-3*j,4+j*rise,R(-1,1),R(.68,1.17))
add('casa_do_cais',94,-28,9.5,.1,.89)
add('casa_perola',98,-43,4,-.17,.86)
add('casa_do_cais',85,-48,4,.08,.83)
# Esporões na frente da ilha, interrompendo a linha reta da orla.
for s in [-1,1]:
    for i in range(13):
        add('rochedo',s*(25+4*i),-56+R(-2,.1),-1.28,R(-.26,.26),R(1.1,1.64))
    for j in [1,2,3,4]:
        x1=abs(bounds[j][2 if s<0 else 3])
        for i in range(3):
            add('rochedo',s*(x1+3*i),-56+12*j+1.9*i,4+(j-1)*rise-.35,R(-.26,.26),R(1.13,1.8))
for i in range(36):
    x=R(-93,111)
    if abs(x)<30:continue
    y=-57+max(-70-x,0)*.56+max(x-77,0)*.34
    add('rochedo',x,y,-1.4,R(-pi,pi),R(.51,1.53))
for i in range(20):add('rochedo',R(-70,78),R(100,104),-1,R(-1,1),R(.59,1.46))
# Vegetação lateral e mastro do posto costeiro.
asset('mastro_costeiro','Fortaleza')
part('Base')
box(0,0,0,1.4,1.4,.58,'b7a588',cut=.1)
flag(0,0,.58,1.52)
for x in (97,102):add('mastro_costeiro',x,-19,9.5)
for s in [-1,1]:
    for x,y,z in [(58,11,31.5),(62,13,31.5),(58,21,37),(67,16,31.5),
                    (65,4,26),(70,5,26),(74,8,26),(72,-9,20.5)]:
        add(pick(trees),s*x,y,z,R(-2,2),R(.84,1.11))
    for i in range(9):
        add('arbusto',s*(7+i*5.28),27.29,37,R(-.3,.3),R(1.49,2.07))
for i in range(3):
    # Os três módulos da orla alcançam 4 m de altura. Os demais sobem 5,5 m.
    add('escada_reta',(i-1)*5.12,-63.74,0,0,(1,.73,4/5.5))
add('batel',47,-79,0,-.62,1.02)

# Enseada oriental e grupos de vegetação na costa norte.
for j in [0,1,2]:
    for i in range(6):
        x=bounds[j][1]-R(1.4,6.3)
        add(pick(trees),x,1+i*10+R(-3,3),4+rise*j,R(-1,1),R(.72,1.16))
for j in range(7):
    for i in range(6):
        x=R(-50,50)
        add('rochedo',x,100-3*j,4+rise*j-.74,R(-2,2),R(.83,1.52))
        if i%2:
            add(pick(trees),x+R(2,4),99-3*j,4+rise*j,R(-1,1),R(.76,1.2))
# Uma malha por parte, reutilizada em todas as cópias do mesmo modelo.
meshes={}
for name,(category,parts) in library.items():
    meshes[name]=[]
    for (tag,finish),(v,f,cols) in parts.items():
        m=bpy.data.meshes.new(name+' • '+tag)
        m.from_pydata(v,[],f)
        assert not m.validate(),m.name
        m.update()
        # Cada canto de face tem uma cor. Essa separação permite a transição seca
        # entre tons nos blocos de pedra e nos planos das copas.
        c=m.color_attributes.new(name='Cor',type='BYTE_COLOR',domain='CORNER')
        c.data.foreach_set('color',[a for color in cols for a in color])
        m.color_attributes.active_color=c
        m.materials.append(material(finish))
        meshes[name].append((tag,m))
def reset():
    for obj in list(bpy.data.objects):bpy.data.objects.remove(obj,do_unlink=True)
    for coll in list(bpy.data.collections):bpy.data.collections.remove(coll)
# A raiz vazia posiciona o conjunto inteiro. As cópias compartilham os dados m,
# mas têm pais distintos e aceitam movimentos independentes.
def spawn(name,x=0,y=0,z=0,a=0,scale=(1,1,1)):
    category=library[name][0]
    col=bpy.data.collections.get(category)
    if not col:
        col=bpy.data.collections.new(category)
        scene.collection.children.link(col)
    root=bpy.data.objects.new(name,None)
    root.empty_display_size=.45
    col.objects.link(root)
    root.location=(x,y,z)
    root.rotation_euler.z=a
    root.scale=scale
    for tag,m in meshes[name]:
        obj=bpy.data.objects.new(root.name+' • '+tag,m)
        col.objects.link(obj)
        obj.parent=root
    return root
def save(path,target,span):
    bpy.context.view_layer.update()
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                sp=area.spaces.active
                sp.shading.color_type='VERTEX'
                sp.shading.show_cavity=True
                sp.shading.cavity_type='WORLD'
                sp.overlay.show_overlays=False
                sp.clip_end=4000
                v=sp.region_3d
                v.view_distance=span
                v.view_location=target
                v.view_rotation=Vector((.34,1,-.36)).to_track_quat('-Z','Y')
                v.view_perspective='ORTHO'
    bpy.ops.wm.save_as_mainfile(filepath=str(path)+'.blend',compress=True)
    result=bpy.ops.export_scene.gltf(filepath=str(path)+'.glb',export_format='GLB',
        export_vertex_color='MATERIAL',export_animations=False,export_yup=True)
    assert 'FINISHED' in result
# --rapido pula a gravação das peças individuais e ainda substitui a montagem.
# Na geração completa, salvo cada peça na origem antes de instanciar a cidade.
if '--rapido' not in sys.argv:
    for name in library:
        reset()
        spawn(name)
        pts=[p.co for _,m in meshes[name] for p in m.vertices]
        bounds3=[(min(axis),max(axis)) for axis in zip(*pts)]
        save(ROOT/'pecas'/name,[sum(ax)*.5 for ax in bounds3],max(b-a for a,b in bounds3)*1.26)
reset()
for entry in places:spawn(*entry)
save(ROOT/'shells_town',(9,10,34),158)
# O JSON registra a sequência final das transformações, com o giro em radianos.
# Ele é uma saída para consulta e comparação entre montagens.
(ROOT/'fonte'/'montagem.json').write_text(json.dumps(places,indent=1))
print('CONCLUIDO',len(library),len(places),len(scene.objects),flush=True)
