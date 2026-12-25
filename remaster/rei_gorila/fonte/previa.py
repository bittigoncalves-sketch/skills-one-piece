import bpy,sys,math
from pathlib import Path
from math import radians as rad
from mathutils import Vector as V
out=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.open_mainfile(filepath=str(out/"rei_gorila.blend"))
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=2 if 'video' in args else 5
sc.cycles.max_bounces=2
sc.cycles.use_denoising=True
sc.render.resolution_percentage=100
sc.render.resolution_x,sc.render.resolution_y=(864,486) if 'video' in args else (1152,648)
sc.render.image_settings.file_format='PNG'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.view_settings.exposure=-.98
sc.world=bpy.data.worlds.new('Horizonte')
sc.world.use_nodes=True
bg=sc.world.node_tree.nodes.get('Background')
bg.inputs[0].default_value=(.60,.66,.88,1)
bg.inputs[1].default_value=.54
def light(pos,power,size,tint):
    bpy.ops.object.light_add(type='AREA',location=pos)
    ob=bpy.context.object
    ob.data.energy=power
    ob.data.shape='DISK'
    ob.data.size=size
    ob.data.color=tint
    ob.rotation_euler=(V((0,0,2))-ob.location).to_track_quat('-Z','Y').to_euler()
light((5,-6,11),1480,5,(1,.80,.59))
light((0,5,9),2450,4,(1,.76,.44))
light((-5,-6,5),690,6,(.66,.70,1))
bpy.ops.mesh.primitive_plane_add(size=500)
floor=bpy.context.object
m=bpy.data.materials.new('Areia')
m.use_nodes=True
m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.215,.17,.17,1)
floor.data.materials.append(m)
bpy.ops.object.camera_add()
sc.camera=cam=bpy.context.object
cam.data.type='ORTHO'
def frame(a,pitch,width,mid):
    cam.rotation_euler=(rad(90-pitch),0,rad(a))
    cam.data.ortho_scale=width
    cam.location=V(mid)+cam.rotation_euler.to_matrix()@V((0,0,35))
def capture(file):
    sc.render.filepath=str(file)
    bpy.ops.render.render(write_still=True)
sc.render.use_persistent_data=True
for angle,file in [(65,'perspectiva'),(90,'frente'),(7,'perfil'),(-116,'costas')]:
    frame(angle,8,10.55,(.46,0,2.39))
    capture(out/(file+'.png'))
