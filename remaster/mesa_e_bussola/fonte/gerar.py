"""Peças voxel independentes com mosaico de tons nas faces. Unidades em metros."""
from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root.parent/'frutas_12/fonte'))
from formas import *
assert bpy.app.background
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene
s.render.engine='CYCLES'
s.cycles.samples=9
s.cycles.use_denoising=True
s.render.resolution_x=1152;s.render.resolution_y=798;s.render.resolution_percentage=100
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.world=bpy.data.worlds.new('Marfim')
s.world.color=(.76,.72,.72)
r=random.Random(77)
madeira=['9b562f','a96134','aa6436','99502a','b96f3b']
tabua=['bd753e','ce8448','b96932','ba6835','cf7a40']
escuro=['6c341a','753e21','844728','7e421f']
ferro=['585055#','474044#','68606a#','5e5454#']
aco=['978e90#','a0989b#','b6acb0#','958b8d#']
latao=['d78c21#','ecac33#','f7bc4a#','c98522#']
bronze=['996124#','8d5119#','b37529#','a46619#']
papel=['ebca98','ebcc9f','f3d4a6','ebc895']
def bloco(g,p,t,h,q=Q()):
    # Só seis faces externas, subdivididas de acordo com a dimensão do pixel.
    for j in range(3):
        for sinal in (-1,1):
            a,b=[(j+i)%3 for i in [1,2]]
            x,y,z=[t[k] for k in (a,b,j)]
            nx=max(1,round(x/pixel));ny=max(1,round(y/pixel))
            pts=[]
            for v in range(ny+1):
                for u in range(nx+1):
                    vec3=V()
                    vec3[a]=x*(u/nx-.5);vec3[b]=sinal*y*(v/ny-.5);vec3[j]=sinal*z*.5
                    pts.append(V(p)+q@vec3)
            quads=[(i,i+1,i+nx+2,i+nx+1) for v in range(ny) for u in range(nx) for i in [u+v*(nx+1)]]
            g.add(pts,quads,[r.choice(h) for f in quads] if type(h)==list else h)
    return g
def item(nome,p=O,ang=0):
    g=G()
    def b(x,y,z,w,d,h,c):bloco(g,(x,y,z),(w,d,h),c)
    def fim():
        ob=g.make(nome,col)
        ob.location=p;ob.rotation_euler.z=rad(ang)
        return ob
    return b,fim
def mesa():
    b,f=item('Estrutura • pernas e travessas')
    for k in [-1,1]:
        for j in [-1,1]:
            x,y=k*.802,j*.314
            b(x,y,.397,.157,.153,.794,madeira)
            b(x,y,.068,.176,.172,.136,escuro)
            b(x,y,.715,.184,.178,.148,escuro)
        b(k*.802,0,.291,.117,.594,.105,escuro)
    b(0,.299,.648,1.54,.131,.26,escuro)
    b(0,-.317,.698,1.62,.115,.173,escuro)
    for x in [-.428,.17]:b(x,-.066,.587,.064,.72,.295,escuro)
    f()
    for i in range(6):
        b,f=item('Tampo • tábua %d'%(i+1))
        b(0,(i-2.5)*.163,.847,1.969,.161,.131,tabua if i%2==0 else madeira)
        f()
    b,f=item('Gaveta • puxar no eixo Y',(-.131,-.443,.565))
    b(0,0,0,.548,.075,.221,madeira)
    b(0,-.044,0,.49,.028,.159,tabua)
    b(0,-.083,0,.087,.071,.088,latao)
    b(0,.31,-.091,.498,.57,.037,escuro)
    for k in [-1,1]:b(k*.233,.309,-.005,.034,.551,.167,madeira)
    b(0,.594,0,.496,.037,.168,madeira)
    f()
    b,f=item('Lanterna • alça, armação e vidro',(-.69,.223,.913))
    for k in [-1,1]:
        b(k*.101,0,.31,.036,.045,.151,ferro)
        for j in [-1,1]:b(k*.103,j*.102,.142,.038,.038,.207,ferro)
    b(0,0,.142,.201,.201,.202,['ff9427+2','ffb741+3','ffda72+3'])
    b(0,0,.026,.283,.283,.052,ferro);b(0,0,.264,.283,.283,.055,ferro)
    b(0,0,.306,.194,.189,.036,ferro);b(0,0,.395,.24,.046,.048,ferro)
    f()
    b,f=item('Serrote • dentes alternados',(-.484,-.195,.922),12)
    for k in [-1,1]:
        b(-.19,k*.075,.025,.209,.042,.05,escuro)
        b(-.19+k*.092,0,.026,.043,.13,.052,madeira)
    b(.094,.027,.016,.39,.122,.031,aco)
    for i in range(10):b(-.073+i*.038,-.046,.016,.027,.033,.031,aco)
    f()
    b,f=item('Martelo de bancada',(.302,-.219,.934),12)
    b(0,-.038,0,.048,.327,.041,tabua)
    b(0,.116,.022,.219,.074,.079,ferro)
    b(-.102,.116,.022,.044,.084,.084,aco)
    f()
    b,f=item('Esquadro • escala gravada',(.754,-.238,.924),6)
    b(0,0,0,.05,.288,.022,latao);b(-.092,-.119,0,.145,.05,.022,latao)
    for j in range(7):b(-.007,-.116+j*.038,.012,.023 if j%2==0 else .013,.009,.003,'794218')
    f()
    b,f=item('Porta-ferramentas',(.477,.233,.913))
    b(0,0,.019,.544,.232,.038,escuro)
    for k in [-1,1]:
        b(0,k*.102,.089,.544,.028,.136,madeira)
        b(k*.257,0,.089,.03,.173,.136,escuro)
    f()
    for i,name in enumerate(['Malho','Formão','Cabo de reserva']):
        b,f=item(name,(.293+i*.179,.238,.951))
        b(0,0,.128,.071,.069,.164 if i==1 else .255,tabua)
        if i==0:b(0,0,.298,.234,.094,.105,aco)
        if i==1:
            b(0,0,.179,.079,.079,.039,latao)
            b(0,0,.235,.04,.041,.098,ferro);b(0,0,.31,.076,.038,.081,aco)
        if i==2:b(0,0,.286,.071,.069,.099,madeira)
        o=f();o.rotation_euler.y=rad(i*5-2)
def bussola():
    b,f=item('Estojo • fundo de nogueira e cantos')
    b(0,0,.018,.248,.248,.036,escuro)
    for k in [-1,1]:
        b(0,k*.116,.044,.25,.018,.079,bronze)
        b(k*.116,0,.044,.018,.215,.079,bronze)
        b(0,k*.116,.084,.25,.018,.009,latao)
        b(k*.116,0,.084,.018,.215,.009,latao)
        for j in [-1,1]:b(k*.111,j*.111,.046,.036,.036,.092,latao)
    f()
    b,f=item('Argola • fecho frontal',(0,-.13,.052))
    b(0,0,.014,.034,.021,.031,latao)
    for k in [-1,1]:b(k*.026,-.014,-.016,.012,.012,.052,latao)
    b(0,-.014,-.042,.064,.012,.012,latao)
    f()
    g=G()
    for i in range(5):
        p=V((-.099+.04*i,.119,.092))
        g.line(p,p+X*.038,.013,latao[i%3],8)
    g.make('Dobradiça • cinco elos',col)
    b,f=item('Tampa • eixo local X',(0,.119,.092))
    b(0,-.119,.013,.237,.234,.022,escuro)
    for k in [-1,1]:
        b(k*.113,-.119,.013,.018,.239,.039,latao)
        b(0,-.119+k*.113,.013,.21,.018,.039,bronze)
        for j in [-1,1]:b(k*.106,-.119+j*.106,.013,.032,.031,.043,latao)
    b(0,-.235,.009,.047,.026,.036,latao)
    f().rotation_euler.x=rad(-111)
    g=G()
    for j in range(-10,11):
        w=int(sqrt(110-j*j))
        bloco(g,(0,j*.01,.051),((w*2+1)*.01,.01,.031),papel)
    for j in range(8):
        q=rot(0,0,j*45);v=q@X;d=q@Y
        p=Z*.067
        if j%2==0:
            for k in [-1,1]:
                g.add([p,p+v*.086,p+d*.014*k],[(0,1,2) if k==1 else (0,2,1)],'4e2b18' if k==1 else '92603b')
        bloco(g,p+v*.087,(.021,.008,.001),'552d16',q)
    g.make('Mostrador • rosa dos ventos',col)
    g=G()
    for k in [-1,1]:
        for j in range(8):
            bloco(g,(0,k*(.009+j*.01),0),(.031-.0034*j,.01,.009),'c01f0f' if k==1 else 'ffedd2')
    bloco(g,O,(.029,.029,.019),latao)
    ob=g.make('Agulha • eixo local Z',col);ob.location.z=.078;ob.rotation_euler.z=rad(-45)
for nome,criar,lado in [('mesa_de_trabalho',mesa,2.12),('bussola',bussola,.31)]:
    pixel=lado/39
    col=bpy.data.collections.new(nome);s.collection.children.link(col)
    criar()
    bpy.ops.object.select_all(action='DESELECT')
    for ob in col.objects:ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(root/(nome+'.glb')),export_format='GLB',use_selection=True,export_animations=False)
    def studio(n,d,p):
        ob=bpy.data.objects.new(n,d);s.collection.objects.link(ob);ob.location=V(p)*lado
        ob.rotation_euler=(V((0,0,.32))*lado-ob.location).to_track_quat('-Z','Y').to_euler()
        return ob
    cam=studio('Câmera',bpy.data.cameras.new('Objetiva'),(-1.83,-3.69,2.36) if lado>1 else (-1.87,-3.56,3.31))
    cam.data.type='ORTHO';cam.data.ortho_scale=lado*(1.32 if lado>1 else 2.54)
    if lado<1:cam.location+=cam.rotation_euler.to_quaternion()@Y*.070
    s.camera=cam
    for i,p in enumerate([(-2,-1,3),(1,1,1.7)]):
        l=bpy.data.lights.new('Difusor','AREA');l.energy=lado*lado*[129,53][i];l.shape='DISK';l.size=lado*1.7
        studio('Difusor',l,p)
    G().box((0,0,-lado*.026),(lado*18,lado*18,lado*.05),'fffdfa').make('Fundo',s.collection)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active;sp.overlay.show_overlays=False;sp.shading.color_type='MATERIAL'
            sp.region_3d.view_perspective='CAMERA';sp.region_3d.view_camera_zoom=9
    bpy.ops.object.select_all(action='DESELECT')
    s.render.filepath=str(root/(nome+'.png'))
    bpy.ops.wm.save_as_mainfile(filepath=str(root/(nome+'.blend')),compress=True)
    bpy.ops.render.render(write_still=True)
    for ob in list(s.objects):bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.collections.remove(col)
