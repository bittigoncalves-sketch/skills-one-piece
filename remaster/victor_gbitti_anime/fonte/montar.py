"""Duelo no cenário da Mochi. As duas armaduras de animação vêm do personagem base."""
import os,sys
from pathlib import Path
src=Path(__file__).resolve().parent
out=src.parent
base=out.parent
mochi=base/'0.1/mochi_mochi/novo_kit'
sys.path[:0]=[str(src),str(base/'frutas_12/fonte')]
from corpo import *
from plano import *
assert bpy.app.background
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene
s.name='O último segundo'
s.render.fps=30
s.frame_start=1;s.frame_end=TOTAL
s.render.resolution_x=1280;s.render.resolution_y=720;s.render.resolution_percentage=100
s.view_settings.view_transform='Standard'
def col(n):
    c=bpy.data.collections.new(n);s.collection.children.link(c);return c
stage=col('00 • Pátio da Dough')
dupla=[col('01 • Victor'),col('02 • Gbitti')]
magia=col('03 • Energia')
tempo=col('04 • Tempo e ecos')
def montar(p):exec(compile(p.read_text(),str(p),'exec'),globals())
# Reaproveitar as mesmas duas construções de cenário da edição de cinema.
pecas=(mochi/'fonte/pecas.py').read_text()
exec(pecas[pecas.index('def cube'):pecas.index('def molde')])
montar(mochi/'fonte/arena.py')
sala_fonte=(mochi/'cinema/filmar.py').read_text()
exec(sala_fonte[sala_fonte.index('def sala'):sala_fonte.index('cortes=')].replace(',s.collection)',',stage)'))
def chave(o,t,p=None,q=None,k=None):
    if p is not None:o.location=p;o.keyframe_insert('location',frame=t)
    if q is not None:
        o.rotation_mode='QUATERNION'
        if o.rotation_quaternion.dot(q)<0:q=-q
        o.rotation_quaternion=q;o.keyframe_insert('rotation_quaternion',frame=t)
    if k is not None:o.scale=tuple(max(.00001,x) for x in vec(k));o.keyframe_insert('scale',frame=t)
def linha(t,*p):
    for (a,x),(b,y) in zip(p,p[1:]):
        if t<=b:return x+(y-x)*e(t,a,b)
    return p[-1][1]
def pul(t,a,b,c):return janela(t,a,b,b,c)
def P(x,y=0,z=0):return V((x,y,z))
montar(src/'galeria.py')
def curso(i,t):
    if t>=BASE:return caminho(i,t-BASE)
    if t<=76:
        separacao=linha(t,(-74,3.76),(-64,3.61),(-47,.405),(-43,.396),(-31,.405),(-15,.427),(-7,1.52),(7,.403),(22,.429),(32,1.96),(47,.411),(56,1.4),(75,2.05))
        centro_x=linha(t,(-74,-1.14),(-43,-.21),(-15,.06),(-2,1.03),(24,1.07),(35,-.24),(47,-.6),(76,0))
        return P(centro_x+(-1 if not i else 1)*separacao,linha(t,(-74,-6.5),(-45,-3.25),(22,-2.13),(47,-.83),(75,0)))
    if t<=280:
        if i==0:return P(linha(t,(76,-2.05),(114,-2.25),(130,-1.56),(183,-1.63),(208,-4.62),(220,-8.62),(230,-11.08),(234,-11.07),(247,-5.21),(262,-3)),linha(t,(178,0),(196,-2.63),(207,-5.6),(216,-2.42),(228,-.68),(234,1.38),(247,3.24),(263,0)))
        return P(linha(t,(76,2.05),(143,1.84),(162,3.38),(193,2.77),(217,1.03),(254,2.86)),linha(t,(185,0),(209,-2.18),(241,0)))
    if i==0:
        return P(linha(t,(281,2.86),(321,2.04),(392,2.04),(499,2.04),(504,2.52),(514,8.01),(522,11.16),(526,11.08),(539,6.48),(549,3.30),(689,3.30),(705,1.28),(719,1.26),(733,2.88),(782,2.88),(830,7.29),(937,4.08),(949,4.32),(965,5.08),(997,2.67),(1040,2.43)),.81*janela(t,750,788,793,840))
    return P(linha(t,(281,-3),(332,-3.04),(397,-3.58),(420,-3.58),(421,1.28),(495,1.28),(500,1.36),(505,1.52),(540,-.91),(567,-1.36),(586,-3.11),(617,-4.22),(674,-4.22),(705,.49),(719,.444),(739,-1.38),(763,-1.38),(783,-1.07),(863,-1.07),(883,-.27),(909,1.39),(937,3.28),(949,3.49),(962,2.87),(985,-1.6),(1020,-1.92)),.67*sin((t-330)*.109)*janela(t,314,344,379,395)+1.8*janela(t,567,596,606,636)+1.08*janela(t,861,895,906,933))
def frente(i,t):
    if t>=BASE:return 1 if direcao(i,t-BASE).x>0 else -1
    return (1 if i==0 else -1)*(1 if t<=280 else -1)
def alvo(i,t,z=1.15):return curso(i,t)+Z*z
azul='1a66f4';verde='10ba68';tinta='141729';gelo='a7f9ff+1.4';turq='23cfff+1';ouro='ffb632';luz='ffe079+1.5';branco='fff7e0'
def jogador(i,nome,eco=0):
    c=tempo if eco else dupla[i]
    with bpy.data.libraries.load(str(base/'corpo_original/corpo_original.blend')) as (a,b):
        b.objects=['Jogador_masculino','Corpo']
    rig,corpo=b.objects
    for ob in (rig,corpo):
        c.objects.link(ob);ob.animation_data_clear()
    rig.name=nome;rig.show_in_front=False;rig.hide_render=True
    corpo.name=nome+' • Corpo'
    assert corpo.parent==rig
    for pb in rig.pose.bones:pb.matrix_basis=M.Identity(4)
    ossos=rig.data.bones
    H={b.name:b.head_local.copy() for b in ossos}
    R={b.name:b.matrix_local.copy() for b in ossos}
    tom=[azul,verde][i];faixa=['50d5ff','c1ff7b'][i]
    cabelo=['101735','421f1c'][i];reflexo=['224080','823824'][i]
    corpo.data.materials.clear()
    for h in ['edac78',tom,'222a46','131b31',faixa]:
        corpo.data.materials.append(mat(h if not eco else ['46bfea+0.55','277cb9+0.45','3358ac+0.4'][eco-1]))
    for f in corpo.data.polygons:
        v=corpo.data.vertices[f.vertices[0]]
        gr=corpo.vertex_groups[max(v.groups,key=lambda g:g.weight).group].name
        f.material_index=1 if gr.startswith(('Chest','UpperArm','Spine')) else 2 if gr.startswith(('Torso','Thigh','Knee','Shin')) else 3 if gr.startswith(('Foot','Ball','Wrist','Fore')) else 0
    def traje(g,n,b,arm=0):
        ob=g.make(nome+' • '+n,c);ob.parent=rig;ob.parent_type='BONE';ob.parent_bone=b
        ob.matrix_parent_inverse=(R[b]@M.Translation(Y*ossos[b].length)).inverted()@M.Translation(H[b])
        if arm:
            arm=642+int((arm-645)*.48)
            for t,k in [(1,0),(arm,0),(arm+6,1.05),(arm+9,1),(1134,1),(1140,0)]:chave(ob,t,k=k)
        elif n=='Cabelo e expressão' and i==0:
            for t,k in [(1,1),(662,1),(664,0),(1136,0),(1140,1)]:chave(ob,t,k=k)
        return ob
    if not eco:
        g=G().box((0,.012,.35),(.405,.423,.104),cabelo)
        g.box((0,.159,.219),(.392,.095,.256),cabelo)
        for k in (-1,1):
            g.box((.176*k,0,.246),(.058,.39,.173),cabelo)
        for j in range(6):
            a=(j-2.5)*.067
            g.box((a,-.152,.317+.02*sin(j*3)),(.072,.139,.175 if j%2 else .125),reflexo if j==2 else cabelo,rot(-17,(-22 if i else 22)+sin(j)*11))
            if not i:g.box((a,.045,.409+.017*cos(j*2)),(.068,.18,.126),cabelo,rot(-38,18))
        if i:g.box((0,0,.28),(.421,.436,.04),verde)
        # Quatro expressões articuladas com a cabeça inclusive nos cortes curtos.
        for estado in ['Guarda','Dor','Fôlego','Alerta','Nocaute']:
            face=G()
            for k in (-1,1):
                zangado=estado=='Guarda'
                if estado in ('Dor','Nocaute'):
                    face.box((.073*k,-.198,.167),(.092,.012,.015),tinta,rot(0,k*(18 if estado=='Dor' else 1)))
                else:
                    face.box((.075*k,-.194,.163),(.096,.016,.073 if estado=='Alerta' else .05),'fff9e6')
                    face.box((.063*k,-.205,.163),(.033,.012,.042),tinta)
                    face.box((.057*k,-.213,.179),(.014,.006,.015),faixa)
                face.box((.077*k,-.216,.212 if estado!='Alerta' else .231),(.116,.014,.019),cabelo,rot(0,k*(-15 if zangado else 12)))
            face.box((0,-.194,.074),(.098,.017,{'Fôlego':.067,'Dor':.048,'Alerta':.024}.get(estado,.012)),'501b30')
            if estado in ('Fôlego','Dor'):face.box((0,-.205,.091),(.093,.012,.017),branco)
            cara=traje(face,estado,'Head')
            anterior=None
            for t in range(INICIO,2701):
                atinge=([h for h,j,k,r in trocas if j!=i]+([143,*raios] if i else [229,522,790,*socos]))
                acao='Nocaute' if 1155<=t<BASE else 'Dor' if any(1<=t-h<=4 for h in atinge) else 'Fôlego' if (i and (196<=t<=248 or any(a<=t-BASE<=b for a,b in sopros))) or (not i and 544<t<570) else 'Alerta' if (not i and (177<t<206 or 397<=t<434)) or (i and 1093<t<1134) else 'Guarda'
                ativo=acao==estado and (i or t<664 or t>=1139)
                if ativo!=anterior:
                    if anterior!=None:chave(cara,t-1,k=int(anterior))
                    chave(cara,t,k=int(ativo))
                    anterior=ativo
        traje(g,'Cabelo e expressão','Head')
        g=G().box((0,0,.052),(.405,.204,.159),tom)
        g.box((0,0,.154),(.353,.24,.074),tinta)
        g.box((0,-.125,.126),(.285,.034,.047),faixa)
        for k in (-1,1):g.box((k*.09,-.11,.05),(.176,.025,.035),faixa,rot(0,-k*33))
        traje(g,'Gola','Chest')
        traje(G().box(O,(.392,.212,.093),tinta).box((0,-.112,0),(.111,.034,.069),ouro).box((0,-.131,0),(.069,.011,.033),faixa),'Cinto','Torso')
        for k in ['_L','_R']:
            traje(G().box((0,0,-.08),(.2,.2,.159),tom).box((0,0,-.131),(.211,.211,.03),faixa),'Manga'+k,'UpperArm'+k)
            traje(G().box((0,0,-.05),(.166,.169,.1),tinta).box((0,0,-.091),(.173,.175,.035),tom),'Punho'+k,'ForeArm'+k)
    if not i:
        g=G().box((0,0,.206),(.449,.455,.415),ouro,bevel=.13)
        g.box((0,0,.238),(.428,.472,.305),branco)
        g.box((0,-.243,.206),(.335,.021,.085),tinta)
        g.box((0,-.242,.136),(.072,.025,.189),tinta)
        g.box((0,0,.358),(.062,.506,.217),luz)
        for k in (-1,1):
            g.box((k*.154,-.241,.12),(.071,.025,.199),ouro,rot(0,k*11))
            g.box((k*.09,-.257,.203),(.081,.009,.017),luz)
        traje(g,'Elmo','Head',679)
        for b,z,w,h,ini in [('Chest',.032,.453,.252,667),('SpineMid',0,.401,.181,661),('Torso',.035,.434,.164,655)]:
            g=G().box((0,0,z),(w,.284,h),branco)
            for sign in (-1,1):g.box((0,0,z+sign*h*.418),(w+.014,.301,.033),ouro)
            g.box((0,-.158,z),(.083,.026,.083),luz,rot(0,45))
            traje(g,'Couraça • '+b,b,ini)
        for suf in ['_L','_R']:
            for b,w,h,ini in [('UpperArm',.256,.205,670),('ForeArm',.206,.171,666),('Thigh',.221,.249,657),('Shin',.214,.22,649),('Foot',.209,.127,645)]:
                d=-h*.43 if b!='Foot' else 0
                g=G().box((0,0,d),(w,w,h),branco)
                for sign in [-1,1]:g.box((0,0,d+sign*h*.39),(w+.015,w+.015,.038),ouro)
                traje(g,'Placa '+b+suf,b+suf,ini)
    return rig,H,R
montar(src/'percurso.py')
montar(src/'movimento.py')
montar(src/'contatos.py')
montar(src/'efeitos.py')
montar(src/'camera.py')
