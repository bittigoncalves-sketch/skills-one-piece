"""Dupla articulada. Adaptado da construção por vistas de shells_town/fonte/salto_pirata_v7.py.
Os atlas e volumes seguem em v7. A cidade e a animação de salto não são carregadas."""
import bpy, bmesh, math, random, json
import numpy as np
from pathlib import Path
from mathutils import Vector, Matrix, Quaternion

RAIZ = Path(__file__).resolve().parents[1]
V7 = RAIZ.parents[1] / 'remaster/shells_town/fonte/v7'
bpy.ops.wm.read_factory_settings(use_empty=True)
cena = bpy.context.scene
S = 1.95 / 640
ESCALA_STAND = 1.25
def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, GUARDIAO, EFEITOS = colecao('01  ·  Capitão das Marés'), colecao('02  ·  OCEAN MAN'), colecao('03  ·  Técnicas')
FILMAGEM = colecao('04  ·  Estúdio e alvo de ensaio')


def cor(h):
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


# ---------------------------------------------------------------- materiais (sem luz de cena: a cor é a da folha)

def material(nome, tex=None, tinta=None, alfa=False, volume=0, brilho=0, costas_ocultas=False, filtro='Linear'):
    # Pintura original em emissão. O exportador recebe o mesmo mapa de cor.
    m=bpy.data.materials.new(nome)
    m.use_nodes=True
    m.diffuse_color=tinta or (1,1,1,1)
    m.use_backface_culling=costas_ocultas
    nt=m.node_tree
    nt.nodes.clear()
    N,L=nt.nodes.new,nt.links.new
    saida=N('ShaderNodeOutputMaterial')
    em=N('ShaderNodeEmission')
    if tex:
        t=N('ShaderNodeTexImage')
        t.image=bpy.data.images.load(str(tex),check_existing=True)
        if not t.image.packed_file:t.image.pack()
        t.extension,t.interpolation='EXTEND',filtro
        L(t.outputs[0],em.inputs[0])
    else:
        em.inputs[0].default_value=tinta
        rgb=N('ShaderNodeRGB')
        rgb.outputs[0].default_value=tinta
        L(rgb.outputs[0],em.inputs[0])
    L(em.outputs[0],saida.inputs[0])
    m['volume']=volume
    return m
TRACO = material('traco', tinta=cor('120d0c'), costas_ocultas=True)
FORRO = material('forro do casaco', tinta=cor('6e2028'), volume=.45)
PELE = material('pele', tinta=cor('e7ad84'), volume=.3)
OURO = material('ouro', tinta=cor('d4a64c'), volume=.4)
ELO = material('elo de corrente', tinta=cor('b08a48'), volume=.55)


def malha_obj(nome, verts, faces, col, mats, uvs=None, suave=True):
    me = bpy.data.meshes.new(nome)
    me.from_pydata(verts, [], faces)
    me.update()
    if uvs is not None:
        me.uv_layers.new(name='folha').data.foreach_set('uv', np.asarray(uvs, np.float32).ravel())
    for m in mats:
        me.materials.append(m)
    me.polygons.foreach_set('use_smooth', np.full(len(faces), suave))
    me.update()
    o = bpy.data.objects.new(nome, me)
    col.objects.link(o)
    return o


def contorno(o, px=1.25, indice=1):
    """Traço de desenho: casca invertida preta."""
    m = o.modifiers.new('Traco', 'SOLIDIFY')
    m.thickness, m.offset, m.use_flip_normals, m.use_rim = px * S, 1.0, True, False
    m.material_offset = indice


# ---------------------------------------------------------------- rig: juntas vazias em pose neutra
class Boneco:
    def __init__(self, nome, col, cx, chao, juntas):
        self.col, self.cx, self.chao = col, cx, chao
        self.raiz = bpy.data.objects.new(nome, None)
        col.objects.link(self.raiz)
        self.raiz.empty_display_size = .3
        self.pos, self.j, self.pai, self.ordem, self.pecas = {}, {}, {}, [], []
        for n, pai, x, v, d in juntas:
            p = Vector((x * S, d * S, (chao - v) * S))
            o = bpy.data.objects.new('%s %s' % (nome, n), None)
            col.objects.link(o)
            o.empty_display_size, o.rotation_mode = .06, 'QUATERNION'
            o.parent = self.j[pai] if pai else self.raiz
            o.location = p - (self.pos[pai] if pai else Vector())
            self.pos[n], self.j[n], self.pai[n] = p, o, pai
            self.ordem.append(n)

    def prende(self, o, junta):
        if junta not in self.j:                      # par simétrico preso a junta central
            junta = junta.rsplit('_', 1)[0]
        o.parent = self.j[junta]
        o.location = -self.pos[junta]
        self.pecas.append((o, junta))

    def carrega(self, pasta, brilho=0.0):
        info = json.loads((V7 / pasta / 'info.json').read_text())
        for pc in info['pecas']:
            d = np.load(V7 / pasta / (pc['nome'] + '.npz'))
            V = d['V'].astype(float)                                       # (x, profundidade, v) em px
            co = np.stack([V[:, 0] * S, V[:, 1] * S, (self.chao - V[:, 2]) * S], 1)
            mat = material('%s %s' % (pasta, pc['nome']), V7 / pasta / (pc['nome'] + '.png'), volume=.2, brilho=brilho)
            o = malha_obj('Leme %s %s' % (pasta, pc['nome']), co.tolist(), d['F'].tolist(), self.col, [mat], d['uv'])
            if not pc['recorte'] and not pc['nome'].startswith('casaco'):
                cl = pc['cor_lisa'] if pasta == 'pirata' else '86b3ba'
                o.data.materials.append(material('liso %s %s' % (pasta, pc['nome']), tinta=cor(cl), volume=.12 if pc['nome'] == 'cabeca' else .4))
                polis = o.data.polygons
                if pasta == 'pirata' and pc['nome'].startswith(('coxa', 'canela')):
                    idx = range(len(polis))                              # calça: cor base lisa
                elif pasta == 'pirata' and pc['nome'] in ('tronco', 'dragona_d', 'dragona_e'):
                    cl = '2b3550'
                    next(n_ for n_ in o.data.materials[-1].node_tree.nodes if n_.type == 'RGB').outputs[0].default_value = cor(cl)
                    idx = pc['lisas']                                    # ombros: tampa em azul do casaco, não em tom de pele
                elif pasta == 'stand' and pc['nome'].startswith(('peito', 'pe', 'tronco')):
                    idx = []                                             # sem faixa cinza lisa
                elif pasta == 'pirata' and pc['nome'].startswith('braco'):
                    idx = [q.index for q in polis if abs(q.normal.x) > .55 or abs(q.normal.z) > .8]   # lados lisos, frente e costas pintadas
                else:
                    idx = pc['lisas']
                for i in idx:
                    o.data.polygons[i].material_index = 1
                o.data.set_sharp_from_angle(angle=math.radians(52))
            elif pc['cor_lado']:
                o.data.materials.append(material('lado ' + pc['nome'], tinta=cor(pc['cor_lado']), volume=.3))
                for i in pc['lados']:
                    o.data.polygons[i].material_index = 1
            if pc['contorno'] and not pc['nome'].startswith('casaco'):
                o.data.materials.append(TRACO)
                contorno(o, 1.2, len(o.data.materials) - 1)
            self.prende(o, pc['junta'])
            self.pecas_nome = getattr(self, 'pecas_nome', {})
            self.pecas_nome[pc['nome']] = o


J = [('quadril', None, 0, 405, 0), ('peito', 'quadril', 0, 378, 0), ('cabeca', 'peito', 0, 228, 6), ('penas', 'cabeca', -32, 130, 8)]
for s, l in ((1, 'd'), (-1, 'e')):
    J += [('braco_' + l, 'peito', s * 80, 256, 3), ('antebraco_' + l, 'braco_' + l, s * 108, 333, 3),
          ('mao_' + l, 'antebraco_' + l, s * 134, 430, -8), ('coxa_' + l, 'quadril', s * 30, 445, 0),
          ('canela_' + l, 'coxa_' + l, s * 45, 515, 0), ('pe_' + l, 'canela_' + l, s * 52, 645, 4),
          # frente e costas giram no mesmo eixo: com o mesmo alvo o gomo continua uma casca só
          ('aba1_f' + l, 'quadril', s * 60, 372, 4), ('aba2_f' + l, 'aba1_f' + l, s * 90, 484, 6),
          ('aba1_t' + l, 'quadril', s * 60, 372, 4), ('aba2_t' + l, 'aba1_t' + l, s * 90, 484, 6)]
capitao = Boneco('Leme capitao', HEROI, 200.5, 698.0, J)
capitao.carrega('pirata')

G = [('quadril', None, 0, 382, -5), ('peito', 'quadril', 0, 300, -5), ('cabeca', 'peito', 0, 180, -10)]
for s, l in ((1, 'd'), (-1, 'e')):
    G += [('ombreira_' + l, 'peito', s * 78, 225, 0), ('braco_' + l, 'peito', s * 92, 252, 0), ('antebraco_' + l, 'braco_' + l, s * 114, 326, 0),
          ('mao_' + l, 'antebraco_' + l, s * 130, 398, -10), ('coxa_' + l, 'quadril', s * 40, 410, -5),
          ('canela_' + l, 'coxa_' + l, s * 56, 515, -5), ('pe_' + l, 'canela_' + l, s * 68, 650, 5)]
guardiao = Boneco('Leme guardiao', GUARDIAO, 201.0, 698.0, G)
guardiao.carrega('stand', brilho=.9)

exec(open(V7 / 'geometria.py').read())


def casaco(b):
    """Uma malha só, com espessura e pesos suaves entre o quadril e dois ossos por gomo."""
    a, z = b.pecas_nome['casaco_d'], b.pecas_nome['casaco_e']
    b.pecas = [(o, j) for o, j in b.pecas if o not in (a, z)]
    with bpy.context.temp_override(active_object=a, selected_editable_objects=[a, z]):
        bpy.ops.object.join()
    bm = bmesh.new()
    bm.from_mesh(a.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
    bm.to_mesh(a.data)
    bm.free()
    a.name = 'Leme casaco'
    a.parent = None
    a.location = (0, 0, 0)
    ossos = bpy.data.armatures.new('Ossos do casaco')
    arm = bpy.data.objects.new('Leme casaco ossos', ossos)
    b.col.objects.link(arm)
    arm.parent, arm.location = b.j['quadril'], -b.pos['quadril']
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')

    def osso(n, cabeca_, pai=None):
        e = ossos.edit_bones.new(n)
        e.head, e.tail = cabeca_, cabeca_ + Vector((0, 0, -.3))
        if pai:
            e.parent = ossos.edit_bones[pai]
    osso('quadril', b.pos['quadril'])
    nomes = [o + l for o in 'ft' for l in 'de']
    for n in nomes:
        osso('aba1_' + n, b.pos['aba1_' + n], 'quadril')
        osso('aba2_' + n, b.pos['aba2_' + n], 'aba1_' + n)
    bpy.ops.object.mode_set(mode='OBJECT')
    degrau = lambda t: (lambda k: k * k * (3 - 2 * k))(min(1.0, max(0.0, t)))
    grupos = {n: a.vertex_groups.new(name=n) for n in ['quadril'] + ['aba1_' + n for n in nomes] + ['aba2_' + n for n in nomes]}
    for v_ in a.data.vertices:
        x, d, v = v_.co.x / S, v_.co.y / S, 698 - v_.co.z / S
        pano, ponta = degrau((v - 378) / 70), degrau((v - 462) / 62)
        atras = degrau((d + 62) / 124)
        dire = min(1.0, max(0.0, .5 + x / 150)) if v < 490 else float(x > 0)
        grupos['quadril'].add([v_.index], 1 - pano, 'ADD')
        for l, wl in (('d', dire), ('e', 1 - dire)):
            for onde, wo in (('f', 1 - atras), ('t', atras)):
                grupos['aba1_' + onde + l].add([v_.index], pano * (1 - ponta) * wl * wo, 'ADD')
                grupos['aba2_' + onde + l].add([v_.index], pano * ponta * wl * wo, 'ADD')
    a.parent = arm
    a.modifiers.new('Ossos', 'ARMATURE').object = arm
    a.data.polygons.foreach_set('use_smooth', np.ones(len(a.data.polygons), bool))
    a.data.materials.append(FORRO)
    m = a.modifiers.new('Espessura', 'SOLIDIFY')
    m.thickness, m.offset, m.material_offset, m.material_offset_rim = 2.6 * S, -1.0, len(a.data.materials) - 1, len(a.data.materials) - 1
    a.data.materials.append(TRACO)
    contorno(a, 1.2, len(a.data.materials) - 1)
    return arm


ARM = casaco(capitao)
cabeca_extras(capitao)
chapeu(capitao)
franjas(capitao)
cordoes(capitao)
juntas_redondas(capitao, NAVY, (('braco_', 17), ('antebraco_', 12.5)))
juntas_redondas(capitao, material('calca', tinta=cor('33291f'), volume=.4), (('coxa_', 15), ('canela_', 14)))
PELE_M = material('pele da mao', tinta=cor('e0a97f'), volume=.42)
PUNHOS = {l: mao(capitao, l, 'punho', PELE_M, escala=.86) for l in 'de'}
MAO_APONTA, MAO_ABERTA = mao(capitao, 'e', 'aponta', PELE_M), mao(capitao, 'd', 'aberta', PELE_M)

# ---------------------------------------------------------------- poses (direções no mundo; -Y é a frente)
def V(*v):
    return Vector(v).normalized()


def rest_dirs(b):
    r = {}
    for n in b.ordem:
        if n in ('quadril', 'peito', 'cabeca', 'penas'):
            r[n] = V(0, 0, 1)
        elif n.startswith('braco'):
            r[n] = (b.pos['ante' + n] - b.pos[n]).normalized()
        elif n.startswith('antebraco'):
            r[n] = (b.pos['mao' + n[9:]] - b.pos[n]).normalized()
        elif n.startswith('coxa'):
            r[n] = (b.pos['canela' + n[4:]] - b.pos[n]).normalized()
        elif n.startswith('canela'):
            r[n] = (b.pos['pe' + n[6:]] - b.pos[n]).normalized()
        elif n.startswith('pe_'):
            r[n] = V(0, -1, -.25)
        else:
            r[n] = V(0, 0, -1)
    return r


def aplica(b, rest, alvo, f, anterior):
    mundo = {None: Quaternion()}
    for n in b.ordem:
        pai = mundo[b.pai[n]]
        w = pai.copy()
        if n in alvo:
            d = alvo[n]
            if isinstance(d, Quaternion):
                w = d
            else:
                w = (pai @ rest[n]).rotation_difference(d) @ pai
        elif n.startswith('ombreira'):                        # acompanha parte do braço
            lado = n[-1]
            d = alvo.get('braco_' + lado)
            if d is not None:
                giro = (pai @ rest['braco_' + lado]).rotation_difference(d)
                w = Quaternion().slerp(giro, .3) @ pai
        local = pai.inverted() @ w
        if n in anterior:
            local.make_compatible(anterior[n])
        anterior[n] = local.copy()
        mundo[n] = w
        b.j[n].rotation_quaternion = local
        b.j[n].keyframe_insert('rotation_quaternion', frame=f)


def pose(tronco, peito, cabeca, braco_e, ante_e, mao_e, braco_d, ante_d, mao_d, coxa_e, canela_e, pe_e, coxa_d, canela_d, pe_d,
         abas_f, abas_t, abre2=1.0, penas=(0, 0, 1)):
    """abas_f/abas_t = (lado, trás) da aba da direita; a da esquerda espelha o lado."""
    p = dict(quadril=V(*tronco), peito=V(*peito), cabeca=V(*cabeca), penas=V(*penas))
    for n, v in zip(('braco_e', 'antebraco_e', 'mao_e', 'braco_d', 'antebraco_d', 'mao_d', 'coxa_e', 'canela_e', 'pe_e',
                     'coxa_d', 'canela_d', 'pe_d'),
                    (braco_e, ante_e, mao_e, braco_d, ante_d, mao_d, coxa_e, canela_e, pe_e, coxa_d, canela_d, pe_d)):
        p[n] = V(*v)
    abas_t = tuple(np.array(abas_t) * .3 + np.array(abas_f) * .7)     # frente e costas giram juntas: sem vãos nas emendas
    for onde, (lx, ly, lz) in (('f', abas_f), ('t', abas_t)):
        for l, s in (('d', 1), ('e', -1)):
            p['aba1_%s%s' % (onde, l)] = V(s * lx, ly, lz)
            p['aba2_%s%s' % (onde, l)] = V(s * lx * abre2, ly * abre2, lz)
    return p

def orienta(graus, para=(0, 0, 1)):
    """Orientação no mundo: inclina o eixo vertical para 'para' e torce em torno dele."""
    return V(0, 0, 1).rotation_difference(V(*para)) @ Quaternion((0, 0, 1), math.radians(graus))


def quat_mao(dedo, dorso):
    z = -V(*dedo)
    y = -V(*dorso)
    y = (y - z * y.dot(z)).normalized()
    x = y.cross(z)
    return Matrix((x, y, z)).transposed().to_quaternion()


# pose final, lida de "personagem a ser feito.webp" (tela: +X direita, +Z cima, -Y para a câmera)
FINAL = pose((-.05, 0, 1), (-.2, -.06, 1), (-.08, -.12, 1),
             (-.66, -.66, .22), (-.38, -.58, .72), (0, -1, 0),
             (.78, .12, -.6), (.86, -.45, -.22), (0, -1, 0),
             (-.8, -.4, -.45), (-.62, -.22, -.75), (-.55, -1, -.2),
             (.95, .05, -.4), (.08, .22, -1), (.8, -.75, -.2),
             (.5, .1, -.86), (.55, .55, -.62), 1.2, penas=(-.2, 0, 1))
FINAL['quadril'] = orienta(16, (-.05, 0, 1))
FINAL['peito'] = orienta(-16, (-.21, -.07, 1))
FINAL['cabeca'] = orienta(-6, (-.07, -.12, 1))
FINAL['mao_e'] = quat_mao((-.72, -.42, .55), (.1, -.85, .5))
FINAL['mao_d'] = quat_mao((.82, -.35, -.45), (.1, -.8, .55))
for l, dir1, dir2 in (('e', (-.56, .2, -.8), (-.7, .36, -.62)), ('d', (.62, .2, -.76), (.74, .3, -.6))):
    for onde in "ft":
        FINAL["aba1_"+onde+l], FINAL["aba2_"+onde+l] = V(*dir1),V(*dir2)
for o_, _ in guardiao.pecas:                                   # canela estava ~20 px atrás do joelho nas folhas
    if o_.name.endswith(('stand canela_d', 'stand canela_e')):
        for v_ in o_.data.vertices:
            v_.co.y -= 21 * S
exec(open(V7 / 'guardiao_extras.py').read())
for o_, _ in guardiao.pecas:                                   # chanfros nas placas, como na folha
    if o_.name.endswith(('stand cabeca', 'stand peito')):
        bv = o_.modifiers.new('Chanfro', 'BEVEL')
        bv.width, bv.segments, bv.limit_method, bv.angle_limit = 3.2 * S, 2, 'ANGLE', math.radians(32)
        o_.modifiers.move(len(o_.modifiers) - 1, 0)
for junta, k in (('antebraco_e', 1.12), ('mao_e', 1.15), ('antebraco_d', 1.1), ('mao_d', 1.2)):
    guardiao.j[junta].scale = (k, k, k)
# ---- correntes: elos de verdade, redesenhados entre os pontos presos ao corpo --------
def elo(mat):
    bm = bmesh.new()
    aro(bm, Vector(), 7.2, 1.9, eixo=(0, 1, 0), n=12, m=6)
    bmesh.ops.scale(bm, vec=(.68, 1, 1.22), verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('elo ' + mat.name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    me.materials.append(TRACO)
    return me


ELOS = (elo(OURO), elo(OURO2))
correntes = []


def ponto_rest(x, v, d):
    return Vector((x * S, d * S, (698.0 - v) * S))


for s, l in ((1, 'd'), (-1, 'e')):
    for nome, pa, ja, pb, jb, barriga, n in (
            ('peito', (s * 56, 292, -42), 'peito', (s * 120, 386, -12), 'antebraco_' + l, (s * 10, 42, -22), 16),
            ('cinto', (s * 46, 376, -50), 'quadril', (s * 92, 426, -30), 'quadril', (s * 6, 22, -14), 9),
            ('costas', (s * 56, 196, 46), 'peito', (-s * 56, 350, 40), 'quadril', (0, 0, 22), 19)):
        elos = []
        for i in range(n):
            o = bpy.data.objects.new('Leme corrente %s %s %02d' % (nome, l, i), ELOS[i % 2])
            GUARDIAO.objects.link(o)
            o.parent, o.rotation_mode = guardiao.raiz, 'QUATERNION'
            contorno(o, 1.0)
            elos.append(o)
        correntes.append((ponto_rest(*pa), ja, ponto_rest(*pb), jb, Vector((barriga[0] * S, barriga[2] * S, -barriga[1] * S)), elos))
ant_q = {}
ultimo_meio = {}

def correntes_do_corpo(f):
    inv = guardiao.raiz.matrix_world.inverted()
    for pa, ja, pb, jb, barriga, elos in correntes:
        A = inv @ guardiao.j[ja].matrix_world @ (pa - guardiao.pos[ja])
        B = inv @ guardiao.j[jb].matrix_world @ (pb - guardiao.pos[jb])
        C = (A + B) / 2 + barriga * 2
        if elos[0].name.split()[2] in ('peito', 'cinto'):                 # caimento: cai pela gravidade, em curva
            grav = (inv.to_3x3() @ Vector((0, 0, -1))).normalized()
            C = (A + B) / 2 + grav * (B - A).length * .95 + Vector((barriga.x, 0, 0)) * 1.5
        # O meio da corrente conserva parte do movimento. Os dois extremos
        # continuam presos à armadura, inclusive na queda de punho.
        meio=(A+B)*.5
        anterior=ultimo_meio.get(elos[0],meio)
        atraso=(anterior-meio)*.66
        if atraso.length>.079:atraso=atraso.normalized()*.079
        C+=atraso
        ultimo_meio[elos[0]]=meio+atraso
        curva = [A.lerp(C, t).lerp(C.lerp(B, t), t) for t in np.linspace(0, 1, len(elos) * 4)]
        comp = np.concatenate([[0], np.cumsum([(q - p).length for p, q in zip(curva, curva[1:])])])
        for i, o in enumerate(elos):
            alvo = (i + .5) / len(elos) * comp[-1]
            k = min(len(curva) - 2, max(0, int(np.searchsorted(comp, alvo)) - 1))
            t = (alvo - comp[k]) / max(comp[k + 1] - comp[k], 1e-6)
            d = (curva[k + 1] - curva[k]).normalized()
            q = Vector((0, 0, 1)).rotation_difference(d) @ Quaternion((0, 0, 1), math.pi / 2 * (i % 2))
            if o in ant_q:
                q.make_compatible(ant_q[o])
            ant_q[o] = q
            o.location, o.rotation_quaternion = curva[k].lerp(curva[k + 1], t), q
            o.scale = (1, 1, max(1.0, comp[-1] / len(elos) / (13.5 * S)))
            o.keyframe_insert('location', frame=f)
            o.keyframe_insert('rotation_quaternion', frame=f)
            o.keyframe_insert('scale', frame=f)

# Encaixes internos continuam legíveis nos cotovelos dobrados e de perfil.
for s,l in [(1,'d'),(-1,'e')]:
    bm=nova()
    tubo(bm,[P(s*x,141,-4) for x in (24,41,46)], [14*S,18*S,14*S],16)
    aro(bm,P(s*43,141,-4),16,2.2,(1,0,0),1)
    da_bm('Mancal '+l,bm,g,'cabeca',[METAL_G2,OURO])
    for j,r in [('braco_',22),('antebraco_',19),('mao_',16),('pe_',19)]:
        bm=nova()
        bola(bm,g.pos[j+l],r,r,r*1.17)
        da_bm('Encaixe '+j+l,bm,g,j+l,[METAL_G2],traco=.7)
    bm=nova()
    bola(bm,capitao.pos['mao_'+l],13,11,16)
    da_bm('Pulso '+l,bm,capitao,'mao_'+l,[PELE_M],traco=.6)
    # Fileira de botões no canhão da manga.
    bm=nova()
    for v in range(384,422,12):
        bola(bm,P(s*(150+(v-385)*.21),v,-13),3.3)
    da_bm('Botões '+l,bm,capitao,'antebraco_'+l,[OURO],traco=.45)
timao_obj=bpy.data.objects['Stand timao']
centro=P(0,96,-52)
timao_obj.data.transform(Matrix.Translation(-centro))
timao_obj.location+=centro
# A dobra do casaco pode ser animada sem alterar o volume das pernas.
for l in 'ed':
    g.j['mao_'+l].scale=(1.32,)*3
    g.j['antebraco_'+l].scale=(1.08,)*3
# Os punhos são vistos em macro no V. Placas e rebites substituem a projeção
# da folha sobre os dedos (onde o desenho de frente deixava pixels do fundo).
for l in 'ed':
    luva=bpy.data.objects['Stand mao punho '+l]
    luva.data.materials[0]=METAL_G2
    luva.data.materials[1]=OURO
    luva.data.materials[2]=METAL_G
    bm=nova()
    def dorso(x,y,z):return g.pos['mao_'+l]+Vector((x,y,z))*S
    for x in (-13.5,-4.5,4.5,13.5):
        tubo(bm,[dorso(x*.68,-7,-3),dorso(x,-10,-20),dorso(x,-6,-29)],[3*S,4.4*S,4*S],8)
        bola(bm,dorso(x,-5,-29),4,4,4,mat=1)
    aro(bm,dorso(0,-14,-16),6,1.2,(0,1,0),1,n=14)
    bola(bm,dorso(0,-14,-16),4.6,2.2,4.6,mat=2)
    da_bm('Manopla '+l,bm,g,'mao_'+l,[METAL_G,OURO,LUZ],traco=.5)
# Calota acima da viseira. A roda do leme continua livre na frente dela.
bm=nova()
tubo(bm,[P(0,v,-3) for v in (124,114,98,91,88)],[r*S for r in (36,41,38,34,26)],20,achata=1.09)
for v,r,mat in [(115,40,1),(91,34,2)]:
    tubo(bm,[P(r*math.sin(a),v,1.09*r*math.cos(a)-3) for a in np.linspace(0,math.tau,33)],[2*S]*33,7,mat)
for ang in (0,1.1,-1.1,2.04,-2.04):
    pontos=[P(r*math.sin(ang),v,1.09*r*math.cos(ang)-3) for v,r in ((116,41),(99,39),(90,34))]
    tubo(bm,pontos,[1.2*S]*3,6,1)
    bola(bm,pontos[1],2.7,2.7,2.7,mat=2)
da_bm('Calota rebitada',bm,g,'cabeca',[METAL_G,METAL_G2,OURO],traco=.8)
bm=nova()
tubo(bm,[P(0,376,-48),P(0,376,-66)],[15*S,9*S],16)
da_bm('Eixo do cinto',bm,g,'quadril',[OURO2],traco=.8)
bm=nova()
tubo(bm,[P(0,v,4) for v in (204,223,241,263)],[r*S for r in (22,24,27,34)],16)
da_bm('Pescoço',bm,capitao,'peito',[PELE2],traco=.6)
for s,l in [(1,'d'),(-1,'e')]:
    bm=nova()
    c=g.pos['antebraco_'+l]
    tubo(bm,[c+Vector((0,-r*S,0)) for r in (10,18,22)],[r*S for r in (15,14,10)],12)
    aro(bm,c+Vector((0,-18*S,0)),13.4,2,(0,1,0),1)
    bola(bm,c+Vector((0,-22*S,0)),6,2,6,mat=2)
    da_bm('Reforço do cotovelo '+l,bm,g,'antebraco_'+l,[METAL_G,OURO,LUZ],traco=.65)
    # Barras da calça, com dobras acima do couro da bota.
    bm=nova()
    for i in range(3):
        pontos=[]
        for a in np.linspace(-1.15,1.14,13):
            pontos.append(P(s*(46+31*math.sin(a)),510-9*i+6*math.cos(a*2+i)+s*7*a,5-36*math.cos(a)))
        tubo(bm,pontos,[(.5+3*math.sin(t)**.85)*S for t in np.linspace(0,math.pi,13)],6,i%2)
    da_bm('Pregas '+l,bm,capitao,'coxa_'+l,[material('Dobra sarja '+l,tinta=cor('514136'),volume=.5),ESCURO],traco=0)
