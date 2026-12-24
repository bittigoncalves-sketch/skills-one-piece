# Fundo com gradiente radial e linhas náuticas.
def plano(n,larg,h,m):
    return malha_obj(n,[(-larg,-larg,h),(larg,-larg,h),(larg,larg,h),(-larg,larg,h)],[(0,1,2,3)],FILMAGEM,[m],suave=False)
piso=pigmento('Plataforma','1d4054')
nt=piso.node_tree
d=nt.nodes.new('ShaderNodeVectorMath')
d.operation='DISTANCE'
d.inputs[1].default_value=(0,-2,0)
nt.links.new(nt.nodes.new('ShaderNodeNewGeometry').outputs['Position'],d.inputs[0])
m=nt.nodes.new('ShaderNodeMath');m.operation='MULTIPLY';m.inputs[1].default_value=.097
nt.links.new(d.outputs['Value'],m.inputs[0])
r=nt.nodes.new('ShaderNodeValToRGB')
r.color_ramp.elements[0].color=cor('35596c')
r.color_ramp.elements[1].color=cor('071628')
nt.links.new(m.outputs[0],r.inputs[0])
nt.links.new(r.outputs[0],next(n for n in nt.nodes if n.type=='EMISSION').inputs[0])
plano('Convés',105,-.012,piso)
pal.extend([pigmento('Linha','38596a'),pigmento('Limite','587985'),pigmento('Sombra','07152a',alpha=.58)])
a=Forma()
for j in (1.85,1.92,3.94,4.14,5.49):
    a.aro((0,-2,0),j,.005,9,n=160)
for j in range(128):
    t=j*tau/128
    a.tubo([arco(4.14,t)+Q((0,-2,0)),arco(3.95 if j%4==0 else 4.06,t)+Q((0,-2,0))],.007,10,4)
obj('Bússola de ensaio',a.malha('Bússola'),col=FILMAGEM)
for p in [cap.raiz,boneco]:
    a=Forma()
    a.bola(O,(.63,.36,.008),11)
    o=obj('Sombra • '+p.name,a.malha('Sombra'),col=FILMAGEM)
    con=o.constraints.new('COPY_LOCATION')
    con.target=p
    con.use_z=False
    o.location.z=.002
