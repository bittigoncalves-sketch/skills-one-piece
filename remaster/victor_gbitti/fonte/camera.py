"""Movimento de câmera, cortes, som incorporado e roteiro no editor."""
def palco(n,data):
    ob=bpy.data.objects.new(n,data);stage.objects.link(ob);return ob
cam=palco('Duelo • câmera',bpy.data.cameras.new('Lente'))
s.camera=cam
cam.data.lens=39;cam.data.sensor_width=36
for f,quem,n in partes:s.timeline_markers.new(quem+' • '+n,frame=f)
# Primeiro e último centro do plano, deslocamento e distância. Cortes preservam o eixo de luta.
planos=[
 (-74,(0,0,0),(0,0,0),(-2,-12,1.2),(-.5,-5,.44)),
 (-47,O,O,(1.77,-3.39,.29),(.22,-3.8,.4)),
 (-19,O,O,(-1.09,-4.42,-.17),(.39,-4.76,.49)),
 (0,O,O,(1.92,-4.28,.44),(-1.33,-4.76,.63)),
 (26,O,O,(-1,-6.99,2.8),(1.55,-5.4,.2)),
 (42,O,O,(-.6,-4.11,.44),(.46,-5.91,.38)),
 (53,O,O,(1.13,-5.3,1.6),(-2.06,-7.08,2.39)),
 (76,(-2,0,1.13),(-1.87,0,1.54),(3.87,-3.6,.91),(4.1,-5.14,.21)),
 (118,(-.43,0,1),(0,0,.92),(-.9,-6.44,1.2),(-.27,-7.9,.43)),
 (149,(2.74,0,.87),(3.13,0,1),(-2.5,-3.1,.45),(-1.8,-3.71,.15)),
 (166,O,O,(4.68,-2.18,.69),(4.11,-1.82,.46)),
 (188,O,O,(-1.13,-7.56,2.13),(-1.3,-8.05,2.27)),
 (204,O,O,(2.59,-8.86,3.32),(.3,-13.47,4.39)),
 (218,O,O,(4.16,-6.71,.83),(5.93,-5.91,.83)),
 (229,O,O,(3.98,-4.38,.1),(3.77,-5.77,1.39)),
 (237,O,O,(1.25,-14.05,6.7),(-.51,-10.71,3.72)),
 (256,(0,0,1),(0,0,1.42),(1,-8.83,4),(-.5,-5.8,9.71)),
 (307,(2.14,0,1),(1.84,0,1),(-2.77,-2.58,.1),(-1.8,-3.6,.49)),
 (337,(0,0,1),(-.5,0,.83),(1.43,-7.45,1.33),(-1,-8.24,1.12)),
 (391,(-.62,0,1.22),(-.5,0,1.31),(-1.4,-9.47,1.69),(2,-9.55,.5)),
 (421,(1.56,0,1.06),(1.62,0,1.07),(-.88,-3.32,.28),(1.11,-3.65,.18)),
 (440,(1.68,0,1.12),(1.68,0,1.12),(-1.82,-2.13,.18),(-1.64,-2.29,.087)),
 (467,(1.68,0,1.09),(1.68,0,1.07),(.91,-3.27,.43),(1.36,-3.74,.17)),
 (493,(1.75,0,1.13),(1.77,0,1.13),(-1.46,-2.06,.025),(-1.08,-2.12,.038)),
 (504,O,O,(-2.04,-7.47,.39),(-1.2,-9.41,2)),
 (517,O,O,(-4.31,-3.63,.49),(-4.27,-4.98,1.37)),
 (529,O,O,(-1.82,-6.33,.85),(-1.66,-5.62,.31)),
 (550,(3.94,0,1.71),(2.41,0,3.16),(-3.86,-5.66,-.5),(-4.01,-10.86,-1.84)),
 (566,(.03,0,2.58),(-.39,0,2.31),(-1,-15.77,10.31),(1.51,-16.84,5.17)),
 (588,(-3.55,1.32,1.52),(-4,.71,1.4),(2.72,-6.69,1.54),(2.99,-6.37,-.19)),
 (608,(-1.4,.79,1.92),(-.21,0,1.11),(2.41,-14.25,4.11),(-.78,-13.46,5.22)),
 (637,(3.3,0,.5),(3.3,0,1.07),(-1.37,-8.7,8.44),(-3.36,-9.55,1.62)),
 (665,(3.29,0,1.02),(3.25,0,1.07),(-3,-3.73,.56),(-3.44,-2.4,-.13)),
 (689,O,O,(-1.37,-6.15,1.31),(1.33,-4.43,.21)),
 (710,O,O,(-1.47,-4.52,.16),(-1.1,-6.6,.98)),
 (733,(-1.24,0,1),(-1.31,0,.99),(2,-2.97,.6),(1.51,-3.48,.01)),
 (777,(1.02,0,.93),(2.69,.12,1),(-1.88,-8.41,1.45),(-.87,-12.3,1.21)),
 (821,(6.98,0,1),(7.14,0,1),(-2.8,-4.21,.23),(-2.02,-4.34,.8)),
 (841,(1.91,0,1.77),(1.91,0,1.63),(1.9,-17.92,5.7),(-2.16,-16.93,1.84)),
 (883,(2.34,0,1),(2.78,0,.88),(-1.11,-9.65,3.6),(1.1,-7.72,1.77)),
 (922,(3.27,0,1),(4.01,0,1),(-1.65,-5.27,.42),(.84,-4.98,.28)),
 (956,(3.48,0,.87),(.62,0,.62),(1.36,-8.4,1.6),(-1,-8.86,3.58)),
 (991,(.35,0,.82),(.34,0,.85),(2,-11.24,6.66),(-2,-10.3,3.48)),
 (1027,(-1.93,0,1.08),(-1.85,0,1.2),(2.46,-3,.31),(2.59,-2.51,.08)),
 (1051,(2.53,0,.96),(2.37,0,1.07),(-1.66,-5.6,1.29),(1.44,-5.67,.6)),
 (1094,(.22,0,1.31),(.27,0,1.21),(-1.5,-8.61,2.5),(1.27,-9.62,1.94)),
 (1142,(.25,0,.84),(.25,0,.17),(0,-9.02,1.06),(0,-6.2,8.99))]
lentes={}
for j,(a,c,d,x,y) in enumerate(planos):
    b=planos[j+1][0]-1 if j<len(planos)-1 else 1200
    for t in range(a,b+1):
        k=u(t,a,b)
        aim=V(c).lerp(V(d),k)
        if a<=53 or a in [188,204,237,689,710]:
            aim=(curso(0,t)+curso(1,t))*.5+Z*(1 if a<218 else 1.26)
        if a==166:aim=alvo(0,t,1.03)
        if a in [218,229,504,517,529]:aim=poses[0][t]['centro']
        if a==504:aim.x-=.76
        if a==841:aim.x=1.75
        if a==307:aim.x=curso(0,t).x-.25
        if a==166:aim.y-=.02
        delta=V(x).lerp(V(y),k)
        hit=sum(math.exp(-.63*(t-z)) for z in fortes if 0<=t-z<8)
        hit+=sum(.36*math.exp(-.6*(t-z)) for z in socos if 0<=t-z<4)
        tremor=P(.052*sin(t*4),.088*cos(t),.062*sin(t*1.97))*hit
        roll=2.4*hit+2.07*sin(t*.09)*(t<1164)
        if a in [204,218,237,504,529]:roll+=5*cos(t*.18)
        lentes[t]=(aim,delta,tremor,roll,j,k)
# Mudanças de lado apenas nos cortes. Cada setor tem outra altura e paralaxe.
def enquadrar(t,ato):
    aim,d,tr,banco,j,k=lentes[t]
    if ato==1:
        d=rot(0,0,154+33*k)@d
        if 218<=t<237 or 517<=t<541:d.x=-abs(d.x) if t>500 else abs(d.x)
        d.z+=.47*sin(j*.91)
        if 421<=t<504:d.z=.16
        banco=-banco-3.6
    if ato==2:
        angulo=28*sin(j*1.17)+22*(k-.5)
        d=rot(0,0,angulo)@d
        if j%3==1 and t<500:d.z+=.47
        if 218<=t<237 or 517<=t<541:d.x=-abs(d.x) if t>500 else abs(d.x)
        if t>=1142:d.z+=.42
        banco+=3.15*cos(1.47*j)*(t<1142)
    if ato==1 and 166<=t<188:d=P(4.17,2.12,.31)
    if ato==1 and 421<=t<504:d=rot(0,0,-18)@P(-1.73,3.16,.65)
    if ato==1 and 76<=t<118:d=P(3.95,4.57,1.06)
    if ato==2 and 166<=t<188:d=P(3.72,-.66,.13)
    if ato==2 and 777<=t<821:d=P(2.11,-12.7,3.71)
    if t<=-47 or 237<=t<256 or 956<=t<991:d*=1.21
    if 504<=t<517:d.z+=.61
    if 689<=t<711:d*=1.09
    # Conservar o alvo do plano, mesmo ao lado da parede.
    origem_local,sinal=palco_local(t,ato)
    pos=aim+d+tr
    olho=P(origem_local.x+sinal*pos.x,origem_local.y+sinal*pos.y,max(.38,pos.z))
    foco=P(origem_local.x+sinal*aim.x,origem_local.y+sinal*aim.y,aim.z)
    largura=(olho-foco).length
    olho.x=max(-10.42,min(10.42,olho.x))
    olho.y=max(-55.45,min(7.51,olho.y))
    horizontal=(olho-foco).xy.length
    if (olho-foco).length<largura*.93:
        olho.z=foco.z+sqrt(max(0,(largura*.97)**2-horizontal**2))
    return olho,(foco-olho).to_track_quat('-Z','Y')@rot(0,0,banco)
for t in range(INICIO,1201):chave(cam,t,*enquadrar(t,0))
for i in range(3):
    light=bpy.data.lights.new('Luz','SUN');light.energy=[2.3,2.6,1.1][i]
    light.color=[(.88,.81,1),(1,.32,.09),(.45,.60,1)][i]
    ob=palco('Luz',light);ob.rotation_euler=rot(*[(42,-29,-32),(-69,16,39),(35,52,41)][i]).to_euler()
s.world=bpy.data.worlds.new('Arena');s.world.color=(.11,.168,.285)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active;sp.overlay.show_overlays=False
        sp.shading.type='SOLID';sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True;sp.shading.cavity_type='WORLD'
        sp.region_3d.view_perspective='CAMERA';sp.region_3d.view_camera_zoom=11
s.sync_mode='FRAME_DROP'
montar(src/'ritmo.py')
tt=finalizar_tempo()
# A câmera tem cortes próprios e acompanha cada nova tomada.
cam.animation_data_clear()
for f,ttt in enumerate(tt,1):
    ato=trecho(f)[4]
    t=round(ttt)
    pos,q=enquadrar(t,ato)
    chave(cam,f,pos,q)
for fc in cam.animation_data.action.layers[0].strips[0].channelbag(cam.animation_data.action_slot).fcurves:
    for ponto in fc.keyframe_points:ponto.interpolation='LINEAR'
bpy.data.texts.new('Roteiro completo').write((out/'ROTEIRO.md').read_text())
if (out/'duelo.wav').exists() and (out/'duelo.wav').stat().st_size>16000000:
    ed=s.sequence_editor_create()
    faixa=ed.strips.new_sound('O último segundo',str(out/'duelo.wav'),1,1)
    faixa.sound.pack()
s.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'duelo.blend'),compress=True)
print('GRAVADO',len(s.objects),flush=True)
