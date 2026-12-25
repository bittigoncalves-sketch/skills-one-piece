# Aura em fitas presas ao guardião e ondas com volume (executado dentro de salto_pirata_v4.py).
def veu(nome, rgb, opaco):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    em, tr, mix, out = (nt.nodes.new(t) for t in ('ShaderNodeEmission', 'ShaderNodeBsdfTransparent', 'ShaderNodeMixShader', 'ShaderNodeOutputMaterial'))
    em.inputs['Color'].default_value = rgb
    mix.inputs['Fac'].default_value = opaco
    nt.links.new(tr.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs['Surface'])
    m.surface_render_method = 'BLENDED'
    return m


AURA, AURA2 = veu('aura turquesa', cor('49e0cf'), .62), veu('aura clara', cor('d8fff8'), .85)
rnd = random.Random(11)


def fitas(nome, chaves_):
    bm = nova()
    for a0, voltas, v0, v1, raio, larg in chaves_:
        pts, rs = [], []
        for t in np.linspace(0, 1, 36):
            a = a0 + voltas * 2 * math.pi * t
            r = raio * (1 + .18 * math.sin(t * 9 + a0))
            pts.append(P(r * math.cos(a), v0 + (v1 - v0) * t, 22 + r * .62 * math.sin(a)))
            rs.append(max(.4, larg * math.sin(math.pi * t) ** .8 * (1 + .35 * math.sin(t * 17 + a0))) * S)
        tubo(bm, pts, rs, 8, mat=0, achata=.22)
        tubo(bm, [p + Vector((0, -2 * S, 0)) for p in pts], [r * .32 for r in rs], 6, mat=1, achata=.3)
    for _ in range(22):
        a = rnd.uniform(0, 2 * math.pi)
        r = rnd.uniform(110, 175)
        bola(bm, P(r * math.cos(a), rnd.uniform(90, 560), 20 + r * .5 * math.sin(a)), rnd.uniform(2, 5.5), mat=rnd.randrange(2))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(AURA)
    me.materials.append(AURA2)
    o = bpy.data.objects.new(nome, me)
    GUARDIAO.objects.link(o)
    o.parent = guardiao.raiz
    visivel(o, ((1, False), (SURGE + 4, True)))
    return o


A1 = fitas('Aura de baixo', ((2.6, .65, 650, 370, 118, 27), (.3, .7, 620, 320, 126, 24), (4.2, .6, 670, 470, 102, 20)))
A2 = fitas('Aura de cima', ((3.0, .55, 430, 180, 150, 22), (-.4, .6, 470, 150, 158, 23), (1.6, .9, 330, 80, 108, 13)))
for o, fase in ((A1, 0), (A2, 2.3)):
    for f in list(range(SURGE + 4, FIM, 6)) + [FIM]:
        o.rotation_euler = (0, 0, .28 * math.sin(f * .07 + fase))
        o.scale = (1 + .05 * math.sin(f * .19 + fase), 1, 1 + .035 * math.cos(f * .15 + fase))
        o.keyframe_insert('rotation_euler', frame=f)
        o.keyframe_insert('scale', frame=f)

# ondas: crista enrolada extrudada, em três camadas, com espuma na borda
AGUA = [material('agua %d' % i, tinta=cor(h), volume=.35) for i, h in enumerate(('1d4a74', '2f6f9e', '6fb0c9'))]
ESPUMA = material('espuma', tinta=cor('f2f6f4'), volume=.18)
CRISTA = [(-1.15, 0), (-.85, .2), (-.55, .52), (-.22, .83), (.12, .99), (.45, 1.0), (.72, .86), (.86, .64), (.82, .46),
          (.68, .58), (.5, .66), (.3, .63), (.18, .48), (.2, .3), (.36, .15), (.7, .05), (1.1, 0)]


def onda(nome, larg, alt, espelho_=False):
    bm = nova()
    for camada, (esc, y) in enumerate(((1.0, .42), (.82, .18), (.6, -.04))):
        sx = -1 if espelho_ else 1
        pts = [Vector((sx * (x * larg / 2 * (.8 + .2 * esc) - (1 - esc) * larg * .12), y, z * alt * esc)) for x, z in CRISTA]
        frente = [bm.verts.new(p + Vector((0, -.11, 0))) for p in pts]
        verso = [bm.verts.new(p + Vector((0, .11, 0))) for p in pts]
        for anel in (frente, verso[::-1]):
            f = bm.faces.new(anel)
            f.material_index = camada
        for i in range(len(pts)):
            f = bm.faces.new((frente[i], verso[i], verso[(i + 1) % len(pts)], frente[(i + 1) % len(pts)]))
            f.material_index = camada
        pts = [p + Vector((rnd.uniform(-.05, .05), 0, rnd.uniform(-.05, .05))) * esc for p in pts]
        borda = [p + Vector((0, -.12, 0)) for p in pts[1:-1]]
        for i in range(2, 12):                                               # garras de espuma na crista
            raiz_ = pts[i] + Vector((0, -.13, 0))
            t_ = (pts[i + 1] - pts[i - 1]).normalized()
            fora = Vector((-t_.z, 0, t_.x)) * (1 if sx > 0 else -1)
            comp = rnd.uniform(.14, .34) * esc
            m1 = raiz_ + (fora + t_ * .5).normalized() * comp
            tubo(bm, [raiz_, m1, m1 + (t_ - fora * .4).normalized() * comp * .7], [.05 * esc, .03 * esc, .003], 5, mat=3)
        for k_, fr in enumerate((.8, .62, .45)):                              # veios claros acompanhando a crista
            veio = [Vector((p.x * (.55 + .45 * fr) - sx * (1 - fr) * .22, y - .125, p.z * fr)) for p in pts[1:11]]
            tubo(bm, veio, [(.004 + .017 * math.sin(math.pi * i / 9)) * esc for i in range(10)], 5, mat=(2 if k_ != 1 else 3))
        tubo(bm, borda, [alt * esc * (.006 + .018 * math.sin(math.pi * i / (len(borda) - 1))) for i in range(len(borda))], 7, mat=3)
        for i in range(2, 12):
            for _ in range(5):
                p = pts[i] + Vector((rnd.uniform(-.1, .1), -.1, rnd.uniform(-.02, .4))) * 1.0
                r = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=rnd.uniform(.014, .045) * esc)
                bmesh.ops.translate(bm, vec=p, verts=r['verts'])
                for f in {f for v in r['verts'] for f in v.link_faces}:
                    f.material_index = 3
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    for m in AGUA + [ESPUMA, TRACO]:
        me.materials.append(m)
    o = bpy.data.objects.new(nome, me)
    EFEITOS.objects.link(o)
    s_ = o.modifiers.new('Traco', 'SOLIDIFY')
    s_.thickness, s_.offset, s_.use_flip_normals, s_.use_rim, s_.material_offset = .012, 1.0, True, False, 4
    return o


for i, (x, y, larg, alt, esp, atraso) in enumerate(((-2.7, 1.5, 3.2, 2.1, False, 0), (3.0, 1.7, 3.2, 1.9, True, 4), (-1.5, 2.5, 2.8, 2.4, False, 8),
                                                     (1.9, 2.7, 2.8, 2.3, True, 10), (-4.2, 2.3, 2.8, 2.7, False, 6), (4.4, 2.5, 2.8, 2.6, True, 12),
                                                     (.2, 3.0, 3.0, 1.4, False, 6))):
    o = onda('Onda %d' % i, larg, alt, esp)
    visivel(o, ((1, False), (196 + atraso, True)))
    for f in [196 + atraso, 208 + atraso] + list(range(214 + atraso, FIM, 6)) + [FIM]:
        sobe = 0 if f > 196 + atraso else -2.0
        o.location = p1 + Vector((x + .08 * math.sin(f * .11 + i), y, z0 if (z0 := sobe + .06 * math.cos(f * .15 + i * 2)) else 0))
        o.keyframe_insert('location', frame=f)
