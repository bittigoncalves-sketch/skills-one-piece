import bpy
from mathutils import Vector
s=bpy.context.scene
s.frame_set(760)
bpy.context.view_layer.update()
f=bpy.data.objects['Seiryu - origem da forma completa']
r=bpy.data.objects['Jogador - Seiryu']
for o in f.children:
    if not o.name.startswith(('LeftArm','RightArm')):
        continue
    vs=[]
    def coletar(n):
        if n.type=='MESH':
            vs.extend(o.matrix_world.inverted() @ n.matrix_world @ v.co for v in n.data.vertices)
        for c in n.children:
            coletar(c)
    coletar(o)
    if not vs:
        print(o.name, 'sem malha')
        continue
    print(o.name,'pivo',tuple(round(x,3) for x in o.matrix_world.translation),
          'limites',tuple(round(min(v[i] for v in vs),3) for i in range(3)),
          tuple(round(max(v[i] for v in vs),3) for i in range(3)))
for n in ['Weapon_L','Weapon_R']:
    print(n,tuple(round(x,3) for x in (r.matrix_world @ r.pose.bones[n].head)))
