"""Câmera e cenário para inspeção. A coleção de ensaio fica fora do GLB."""
from math import sin,cos,pi,radians
cena.render.fps=30
cena.render.engine='CYCLES'
cena.cycles.samples=3
cena.cycles.max_bounces=0
cena.cycles.transparent_max_bounces=16
cena.cycles.use_denoising=False
cena.render.resolution_x=1280
cena.render.resolution_y=720
cena.render.resolution_percentage=100
cena.render.use_persistent_data=True
cena.view_settings.view_transform='Standard'
cena.world=bpy.data.worlds.new('Noite')
cena.world.color=cor('173448')[:3]
cam=bpy.data.objects.new('Câmera • Marés',bpy.data.cameras.new('Marés'))
FILMAGEM.objects.link(cam)
cena.camera=cam
cam.data.type='ORTHO'
def enquadrar(f,az,el,w,x,y,z):
    a,e=radians(az),radians(el)
    d=Vector((sin(a)*cos(e),-cos(a)*cos(e),sin(e)))
    cam.location=Vector((x,y,z))+d*18
    cam.rotation_euler=(pi/2-e,0,a)
    cam.data.ortho_scale=w
    for obj,atrib in [(cam,'location'),(cam,'rotation_euler'),(cam.data,'ortho_scale')]:
        obj.keyframe_insert(atrib,frame=f)

def acabamento():
    # A casca de contorno some na face traseira também em Cycles.
    for m in bpy.data.materials:
        if not m.node_tree:continue
        nt=m.node_tree
        N,L=nt.nodes.new,nt.links.new
        em=next((n for n in nt.nodes if n.type=='EMISSION'),None)
        if not em:continue
        vol=m.get('volume',0)
        if vol:
            d=N('ShaderNodeVectorMath')
            d.operation='DOT_PRODUCT'
            d.inputs[1].default_value=Vector((-.4,-.54,.74)).normalized()
            L(N('ShaderNodeNewGeometry').outputs['Normal'],d.inputs[0])
            mr=N('ShaderNodeMapRange')
            mr.inputs[1].default_value=-.65
            mr.inputs[2].default_value=.87
            mr.inputs[3].default_value=1-vol
            mr.inputs[4].default_value=1+vol*.22
            L(d.outputs['Value'],mr.inputs[0])
            L(mr.outputs[0],em.inputs[1])
        if m==TRACO or 'alpha' in m:
            ms=N('ShaderNodeMixShader')
            L(em.outputs[0],ms.inputs[1])
            L(N('ShaderNodeBsdfTransparent').outputs[0],ms.inputs[2])
            if m==TRACO:L(N('ShaderNodeNewGeometry').outputs['Backfacing'],ms.inputs[0])
            else:ms.inputs[0].default_value=1-m['alpha']
            L(ms.outputs[0],next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
