"""Pranchas ortográficas para identificar as peças pelo nome do arquivo."""
import bpy, math, sys
from pathlib import Path
from mathutils import Vector,Quaternion
root=Path(__file__).resolve().parents[1]
assert bpy.app.background
# A ordem é de leitura por linha, da esquerda para a direita. As três pranchas
# cobrem os 34 modelos e usam os mesmos nomes de arquivo da pasta pecas.
groups={
'casas_e_arvores': ['casa_marfim','casa_lima','casa_rosa','casa_menta','casa_ocre','casa_perola','sobrado_celeste','sobrado_palha','casa_do_cais','arvore_turquesa','arvore_esmeralda','arvore_azul'],
'fortaleza_e_costa':['torre_principal','torre_leste','quartel','guarita','muralha','bastiao','portal','batel','mastro_costeiro','arbusto','rochedo','escada_reta'],
'terreno_e_escadas':['patamar_%02d'%j for j in range(8)]+['escada_oeste','escada_leste']}
def create(tag,data,location):
    obj=bpy.data.objects.new(tag,data)
    scene.collection.objects.link(obj)
    obj.location=location
    return obj
for group,names in groups.items():
    if "--" in sys.argv and group not in sys.argv and "todas" not in sys.argv:continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.cycles.samples=6
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=2
    scene.view_settings.view_transform='Standard'
    scene.world=bpy.data.worlds.new('Estúdio')
    scene.world.color=(.76,.85,.94)
    sun=create('Luz',bpy.data.lights.new('Luz','SUN'),(0,0,50))
    sun.data.energy=3.14
    sun.data.angle=.16
    sun.rotation_euler=Vector((-.46,.44,-1)).to_track_quat('-Z','Y').to_euler()
    cam=create('Câmera',bpy.data.cameras.new('Lente'),(0,0,140))
    cam.data.type='ORTHO'
    scene.camera=cam
    cols=2 if group.startswith('terreno') else 3
    if cols==2:
        luz=create("Luz do terreno",bpy.data.lights.new("Luz do terreno","SUN"),(0,0,40))
        luz.data.energy=2.47
        luz.rotation_euler=Vector((.27,-.93,-.25)).to_track_quat("-Z","Y").to_euler()
    step=19.5 if cols==2 else 13
    rows=len(names)//cols
    cam.data.ortho_scale=max(39,rows*10.7)
    scene.render.resolution_x=1560
    scene.render.resolution_y=rows*428
    color=bpy.data.materials.new('Legenda')
    color.diffuse_color=(.012,.049,.082,1)
    for i,name in enumerate(names):
        x=(i%cols-(cols-1)/2)*step
        y=((rows-1)/2-i//cols)*10.7
        # Carrego as peças como cópias temporárias para girar e dimensionar cada uma
        # sem editar a fonte. Desligar sombras no terreno evita escurecer a fileira seguinte.
        with bpy.data.libraries.load(str(root/'pecas'/(name+'.blend')),link=False) as (src,dest):
            dest.objects=src.objects
        for obj in dest.objects:
            scene.collection.objects.link(obj)
            if cols==2:obj.visible_shadow=False
        origin=next(o for o in dest.objects if not o.parent)
        # A câmera está fixa. Enquadramento calculado de forma independente por modelo.
        pitch=27 if cols==3 else 25
        origin.rotation_euler=Vector((.52,1,-math.tan(math.radians(pitch)))).to_track_quat('-Z','Y').inverted().to_euler()
        bpy.context.view_layer.update()
        pts=[o.matrix_world@v.co for o in dest.objects if o.type=='MESH' for v in o.data.vertices]
        # A caixa projetada determina a escala e a centralização dentro da célula.
        # Para comparar tamanhos reais, consultar ../INVENTARIO.md.
        ax,ay,az=zip(*pts)
        s=min((step-1)/(max(ax)-min(ax)),8/(max(ay)-min(ay)))
        origin.scale=(s,)*3
        origin.location=(x-(min(ax)+max(ax))*.5*s,y+.69-(min(ay)+max(ay))*.5*s,0)
        txt=bpy.data.curves.new(name,'FONT')
        txt.body=name
        txt.align_x='CENTER'
        txt.align_y='CENTER'
        txt.size=.78
        txt.materials.append(color)
        create(name,txt,(x,y-4.17,16))
    scene.render.filepath=str(root/'previas'/(group+'.png'))
    bpy.ops.render.render(write_still=True)
