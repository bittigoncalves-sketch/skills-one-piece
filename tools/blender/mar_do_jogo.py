"""Monta `remaster/mar/mar_do_jogo.blend`: o mar do jogo (mesma fórmula de `src/world/oceano_historia.gdshader`) e os navios.
    blender -b --factory-startup -P tools/blender/mar_do_jogo.py
Antes: `godot --headless --path . -s tools/blender/exportar_medidas_do_mar.gd` (grava remaster/mar/medidas.json).
Eixos: Godot (x, y, z) = Blender (x, -z, y). Z = 0 é o nível do mar (no jogo, -0.65 sobre o chão da ilha)."""
import bpy, json, math, os
from mathutils import Vector

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "remaster", "mar")
MEDIDAS = json.load(open(os.path.join(PASTA, "medidas.json")))


class Nos:
    """Expressões com nós: cada método devolve um soquete de saída (ou um número)."""
    def __init__(self, arvore):
        self.a = arvore

    def no(self, tipo, *entradas, **props):
        n = self.a.nodes.new(tipo)
        for k, v in props.items():
            setattr(n, k, v)
        for i, v in enumerate(entradas):
            if isinstance(v, bpy.types.NodeSocket):
                self.a.links.new(v, n.inputs[i])
            elif v is not None:
                n.inputs[i].default_value = v
        return n

    def m(self, op, *e):
        return self.no("ShaderNodeMath", *e, operation=op).outputs[0]

    def soma(self, *e):
        r = e[0]
        for x in e[1:]:
            r = self.m("ADD", r, x)
        return r

    def sub(self, a, b): return self.m("SUBTRACT", a, b)
    def mul(self, *e):
        r = e[0]
        for x in e[1:]:
            r = self.m("MULTIPLY", r, x)
        return r
    def seno(self, a): return self.m("SINE", a)

    def suave(self, a, b, x):               # smoothstep
        t = self.no("ShaderNodeClamp", self.m("DIVIDE", self.sub(x, a), self.sub(b, a))).outputs[0]
        return self.mul(t, t, self.sub(3.0, self.mul(2.0, t)))

    def mistura(self, a, b, f): return self.soma(a, self.mul(self.sub(b, a), f))


def grupo_do_mar(material):
    g = bpy.data.node_groups.new("Mar do jogo", "GeometryNodeTree")
    g.is_modifier = True

    def entrada(nome, tipo, padrao=None, minimo=None, maximo=None, ajuda=""):
        s = g.interface.new_socket(nome, in_out="INPUT", socket_type=tipo)
        if padrao is not None:
            s.default_value = padrao
        if minimo is not None:
            s.min_value = minimo
        if maximo is not None:
            s.max_value = maximo
        s.description = ajuda

    F = "NodeSocketFloat"
    entrada("Altura das ondas", F, 0.65, 0.0, 30.0, "No jogo: 0,36 (amanhecer) a 1,46 (chuva à noite)")
    entrada("Velocidade", F, 1.0, 0.0, 10.0, "No jogo: 0,8 a 1,25 conforme a hora")
    entrada("Lado do mar (m)", F, 400.0, 10.0, 4000.0)
    entrada("Vértices por lado", "NodeSocketInt", 401, 2, 1500)
    entrada("Largura do raso (m)", F, 85.0, 10.0, 250.0)
    entrada("Ilha: ligada", "NodeSocketBool", False, ajuda="Liga o raso, a arrebentação e a espuma de praia em volta de um retângulo")
    entrada("Ilha: centro", "NodeSocketVector", (0.0, 0.0, 0.0))
    entrada("Ilha: tamanho X", F, 120.0, 1.0, 2000.0)
    entrada("Ilha: tamanho Y", F, 90.0, 1.0, 2000.0)
    entrada("Ilha: giro (graus)", F, 0.0, -360.0, 360.0)
    g.interface.new_socket("Mar", in_out="OUTPUT", socket_type="NodeSocketGeometry")

    N = Nos(g)
    ent = N.no("NodeGroupInput").outputs
    grade = N.no("GeometryNodeMeshGrid", ent["Lado do mar (m)"], ent["Lado do mar (m)"], ent["Vértices por lado"], ent["Vértices por lado"])
    pos = N.no("ShaderNodeSeparateXYZ", N.no("GeometryNodeInputPosition").outputs[0]).outputs
    x, z = pos[0], N.mul(pos[1], -1.0)                      # coordenadas do Godot (XZ)
    t = N.mul(N.no("GeometryNodeInputSceneTime").outputs["Seconds"], ent["Velocidade"])

    # distância até a costa: caixa girada, como no shader
    centro = N.no("ShaderNodeSeparateXYZ", ent["Ilha: centro"]).outputs
    ang = N.m("RADIANS", ent["Ilha: giro (graus)"])
    qx, qz = N.sub(x, centro[0]), N.sub(z, N.mul(centro[1], -1.0))
    c, s = N.m("COSINE", ang), N.seno(ang)
    lx = N.sub(N.mul(c, qx), N.mul(s, qz))
    lz = N.soma(N.mul(s, qx), N.mul(c, qz))
    dx = N.sub(N.m("ABSOLUTE", lx), N.mul(ent["Ilha: tamanho X"], 0.5))
    dz = N.sub(N.m("ABSOLUTE", lz), N.mul(ent["Ilha: tamanho Y"], 0.5))
    px, pz = N.m("MAXIMUM", dx, 0.0), N.m("MAXIMUM", dz, 0.0)
    fora = N.m("SQRT", N.soma(N.mul(px, px), N.mul(pz, pz)))
    caixa = N.soma(fora, N.m("MINIMUM", N.m("MAXIMUM", dx, dz), 0.0))
    d = N.mistura(1.0e6, caixa, N.m("GREATER_THAN", N.no("GeometryNodeSwitch", ent["Ilha: ligada"], 0.0, 1.0, input_type="FLOAT").outputs[0], 0.5))

    def onda(kx, kz, vel, fase=0.0):
        return N.seno(N.soma(N.mul(x, kx), N.mul(z, kz), N.mul(t, -vel), fase))

    mar = N.soma(onda(0.105, 0.046, 1.05), N.mul(0.48, onda(-0.066, 0.16, 1.38, 1.7)), N.mul(0.22, onda(0.28, 0.19, 1.85)))
    perto = N.sub(1.0, N.suave(8.0, 65.0, d))
    desvio = N.mul(0.35, N.seno(N.soma(N.mul(x, 0.10), N.mul(z, 0.07))))
    fase = N.soma(N.mul(d, 0.72), N.mul(t, 1.65), desvio)
    h_rel = N.soma(N.mul(mar, 0.55, N.mistura(0.22, 1.0, N.sub(1.0, perto))), N.mul(N.seno(fase), 0.19, perto))
    h = N.mul(ent["Altura das ondas"], h_rel)

    profundo = N.suave(5.0, ent["Largura do raso (m)"], N.m("MAXIMUM", d, 0.0))
    variacao = N.mul(N.seno(N.soma(N.mul(x, 0.042), N.mul(z, -0.059), N.mul(t, 0.19))),
                     N.seno(N.soma(N.mul(x, 0.029), N.mul(z, 0.031), N.mul(t, -0.14))))
    recorte = N.suave(-0.55, 0.4, N.soma(N.seno(N.soma(N.mul(x, 0.55), N.mul(z, 0.73), N.mul(t, -0.38))),
                                         N.mul(0.4, N.seno(N.soma(N.mul(z, 1.15), N.mul(x, -0.21))))))
    espuma = N.mul(N.suave(0.82, 0.98, N.seno(fase)), recorte, N.sub(1.0, N.suave(2.0, 18.0, d)), N.suave(-0.4, 0.8, d))
    espuma = N.soma(espuma, N.mul(N.suave(0.79, 0.96, h_rel), 0.16, profundo))
    espuma = N.no("ShaderNodeClamp", espuma, 0.0, 0.9).outputs[0]

    geo = grade.outputs["Mesh"]
    for nome, valor in [("profundo", profundo), ("variacao", variacao), ("espuma", espuma), ("tempo", t)]:
        a = N.no("GeometryNodeStoreNamedAttribute", data_type="FLOAT", domain="POINT")
        g.links.new(geo, a.inputs["Geometry"])
        a.inputs["Name"].default_value = nome
        g.links.new(valor, a.inputs["Value"])
        geo = a.outputs["Geometry"]
    sobe = N.no("GeometryNodeSetPosition")
    g.links.new(geo, sobe.inputs["Geometry"])
    g.links.new(N.no("ShaderNodeCombineXYZ", 0.0, 0.0, h).outputs[0], sobe.inputs["Offset"])
    liso = N.no("GeometryNodeSetShadeSmooth")
    g.links.new(sobe.outputs["Geometry"], liso.inputs[0])
    pinta = N.no("GeometryNodeSetMaterial")
    g.links.new(liso.outputs[0], pinta.inputs["Geometry"])
    pinta.inputs["Material"].default_value = material
    g.links.new(pinta.outputs["Geometry"], N.no("NodeGroupOutput").inputs["Mar"])
    return g


def linear(r, g, b):
    f = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return (f(r), f(g), f(b), 1.0)


def material_do_mar():
    mat = bpy.data.materials.new("Mar")
    mat.use_nodes = True
    a = mat.node_tree
    bsdf = next(n for n in a.nodes if n.type == "BSDF_PRINCIPLED")
    N = Nos(a)
    attr = lambda nome: N.no("ShaderNodeAttribute", attribute_name=nome).outputs["Fac"]

    def cor(fator, c1, c2):
        n = N.no("ShaderNodeMix", data_type="RGBA")
        a.links.new(fator, n.inputs[0])
        for i, c in ((6, c1), (7, c2)):
            if isinstance(c, bpy.types.NodeSocket):
                a.links.new(c, n.inputs[i])
            else:
                n.inputs[i].default_value = c
        return n.outputs[2]

    agua = cor(attr("profundo"), linear(0.19, 0.69, 0.88), linear(0.018, 0.12, 0.31))
    claro = N.no("ShaderNodeVectorMath", agua, operation="SCALE")
    a.links.new(N.soma(1.0, N.mul(attr("variacao"), 0.10)), claro.inputs["Scale"])
    final = cor(attr("espuma"), claro.outputs[0], linear(0.83, 0.96, 1.0))
    a.links.new(final, bsdf.inputs["Base Color"])
    a.links.new(N.mistura(0.38, 0.72, attr("espuma")), bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = 0.08
    bsdf.inputs["IOR"].default_value = 1.33
    # ondulação miúda (no jogo vem na normal; aqui, num relevo equivalente)
    p = N.no("ShaderNodeSeparateXYZ", N.no("ShaderNodeNewGeometry").outputs["Position"]).outputs
    x, z, t = p[0], N.mul(p[1], -1.0), attr("tempo")
    r1 = N.seno(N.soma(N.mul(x, 0.91 * 1.7), N.mul(z, 0.41 * 1.7), N.mul(t, -2.1)))
    r2 = N.seno(N.soma(N.mul(x, -0.35 * 2.3), N.mul(z, 0.94 * 2.3), N.mul(t, -1.7)))
    relevo = N.no("ShaderNodeBump")
    relevo.inputs["Distance"].default_value = 1.0
    a.links.new(N.soma(N.mul(r1, 0.018 / 1.7), N.mul(r2, 0.009 / 2.3)), relevo.inputs["Height"])
    a.links.new(relevo.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def colecao(nome):
    c = bpy.data.collections.new(nome)
    bpy.context.scene.collection.children.link(c)
    return c


def navios():
    pasta = colecao("Navios")
    x = -((len(MEDIDAS["navios"]) - 1) * 30.0) / 2
    for n in MEDIDAS["navios"]:
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=os.path.join(PASTA, "navios", n["id"] + ".glb"))
        novos = [o for o in bpy.data.objects if o not in antes]
        c = bpy.data.collections.new(n["nome"])
        pasta.children.link(c)
        raiz = bpy.data.objects.new(n["nome"], None)      # mover ESTE objeto move o navio; origem = centro na linha d'água
        raiz.empty_display_size = 6.0
        raiz.location = (x, 0.0, 0.0)
        raiz.rotation_euler.z = n["yaw"]
        ex, ey, ez = n["escala"]
        raiz.scale = (ex, ez, ey)
        ox, oy, oz = n["origem"]
        desloca = bpy.data.objects.new(n["nome"] + " (casco)", None)
        desloca.location = (-ox, oz, -oy)
        desloca.parent = raiz
        desloca.empty_display_size = 0.1
        for o in novos + [raiz, desloca]:
            for antiga in list(o.users_collection):
                antiga.objects.unlink(o)
            c.objects.link(o)
        for o in novos:
            if o.parent is None:
                o.parent = desloca
            if o.name.startswith("Colisao"):              # malha de colisão do jogo: não aparece lá, nem aqui
                o.hide_viewport = o.hide_render = True
        x += 30.0


def cena():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.fps = 30
    s.frame_start, s.frame_end = 1, 900
    s.view_settings.view_transform = "Standard"           # as cores do jogo, sem o filme do AgX

    mat = material_do_mar()
    malha = bpy.data.meshes.new("Mar")
    mar = bpy.data.objects.new("Mar do jogo", malha)
    colecao("Mar").objects.link(mar)
    mod = mar.modifiers.new("Mar do jogo", "NODES")
    mod.node_group = grupo_do_mar(mat)
    navios()

    mundo = bpy.data.worlds.new("Céu")
    mundo.use_nodes = True
    fundo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fundo.inputs["Color"].default_value = linear(0.55, 0.75, 0.93)
    fundo.inputs["Strength"].default_value = 0.8
    s.world = mundo
    sol = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN"))
    sol.data.energy = 3.0
    sol.rotation_euler = (math.radians(50), 0.0, math.radians(35))
    s.collection.objects.link(sol)
    cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    cam.location = Vector((85.0, -150.0, 62.0))
    cam.rotation_euler = (Vector((0.0, 0.0, 6.0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 40.0
    cam.data.clip_end = 5000.0
    s.collection.objects.link(cam)
    s.camera = cam
    bpy.ops.file.pack_all()
    s.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(os.path.join(PASTA, "mar_do_jogo.blend")), compress=True)


cena()
