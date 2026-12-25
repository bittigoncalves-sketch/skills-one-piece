"""Renderiza diretamente o modelo montado. Mar, céu e luzes só na prévia."""
import bpy,sys,random,math
from pathlib import Path
from mathutils import Vector
from math import radians,cos,sin
root=Path(__file__).resolve().parents[1]
# Use a montagem anterior a mar.py. Este cenário temporário já tem água própria.
# O script grava somente imagens e não salva as câmeras no arquivo da cidade.
bpy.ops.wm.open_mainfile(filepath=str(root/'shells_town.blend'))
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=4 if 'prova' in sys.argv else 10
scene.cycles.use_denoising=True
scene.cycles.max_bounces=2
scene.cycles.diffuse_bounces=1
scene.cycles.glossy_bounces=1
scene.world.color=(.73,.88,1.11)
scene.view_settings.view_transform='Standard'
scene.view_settings.exposure=.32
def obj(name,data,pos):
    o=bpy.data.objects.new(name,data)
    scene.collection.objects.link(o)
    o.location=pos
    return o
sun=obj('Sol',bpy.data.lights.new('Sol','SUN'),(40,-70,72))
sun.data.energy=2.85
sun.data.color=(1,.924,.811)
sun.data.angle=radians(6)
sun.rotation_euler=Vector((-.47,.75,-.88)).to_track_quat('-Z','Y').to_euler()
cam=obj('Lente',bpy.data.cameras.new('Lente'),(0,0,0))
cam.data.type='ORTHO'
cam.data.clip_end=3000
scene.camera=cam
# Semente da apresentação, independente da semente 153 usada na modelagem.
random.seed(132)
R=random.uniform
def mat(name,color,emit=False):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    nt=m.node_tree
    bs=nt.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*color,1)
    bs.inputs['Specular IOR Level'].default_value=.12
    if emit:
        bs.inputs['Emission Color'].default_value=(*color,1)
        bs.inputs['Emission Strength'].default_value=1
        bs.inputs['Base Color'].default_value=(0,0,0,1)
    return m
def surface(verts,faces,material):
    m=bpy.data.meshes.new('Fundo')
    m.from_pydata(verts,[],faces)
    m.materials.append(material)
    o=obj('Fundo',m,(0,0,0))
    o.visible_shadow=False
    return o
# A água é um plano com pequenas manchas horizontais coloridas. As nuvens
# formam silhuetas recortadas sobre o gradiente vertical do céu.
sea=surface([(-1600,-1600,0),(1600,-1600,0),(1100,260,0),(-1100,260,0)],[(0,1,2,3)],mat('Mar',(.008,.225,.63)))
for c in [(.019,.325,.711),(.004,.124,.352),(.088,.412,.735),(.67,.84,.91)]:
    vs,fs=[],[]
    for i in range(3400 if c[0]<.5 else 370):
        x,y=R(-252,252),R(-840,250)
        a,b=R(.46,6.41),R(.25,1.36)
        z=R(.014,.041)
        n=len(vs)
        vs.extend([(x-a,y,z),(x-a*.22,y-b,z),(x+a,y,z),(x+.5*a,y+.72*b,z)])
        fs.append((n,n+1,n+2,n+3))
    surface(vs,fs,mat('Reflexo',c))
m=mat('Céu',(.15,.56,1),True)
nt=m.node_tree
sep=nt.nodes.new('ShaderNodeSeparateXYZ')
nt.links.new(nt.nodes.new('ShaderNodeTexCoord').outputs['Generated'],sep.inputs[0])
ramp=nt.nodes.new('ShaderNodeValToRGB')
nt.links.new(sep.outputs['Z'],ramp.inputs[0])
ramp.color_ramp.elements[0].color=(.27,.65,1.16,1)
ramp.color_ramp.elements[1].color=(.011,.139,.58,1)
nt.links.new(ramp.outputs[0],nt.nodes.get('Principled BSDF').inputs['Emission Color'])
sky=surface([(-900,261,-6),(900,261,-6),(900,261,92),(-900,261,92)],[(0,1,2,3)],m)
cloud=mat('Nuvens',(1.11,1.18,1.26),True)
vs,fs=[],[]
for x,z,w in [(-114,24,45),(103,15,36),(80,46,23),(-66,60,25),(-192,37,44),(-39,24,39),(112,56,61),(-112,16,61),(183,32,52),(10,25,47),(38,14,44)]:
    for i in range(15):
        k=R(-1,1)
        u=x+k*w
        a,b=R(.13,.46)*w,R(.06,.31)*w*(1-k*k)+.5
        n=len(vs)
        vs.extend([(u-a,259,z),(u+a,259,z)]+[(u+a*cos(j*math.pi/10),259,z+b*sin(j*math.pi/10)) for j in range(1,10)])
        fs.append(tuple(range(n,n+11)))
clouds=surface(vs,fs,cloud)
# center é o alvo em metros, span a escala ortográfica, yaw e pitch são graus.
# A vista oblíqua também usa projeção ortográfica para comparar as proporções.
def shot(name,center,span,yaw,pitch,ratio=1.78):
    if name not in sys.argv and 'todas' not in sys.argv:return
    sun.rotation_euler=Vector((-.47,.75,-.88) if pitch<25 else (.4,-.64,-1.15)).to_track_quat('-Z','Y').to_euler()
    angle=radians(yaw)
    # Giro o fundo no mesmo eixo da câmera para manter a linha do horizonte estável.
    for o in (sea,sky,clouds):o.rotation_euler.z=angle
    sky.hide_render=clouds.hide_render=pitch>25
    up=radians(pitch)
    d=Vector((sin(angle)*cos(up),-cos(angle)*cos(up),sin(up)))
    cam.location=Vector(center)+d*1040
    cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=span
    scene.render.resolution_x=1080 if 'prova' in sys.argv else 2048
    scene.render.resolution_y=round(scene.render.resolution_x/ratio)
    scene.render.filepath=str(root/'previas'/(name+'.png'))
    bpy.ops.render.render(write_still=True)
shot('frente',(10,10,33),230,0,2.75)
shot('perspectiva',(7,8,33),268,-24,7)
shot('planta',(9,11,15),246,0,89.98,1.17)
shot('quartel',(0,44,61),97,19,17,1.44)
shot('casario',(-10,-27,18),53,-25,21,1.56)
shot('costas',(8,23,25),293,151,29,1.38)
