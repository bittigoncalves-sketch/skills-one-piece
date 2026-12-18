"""Piratas em pose T a partir da referencia frontal.

Fonte de construcao: malhas volumetricas, cores de materiais e pivôs por membro.
Executar em Blender; nao exige bibliotecas externas.
"""
import bpy
import math
from mathutils import Vector

BASE = '/home/gabriel-bitti/dev/skills-one-piece/'
sc = bpy.data.scenes.new('Piratas - estudo de referencia')
bpy.context.window.scene = sc

def linear(x):
    x = x / 255
    return x / 12.92 if x < .04045 else ((x + .055) / 1.055) ** 2.4

def material(name, rgb, rough=.72, metal=0):
    rgba = tuple(linear(v) for v in rgb) + (1,)
    m = bpy.data.materials.new('Piratas | ' + name)
    m.diffuse_color = rgba
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value = rgba
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metal
    return m

M = {name: material(name, rgb, rough, metal) for name, rgb, rough, metal in [
    ('pele', (230,153,112), .83,0), ('pele_luz',(246,181,137),.83,0),
    ('pele_sombra',(188,100,74),.84,0), ('rubor',(224,130,107),.85,0),
    ('marfim',(243,222,192),.9,0), ('marfim_sombra',(205,181,153),.9,0),
    ('barba',(53,29,22),.9,0), ('cabelo',(73,36,25),.88,0),
    ('cabelo_luz',(110,51,30),.85,0), ('cabelo_ruivo',(126,56,29),.82,0),
    ('cabelo_ruivo_luz',(156,75,35),.82,0),
    ('preto',(27,26,30),.78,0), ('preto_luz',(43,42,46),.78,0),
    ('azul',(26,28,54),.8,0), ('azul_luz',(37,41,71),.8,0),
    ('vinho',(96,28,37),.8,0), ('vinho_luz',(120,38,47),.8,0), ('vinho_escuro',(74,22,29),.8,0),
    ('vermelho',(154,42,43),.8,0), ('vermelho_sombra',(116,29,34),.8,0),
    ('ouro',(211,151,63),.48,.2), ('ouro_luz',(247,192,93),.48,.15),
    ('ouro_sombra',(159,100,35),.55,.1),
    ('calca',(64,41,33),.88,0), ('calca_luz',(80,50,38),.88,0),
    ('bota',(76,45,36),.79,0), ('bota_luz',(98,57,45),.79,0),
    ('sola',(46,27,24),.9,0), ('boca',(103,38,33),.85,0),
    ('branco',(255,245,228),.75,0), ('pupila',(27,19,17),.72,0),
]}

def group(name, parent=None, at=(0,0,0)):
    o = bpy.data.objects.new(name,None)
    sc.collection.objects.link(o); o.parent=parent; o.location=at
    return o

def box(parent, name, xyz, size, mat, bevel=.003):
    x,y,z=(a/2 for a in size)
    verts=[(-x,-y,-z),(-x,-y,z),(-x,y,-z),(-x,y,z),(x,-y,-z),(x,-y,z),(x,y,-z),(x,y,z)]
    faces=[(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)]
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(verts,[],faces); mesh.update()
    ob=bpy.data.objects.new(name,mesh); sc.collection.objects.link(ob); ob.parent=parent; ob.location=xyz
    mesh.materials.append(M[mat])
    if bevel:
        mod=ob.modifiers.new('Cantos discretos','BEVEL'); mod.width=bevel; mod.segments=1
    return ob

def polygon(parent,name,points,y_front,y_back,mat,bevel=.002):
    # x/z counter-clockwise viewed from front; close and recalculate normals.
    n=len(points); verts=[(x,y,z) for y in (y_front,y_back) for x,z in points]
    faces=[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(verts,[],faces); mesh.update()
    ob=bpy.data.objects.new(name,mesh); sc.collection.objects.link(ob); ob.parent=parent
    mesh.materials.append(M[mat])
    if bevel:
        mod=ob.modifiers.new('Cantos discretos','BEVEL'); mod.width=bevel; mod.segments=1
    return ob

def strip(parent,name,a,b,y,w,mat,depth=.024):
    dx=b[0]-a[0]; dz=b[1]-a[1]
    o=box(parent,name,((a[0]+b[0])/2,y,(a[1]+b[1])/2),(w,depth,math.hypot(dx,dz)),mat,.002)
    o.rotation_euler.y=math.atan2(dx,dz)
    return o

def mirrored(points,s):
    q=[(s*x,z) for x,z in points]
    return q if s==1 else list(reversed(q))

def person(female, offset):
    root=group('Pirata azul' if female else 'Pirata vermelho',at=(offset,0,0))
    body=group('torso',root); head=group('cabeca',root)
    arml=group('braco_esquerdo',root); armr=group('braco_direito',root)
    legl=group('perna_esquerda',root); legr=group('perna_direita',root)
    coat='azul' if female else 'vinho'; coatlight='azul_luz' if female else 'vinho_luz'
    hair='cabelo_ruivo' if female else 'cabelo'; hairlight='cabelo_ruivo_luz' if female else 'cabelo_luz'
    # Pernas, cintura e botas: a altura relativa segue a imagem, nao um corpo Minecraft padrao.
    box(body,'quadril',(0,0,1.075),(.50,.27,.27),'calca')
    box(body,'frente do quadril',(0,-.14,1.035),(.40,.04,.19),'calca_luz')
    box(body,'aba da braguilha',(0,-.17,.985),(.11,.02,.16),'calca')
    for s,leg in [(-1,legl),(1,legr)]:
        polygon(leg,'calca',mirrored([(.025,1.07),(.24,1.07),(.285,.43),(.035,.43)],s),-.13,.14,'calca')
        box(leg,'joelho tecido',(s*.16,-.145,.50),(.18,.035,.08),'calca_luz')
        for x,z,w,h in [(.10,.88,.09,.07),(.19,.77,.10,.09),(.095,.62,.09,.08),(.20,.57,.08,.07)]:
            box(leg,'tom do tecido da calca',(s*x,-.1306,z),(w,.001,h),'calca_luz',0)
        box(leg,'cano',(s*.16,-.005,.245),(.26,.31,.36),'bota')
        box(leg,'dobra da bota',(s*.16,-.015,.385),(.32,.35,.125),'bota_luz')
        box(leg,'sombra da dobra',(s*.16,-.195,.33),(.30,.018,.025),'bota')
        box(leg,'fivela da bota',(s*.16,-.182,.265),(.095,.03,.045),'ouro')
        box(leg,'sapato',(s*.16,-.065,.09),(.285,.44,.18),'bota_luz')
        box(leg,'sola',(s*.16,-.065,.035),(.29,.45,.07),'sola')
        box(leg,'ponta da bota',(s*.16,-.28,.11),(.25,.018,.10),'bota')
    # Camisa e sobrecasaca. Caudas abertas em leque com forro e galões reais.
    box(body,'costas do casaco',(0,.08,1.43),(.59,.26,.55),coat)
    # Costas inferidas: duas abas separadas por uma fenda, com prega e pesponto.
    # A referencia fornecida mostra apenas a frente.
    for s in (-1,1):
        back=[(.012,1.15),(.29,1.15),(.47,.65),(.31,.60),(.022,.67)]
        polygon(body,'aba traseira',mirrored(back,s),.14,.205,coat)
        strip(body,'costura traseira',(s*.045,1.12),(s*.08,.69),.219,.012,coatlight,.012)
        strip(body,'barra traseira',(s*.31,.60),(s*.47,.65),.219,.024,'ouro',.014)
        box(body,'pala traseira',(s*.155,.218,1.48),(.25,.016,.12),coatlight,0)
    box(body,'cinto traseiro',(0,.218,1.13),(.52,.025,.09),'calca')
    box(body,'camisa',(0,-.075,1.41),(.39,.18,.50),'marfim')
    if female:
        neckline=[(-.14,1.63),(.14,1.63),(.14,1.56),(.09,1.56),(.09,1.52),(-.09,1.52),(-.09,1.56),(-.14,1.56)]
    else:
        neckline=[(-.105,1.63),(.105,1.63),(.065,1.48),(.025,1.48),(.025,1.45),(-.035,1.45),(-.035,1.50),(-.065,1.50)]
    polygon(body,'decote',neckline,-.179,-.16,'pele_luz',0)
    for s in (-1,1):
        box(body,'frente do casaco',(s*.27,-.095,1.40),(.16,.19,.51),coat)
        box(body,'sombra da frente',(s*.26,-.199,1.40),(.11,.018,.43),'vinho_escuro' if not female else 'azul',0)
        box(body,'borda da camisa',(s*.115,-.185,1.40),(.10,.03,.40),'marfim')
        box(body,'vinco da camisa',(s*.095,-.2005,1.31),(.006,.001,.24),'marfim_sombra',0)
        box(body,'dobra da camisa',(s*.065,-.2005,1.25),(.12,.001,.01),'marfim_sombra',0)
        # Cauda com inclinacao e silhueta especificas, segmentada do tronco.
        tail=[(.19,1.14),(.34,1.14),(.51,.66),(.33,.59),(.18,.66)]
        polygon(body,'aba do casaco',mirrored(tail,s),-.10,.12,coat)
        inner=[(.22,1.10),(.30,1.10),(.445,.69),(.35,.65),(.22,.70)]
        polygon(body,'forro da aba',mirrored(inner,s),-.112,-.102,'vinho_luz' if not female else 'vermelho_sombra',0)
        strip(body,'barra interna',(s*.19,1.14),(s*.32,.61),-.14,.035,'ouro_luz')
        strip(body,'barra inferior',(s*.32,.61),(s*.51,.67),-.14,.035,'ouro')
        for x,z in [(.29,1.10),(.31,.98),(.35,.84)]:
            box(body,'trava dourada',(s*x,-.16,z),(.075,.03,.043),'ouro')
        # Lapela com volume e margem dourada formando o V da imagem.
        # Duas partes convexas evitam triangulação imprevisível da lapela em V.
        lap_top=[(.17,1.64),(.28,1.65),(.41,1.49),(.31,1.47),(.24,1.54)]
        lap_low=[(.31,1.47),(.41,1.49),(.27,1.39),(.235,1.14),(.19,1.14),(.20,1.42)]
        polygon(body,'lapela superior',mirrored(lap_top,s),-.215,-.202,'vinho_luz' if female else 'vinho_luz',0)
        polygon(body,'lapela inferior',mirrored(lap_low,s),-.215,-.202,'vinho_luz' if female else 'vinho',0)
        for a,b in [((.17,1.64),(.28,1.65)),((.28,1.65),(.41,1.49)),((.41,1.49),(.27,1.39)),((.27,1.39),(.235,1.14))]:
            strip(body,'galão da lapela',(s*a[0],a[1]),(s*b[0],b[1]),-.227,.028,'ouro_luz')
        for x,z in [(.28,1.65),(.41,1.49),(.27,1.39)]:
            box(body,'encontro do galão',(s*x,-.24,z),(.029,.012,.029),'ouro_luz',.001)
        box(body,'ombreira',(s*.31,0,1.57),(.15,.32,.22),coat)
        for z in (.76,.82):
            box(body,'bloco do forro',(s*(.38 if z==.76 else .36),-.125,z),(.07,.012,.055),coatlight,0)
    box(body,'cinto',(0,-.151,1.13),(.52,.075,.12),'calca')
    box(body,'moldura da fivela',(0,-.205,1.14),(.16,.045,.155),'ouro_luz')
    box(body,'centro da fivela',(0,-.231,1.14),(.095,.014,.09),'calca')
    box(body,'pino da fivela',(-.03,-.241,1.14),(.035,.012,.012),'ouro')
    for s,arm in [(-1,arml),(1,armr)]:
        box(arm,'manga',(s*.53,0,1.54),(.45,.30,.24),coat)
        for i,(x,z,w,h) in enumerate([(.40,1.58,.09,.07),(.49,1.51,.10,.08),(.59,1.59,.09,.06),(.62,1.49,.08,.06)]):
            box(arm,'tom voxel manga',(s*x,-.1506,z),(w,.001,h),coatlight,0)
        box(arm,'punho vermelho',(s*.79,0,1.54),(.16,.32,.27),'vinho')
        box(arm,'dourado punho',(s*.72,0,1.54),(.045,.34,.29),'ouro_luz')
        box(arm,'dobra da camisa',(s*.90,0,1.54),(.10,.31,.25),'marfim')
        box(arm,'sombra punho',(s*.91,-.159,1.54),(.026,.012,.235),'marfim_sombra',0)
        box(arm,'mao',(s*1.02,0,1.54),(.16,.28,.23),'pele_luz')
        for z in (1.50,1.56,1.61):
            box(arm,'linhas dos dedos',(s*1.025,-.145,z),(.12,.008,.004),'pele',0)
    # Cabeca e cabelo possuem volume, com nariz saliente e olhos em camadas.
    box(head,'pescoco',(0,0,1.68),(.23,.22,.17),'pele')
    box(head,'cabelo atras',(0,.11,1.92),(.60,.24,.48 if female else .36),hair)
    for x,z,w,h in [(-.22,2.04,.12,.17),(-.10,1.99,.13,.25),(.04,1.98,.13,.27),(.18,2.02,.13,.19)]:
        box(head,'mecha traseira',(x,.244,z),(w,.035,h),hairlight if x == -.10 else hair)
    if female:
        for x,z in [(-.24,1.79),(-.12,1.76),(0,1.75),(.12,1.76),(.24,1.79)]:
            box(head,'pontas do cabelo',(x,.205,z),(.105,.14,.15),hair)
    box(head,'rosto',(0,-.015,1.94),(.49,.35,.41),'pele_luz',.008)
    for s in (-1,1):
        box(head,'orelha',(s*.265,-.015,1.91),(.07,.18,.12),'pele')
        box(head,'olho branco',(s*.13,-.199,1.98),(.13,.026,.13),'branco',.001)
        box(head,'pupila',(s*.12,-.216,1.975),(.060,.016,.11),'pupila',.001)
        brow=box(head,'sobrancelha',(s*.13,-.274,2.065),(.145,.026,.032),'barba',.002)
        brow.rotation_euler.y=s*(.14 if female else .18)
        box(head,'raiz do cabelo',(s*.28,.01,1.99),(.10,.35,.34),hair)
        if female:
            box(head,'cabelo lateral',(s*.305,.02,1.91),(.11,.34,.39),hair)
            box(head,'cabelo longo',(s*.34,.08,1.83),(.115,.26,.35),hair)
            box(head,'fio do cabelo',(s*.295,-.16,1.94),(.065,.05,.29),hairlight)
            box(head,'maçã do rosto',(s*.205,-.198,1.90),(.055,.014,.055),'rubor',.001)
            box(head,'cilios',(s*.205,-.225,2.02),(.035,.025,.035),'barba',.001)
        else:
            box(head,'costeleta',(s*.245,-.20,1.89),(.06,.04,.14),'barba')
            box(head,'mecha lateral',(s*.30,-.09,2.04),(.12,.20,.16),hair)
    box(head,'nariz',(0,-.225,1.905),(.057,.07,.045),'pele')
    box(head,'brilho nariz',(0,-.265,1.914),(.043,.008,.012),'pele_luz',0)
    if female:
        for a,b in [((-.05,1.855),(-.025,1.846)),((-.025,1.846),(.025,1.846)),((.025,1.846),(.05,1.855))]:
            strip(head,'sorriso',a,b,-.206,.006,'boca',.009)
        for x,z,w,h in [(-.19,2.10,.13,.13),(-.09,2.12,.12,.14),(.03,2.13,.13,.11),(.16,2.10,.12,.13)]:
            box(head,'franja',(x,-.20,z),(w,.11,h),hairlight if x==-.09 else hair)
        for s in (-1,1):
            for x,z,w,h in [(.34,2.03,.12,.10),(.37,1.94,.12,.09),(.37,1.84,.13,.09),(.30,1.79,.09,.10)]:
                box(head,'cabelo em blocos',(s*x,.06,z),(w,.28,h),hairlight if z==1.94 else hair)
    else:
        box(head,'barba queixo',(0,-.185,1.82),(.41,.075,.08),'barba')
        for s in (-1,1): box(head,'barba lateral',(s*.20,-.196,1.865),(.055,.06,.09),'barba')
        box(head,'bigode',(0,-.221,1.86),(.16,.03,.028),'barba')
        box(head,'boca',(0,-.238,1.852),(.10,.008,.009),'boca',0)
        box(head,'bandana',(0,-.08,2.13),(.57,.31,.11),'vermelho')
        polygon(head,'laco da bandana',[(.27,2.12),(.43,2.02),(.43,1.95),(.28,2.04)],.02,.10,'vermelho')
        for x,z,w,h in [(-.20,2.12,.14,.12),(-.10,2.08,.12,.15),(.0,2.15,.10,.10),(.23,2.08,.10,.13)]:
            box(head,'mecha da franja',(x,-.205,z),(w,.11,h),hair)
        for s in (-1,1):
            for x,z in [(.32,2.05),(.34,1.98),(.31,1.91)]:
                box(head,'mecha de cabelo',(s*x,.02,z),(.10,.24,.10),hair)
    # Tricornio volumetrico com aba, topo escalonado e debrum ao redor do desenho.
    hat='azul' if female else 'preto'; highlight='azul_luz' if female else 'preto_luz'
    box(head,'base do chapeu',(0,.015,2.18),(.72,.49,.18),hat)
    box(head,'aba do chapeu',(0,-.01,2.17),(1.00,.46,.12),hat)
    contour=[(-.52,2.17),(-.52,2.29),(-.34,2.34),(-.30,2.41),(-.22,2.45),(.22,2.45),(.30,2.41),(.34,2.34),(.52,2.29),(.52,2.17),(.46,2.14),(.27,2.18),(-.27,2.18),(-.46,2.14)]
    polygon(head,'copa do tricornio',contour,-.265,-.12,hat)
    for s in (-1,1):
        polygon(head,'faceta do tricornio',mirrored([(.25,2.42),(.31,2.40),(.34,2.34),(.51,2.29),(.51,2.20),(.33,2.23),(.25,2.27)],s),-.28,-.267,highlight,0)
        for a,b in [((.52,2.29),(.34,2.34)),((.34,2.34),(.30,2.41)),((.30,2.41),(.22,2.45))]:
            strip(head,'debrum do chapeu',(s*a[0],a[1]),(s*b[0],b[1]),-.295,.037,'ouro')
        for x,z in [(.34,2.34),(.30,2.41)]:
            box(head,'encontro do debrum',(s*x,-.309,z),(.038,.012,.038),'ouro',.001)
        strip(head,'emblema vertical',(s*.12,2.45),(s*.105,2.29),-.30,.035,'ouro_luz')
    strip(head,'emblema horizontal',(-.105,2.29),(.105,2.29),-.30,.035,'ouro_luz')
    # Posicionar origens nas articulacoes conservando a pose modelada.
    for ob,p in [(head,(0,0,1.70)),(body,(0,0,1.14)),(arml,(-.30,0,1.54)),(armr,(.30,0,1.54)),(legl,(-.14,0,1.05)),(legr,(.14,0,1.05))]:
        v=Vector(p); ob.location=v
        for child in ob.children: child.location-=v
    if female:
        body.scale.x=.93
    # Pequena folga no ombro evita que os punhos atravessem o sobretudo em repouso.
    arml.location.x -= .035
    armr.location.x += .035
    return root

red=person(False,-1.25); blue=person(True,1.25)

# Apresentacao comparavel: camera frontal ortografica e luz suave. A cena e separada do jogo.
world=bpy.data.worlds.new('Fundo claro'); world.use_nodes=True
nodes=world.node_tree.nodes; links=world.node_tree.links
ambient=next(n for n in nodes if n.type=='BACKGROUND')
ambient.inputs['Color'].default_value=(.55,.55,.55,1)
white=nodes.new('ShaderNodeBackground'); white.inputs['Color'].default_value=(1,1,1,1)
path=nodes.new('ShaderNodeLightPath'); mix=nodes.new('ShaderNodeMixShader')
out=next(n for n in nodes if n.type=='OUTPUT_WORLD')
links.new(path.outputs['Is Camera Ray'],mix.inputs[0]); links.new(ambient.outputs[0],mix.inputs[1])
links.new(white.outputs[0],mix.inputs[2]); links.new(mix.outputs[0],out.inputs['Surface'])
sc.world=world
camdata=bpy.data.cameras.new('Camera comparacao'); camera=bpy.data.objects.new('Camera comparacao',camdata)
sc.collection.objects.link(camera); camera.location=(0,-10,1.23); camera.rotation_euler=(math.pi/2,0,0)
camdata.type='ORTHO'; camdata.ortho_scale=5.25; sc.camera=camera
def area(name,position,power,size):
    data=bpy.data.lights.new(name,'AREA'); data.energy=power; data.shape='DISK'; data.size=size
    ob=bpy.data.objects.new(name,data); sc.collection.objects.link(ob); ob.location=position
    ob.rotation_euler=(Vector((0,0,1.2))-ob.location).to_track_quat('-Z','Y').to_euler()
area('Luz principal',(-3,-4,6),180,5); area('Luz de preenchimento',(4,-3,3),90,4)
sc.render.engine='CYCLES'; sc.cycles.samples=32
sc.render.resolution_x=1500; sc.render.resolution_y=800; sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG'
sc.view_settings.view_transform='Standard'
bpy.ops.wm.save_as_mainfile(filepath=BASE+'art_src/blender/piratas_referencia/dupla_piratas_v2.blend',copy=True)
sc.render.filepath=BASE+'art_src/blender/piratas_referencia/comparacao_v2.png'
bpy.ops.render.render(write_still=True)
camera.location=(0,10,1.23)
camera.rotation_euler=(Vector((0,0,1.23))-camera.location).to_track_quat('-Z','Y').to_euler()
camdata.ortho_scale=5.25
sc.render.filepath=BASE+'art_src/blender/piratas_referencia/costas_v2.png'
bpy.ops.render.render(write_still=True)
camera.location=(4.4,-10,4.0)
camera.rotation_euler=(Vector((0,0,1.2))-camera.location).to_track_quat('-Z','Y').to_euler()
camdata.ortho_scale=5.6
sc.render.filepath=BASE+'art_src/blender/piratas_referencia/perspectiva_v2.png'
bpy.ops.render.render(write_still=True)
for root in (red,blue):
    left=next(o for o in root.children if o.name.startswith('braco_esquerdo'))
    right=next(o for o in root.children if o.name.startswith('braco_direito'))
    left.rotation_euler.y=-(math.pi/2-.18)
    right.rotation_euler.y=math.pi/2-.18
camera.location=(0,-10,1.23); camera.rotation_euler=(math.pi/2,0,0); camdata.ortho_scale=5.25
sc.render.filepath=BASE+'art_src/blender/piratas_referencia/bracos_baixos_v2.png'
bpy.ops.render.render(write_still=True)
print('Fonte e render da versao 2 salvos.')
