# Leva os modelos da Magu Magu da Unreal (FBX, ~/dev/unreal-magu-magu/Content/Modelos) para o Godot (GLB em assets/magu/modelos).
# Os modelos olham para +X no Blender; o Godot olha para -Z (Blender +Y vira Godot -Z no exportador glTF). Por isso cada GLB sai com um nó RAIZ girado +90° em Z:
# na cena do Godot, "frente" = -Z, igual ao Player. Esqueleto (SK_MonstroLava) e UV2 (brilho por vértice) são mantidos.
# Rodar: blender -b --python tools/magu/exportar_glb_magu.py -- <pasta_dos_fbx> <pasta_de_saida>
import bpy, sys, os, math
args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = os.path.expanduser(args[0]), os.path.expanduser(args[1])
os.makedirs(OUT, exist_ok=True)
MODELOS = ["SM_CabecaCao", "SM_BracoGigante", "SM_BracoLava", "SM_PunhoMeteoro", "SK_MonstroLava"]
for nome in MODELOS:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=os.path.join(SRC, nome + ".fbx"))
    objs = list(bpy.context.scene.objects)
    raiz = bpy.data.objects.new("Raiz", None)
    bpy.context.scene.collection.objects.link(raiz)
    raiz.rotation_euler = (0, 0, math.radians(90))
    for o in objs:
        if o.parent is None:
            o.parent = raiz
    bpy.ops.object.select_all(action='SELECT')
    saida = os.path.join(OUT, nome.lower().replace("sm_", "").replace("sk_", "") + ".glb")
    bpy.ops.export_scene.gltf(filepath=saida, export_format='GLB', use_selection=False, export_apply=False, export_skins=True, export_animations=False,
                              export_texcoords=True, export_normals=True, export_yup=True)
    malhas = [o for o in objs if o.type == 'MESH']
    uvs = [len(o.data.uv_layers) for o in malhas]
    print("MODELO", nome, "->", os.path.basename(saida), "malhas", len(malhas), "uv_layers", uvs, "ossos", sum(len(o.data.bones) for o in objs if o.type == 'ARMATURE'))
