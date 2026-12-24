"""O mesmo salto de salto_capitao.py com o personagem CC0 "Cartoon Male Base" (Graham Wilson).
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_personagem.py
Referências em ../teste_skill_cc0/referencias. Lê shells_town.blend e grava salto_personagem.blend."""
import bpy, bmesh, math, random
from pathlib import Path
from mathutils import Vector, Matrix, Euler

RAIZ = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'shells_town.blend'))
cena = bpy.context.scene
random.seed(214)
IMPACTO, FIM, PARTIDA = 130, 240, 58


def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, DESTRUICAO, FILMAGEM = colecao('Personagem base CC0'), colecao('Impacto'), colecao('Filmagem')


def cor(h):
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


def material(nome, brilho, rugosidade=.8, metal=0.0):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nos = m.node_tree
    b = next(n for n in nos.nodes if n.type == 'BSDF_PRINCIPLED')
    a = nos.nodes.new('ShaderNodeAttribute')
    a.attribute_name = 'Cor'
    nos.links.new(a.outputs['Color'], b.inputs['Base Color'])
    nos.links.new(a.outputs['Color'], b.inputs['Emission Color'])
    b.inputs['Emission Strength'].default_value = brilho
    b.inputs['Roughness'].default_value = rugosidade
    b.inputs['Metallic'].default_value = metal
    return m


PANO, METAL = material('Base pano', .35), material('Capitao metal', .06, .38, .7)

PELE, BARBA, ELMO, ELMOC = cor('d9a066'), cor('b23a1e'), cor('59636e'), cor('8d99a6')
CASACO, CASACOC, COBRE = cor('1f5c46'), cor('2f7d5c'), cor('c9873a')
COURO, COUROC, BOTA, CALCA = cor('5a3620'), cor('8a5a32'), cor('241c18'), cor('3b3f52')
ACO, FIO, BRANCO, PRETO = cor('9aa6b2'), cor('e8eef2'), cor('f4efe2'), cor('14100e')


def objeto(nome, verts, faces, tinta, pai, col, mat=PANO, chanfro=.03):
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new(nome)
    bm.to_mesh(m)
    bm.free()
    a = m.color_attributes.new('Cor', 'FLOAT_COLOR', 'CORNER')
    for d in a.data:
        d.color = tinta
    m.materials.append(mat)
    o = bpy.data.objects.new(nome, m)
    col.objects.link(o)
    o.parent = pai
    if chanfro:
        b = o.modifiers.new('Chanfro', 'BEVEL')
        b.width, b.segments, b.limit_method = chanfro, 1, 'ANGLE'
    return o


CUBO = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]


def bloco(nome, pai, centro, tam, tinta, topo=(1.0, 1.0), giro=(0, 0, 0), col=HEROI, mat=PANO, chanfro=.03):
    """Prisma com topo mais largo ou estreito que a base: dá tronco, ombro e bota sem cara de cubo."""
    x, y, z = tam[0] / 2, tam[1] / 2, tam[2] / 2
    v = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z),
         (-x * topo[0], -y * topo[1], z), (x * topo[0], -y * topo[1], z), (x * topo[0], y * topo[1], z), (-x * topo[0], y * topo[1], z)]
    g = Euler([math.radians(a) for a in giro]).to_matrix()
    return objeto(nome, [g @ Vector(p) + Vector(centro) for p in v], CUBO, tinta, pai, col, mat, chanfro)


def placa(nome, pai, contorno, espessura, y0, tinta, mat=METAL, chanfro=.015):
    """Contorno (x, z) extrudado em Y: lâminas."""
    n = len(contorno)
    v = [(x, y0 - espessura / 2, z) for x, z in contorno] + [(x, y0 + espessura / 2, z) for x, z in contorno]
    f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    f += [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    return objeto(nome, v, f, tinta, pai, HEROI, mat, chanfro)


def junta(nome, pai, pos):
    o = bpy.data.objects.new('Talho ' + nome, None)
    o.empty_display_size = .18
    HEROI.objects.link(o)
    o.parent, o.location = pai, pos
    return o


# ---- personagem CC0 (Cartoon Male Base, Graham Wilson): medidas tiradas das vistas, 1 px = 3,44/258 m
def junta(nome, pai, pos):
    o = bpy.data.objects.new('Base ' + nome, None)
    o.empty_display_size = .12
    HEROI.objects.link(o)
    o.parent, o.location = pai, pos
    MUNDO[o] = Vector(pos) + (MUNDO[pai] if pai else Vector())
    return o


MUNDO = {}
raiz = junta('raiz', None, (0, 0, 0))
quadril = junta('quadril', raiz, (0, 0, 1.60))
peito = junta('peito', quadril, (0, 0, .10))
cabeca = junta('cabeça', peito, (0, 0, 1.06))
ombro = {s: junta('ombro ' + n, peito, (s * .47, 0, .90)) for s, n in ((1, 'E'), (-1, 'D'))}
cotovelo = {s: junta('cotovelo ' + n, ombro[s], (s * .015, 0, -.42)) for s, n in ((1, 'E'), (-1, 'D'))}
coxa = {s: junta('coxa ' + n, quadril, (s * .17, 0, 0)) for s, n in ((1, 'E'), (-1, 'D'))}
joelho = {s: junta('joelho ' + n, coxa[s], (s * .04, 0, -.75)) for s, n in ((1, 'E'), (-1, 'D'))}
pe = {s: junta('pé ' + n, joelho[s], (s * .01, 0, -.70)) for s, n in ((1, 'E'), (-1, 'D'))}

PELE, CABELO, CAMISA = cor('ffa678'), cor('7f4000'), cor('ffffff')
CALCA, BOTA, SOLA = cor('000080'), cor('0d0d0d'), cor('9a9a9a')
PELE2, BRANCO, PRETO = cor('e08a62'), cor('f4f4f4'), cor('050505')
nos_p = PANO.node_tree
atr_p = next(n for n in nos_p.nodes if n.type == 'ATTRIBUTE')
luz = nos_p.nodes.new('ShaderNodeVectorMath')
luz.operation = 'SCALE'
luz.inputs['Scale'].default_value = .22
nos_p.links.new(atr_p.outputs['Color'], luz.inputs[0])
pbsdf = next(n for n in nos_p.nodes if n.type == 'BSDF_PRINCIPLED')
nos_p.links.new(luz.outputs[0], pbsdf.inputs['Base Color'])
pbsdf.inputs['Emission Strength'].default_value = .82
pbsdf.inputs['Specular IOR Level'].default_value = 0.0

traco = bpy.data.materials.new('Base contorno')                 # contorno preto do desenho (casca invertida)
traco.use_nodes = True
traco.use_backface_culling = True
nos = traco.node_tree
saida_m = next(n for n in nos.nodes if n.type == 'OUTPUT_MATERIAL')
geo, mistura = nos.nodes.new('ShaderNodeNewGeometry'), nos.nodes.new('ShaderNodeMixShader')
preto, vazio = nos.nodes.new('ShaderNodeEmission'), nos.nodes.new('ShaderNodeBsdfTransparent')
preto.inputs['Color'].default_value = (0, 0, 0, 1)
nos.links.new(geo.outputs['Backfacing'], mistura.inputs[0])
nos.links.new(preto.outputs[0], mistura.inputs[1])
nos.links.new(vazio.outputs[0], mistura.inputs[2])
nos.links.new(mistura.outputs[0], saida_m.inputs['Surface'])


def malha(nome, pai, verts, faces, tintas, contorno=.016):
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(v) - MUNDO[pai]) for v in verts]      # medidas em posição de repouso no mundo
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new('Base ' + nome)
    bm.to_mesh(m)
    bm.free()
    a = m.color_attributes.new('Cor', 'FLOAT_COLOR', 'CORNER')
    for p in m.polygons:
        c = tintas(p.center + MUNDO[pai]) if callable(tintas) else tintas
        for i in p.loop_indices:
            a.data[i].color = c
        p.use_smooth = True
    m.materials.append(PANO)
    o = bpy.data.objects.new('Base ' + nome, m)
    HEROI.objects.link(o)
    o.parent = pai
    if contorno:
        m.materials.append(traco)
        s = o.modifiers.new('Contorno', 'SOLIDIFY')
        s.thickness, s.offset, s.use_flip_normals, s.material_offset, s.use_rim = contorno, 1.0, True, 1, False
    return o


def loft(nome, pai, secoes, tinta, lados=24, quad_=2.4, passos=4, **k):
    """secoes: (z, centro x, centro y, meia largura, meia profundidade), de baixo para cima."""
    s = []
    for a, b in zip(secoes, secoes[1:]):
        s += [tuple(x + (y - x) * t / passos for x, y in zip(a, b)) for t in range(passos)]
    s.append(secoes[-1])
    pot = lambda c: math.copysign(abs(c) ** (2 / quad_), c)
    v = [(cx + rx * pot(math.cos(2 * math.pi * i / lados)), cy + ry * pot(math.sin(2 * math.pi * i / lados)), z)
         for z, cx, cy, rx, ry in s for i in range(lados)]
    f = [(j * lados + i, j * lados + (i + 1) % lados, (j + 1) * lados + (i + 1) % lados, (j + 1) * lados + i)
         for j in range(len(s) - 1) for i in range(lados)]
    f += [tuple(range(lados))[::-1], tuple((len(s) - 1) * lados + i for i in range(lados))]
    return malha(nome, pai, v, f, tinta, **k)


def bola(nome, pai, c, r, tinta, **k):
    n = 8
    sec = [(c[2] + r[2] * math.sin(a), c[0], c[1], r[0] * math.cos(a), r[1] * math.cos(a))
           for a in [math.radians(-86 + 172 * i / n) for i in range(n + 1)]]
    return loft(nome, pai, sec, tinta, lados=16, quad_=2.0, passos=1, **k)


# cabeça: uma superfície só; o cabelo é a pintura das faces acima/atrás da linha do cabelo
def pele_ou_cabelo(p):
    linha = 3.21 - max(0.0, abs(p.x) - .08) * .55
    return CABELO if (p.z > linha and p.y < .03) or (p.y >= .03 and p.z > 3.02) or (p.y > .13 and p.z > 2.79) else PELE


loft('cabeça', cabeca, [(2.725, 0, -.04, .07, .09), (2.77, 0, -.02, .17, .19), (2.85, 0, -.02, .232, .255),
                        (2.96, 0, -.015, .236, .295), (3.08, 0, -.005, .252, .31), (3.19, 0, -.005, .272, .32),
                        (3.30, 0, 0, .262, .305), (3.37, 0, 0, .20, .25), (3.42, 0, 0, .12, .16), (3.445, 0, 0, .02, .03)],
     pele_ou_cabelo, lados=64, passos=5, quad_=2.2)
loft('pescoço', cabeca, [(2.70, 0, 0, .13, .14), (2.82, 0, 0, .13, .14)], PELE, contorno=0)
# nariz em cunha, como no perfil
malha('nariz', cabeca, [(-.035, -.29, 3.07), (.035, -.29, 3.07), (.075, -.29, 2.94), (-.075, -.29, 2.94),
                        (0, -.425, 2.955)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 3, 2, 1)], PELE, contorno=.012)
for s in (-1, 1):
    bola('orelha', cabeca, (s * .272, .10, 2.98), (.045, .065, .095), PELE, contorno=.012)
    bola('orelha dentro', cabeca, (s * .31, .09, 2.98), (.014, .032, .055), PELE2, contorno=0)
    bola('olho', cabeca, (s * .098, -.292, 3.055), (.072, .032, .048), BRANCO, contorno=.010)
    bola('pupila', cabeca, (s * .098, -.326, 3.044), (.030, .008, .026), PRETO, contorno=0)
    bola('pálpebra', cabeca, (s * .098, -.303, 3.090), (.078, .042, .026), PELE, contorno=.008)
    bola('sobrancelha', cabeca, (s * .10, -.316, 3.145), (.068, .010, .010), CABELO, contorno=0)
bola('boca', cabeca, (0, -.288, 2.865), (.062, .012, .008), PRETO, contorno=0)

# camisa, quadril e pernas
loft('camisa', peito, [(1.725, 0, 0, .315, .235), (2.05, 0, 0, .308, .232), (2.35, 0, 0, .322, .24),
                       (2.55, 0, 0, .385, .245), (2.66, 0, 0, .40, .235), (2.73, 0, 0, .29, .20), (2.775, 0, 0, .17, .16)],
     CAMISA, quad_=2.8)
loft('quadril', quadril, [(1.36, 0, 0, .10, .13), (1.42, 0, .005, .285, .19), (1.55, 0, 0, .325, .235), (1.75, 0, 0, .31, .232)],
     CALCA, quad_=2.6)
for s in (-1, 1):
    loft('coxa', coxa[s], [(.83, s * .212, -.01, .112, .125), (1.15, s * .198, -.01, .130, .14),
                           (1.45, s * .175, 0, .145, .17), (1.62, s * .165, 0, .14, .18)], CALCA)
    bola('joelho', joelho[s], (s * .21, -.01, .85), (.112, .125, .11), CALCA, contorno=0)
    loft('canela', joelho[s], [(.20, s * .22, -.015, .098, .12), (.50, s * .218, -.012, .103, .125),
                               (.87, s * .21, -.01, .112, .125)], CALCA)
    loft('cano da bota', pe[s], [(.10, s * .225, -.01, .132, .14), (.27, s * .222, -.01, .122, .135)], BOTA)
    loft('bota', pe[s], [(.03, s * .228, -.10, .150, .245), (.11, s * .228, -.10, .155, .245),
                         (.19, s * .225, -.05, .128, .17)], BOTA, quad_=2.6)
    loft('sola', pe[s], [(.0, s * .228, -.10, .145, .24), (.035, s * .228, -.10, .155, .25)], SOLA, quad_=2.6)

# braços: ombro redondo, manga com punho largo, mão de quatro dedos e polegar
for s in (-1, 1):
    loft('manga', ombro[s], [(2.16, s * .487, 0, .098, .112), (2.45, s * .482, 0, .102, .118),
                             (2.60, s * .472, 0, .108, .125), (2.655, s * .462, 0, .098, .115),
                             (2.695, s * .448, 0, .072, .09), (2.715, s * .435, 0, .03, .045)], CAMISA)
    loft('antemanga', cotovelo[s], [(1.83, s * .495, 0, .094, .10), (2.00, s * .49, 0, .10, .108),
                                    (2.21, s * .487, 0, .097, .11)], CAMISA)
    loft('punho da manga', cotovelo[s], [(1.725, s * .495, 0, .085, .095), (1.755, s * .495, 0, .118, .122),
                                         (1.83, s * .495, 0, .115, .12), (1.855, s * .495, 0, .092, .10)], CAMISA)
    loft('mão', cotovelo[s], [(1.56, s * .50, 0, .084, .070), (1.64, s * .502, 0, .088, .080),
                              (1.74, s * .497, 0, .056, .062)], PELE, contorno=.012)
    for k in range(4):
        x, comp = s * .50 + (k - 1.5) * .040, (.105, .135, .14, .115)[k if s > 0 else 3 - k]
        loft('dedo', cotovelo[s], [(1.57 - comp, x, 0, .012, .028), (1.595 - comp, x, 0, .019, .042),
                                   (1.60, x, 0, .020, .046)], PELE, lados=10, passos=1, contorno=.009)
    loft('polegar', cotovelo[s], [(1.55, s * .385, -.03, .016, .02), (1.60, s * .395, -.02, .024, .028),
                                  (1.68, s * .44, -.01, .026, .03)], PELE, lados=10, passos=1, contorno=.009)

JUNTAS = [quadril, peito, cabeca, ombro[1], ombro[-1], cotovelo[1], cotovelo[-1], coxa[1], coxa[-1], joelho[1], joelho[-1], pe[1], pe[-1]]


# ---- poses (graus). Braço/perna: X negativo vai para a frente ------------------------
def pose(f, baixa=0.0, peito_=(0, 0, 0), cab=(0, 0, 0), oe=(0, -16, 0), od=(0, 16, 0), ce=(-12, 0, 0), cd=(-12, 0, 0),
         xe=(0, -5, 0), xd=(0, 5, 0), je=(0, 0, 0), jd=(0, 0, 0), pee=(0, 0, 0), ped=(0, 0, 0)):
    quadril.location = (0, 0, 1.60 + baixa)
    quadril.keyframe_insert('location', frame=f)
    for j, g in zip(JUNTAS[1:], (peito_, cab, oe, od, ce, cd, xe, xd, je, jd, pee, ped)):
        j.rotation_euler = [math.radians(a) for a in g]
        j.keyframe_insert('rotation_euler', frame=f)


pose(1)
pose(20, peito_=(-4, 0, 0), cab=(8, 0, 6), oe=(0, -24, 0))                         # respira, olha a cidade
pose(36, cab=(16, 0, 0))
pose(52, baixa=-.62, peito_=(34, 0, 0), cab=(-22, 0, 0), oe=(48, -24, 0), od=(48, 24, 0), ce=(-35, 0, 0), cd=(-35, 0, 0),
     xe=(-72, -8, 0), xd=(-72, 8, 0), je=(112, 0, 0), jd=(112, 0, 0), pee=(-40, 0, 0), ped=(-40, 0, 0))   # agacha
pose(PARTIDA + 4, baixa=.05, peito_=(16, 0, 0), cab=(-20, 0, 0), oe=(-150, -22, 0), od=(-155, 22, 0),
     xe=(18, -8, 0), xd=(30, 8, 0), je=(14, 0, 0), jd=(28, 0, 0), pee=(30, 0, 0), ped=(30, 0, 0))         # estica no salto
pose(88, peito_=(6, 0, 0), oe=(-40, -110, 0), od=(-60, 95, 0), ce=(-30, 0, 0), cd=(-50, 0, 0),
     xe=(-62, -16, 0), xd=(-18, 16, 0), je=(88, 0, 0), jd=(64, 0, 0))                                      # voa de braços abertos
pose(112, peito_=(-14, 0, 0), cab=(20, 0, 0), oe=(20, -120, 0), od=(-165, 25, 0), ce=(-20, 0, 0), cd=(-75, 0, 0),
     xe=(-85, -14, 0), xd=(-30, 14, 0), je=(100, 0, 0), jd=(105, 0, 0))                                    # arma o soco
pose(IMPACTO - 4, peito_=(16, 0, 0), oe=(40, -80, 0), od=(-80, 12, 0), xe=(-78, -10, 0), xd=(-10, 8, 0),
     je=(68, 0, 0), jd=(40, 0, 0))
# pose de herói: a inclinação do tronco é calculada até a mão direita tocar o piso (braço curto)
BAIXA = -.90                                                # agachamento fundo: braço curto


def mao_no_chao(t):
    quadril.location = (0, 0, 1.60 + BAIXA)
    for j, g in ((peito, (t, 0, -6)), (ombro[-1], (-t - 8, 6, 0)), (cotovelo[-1], (-6, 0, 0))):
        j.rotation_euler = [math.radians(v) for v in g]
    bpy.context.view_layer.update()
    return min((o.matrix_world @ v.co).z for o in HEROI.objects
               if o.type == 'MESH' and o.parent == cotovelo[-1] for v in o.data.vertices)


menor, maior = 30.0, 105.0
for _ in range(24):
    T = (menor + maior) / 2
    menor, maior = (T, maior) if mao_no_chao(T) > 0 else (menor, T)
print('MEDIDA tronco inclinado %.1f graus' % T)
HEROICA = dict(peito_=(T, 0, -6), oe=(14, -62, 0), od=(-T - 8, 6, 0), ce=(-24, 0, 0), cd=(-6, 0, 0),
               xe=(-103, -14, 0), xd=(40, 8, 0), je=(103, 0, 0), jd=(50, 0, 0), pee=(0, 0, 0), ped=(70, 0, 0))
pose(IMPACTO, baixa=BAIXA, cab=(40 - T, 0, 0), **HEROICA)
pose(IMPACTO + 4, baixa=BAIXA - .03, cab=(46 - T, 0, 0), **HEROICA)                                                   # amortece
pose(IMPACTO + 10, baixa=BAIXA, cab=(42 - T, 0, 0), **HEROICA)
pose(172, baixa=BAIXA, cab=(42 - T, 0, 0), **HEROICA)                                                            # segura a pose
pose(188, baixa=BAIXA, cab=(4 - T, 0, 0), **HEROICA)                                                          # levanta o rosto
pose(204, baixa=BAIXA, cab=(4 - T, 0, 0), **HEROICA)
pose(228, peito_=(-4, 0, 0), cab=(-4, 0, 0), oe=(-8, -30, 0), od=(0, 20, 0), ce=(-40, 0, 0))               # de pé
pose(FIM, peito_=(-4, 0, 0), cab=(-4, 0, 0), oe=(-8, -30, 0), od=(0, 20, 0), ce=(-40, 0, 0))

# ---- trajetória --------------------------------------------------------------------
dg = bpy.context.evaluated_depsgraph_get()
if 'Mar' in bpy.data.collections:
    bpy.data.collections['Mar'].hide_viewport = True
    dg = bpy.context.evaluated_depsgraph_get()
for o in HEROI.objects:
    o.hide_viewport = True                                  # o raio não pode bater no próprio herói
dg.update()


def chao(x, y, de=200.0):
    h = cena.ray_cast(dg, Vector((x, y, de)), Vector((0, 0, -1)))
    return h[1].z if h[0] else None


torre = bpy.data.objects['torre_principal'].location
p0 = Vector((torre.x, torre.y - 7.5, 0))
p0.z = chao(p0.x, p0.y)
p1 = Vector((33.0, -53.6, 0))      # praça plana do cais, sem escadas
p1.z = chao(p1.x, p1.y, 8.0)
for o in HEROI.objects:
    o.hide_viewport = False
if 'Mar' in bpy.data.collections:
    bpy.data.collections['Mar'].hide_viewport = False
dz = p1.z - p0.z
SUBIDA = 11.0                                              # metros acima da torre no ponto mais alto
b = ((4 * SUBIDA - 2 * dz) + math.sqrt((4 * SUBIDA - 2 * dz) ** 2 - 4 * dz * dz)) / 2
a = dz + b


def voo(f):
    s = min(1.0, max(0.0, (f - PARTIDA) / (IMPACTO - PARTIDA)))
    return Vector((p0.x + (p1.x - p0.x) * s, p0.y + (p1.y - p0.y) * s, p0.z + a * s - b * s * s))


def posicao(f):
    return p0 if f <= PARTIDA else p1 if f >= IMPACTO else voo(f)


for f in [1, PARTIDA] + list(range(PARTIDA + 1, IMPACTO + 1)) + [FIM]:
    raiz.location = posicao(f)
    raiz.keyframe_insert('location', frame=f)


def aparece(o, f):
    for quando, escondido in ((1, True), (f, False)):
        o.hide_viewport = o.hide_render = escondido
        o.keyframe_insert('hide_viewport', frame=quando)
        o.keyframe_insert('hide_render', frame=quando)


def solto(nome, centro, tam, tinta, giro=(0, 0, 0)):
    o = bloco(nome, None, (0, 0, 0), tam, tinta, col=DESTRUICAO, chanfro=.025)
    o.location = centro
    o.rotation_euler = [math.radians(g) for g in giro]
    return o


# ---- rachaduras: só onde há piso na altura do pouso --------------------------------
FENDA = cor('2a1d14')
for i in range(17):
    ang = 2 * math.pi * i / 17 + random.uniform(-.16, .16)
    pts, x, y = [(0.0, 0.0)], 0.0, 0.0
    for passo in range(random.randint(5, 10)):
        ang2 = ang + random.uniform(-.55, .55)
        x, y = x + math.cos(ang2) * .8, y + math.sin(ang2) * .8
        z = chao(p1.x + x, p1.y + y, p1.z + 1.0)
        if z is None or abs(z - p1.z) > .12:
            break
        pts.append((x, y))
    if len(pts) < 2:
        continue
    verts, faces = [], []
    for k, (x, y) in enumerate(pts):
        d = Vector((pts[min(k + 1, len(pts) - 1)][0] - pts[max(k - 1, 0)][0], pts[min(k + 1, len(pts) - 1)][1] - pts[max(k - 1, 0)][1]))
        n = Vector((-d.y, d.x)).normalized() * (.24 * (1 - k / len(pts)) + .025)
        verts += [(x + n.x, y + n.y, 0), (x - n.x, y - n.y, 0)]
    faces = [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(len(pts) - 1)]
    o = objeto('fenda %02d' % i, verts, faces, FENDA, None, DESTRUICAO, chanfro=0)
    o.location = p1 + Vector((0, 0, .035 + i * .0006))
    aparece(o, IMPACTO)
    for f, e in ((IMPACTO, .15), (IMPACTO + 3, .85), (IMPACTO + 7, 1.0)):
        o.scale = (e, e, 1)
        o.keyframe_insert('scale', frame=f)

PEDRAS = [cor(c) for c in ('b9a57f', 'a8926c', 'cdbb95', '8f7a58', 'd8c9a4')]
# placas do piso erguidas num anel (quadradas e retangulares)
for i in range(15):
    ang = 2 * math.pi * i / 15 + random.uniform(-.12, .12)
    r = random.uniform(1.9, 2.7)
    x, y = p1.x + math.cos(ang) * r, p1.y + math.sin(ang) * r
    z = chao(x, y, p1.z + 1.0)
    if z is None or abs(z - p1.z) > .12:
        continue
    larg = random.uniform(.55, 1.0)
    tam = (larg, larg * random.choice((1.0, 1.0, .55)), random.uniform(.22, .34))
    o = solto('placa %02d' % i, (x, y, z - .3), tam, random.choice(PEDRAS))
    incl = random.uniform(22, 48)
    final = Matrix.Rotation(ang + math.pi / 2, 3, 'Z') @ Matrix.Rotation(math.radians(-incl), 3, 'X')
    o.rotation_euler = final.to_euler()
    aparece(o, IMPACTO)
    for f, alto in ((IMPACTO, -.25), (IMPACTO + 4, .55), (IMPACTO + 10, .16)):
        o.location = (x, y, z + alto)
        o.keyframe_insert('location', frame=f)

# pedregulhos em balística: sobem, caem e assentam (quadrados e retângulos)
for i in range(90):
    ang, r = random.uniform(0, 2 * math.pi), random.uniform(.7, 2.6)
    grande = i < 16
    base = random.uniform(.42, .85) if grande else random.uniform(.12, .36)
    tam = (base, base * random.choice((1.0, .55, .7)), base * random.choice((1.0, .6, .45)))
    pos = Vector((p1.x + math.cos(ang) * r, p1.y + math.sin(ang) * r, p1.z + .2))
    vel = Vector((math.cos(ang), math.sin(ang), 0)) * random.uniform(1.0, 5.5) + Vector((0, 0, random.uniform(5.0, 12.5 if not grande else 9.0)))
    giro = Vector([random.uniform(-7, 7) for _ in range(3)])
    o = solto('pedra %02d' % i, pos, tam, random.choice(PEDRAS))
    aparece(o, IMPACTO)
    rot, t, f, dt = Vector((0, 0, random.uniform(0, 6.28))), 0.0, IMPACTO, 1 / 30
    while True:
        o.location, o.rotation_euler = pos, rot
        o.keyframe_insert('location', frame=f)
        o.keyframe_insert('rotation_euler', frame=f)
        if f >= FIM:
            break
        vel.z -= 14.0 * dt
        passo = pos + vel * dt
        piso = chao(passo.x, passo.y, max(pos.z, p1.z) + .5)
        piso = 0.0 if piso is None else piso
        if vel.z < 0 and passo.z - tam[2] / 2 <= piso:       # assenta deitada
            pos = Vector((passo.x, passo.y, piso + tam[2] / 2))
            o.location, o.rotation_euler = pos, (0, 0, rot.z)
            o.keyframe_insert('location', frame=f + 1)
            o.keyframe_insert('rotation_euler', frame=f + 1)
            break
        if piso > passo.z:                                   # parede: para o avanço, continua caindo
            vel.x, vel.y = 0.0, 0.0
            passo = Vector((pos.x, pos.y, passo.z))
        pos, rot, f = passo, rot + giro * dt, f + 1

# poeira em cubos que crescem e somem
for i in range(44):
    ang = 2 * math.pi * i / 44 + random.uniform(-.1, .1)
    o = solto('poeira %02d' % i, p1, (.5, .5, .5), cor(random.choice(('e8dcc0', 'd6c7a5', 'f2ead6'))),
              (0, 0, random.uniform(0, 90)))
    longe = random.uniform(3.2, 6.0)
    aparece(o, IMPACTO)
    for f, r, esc, z in ((IMPACTO, .8, .4, .2), (IMPACTO + 8, longe * .7, random.uniform(1.0, 1.8), .5),
                         (IMPACTO + 26, longe, .05, 1.3)):
        o.location = p1 + Vector((math.cos(ang) * r, math.sin(ang) * r, z))
        o.scale = (esc, esc, esc * .7)
        o.keyframe_insert('location', frame=f)
        o.keyframe_insert('scale', frame=f)
    for quando, esc in ((1, False), (IMPACTO + 27, True)):
        o.hide_viewport = o.hide_render = esc or quando == 1
        o.keyframe_insert('hide_viewport', frame=quando)
        o.keyframe_insert('hide_render', frame=quando)

# ---- câmera: topo da torre, acompanha a queda, termina baixa no cais ----------------
cam = bpy.data.objects.new('Camera do salto', bpy.data.cameras.new('Camera do salto'))
FILMAGEM.objects.link(cam)
cam.data.lens, cam.data.clip_end = 40.0, 6000.0
cena.camera = cam
suave = lambda t: t * t * (3 - 2 * t)
for f in range(1, FIM + 1):
    alvo = posicao(f) + Vector((0, 0, 2.0))
    k = suave(min(1, max(0, (f - PARTIDA) / (IMPACTO - 8 - PARTIDA))))
    longe = math.sin(math.pi * k)                            # abre o quadro no meio do salto
    desloc = Vector((6.5, -14.5, .8)).lerp(Vector((6.0, -13.0, 2.6)), k) + Vector((16, -9, 3)) * longe
    olho = alvo + desloc
    if f >= IMPACTO:
        t = suave(min(1, (f - IMPACTO) / 70))
        olho = alvo + Vector((6.0, -13.0, 2.6)).lerp(Vector((3.2, -11.0, 1.2)), t)
        alvo = alvo.lerp(p1 + Vector((0, 0, 1.7)), t)
        tremor = max(0, 1 - (f - IMPACTO) / 18) * .55
        olho += Vector((random.uniform(-1, 1), 0, random.uniform(-1, 1))) * tremor
    cam.location = olho
    cam.rotation_euler = (alvo - olho).to_track_quat('-Z', 'Y').to_euler()
    cam.keyframe_insert('location', frame=f)
    cam.keyframe_insert('rotation_euler', frame=f)

sol = bpy.data.objects.new('Sol do salto', bpy.data.lights.new('Sol do salto', 'SUN'))
FILMAGEM.objects.link(sol)
sol.data.energy, sol.data.color = 2.6, (1, .93, .82)
sol.rotation_euler = Vector((-.47, .75, -.88)).to_track_quat('-Z', 'Y').to_euler()
mundo = bpy.data.worlds.new('Ceu do salto')
mundo.use_nodes = True
fundo = next(n for n in mundo.node_tree.nodes if n.type == 'BACKGROUND')
fundo.inputs['Color'].default_value = (.20, .50, .90, 1)
fundo.inputs['Strength'].default_value = .9
cena.world = mundo
for nome, f in (('Torre', 1), ('Salto', PARTIDA), ('Impacto', IMPACTO), ('Pose', 188)):
    cena.timeline_markers.new(nome, frame=f)
cena.frame_start, cena.frame_end, cena.render.fps = 1, FIM, 30
cena.render.resolution_x, cena.render.resolution_y = 1280, 720
cena.view_settings.view_transform = 'Standard'
cena.render.use_simplify = False

# medições: apoio no impacto, folga do voo sobre a cidade
cena.frame_set(IMPACTO + 10)
bpy.context.view_layer.update()


def baixo(prefixos):
    return min((o.matrix_world @ v.co).z for o in HEROI.objects if o.type == 'MESH' and o.name.startswith(prefixos)
               for v in o.data.vertices)


print('MEDIDA torre', tuple(round(v, 1) for v in p0), 'pouso', tuple(round(v, 1) for v in p1))
for n in ('Base dedo', 'Base sola', 'Base bota', 'Base joelho', 'Base canela'):
    print('MEDIDA folga %-14s %.2f' % (n, baixo(n) - p1.z))
cena.frame_set(1)
bpy.context.view_layer.update()
print('MEDIDA folga na torre %.2f' % (baixo('Base sola') - p0.z))
for o in HEROI.objects:
    o.hide_viewport = True
folgas = []
for f in range(PARTIDA + 8, IMPACTO - 8, 3):
    cena.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get()
    p = voo(f)
    z = chao(p.x, p.y)
    folgas.append((p.z - (z if z else 0), f))
for o in HEROI.objects:
    o.hide_viewport = False
print('MEDIDA menor folga no voo %.1f m no quadro %d' % min(folgas))
cena.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_personagem.blend'), compress=True)
