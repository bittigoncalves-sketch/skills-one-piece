"""Modela o mar das referências (ondas em degraus, espuma na costa real, esteira do batel) em volta de Shells Town.
    blender -b --factory-startup --python-exit-code 1 --python fonte/mar.py [-- saida.blend]
Rodar depois de `modelar.py`, que recria a cidade sem mar. Pode rodar várias vezes: troca a coleção Mar.
`mar_jogo.py` é a alternativa antiga, com o mar do jogo (shader). Z = 0 é o nível do mar; -Y é a frente."""
import bpy, bmesh, sys, math, random
from pathlib import Path
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

RAIZ = Path(__file__).resolve().parents[1]
CIDADE = RAIZ / 'shells_town.blend'
if Path(bpy.data.filepath) != CIDADE:
    bpy.ops.wm.open_mainfile(filepath=str(CIDADE))
saida = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else str(CIDADE)
cena = bpy.context.scene
random.seed(1540)

# troca qualquer mar anterior (este ou o do jogo)
if 'Mar' in bpy.data.collections:
    for o in list(bpy.data.collections['Mar'].objects):
        bpy.data.objects.remove(o)
    bpy.data.collections.remove(bpy.data.collections['Mar'])
for dados in (bpy.data.meshes, bpy.data.node_groups, bpy.data.materials):
    for item in [i for i in dados if i.name.startswith('Mar') and i.users == 0]:
        dados.remove(item)
colecao = bpy.data.collections.new('Mar')
cena.collection.children.link(colecao)


def cor(h):
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


BRANCO, ESPUMA, CIANO = cor('f2fbff'), cor('cfeefb'), cor('83cfee')
RASO, CLARO, MAR, FUNDO, MARINHO = cor('55b2e4'), cor('338fd6'), cor('1d76c6'), cor('1767b4'), cor('0c4a8c')

mat = bpy.data.materials.new('Mar pintado')
mat.use_nodes = True
nos = mat.node_tree
bsdf = next(n for n in nos.nodes if n.type == 'BSDF_PRINCIPLED')
atr = nos.nodes.new('ShaderNodeAttribute')
atr.attribute_name = 'Cor'
meia = nos.nodes.new('ShaderNodeVectorMath')
meia.operation = 'SCALE'
meia.inputs['Scale'].default_value = 0.55                # metade luz, metade cor própria: chapado de anime
nos.links.new(atr.outputs['Color'], meia.inputs[0])
nos.links.new(meia.outputs[0], bsdf.inputs['Base Color'])
nos.links.new(meia.outputs[0], bsdf.inputs['Emission Color'])
bsdf.inputs['Emission Strength'].default_value = 0.8
bsdf.inputs['Roughness'].default_value = 1.0
bsdf.inputs['Specular IOR Level'].default_value = 0.0


def peca(nome, verts, faces, cores):
    m = bpy.data.meshes.new('Mar ' + nome)
    m.from_pydata(verts, [], faces)
    a = m.color_attributes.new('Cor', 'FLOAT_COLOR', 'CORNER')
    i = 0
    for f, c in zip(faces, cores):
        for _ in f:
            a.data[i].color = c
            i += 1
    bm = bmesh.new()                                     # solda os quadrados vizinhos: editável como malha
    bm.from_mesh(m)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bm.to_mesh(m)
    bm.free()
    m.materials.append(mat)
    o = bpy.data.objects.new('Mar ' + nome, m)
    colecao.objects.link(o)
    return o


def quad(v, f, c, pontos, tinta):
    n = len(v)
    v.extend(pontos)
    f.append(tuple(range(n, n + len(pontos))))
    c.append(tinta)


# ---- contorno real da costa: raio de cima para baixo no relevo -------------------
vs, fs = [], []
for o in cena.objects:
    if o.type == 'MESH' and o.name.startswith(('patamar_00', 'rochedo')):
        n = len(vs)
        vs.extend(o.matrix_world @ p.co for p in o.data.vertices)
        fs.extend([n + i for i in p.vertices] for p in o.data.polygons)
relevo = BVHTree.FromPolygons(vs, fs)

C, X0, Y0, NX, NY = 1.25, -200.0, -180.0, 336, 320
terra = [[relevo.ray_cast(Vector((X0 + (i + .5) * C, Y0 + (j + .5) * C, 200)), Vector((0, 0, -1)))[0] is not None
          for j in range(NY)] for i in range(NX)]


def em_terra(i, j):
    return 0 <= i < NX and 0 <= j < NY and terra[i][j]


borda = [(i, j) for i in range(NX) for j in range(NY) if terra[i][j]
         and not all(em_terra(i + a, j + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
costa = KDTree(len(borda))
for k, (i, j) in enumerate(borda):
    costa.insert((X0 + (i + .5) * C, Y0 + (j + .5) * C, 0), k)
costa.balance()


def distancia(x, y):
    return costa.find((x, y, 0))[2]


# ---- água plana: faixas em degraus a partir da costa ------------------------------
v, f, c = [], [], []
for i in range(NX):
    for j in range(NY):
        if terra[i][j] and all(em_terra(i + a, j + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
            continue
        x, y = X0 + i * C, Y0 + j * C
        r = noise.noise(Vector((x * .11, y * .11, 3.0)))
        d = distancia(x + C / 2, y + C / 2) + r * 1.6
        if d < 2.0:
            t = BRANCO
        elif d < 5.5:
            t = RASO
        elif 7.0 < d < 8.6 and noise.noise(Vector((x * .16, y * .16, 9.0))) > -.05:
            t = ESPUMA
        elif d < 15:
            t = CLARO
        else:
            dentro = min(i, NX - i, j, NY - j) * C > 14 + r * 12   # sem corte reto na borda da grade
            t = FUNDO if dentro and noise.noise(Vector((x * .016, y * .05, 1.0))) > .22 else MAR
        quad(v, f, c, [(x, y, 0), (x + C, y, 0), (x + C, y + C, 0), (x, y + C, 0)], t)
X1, Y1, L = X0 + NX * C, Y0 + NY * C, 1500.0
for a, b, d, e in ((-L, -L, L, Y0), (-L, Y1, L, L), (-L, Y0, X0, Y1), (X1, Y0, L, Y1)):
    quad(v, f, c, [(a, b, 0), (d, b, 0), (d, e, 0), (a, e, 0)], MAR)
peca('base', v, f, c)

# ---- traços horizontais do plano médio --------------------------------------------
v, f, c = [], [], []
for _ in range(900):
    x, y = random.uniform(-420, 440), random.uniform(-420, 430)
    if (X0 < x < X1 and Y0 < y < Y1) and distancia(x, y) < 18:
        continue
    a, b = random.uniform(1.8, 5.5), random.uniform(.3, .65)
    quad(v, f, c, [(x - a, y, .05), (x - a * .5, y - b, .05), (x + a * .6, y - b, .05), (x + a, y, .05),
                   (x + a * .4, y + b, .05), (x - a * .6, y + b, .05)], random.choice((CLARO, CLARO, RASO, FUNDO)))
peca('traços', v, f, c)


# ---- ondas grandes: campo de alturas em degraus -----------------------------------
def onda(nome, comp, prof, alt, fase):
    S, Q = 1.0, 0.5
    nu, nv = int(comp / S), int(prof / S)
    picos = [(random.uniform(-.08, .08) * comp, alt, comp * .27),
             (-comp * random.uniform(.24, .31), alt * random.uniform(.5, .75), comp * .18),
             (comp * random.uniform(.24, .31), alt * random.uniform(.45, .7), comp * .18)]
    H, info = {}, {}
    for i in range(nu):
        u = (i + .5) * S - comp / 2
        p = max(h * max(0.0, 1 - abs(u - uk) / w) ** 1.15 for uk, h, w in picos)
        ponta = max(0.0, 1 - (abs(u) / (comp * .5)) ** 2)
        p = max(p, alt * .16 * ponta)                        # a crista não se parte entre os picos
        vc = prof * .08 * math.sin(u * .13 + fase)
        for j in range(nv):
            w = (j + .5) * S - prof / 2
            t = (vc - w) / (prof * .30) if w < vc else (w - vc) / (prof * .50)
            h = p * max(0.0, 1 - t) ** (1.25 if w < vc else 1.1)
            h = math.floor(h / Q) * Q
            if h > 0:
                H[i, j] = h
                info[i, j] = (u, w - vc, t, p)
    v, f, c = [], [], []
    for (i, j), h in H.items():
        u, w, t, p = info[i, j]
        zig = abs((u * .085 + fase) % 2.0 - 1.0)              # onda triangular 0..1
        risco = (u - w * 1.4 + fase * 7) % 17.0
        if abs(w) < 1.05 and h > alt * .14:
            tinta = BRANCO                                   # crista grossa
        elif w < 0 and abs(-w / (prof * .30) - (.30 + .40 * zig)) < .065 and p > alt * .25:
            tinta = BRANCO                                   # zigue-zague branco na face
        elif w < 0 and risco < 1.2 and t < .55:
            tinta = BRANCO                                   # risco que liga crista e zigue-zague
        elif w < 0 and t < .34 and risco < 6.0:
            tinta = CIANO
        elif w < 0:
            tinta = MARINHO if t < .8 or risco < 8.0 else FUNDO
        else:
            tinta = CLARO if (u + w * 1.2) % 13.0 < 4.0 else MAR
        if w < 0 and t > .9 and noise.noise(Vector((u * .25, fase, 0))) > .0:
            tinta = ESPUMA                                   # espuma no pé
        x, y = i * S - comp / 2, j * S - prof / 2
        quad(v, f, c, [(x, y, h), (x + S, y, h), (x + S, y + S, h), (x, y + S, h)], tinta)
        lados = (((1, 0), (x + S, y), (x + S, y + S)), ((-1, 0), (x, y + S), (x, y)),
                 ((0, 1), (x + S, y + S), (x, y + S)), ((0, -1), (x, y), (x + S, y)))
        for (a, b), p1, p2 in lados:
            baixo = H.get((i + a, j + b), 0.0)
            if baixo < h:
                quad(v, f, c, [(*p1, baixo), (*p2, baixo), (*p2, h), (*p1, h)], tinta)
    return peca(nome, v, f, c)


# três anéis em volta da ilha (superelipse, para não cortar os cantos); a frente tem as maiores
CX, CY, AX, AY = 10.5, 23.0, 108.0, 81.0
def poe(x, y, fora, comp, prof, alt):
    o = onda('onda %02d' % len([o for o in colecao.objects if 'onda' in o.name]),
             comp, prof, alt, random.uniform(0, 6.28))
    o.location = (x, y, -.3)
    o.rotation_euler.z = math.atan2(fora.x, -fora.y)         # face escura voltada para fora
    d = o.driver_add('location', 2).driver                   # sobe e desce; expressão simples, roda sem autoexec
    d.expression = '%.3f*sin(frame*0.07+%.2f)-0.3' % (random.uniform(.3, .6), random.uniform(0, 6.28))


for afast, quantas, alt in ((55, 14, 4.0), (112, 17, 7.0), (195, 21, 7.5)):
    for n in range(quantas):
        a = 2 * math.pi * (n + random.uniform(-.18, .18)) / quantas + afast * .013
        ca, sa = math.cos(a), math.sin(a)
        x = CX + (AX + afast) * math.copysign(abs(ca) ** .5, ca) + random.uniform(-8, 8)
        y = CY + (AY + afast) * math.copysign(abs(sa) ** .5, sa) + random.uniform(-8, 8)
        fora = Vector((ca / AX, sa / AY)).normalized()
        forca = 1.0 if fora.y < -.6 else .75
        poe(x, y, fora, random.uniform(48, 72), random.uniform(20, 28), alt * forca * random.uniform(.85, 1.15))
# primeiro plano da vista de frente: as ondas grandes das referências
for x, y, comp, alt in ((-78, -243, 58, 8.5), (-22, -252, 44, 6.0), (30, -236, 64, 10.5),
                        (84, -248, 50, 7.5), (-145, -228, 60, 7.5), (158, -232, 62, 8.0)):
    poe(x, y, Vector((0, -1)), comp, 26, alt)

# ---- esteira do batel: bolhas em degraus, como na referência ----------------------
batel = bpy.data.objects.get('batel')
if batel:
    bx, by = batel.location.x, batel.location.y
    v, f, c = [], [], []
    for dx, r in ((6.0, .45), (8.0, .6), (10.4, .8), (13.6, 1.05), (19.5, 1.8), (25.0, .9)):
        cx, cy, q = bx + dx, by + random.uniform(-.6, .6), r / 2.5
        n = 3
        for i in range(-n, n):
            for j in range(-n, n):
                m = ((i + .5) ** 2 + (j + .5) ** 2) / n ** 2
                if m > 1:
                    continue
                h = r * 1.3 * math.sqrt(1 - m * .8)
                x, y, s = cx + i * r / n, cy + j * r / n, r / n
                quad(v, f, c, [(x, y, h), (x + s, y, h), (x + s, y + s, h), (x, y + s, h)], BRANCO)
                for p1, p2 in (((x, y), (x + s, y)), ((x + s, y), (x + s, y + s)),
                               ((x + s, y + s), (x, y + s)), ((x, y + s), (x, y))):
                    quad(v, f, c, [(*p1, 0), (*p2, 0), (*p2, h), (*p1, h)], ESPUMA)
    peca('esteira', v, f, c)

cena.render.use_simplify = False
cena.render.fps = 30
cena.frame_start, cena.frame_end = 1, 900
cena.view_settings.view_transform = 'Standard'
cena.frame_set(1)
tri = sum(len(p.vertices) - 2 for o in colecao.objects for p in o.data.polygons)
print('MAR: %d objetos, %d triangulos, %d celulas de costa' % (len(colecao.objects), tri, len(borda)))
bpy.ops.wm.save_as_mainfile(filepath=saida, compress=True)
