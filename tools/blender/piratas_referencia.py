"""Reconstrucao editavel da dupla a partir da referencia frontal do usuario.

Executar no Blender. As partes sao agrupadas por membro para futura animacao.
"""
import bpy
from mathutils import Vector
import math

scene = bpy.data.scenes.new('Dupla pirata - referencia')
bpy.context.window.scene = scene
palette = {
    'pele': (0.76, .42, .27, 1), 'luz_pele': (.94, .62, .43, 1),
    'cabelo': (.12, .045, .025, 1), 'cabelo_f': (.22, .065, .03, 1),
    'preto': (.025, .024, .032, 1), 'marinho': (.027, .034, .09, 1),
    'vinho': (.25, .025, .045, 1), 'vermelho': (.38, .055, .065, 1),
    'ouro': (.83, .49, .12, 1), 'camisa': (.88, .77, .62, 1),
    'calca': (.14, .075, .052, 1), 'bota': (.20, .105, .07, 1),
    'branco': (.96, .9, .78, 1), 'olho': (.035, .02, .017, 1),
    'ouro_luz': (1.0, .66, .24, 1), 'ouro_sombra': (.49, .25, .06, 1),
    'pele_sombra': (.62, .28, .17, 1), 'blush': (.86, .38, .30, 1),
    'cabelo_luz': (.29, .105, .047, 1), 'tecido_sombra': (.105, .015, .028, 1),
    'azul_luz': (.065, .075, .15, 1), 'creme_sombra': (.65, .53, .4, 1),
}
mats = {}
for name, color in palette.items():
    mat = bpy.data.materials.new('Piratas | ' + name)
    mat.diffuse_color = color
    mat.use_nodes = True
    shader = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    shader.inputs['Base Color'].default_value = color
    shader.inputs['Roughness'].default_value = .72
    mats[name] = mat

def empty(name, parent=None):
    o = bpy.data.objects.new(name, None)
    scene.collection.objects.link(o)
    o.parent = parent
    return o

def box(parent, name, pos, size, material):
    x,y,z = pos; a,b,c = (v/2 for v in size)
    verts = [(dx*a,dy*b,dz*c) for dx,dy,dz in [(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1)]]
    faces = [(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)]
    mesh = bpy.data.meshes.new(name); mesh.from_pydata(verts, [], faces); mesh.update()
    obj = bpy.data.objects.new(name, mesh); scene.collection.objects.link(obj); obj.parent = parent; obj.location = pos
    obj.data.materials.append(mats[material]); return obj

def panel(parent, name, points, y_front, y_back, material):
    """Extrude um contorno em X/Z, com profundidade real."""
    verts = [(x, y, z) for y in (y_front, y_back) for x,z in points]
    n = len(points)
    faces = [tuple(range(n-1,-1,-1)), tuple(range(n,2*n))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    mesh = bpy.data.meshes.new(name); mesh.from_pydata(verts, [], faces); mesh.update()
    obj = bpy.data.objects.new(name, mesh); scene.collection.objects.link(obj)
    obj.parent = parent; mesh.materials.append(mats[material])
    return obj

def trim(parent, name, a, b, y, width, material='ouro'):
    dx, dz = b[0]-a[0], b[1]-a[1]
    o = box(parent, name, ((a[0]+b[0])/2,y,(a[1]+b[1])/2),
            (width,.026,math.hypot(dx,dz)), material)
    o.rotation_euler.y = math.atan2(dx,dz)
    return o

def character(label, female, offset):
    root = empty(label); root.location.x = offset
    head = empty('cabeca',root); body=empty('tronco',root)
    arm_l=empty('braco_esquerdo',root); arm_r=empty('braco_direito',root)
    leg_l=empty('perna_esquerda',root); leg_r=empty('perna_direita',root)
    coat = 'marinho' if female else 'vinho'; hair = 'cabelo_f' if female else 'cabelo'
    # Corpo, costas do casaco e camadas da frente. Frente aponta para -Y.
    box(body,'camisa',(0,0,1.22),(.48,.30,.47),'camisa')
    box(body,'abertura da camisa',(0,-.157,1.38),(.13,.024,.15),'pele')
    for s in (-1,1):
        box(body,'camisa aba dobrada',(s*.105,-.168,1.32),(.09,.025,.24),'camisa')
        box(body,'costura camisa',(s*.085,-.184,1.19),(.012,.012,.22),'creme_sombra')
    box(body,'costura horizontal camisa',(0,-.182,1.12),(.32,.015,.012),'creme_sombra')
    box(body,'costas do casaco',(0,.12,1.16),(.62,.16,.58),coat)
    box(body,'cinto',(0,-.175,.99),(.55,.055,.11),'calca')
    box(body,'fivela ouro',(0,-.21,1.0),(.16,.04,.15),'ouro')
    box(body,'centro fivela',(0,-.235,1.0),(.09,.02,.08),'calca')
    for s in (-1,1):
        box(body,'lapela',(s*.265,-.16,1.29),(.13,.09,.47),coat)
        box(body,'contorno dourado',(s*.20,-.215,1.27),(.036,.035,.49),'ouro')
        lapel = box(body,'gola inclinada',(s*.24,-.235,1.43),(.035,.035,.25),'ouro'); lapel.rotation_euler.y = s * .45
        tail = box(body,'cauda do casaco',(s*.31,.04,.72),(.24,.25,.57),coat); tail.rotation_euler.y = -s * .16
        edge = box(body,'borda da cauda',(s*.205,-.105,.72),(.035,.035,.57),'ouro'); edge.rotation_euler.y = -s * .16
        hem = box(body,'barra dourada',(s*.35,-.105,.45),(.25,.035,.04),'ouro'); hem.rotation_euler.y = -s * .16
        for z in (.83,.71,.59): box(body,'botoes',(s*.29,-.12,z),(.09,.035,.04),'ouro')
        # Abertura diagonal da gola e barra larga, caracteristicas da imagem.
        lap_pts = [(s*.15,1.47),(s*.32,1.51),(s*.40,1.39),(s*.27,1.30),(s*.23,1.12),(s*.20,1.12),(s*.20,1.31),(s*.31,1.40)]
        panel(body,'lapela recortada',lap_pts,-.242,-.19,'vermelho' if not female else 'vinho')
        trim(body,'filete gola superior',(s*.15,1.47),(s*.32,1.51),-.257,.028,'ouro_luz')
        trim(body,'filete gola exterior',(s*.32,1.51),(s*.40,1.39),-.257,.028,'ouro_luz')
        trim(body,'filete gola interno',(s*.40,1.39),(s*.27,1.30),-.257,.028,'ouro_luz')
        for z in (.78,.65,.53):
            box(body,'tecido sobreposto',(s*.33,-.13,z),(.10,.024,.075),'azul_luz' if female else 'vermelho')
    for s, arm in ((-1,arm_l),(1,arm_r)):
        box(arm,'manga',(s*.55,0,1.36),(.47,.29,.25),coat)
        box(arm,'punho vinho',(s*.81,0,1.36),(.15,.31,.27),'vinho')
        box(arm,'punho dourado',(s*.74,-.01,1.36),(.04,.33,.29),'ouro')
        box(arm,'punho camisa',(s*.91,0,1.36),(.12,.30,.25),'camisa')
        box(arm,'mao',(s*1.045,0,1.36),(.17,.27,.24),'luz_pele')
        for z in (1.31,1.37,1.43):
            box(arm,'linha dos dedos',(s*1.06,-.142,z),(.12,.008,.006),'pele')
        box(arm,'sombra do punho',(s*.87,-.161,1.36),(.025,.014,.23),'creme_sombra')
    for s, leg in ((-1,leg_l),(1,leg_r)):
        box(leg,'calca',(s*.15,0,.58),(.25,.29,.78),'calca')
        box(leg,'cano da bota',(s*.15,-.01,.25),(.25,.31,.34),'bota')
        box(leg,'dobra da bota',(s*.15,0,.36),(.31,.34,.12),'bota')
        box(leg,'sapato',(s*.15,-.065,.07),(.28,.43,.14),'bota')
        box(leg,'fivela da bota',(s*.15,-.18,.22),(.08,.025,.045),'ouro')
        box(leg,'sola',(s*.15,-.07,.025),(.29,.44,.05),'tecido_sombra')
        box(leg,'vinco calca',(s*.16,-.153,.70),(.17,.014,.04),'bota')
        box(leg,'costura bota',(s*.15,-.175,.35),(.23,.012,.012),'calca')
    box(head,'pescoco',(0,0,1.52),(.20,.22,.16),'pele')
    box(head,'cabeca',(0,0,1.76),(.51,.38,.47),'luz_pele')
    box(head,'cabelo costas',(0,.15,1.83),(.57,.16,.50 if female else .39),hair)
    for s in (-1,1):
        box(head,'cabelo lateral',(s*.28,.01,1.82),(.105,.36,.46 if female else .34),hair)
        box(head,'olho branco',(s*.13,-.201,1.80),(.115,.025,.12),'branco')
        box(head,'pupila',(s*.12,-.219,1.80),(.052,.02,.105),'olho')
        box(head,'sobrancelha',(s*.13,-.218,1.89),(.14,.025,.035),hair)
        box(head,'sombra do olho',(s*.13,-.219,1.858),(.13,.02,.016),'olho')
        box(head,'orelha',(s*.28,-.015,1.70),(.06,.18,.11),'pele')
    box(head,'nariz',(0,-.222,1.70),(.055,.055,.045),'pele')
    box(head,'boca',(0,-.207,1.64),(.12,.018,.018),'vinho')
    if not female:
        box(head,'barba queixo',(0,-.18,1.59),(.42,.07,.075),hair)
        for s in (-1,1): box(head,'barba lateral',(s*.20,-.18,1.64),(.05,.07,.12),hair)
        box(head,'bandana',(0,-.08,1.96),(.55,.29,.12),'vermelho')
        box(head,'bigode',(0,-.227,1.655),(.18,.022,.028),hair)
        for x,z,w,h in [(-.20,1.96,.16,.13),(-.12,1.92,.13,.14),(-.05,1.98,.10,.12),(.21,1.91,.10,.13)]:
            box(head,'mecha da franja',(x,-.218,z),(w,.075,h),hair)
        panel(head,'ponta da bandana',[(.26,1.93),(.43,1.84),(.43,1.76),(.30,1.84)],.04,.12,'vermelho')
    else:
        box(head,'franja',(0,-.12,1.97),(.52,.18,.12),hair)
        for s in (-1,1): box(head,'mecha longa',(s*.30,-.02,1.70),(.09,.30,.35),hair)
        for x,z,w,h in [(-.19,1.94,.13,.18),(-.10,1.97,.12,.14),(.02,1.99,.14,.11),(.18,1.94,.12,.18)]:
            box(head,'franja em camadas',(x,-.22,z),(w,.08,h),'cabelo_luz' if x==-.10 else hair)
        for s in (-1,1):
            box(head,'cabelo em mechas',(s*.33,.09,1.70),(.12,.24,.31),hair)
            box(head,'luz de cabelo',(s*.30,-.18,1.76),(.055,.03,.23),'cabelo_luz')
            box(head,'face sombreada',(s*.205,-.201,1.69),(.065,.014,.055),'blush')
            box(head,'cilio',(s*.197,-.23,1.845),(.035,.025,.03),'olho')
    box(head,'copa do chapeu',(0,0,2.05),(.67,.42,.22),'marinho' if female else 'preto')
    box(head,'aba do chapeu',(0,0,2.00),(.95,.46,.11),'marinho' if female else 'preto')
    for s in (-1,1):
        wing = box(head,'aba elevada',(s*.38,0,2.07),(.35,.41,.13),'marinho' if female else 'preto'); wing.rotation_euler.y = s * .30
        wing_trim = box(head,'ouro aba elevada',(s*.38,-.22,2.14),(.35,.035,.03),'ouro'); wing_trim.rotation_euler.y = s * .30
    box(head,'ouro aba',(0,-.24,2.055),(.92,.035,.035),'ouro')
    for s in (-1,1): box(head,'ouro coroa',(s*.15,-.225,2.12),(.035,.035,.15),'ouro')
    box(head,'ouro coroa inferior',(0,-.225,2.055),(.33,.035,.035),'ouro')
    # Silhueta tricornio, em planos escalonados com espessura e arestas douradas.
    hat = 'marinho' if female else 'preto'
    outline = [(-.56,2.05),(-.55,2.15),(-.35,2.20),(-.31,2.28),(-.20,2.31),(.20,2.31),(.31,2.28),(.35,2.20),(.55,2.15),(.56,2.05),(.48,2.01),(.28,2.04),(-.28,2.04),(-.48,2.01)]
    panel(head,'frente do tricornio',outline,-.29,-.16,hat)
    for a,b in zip(outline[:7],outline[1:8]):
        trim(head,'galão superior do chapeu',a,b,-.31,.033,'ouro_luz')
    for s in (-1,1):
        trim(head,'emblema lateral',(s*.15,2.29),(s*.135,2.17),-.315,.033,'ouro_luz')
    trim(head,'emblema inferior',(-.135,2.17),(.135,2.17),-.315,.033,'ouro_luz')
    # Origens nas articulacoes; a pose T permanece editavel e pode ser ligada ao rig.
    for part, pivot in [(head,(0,0,1.53)), (body,(0,0,.97)),
                        (arm_l,(-.32,0,1.36)), (arm_r,(.32,0,1.36)),
                        (leg_l,(-.15,0,.93)), (leg_r,(.15,0,.93))]:
        p = Vector(pivot)
        part.location = p
        for child in part.children:
            child.location -= p
    return root

character('Pirata casaco vermelho',False,-1.3)
character('Pirata casaco azul',True,1.3)
bpy.ops.wm.save_as_mainfile(filepath='/home/gabriel-bitti/dev/skills-one-piece/art_src/blender/piratas_referencia/dupla_piratas.blend', copy=True)
print('Dupla criada; fonte editavel salva.')
