from mathutils.bvhtree import BVHTree
# Geometria própria da v6 (executado dentro de salto_pirata_v6.py): o que as silhuetas não dão.
NAVY, NAVY2 = material('azul marinho', tinta=cor('2b3550'), volume=.45), material('azul marinho claro', tinta=cor('3a4766'), volume=.45)
CABELO, CABELO2 = material('cabelo', tinta=cor('2b2421'), volume=.5), material('mecha', tinta=cor('4a3b31'), volume=.5)
BRANCO, ESCURO = material('osso', tinta=cor('ece8dc'), volume=.3), material('vao escuro', tinta=cor('14100f'))
PENA_C, PENA_M = material('pena clara', tinta=cor('e8e0cf'), volume=.35), material('pena mel', tinta=cor('c29a68'), volume=.35)
VINCO = material('vinco', tinta=cor('7a4a32'))
PELE2 = material('pele sombra', tinta=cor('c8906c'), volume=.3)
METAL_G, METAL_G2 = material('metal do guardiao', tinta=cor('8fb4ba'), volume=.55), material('metal escuro', tinta=cor('3d5a63'), volume=.55)
OURO2 = material('ouro escuro', tinta=cor('96702e'), volume=.4)
LUZ = material('turquesa luz', tinta=cor('7ff2e6'))
METAL_M = material('punho do guardiao', tinta=cor('7aa6b0'), volume=.65)
AURA_CH, AURA_CH2 = material('chama', tinta=cor('6fe6d8'), volume=.2), material('miolo da chama', tinta=cor('dcfff9'))
MANGUEIRA = material('mangueira', tinta=cor('b4c2bc'), volume=.55)


def P(x, v, d, chao=698.0):
    return Vector((x * S, d * S, (chao - v) * S))


def da_bm(nome, bm, boneco, junta, mats, suave=True, traco=1.1, uvf=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    me.polygons.foreach_set('use_smooth', np.full(len(me.polygons), suave))
    if suave:
        me.set_sharp_from_angle(angle=math.radians(52))
    if uvf:
        uv = me.uv_layers.new(name='folha')
        for p in me.polygons:
            for li in p.loop_indices:
                uv.data[li].uv = uvf(me.vertices[me.loops[li].vertex_index].co)
    o = bpy.data.objects.new(nome, me)
    boneco.col.objects.link(o)
    if traco:
        me.materials.append(TRACO)
        contorno(o, traco, len(me.materials) - 1)
    boneco.prende(o, junta)
    return o


def tubo(bm, pontos, raios, lados=8, mat=0, fecha=True, achata=None):
    """Varre um polígono ao longo dos pontos (Vector). raios: um por ponto."""
    aneis = []
    ant = None
    for i, (p, r) in enumerate(zip(pontos, raios)):
        t = (pontos[min(i + 1, len(pontos) - 1)] - pontos[max(i - 1, 0)]).normalized()
        if ant is None:
            ref = Vector((0, 1, 0)) if abs(t.y) < .9 else Vector((1, 0, 0))
            ant = (ref - t * ref.dot(t)).normalized()
        else:
            ant = (ant - t * ant.dot(t)).normalized()
        b = t.cross(ant)
        aneis.append([bm.verts.new(p + (ant * math.cos(a) * (achata or 1) + b * math.sin(a)) * r)
                      for a in (2 * math.pi * k / lados for k in range(lados))])
    for i in range(len(aneis) - 1):
        for k in range(lados):
            f = bm.faces.new((aneis[i][k], aneis[i][(k + 1) % lados], aneis[i + 1][(k + 1) % lados], aneis[i + 1][k]))
            f.material_index = mat
    if fecha:
        for anel in (aneis[0], aneis[-1]):
            f = bm.faces.new(anel)
            f.material_index = mat


def bola(bm, centro, rx, ry=None, rz=None, mat=0, n=12, m=8, corta=None):
    ry, rz = ry or rx, rz or rx
    r = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in r['verts']:
        v.co = centro + Vector((v.co.x * rx * S, v.co.y * ry * S, v.co.z * rz * S))
    for f in {f for v in r['verts'] for f in v.link_faces}:
        f.material_index = mat


def aro(bm, centro, R, r, eixo=(0, 1, 0), mat=0, n=20, m=7):
    q = Vector((0, 0, 1)).rotation_difference(Vector(eixo).normalized())
    vs = [bm.verts.new(centro + q @ (Vector(((R + r * math.cos(b)) * math.cos(a), (R + r * math.cos(b)) * math.sin(a), r * math.sin(b))) * S))
          for a in (2 * math.pi * i / n for i in range(n)) for b in (2 * math.pi * k / m for k in range(m))]
    for i in range(n):
        for k in range(m):
            f = bm.faces.new((vs[i * m + k], vs[((i + 1) % n) * m + k], vs[((i + 1) % n) * m + (k + 1) % m], vs[i * m + (k + 1) % m]))
            f.material_index = mat


def nova():
    return bmesh.new()


# ---------------------------------------------------------------- cabeça do capitão
def cabeca_extras(b):
    bm = nova()
    # calota de cabelo atrás do rosto
    bola(bm, P(0, 184, 20), 55, 45, 48, mat=0)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=P(0, 184, 2), plane_no=(0, -1, 0), clear_outer=True)
    rnd = random.Random(5)
    for v, comp, raio, desc in ((148, 24, 6, .5), (162, 30, 6.5, .6), (176, 36, 7, .8), (190, 38, 7, 1.0), (204, 36, 6.5, 1.2), (216, 30, 6, 1.4)):
        for k in range(19):
            a = math.radians(-88 + 176 * k / 18 + rnd.uniform(-4, 4))        # 0 = nuca
            raiz = P(48 * math.sin(a), v + rnd.uniform(-5, 5), 18 + 40 * math.cos(a))
            fora = Vector((math.sin(a), math.cos(a), -desc + rnd.uniform(-.15, .15))).normalized()
            tubo(bm, [raiz, raiz + fora * comp * .55 * S, raiz + fora * comp * S], [raio * S, raio * .6 * S, .4 * S], 5, mat=(k + int(v)) % 2, achata=1.6)
    for s in (-1, 1):                                                     # costeletas
        tubo(bm, [P(s * 46, 150, -12), P(s * 53, 180, -14), P(s * 49, 212, -16)], [4 * S, 3 * S, .4 * S], 6, achata=2.0)
        tubo(bm, [P(s * 40, 146, -36), P(s * 49, 168, -34), P(s * 47, 186, -36)], [3 * S, 2.2 * S, .4 * S], 6, achata=2.0)
    da_bm('Leme cabelo', bm, b, 'cabeca', [CABELO, CABELO2], suave=False)
    for s in (-1, 1):
        bm = nova()
        bola(bm, P(s * 51, 180, 3), 6, 9, 14, mat=0)
        bola(bm, P(s * 55.5, 180, 2), 2.5, 4, 7, mat=1)
        da_bm('Leme orelha %+d' % s, bm, b, 'cabeca', [PELE, PELE2])
        bm = nova()
        aro(bm, P(s * 55, 199, -2), 7, 1.8, eixo=(s * .7, -.7, 0))
        da_bm('Leme brinco %+d' % s, bm, b, 'cabeca', [OURO], traco=.6)
    bpy.context.view_layer.update()
    cab = b.pecas_nome['cabeca']
    para_p = b.raiz.matrix_world.inverted() @ cab.matrix_world
    pele_bvh = BVHTree.FromPolygons([para_p @ v.co for v in cab.data.vertices], [list(f.vertices) for f in cab.data.polygons])

    def na_pele(s, v_, d_, fora):
        """Ponto sobre a lateral do crânio, para o traço do perfil não sobrar na vista de frente."""
        hit = pele_bvh.ray_cast(P(s * 200, v_, d_), Vector((-s, 0, 0)))[0]
        return hit + Vector((s * fora * S, 0, 0)) if hit else P(s * 44, v_, d_)
    for s in (-1, 1):                                                         # mechas sobre a têmpora
        mec = nova()
        for k, (d0, comp_) in enumerate(((-12, 30), (-1, 38), (10, 46), (20, 52))):
            tubo(mec, [na_pele(s, 147, d0 - 6, 1), na_pele(s, 147 + comp_ * .5, d0, 7), na_pele(s, 147 + comp_, d0 + 9, 3)],
                 [4.2 * S, 3.6 * S, .4 * S], 6, mat=k % 2, achata=2.4)
        bola(mec, na_pele(s, 172, -17, 1.5), 3.5, 15, 27, mat=0)             # costeleta cobrindo a emenda
        bola(mec, na_pele(s, 209, 8, 1.5), 3.2, 26, 14, mat=1)
        da_bm('Leme mechas %+d' % s, mec, b, 'cabeca', [CABELO, CABELO2], suave=False, traco=.8)
    for s in (-1, 1):                                                         # olho e sobrancelha do perfil
        for nome_, cor__, pts_, r_ in (('iris', ESCURO, [(167, -39), (174, -39)], (2.4, 2.4)),
                                       ('sobrancelha', CABELO, [(157, -44), (159, -35), (164, -24)], (3.4, 3.0, 1.0))):
            bm = nova()
            tubo(bm, [na_pele(s, v_, d_, .35 if nome_ == 'iris' else -.7) for v_, d_ in pts_], [q * S for q in r_], 6, achata=.3)
            da_bm('Leme %s perfil %+d' % (nome_, s), bm, b, 'cabeca', [cor__], traco=0)
    bm = nova()                                                               # nariz: ponte e asas arredondadas
    bola(bm, P(0, 188, -53), 6.5, 12, 11, mat=0)
    bola(bm, P(0, 177, -50), 4.2, 9, 10, mat=0)
    for sd in (-1, 1):
        bola(bm, P(sd * 5.2, 196, -52), 3.3, 4.5, 3.8, mat=0)
    da_bm('Leme nariz', bm, b, 'cabeca', [folha_mat('pirata')], suave=True, traco=0,
          uvf=lambda co: ((co.x / S + 200.5) / 1344, 1 - (698 - co.z / S) / 756))


# ---------------------------------------------------------------- chapéu de três bicos, caveira e penas
def folha_mat(pasta):
    return material('folha ' + pasta, V6 / pasta / 'folha.png', volume=.12)


def painel(b, junta, nome, coluna, n, espessura, mats, uvf, nt=5):
    """Painel com espessura: coluna(s) -> (topo, base) em P; s de 0 a 1."""
    bm = nova()
    frente, verso = [], []
    for i in range(n + 1):
        topo, base = coluna(i / n)
        c = [topo.lerp(base, k / nt) for k in range(nt + 1)]
        nrm = Vector((c[0].x, c[0].y - 4 * S, 0)).normalized()
        frente.append([bm.verts.new(p + nrm * espessura / 2 * S) for p in c])
        verso.append([bm.verts.new(p - nrm * espessura / 2 * S) for p in c])
    for i in range(n):
        for k in range(nt):
            bm.faces.new((frente[i][k], frente[i + 1][k], frente[i + 1][k + 1], frente[i][k + 1]))
            f = bm.faces.new((verso[i][k], verso[i][k + 1], verso[i + 1][k + 1], verso[i + 1][k]))
            f.material_index = 1
    for i in range(n):
        for k in (0, nt):
            f = bm.faces.new((frente[i][k], frente[i + 1][k], verso[i + 1][k], verso[i][k]))
            f.material_index = 2
    for i in (0, n):
        for k in range(nt):
            f = bm.faces.new((frente[i][k], frente[i][k + 1], verso[i][k + 1], verso[i][k]))
            f.material_index = 2
    return da_bm(nome, bm, b, junta, mats, suave=True, traco=1.2, uvf=uvf)


def chapeu(b):
    cx, cB, chao = 200.5, 1144.0, 698.0
    uv_f = lambda co: ((co.x / S + cx) / 1344, 1 - (chao - co.z / S) / 756)
    uv_t = lambda co: ((cB - co.x / S) / 1344, 1 - (chao - co.z / S) / 756)
    bm = nova()                                                               # copa
    for k, (v, rx, d0, d1) in enumerate(((148, 62, -50, 56), (125, 60, -48, 54), (104, 54, -40, 48), (90, 40, -28, 36), (82, 16, -10, 18))):
        anel = [bm.verts.new(P(rx * math.sin(a), v, (d0 + d1) / 2 + (d1 - d0) / 2 * math.cos(a))) for a in (2 * math.pi * i / 16 for i in range(16))]
        if k:
            for i in range(16):
                bm.faces.new((ant[i], ant[(i + 1) % 16], anel[(i + 1) % 16], anel[i]))
        else:
            bm.faces.new(anel[::-1])
        ant = anel
    bm.faces.new(ant)
    da_bm('Leme copa', bm, b, 'cabeca', [NAVY])
    topo_x, topo_v = [-107, -76, -52, -36, -25, -13, -7, 7, 13, 30, 50, 66, 90, 108], [121, 110, 80, 68, 60, 60, 76, 76, 60, 60, 92, 112, 119, 122]
    base_x, base_v = [-107, -76, -40, 40, 76, 108], [134, 150, 137, 137, 150, 135]
    df = lambda x: -73 + 100 * (abs(x) / 108) ** 2.2
    def frente(s):
        x = -107 + 215 * s
        return P(x, np.interp(x, topo_x, topo_v), df(x) - 3 * 0), P(x, np.interp(x, base_x, base_v), df(x) + 6)
    painel(b, 'cabeca', 'Leme aba frente', frente, 44, 7, [folha_mat('pirata'), NAVY, OURO], uv_f)
    bm = nova()
    tubo(bm, [frente(i / 44)[0] for i in range(45)], [3.6 * S] * 45, 7)
    da_bm('Leme debrum frente', bm, b, 'cabeca', [OURO], traco=.8)
    for s in (-1, 1):
        def tras(t, s=s):
            a = t * math.pi / 2
            x, d = s * 107 * math.cos(a) ** .8, 27 + 56 * math.sin(a) ** .9
            return P(x, 122 - 22 * math.sin(a), d), P(x * .93, 135 + 15 * math.sin(a * 1.0), d - 5)
        painel(b, 'cabeca', 'Leme aba tras %+d' % s, tras, 16, 7, [folha_mat('pirata'), NAVY, OURO], uv_t)
        if s > 0:
            bm = nova()
            tubo(bm, [frente(i / 44)[1] for i in range(45)], [2.4 * S] * 45, 6)
            da_bm('Leme debrum baixo', bm, b, 'cabeca', [OURO], traco=.6)
        bm = nova()
        tubo(bm, [tras(i / 16)[0] for i in range(17)], [3.6 * S] * 17, 7)
        tubo(bm, [tras(i / 16)[1] for i in range(17)], [2.4 * S] * 17, 6)
        da_bm('Leme debrum tras %+d' % s, bm, b, 'cabeca', [OURO], traco=.8)
    bm = nova()                                                               # fundo da aba (visível por baixo no voo)
    anel = [bm.verts.new(P(98 * math.sin(a), 140, 4 + (70 if math.cos(a) > 0 else 66) * math.cos(a) * (1 - .25 * abs(math.sin(a))))) for a in (2 * math.pi * i / 24 for i in range(24))]
    bm.faces.new(anel)
    fundo_m = material('fundo da aba', tinta=cor('1d2640'), volume=.4)
    fundo_m.use_backface_culling = False
    da_bm('Leme fundo da aba', bm, b, 'cabeca', [fundo_m], traco=0)
    # caveira em relevo (aparece de frente e de perfil)
    bm = nova()
    bola(bm, P(0, 93, -80), 14, 9, 13, mat=0)
    bola(bm, P(0, 106, -79), 8, 6, 6, mat=0)
    for s in (-1, 1):
        bola(bm, P(s * 5.5, 95, -87.5), 4.2, 3, 4.6, mat=1)
        a, z = P(-24, 102 - s * 14, -75), P(24, 102 + s * 14, -75)
        tubo(bm, [a, z], [3.4 * S] * 2, 7)
        for q in (a, z):
            for dv in (-3.5, 3.5):
                bola(bm, q + Vector((0, 0, dv * S)), 4.2, mat=0)
    bola(bm, P(0, 102, -87.5), 2, 2, 2.6, mat=1)
    da_bm('Leme caveira', bm, b, 'cabeca', [BRANCO, ESCURO], traco=.7)
    # penas: lâminas serrilhadas, abertas para trás para aparecerem de frente, de lado e de costas
    for i, (tip_x, tip_v, tip_d, larg, mat) in enumerate(((-140, 62, 32, 20, 0), (-146, 116, 58, 18, 1), (-104, 36, 22, 18, 0), (-122, 160, 44, 15, 1))):
        base, ponta = P(-66, 118, 6 + i * 4), P(tip_x, tip_v, tip_d)
        meio = base.lerp(ponta, .5) + Vector((0, 0, 20 * S))
        curva = [base.lerp(meio, t).lerp(meio.lerp(ponta, t), t) for t in np.linspace(0, 1, 15)]
        bm = nova()
        lados_ = []
        for k, p in enumerate(curva):
            t = k / 14
            eixo = (curva[min(k + 1, 14)] - curva[max(k - 1, 0)]).normalized()
            perp = eixo.cross(Vector((.7, -.7, 0))).normalized()
            w = larg * math.sin(math.pi * min(.96, t * .86 + .09)) ** .7 * (1.0 if k % 2 else .72) * S
            lados_.append((bm.verts.new(p + perp * w), bm.verts.new(p + Vector((0, -2.2 * S, 0))), bm.verts.new(p - perp * w)))
        for a_, z_ in zip(lados_, lados_[1:]):
            bm.faces.new((a_[0], z_[0], z_[1], a_[1]))
            f = bm.faces.new((a_[1], z_[1], z_[2], a_[2]))
            f.material_index = 1
        o = da_bm('Leme pena %d' % i, bm, b, 'penas', [PENA_C, PENA_M] if mat == 0 else [PENA_M, PENA_C], suave=False, traco=.9)
        m = o.modifiers.new('Corpo', 'SOLIDIFY')
        m.thickness, m.offset = 2.5 * S, 0
        o.modifiers.move(len(o.modifiers) - 1, 0)


def franjas(b):
    for s, l in ((1, 'd'), (-1, 'e')):
        bm = nova()
        for k in range(11):
            t = k / 10
            x, d = 50 + 72 * min(1, t * 1.5), -28 + 62 * max(0, (t - .3) / .7)
            topo = P(s * x, 232 + 18 * min(1, t * 1.5) - 2, d - 8)
            tubo(bm, [topo, topo + Vector((s * 3 * S, 0, -23 * S))], [3.2 * S, 2.4 * S], 6)
        faixa = [P(s * (50 + 72 * min(1, k / 10 * 1.5)), 232 + 18 * min(1, k / 10 * 1.5) + 2, -28 + 62 * max(0, (k / 10 - .3) / .7) - 8) for k in range(11)]
        tubo(bm, faixa, [4.6 * S] * 11, 7)                                    # galão que prende as franjas
        da_bm('Leme franja ' + l, bm, b, 'peito', [OURO], traco=.8)


def juntas_redondas(b, cor_, raios):
    for s, l in ((1, 'd'), (-1, 'e')):
        for junta, r in raios:
            bm = nova()
            bola(bm, b.pos[junta + l].copy(), r)
            da_bm('%s bola %s%s' % (b.raiz.name, junta, l), bm, b, junta + l, [cor_], traco=0)


# ---------------------------------------------------------------- mãos articuladas
def mao(b, lado, tipo, pele, anel=OURO, escala=1.0, nome='Leme', uvf=None):
    """No referencial do punho: -Z segue os dedos, -Y é o dorso. tipo: punho | aponta | aberta."""
    junta = 'mao_' + lado
    org = b.pos[junta]
    s = 1 if lado == 'd' else -1
    pt = lambda x, y, z: org + Vector((s * x, y, z)) * S * escala
    r = lambda *v: [a * S * escala for a in v]
    bm = nova()
    tubo(bm, [pt(0, 0, 8), pt(0, 0, -6), pt(0, 0, -22), pt(0, -1, -28)], r(12, 16, 18, 15), 10, achata=.62)
    curvas = dict(punho=[(70, 95, 75)] * 4, aponta=[(2, 3, 3)] + [(72, 95, 75)] * 3, aberta=[(10, 22, 18), (18, 28, 20), (30, 34, 24), (42, 40, 28)])[tipo]
    abre = dict(punho=0, aponta=0, aberta=1)[tipo]
    for k, (x, curva) in enumerate(zip((-13.5, -4.5, 4.5, 13.5), curvas)):     # indicador = lado de dentro
        p, ang = Vector((x, -1, -27)), 0.0
        pontos = [p.copy()]
        comps = (16, 12, 10) if k else (18, 14, 12)
        for c, comp in zip(curva, comps):
            ang += math.radians(c)
            p = p + Vector((abre * x * .012 * comp, math.sin(ang) * comp, -math.cos(ang) * comp))
            pontos.append(p.copy())
        vs = [pt(*q) for q in pontos]
        tubo(bm, vs, r(4.9, 4.6, 4.2, 3.4), 8)
        for q, raio in zip(vs[1:3], (5.2, 4.7)):
            bola(bm, q, raio * escala, mat=0)
        if k in (0, 1, 2):
            meio = vs[0].lerp(vs[1], .55)
            aro(bm, meio, 5.0 * escala, 1.7 * escala, eixo=tuple(vs[1] - vs[0]), mat=1, n=12, m=6)
        for q_, rr in zip(vs[1:3], (4.9, 4.4)):                       # vincos das juntas dos dedos
            aro(bm, q_, rr * escala, .75 * escala, eixo=tuple(vs[2] - vs[0]), mat=2, n=12, m=5)
    polegar = dict(punho=[(-16, 2, -10), (-17, 13, -22), (-8, 16, -30)], aponta=[(-16, 2, -10), (-17, 13, -22), (-6, 17, -28)],
                   aberta=[(-16, 2, -10), (-27, 4, -22), (-33, 7, -34)])[tipo]
    tubo(bm, [pt(*q) for q in [(-12, 0, -6)] + polegar], r(8, 6.5, 5.2, 3.6), 8)
    o = da_bm('%s mao %s %s' % (nome, tipo, lado), bm, b, junta, [pele, anel, VINCO], traco=1.3, uvf=uvf)
    return o


def cordoes(b):
    """Cordões dourados nas costas, junto ao cinto (da folha de costas)."""
    for s, l in ((1, 'd'), (-1, 'e')):
        bm = nova()
        for k, (x0, dx) in enumerate(((58, 4), (46, -4))):
            pts = [P(s * x0, 402 + k * 4, 58), P(s * (x0 + dx + 10), 428, 66), P(s * (x0 + dx + 14), 462, 70), P(s * (x0 + dx + 6), 494, 68)]
            tubo(bm, pts, [2.8 * S] * 4, 6)
            bola(bm, pts[-1] + Vector((0, 0, -4 * S)), 5, 5, 7, mat=0)
            for t_ in (.25, .55):
                bola(bm, pts[0].lerp(pts[-1], t_) + Vector((0, 0, 0)), 3.6, mat=0)
        tubo(bm, [P(s * 12, 400, 60), P(s * 36, 411, 62), P(s * 58, 402, 58)], [2.4 * S] * 3, 6)
        da_bm('Leme cordao ' + l, bm, b, 'quadril', [OURO], traco=.7)
