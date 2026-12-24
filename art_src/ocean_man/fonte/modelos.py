"""Extrai as duas figuras em repouso, com pivôs e escala originais de combate.
Gera também as quatro vistas de cada uma em um cenário neutro."""
import sys,bpy
from pathlib import Path
src=Path(__file__).resolve().parent
for modulo in ['dupla','estudio']:
    arq=src/(modulo+'.py')
    exec(compile(arq.read_text(),str(arq),'exec'))
bpy.context.preferences.filepaths.save_version=0
destino=RAIZ/'modelos'
destino.mkdir(exist_ok=True)
pirata='pirata' in sys.argv
nome='capitao' if pirata else 'stand'
ativo=HEROI if pirata else GUARDIAO
inativo=GUARDIAO if pirata else HEROI
b=capitao if pirata else g
for o in list(inativo.objects):
    bpy.data.objects.remove(o,do_unlink=True)
for co in (inativo,EFEITOS):
    bpy.data.collections.remove(co)
if pirata:
    for o in [MAO_APONTA,MAO_ABERTA]:
        o.data.transform(Matrix.Translation(o.location))
        o.location=(0,0,0)
        o.scale=(.0001,)*3
else:
    b.raiz.scale=(ESCALA_STAND,)*3
bpy.context.view_layer.update()
b.raiz.location.z=.004-min((o.matrix_world@v.co).z for o,j in b.pecas if 'bota_' in o.name for v in o.data.vertices)
bpy.context.view_layer.update()
if not pirata:
    correntes_do_corpo(1)
    for o in ativo.objects:o.animation_data_clear()
bpy.context.view_layer.update()
altura=max((o.matrix_world@v.co).z for o,j in b.pecas for v in o.data.vertices)
print(nome,'altura',altura,flush=True)
bpy.ops.object.select_all(action='DESELECT')
for o in ativo.objects:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(destino/(nome+'.glb')),export_format='GLB',use_selection=True,
    export_apply=True,export_all_influences=True,export_animations=False,export_current_frame=True)
bpy.ops.object.select_all(action='DESELECT')
cena.render.resolution_x=648
cena.render.resolution_y=1152
cena.cycles.samples=10
cena.world.use_nodes=True
cena.world.node_tree.nodes.get('Background').inputs[0].default_value=cor('152939')
acabamento()
for m in bpy.data.materials:
    if not m.node_tree:continue
    for node in m.node_tree.nodes:
        if node.type=='TEX_IMAGE':m.node_tree.nodes.active=node
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        a=area.spaces.active
        a.overlay.show_overlays=False
        a.region_3d.view_perspective='CAMERA'
        a.shading.type='SOLID'
        a.shading.color_type='TEXTURE'
        a.shading.light='FLAT'
        a.shading.show_backface_culling=True
for j,az in enumerate([0,-90,90,180]):
    enquadrar(1,az,0,altura*1.115,0,0,altura*.5)
    cena.frame_set(1)
    if j==0:
        bpy.ops.wm.save_as_mainfile(filepath=str(destino/(nome+'.blend')),compress=True)
    cena.render.filepath=str(RAIZ/'previas'/f'{nome}_{j}.png')
    bpy.ops.render.render(write_still=True)
