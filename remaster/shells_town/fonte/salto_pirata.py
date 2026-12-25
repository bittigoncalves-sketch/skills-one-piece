"""Capitão do Leme (arte própria do dono) e o guardião espiritual no salto da torre.
    blender -b --factory-startup --python-exit-code 1 --python fonte/salto_pirata.py
Referência: ../imagens a contruir asset/personagem a ser feito.webp. Grava salto_pirata.blend."""
import bpy, bmesh, math, random
from pathlib import Path
from mathutils import Vector, Matrix, Euler, noise

RAIZ = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(RAIZ / 'shells_town.blend'))
cena = bpy.context.scene
random.seed(214)
IMPACTO, FIM, PARTIDA = 130, 285, 58


def colecao(nome):
    c = bpy.data.collections.new(nome)
    cena.collection.children.link(c)
    return c


HEROI, DESTRUICAO, FILMAGEM = colecao('Capitão do Leme'), colecao('Impacto'), colecao('Filmagem')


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


# ---- Capitão do Leme: personagem original da arte "personagem a ser feito.webp" -----
def junta(nome, pai, pos):
    o = bpy.data.objects.new('Leme ' + nome, None)
    o.empty_display_size = .12
    HEROI.objects.link(o)
    o.parent, o.location = pai, pos
    MUNDO[o] = Vector(pos) + (MUNDO[pai] if pai else Vector())
    return o


MUNDO = {}
raiz = junta('raiz', None, (0, 0, 0))
quadril = junta('quadril', raiz, (0, 0, 1.60))
peito = junta('peito', quadril, (0, 0, .10))
cabeca = junta('cabeça', peito, (0, 0, 1.12))
ombro = {s: junta('ombro ' + n, peito, (s * .47, 0, .91)) for s, n in ((1, 'E'), (-1, 'D'))}
cotovelo = {s: junta('cotovelo ' + n, ombro[s], (s * .06, 0, -.60)) for s, n in ((1, 'E'), (-1, 'D'))}
coxa = {s: junta('coxa ' + n, quadril, (s * .18, 0, 0)) for s, n in ((1, 'E'), (-1, 'D'))}
joelho = {s: junta('joelho ' + n, coxa[s], (s * .03, 0, -.75)) for s, n in ((1, 'E'), (-1, 'D'))}
pe = {s: junta('pé ' + n, joelho[s], (s * .02, 0, -.70)) for s, n in ((1, 'E'), (-1, 'D'))}
abas = {n: junta('aba ' + n, quadril, (0, 0, .14)) for n in ('E', 'C', 'D')}

PELE, PELES, CABELO = cor('e9b58a'), cor('b8805c'), cor('1f1a1c')
MARINHO, MARINHOC, VERMELHO, VINHO = cor('222b45'), cor('33405f'), cor('a5232c'), cor('6f1620')
OURO, OUROC, CAMISA, CAMISAC = cor('c99a3e'), cor('f0cf7a'), cor('6d6660'), cor('a58d5c')
CALCA, COURO, COUROC, SOLA = cor('38332f'), cor('4a2e1c'), cor('7a5030'), cor('1d1410')
BRANCO, PRETO, OSSO, PENA, PENAC = cor('f4f1e6'), cor('0b0809'), cor('e6dcc0'), cor('a97c4a'), cor('efe6d2')
ONDA, ONDAC = cor('2f7f95'), cor('d8ead9')
ACO, ACOC, VEIA, GEMA, FERRO = cor('6f8aa3'), cor('a9c0cf'), cor('5ff2d8'), cor('39c6c0'), cor('6d7278')


def chapado(nome, proprio, luz, metal=0.0, rug=.85):
    m = material(nome, proprio, rug, metal)
    nos = m.node_tree
    a = next(n for n in nos.nodes if n.type == 'ATTRIBUTE')
    e = nos.nodes.new('ShaderNodeVectorMath')
    e.operation = 'SCALE'
    e.inputs['Scale'].default_value = luz
    nos.links.new(a.outputs['Color'], e.inputs[0])
    b = next(n for n in nos.nodes if n.type == 'BSDF_PRINCIPLED')
    nos.links.new(e.outputs[0], b.inputs['Base Color'])
    return m


PANO, METAL = chapado('Leme pano', .55, .5), chapado('Leme ouro', .28, .8, .65, .35)
BRILHO = chapado('Leme brilho', 1.6, .2)

traco = bpy.data.materials.new('Leme contorno')                  # contorno do desenho: casca invertida
traco.use_nodes = True
traco.use_backface_culling = True
nos = traco.node_tree
saida_m = next(n for n in nos.nodes if n.type == 'OUTPUT_MATERIAL')
geo, mistura = nos.nodes.new('ShaderNodeNewGeometry'), nos.nodes.new('ShaderNodeMixShader')
tinta_n, vazio = nos.nodes.new('ShaderNodeEmission'), nos.nodes.new('ShaderNodeBsdfTransparent')
tinta_n.inputs['Color'].default_value = (.002, .001, .002, 1)
nos.links.new(geo.outputs['Backfacing'], mistura.inputs[0])
nos.links.new(tinta_n.outputs[0], mistura.inputs[1])
nos.links.new(vazio.outputs[0], mistura.inputs[2])
nos.links.new(mistura.outputs[0], saida_m.inputs['Surface'])


def malha(nome, pai, verts, faces, tintas, mat=None, contorno=.0, liso=True):
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(v) - MUNDO[pai]) for v in verts]    # sempre em medidas de repouso no mundo
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    if contorno:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new('Leme ' + nome)
    bm.to_mesh(m)
    bm.free()
    a = m.color_attributes.new('Cor', 'FLOAT_COLOR', 'CORNER')
    for p in m.polygons:
        c = tintas(p.center + MUNDO[pai]) if callable(tintas) else tintas
        for i in p.loop_indices:
            a.data[i].color = c
        p.use_smooth = liso
    m.materials.append(mat or PANO)
    o = bpy.data.objects.new('Leme ' + nome, m)
    HEROI.objects.link(o)
    o.parent = pai
    if contorno:
        m.materials.append(traco)
        s = o.modifiers.new('Contorno', 'SOLIDIFY')
        s.thickness, s.offset, s.use_flip_normals, s.material_offset, s.use_rim = contorno, 1.0, True, 1, False
    return o


def loft(nome, pai, secoes, tinta, lados=24, quad_=2.3, passos=4, contorno=.012, **k):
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
    return malha(nome, pai, v, f, tinta, contorno=contorno, **k)


def bola(nome, pai, c, r, tinta, contorno=.0, **k):
    n = 8
    sec = [(c[2] + r[2] * math.sin(a), c[0], c[1], r[0] * math.cos(a), r[1] * math.cos(a))
           for a in [math.radians(-84 + 168 * i / n) for i in range(n + 1)]]
    return loft(nome, pai, sec, tinta, lados=16, quad_=2.0, passos=1, contorno=contorno, **k)


def tubo(nome, pai, pts, raios, tinta, lados=8, contorno=.0, **k):
    """Tubo por pontos, com raio por ponto (interpolado)."""
    pts = [Vector(p) for p in pts]
    raios = [raios] * len(pts) if isinstance(raios, (int, float)) else list(raios)
    v, f = [], []
    ref = Vector((0, 0, 1))
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = d.cross(ref if abs(d.dot(ref)) < .95 else Vector((0, 1, 0))).normalized()
        w = d.cross(u)
        v += [p + (u * math.cos(2 * math.pi * j / lados) + w * math.sin(2 * math.pi * j / lados)) * raios[i] for j in range(lados)]
    f = [(i * lados + j, i * lados + (j + 1) % lados, (i + 1) * lados + (j + 1) % lados, (i + 1) * lados + j)
         for i in range(len(pts) - 1) for j in range(lados)]
    f += [tuple(range(lados))[::-1], tuple((len(pts) - 1) * lados + j for j in range(lados))]
    return malha(nome, pai, v, f, tinta, contorno=contorno, **k)


def toro(nome, pai, c, eixo, R, r, tinta, n=16, **k):
    c, e = Vector(c), Vector(eixo).normalized()
    u = e.cross(Vector((0, 0, 1)) if abs(e.z) < .9 else Vector((1, 0, 0))).normalized()
    w = e.cross(u)
    pts = [c + (u * math.cos(2 * math.pi * i / n) + w * math.sin(2 * math.pi * i / n)) * R for i in range(n + 1)]
    return tubo(nome, pai, pts, r, tinta, lados=6, mat=k.pop('mat', METAL), **k)


def curva(pts, n=6):
    """Catmull-Rom para arredondar poucos pontos de controle."""
    p = [Vector(x) for x in pts]
    p = [p[0]] + p + [p[-1]]
    out = []
    for i in range(1, len(p) - 2):
        for t in [k / n for k in range(n)]:
            a, b, c, d = p[i - 1], p[i], p[i + 1], p[i + 2]
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


def corrente(nome, pai, pts, raio, tinta, mat=None):
    cam_ = curva(pts, 10)
    passo, acum, k = raio * 1.45, 0.0, 0
    for a, b in zip(cam_, cam_[1:]):
        acum += (b - a).length
        while acum >= passo:
            acum -= passo
            d = (b - a).normalized()
            lado = d.cross(Vector((0, 1, 0))).normalized() if k % 2 else Vector((0, 1, 0))
            toro(nome, pai, b, lado, raio, raio * .34, tinta, n=8, mat=mat or METAL)
            k += 1


def grade(nome, pai, P, nu, nv, tinta, **k):
    v = [P(i / nu, j / nv) for j in range(nv + 1) for i in range(nu + 1)]
    f = [(j * (nu + 1) + i, j * (nu + 1) + i + 1, (j + 1) * (nu + 1) + i + 1, (j + 1) * (nu + 1) + i)
         for j in range(nv) for i in range(nu)]
    return malha(nome, pai, v, f, tinta, **k)


def arabesco(nome, pai, P, u, v, tam, gira, tinta, r=.006):
    """Voluta desenhada sobre uma superfície paramétrica."""
    pts = []
    for i in range(22):
        t = i / 21
        a, d = gira + t * 9.0, tam * (1 - t * .85)
        uu, vv = u + d * math.cos(a), v + d * math.sin(a) * .8
        pts.append(P(min(.99, max(.01, uu)), min(.99, max(.01, vv))))
    tubo(nome, pai, pts, [r * (1 - i / 30) for i in range(22)], tinta, lados=5, mat=METAL)


# -------- cabeça --------
loft('rosto', cabeca, [(2.86, 0, -.13, .045, .05), (2.91, 0, -.07, .112, .135), (2.98, 0, -.03, .165, .19),
                       (3.08, 0, -.01, .195, .23), (3.18, 0, 0, .205, .24), (3.28, 0, .005, .195, .235),
                       (3.36, 0, .01, .15, .19), (3.40, 0, .01, .06, .08)], PELE, lados=40, contorno=.010)
loft('pescoço', peito, [(2.68, 0, .01, .12, .12), (2.82, 0, -.01, .095, .10), (2.93, 0, -.02, .095, .10)], PELE, contorno=.010)
malha('nariz', cabeca, [(-.016, -.232, 3.15), (.016, -.232, 3.15), (.042, -.228, 3.045), (-.042, -.228, 3.045), (.004, -.292, 3.05)],
      [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 3, 2, 1)], PELE, contorno=.006, liso=False)
for s in (-1, 1):
    bola('olho', cabeca, (s * .082, -.220, 3.135), (.047, .022, .019), BRANCO)
    bola('íris', cabeca, (s * .080, -.241, 3.135), (.017, .006, .017), cor('6f9a92'))
    bola('pupila', cabeca, (s * .080, -.247, 3.135), (.008, .004, .009), PRETO)
    tubo('cílio', cabeca, curva([(s * .030, -.240, 3.148), (s * .082, -.247, 3.158), (s * .140, -.212, 3.156)]), .008, PRETO)
    tubo('sobrancelha', cabeca, curva([(s * .022, -.245, 3.166), (s * .085, -.248, 3.200), (s * .160, -.205, 3.212)]),
         [.016] * 7 + [.012] * 4 + [.006] * 2, PRETO)
    bola('orelha', cabeca, (s * .205, .01, 3.085), (.028, .045, .06), PELE, contorno=.007)
    toro('argola', cabeca, (s * .225, -.01, 2.975), (1, -.3, 0), .048, .010, OUROC)
tubo('boca', cabeca, curva([(-.075, -.208, 2.978), (-.02, -.228, 2.964), (.045, -.222, 2.972), (.095, -.192, 3.000)]), .008, VINHO)
tubo('dentes', cabeca, curva([(-.045, -.230, 2.973), (.0, -.236, 2.969), (.05, -.228, 2.979)]), .008, BRANCO)
for a, b in (((-.15, -.185, 3.09), (-.085, -.212, 3.015)), ((-.155, -.182, 3.04), (-.075, -.213, 3.05))):
    tubo('cicatriz', cabeca, [a, b], .0055, cor('9c3b36'))
# cabelo: calota + mechas
loft('cabelo calota', cabeca, [(3.02, 0, .085, .15, .15), (3.12, 0, .055, .212, .20), (3.24, 0, .035, .225, .232),
                               (3.34, 0, .025, .205, .235), (3.42, 0, .01, .12, .16)], CABELO, contorno=.009)
for k in range(30):
    a = math.radians(-25 + 230 * k / 29)                          # de uma têmpora à outra, por trás
    ca, sa = math.cos(a), math.sin(a)
    comp = random.uniform(2.80, 2.93) - .07 * max(0, sa)
    ini = (ca * .19, max(-.10, sa * .20), 3.27)
    meio = (ca * random.uniform(.24, .28), max(-.08, sa * .25) + .02, 3.05)
    fim = (ca * random.uniform(.21, .31), max(-.06, sa * .22) + random.uniform(.0, .07), comp)
    tubo('mecha', cabeca, curva([ini, meio, fim]), [.038 * (1 - i / 14) for i in range(13)], CABELO, lados=6)
for x0, x1 in ((-.14, -.20), (-.07, -.12), (.10, .17), (.15, .215)):
    tubo('franja', cabeca, curva([(x0, -.205, 3.285), ((x0 + x1) / 2, -.255, 3.22), (x1, -.205, 3.10)]),
         [.022 * (1 - i / 14) for i in range(13)], CABELO, lados=6)
loft('bandana', cabeca, [(3.228, 0, .004, .218, .256), (3.305, 0, .008, .214, .25)], VERMELHO, lados=40, contorno=.008)
tubo('bandana fio', cabeca, curva([(-.20, -.10, 3.262), (-.11, -.228, 3.268), (0, -.256, 3.272), (.11, -.228, 3.268), (.20, -.10, 3.262)]), .006, OURO)


# -------- chapéu tricórnio --------
def aba_chapeu(t, v):
    """t: volta (0 = lado +X, .25 = trás, .75 = frente); v: 0 copa, 1 borda."""
    a = 2 * math.pi * t
    lado, tras, frente = abs(math.cos(a)) ** 6, max(0, math.sin(a)) ** 6, max(0, -math.sin(a)) ** 2
    R = .30 + .25 * lado + .14 * tras + .02 * frente
    Z = 3.385 - .015 * lado + .265 * frente + .15 * max(0, math.sin(2 * a)) + .15 * max(0, -math.sin(2 * a)) * (math.sin(a) > 0)
    x, y = math.cos(a) * (.215 + (R - .215) * v), math.sin(a) * (.245 + (R * .93 - .245) * v) + .01
    return Vector((x, y, 3.325 + (Z - 3.325) * v ** 1.6))


grade('aba do chapéu', cabeca, aba_chapeu, 64, 6, MARINHO)
grade('aba do chapéu dentro', cabeca, lambda t, v: aba_chapeu(t, v) + Vector((0, 0, -.022)), 64, 6, cor('161b2c'))
tubo('debrum do chapéu', cabeca, [aba_chapeu(i / 72, 1) + Vector((0, 0, -.008)) for i in range(73)], .022, OURO, lados=6, mat=METAL, contorno=.007)
loft('copa', cabeca, [(3.30, 0, .01, .228, .258), (3.45, 0, .015, .222, .25), (3.55, 0, .02, .17, .19), (3.60, 0, .02, .06, .07)],
     MARINHO, contorno=.010)
# caveira e ossos na frente levantada
Yc, Zc = -.318, 3.505
for s in (-1, 1):
    a_, b_ = Vector((s * .10, Yc + .02, Zc - .085)), Vector((-s * .10, Yc + .0, Zc + .035))
    tubo('osso', cabeca, [a_, b_], .013, OSSO, contorno=.005)
    for p in (a_, b_):
        bola('nó do osso', cabeca, p, (.022, .016, .022), OSSO, contorno=.004)
bola('caveira', cabeca, (0, Yc - .012, Zc + .012), (.060, .035, .056), OSSO, contorno=.007)
bola('mandíbula', cabeca, (0, Yc - .018, Zc - .042), (.034, .024, .022), OSSO, contorno=.005)
for s in (-1, 1):
    bola('órbita', cabeca, (s * .024, Yc - .046, Zc + .008), (.017, .008, .017), PRETO)
for s in (-1, 1):
    for k in range(3):
        u = .75 + s * (.07 + .045 * k)
        arabesco('arabesco chapéu', cabeca, lambda a, b: aba_chapeu(a, b) + Vector((0, -.012, .006)), u, .72, .030, k * 2.1, OURO)
# penas (lado direito dele)
for n_, (pts, tinta) in enumerate((
        (((-.22, -.10, 3.47), (-.46, -.06, 3.70), (-.72, .0, 3.72), (-.90, .05, 3.58)), PENAC),
        (((-.22, -.08, 3.44), (-.48, -.02, 3.56), (-.70, .03, 3.48), (-.80, .07, 3.29)), PENA),
        (((-.20, -.06, 3.40), (-.36, .02, 3.40), (-.50, .06, 3.26), (-.52, .09, 3.08)), PENAC))):
    c_ = curva(pts, 8)
    tubo('pena talo', cabeca, c_, .008, OSSO, lados=5)
    for i in range(2, len(c_) - 1):
        d = (c_[i + 1] - c_[i - 1]).normalized()
        n = d.cross(Vector((0, 1, 0))).normalized()
        L = .12 * math.sin(math.pi * i / len(c_)) + .035
        for s in (-1, 1):
            tubo('barba da pena', cabeca, [c_[i], c_[i] + (n * s + d * .9).normalized() * L], [.017, .002], tinta, lados=4)

# -------- tronco: camisa aberta --------
def cor_camisa(p):
    if p.y < -.06 and abs(p.x) < max(0.0, p.z - 2.12) * .34:
        return PELE
    return CAMISA


loft('camisa', peito, [(1.72, 0, 0, .225, .158), (1.95, 0, 0, .228, .162), (2.22, 0, 0, .29, .19), (2.45, 0, 0, .365, .21),
                       (2.60, 0, 0, .375, .19), (2.70, 0, 0, .27, .15), (2.755, 0, 0, .13, .12)], cor_camisa, lados=48, passos=6)
def pt_camisa(u, v):
    z = 1.80 + .82 * v
    zs, rx, ry = (1.72, 1.95, 2.22, 2.45, 2.62), (.225, .228, .29, .365, .375), (.158, .162, .19, .21, .19)
    i = max(0, min(3, sum(1 for q in zs if q <= z) - 1))
    t = (z - zs[i]) / (zs[i + 1] - zs[i])
    x = (u - .5) * 2 * (rx[i] + (rx[i + 1] - rx[i]) * t) * .92
    a, b = rx[i] + (rx[i + 1] - rx[i]) * t, ry[i] + (ry[i + 1] - ry[i]) * t
    return Vector((x, -b * max(0.0, 1 - abs(x / a) ** 2.3) ** (1 / 2.3) - .006, z))


for k in range(26):
    u, v = .12 + .76 * ((k * .618) % 1), .06 + .9 * ((k * .381) % 1)
    p = pt_camisa(u, v)
    if not (abs(p.x) < max(0.0, p.z - 2.08) * .36):
        arabesco('estampa', peito, pt_camisa, u, v, .075, k * 2.4, CAMISAC, r=.0075)
for s in (-1, 1):
    tubo('peitoral', peito, curva([(s * .012, -.205, 2.46), (s * .06, -.215, 2.415), (s * .13, -.205, 2.43)]), .0055, PELES)
    tubo('gola da camisa', peito, curva([(s * .11, -.135, 2.745), (s * .10, -.20, 2.52), (s * .012, -.205, 2.13)]), .022, CAMISA, contorno=.006)
    tubo('clavícula', peito, [(s * .03, -.172, 2.645), (s * .14, -.165, 2.675)], .006, PELES)
tubo('linha do peito', peito, [(0, -.214, 2.50), (0, -.205, 2.20)], .004, PELES)
corrente('colar curto', peito, [(-.11, -.11, 2.77), (-.07, -.20, 2.62), (0, -.232, 2.565), (.07, -.20, 2.62), (.11, -.11, 2.77)], .014, OUROC)
corrente('colar longo', peito, [(-.135, -.12, 2.73), (-.10, -.21, 2.50), (0, -.238, 2.37), (.10, -.21, 2.50), (.135, -.12, 2.73)], .019, OURO)
toro('medalhão', peito, (0, -.248, 2.345), (0, 1, 0), .032, .011, OUROC)


# -------- casaco: tronco --------
def pt_tronco(ang, z, folga=0.0):
    """ang: 0 = frente, +90° = lado esquerdo dele (+X)."""
    zs = (1.70, 1.95, 2.22, 2.45, 2.60, 2.72)
    rx = (.262, .266, .33, .405, .425, .34)
    ry = (.195, .198, .228, .25, .232, .19)
    i = max(0, min(len(zs) - 2, sum(1 for q in zs if q <= z) - 1))
    t = (z - zs[i]) / (zs[i + 1] - zs[i])
    a = rx[i] + (rx[i + 1] - rx[i]) * t + folga
    b = ry[i] + (ry[i + 1] - ry[i]) * t + folga
    sa, ca = math.sin(ang), math.cos(ang)
    return Vector((a * math.copysign(abs(sa) ** .85, sa), -b * math.copysign(abs(ca) ** .85, ca), z))


def abertura(z):
    return math.radians(34 + 24 * max(0, (z - 1.95) / .77))


def casaco_t(u, v, folga=0.0):
    z = 1.70 + 1.02 * v
    a = abertura(z) + (2 * math.pi - 2 * abertura(z)) * u
    return pt_tronco(a, z, folga)


grade('casaco', peito, casaco_t, 40, 14, MARINHO)
grade('forro', peito, lambda u, v: casaco_t(u, v, -.014), 40, 14, VINHO)
for u in (0.0, 1.0):
    tubo('debrum frente', peito, [casaco_t(u, i / 16, .006) for i in range(17)], .017, OURO, mat=METAL, contorno=.005)
for s in (-1, 1):
    lado_u = 0.0 if s > 0 else 1.0

    def lapela(u, v, s=s, lado_u=lado_u):
        z = 2.02 + .70 * v
        larg = math.radians(6 + 30 * v)
        ang = abertura(z) * s + larg * u * s
        return pt_tronco(ang % (2 * math.pi), z, .030 + .018 * math.sin(math.pi * u))

    grade('lapela', peito, lapela, 6, 12, VERMELHO)
    tubo('debrum lapela', peito, [lapela(1, i / 12) for i in range(13)] + [lapela(1 - i / 6, 1) for i in range(1, 7)], .013, OURO, mat=METAL, contorno=.004)
    for k in range(3):
        arabesco('arabesco lapela', peito, lambda a, b, P=lapela: P(a, b) * 1.0 + Vector((0, -.006, 0)), .5, .32 + .24 * k, .16 - .02 * k, k * 1.7 + s, OUROC)
    for k in range(5):
        p = casaco_t(lado_u + (.05 if s > 0 else -.05), .10 + .12 * k, .022)
        bola('botão', peito, p, (.024, .020, .024), OUROC, contorno=.005, mat=METAL)
    for k in range(5):
        arabesco('arabesco casaco', peito, lambda a, b: casaco_t(a, b, .010), (.10 + .03 * (k % 2)) if s > 0 else (.90 - .03 * (k % 2)),
                 .16 + .17 * k, .045, k * 2.3, OURO)


def gola(u, v):
    a = math.radians(48 + 264 * u)
    r = .15 + .085 * v
    return Vector((math.sin(a) * r * 1.15, -math.cos(a) * r * .9 + .015, 2.66 + .24 * v - .07 * max(0, math.cos(a)) * v))


grade('gola fora', peito, gola, 24, 4, MARINHO)
grade('gola dentro', peito, lambda u, v: gola(u, v) * 1.0 + Vector((-.012 * math.sin(math.radians(48 + 264 * u)), .012 * math.cos(math.radians(48 + 264 * u)), 0)), 24, 4, VERMELHO)
tubo('debrum gola', peito, [gola(i / 28, 1) for i in range(29)], .012, OURO, mat=METAL, contorno=.004)


# -------- casaco: três abas articuladas --------
def faz_aba(nome, a0, a1, zfim, abre, onda_):
    pai = abas[nome]

    def P(u, v, folga=0.0):
        a = math.radians(a0 + (a1 - a0) * u)
        z = 1.76 - (1.76 - zfim) * v + .06 * math.sin(u * 9 + 1) * v
        r = .268 + abre * v ** 1.35 + .045 * math.sin(u * 14) * v + folga
        return Vector((math.sin(a) * r * 1.05, -math.cos(a) * r * .78 + .09 * v, z))

    grade('aba %s' % nome, pai, P, 16, 14, MARINHO)
    grade('aba %s forro' % nome, pai, lambda u, v: P(u, v, -.016), 16, 14, lambda p: VERMELHO if noise.noise(p * 6) < .35 else VINHO)
    tubo('debrum barra ' + nome, pai, [P(i / 20, 1, .004) for i in range(21)], .024, OURO, mat=METAL, contorno=.006)
    tubo('debrum barra2 ' + nome, pai, [P(i / 20, .90, .010) for i in range(21)], .008, OUROC, mat=METAL)
    for u in (0, 1):
        tubo('debrum lado ' + nome, pai, [P(u, i / 14, .004) for i in range(15)], .019, OURO, mat=METAL, contorno=.005)
    fora = lambda a, b: P(a, b, .012)
    for k in range(9):
        arabesco('arabesco aba', pai, fora, .12 + .76 * ((k * .37) % 1), .14 + .085 * k * .8, .085, k * 1.9, OURO)
    if onda_:
        for k in range(5):
            u = .12 + .19 * k
            for r_, tinta, dv in ((.085, ONDA, 0), (.065, ONDAC, .015)):
                arabesco('onda do casaco', pai, lambda a, b: P(a, b, .016), u, .77 + dv, r_, 3.6, tinta, r=.016)


faz_aba('E', 36, 128, .46, .62, True)
faz_aba('C', 130, 230, .38, .50, False)
faz_aba('D', 232, 324, .42, .86, True)

# -------- quadril, cintos, correntes, calça --------
loft('quadril', quadril, [(1.34, 0, 0, .09, .11), (1.42, 0, .005, .235, .15), (1.56, 0, 0, .255, .17), (1.76, 0, 0, .226, .160)], CALCA)
for z, incl, tinta in ((1.735, .035, COURO), (1.655, -.055, COUROC)):
    anel = [(math.sin(a) * .272, -math.cos(a) * .192, z + incl * math.sin(a)) for a in [2 * math.pi * i / 48 for i in range(49)]]
    tubo('cinto', quadril, anel, .034, tinta, contorno=.006)
    for i in range(0, 48, 3):
        p = Vector(anel[i])
        bola('tacha', quadril, (p.x * 1.11, p.y * 1.16, p.z), (.011, .011, .011), OUROC, mat=METAL)
for x, z in ((.075, 1.74), (-.03, 1.648)):
    pts = [(x - .065, -.232, z - .045), (x + .065, -.232, z - .045), (x + .065, -.232, z + .045), (x - .065, -.232, z + .045), (x - .065, -.232, z - .045)]
    tubo('fivela', quadril, pts, .014, OUROC, mat=METAL, contorno=.005)
    tubo('pino', quadril, [(x - .05, -.238, z), (x + .03, -.238, z)], .009, OURO, mat=METAL)
corrente('corrente a', quadril, [(.06, -.225, 1.66), (.16, -.24, 1.40), (.27, -.16, 1.45), (.29, -.02, 1.67)], .019, OURO)
corrente('corrente b', quadril, [(.00, -.228, 1.66), (.13, -.25, 1.24), (.28, -.17, 1.32), (.30, .0, 1.66)], .019, OUROC)
corrente('corrente c', quadril, [(-.10, -.215, 1.66), (.02, -.245, 1.45), (.14, -.225, 1.63)], .017, OURO)
for s in (-1, 1):
    loft('coxa', coxa[s], [(.82, s * .212, -.01, .108, .115), (1.02, s * .212, -.01, .132, .138), (1.28, s * .192, -.005, .140, .150),
                           (1.50, s * .175, 0, .130, .152), (1.62, s * .162, 0, .11, .14)], CALCA)
    bola('joelho', joelho[s], (s * .212, -.01, .85), (.107, .114, .11), CALCA)
    loft('canela', joelho[s], [(.55, s * .225, -.01, .092, .10), (.68, s * .222, -.012, .122, .128), (.87, s * .212, -.01, .108, .116)], CALCA)
    for dz in (.0, .22, .43):
        tubo('dobra', coxa[s], curva([(s * .09, -.13, 1.30 - dz), (s * .20, -.155, 1.22 - dz), (s * .31, -.08, 1.27 - dz)]), [.004] * 6 + [.010] + [.003] * 6, cor('57504a'))
toro('tira da coxa', coxa[1], (.205, -.005, 1.16), (.1, 0, 1), .145, .018, COUROC, n=28, mat=PANO, contorno=.005)
for i in range(9):
    a = math.radians(-75 + 19 * i)
    bola('tacha coxa', coxa[1], (.205 + math.sin(a) * .162, -math.cos(a) * .162, 1.16 - .016 * math.sin(a)), (.012, .012, .012), OUROC, mat=METAL)

# -------- botas --------
for s in (-1, 1):
    x = s * .230
    loft('cano', joelho[s], [(.20, x, -.01, .103, .112), (.42, x, -.005, .112, .122), (.64, x * .985, -.012, .132, .138)], COURO)
    loft('dobra da bota', joelho[s], [(.55, x, -.012, .150, .155), (.62, x * .99, -.012, .166, .170), (.72, x * .97, -.012, .158, .165)], COUROC, quad_=2.6)
    toro('pesponto', joelho[s], (x * .98, -.012, .715), (0, 0, 1), .160, .008, OURO, n=32)
    for z in (.44, .28):
        toro('tira', joelho[s], (x, -.008, z), (0, 0, 1), .120, .019, COUROC, n=28, mat=PANO, contorno=.005)
        pts = [(x + s * .02 + dx, -.140, z + dz) for dx, dz in ((-.035, -.03), (.035, -.03), (.035, .03), (-.035, .03), (-.035, -.03))]
        tubo('fivela da bota', joelho[s], pts, .009, OUROC, mat=METAL)
    loft('pé', pe[s], [(.028, x, -.095, .125, .225), (.11, x, -.09, .128, .220), (.19, x, -.035, .112, .15), (.27, x, -.005, .105, .115)],
         COURO, quad_=2.5)
    loft('salto e sola', pe[s], [(.0, x, -.095, .122, .222), (.035, x, -.095, .132, .236)], SOLA, quad_=2.6)


# -------- braços, punhos, dragonas, mãos --------
def dedo(pai, base, direc, comp, raio, curva_=0.0, anel=False):
    base, d = Vector(base), Vector(direc).normalized()
    meio = base + d * comp * .55
    ponta = meio + (d + Vector((0, curva_, curva_ * .9))).normalized() * comp * .45
    tubo('mão dedo', pai, [base, meio, ponta], [raio, raio * .92, raio * .70], PELE, lados=8, contorno=.006)
    if anel:
        toro('anel', pai, base + d * comp * .28, d, raio * 1.08, raio * .30, OUROC, n=12)


for s in (-1, 1):
    loft('manga', ombro[s], [(2.00, s * .535, 0, .108, .112), (2.32, s * .512, 0, .120, .128), (2.55, s * .485, 0, .135, .142),
                             (2.66, s * .46, 0, .11, .12), (2.71, s * .43, 0, .05, .06)], MARINHO)
    loft('antebraço', cotovelo[s], [(1.55, s * .545, 0, .095, .10), (1.80, s * .535, 0, .112, .118), (2.05, s * .535, 0, .110, .115)], MARINHO)
    loft('punho do casaco', cotovelo[s], [(1.47, s * .548, 0, .150, .155), (1.55, s * .546, 0, .155, .160), (1.69, s * .540, 0, .128, .134)], VERMELHO)
    for z, r_ in ((1.475, .155), (1.69, .132)):
        toro('debrum punho', cotovelo[s], (s * .546, 0, z), (0, 0, 1), r_, .016, OURO, n=32, contorno=.004)
    for k in range(7):
        a = 2 * math.pi * k / 7
        cil = lambda u, v, a=a, s=s: Vector((s * .545 + math.sin(a + (u - .5) * .9) * (.162 - .024 * v), -math.cos(a + (u - .5) * .9) * (.167 - .024 * v), 1.49 + .19 * v))
        arabesco('arabesco punho', cotovelo[s], cil, .5, .5, .38, k * 1.3, OUROC, r=.008)
    for k in range(3):
        p = (s * (.548 + .150), -.02 + .055 * k - .04, 1.53 + .05 * k)
        bola('botão punho', cotovelo[s], p, (.020, .020, .020), OUROC, mat=METAL)
    loft('dragona', ombro[s], [(2.665, s * .50, 0, .155, .165), (2.705, s * .49, 0, .145, .155), (2.735, s * .47, 0, .09, .10)], OURO, contorno=.009, mat=METAL)
    for k in range(17):
        a = math.radians(-105 + 210 * k / 16)
        p = Vector((s * (.50 + .15 * math.cos(a)), .16 * math.sin(a), 2.675))
        tubo('franja da dragona', ombro[s], [p, p + Vector((s * .035, 0, -.075)), p + Vector((s * .045, 0, -.15))], [.014, .012, .008], OUROC, lados=6, mat=METAL)
    toro('corrente da dragona', ombro[s], (s * .50, 0, 2.712), (0, 0, 1), .105, .012, OUROC, n=24)
    # palma e dedos
    px = s * .550
    loft('mão palma', cotovelo[s], [(1.335, px, 0, .040, .075), (1.40, px, 0, .048, .082), (1.475, px, 0, .045, .058)], PELE, contorno=.007)
    toro('pulseira', cotovelo[s], (px, 0, 1.462), (0, 0, 1), .068, .012, OURO, n=20)
    if s < 0:                                                        # direita: apontando
        dedo(cotovelo[s], (px, -.052, 1.345), (0, -.04, -1), .185, .023, anel=True)
        for k, y in enumerate((-.008, .034, .072)):
            tubo('mão dedo', cotovelo[s], curva([(px, y, 1.34), (px + .02, y, 1.275), (px + .075, y, 1.30), (px + .06, y, 1.355)]),
                 .021, PELE, lados=8, contorno=.006)
            toro('anel', cotovelo[s], (px + .006, y, 1.305), (.4, 0, -1), .025, .007, OUROC, n=12)
        tubo('mão dedo', cotovelo[s], curva([(px + .02, -.07, 1.43), (px + .06, -.085, 1.36), (px + .072, -.055, 1.30)]), .025, PELE, contorno=.006)
    else:                                                            # esquerda: relaxada
        for k, y in enumerate((-.050, -.012, .028, .064)):
            dedo(cotovelo[s], (px, y, 1.345), (.05 * (k - 1.5), .10 * (k - 1.5), -1), (.14, .165, .15, .115)[k], .0205,
                 curva_=.22 + .1 * k, anel=k == 1)
        dedo(cotovelo[s], (px - .02, -.07, 1.43), (-.25, -.55, -1), .13, .025)


for o in [o for o in HEROI.objects if o.parent == cotovelo[-1] and o.name.startswith(('Leme mão', 'Leme anel', 'Leme pulseira'))]:
    punho_ = Vector((0, 0, -.48))                                  # pivô no pulso, em coordenadas do cotovelo
    for v in o.data.vertices:
        v.co = punho_ + (v.co - punho_) * 1.34


# -------- guardião espiritual --------
g_raiz = junta('guardião', None, (0, 0, 0))


def anc(c, t, tinta, pai=g_raiz):
    """Âncora dourada desenhada de frente."""
    c = Vector(c)
    V = lambda x, z: c + Vector((x * t, 0, z * t))
    tubo('âncora haste', pai, [V(0, .75), V(0, -.85)], .12 * t, tinta, mat=METAL, contorno=.006)
    tubo('âncora cepo', pai, [V(-.42, .50), V(.42, .50)], .10 * t, tinta, mat=METAL, contorno=.006)
    toro('âncora argola', pai, V(0, .95), (0, 1, 0), .20 * t, .08 * t, tinta, contorno=.004)
    tubo('âncora braços', pai, curva([V(-.68, -.25), V(-.52, -.68), V(0, -.90), V(.52, -.68), V(.68, -.25)]), .11 * t, tinta, mat=METAL, contorno=.006)
    for s in (-1, 1):
        tubo('âncora pata', pai, [V(s * .68, -.28), V(s * .72, .02)], [.19 * t, .01], tinta, mat=METAL)


def leme(c, R, tinta, pai=g_raiz):
    c = Vector(c)
    toro('leme aro', pai, c, (0, 1, 0), R, R * .11, tinta, n=32, contorno=.006)
    toro('leme cubo', pai, c, (0, 1, 0), R * .34, R * .09, tinta, contorno=.005)
    bola('leme gema', pai, c, (R * .2, R * .14, R * .2), GEMA, mat=BRILHO)
    for k in range(8):
        d = Vector((math.cos(k * math.pi / 4), 0, math.sin(k * math.pi / 4)))
        tubo('leme raio', pai, [c + d * R * .3, c + d * R * 1.32], R * .07, tinta, mat=METAL, contorno=.004)
        bola('leme punho', pai, c + d * R * 1.40, (R * .12,) * 3, tinta, contorno=.004, mat=METAL)


loft('g torso', g_raiz, [(1.95, 0, 0, .29, .21), (2.25, 0, 0, .30, .22), (2.55, 0, 0, .40, .27), (2.90, 0, 0, .57, .34),
                         (3.18, 0, 0, .63, .33), (3.40, 0, 0, .46, .26), (3.52, 0, 0, .17, .17)], ACO, lados=40)
loft('g bacia', g_raiz, [(1.45, 0, .02, .22, .17), (1.72, 0, .0, .34, .24), (2.00, 0, 0, .295, .215)], ACO)
for s in (-1, 1):
    bola('g peitoral', g_raiz, (s * .235, -.29, 3.03), (.26, .15, .20), ACOC, contorno=.009)
    for k, z in enumerate((2.66, 2.48, 2.30)):
        bola('g abdômen', g_raiz, (s * .11, -.262 + .022 * k, z), (.108, .09, .086), ACOC, contorno=.007)
    bola('g oblíquo', g_raiz, (s * .285, -.17, 2.43), (.085, .12, .19), ACO, contorno=.007)
    tubo('g coxa', g_raiz, curva([(s * .18, .02, 1.68), (s * .28, -.02, 1.25), (s * .24, .10, .85)]), [.175 - .011 * i for i in range(13)], ACO, lados=14, contorno=.010)
loft('g pescoço', g_raiz, [(3.40, 0, 0, .17, .16), (3.62, 0, -.02, .13, .13)], ACO)
loft('g cabeça', g_raiz, [(3.56, 0, -.07, .09, .09), (3.66, 0, -.04, .165, .17), (3.82, 0, -.02, .20, .20), (3.97, 0, -.01, .19, .20),
                          (4.08, 0, 0, .10, .12)], ACOC, lados=32)
tubo('g crista', g_raiz, curva([(0, -.215, 3.74), (0, -.232, 3.92), (0, -.16, 4.08)]), .022, OURO, mat=METAL)
loft('g queixo', g_raiz, [(3.545, 0, -.135, .045, .045), (3.62, 0, -.15, .065, .06)], OURO, contorno=.007, mat=METAL)
tubo('g boca', g_raiz, [(-.055, -.218, 3.665), (.055, -.218, 3.665)], .009, PRETO)
for s in (-1, 1):
    bola('g olho', g_raiz, (s * .082, -.208, 3.815), (.052, .022, .022), VEIA, mat=BRILHO, contorno=.008)
    tubo('g viseira', g_raiz, curva([(s * .015, -.222, 3.845), (s * .09, -.228, 3.868), (s * .17, -.16, 3.89)]), .019, OURO, mat=METAL, contorno=.005)
    tubo('g face', g_raiz, curva([(s * .15, -.17, 3.78), (s * .09, -.215, 3.70), (s * .04, -.205, 3.60)]), .014, OURO, mat=METAL)
    bola('g disco', g_raiz, (s * .212, -.01, 3.78), (.045, .085, .085), OURO, contorno=.008, mat=METAL)
    bola('g disco gema', g_raiz, (s * .252, -.02, 3.78), (.02, .035, .035), GEMA, mat=BRILHO)
leme((0, -.17, 4.20), .20, OURO)
# braços: direito (-X) erguido, esquerdo (+X) à frente
for s, ombro_, cot, mao in ((-1, (-.66, 0, 3.22), (-1.22, -.02, 3.30), (-1.12, -.14, 3.98)),
                            (1, (.66, 0, 3.20), (1.14, -.05, 2.66), (1.10, -.50, 2.98))):
    o_, c_, m_ = Vector(ombro_), Vector(cot), Vector(mao)
    tubo('g braço', g_raiz, [o_, o_.lerp(c_, .5), c_], [.17, .20, .12], ACO, lados=16, contorno=.011)
    tubo('g antebraço', g_raiz, [c_, c_.lerp(m_, .35), m_], [.125, .17, .10], ACO, lados=16, contorno=.011)
    d = (m_ - c_).normalized()
    tubo('g manopla', g_raiz, [c_.lerp(m_, .50), c_.lerp(m_, .90)], [.182, .132], ACOC, lados=16, contorno=.009)
    for t, r_ in ((.50, .185), (.90, .136)):
        toro('g aro', g_raiz, c_.lerp(m_, t), d, r_, .022, OURO, n=24, contorno=.004)
    punho = m_ + d * .11
    bola('g punho', g_raiz, punho, (.14, .14, .14), ACOC, contorno=.010)
    for k in range(4):
        p = punho + Vector((-.093 + .062 * k, -.115, .02))
        tubo('g dedo', g_raiz, [p + Vector((0, 0, .08)), p + Vector((0, -.04, .01)), p + Vector((0, .0, -.075))], .031, ACOC, lados=8, contorno=.006)
        bola('g nó', g_raiz, p + Vector((0, -.045, .02)), (.030, .022, .030), OURO, mat=METAL)
    bola('g ombreira', g_raiz, (s * .66, 0, 3.32), (.30, .30, .235), ACO, contorno=.012)
    toro('g ombreira aro', g_raiz, (s * .66, -.02, 3.29), (s * .25, 0, 1), .295, .035, OURO, n=36, contorno=.006)
    toro('g ombreira aro2', g_raiz, (s * .70, -.27, 3.34), (s * .35, -1, .15), .14, .024, OURO, contorno=.004)
    bola('g ombreira gema', g_raiz, (s * .71, -.285, 3.34), (.075, .035, .075), GEMA, mat=BRILHO)
    anc((s * .60, -.04, 3.66), .17, OURO)
    anc((s * .27, -.40, 2.99), .17, OURO)
    for pts in (((s * .08, -.385, 3.15), (s * .20, -.40, 3.20), (s * .42, -.33, 3.14), (s * .52, -.22, 2.95)),
                ((s * .24, -.215, 2.72), (s * .30, -.20, 2.50), (s * .17, -.225, 2.22)),
                ((s * .66, -.19, 3.05), (s * .90, -.19, 2.98), (s * 1.02, -.14, 3.05)),
                ((s * .14, -.215, 1.86), (s * .27, -.20, 1.45), (s * .22, -.02, 1.02))):
        tubo('g veia', g_raiz, curva(pts, 8), .016, VEIA, lados=6, mat=BRILHO)
tubo('g gorjal', g_raiz, curva([(-.34, -.22, 3.36), (-.16, -.335, 3.22), (0, -.36, 3.08), (.16, -.335, 3.22), (.34, -.22, 3.36)]), .040, OURO, mat=METAL, contorno=.007)
tubo('g esterno', g_raiz, [(0, -.37, 3.10), (0, -.295, 2.74)], .032, OURO, mat=METAL, contorno=.006)
toro('g cinto', g_raiz, (0, 0, 1.97), (0, 0, 1), .305, .055, OURO, n=40, contorno=.008)
leme((0, -.33, 1.96), .135, OURO)
for s in (-1, 1):
    for pts in (((s * .02, -.385, 2.86), (s * .13, -.44, 2.84), (s * .34, -.41, 2.90), (s * .46, -.30, 3.05)),
                ((s * .0, -.355, 2.74), (s * .0, -.36, 2.50), (s * .0, -.31, 2.20)),
                ((s * .02, -.345, 2.57), (s * .11, -.36, 2.56), (s * .21, -.29, 2.60)),
                ((s * .02, -.33, 2.39), (s * .11, -.345, 2.38), (s * .20, -.28, 2.42))):
        tubo('g sulco', g_raiz, curva(pts, 8), .012, cor('26384c'), lados=5)
    for k, z in enumerate((2.62, 2.45, 2.28)):
        tubo('g veia abdômen', g_raiz, curva([(s * .20, -.30, z), (s * .27, -.27, z - .07), (s * .23, -.29, z - .14)]), .011, VEIA, lados=5, mat=BRILHO)
corrente('g corrente a', g_raiz, [(-.56, -.25, 3.05), (-.40, -.34, 2.55), (-.22, -.30, 2.20)], .046, FERRO)
corrente('g corrente b', g_raiz, [(.30, -.28, 2.00), (.72, -.30, 1.72), (1.06, -.14, 2.25), (1.14, -.05, 2.66)], .050, FERRO)
chamas = []
for k in range(30):
    a = 2 * math.pi * k / 30 + random.uniform(-.2, .2)
    z = random.uniform(.8, 3.4)
    r = .42 + (.62 if z > 2.5 else .22) + random.uniform(0, .32)
    pts = [(math.cos(a) * r * .7, math.sin(a) * .25 + .15, z)]
    for i in range(1, 5):
        pts.append((math.cos(a) * r * (.7 + .12 * i) + math.sin(i * 2.2 + k) * .12, math.sin(a) * .25 + .2, z + .17 * i))
    c_ = curva(pts, 5)
    o = tubo('g chama', g_raiz, c_, [.085 * math.sin(math.pi * (i + 1) / (len(c_) + 1)) ** .7 * (1 - i / len(c_) * .6) for i in range(len(c_))],
             cor(random.choice(('4fe8cf', '7ff5e0', 'c8fff2'))), lados=6, mat=BRILHO)
    chamas.append(o)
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
BAIXA = -.90


def mao_no_chao(t):
    quadril.location = (0, 0, 1.60 + BAIXA)
    for j, g in ((peito, (t, 0, -6)), (ombro[-1], (-t - 8, 6, 0)), (cotovelo[-1], (-6, 0, 0))):
        j.rotation_euler = [math.radians(v) for v in g]
    bpy.context.view_layer.update()
    return min((o.matrix_world @ v.co).z for o in HEROI.objects
               if o.type == 'MESH' and o.parent == cotovelo[-1] for v in o.data.vertices)


menor, maior = 10.0, 100.0
for _ in range(20):
    T = (menor + maior) / 2
    menor, maior = (T, maior) if mao_no_chao(T) > 0 else (menor, T)
print('MEDIDA tronco inclinado %.1f graus' % T)
HEROICA = dict(peito_=(T, 0, -6), oe=(26, -62, 0), od=(-T - 8, 6, 0), ce=(-24, 0, 0), cd=(-6, 0, 0),
               xe=(-103, -14, 0), xd=(40, 8, 0), je=(103, 0, 0), jd=(50, 0, 0), pee=(0, 0, 0), ped=(70, 0, 0))
pose(IMPACTO, baixa=BAIXA, cab=(36 - T, 0, 0), **HEROICA)
pose(IMPACTO + 4, baixa=BAIXA - .03, cab=(44 - T, 0, 0), **HEROICA)
pose(IMPACTO + 10, baixa=BAIXA, cab=(40 - T, 0, 0), **HEROICA)
pose(166, baixa=BAIXA, cab=(40 - T, 0, 0), **HEROICA)
pose(180, baixa=BAIXA, cab=(2 - T, 0, 0), **HEROICA)                                   # ergue o rosto e sorri
ARTE = dict(baixa=-.24, peito_=(2, -7, 12), cab=(0, 10, -12), oe=(-14, -54, 0), ce=(-52, 44, 0), od=(-104, 0, -44), cd=(-2, 0, 0),
            xe=(-26, -30, 0), je=(48, 0, 0), pee=(-18, 26, 14), xd=(2, 31, 0), jd=(2, -3, 0), ped=(0, -27, -16))
pose(204, **ARTE)                                                                      # levanta e aponta
pose(FIM, **ARTE)

# casaco: parado, inflado na queda, espalhado no pouso e aberto na pose
for f, e, c, d in ((1, -6, 6, 8), (36, -8, 8, 10), (52, -34, 40, 34), (66, -30, 30, 30), (88, -70, 66, 72), (114, -96, 92, 98),
                   (IMPACTO, -72, 76, 74), (IMPACTO + 6, -54, 62, 56), (IMPACTO + 14, -66, 72, 68), (180, -66, 72, 68),
                   (204, -12, 26, 24), (222, -8, 20, 20), (246, -13, 27, 27), (FIM, -10, 22, 23)):
    for n, g in (('E', (0, e, 0)), ('C', (c, 0, 0)), ('D', (0, d, 0))):
        abas[n].rotation_euler = [math.radians(v) for v in g]
        abas[n].keyframe_insert('rotation_euler', frame=f)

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

# ---- o guardião surge atrás quando ele aponta ----------------------------------------
SURGE = 208
gpos = p1 + Vector((.95, .80, .10))
for o in list(g_raiz.children):
    aparece(o, SURGE)
for f, e, z in ((SURGE, .15, -.9), (SURGE + 8, .92, .0), (SURGE + 14, 1.25, .30), (SURGE + 22, 1.16, .20),
                (248, 1.16, .34), (270, 1.16, .18), (FIM, 1.16, .30)):
    g_raiz.scale, g_raiz.location = (e, e, e), gpos + Vector((0, 0, z))
    g_raiz.keyframe_insert('scale', frame=f)
    g_raiz.keyframe_insert('location', frame=f)
for i, o in enumerate(chamas):
    d = o.driver_add('location', 2).driver
    d.expression = '%.3f*sin(frame*0.22+%.2f)' % (random.uniform(.04, .10), i * 1.7)
tinta_go = bpy.data.materials.new('Leme onomatopeia')
tinta_go.use_nodes = True
nn = tinta_go.node_tree
em = nn.nodes.new('ShaderNodeEmission')
em.inputs['Color'].default_value = (.006, .004, .012, 1)
nn.links.new(em.outputs[0], next(n for n in nn.nodes if n.type == 'OUTPUT_MATERIAL').inputs['Surface'])
for i, (x, z, t) in enumerate(((-2.45, 4.45, 1.00), (-1.65, 4.85, .74), (-2.75, 3.55, .58), (2.95, 4.55, .72), (3.10, 3.70, .54))):
    cu = bpy.data.curves.new('ゴ', 'FONT')
    cu.body, cu.size, cu.align_x, cu.align_y, cu.extrude, cu.offset = 'ゴ', t, 'CENTER', 'CENTER', .03, t * .018
    cu.materials.append(tinta_go)
    o = bpy.data.objects.new('Leme ゴ %d' % i, cu)
    DESTRUICAO.objects.link(o)
    o.location = p1 + Vector((x, .4, z))
    o.rotation_euler = (math.radians(90), math.radians(-14 if x < 0 else 14), 0)
    f0 = SURGE + 6 + i * 6
    aparece(o, f0)
    for f, e in ((f0, .2), (f0 + 4, 1.25), (f0 + 8, 1.0)):
        o.scale = (e, e, e)
        o.keyframe_insert('scale', frame=f)

# ---- câmera: topo da torre, acompanha a queda, termina baixa no cais ----------------
cam = bpy.data.objects.new('Camera do salto', bpy.data.cameras.new('Camera do salto'))
FILMAGEM.objects.link(cam)
cam.data.lens, cam.data.clip_end = 42.0, 6000.0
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
    if f >= 186:                                             # recua para enquadrar a pose e o guardião
        t = suave(min(1, (f - 186) / 36))
        olho = olho.lerp(p1 + Vector((-.9, -13.6, 3.0)), t)
        alvo = alvo.lerp(p1 + Vector((.20, 0, 2.60)), t)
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
for nome, f in (('Torre', 1), ('Salto', PARTIDA), ('Impacto', IMPACTO), ('Pose', 204), ('Guardião', 208)):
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
for n in ('Leme mão', 'Leme salto', 'Leme pé', 'Leme joelho', 'Leme aba', 'Leme cano'):
    print('MEDIDA folga %-14s %.2f' % (n, baixo(n) - p1.z))
cena.frame_set(1)
bpy.context.view_layer.update()
print('MEDIDA folga na torre %.2f' % (baixo('Leme salto') - p0.z))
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
bpy.ops.wm.save_as_mainfile(filepath=str(RAIZ / 'salto_pirata.blend'), compress=True)
