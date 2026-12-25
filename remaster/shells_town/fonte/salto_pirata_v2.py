"""Salto do Capitão do Leme, versão 2: malhas reconstruídas da própria arte e coloridas com ela.
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_pirata_v2.py
Entradas em fonte/v2/ (ver LEIA.md de lá). Abre shells_town.blend (não grava nele) e gera salto_pirata_v2.blend."""
import bpy, bmesh, math, random, json
import numpy as np
from pathlib import Path
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree

RAIZ = Path(__file__).resolve().parents[1]
V2 = RAIZ / 'fonte' / 'v2'
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'shells_town.blend'))
cena = bpy.context.scene
random.seed(214)
IMPACTO, FIM, PARTIDA, SURGE = 130, 285, 58, 208

S = 3.3 / 870                   # metros por pixel da arte no plano de referência
OX, OY = 430.0, 1138.0          # pixel da arte que vira a origem (sola esquerda)
LARG, ALT = 864.0, 1152.0
TETA = math.radians(10)         # inclinação da câmera final (e do conjunto): arte continua idêntica
DIST = 14.0                     # distância da câmera final ao plano de referência
GIRO = np.array(Matrix.Rotation(-TETA, 3, 'X'))


def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, GUARDIAO, EFEITOS = colecao('Capitão do Leme v2'), colecao('Guardião v2'), colecao('Aura e onomatopeias')
DESTRUICAO, FILMAGEM = colecao('Impacto'), colecao('Filmagem')


def mundo_da_arte(u, v, z):
    """(u, v) pixel da arte e z metros em direção à câmera -> ponto do mundo que projeta nesse pixel."""
    u, v, z = np.asarray(u, float), np.asarray(v, float), np.asarray(z, float)
    k = (DIST - z) / DIST
    cx, cy = LARG / 2, ALT / 2
    x = (cx - OX) * S + (u - cx) * S * k
    h = (OY - cy) * S + (cy - v) * S * k
    return np.stack(np.broadcast_arrays(x, -z, h), -1) @ GIRO.T


# ---------------------------------------------------------------- materiais
def imagem(nome):
    i = bpy.data.images.load(str(V2 / nome), check_existing=True)
    i.pack()
    return i


def material(nome, tex, alfa=False, volume=0.0, forca=1.0, brilho=0.0):
    """Sem luz de cena: a cor é a da arte. 'volume' escurece o que vira para longe (só no verso)."""
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    saida, t, em = N('ShaderNodeOutputMaterial'), N('ShaderNodeTexImage'), N('ShaderNodeEmission')
    t.image, t.extension = imagem(tex), 'EXTEND'
    cor = t.outputs['Color']
    if volume:
        g, d, mr, mix = N('ShaderNodeNewGeometry'), N('ShaderNodeVectorMath'), N('ShaderNodeMapRange'), N('ShaderNodeVectorMath')
        d.operation, mix.operation = 'DOT_PRODUCT', 'SCALE'
        d.inputs[1].default_value = Vector((-.45, -.55, .70)).normalized()
        L(g.outputs['Normal'], d.inputs[0])
        mr.inputs['From Min'].default_value, mr.inputs['From Max'].default_value = -.4, 1.0
        mr.inputs['To Min'].default_value, mr.inputs['To Max'].default_value = 1 - volume, 1.12
        L(d.outputs['Value'], mr.inputs['Value'])
        L(cor, mix.inputs[0])
        L(mr.outputs['Result'], mix.inputs['Scale'])
        cor = mix.outputs[0]
    L(cor, em.inputs['Color'])
    em.inputs['Strength'].default_value = forca
    if brilho:                                   # veias e olhos turquesa pulsam (acima de 1 satura em turquesa claro)
        sep, sub, mm = N('ShaderNodeSeparateColor'), N('ShaderNodeMath'), N('ShaderNodeMath')
        sub.operation, sub.use_clamp, mm.operation = 'SUBTRACT', True, 'MULTIPLY_ADD'
        L(t.outputs['Color'], sep.inputs['Color'])
        L(sep.outputs['Green'], sub.inputs[0])
        L(sep.outputs['Red'], sub.inputs[1])
        L(sub.outputs[0], mm.inputs[0])
        mm.inputs[2].default_value = forca
        L(mm.outputs[0], em.inputs['Strength'])
        d = mm.inputs[1].driver_add('default_value').driver
        d.expression = '%.3f*max(0, sin(frame*0.2))' % brilho
    final = em.outputs[0]
    if alfa:
        tr, ms = N('ShaderNodeBsdfTransparent'), N('ShaderNodeMixShader')
        L(t.outputs['Alpha'], ms.inputs['Fac'])
        L(tr.outputs[0], ms.inputs[1])
        L(final, ms.inputs[2])
        final = ms.outputs[0]
        m.surface_render_method = 'DITHERED'
    L(final, saida.inputs['Surface'])
    return m


def da_malha(nome, npz, col, mats, recuo=0.0, classe_de_verso=None):
    """Malha alinhada (u, v, profundidade em px) -> objeto no mundo, UV por projeção da arte e 2 materiais."""
    d = np.load(V2 / npz)
    P, F = d['P'].astype(float), d['F'].astype(int)
    u, v = P[:, 0], P[:, 1]
    z = (P[:, 2] - np.median(P[:, 2])) * S - recuo
    co = mundo_da_arte(u, v, z)
    me = bpy.data.meshes.new(nome)
    me.from_pydata(co.tolist(), [], F.tolist())
    me.update()
    uvs = np.stack([u / LARG, 1 - v / ALT], 1)[F.reshape(-1)]
    me.uv_layers.new(name='arte').data.foreach_set('uv', uvs.astype(np.float32).ravel())
    # visível da câmera da arte? (espaço sem perspectiva)
    plano = np.stack([u, -P[:, 2], -v], 1)
    arvore = BVHTree.FromPolygons(plano.tolist(), F.tolist())
    cent = plano[F].mean(1)
    nor = np.cross(plano[F[:, 1]] - plano[F[:, 0]], plano[F[:, 2]] - plano[F[:, 0]])
    nor /= np.linalg.norm(nor, axis=1)[:, None] + 1e-12
    frente = np.zeros(len(F), bool)
    para_camera = Vector((0, -1, 0))
    for i in np.nonzero(nor[:, 1] < .92)[0]:
        # só conta como encoberta se algo passa bem à frente (> 45 px): dobras próximas continuam a mesma pintura
        o = Vector(cent[i]) + para_camera * 45.0
        frente[i] = arvore.ray_cast(o, para_camera)[0] is None
    # maioria entre vizinhas, para não salpicar
    arestas = {}
    for i, f in enumerate(F.tolist()):
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            arestas.setdefault((min(a, b), max(a, b)), []).append(i)
    par = np.array([x[:2] for x in arestas.values() if len(x) > 1])
    for _ in range(3):
        soma, n = frente.astype(float) * 1.2, np.full(len(F), 1.2)
        np.add.at(soma, par[:, 0], frente[par[:, 1]])
        np.add.at(soma, par[:, 1], frente[par[:, 0]])
        np.add.at(n, par[:, 0], 1)
        np.add.at(n, par[:, 1], 1)
        frente = soma / n > .5
    for m in mats:
        me.materials.append(m)
    me.polygons.foreach_set('material_index', np.where(frente, 0, 1).astype(np.int32))
    me.polygons.foreach_set('use_smooth', np.ones(len(F), bool))
    me.update()
    o = bpy.data.objects.new(nome, me)
    col.objects.link(o)
    print('MEDIDA %s: %d faces, %.0f%% pintadas direto pela arte' % (nome, len(F), 100 * frente.mean()))
    return o, P, F, co


M_P = [material('pirata arte', 'p_frente.png', alfa=True), material('pirata verso', 'p_verso.png', volume=.55)]
M_G = [material('guardiao arte', 's_frente.png', alfa=True, brilho=.9), material('guardiao verso', 's_verso.png', volume=.55, brilho=.9)]
pirata, P, F, CO = da_malha('Leme capitao', 'pirata_rig.npz', HEROI, M_P)
# o guardião fica atrás de tudo do capitão; a compensação de perspectiva mantém o desenho no lugar
RECUO = 1.15
guard, PG, FG, COG = da_malha('Leme guardiao', 'stand_al.npz', GUARDIAO, M_G, recuo=RECUO)


# ---------------------------------------------------------------- rig (juntas e pesos vêm de fonte/v2/pesos.py)
RIG = np.load(V2 / 'pirata_rig.npz')
INFO = json.loads(str(RIG['info']))
J, OSSOS, ZMED = INFO['J'], INFO['ossos'], float(np.median(P[:, 2]))
NOMES = [o[0] for o in OSSOS]
W, grupo = RIG['W'].astype(float) / 255, RIG['g']
U, Vv = P[:, 0], P[:, 1]
pernas = (grupo == 2) | (grupo == 3)
mao_e = (grupo == 1) & (U < 380)
resto = grupo == 0


def no_mundo(j):
    return Vector(mundo_da_arte(j[0], j[1], (j[2] - ZMED) * S).tolist())


ossos = bpy.data.armatures.new('Esqueleto do capitao')
rig = bpy.data.objects.new('Leme esqueleto', ossos)
HEROI.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
for nome, pai, a, b in OSSOS:
    e = ossos.edit_bones.new(nome)
    e.head, e.tail = no_mundo(J[a]), no_mundo(J[b])
    if pai:
        e.parent = ossos.edit_bones[pai]
bpy.ops.object.mode_set(mode='OBJECT')

for k, n in enumerate(NOMES):
    g = pirata.vertex_groups.new(name=n)
    q = np.round(W[:, k] * 64).astype(int)
    for valor in np.unique(q[q > 0]):
        g.add(np.nonzero(q == valor)[0].tolist(), valor / 64, 'REPLACE')
pirata.parent = rig
mod = pirata.modifiers.new('Esqueleto', 'ARMATURE')
mod.object = rig
mod.use_deform_preserve_volume = True
# o relevo que completa o desenho só existe na pose da arte (em movimento viraria lasca solta)
g = pirata.vertex_groups.new(name='remendo')
g.add(np.nonzero(RIG['remendo'])[0].tolist(), 1.0, 'REPLACE')
mk = pirata.modifiers.new('Remendo so na pose', 'MASK')
mk.vertex_group, mk.invert_vertex_group = 'remendo', True
for f, ligado in ((1, True), (200, False)):
    mk.show_viewport = mk.show_render = ligado
    mk.keyframe_insert('show_viewport', frame=f)
    mk.keyframe_insert('show_render', frame=f)

# ---------------------------------------------------------------- poses (direções no mundo; -Y é a frente)
def dirs(spine, head, ae, fe, he, ad, fd, hd, te, se, pe_, td, sd, pd_, ce, cd, cc, mg):
    n = dict(tronco=spine, peito=spine, cabeca=head, braco_e=ae, ante_e=fe, mao_e=he, braco_d=ad, ante_d=fd, mao_d=hd,
             coxa_e=te, canela_e=se, pe_e=pe_, coxa_d=td, canela_d=sd, pe_d=pd_, aba_e1=ce[0], aba_e2=ce[1],
             aba_d1=cd[0], aba_d2=cd[1], aba_c=cc, manga=mg)
    return {k: Vector(v).normalized() for k, v in n.items()}


def m(v):
    return (-v[0], v[1], v[2])


PARADO = dirs((0, 0, 1), (0, -.05, 1), (-.32, 0, -1), (-.12, -.12, -1), (-.08, -.15, -1), (.32, 0, -1), (.12, -.12, -1), (.08, -.15, -1),
              (-.10, 0, -1), (-.05, .03, -1), (-.2, -1, -.2), (.10, 0, -1), (.05, .03, -1), (.2, -1, -.2),
              ((-.28, .22, -1), (-.14, .25, -1)), ((.28, .22, -1), (.14, .25, -1)), (0, .28, -1), (-.3, .2, -1))
OLHA = dict(PARADO, cabeca=Vector((.0, -.4, .9)).normalized())
AGACHA = dirs((0, -.55, .83), (0, -.15, 1), (-.45, .7, -.6), (-.3, .2, -1), (-.2, 0, -1), (.45, .7, -.6), (.3, .2, -1), (.2, 0, -1),
              (-.22, -1, -.35), (-.02, .75, -.66), (-.1, -1, -.2), (.22, -1, -.35), (.02, .75, -.66), (.1, -1, -.2),
              ((-.4, .6, -.7), (-.4, .8, -.3)), ((.4, .6, -.7), (.4, .8, -.3)), (0, .7, -.7), (-.4, .7, -.6))
SALTA = dirs((0, -.22, 1), (0, -.2, 1), (-.55, -.1, .9), (-.3, -.2, 1), (-.2, -.3, 1), (.55, -.1, .9), (.3, -.2, 1), (.2, -.3, 1),
             (-.12, -.2, -1), (-.08, .35, -1), (-.1, -.3, -1), (.18, .1, -1), (.1, .7, -.7), (.1, -.1, -1),
             ((-.2, .25, -1), (-.15, .2, -1)), ((.2, .25, -1), (.15, .2, -1)), (0, .2, -1), (-.2, .3, -1))
VOA = dirs((0, -.15, 1), (0, -.3, 1), (-1, -.1, .3), (-1, -.3, .25), (-1, -.4, .2), (1, -.1, .3), (1, -.3, .25), (1, -.4, .2),
           (-.3, -1, -.4), (-.1, .5, -.85), (-.2, -.7, -.7), (.3, -.2, -1), (.1, .9, -.4), (.1, .2, -1),
           ((-.9, .4, .45), (-.8, .3, .7)), ((.9, .4, .45), (.8, .3, .7)), (0, .5, .85), (-.9, .2, .55))
ARMA = dirs((0, .2, 1), (0, -.5, .85), (-.5, .2, 1), (-.1, .1, 1), (0, 0, 1), (.9, -.2, .2), (.5, -.8, .1), (.3, -1, 0),
            (-.25, -1, -.2), (-.05, .4, -.9), (-.1, -1, -.2), (.3, -.5, -.9), (.1, .9, -.4), (.1, .2, -1),
            ((-.6, .3, .75), (-.4, .2, .9)), ((.6, .3, .75), (.4, .2, .9)), (0, .4, .9), (-.5, .2, .85))
POUSO = dirs((0, -.68, .73), (0, -.95, .12), (-.22, -.55, -.8), (-.05, -.25, -1), (0, -.3, -1), (.85, .5, .15), (.55, .75, .2), (.4, .85, .1),
             (-.3, -1, .12), (-.03, .08, -1), (-.15, -1, -.15), (.3, .2, -1), (.15, 1, -.08), (.1, .55, -.85),
             ((-.85, .5, -.2), (-.9, .45, -.05)), ((.85, .5, -.2), (.9, .45, -.05)), (0, 1, -.3), (-.8, .5, -.35))
ERGUE = dict(POUSO, cabeca=Vector((0, -.25, 1)).normalized())

ordem = [o[0] for o in OSSOS]
for pb in rig.pose.bones:
    pb.rotation_mode = 'QUATERNION'


def aplica(alvo, f):
    for pb in rig.pose.bones:
        pb.matrix_basis = Matrix()
    bpy.context.view_layer.update()
    if alvo:
        for n in ordem:
            if n not in alvo:
                continue
            pb = rig.pose.bones[n]
            rest = pb.bone.matrix_local
            cabeca_ = (pb.parent.matrix @ pb.parent.bone.matrix_local.inverted() @ pb.bone.head_local) if pb.parent else pb.bone.head_local
            d0 = (pb.bone.tail_local - pb.bone.head_local).normalized()
            q = d0.rotation_difference(alvo[n])
            if n.startswith(('aba', 'manga')):              # pano: só parte do giro, para não virar membrana
                q = q.slerp(q.__class__(), .45)
            novo = (q.to_matrix() @ rest.to_3x3()).to_4x4()
            novo.translation = cabeca_
            pb.matrix = novo
            bpy.context.view_layer.update()
    for pb in rig.pose.bones:
        pb.keyframe_insert('rotation_quaternion', frame=f)


BOTAS = np.nonzero(pernas & (Vv > 880))[0]
CORPO = np.nonzero(pernas | mao_e | (resto & (Vv > 560)))[0]


def baixo(indices):
    mk.show_viewport = False
    dg = bpy.context.evaluated_depsgraph_get()
    ob = pirata.evaluated_get(dg)
    me = ob.to_mesh()
    co = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get('co', co)
    ob.to_mesh_clear()
    mk.show_viewport = True
    return float(co.reshape(-1, 3)[indices, 2].min())


rig.location = (0, 0, 0)
bpy.context.view_layer.update()
esq = np.nonzero((Vv > 1090) & (U < 330))[0]
dire = np.nonzero((grupo == 3) & (Vv > 970))[0]
CHAO_ARTE = -float(CO[esq, 2].min())                     # sobe o conjunto até a sola esquerda tocar o chão
CALCO = float(CO[dire, 2].min()) + CHAO_ARTE             # altura da pedra sob a bota direita
print('MEDIDA sola esquerda no chao, calco sob a direita %.2f m' % CALCO)
alturas = {}
for f, pose, apoio in ((1, PARADO, 'pe'), (20, OLHA, 'pe'), (36, OLHA, 'pe'), (52, AGACHA, 'pe'), (PARTIDA, AGACHA, 'pe'),
                       (PARTIDA + 6, SALTA, 'ar'), (88, VOA, 'ar'), (112, ARMA, 'ar'), (IMPACTO - 4, ARMA, 'ar'),
                       (IMPACTO, POUSO, 'corpo'), (IMPACTO + 4, POUSO, 'fundo'), (IMPACTO + 10, POUSO, 'corpo'), (166, POUSO, 'corpo'),
                       (180, ERGUE, 'corpo'), (208, None, 'arte'), (FIM, None, 'arte')):
    aplica(pose, f)
    bpy.context.view_layer.update()
    if apoio == 'arte':
        alturas[f] = CHAO_ARTE
    elif apoio == 'ar':
        alturas[f] = -baixo(BOTAS) * .5
    else:
        alturas[f] = -baixo(CORPO) - (.04 if apoio == 'fundo' else 0)


def altura(f):
    q = sorted(alturas)
    return float(np.interp(f, q, [alturas[k] for k in q]))


# ---------------------------------------------------------------- cena, trajetória e destruição (da v1)
def cor(h):
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


def pintado(nome, brilho, rugosidade=.8):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nos = m.node_tree
    b = next(n for n in nos.nodes if n.type == 'BSDF_PRINCIPLED')
    a = nos.nodes.new('ShaderNodeAttribute')
    a.attribute_name = 'Cor'
    nos.links.new(a.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rugosidade
    return m


PEDRA = pintado('Pedra quebrada', 0)


def objeto(nome, verts, faces, tinta, chanfro=.025):
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    a = me.color_attributes.new('Cor', 'FLOAT_COLOR', 'CORNER')
    for d in a.data:
        d.color = tinta
    me.materials.append(PEDRA)
    o = bpy.data.objects.new(nome, me)
    DESTRUICAO.objects.link(o)
    if chanfro:
        b = o.modifiers.new('Chanfro', 'BEVEL')
        b.width, b.segments, b.limit_method = chanfro, 1, 'ANGLE'
    return o


CUBO = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]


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




def aparece(o, f):
    for quando, escondido in ((1, True), (f, False)):
        o.hide_viewport = o.hide_render = escondido
        o.keyframe_insert('hide_viewport', frame=quando)
        o.keyframe_insert('hide_render', frame=quando)


def solto(nome, centro, tam, tinta, giro=(0, 0, 0)):
    x, y, z = (v / 2 for v in tam)
    o = objeto(nome, [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], CUBO, tinta)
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
    o = objeto('fenda %02d' % i, verts, faces, FENDA, chanfro=0)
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


# ---------------------------------------------------------------- raiz do capitão
for f in range(1, FIM + 1):
    rig.location = posicao(f) + Vector((0, 0, altura(f)))
    rig.keyframe_insert('location', frame=f)

# pedra erguida sob a bota direita (a arte põe esse pé mais alto)
pc = Vector((float(CO[dire, 0].mean()), float(CO[dire, 1].mean()), 0))
if CALCO > .06:
    o = solto('calco da bota', p1 + pc + Vector((0, 0, CALCO / 2 - .03)), (.75, .65, CALCO + .06), PEDRAS[0], (-6, 4, 14))
    aparece(o, IMPACTO)


# ---------------------------------------------------------------- guardião, aura e onomatopeias
def cartao(nome, tex, z, col, forca=1.0):
    """Plano de frente para a câmera da arte, cobrindo o quadro inteiro, a z metros (negativo = atrás)."""
    co = mundo_da_arte([0, LARG, LARG, 0], [ALT, ALT, 0, 0], [z] * 4)
    me = bpy.data.meshes.new(nome)
    me.from_pydata(co.tolist(), [], [(0, 1, 2, 3)])
    uv = me.uv_layers.new(name='arte')
    uv.data.foreach_set('uv', np.array([0, 0, 1, 0, 1, 1, 0, 1], np.float32))
    me.materials.append(material(nome, tex, alfa=True, forca=forca))
    o = bpy.data.objects.new(nome, me)
    col.objects.link(o)
    return o


raiz_g = bpy.data.objects.new('Leme guardiao raiz', None)
GUARDIAO.objects.link(raiz_g)
centro_g = Vector((float(COG[:, 0].mean()), float(COG[:, 1].mean()), float(COG[:, 2].mean())))
raiz_g.location = p1 + Vector((0, 0, CHAO_ARTE)) + centro_g
bpy.context.view_layer.update()
aura = cartao('Aura turquesa', 'aura.png', -RECUO - .45, EFEITOS, 1.05)
for o in (guard, aura):
    o.parent = raiz_g
    o.location = -centro_g
    for quando, escondido in ((1, True), (SURGE, False)):
        o.hide_viewport = o.hide_render = escondido
        o.keyframe_insert('hide_viewport', frame=quando)
        o.keyframe_insert('hide_render', frame=quando)
base_g = raiz_g.location.copy()
for f, e, z in ((SURGE, .15, -1.2), (SURGE + 8, .9, -.1), (SURGE + 14, 1.08, .12), (SURGE + 22, 1.0, 0), (248, 1.0, .09),
                (268, 1.0, -.03), (FIM, 1.0, 0)):
    raiz_g.scale, raiz_g.location = (e, e, e), base_g + Vector((0, 0, z))
    raiz_g.keyframe_insert('scale', frame=f)
    raiz_g.keyframe_insert('location', frame=f)

# onomatopeias: os próprios desenhos da arte, um cartão recortado por grupo
letras = cartao('Onomatopeias da arte', 'letras.png', .05, EFEITOS)
letras.location = p1 + Vector((0, 0, CHAO_ARTE))
for quando, escondido in ((1, True), (SURGE + 10, False)):
    letras.hide_viewport = letras.hide_render = escondido
    letras.keyframe_insert('hide_viewport', frame=quando)
    letras.keyframe_insert('hide_render', frame=quando)

# ---------------------------------------------------------------- câmeras
foco = Vector(mundo_da_arte(LARG / 2, ALT / 2, 0).tolist()) + p1 + Vector((0, 0, CHAO_ARTE))
frente_cam = Vector((GIRO @ np.array((0, -1, 0))).tolist())
olho_arte = foco + frente_cam * DIST
rot_arte = (-frente_cam).to_track_quat('-Z', 'Y')
LENTE_ARTE = 24.0 / (2 * (ALT * S / 2) / DIST)          # sensor vertical de 24 mm


def nova_camera(nome):
    c = bpy.data.objects.new(nome, bpy.data.cameras.new(nome))
    FILMAGEM.objects.link(c)
    c.data.sensor_fit, c.data.sensor_height, c.data.clip_end = 'VERTICAL', 24.0, 6000.0
    return c


arte_cam = nova_camera('Camera da arte')
arte_cam.location, arte_cam.rotation_euler, arte_cam.data.lens = olho_arte, rot_arte.to_euler(), LENTE_ARTE
cam = nova_camera('Camera do salto')
cena.camera = cam
suave = lambda t: t * t * (3 - 2 * t)
LENTE = 28.0                                             # equivale aos 42 mm horizontais da v1 em 16:9
for f in range(1, FIM + 1):
    alvo = posicao(f) + Vector((0, 0, 1.9))
    k = suave(min(1, max(0, (f - PARTIDA) / (IMPACTO - 8 - PARTIDA))))
    longe = math.sin(math.pi * k)
    olho = alvo + Vector((5.0, -11.5, .7)).lerp(Vector((5.0, -11.0, 2.2)), k) + Vector((16, -9, 3)) * longe
    if f >= IMPACTO:
        t = suave(min(1, (f - IMPACTO) / 70))
        olho = alvo + Vector((5.0, -11.0, 2.2)).lerp(Vector((2.6, -9.6, 1.0)), t)
        alvo = alvo.lerp(p1 + Vector((0, 0, 1.5)), t)
        olho += Vector((random.uniform(-1, 1), 0, random.uniform(-1, 1))) * max(0, 1 - (f - IMPACTO) / 18) * .55
    rot, lente = (alvo - olho).to_track_quat('-Z', 'Y'), LENTE
    if f >= 186:                                         # assenta exatamente no enquadramento da arte
        t = suave(min(1, (f - 186) / 40))
        olho, rot, lente = olho.lerp(olho_arte, t), rot.slerp(rot_arte, t), LENTE + (LENTE_ARTE - LENTE) * t
    cam.location, cam.rotation_euler, cam.data.lens = olho, rot.to_euler('XYZ', cam.rotation_euler), lente
    cam.keyframe_insert('location', frame=f)
    cam.keyframe_insert('rotation_euler', frame=f)
    cam.data.keyframe_insert('lens', frame=f)

sol = bpy.data.objects.new('Sol do salto', bpy.data.lights.new('Sol do salto', 'SUN'))
FILMAGEM.objects.link(sol)
sol.data.energy, sol.data.color = 2.6, (1, .93, .82)
sol.rotation_euler = Vector((-.47, .75, -.88)).to_track_quat('-Z', 'Y').to_euler()
ceu = bpy.data.worlds.new('Ceu do salto')
ceu.use_nodes = True
fundo = next(n for n in ceu.node_tree.nodes if n.type == 'BACKGROUND')
fundo.inputs['Color'].default_value = (.20, .50, .90, 1)
fundo.inputs['Strength'].default_value = .9
cena.world = ceu
for nome, f in (('Torre', 1), ('Salto', PARTIDA), ('Impacto', IMPACTO), ('Pose', 204), ('Guardião', SURGE)):
    cena.timeline_markers.new(nome, frame=f)
cena.frame_start, cena.frame_end, cena.render.fps = 1, FIM, 30
cena.render.resolution_x, cena.render.resolution_y = 1280, 720
cena.view_settings.view_transform = 'Standard'
cena.render.use_simplify = False
cena.render.engine = 'BLENDER_EEVEE'
print('MEDIDA torre', tuple(round(v, 1) for v in p0), 'pouso', tuple(round(v, 1) for v in p1))
cena.frame_set(FIM)
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_pirata_v2.blend'), compress=True)
