"""Renderiza quadros de animacoes reais dos prototipos GLB em /tmp."""
import bpy
import math
from mathutils import Vector

bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
sc=bpy.context.scene
for tag,x in [('vermelho',-1.1),('azul',1.1)]:
    bpy.ops.import_scene.gltf(filepath='/tmp/pirata_'+tag+'_animado.glb')
    root=next(o for o in bpy.context.selected_objects if o.parent is None)
    root.location.x=x

world=bpy.data.worlds.new('Fundo'); world.use_nodes=True
next(n for n in world.node_tree.nodes if n.type=='BACKGROUND').inputs['Color'].default_value=(.65,.65,.65,1)
sc.world=world
cam=bpy.data.cameras.new('Camera'); obj=bpy.data.objects.new('Camera',cam); sc.collection.objects.link(obj)
obj.location=(3.5,-9,2.9); obj.rotation_euler=(Vector((0,0,1.1))-obj.location).to_track_quat('-Z','Y').to_euler()
cam.type='ORTHO'; cam.ortho_scale=4.8; sc.camera=obj
for name,loc,power,size in [('Chave',(-3,-4,5),180,5),('Preenchimento',(4,-3,3),90,4)]:
    data=bpy.data.lights.new(name,'AREA'); data.energy=power; data.size=size
    light=bpy.data.objects.new(name,data); sc.collection.objects.link(light); light.location=loc
    light.rotation_euler=(Vector((0,0,1.1))-light.location).to_track_quat('-Z','Y').to_euler()
sc.render.engine='CYCLES'; sc.cycles.samples=24
sc.render.resolution_x=1200; sc.render.resolution_y=700; sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG'; sc.view_settings.view_transform='Standard'

for clip,frame in [('idle_loop',8),('walk_loop',0),('walk_loop',12),('walk_loop',24),('punch_right',6)]:
    for ob in sc.objects:
        if ob.animation_data:
            ob.animation_data.action=None
            for track in ob.animation_data.nla_tracks: track.mute=track.name != clip
    sc.frame_set(frame)
    sc.render.filepath='/home/gabriel-bitti/dev/skills-one-piece/art_src/blender/piratas_referencia/anim_%s_%02d.png' % (clip,frame)
    bpy.ops.render.render(write_still=True)
    print('AVALIAR',clip,frame)
