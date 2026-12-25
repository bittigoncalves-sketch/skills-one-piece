"""Capitão Brás Talho (personagem original, braço-machado) salta da torre mais alta e pousa no cais.
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_capitao.py
Lê shells_town.blend (sem alterá-lo) e grava salto_capitao.blend. 30 q/s; impacto no quadro 130."""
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


HEROI, DESTRUICAO, FILMAGEM = colecao('Capitão Brás Talho'), colecao('Impacto'), colecao('Filmagem')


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


PANO, METAL = material('Capitao pano', .12), material('Capitao metal', .06, .38, .7)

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


# ---- esqueleto (frente = -Y; lado esquerdo dele = +X; pés em z = 0) ----------------
raiz = junta('raiz', None, (0, 0, 0))
quadril = junta('quadril', raiz, (0, 0, 1.60))
peito = junta('peito', quadril, (0, 0, .35))
cabeca = junta('cabeça', peito, (0, 0, 1.05))
ombro = {s: junta('ombro ' + n, peito, (s * .92, 0, .75)) for s, n in ((1, 'E'), (-1, 'D'))}
cotovelo = {s: junta('cotovelo ' + n, ombro[s], (s * .05, 0, -.75)) for s, n in ((1, 'E'), (-1, 'D'))}
coxa = {s: junta('coxa ' + n, quadril, (s * .36, 0, 0)) for s, n in ((1, 'E'), (-1, 'D'))}
joelho = {s: junta('joelho ' + n, coxa[s], (0, 0, -.75)) for s, n in ((1, 'E'), (-1, 'D'))}
pe = {s: junta('pé ' + n, joelho[s], (0, 0, -.70)) for s, n in ((1, 'E'), (-1, 'D'))}

# quadril e tronco
bloco('bacia', quadril, (0, 0, .05), (.98, .66, .42), CALCA)
bloco('cinto', quadril, (0, 0, .30), (1.10, .76, .22), COURO)
bloco('fivela', quadril, (0, -.40, .30), (.34, .08, .28), COBRE, mat=METAL)
bloco('fivela miolo', quadril, (0, -.45, .30), (.16, .04, .12), COURO)
bloco('abdome', peito, (0, 0, .16), (1.00, .68, .50), CASACO, topo=(1.18, 1.08))
bloco('tórax', peito, (0, -.02, .66), (1.20, .78, .56), CASACO, topo=(1.22, .96))
bloco('camisa', peito, (0, -.40, .66), (.36, .06, .62), BRANCO)
for s in (-1, 1):
    bloco('lapela', peito, (s * .27, -.44, .70), (.17, .07, .66), CASACOC, giro=(0, -s * 14, 0))
    for k in range(3):
        bloco('botão', peito, (s * .46, -.43, .25 + k * .25), (.11, .08, .11), COBRE, mat=METAL)
    bloco('ombreira', peito, (s * .86, 0, .99), (.62, .82, .24), COBRE, topo=(.72, .80), giro=(0, s * 12, 0), mat=METAL)
    for k in (-1, 0, 1):
        bloco('rebite ombreira', peito, (s * (.90 + .02 * k), -.43, .97 + .02 * k - .02 * s * k), (.08, .06, .08), ELMOC, mat=METAL)
    bloco('aba do casaco', quadril, (s * .40, .14, -.40), (.48, .56, 1.05), CASACO, topo=(.86, .86), giro=(9, -s * 5, 0))
    bloco('barra da aba', quadril, (s * .44, .22, -.93), (.58, .66, .10), COBRE, giro=(9, -s * 5, 0))
bloco('costas do casaco', quadril, (0, .40, -.28), (.80, .14, 1.20), CASACOC, topo=(1.1, 1), giro=(10, 0, 0))
bloco('bandoleira', peito, (0, -.47, .55), (.16, .05, 1.42), COUROC, giro=(0, 42, 0))
bloco('gola', peito, (0, .06, 1.02), (.78, .66, .20), CASACOC, topo=(1.12, 1.1))

# cabeça: elmo de ferro, tapa-olho, barba ruiva em blocos
bloco('pescoço', cabeca, (0, 0, .02), (.42, .40, .24), PELE)
bloco('crânio', cabeca, (0, 0, .36), (.70, .64, .56), PELE, topo=(.94, .94))
bloco('testa', cabeca, (0, -.33, .46), (.66, .08, .13), PELE)
bloco('nariz', cabeca, (0, -.38, .32), (.17, .15, .24), cor('c4864f'), topo=(.6, .6))
bloco('olho branco', cabeca, (.17, -.325, .38), (.15, .03, .09), BRANCO, chanfro=0)
bloco('pupila', cabeca, (.16, -.345, .38), (.07, .02, .08), PRETO, chanfro=0)
bloco('sobrancelha', cabeca, (.18, -.38, .46), (.28, .07, .08), BARBA, giro=(0, -16, 0))
bloco('tapa-olho', cabeca, (-.17, -.385, .37), (.22, .05, .17), PRETO)
bloco('tira do tapa-olho', cabeca, (0, -.39, .47), (.74, .03, .045), PRETO, giro=(0, 12, 0))
bloco('bigode E', cabeca, (.19, -.42, .18), (.34, .14, .12), BARBA, giro=(0, 18, 0))
bloco('bigode D', cabeca, (-.19, -.42, .18), (.34, .14, .12), BARBA, giro=(0, -18, 0))
bloco('boca', cabeca, (0, -.335, .11), (.26, .03, .05), PRETO, chanfro=0)
bloco('barba queixo', cabeca, (0, -.26, -.04), (.50, .30, .24), BARBA, topo=(1.3, 1.1))
bloco('barba ponta', cabeca, (0, -.33, -.24), (.20, .18, .22), BARBA, topo=(2.0, 1.4))
for s in (-1, 1):
    bloco('suíça', cabeca, (s * .36, -.08, .15), (.12, .42, .44), BARBA, topo=(.9, .75))
    bloco('orelha', cabeca, (s * .39, .08, .34), (.08, .14, .18), PELE)
bloco('aba do elmo', cabeca, (0, 0, .63), (.98, .92, .09), ELMO, mat=METAL)
bloco('cúpula', cabeca, (0, 0, .80), (.76, .70, .27), ELMO, topo=(.62, .62), mat=METAL, chanfro=.09)
bloco('crista', cabeca, (0, 0, .97), (.11, .56, .15), COBRE, topo=(1, .6), mat=METAL)
for k in range(5):
    bloco('rebite elmo', cabeca, (-.34 + k * .17, -.465, .63), (.055, .03, .055), ELMOC, mat=METAL)

# braços: direito com punho; esquerdo termina no machado de duas luas
for s in (-1, 1):
    bloco('braço', ombro[s], (s * .02, 0, -.34), (.34, .38, .80), CASACO, topo=(1.2, 1.15))
    bloco('cotoveleira', cotovelo[s], (0, 0, -.02), (.44, .46, .18), COURO)
    bloco('antebraço', cotovelo[s], (0, 0, -.34), (.44, .46, .56), PELE if s < 0 else COURO, topo=(.78, .78))
bloco('munhequeira', cotovelo[-1], (0, 0, -.58), (.50, .52, .20), COURO)
bloco('punho', cotovelo[-1], (0, 0, -.82), (.48, .50, .36), PELE, topo=(.92, .92), chanfro=.07)
for k in range(4):
    bloco('dedo', cotovelo[-1], (-.17 + k * .115, -.27, -.87), (.10, .09, .22), PELE)
bloco('polegar', cotovelo[-1], (.24, -.17, -.76), (.14, .18, .20), PELE)
bloco('soquete', cotovelo[1], (0, 0, -.64), (.52, .54, .30), ELMO, topo=(.92, .92), mat=METAL)
for z in (-.54, -.75):
    bloco('aro do soquete', cotovelo[1], (0, 0, z), (.58, .60, .07), COBRE, mat=METAL)
bloco('haste', cotovelo[1], (0, 0, -1.12), (.16, .18, .80), COURO)
bloco('olho do machado', cotovelo[1], (0, 0, -1.22), (.28, .26, .42), ELMO, mat=METAL)
bloco('esporão', cotovelo[1], (0, 0, -1.60), (.20, .12, .22), ACO, topo=(1.0, 1.0), giro=(0, 45, 0), mat=METAL)
for s in (-1, 1):
    lua = [(s * .12, -1.06), (s * .34, -.92), (s * .58, -.64), (s * .74, -.90), (s * .82, -1.22),
           (s * .74, -1.55), (s * .56, -1.80), (s * .36, -1.52), (s * .12, -1.38)]
    placa('lâmina', cotovelo[1], lua, .11, 0, ACO)
    fio = [(s * .58, -.64), (s * .74, -.90), (s * .82, -1.22), (s * .74, -1.55), (s * .56, -1.80),
           (s * .64, -1.50), (s * .70, -1.22), (s * .63, -.93)]
    placa('fio', cotovelo[1], fio, .13, 0, FIO, chanfro=0)

# pernas
for s in (-1, 1):
    bloco('coxa', coxa[s], (0, 0, -.34), (.46, .52, .80), CALCA, topo=(1.12, 1.08))
    bloco('joelheira', joelho[s], (0, -.21, 0), (.34, .10, .26), ELMO, mat=METAL)
    bloco('canela', joelho[s], (0, 0, -.20), (.38, .42, .44), CALCA)
    bloco('cano da bota', joelho[s], (0, 0, -.52), (.52, .56, .42), BOTA, topo=(1.1, 1.1))
    bloco('dobra da bota', joelho[s], (0, 0, -.32), (.62, .66, .12), COUROC)
    bloco('pé', pe[s], (0, -.14, -.05), (.52, .84, .22), BOTA, topo=(.92, .86))
    bloco('biqueira', pe[s], (0, -.52, -.08), (.54, .16, .16), ELMO, mat=METAL)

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
HEROICA = dict(peito_=(46, 0, -6), oe=(36, -62, 0), od=(-52, 6, 0), ce=(-24, 0, 0), cd=(-6, 0, 0),
               xe=(-86, -18, 0), xd=(6, 8, 0), je=(86, 0, 0), jd=(94, 0, 0), pee=(0, 0, 0), ped=(70, 0, 0))
pose(IMPACTO, baixa=-.63, cab=(4, 0, 0), **HEROICA)
pose(IMPACTO + 4, baixa=-.70, cab=(10, 0, 0), **HEROICA)                                                   # amortece
pose(IMPACTO + 10, baixa=-.63, cab=(6, 0, 0), **HEROICA)
pose(172, baixa=-.63, cab=(6, 0, 0), **HEROICA)                                                            # segura a pose
pose(188, baixa=-.63, cab=(-42, 0, 0), **HEROICA)                                                          # levanta o rosto
pose(204, baixa=-.63, cab=(-42, 0, 0), **HEROICA)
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
for n in ('punho', 'dedo', 'pé', 'joelheira', 'canela', 'lâmina', 'aba do casaco'):
    print('MEDIDA folga %-14s %.2f' % (n, baixo(n) - p1.z))
cena.frame_set(1)
bpy.context.view_layer.update()
print('MEDIDA folga na torre %.2f' % (baixo('pé') - p0.z))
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
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_capitao.blend'), compress=True)
