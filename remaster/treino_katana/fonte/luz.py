"""O halo é calculado a partir da emissão visível na prévia de materiais."""
s.render.engine='BLENDER_EEVEE'
s.view_settings.view_transform='Standard'
s.eevee.taa_samples=8
g=bpy.data.node_groups.new('Katana • Luz no corte','CompositorNodeTree')
s.compositing_node_group=g
g.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
entrada=g.nodes.new('CompositorNodeRLayers')
saida=g.nodes.new('NodeGroupOutput')
saida.location=(530,0)
luz=g.nodes.new('CompositorNodeGlare')
luz.location=(245,0)
luz.inputs['Type'].default_value='Fog Glow'
luz.inputs['Quality'].default_value='Medium'
for chave,valor in [('Threshold',.92),('Strength',3.7),('Size',.68),('Saturation',1.08)]:
    luz.inputs[chave].default_value=valor
g.links.new(entrada.outputs['Image'],luz.inputs['Image'])
g.links.new(luz.outputs['Image'],saida.inputs['Image'])
luz.inputs['Tint'].default_value=(.035,.6,1,1)
def ilumina(nome,cor,forca,local):
    d=bpy.data.lights.new(nome,'SUN')
    d.energy=forca;d.color=cor;d.angle=.23
    o=bpy.data.objects.new(nome,d)
    s.collection.objects.link(o)
    o.location=local
    o.rotation_euler=(V((0,-1,0))-o.location).to_track_quat('-Z','Y').to_euler()
    d.use_shadow=forca>=2
ilumina('Luz principal',(1,.91,.84),2.85,(-4,-6,6))
ilumina('Recorte',(.23,.59,1),1.64,(3,3,3))
s.world=bpy.data.worlds.new('Noite no dojo')
s.world.color=(.015,.029,.061)
cube('Fundo do dojo',material('Azul da noite','0e1f32'),(0,0,-.19),(48,48,.14))
