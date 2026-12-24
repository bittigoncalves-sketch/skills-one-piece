"""Salto do Capitão do Leme, versão 4: volumes poligonais das folhas de 4 vistas (juntas + casaco com pesos).
    ~/dev/ferramentas/hunyuan-forma/.venv/bin/python fonte/v7/preparar.py      (gera fonte/v7/)
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_pirata_v7.py
A arte antiga ('personagem a ser feito.webp') é só a referência da pose final e da composição.
Abre shells_town.blend (não grava nele) e gera salto_pirata_v7.blend."""
import bpy, bmesh, math, random, json
import numpy as np
from pathlib import Path
from mathutils import Vector, Matrix, Quaternion

RAIZ = Path(__file__).resolve().parents[1]
V7 = RAIZ / 'fonte' / 'v7'
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'shells_town.blend'))
cena = bpy.context.scene
random.seed(214)
IMPACTO, FIM, PARTIDA, SURGE = 130, 285, 58, 208
S = 3.4 / 640                      # metros por pixel das folhas (capitão com 3,4 m)
ESCALA_STAND = 1.24


def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, GUARDIAO, EFEITOS = colecao('Capitão do Leme v7'), colecao('Guardião v7'), colecao('Aura e onomatopeias')
DESTRUICAO, FILMAGEM = colecao('Impacto'), colecao('Filmagem')


def cor(h):
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


# ---------------------------------------------------------------- materiais (sem luz de cena: a cor é a da folha)
def material(nome, tex=None, tinta=None, alfa=False, volume=0.0, brilho=0.0, costas_ocultas=False, filtro='Linear'):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    saida, em = N('ShaderNodeOutputMaterial'), N('ShaderNodeEmission')
    t = None
    if tex:
        t = N('ShaderNodeTexImage')
        t.image = bpy.data.images.load(str(tex), check_existing=True)
        t.image.pack()
        t.extension, t.interpolation = 'EXTEND', filtro
        saida_cor = t.outputs['Color']
    else:
        rgb = N('ShaderNodeRGB')
        rgb.outputs[0].default_value = tinta
        saida_cor = rgb.outputs[0]
    if volume:
        g, d, mr, mix = N('ShaderNodeNewGeometry'), N('ShaderNodeVectorMath'), N('ShaderNodeMapRange'), N('ShaderNodeVectorMath')
        d.operation, mix.operation = 'DOT_PRODUCT', 'SCALE'
        d.inputs[1].default_value = Vector((-.35, -.6, .72)).normalized()
        L(g.outputs['Normal'], d.inputs[0])
        mr.inputs['From Min'].default_value, mr.inputs['From Max'].default_value = -.3, .8
        mr.inputs['To Min'].default_value, mr.inputs['To Max'].default_value = 1 - volume, 1.0
        L(d.outputs['Value'], mr.inputs['Value'])
        L(saida_cor, mix.inputs[0])
        L(mr.outputs['Result'], mix.inputs['Scale'])
        saida_cor = mix.outputs[0]
    L(saida_cor, em.inputs['Color'])
    if brilho and t:                              # veias e olhos turquesa pulsam
        sep, sub, mm = N('ShaderNodeSeparateColor'), N('ShaderNodeMath'), N('ShaderNodeMath')
        sub.operation, sub.use_clamp, mm.operation = 'SUBTRACT', True, 'MULTIPLY_ADD'
        L(t.outputs['Color'], sep.inputs['Color'])
        L(sep.outputs['Green'], sub.inputs[0])
        L(sep.outputs['Red'], sub.inputs[1])
        L(sub.outputs[0], mm.inputs[0])
        mm.inputs[2].default_value = 1.0
        L(mm.outputs[0], em.inputs['Strength'])
        dr = mm.inputs[1].driver_add('default_value').driver
        dr.expression = '%.3f*max(0, sin(frame*0.2))' % brilho
    final = em.outputs[0]
    if alfa:
        tr, ms = N('ShaderNodeBsdfTransparent'), N('ShaderNodeMixShader')
        L(t.outputs['Alpha'], ms.inputs['Fac'])
        L(tr.outputs[0], ms.inputs[1])
        L(final, ms.inputs[2])
        final = ms.outputs[0]
        m.surface_render_method = 'DITHERED'
    L(final, saida.inputs['Surface'])
    m.use_backface_culling = costas_ocultas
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


def visivel(o, chaves):
    for f, v in chaves:
        o.hide_viewport = o.hide_render = not v
        o.keyframe_insert('hide_viewport', frame=f)
        o.keyframe_insert('hide_render', frame=f)


APONTA = 186
for l in 'de':
    visivel(PUNHOS[l], ((1, True), (APONTA, False)))
for o in (MAO_APONTA, MAO_ABERTA):
    visivel(o, ((1, False), (APONTA, True)))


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


PARADO = pose((0, 0, 1), (0, 0, 1), (0, -.04, 1), (-.33, 0, -1), (-.27, -.1, -1), (-.1, -.1, -1), (.33, 0, -1), (.27, -.1, -1), (.1, -.1, -1),
              (-.19, 0, -1), (-.05, .02, -1), (0, -1, -.25), (.19, 0, -1), (.05, .02, -1), (0, -1, -.25), (.02, -.02, -1), (.02, .02, -1))
OLHA = dict(PARADO, cabeca=V(0, -.4, .9))
AGACHA = pose((0, -.45, .9), (0, -.65, .76), (0, -.15, 1), (-.45, .7, -.6), (-.3, .2, -1), (-.2, 0, -1), (.45, .7, -.6), (.3, .2, -1), (.2, 0, -1),
              (-.22, -1, -.35), (-.02, .75, -.66), (-.1, -1, -.2), (.22, -1, -.35), (.02, .75, -.66), (.1, -1, -.2),
              (.45, .25, -.85), (.35, .85, -.4))
SALTA = pose((0, -.15, 1), (0, -.25, 1), (0, -.2, 1), (-.3, -.25, -.9), (-.1, -.8, -.5), (-.1, -.7, -.7), (.3, -.25, -.9), (.1, -.8, -.5), (.1, -.7, -.7),
             (-.12, -.2, -1), (-.08, .35, -1), (-.1, -.4, -1), (.18, .1, -1), (.1, .7, -.7), (.1, -.3, -1),
             (.15, .12, -1), (.15, .3, -1))
VOA = pose((0, -.1, 1), (0, -.2, 1), (0, -.3, 1), (-.6, -.2, -.75), (-.3, -.8, -.5), (-.2, -.8, -.5), (.6, -.2, -.75), (.3, -.8, -.5), (.2, -.8, -.5),
           (-.3, -1, -.4), (-.1, .5, -.85), (-.2, -.9, -.5), (.3, -.2, -1), (.1, .9, -.4), (.1, -.5, -1),
           (.5, .3, -.8), (.6, .5, -.55), 1.1)
ARMA = pose((0, .1, 1), (0, .25, 1), (0, -.5, .85), (-.5, .2, 1), (-.1, .1, 1), (0, 0, 1), (.9, -.2, .2), (.5, -.8, .1), (.3, -1, 0),
            (-.25, -1, -.2), (-.05, .4, -.9), (-.1, -1, -.3), (.3, -.5, -.9), (.1, .9, -.4), (.1, -.5, -1),
            (.55, .3, -.7), (.62, .5, -.5), 1.1)
POUSO = pose((0, -.3, .95), (0, -.52, .85), (0, -.55, .83), (-.55, -.45, -.7), (-.15, -.35, -.92), (0, -.3, -1), (.85, .3, .2), (.6, .6, .35), (.4, .8, .2),
             (-.3, -1, .12), (-.03, .08, -1), (0, -1, -.2), (.3, .2, -1), (.15, 1, -.08), (0, .3, -1),
             (.55, .12, -.82), (.4, .85, -.36), 1.1)
ERGUE = dict(POUSO, peito=V(0, -.3, .95), cabeca=V(0, -.2, 1))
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
    for onde in 'ft':
        FINAL['aba1_%s%s' % (onde, l)], FINAL['aba2_%s%s' % (onde, l)] = V(*dir1), V(*dir2)
CHEGA = dict(FINAL)
for k in ('braco_e', 'antebraco_e'):
    CHEGA[k] = V(-.55, -.3, -.6)


def vento(base, k):
    p = dict(base)
    for n in list(p):
        if n.startswith('aba'):
            fase = (0 if n.endswith('d') else 2.1) + (1.0 if n.startswith('aba2') else 0) 
            forca = .13 if n.startswith('aba2') else .06
            p[n] = (p[n] + Vector((0, forca * math.sin(k + fase), forca * .5 * math.cos(k + fase)))).normalized()
    p['penas'] = V(-.2 + .12 * math.sin(k * 1.3), .05 * math.cos(k), 1)
    for n, a in (('peito', .016), ('cabeca', .011), ('antebraco_d', .03), ('antebraco_e', .014)):
        r = Quaternion((0, 1, 0), a * math.sin(k * .8))
        p[n] = r @ p[n]
    return p


rc, anterior = rest_dirs(capitao), {}
chaves = [(1, PARADO, 'pe'), (20, OLHA, 'pe'), (36, OLHA, 'pe'), (52, AGACHA, 'pe'), (PARTIDA, AGACHA, 'pe'),
          (PARTIDA + 6, SALTA, 'ar'), (88, VOA, 'ar'), (112, ARMA, 'ar'), (IMPACTO - 4, ARMA, 'ar'),
          (IMPACTO, POUSO, 'corpo'), (IMPACTO + 4, POUSO, 'fundo'), (IMPACTO + 10, POUSO, 'corpo'), (166, POUSO, 'corpo'),
          (180, ERGUE, 'corpo'), (APONTA, CHEGA, 'corpo'), (198, FINAL, 'pe')]
chaves += [(f, vento(FINAL, (f - 198) * .17), 'pe') for f in range(204, FIM, 6)] + [(FIM, vento(FINAL, (FIM - 198) * .17), 'pe')]
for f, p, _ in chaves:
    aplica(capitao, rc, p, f, anterior)


for junta, k in (('antebraco_e', 1.2), ('mao_e', 1.62), ('antebraco_d', 1.05), ('mao_d', 1.15), ('pe_e', 1.14)):
    for f, e in ((1, 1.0), (APONTA - 4, 1.0), (198, k), (FIM, k)):
        capitao.j[junta].scale = (e, e, e)
        capitao.j[junta].keyframe_insert('scale', frame=f)
# casaco: os ossos repetem o giro das juntas
for f in range(1, FIM + 1):
    cena.frame_set(f)
    for pb in ARM.pose.bones:
        if pb.name == 'quadril':
            continue
        M = pb.bone.matrix_local.to_quaternion()
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = M.inverted() @ capitao.j[pb.name].rotation_quaternion @ M
        pb.keyframe_insert('rotation_quaternion', frame=f)
        if pb.name.startswith('aba1'):
            k = 1 + .18 * min(1.0, max(0.0, (f - APONTA) / 12))     # casaco abre mais na pose
            pb.scale = (k, k, k)
            pb.keyframe_insert('scale', frame=f)
cena.frame_set(1)


def mais_baixo(boneco, nomes=None):
    bpy.context.view_layer.update()
    z = 1e9
    for o, _ in boneco.pecas:
        if nomes and not any(n in o.name for n in nomes):
            continue
        co = np.empty(len(o.data.vertices) * 3, np.float32)
        o.data.vertices.foreach_get('co', co)
        M = np.array(o.matrix_world)
        z = min(z, float((co.reshape(-1, 3) @ M[2, :3] + M[2, 3]).min()))
    return z


CORPO = ('bota', 'coxa', 'canela', 'quadril', 'mao', 'antebraco', 'punho')
alturas = {}
for f, p, apoio in chaves:
    cena.frame_set(f)
    capitao.raiz.location = (0, 0, 0)
    if apoio == 'ar':
        alturas[f] = -mais_baixo(capitao, ('bota',)) * .5
    else:
        alturas[f] = -mais_baixo(capitao, ('bota',) if apoio == 'pe' else CORPO) - (.04 if apoio == 'fundo' else 0)
cena.frame_set(1)


def altura(f):
    q = sorted(alturas)
    return float(np.interp(f, q, [alturas[k] for k in q]))


# ---------------------------------------------------------------- cena, trajetória e destruição (da v1)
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
    capitao.raiz.location = posicao(f) + Vector((0, 0, altura(f)))
    capitao.raiz.keyframe_insert('location', frame=f)


def cartao(nome, tex, larg, alt, col, origem_base=False, filtro='Linear'):
    z0, z1 = (0, alt) if origem_base else (-alt / 2, alt / 2)
    o = malha_obj(nome, [(-larg / 2, 0, z0), (larg / 2, 0, z0), (larg / 2, 0, z1), (-larg / 2, 0, z1)], [(0, 1, 2, 3)], col,
                  [material(nome, tex, alfa=True, filtro=filtro)], [(0, 0), (1, 0), (1, 1), (0, 1)], suave=False)
    return o


# sombra de contato
N_ = 128
yy, xx = np.mgrid[0:N_, 0:N_] / (N_ - 1) * 2 - 1
a_ = np.clip(1 - np.sqrt(xx ** 2 + yy ** 2), 0, 1) ** .7 * .62
img = bpy.data.images.new('sombra', N_, N_, alpha=True)
img.pixels.foreach_set(np.dstack([np.full((N_, N_, 3), .05), a_]).astype(np.float32).ravel())
img.pack()
tmp = V7 / 'sombra.png'
img.filepath_raw, img.file_format = str(tmp), 'PNG'
img.save()
sombra = cartao('Sombra no chao', tmp, 3.2, 3.2, EFEITOS)
sombra.rotation_euler = (math.radians(-90), 0, 0)
sombra.location = p1 + Vector((0, 0, .06))
visivel(sombra, ((1, False), (IMPACTO, True)))

# ---------------------------------------------------------------- guardião
guardiao.raiz.scale = (ESCALA_STAND,) * 3
base_g = p1 + Vector((.84, 1.3, .42))
NEUTRO = {'quadril': V(0, 0, 1), 'peito': V(0, 0, 1), 'cabeca': V(0, 0, 1)}
rg = rest_dirs(guardiao)
for n in guardiao.ordem:
    if not n.startswith(('ombreira', 'pe_')):
        NEUTRO[n] = rg[n]
BATE = dict(NEUTRO, quadril=orienta(14, (.04, 0, 1)), peito=orienta(-17, (.07, -.1, 1)), cabeca=orienta(-8, (-.08, -.14, 1)),
            braco_e=V(-.86, -.1, .5), antebraco_e=V(.18, -.2, .96), mao_e=quat_mao((.32, -.22, .92), (-.15, -1, -.1)),
            braco_d=V(.58, .02, -.82), antebraco_d=V(.5, -.78, .02), mao_d=quat_mao((.25, -.95, -.1), (.55, -.2, .8)),
            coxa_e=V(-.3, -.15, -1), canela_e=V(-.12, .12, -1), coxa_d=V(.24, -.35, -.9), canela_d=V(.08, .28, -1))
ant_g = {}
poses_g = [(SURGE, NEUTRO), (SURGE + 8, NEUTRO), (SURGE + 22, BATE)]
for f in range(SURGE + 30, FIM + 1, 8):
    k = (f - SURGE) * .15
    p = dict(BATE)
    for n, amp in (('peito', .02), ('antebraco_e', .04), ('antebraco_d', .04), ('cabeca', .012)):
        p[n] = Quaternion((0, 1, 0), amp * math.sin(k)) @ p[n]
    poses_g.append((f, p))
for f, p in poses_g:
    aplica(guardiao, rg, p, f, ant_g)
for f, e, z in ((SURGE, .15, -1.3), (SURGE + 8, .92, -.15), (SURGE + 14, 1.035, .05), (SURGE + 22, 1.0, 0), (248, 1.0, .08),
                (268, 1.0, -.03), (FIM, 1.0, .07)):
    guardiao.raiz.scale, guardiao.raiz.location = (e * ESCALA_STAND,) * 3, base_g + Vector((0, 0, z))
    guardiao.raiz.keyframe_insert('scale', frame=f)
    guardiao.raiz.keyframe_insert('location', frame=f)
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
for o, _ in guardiao.pecas:
    visivel(o, ((1, False), (SURGE, True)))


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
            visivel(o, ((1, False), (SURGE, True)))
            elos.append(o)
        correntes.append((ponto_rest(*pa), ja, ponto_rest(*pb), jb, Vector((barriga[0] * S, barriga[2] * S, -barriga[1] * S)), elos))
ant_q = {}
for f in list(range(SURGE, FIM + 1, 2)) + [FIM]:
    cena.frame_set(f)
    inv = guardiao.raiz.matrix_world.inverted()
    for pa, ja, pb, jb, barriga, elos in correntes:
        A = inv @ guardiao.j[ja].matrix_world @ (pa - guardiao.pos[ja])
        B = inv @ guardiao.j[jb].matrix_world @ (pb - guardiao.pos[jb])
        C = (A + B) / 2 + barriga * 2
        if elos[0].name.split()[2] in ('peito', 'cinto'):                 # caimento: cai pela gravidade, em curva
            grav = (inv.to_3x3() @ Vector((0, 0, -1))).normalized()
            C = (A + B) / 2 + grav * (B - A).length * .95 + Vector((barriga.x, 0, 0)) * 1.5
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

exec(open(V7 / 'cenario.py').read())

# ---------------------------------------------------------------- câmeras
DIST, HV, TETA = 14.0, 5.25, math.radians(9)
foco = p1 + Vector((.08, 0, 2.3))
frente_cam = Vector((0, -math.cos(TETA), math.sin(TETA)))
olho_arte = foco + frente_cam * DIST
rot_arte = (-frente_cam).to_track_quat('-Z', 'Y')
LENTE_ARTE = 24.0 / (HV / DIST)


def nova_camera(nome):
    c = bpy.data.objects.new(nome, bpy.data.cameras.new(nome))
    FILMAGEM.objects.link(c)
    c.data.sensor_fit, c.data.sensor_height, c.data.clip_end = 'VERTICAL', 24.0, 6000.0
    return c


arte_cam = nova_camera('Camera da arte')
arte_cam.location, arte_cam.rotation_euler, arte_cam.data.lens = olho_arte, rot_arte.to_euler(), LENTE_ARTE

# onomatopeias e linhas de velocidade presas à câmera da pose
for i, (x0, y0, x1, y1) in enumerate(json.loads((V7 / 'letras.json').read_text())):
    prof = DIST - 6.5
    k = HV / 1152 * prof / DIST
    o = cartao('Onomatopeia %d' % i, V7 / ('letra%d.png' % i), (x1 - x0) * k, (y1 - y0) * k, EFEITOS)
    o.parent = arte_cam
    o.rotation_euler = (math.radians(-90), 0, 0)
    o.location = (((x0 + x1) / 2 - 432) * k * 1.55, (576 - (y0 + y1) / 2) * k, -prof)
    ini = SURGE + 6 + i * 3
    visivel(o, ((1, False), (ini, True)))
    for f, e in ((ini, 2.0), (ini + 5, .92), (ini + 9, 1.0)):
        o.scale = (e, e, e)
        o.keyframe_insert('scale', frame=f)
prof = DIST - 6.0
alt = HV * prof / DIST * 1.04
linhas = cartao('Linhas de velocidade', V7 / 'linhas.png', alt * 16 / 9, alt, EFEITOS)
linhas.parent, linhas.rotation_euler, linhas.location = arte_cam, (math.radians(-90), 0, 0), (0, 0, -prof)
visivel(linhas, ((1, False), (204, True)))

cam = nova_camera('Camera do salto')
cena.camera = cam
suave = lambda t: t * t * (3 - 2 * t)
LENTE = 28.0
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
    if f >= 182:                                         # assenta no enquadramento da arte
        t = suave(min(1, (f - 182) / 30))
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
for nome, f in (('Torre', 1), ('Salto', PARTIDA), ('Impacto', IMPACTO), ('Pose', 198), ('Guardião', SURGE)):
    cena.timeline_markers.new(nome, frame=f)
cena.frame_start, cena.frame_end, cena.render.fps = 1, FIM, 30
cena.render.resolution_x, cena.render.resolution_y = 1280, 720
cena.view_settings.view_transform = 'Standard'
cena.render.use_simplify = False
cena.render.engine = 'BLENDER_EEVEE'
print('MEDIDA torre', tuple(round(v, 1) for v in p0), 'pouso', tuple(round(v, 1) for v in p1))
cena.frame_set(FIM)
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_pirata_v7.blend'), compress=True)
