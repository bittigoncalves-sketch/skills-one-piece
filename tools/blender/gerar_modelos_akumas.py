"""Modelos de VFX das akumas refeitas (06/12/2026), a partir das folhas do Codex (art_src/references/akuma_remake_codex/).
   blender -b -P tools/blender/gerar_modelos_akumas.py        -> assets/akumas_vfx/{yami_disco,mori_arvore,riki_pedra}.glb
Low-poly de propósito (barato no jogo); a cor vem de materiais emissivos/lisos. Escala: 1 unidade = 1 m do jogo antes do `escala` do Builder."""
import bpy, math, random, os
random.seed(7)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "akumas_vfx")

def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(nome, cor, emissao=0.0, rugosidade=0.8):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*cor, 1)
    b.inputs["Roughness"].default_value = rugosidade
    if emissao > 0:
        b.inputs["Emission Color"].default_value = (*cor, 1)
        b.inputs["Emission Strength"].default_value = emissao
    return m

def dar(obj, m):
    obj.data.materials.append(m)
    return obj

def exportar(nome):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, nome + ".glb"), export_format="GLB", use_selection=True, export_yup=True)

def yami_disco():
    limpar()
    nucleo = mat("yami_nucleo", (0.01, 0.0, 0.03), 0.0, 0.3)
    luz = mat("yami_luz", (0.61, 0.19, 1.0), 2.5, 0.4)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, segments=20, ring_count=12)
    dar(bpy.context.object, nucleo)
    for i, (r, fino) in enumerate([(0.95, 0.045), (1.35, 0.035), (1.8, 0.03), (2.3, 0.025)]):
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=fino, major_segments=40, minor_segments=6)
        o = bpy.context.object
        o.scale.z = 0.5
        o.rotation_euler = (math.radians(6 * (i % 2)), 0, math.radians(20 * i))
        dar(o, luz)
    # braços em espiral: fatias finas de luz
    for k in range(6):
        a = k * math.tau / 6
        bpy.ops.mesh.primitive_cube_add(size=1)
        o = bpy.context.object
        o.scale = (1.1, 0.05, 0.015)
        o.location = (math.cos(a) * 1.25, math.sin(a) * 1.25, 0)
        o.rotation_euler.z = a + 0.9
        dar(o, luz)
    exportar("yami_disco")

def _organico(obj, forca=0.28, escala_ruido=1.6):
    """Deforma a malha com ruído (copa irregular, tronco torto) e suaviza."""
    tex = bpy.data.textures.new("ruido_" + obj.name, "CLOUDS")
    tex.noise_scale = escala_ruido
    mod = obj.modifiers.new("desloca", "DISPLACE")
    mod.texture = tex
    mod.strength = forca
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier="desloca")
    bpy.ops.object.shade_smooth()

def mori_arvore():
    """Árvore do Mori Mori (v2, 06/12/2026): ~6 m de altura, tronco com bojo e raízes que se abrem, três galhos mestres e copa de blobs orgânicos
    (ruído) em duas cores + frutos/folhas luminosos. 1 unidade = 1 m; a base fica em z=0 (no chão do jogo)."""
    limpar()
    madeira = mat("mori_madeira", (0.36, 0.22, 0.10), 0.0, 0.95)
    madeira_clara = mat("mori_madeira_clara", (0.54, 0.35, 0.17), 0.0, 0.9)
    folha_escura = mat("mori_folha_escura", (0.14, 0.42, 0.10), 0.15, 0.8)
    folha = mat("mori_folha", (0.31, 0.69, 0.18), 0.35, 0.8)
    brilho = mat("mori_brilho", (0.71, 0.94, 0.11), 2.2, 0.5)
    # tronco: um cone único afilado (bojo na base), com ruído para ficar torto
    bpy.ops.mesh.primitive_cone_add(vertices=20, radius1=0.62, radius2=0.2, depth=4.8, location=(0, 0, 2.4))
    t1 = bpy.context.object; dar(t1, madeira); _organico(t1, 0.12, 1.4)
    # raízes expostas que se abrem pelo chão
    for k in range(8):
        a = k * math.tau / 8 + random.uniform(-0.2, 0.2)
        bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.24, radius2=0.04, depth=1.9, location=(math.cos(a) * 0.95, math.sin(a) * 0.95, 0.17))
        o = bpy.context.object
        o.rotation_euler = (math.radians(78) * math.sin(a), -math.radians(78) * math.cos(a), 0)
        dar(o, madeira); bpy.ops.object.shade_smooth()
    # galhos mestres
    for k, (ang, alt) in enumerate([(0.5, 3.6), (2.6, 3.9), (4.5, 3.4)]):
        bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.16, radius2=0.05, depth=2.0, location=(math.cos(ang) * 0.8, math.sin(ang) * 0.8, alt))
        o = bpy.context.object
        o.rotation_euler = (math.radians(55) * math.sin(ang), -math.radians(55) * math.cos(ang), 0)
        dar(o, madeira_clara); bpy.ops.object.shade_smooth()
    # copa: blobs orgânicos, escuros por baixo e claros por cima
    blobs = [(0.2, 0.05, 5.2, 1.55, folha), (1.55, 0.5, 4.5, 1.05, folha_escura), (-1.35, -0.5, 4.6, 1.15, folha_escura), (0.3, -1.5, 4.4, 1.0, folha_escura),
             (-0.4, 1.45, 4.6, 1.0, folha_escura), (0.9, 0.9, 5.6, 0.95, folha), (-0.8, -0.7, 5.7, 1.0, folha), (0.3, -0.2, 6.0, 0.9, folha)]
    for (x, y, z, r, m) in blobs:
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=r, location=(x, y, z))
        o = bpy.context.object; dar(o, m); _organico(o, 0.32, 1.1)
    # frutos/folhas luminosos espalhados pela copa
    for _ in range(14):
        a = random.uniform(0, math.tau); r = random.uniform(1.0, 1.8); z = random.uniform(4.3, 6.2)
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=random.uniform(0.09, 0.15), location=(math.cos(a) * r, math.sin(a) * r, z))
        dar(bpy.context.object, brilho)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.66, minor_radius=0.035, location=(0, 0, 1.1))   # fita de brilho no tronco
    dar(bpy.context.object, brilho)
    exportar("mori_arvore")

def riki_pedra():
    limpar()
    pedra = mat("riki_pedra", (0.42, 0.38, 0.34), 0.0, 1.0)
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    o.scale = (1.0, 0.8, 0.9)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.subdivide(number_cuts=1)
    bpy.ops.object.mode_set(mode="OBJECT")
    for v in o.data.vertices:
        v.co.x += random.uniform(-0.12, 0.12)
        v.co.y += random.uniform(-0.12, 0.12)
        v.co.z += random.uniform(-0.12, 0.12)
    dar(o, pedra)
    exportar("riki_pedra")

os.makedirs(OUT, exist_ok=True)
yami_disco(); mori_arvore(); riki_pedra()
print("MODELOS OK")
