import bpy, sys
ent, sai, n = sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=ent)
o=next(o for o in bpy.context.scene.objects if o.type=='MESH')
bpy.context.view_layer.objects.active=o; o.select_set(True)
m=o.modifiers.new('s','SMOOTH'); m.iterations=2; m.factor=.4; bpy.ops.object.modifier_apply(modifier='s')
m=o.modifiers.new('d','DECIMATE'); m.ratio=min(1,int(n)/len(o.data.polygons)); bpy.ops.object.modifier_apply(modifier='d')
bpy.ops.export_scene.gltf(filepath=sai, export_materials='NONE')
