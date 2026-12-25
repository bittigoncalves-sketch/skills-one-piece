"""Salto do Capitão do Leme, versão 3: modelos das folhas de 4 vistas (peças rígidas por junta).
    ~/dev/ferramentas/hunyuan-forma/.venv/bin/python fonte/v3/preparar.py      (gera fonte/v3/)
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_pirata_v3.py
A arte antiga ('personagem a ser feito.webp') é só a referência da pose final e da composição.
Abre shells_town.blend (não grava nele) e gera salto_pirata_v3.blend."""
import bpy, bmesh, math, random, json
import numpy as np
from pathlib import Path
from mathutils import Vector, Matrix, Quaternion

RAIZ = Path(__file__).resolve().parents[1]
V3 = RAIZ / 'fonte' / 'v3'
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'shells_town.blend'))
cena = bpy.context.scene
random.seed(214)
IMPACTO, FIM, PARTIDA, SURGE = 130, 285, 58, 208
S = 3.4 / 640                      # metros por pixel das folhas (capitão com 3,4 m)
ESCALA_STAND = 1.15


def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, GUARDIAO, EFEITOS = colecao('Capitão do Leme v3'), colecao('Guardião v3'), colecao('Aura e onomatopeias')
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
        info = json.loads((V3 / pasta / 'info.json').read_text())
        for pc in info['pecas']:
            d = np.load(V3 / pasta / (pc['nome'] + '.npz'))
            V = d['V'].astype(float)                                       # (x, profundidade, v) em px
            co = np.stack([V[:, 0] * S, V[:, 1] * S, (self.chao - V[:, 2]) * S], 1)
            mat = material('%s %s' % (pasta, pc['nome']), V3 / pasta / (pc['nome'] + '.png'), volume=.16, brilho=brilho)
            o = malha_obj('Leme %s %s' % (pasta, pc['nome']), co.tolist(), d['F'].tolist(), self.col, [mat], d['uv'],
                          suave=not pc['casca'])
            if pc['casca']:                                                # aba: espessura com forro por dentro
                o.data.materials.append(FORRO)
                m = o.modifiers.new('Espessura', 'SOLIDIFY')
                m.thickness, m.offset, m.material_offset, m.material_offset_rim = 2.2 * S, -1.0, 1, 1
                o.data.polygons.foreach_set('use_smooth', np.ones(len(o.data.polygons), bool))
                o.data.materials.append(TRACO)
                contorno(o, 1.3, 2)
            else:
                if pc['cor_lado']:                                         # espessura das peças finas: cor lisa
                    o.data.materials.append(material('lado ' + pc['nome'], tinta=cor(pc['cor_lado']), volume=.3))
                    for i in pc['lados']:
                        o.data.polygons[i].material_index = 1
                if pc['contorno']:
                    o.data.materials.append(TRACO)
                    contorno(o, 1.25, len(o.data.materials) - 1)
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

# ---------------------------------------------------------------- mão que aponta (troca com o punho na pose)
def caixa(nome, col, dims, centro, mat, chanfro=1.6, giro=None):
    x, y, z = (v * S / 2 for v in dims)
    q = giro or Quaternion()
    c = Vector(centro) * S
    vs = [q @ Vector((sx * x, sy * y, sz * z)) + c for sz in (-1, 1) for sy in (-1, 1) for sx in (-1, 1)]
    fs = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (1, 3, 7, 5), (3, 2, 6, 7), (2, 0, 4, 6)]
    o = malha_obj(nome, vs, fs, col, [mat, TRACO], suave=False)
    b = o.modifiers.new('Chanfro', 'BEVEL')
    b.width, b.segments = chanfro * S, 2
    contorno(o, 1.3)
    return o


def mao_apontando(boneco, junta):
    """Construída no referencial da junta: -Z segue o dedo, -Y é a frente."""
    base = boneco.pos[junta]
    partes = [((27, 22, 24), (0, 0, -12), PELE, None), ((10, 11, 24), (-7, -2, -34), PELE, None),
              ((9, 10, 18), (-7, -2, -53), PELE, None), ((11.5, 12.5, 5), (-7, -2, -31), OURO, None)]
    for k, dx in enumerate((2, 10)):
        partes += [((8.5, 13, 13), (dx, -2, -29), PELE, None), ((8.5, 9, 11), (dx, 5, -26), PELE, None),
                   ((9.5, 14, 4), (dx, -2, -27), OURO, None)]
    partes.append(((9, 10, 22), (-15, -8, -20), PELE, Quaternion((0, 1, 0), math.radians(28))))
    objs = []
    for i, (dim, c, mat, q) in enumerate(partes):
        o = caixa('Leme dedo %02d' % i, boneco.col, dim, c, mat, giro=q)
        o.parent = boneco.j[junta]
        objs.append(o)
    return objs


apontando = mao_apontando(capitao, 'mao_e')


def visivel(o, chaves):
    for f, v in chaves:
        o.hide_viewport = o.hide_render = not v
        o.keyframe_insert('hide_viewport', frame=f)
        o.keyframe_insert('hide_render', frame=f)


APONTA = 186
visivel(capitao.pecas_nome['mao_e'], ((1, True), (APONTA, False)))
for o in apontando:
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
SALTA = pose((0, -.15, 1), (0, -.25, 1), (0, -.2, 1), (-.55, -.1, .9), (-.3, -.2, 1), (-.2, -.3, 1), (.55, -.1, .9), (.3, -.2, 1), (.2, -.3, 1),
             (-.12, -.2, -1), (-.08, .35, -1), (-.1, -.4, -1), (.18, .1, -1), (.1, .7, -.7), (.1, -.3, -1),
             (.15, .12, -1), (.15, .3, -1))
VOA = pose((0, -.1, 1), (0, -.2, 1), (0, -.3, 1), (-1, -.1, .3), (-1, -.3, .25), (-1, -.4, .2), (1, -.1, .3), (1, -.3, .25), (1, -.4, .2),
           (-.3, -1, -.4), (-.1, .5, -.85), (-.2, -.9, -.5), (.3, -.2, -1), (.1, .9, -.4), (.1, -.5, -1),
           (.9, .25, -.15), (.7, .8, .15), 1.15)
ARMA = pose((0, .1, 1), (0, .25, 1), (0, -.5, .85), (-.5, .2, 1), (-.1, .1, 1), (0, 0, 1), (.9, -.2, .2), (.5, -.8, .1), (.3, -1, 0),
            (-.25, -1, -.2), (-.05, .4, -.9), (-.1, -1, -.3), (.3, -.5, -.9), (.1, .9, -.4), (.1, -.5, -1),
            (.8, .2, .35), (.6, .6, .55), 1.1)
POUSO = pose((0, -.3, .95), (0, -.52, .85), (0, -.55, .83), (-.55, -.45, -.7), (-.15, -.35, -.92), (0, -.3, -1), (.85, .3, .2), (.6, .6, .35), (.4, .8, .2),
             (-.3, -1, .12), (-.03, .08, -1), (0, -1, -.2), (.3, .2, -1), (.15, 1, -.08), (0, .3, -1),
             (.55, .12, -.82), (.4, .85, -.36), 1.1)
ERGUE = dict(POUSO, peito=V(0, -.3, .95), cabeca=V(0, -.2, 1))
# pose final, lida da arte antiga: indicador para a câmera, outra mão aberta ao lado, pernas abertas, casaco ao vento
FINAL = pose((-.04, 0, 1), (-.13, -.06, 1), (-.08, -.12, 1),
             (-.9, -.38, -.05), (-.72, -.62, .36), (-.78, -.45, .4),
             (.68, .05, -.55), (.95, -.35, -.12), (.9, -.4, -.35),
             (-.66, -.24, -.71), (-.42, .02, -.91), (-.35, -1, -.2),
             (.88, -.35, -.42), (.0, .06, -1), (.45, -1, -.2),
             (.34, .06, -.94), (.42, .55, -.72), 1.15, penas=(-.2, 0, 1))
for l, dir1, dir2 in (('e', (-.62, .14, -.77), (-.74, .24, -.63)), ('d', (.46, .1, -.88), (.6, .16, -.78))):
    for onde in 'ft':                                  # na arte o vento joga o casaco para a esquerda do quadro
        FINAL['aba1_%s%s' % (onde, l)], FINAL['aba2_%s%s' % (onde, l)] = V(*dir1), V(*dir2)
CHEGA = dict(FINAL)
for k in ('braco_e', 'antebraco_e', 'mao_e'):
    CHEGA[k] = V(-.5, -.3, -.6)


def vento(base, k):
    p = dict(base)
    for n in list(p):
        if n.startswith('aba'):
            fase = (0 if n.endswith('d') else 2.1) + (1.0 if n.startswith('aba2') else 0) 
            forca = .13 if n.startswith('aba2') else .06
            p[n] = (p[n] + Vector((0, forca * math.sin(k + fase), forca * .5 * math.cos(k + fase)))).normalized()
    p['penas'] = V(-.2 + .12 * math.sin(k * 1.3), .05 * math.cos(k), 1)
    for n, a in (('peito', .018), ('cabeca', .012), ('antebraco_d', .03), ('mao_e', .012)):
        p[n] = (p[n] + Vector((a * math.sin(k * .8), 0, a * math.cos(k * .8)))).normalized()
    return p


rc, anterior = rest_dirs(capitao), {}
chaves = [(1, PARADO, 'pe'), (20, OLHA, 'pe'), (36, OLHA, 'pe'), (52, AGACHA, 'pe'), (PARTIDA, AGACHA, 'pe'),
          (PARTIDA + 6, SALTA, 'ar'), (88, VOA, 'ar'), (112, ARMA, 'ar'), (IMPACTO - 4, ARMA, 'ar'),
          (IMPACTO, POUSO, 'corpo'), (IMPACTO + 4, POUSO, 'fundo'), (IMPACTO + 10, POUSO, 'corpo'), (166, POUSO, 'corpo'),
          (180, ERGUE, 'corpo'), (APONTA, CHEGA, 'corpo'), (198, FINAL, 'pe')]
chaves += [(f, vento(FINAL, (f - 198) * .17), 'pe') for f in range(204, FIM, 6)] + [(FIM, vento(FINAL, (FIM - 198) * .17), 'pe')]
for f, p, _ in chaves:
    aplica(capitao, rc, p, f, anterior)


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
tmp = V3 / 'sombra.png'
img.filepath_raw, img.file_format = str(tmp), 'PNG'
img.save()
sombra = cartao('Sombra no chao', tmp, 3.2, 3.2, EFEITOS)
sombra.rotation_euler = (math.radians(-90), 0, 0)
sombra.location = p1 + Vector((0, 0, .06))
visivel(sombra, ((1, False), (IMPACTO, True)))

# ---------------------------------------------------------------- guardião
guardiao.raiz.scale = (ESCALA_STAND,) * 3
base_g = p1 + Vector((.86, 1.25, .36))
NEUTRO = {'quadril': V(0, 0, 1), 'peito': V(0, 0, 1), 'cabeca': V(0, 0, 1)}
rg = rest_dirs(guardiao)
for n in guardiao.ordem:
    if not n.startswith(('ombreira', 'pe_')):
        NEUTRO[n] = rg[n]
BATE = dict(NEUTRO, quadril=V(.04, 0, 1), peito=V(.06, -.1, 1), cabeca=V(-.08, -.16, 1),
            braco_e=V(-1, -.12, .12), antebraco_e=V(.12, -.22, 1), mao_e=V(.18, -.25, 1),
            braco_d=V(.72, -.1, -.68), antebraco_d=V(.12, -.62, .72), mao_d=V(.05, -.75, .66),
            coxa_e=V(-.3, -.12, -1), canela_e=V(-.12, .12, -1), coxa_d=V(.26, -.3, -.92), canela_d=V(.1, .25, -1))
ant_g = {}
poses_g = [(SURGE, NEUTRO), (SURGE + 8, NEUTRO), (SURGE + 22, BATE)]
for f in range(SURGE + 30, FIM + 1, 8):
    k = (f - SURGE) * .15
    p = dict(BATE)
    for n, amp in (('peito', .02), ('antebraco_e', .04), ('antebraco_d', .04), ('cabeca', .012)):
        p[n] = (p[n] + Vector((amp * math.sin(k), 0, amp * math.cos(k)))).normalized()
    poses_g.append((f, p))
for f, p in poses_g:
    aplica(guardiao, rg, p, f, ant_g)
for f, e, z in ((SURGE, .15, -1.3), (SURGE + 8, .92, -.15), (SURGE + 14, 1.09, .14), (SURGE + 22, 1.0, 0), (248, 1.0, .12),
                (268, 1.0, -.03), (FIM, 1.0, .07)):
    guardiao.raiz.scale, guardiao.raiz.location = (e * ESCALA_STAND,) * 3, base_g + Vector((0, 0, z))
    guardiao.raiz.keyframe_insert('scale', frame=f)
    guardiao.raiz.keyframe_insert('location', frame=f)
for o, _ in guardiao.pecas:
    visivel(o, ((1, False), (SURGE, True)))


# ---- correntes: elos de verdade, redesenhados entre os pontos presos ao corpo --------
def elo():
    bm = bmesh.new()
    R, r, n, m = 6.2 * S, 2.0 * S, 12, 6
    vs = []
    for i in range(n):
        a = 2 * math.pi * i / n
        for k in range(m):
            b = 2 * math.pi * k / m
            vs.append(bm.verts.new(((R * .66 + r * math.cos(b)) * math.cos(a), r * math.sin(b), (R + r * math.cos(b)) * math.sin(a))))
    for i in range(n):
        for k in range(m):
            bm.faces.new((vs[i * m + k], vs[((i + 1) % n) * m + k], vs[((i + 1) % n) * m + (k + 1) % m], vs[i * m + (k + 1) % m]))
    me = bpy.data.meshes.new('elo')
    bm.to_mesh(me)
    bm.free()
    me.materials.append(ELO)
    me.materials.append(TRACO)
    return me


ELOMESH = elo()
correntes = []


def ponto_rest(x, v, d):
    return Vector((x * S, d * S, (698.0 - v) * S))


for s, l in ((1, 'd'), (-1, 'e')):
    for nome, pa, ja, pb, jb, barriga, n in (
            ('peito', (s * 56, 292, -42), 'peito', (s * 120, 386, -12), 'antebraco_' + l, (s * 10, 42, -22), 22),
            ('cinto', (s * 46, 376, -50), 'quadril', (s * 92, 426, -30), 'quadril', (s * 6, 22, -14), 13),
            ('costas', (s * 56, 196, 46), 'peito', (-s * 56, 350, 40), 'quadril', (0, 0, 22), 26)):
        elos = []
        for i in range(n):
            o = bpy.data.objects.new('Leme corrente %s %s %02d' % (nome, l, i), ELOMESH)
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
            o.scale = (1, 1, max(1.0, comp[-1] / len(elos) / (9.5 * S)))
            o.keyframe_insert('location', frame=f)
            o.keyframe_insert('rotation_quaternion', frame=f)
            o.keyframe_insert('scale', frame=f)

# ---- labaredas em volta do guardião: a própria chama da folha, ampliada ---------------
for i, (lado, x, y, z, esc, giro) in enumerate((('d', 1.25, .3, 1.7, 2.3, -20), ('e', -1.35, .3, 1.5, 2.6, 24), ('d', .95, .4, 3.1, 1.8, 8),
                                                 ('e', -.85, .4, 3.3, 1.6, -12), ('d', .35, .3, .35, 2.4, -55), ('e', -.45, .3, .25, 2.2, 55))):
    molde = guardiao.pecas_nome['chama_' + lado]
    co = np.empty(len(molde.data.vertices) * 3, np.float32)
    molde.data.vertices.foreach_get('co', co)
    centro = Vector(co.reshape(-1, 3).mean(0).tolist())
    o = molde.copy()
    o.data = molde.data.copy()
    o.animation_data_clear()
    o.name = 'Leme labareda %d' % i
    GUARDIAO.objects.link(o)
    o.data.transform(Matrix.Translation(-centro))
    o.parent = None
    o.rotation_mode = 'XYZ'
    for f in range(SURGE + 6, FIM + 7, 6):
        f = min(f, FIM)
        k = f * .21 + i * 1.9
        o.location = base_g + Vector((x, y, z + .09 * math.sin(k)))
        o.rotation_euler = (0, math.radians(giro + 7 * math.sin(k * .8)), 0)
        o.scale = (esc * (1 + .08 * math.sin(k * 1.4)), 1, esc * (1 + .14 * math.cos(k)))
        for dado in ('location', 'rotation_euler', 'scale'):
            o.keyframe_insert(dado, frame=f)
    visivel(o, ((1, False), (SURGE + 6, True)))

# ---------------------------------------------------------------- ondas
for i, (x, y, larg, z, atraso) in enumerate(((-3.3, 2.5, 4.4, 0, 0), (3.5, 2.7, 4.6, 0, 4), (-2.3, 3.2, 4.0, .75, 8), (2.4, 3.4, 4.0, .6, 10),
                                             (0.2, 3.8, 4.6, .1, 6))):
    o = cartao('Onda %d' % i, V3 / 'ondas.png', larg, larg * 150 / 260, EFEITOS, origem_base=True, filtro='Closest')
    visivel(o, ((1, False), (196 + atraso, True)))
    for f in [196 + atraso, 208 + atraso] + list(range(214 + atraso, FIM, 6)) + [FIM]:
        sobe = 0 if f > 196 + atraso else -1.6
        o.location = p1 + Vector((x + .09 * math.sin(f * .12 + i), y, z + sobe + .08 * math.cos(f * .17 + i * 2)))
        o.keyframe_insert('location', frame=f)

# ---------------------------------------------------------------- câmeras
DIST, HV, TETA = 14.0, 4.75, math.radians(9)
foco = p1 + Vector((.1, 0, 2.12))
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
for i, (x0, y0, x1, y1) in enumerate(json.loads((V3 / 'letras.json').read_text())):
    prof = DIST - 6.5
    k = HV / 1152 * prof / DIST
    o = cartao('Onomatopeia %d' % i, V3 / ('letra%d.png' % i), (x1 - x0) * k, (y1 - y0) * k, EFEITOS)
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
linhas = cartao('Linhas de velocidade', V3 / 'linhas.png', alt * 16 / 9, alt, EFEITOS)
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
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_pirata_v3.blend'), compress=True)
