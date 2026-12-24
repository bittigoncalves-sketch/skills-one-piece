"""Uniforme de Doll, capa de dois segmentos, insígnia e letras de malha."""
preto='201d25'
parte('Quadril','Torso')
forma(calca,(308,0,0,107,55),(334,0,0,118,65),(362,0,0,103,62))
caixa('58362c',0,0,359,115,71,17)
for k,suf in lados:caixa(preto,k*35,-36,358,10,6,20)
parte('Fivela • caveira','Torso')
caixa(prata,0,-39,361,28,6,19,b=.2)
for k in [-1,1]:
    caixa(tinta,k*6,-43,361,7,3,7)
    caixa(prata,k*6,-39,350,4,6,8)
caixa(prata,0,-39,350,4,6,8)
parte('Cintura','SpineLower')
forma(preto,(365,0,0,101,57),(386,0,0,75,51),(422,0,0,79,57),(441,0,0,102,71))
parte('Blusa','Chest')
forma(pele,(453,0,0,88,58),(492,0,0,77,57))
forma('231f28',(422,0,-3,79,64),(434,0,-8,99,81),(450,0,-8,100,82),(469,0,-2,90,68))
for k,_ in lados:
    viga(preto,(k*23,-24,457),(k*41,-15,489),14,20)
parte('Gargantilha','Neck')
caixa('19171d',0,0,502,48,43,15)
for x in [-15,0,15]:caixa(prata,x,-22,502,7,4,7,rot(0,45))
for k,suf in lados:
    parte('Ombreira'+suf,'Chest')
    caixa('eceaf3',k*64,1,482,50,68,21)
    caixa(ouro,k*76,-14,489,40,49,12)
    for j in range(3):
        viga(ouro,(k*(61+j*13),-36,485),(k*(64+j*16),-40,460-j*2),12,8)
    viga('f1eff8',(k*40,-16,479),(k*48,-6,508),18,34)
    caixa('e7e5f1',k*51,5,504,46,62,15)
parte('Sobretudo • forro','Capa','05 • Justiça')
forma('b7aec9',(140,0,83,280,16),(260,0,64,245,17),(350,0,50,202,16),(483,0,34,148,17))
parte('Sobretudo • costas','Capa','05 • Justiça')
forma('f5f3fd',(141,0,91,282,12),(260,0,72,244,12),(350,0,58,202,12),(483,0,42,150,12))
caixa('e5e3ef',0,93,151,284,15,19)
caixa('edeaf6',0,32,498,142,35,23)
for k,suf in lados:
    parte('Aba'+suf,'Capa','05 • Justiça')
    forma('edeaf5',(137,133*k,59,32,68),(261,111*k,45,33,61),(380,89*k,32,35,46),(484,67*k,13,39,45))
    for j in range(3):
        caixa(ouro,k*(104+10*j),13+5*j,299-42*j,10,8,11,rot(0,-10*k))
    parte('Manga vazia'+suf,'Capa','05 • Justiça')
    viga('eeedf6',(k*67,20,472),(k*123,43,286),45,48)
    viga('dcdbe6',(k*118,41,306),(k*125,44,279),52,53)
    caixa(ouro,k*132,16,296,11,6,10)
# Emblema alinhado à inclinação do tecido. O texto é convertido em triângulos.
azul='192747'
parte('Insígnia • Marinha','Capa','05 • Justiça')
def costa(x,z):return V((-x,49.5+(483-z)*.128,z))
for k,_ in lados:
    pts=[costa(k*(22+22*cos(a)),451+19*sin(a)) for a in np.linspace(0,pi,21)]
    g.tube(pts,[.4+2.7*sin(a)**.45 for a in np.linspace(0,pi,21)],azul,6)
viga(azul,costa(-12,452),costa(12,452),2,2)
def texto(txt,z,w,h,f):
    cv=bpy.data.curves.new(txt,'FONT')
    cv.font=bpy.data.fonts.load(f)
    cv.body=txt;cv.extrude=.003;cv.resolution_u=4
    obj=bpy.data.objects.new(txt,cv);s.collection.objects.link(obj)
    bpy.context.view_layer.update()
    me=obj.to_mesh()
    pts=np.array([v.co[:] for v in me.vertices])
    assert len(pts)>0
    pts=(pts-pts.min(0))/np.maximum(np.ptp(pts,axis=0),1e-6)-.5
    g.add([costa(x*w,z+y*h)+Y*(d*.75+1.4) for x,y,d in pts],[tuple(t.vertices) for t in me.loop_triangles],azul)
    obj.to_mesh_clear()
    bpy.data.objects.remove(obj,do_unlink=True)
texto('MARINE',432,91,18,'/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf')
for j,ch in enumerate('正義'):texto(ch,395-j*64,62,54,'/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc')
# Costura dupla no sobretudo e ferragens com acabamento de latão.
parte('Sobretudo • debrum','Capa','05 • Justiça')
for k,_ in lados:
    viga('c9c7dd',(k*66,52,476),(k*129,96,150),4,3)
    viga('dbaf56',(k*65,52,476),(k*126,98,149),1.6,2)
    parte('Ombreira'+_,'Chest')
    caixa(luz,k*76,-14,495,37,45,2)
    for j in range(3):caixa(latao,k*(64+j*16),-45,463-j*2,9,2,3)
    parte('Sobretudo • debrum','Capa','05 • Justiça')
caixa('c8c9e2',0,102,147,278,3,3)
