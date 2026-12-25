"""Flecha do Stand (23/12/2026): modelo na mão + ícone. blender -b --factory-startup -P tools/blender/flecha_do_stand.py
Ponta em +Z do Blender (= +Y no Godot), 1 m de comprimento (o jogo escala), centro na origem."""
import bpy, math, os
from mathutils import Vector
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(nome, cor, metal=0.0, rug=0.5, luz=0.0):
    m = bpy.data.materials.new(nome); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = tuple(((int(cor[i:i+2], 16) / 255) ** 2.2) for i in (0, 2, 4)) + (1,)
    b.inputs["Base Color"].default_value = c
    b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rug
    if luz:
        b.inputs["Emission Color"].default_value = c; b.inputs["Emission Strength"].default_value = luz
    return m
OURO, OURO2 = mat("ouro", "e8b83a", 0.35, 0.35), mat("ouro_escuro", "9a6a1c", 0.35, 0.45)
MADEIRA, FITA = mat("madeira", "4a2c1d", 0, 0.7), mat("fita", "1d3f5c", 0, 0.7)
GEMA, PENA, PENA2 = mat("gema", "2fe0e0", 0, 0.2, 1.6), mat("pena", "1fa7b8", 0, 0.8), mat("pena_clara", "d9f6f2", 0, 0.8)

def malha(nome, vs, fs, m, chanfro=0.0):
    me = bpy.data.meshes.new(nome); me.from_pydata(vs, [], fs); me.update()
    o = bpy.data.objects.new(nome, me); bpy.context.collection.objects.link(o); me.materials.append(m)
    if chanfro:
        b = o.modifiers.new("b", "BEVEL"); b.width = chanfro; b.segments = 1
    return o
def prisma(nome, r1, r2, z1, z2, m, lados=8):
    vs = [(r * math.cos(i * math.tau / lados), r * math.sin(i * math.tau / lados), z) for r, z in ((r1, z1), (r2, z2)) for i in range(lados)]
    fs = [(i, (i + 1) % lados, lados + (i + 1) % lados, lados + i) for i in range(lados)] + [tuple(range(lados))[::-1], tuple(range(lados, 2 * lados))]
    return malha(nome, vs, fs, m)
def chapa(nome, contorno, e, m, meio=None):
    """Lâmina: contorno em (x, z), espessura e; com `meio`, a nervura central é mais alta (gume)."""
    n = len(contorno); vs = [(x, s * e, z) for s in (-1, 1) for x, z in contorno]
    fs = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    if meio:
        for s, base in ((-1, 0), (1, n)):
            vs.append((meio[0], s * meio[2], meio[1])); c = len(vs) - 1
            fs += [((base + i, base + (i + 1) % n, c) if s > 0 else (base + (i + 1) % n, base + i, c)) for i in range(n)]
    else:
        fs += [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
    return malha(nome, vs, fs, m)

prisma("haste", 0.017, 0.017, -0.42, 0.22, MADEIRA)
for i, z in enumerate((-0.10, -0.06, -0.02, 0.02, 0.06, 0.10)):
    prisma("fita%d" % i, 0.022, 0.022, z - 0.012, z + 0.012, FITA)
for z in (-0.135, 0.135, 0.20):
    prisma("anel%.2f" % z, 0.029, 0.029, z - 0.012, z + 0.012, OURO)
prisma("copo", 0.024, 0.040, 0.205, 0.245, OURO2)
# ponta: lâmina larga, farpas viradas para trás e contra-lâmina escura
chapa("ponta", [(0, 0.50), (0.045, 0.41), (0.085, 0.31), (0.115, 0.215), (0.060, 0.262), (0.034, 0.235), (-0.034, 0.235), (-0.060, 0.262), (-0.115, 0.215), (-0.085, 0.31), (-0.045, 0.41)], 0.005, OURO, (0, 0.33, 0.026))
chapa("contra", [(0, 0.44), (0.050, 0.33), (0.030, 0.25), (-0.030, 0.25), (-0.050, 0.33)], 0.012, OURO2, (0, 0.32, 0.031))
for s in (-1, 1):          # asas do escaravelho dos dois lados da gema
    chapa("asa%d" % s, [(s * 0.016, 0.30), (s * 0.060, 0.335), (s * 0.052, 0.285), (s * 0.018, 0.262)][::s], 0.030, OURO)
for y in (-0.030, 0.030):
    g = prisma("gema%.2f" % y, 0.020, 0.010, 0, 0.012, GEMA, 6)
    g.location = (0, y, 0.302); g.rotation_euler = (math.radians(90 if y < 0 else -90), 0, 0); g.scale = (1, 1.35, 1)
for k in range(3):         # três penas em volta da cauda
    a = k * math.tau / 3
    for nome, c, m, e in (("pena", [(0.014, -0.22), (0.070, -0.30), (0.078, -0.45), (0.050, -0.49), (0.014, -0.42)], PENA, 0.004), ("faixa", [(0.016, -0.30), (0.074, -0.35), (0.077, -0.385), (0.016, -0.335)], PENA2, 0.006)):
        chapa(nome + str(k), c, e, m).rotation_euler = (0, 0, a)
prisma("rabo", 0.022, 0.014, -0.45, -0.42, OURO)
os.makedirs(R + "/art_src/flecha_do_stand", exist_ok=True)
bpy.ops.export_scene.gltf(filepath=R + "/assets/models/akuma_no_mi/ocean_man.glb", export_apply=True, export_yup=True)
# ícone
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.device = "CPU"
sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 128
sc.view_settings.view_transform = "Standard"
sc.world = bpy.data.worlds.new("w"); sc.world.use_nodes = True
next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (0.75, 0.8, 0.9, 1)
bpy.ops.object.light_add(type="SUN", rotation=(0.9, 0.3, 0.4)); bpy.context.object.data.energy = 3
bpy.ops.object.camera_add(location=(0.0, -3, 0.0), rotation=(math.radians(90), math.radians(42), 0)); cam = bpy.context.object
cam.data.type = "ORTHO"; cam.data.ortho_scale = 0.80; sc.camera = cam
sc.render.filepath = R + "/assets/ui/frutas/flecha_do_stand.png"; bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=R + "/art_src/flecha_do_stand/flecha_do_stand.blend")
