"""Mera Mera: modelos 3D (punho, língua de fogo, núcleo do sol, segmento do muro). Uso:
blender -b --python tools/blender/mera_assets.py   -> assets/mera/modelos/*.glb (glTF: língua/muro crescem em +Y, punho aponta para -Z)"""
import bpy, bmesh, math, os, random
from mathutils import Vector
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "mera", "modelos"))
os.makedirs(OUT, exist_ok=True)
random.seed(3)

def limpar():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
    for b in list(bpy.data.meshes): bpy.data.meshes.remove(b)
    for m in list(bpy.data.materials): bpy.data.materials.remove(m)

def material(nome, cor, emissao):
    m = bpy.data.materials.new(nome); m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = cor
    p.inputs["Emission Color"].default_value = cor
    p.inputs["Emission Strength"].default_value = emissao
    p.inputs["Roughness"].default_value = 0.6
    return m

def juntar(objs, nome, mat):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.object; o.name = nome
    o.data.materials.clear(); o.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return o

def exportar(o, arquivo):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, arquivo), export_format="GLB", use_selection=True, export_yup=True)
    print("EXPORTADO", arquivo, len(o.data.vertices), "vertices")

def lingua(altura, base, curva, nome="lingua", seg=10):
    """Cone achatado em S: afunila e entorta para o lado, lembra uma língua de fogo."""
    bm = bmesh.new()
    aneis = []
    for i in range(seg + 1):
        t = i / seg
        r = base * (1 - t) ** 0.8 * (1 + 0.25 * math.sin(t * 9))
        cx = curva * t * t + 0.06 * math.sin(t * 11)
        ring = [bm.verts.new((cx + math.cos(a) * r, math.sin(a) * r * 0.55, t * altura)) for a in [k / 8 * math.tau for k in range(8)]]
        aneis.append(ring)
    for i in range(seg):
        for k in range(8):
            bm.faces.new((aneis[i][k], aneis[i][(k + 1) % 8], aneis[i + 1][(k + 1) % 8], aneis[i + 1][k]))
    bmesh.ops.contextual_create(bm, geom=[v for v in aneis[0]])
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(nome, me); bpy.context.collection.objects.link(o)
    return o

# --- punho ---
limpar()
mat = material("mera_brasa", (1.0, 0.42, 0.06, 1), 3.0)
partes = []
bpy.ops.mesh.primitive_cube_add(size=1); p = bpy.context.object; p.scale = (0.55, 0.6, 0.45); p.location = (0, 0, 0)
bm = p.modifiers.new("b", "BEVEL"); bm.width = 0.12; bm.segments = 3
partes.append(p)
for i, x in enumerate([-0.2, -0.067, 0.067, 0.2]):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.095, location=(x, 0.34, 0.0)); d = bpy.context.object; d.scale = (1, 1.25, 1.05); partes.append(d)
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.12, location=(-0.3, 0.12, 0.12)); t = bpy.context.object; t.scale = (1.0, 1.4, 1.0); partes.append(t)
for o in partes:
    bpy.context.view_layer.objects.active = o
    for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
exportar(juntar(partes, "mera_punho", mat), "mera_punho.glb")

# --- língua ---
limpar()
mat = material("mera_chama", (1.0, 0.5, 0.08, 1), 2.6)
l = lingua(1.0, 0.22, 0.18); exportar(juntar([l], "mera_lingua", mat), "mera_lingua.glb")

# --- núcleo do sol: icosfera com lóbulos ---
limpar()
mat = material("mera_sol", (1.0, 0.58, 0.1, 1), 4.0)
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=1.0); s = bpy.context.object
for v in s.data.vertices:
    d = v.co.normalized(); lobo = 1 + 0.07 * math.sin(d.x * 5 + d.y * 3) * math.cos(d.z * 6 + d.x * 2)
    v.co = d * lobo
exportar(juntar([s], "mera_sol_nucleo", mat), "mera_sol_nucleo.glb")

# --- segmento do muro: base + 5 línguas ---
limpar()
mat = material("mera_muro", (1.0, 0.36, 0.05, 1), 2.8)
objs = []
for i in range(5):
    x = (i - 2) * 0.42
    o = lingua(1.2 + 0.5 * random.random(), 0.2 + 0.05 * random.random(), (random.random() - 0.5) * 0.3)
    o.location = (x, 0, 0); objs.append(o)
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0.04, 0)); b = bpy.context.object; b.scale = (2.4, 0.08, 0.4); objs.append(b)
exportar(juntar(objs, "mera_muro_segmento", mat), "mera_muro_segmento.glb")
