"""Comerciantes, tripulações e Doll. Cada acessório tem um pivô próprio."""
def roda(x,y,z,r):
    ring(ouro,x,y,z,r*.72,r*.16,n=12)
    for j in range(8):
        a=j*pi/4
        line(ouro,(x,y,z),(x+cos(a)*r,y,z+sin(a)*r),r*.115)
    disc(latao,x,y-.65,z,r*.42)
def peixe(x,y,z,w,k):
    ball(k,x,y,z,w,.31*w,.4*w)
    ball(prata,x,y-.055*w,z-.08*w,.86*w,.27*w,.22*w)
    line(k,(x+w*.41,y,z),(x+w*.63,y,z+w*.17),w*.09,end=1.5)
    line(k,(x+w*.41,y,z),(x+w*.63,y,z-w*.17),w*.09,end=1.5)
    disc(tinta,x-w*.31,y-.16*w,z+w*.03,w*.075,1)
def vara(x,y,z):
    line(madeira,(x,y,z+.1),(x+7,y,z+144),4,end=.52)
    for a in [8,26,46,79,113,141]:box(ouro,x+a*.05,y,z+a,5,5,3)
    disc(ferro,x+4,y-2,z+32,13,7);disc(ouro,x+4,y-6,z+32,7)
    line(aco,(x+7,y,z+144),(x+11,y,z+97),.65)
    ball(rubi,x+11,y,z+99,5,5,9);box(branco,x+11,y,z+99,6,6,3)
def fruta(x,y,z,k,r):
    ball(k,x,y,z,r,r,r*.95,8)
    line(verde,(x,y,z+.37*r),(x+r*.19,y,z+.65*r),r*.18)
def barco(x,y,z,k=creme,f=1):
    body(madeira,(z,x,y,34*f,12*f),(z+9*f,x,y,54*f,18*f),(z+13*f,x,y,58*f,15*f))
    box(ouro,x,y,z+10*f,55*f,17*f,2*f)
    for j in range(-3,4):box(cafe,x+6*j*f,y-9*f,z+8*f,3*f,f,3*f)
    for j in [-1,0,1]:
        a=x+j*15*f
        h=z+(47-9*abs(j))*f
        tube(couro,(a,y,z+12*f),(a,y,h),1.7*f)
        box(rubi,a+4*f,y,h,8*f,2*f,4*f)
        body(k,(z+15*f,a,y,16*f,3*f),(z+23*f,a,y-3*f,14*f,5*f),(h-4*f,a,y,10*f,2*f))
        box(madeira,a,y,h-4*f,15*f,3*f,1.7*f)
def balanca(x,y,z):
    box(couro,x,y,z+2,17,13,4)
    tube(ouro,(x,y,z+4),(x,y,z+43),3)
    ball(ouro,x,y,z+44,6)
    box(ouro,x,y,z+36,35,3,3)
    for s in S:
        for t in S:line(latao,(x+s*16,y,z+35),(x+s*16+t*7,y,z+17),.8)
        tube(ouro,(x+s*16,y,z+14),(x+s*16,y,z+17),10,1.68)
def sabre(x,y,z,h,curva=0):
    # Arma suspensa pela guarda, com fio secundário.
    u=h*.01
    box(ouro,x,y,z+h*.74,23*u,7*u,4*u)
    box(couro,x,y,z+h*.87,6*u,6*u,26*u)
    for a in [.78,.94,.99]:box(ouro,x,y,z+h*a,7*u,7*u,3.4*u)
    body(prata,(z,x+curva,y,1*u,u),(z+h*.23,x+curva*.32,y,10*u,4*u),(z+h*.72,x,y,9*u,4*u))
    line(neve,(x-3*u,y-2*u,z+h*.72),(x-3*u+curva*.32,y-2*u,z+.23*h),u)
def caixa_frutas(x,y,z,k):
    box(madeira,x,y,z+7,40,29,14)
    for j in S:box(pinho,x,y+j*14,z+13,42,3,4)
    for a in [-12,0,12]:
        for b in S:fruta(x+a,y+b*6,z+18,k,12)
    for a in S:fruta(x+a*7,y,z+27,k,13)
def moedas(x,y,z):
    for i in range(5):
        for j in range([3,6,4,2,3][i]):
            a=i*2*pi/5
            tube(ouro if j%2 else luz,(x+10*sin(a),y+9*cos(a),z+2*j),(x+10*sin(a),y+9*cos(a),z+2*j+1.88),10)
def cesta(x,y,z,r,h,k):
    tube(k,(x,y,z),(x,y,z+h),r*1.68,1.2,12)
    for i in [1.4/h,.2,.8,1]:ring(areia,x,y,z+h*i,r*(.84+.16*i),2.7,True)
def refeicao(x,y,z):
    tube(branco,(x,y,z),(x,y,z+4),29,1.38)
    for j in range(9):ball([folha,vermelho,laranja][j%3],x+13*cos(j*.7),y+13*sin(j*.7),z+6,6)
    ball('b95817',x,y,z+12,25,22,19)
    for s in S:
        ball(laranja,x+s*10,y-5,z+10,11,12,10)
        line(creme,(x+s*10,y-5,z+10),(x+s*17,y-5,z+17),4)
def props(i):
    group('Expositor', (62,0,0))
    if i==0:
        refeicao(56,0,0)
        for j in range(2):
            x=-57-j*17
            box(madeira,x,0,16,5,5,32)
            if not j:disc(ferro,x,0,40,26,6);disc(preto,x,-3,40,21)
            else:
                box(aco,x,0,41,3,4,23)
                box(prata,x,0,58,14,4,17)
                for a in S:box(chumbo,x+a*3,-2,58,2,1,12)
    elif i==1:
        x=62
        body(ferro,(0,x,0,40,30),(7,x,0,40,30),(11,x,0,24,17),(24,x,0,22,15),(32,x,0,42,26))
        box(aco,x,0,34,40,26,7)
        line(aco,(79,0,33),(96,0,36),10,end=.12)
        box(ferro,-64,0,12,28,23,24)
        for j in range(5):box(['c4381a','f87513','ffaf33','fff589','ffaf33'][j],-64,0,5+j*3,29,24,3)
        box(couro,-64,0,41,6,6,36)
        box(ferro,-64,0,61,14,14,9)
        for s in S:box(ferro,-64+13*s,0,12,3,25,24)
    elif i==2:
        for s in S:box(madeira,71+s*19,0,50,6,18,100)
        for z in [8,52,93]:box(cedro,71,0,z,46,9,8)
        for j in range(3):sabre(57+j*14,-11,20,[94,60,82][j],-5 if j==0 else 0)
        box(vinho,71,-14,19,43,4,22)
        box(ouro,71,-15,9,45,6,3)
    elif i==3:
        vara(-62,0,0);cesta(61,0,0,19,32,madeira)
        for j in range(3):
            x=51+j*10
            line(prata,(x,0,30),(x+j*3,0,43+j*3),9,end=.43)
            for a in S:line(mar,(x+j*3,0,43+j*3),(x+j*3+a*5,0,51+j*3),4)
    elif i==4:
        box(couro,66,0,14,45,28,28);barco(66,0,28)
        box(creme,57,-20,11,41,6,22)
        for j in range(6):box(mar,55,-23,5+j*2,20+j,1,.6)
        box(mar,56,-23,14,1,1,13)
        for t in [-1,1]:line(mar,(56,-24,20),(56+t*9,-24,12),.8)
    elif i==5:
        caixa_frutas(-58,0,0,laranja)
        cesta(55,0,0,17,26,pinho)
        ring(areia,55,0,29,17,3,span=pi)
        for j in range(3):fruta(45+j*10,0,30,[rubi,lima,laranja][j],12)
        ball(verde,68,-15,12,24)
        plaque(verde,-29,8,[(52,0),(82,0),(67,23)])
        plaque(vermelho,-33,3,[(55,3),(79,3),(67,21)])
        for t in range(3):box(tinta,61+t*6,-35,8+3*(t%2),2,1,2)
    else:
        balanca(-64,0,0);moedas(-48,-17,0)
        for j,k in enumerate([madeira,creme,mar,rubi]):
            box(k,62,0,6+j*10,36,22,10)
            for s in S:box(latao,62+s*11,-11,6+j*10,3,2,10)
        moedas(43,-16,0)
def cabelo(i,h,k):
    group('Cabelo',(0,0,h+13),'Cabeça')
    box(k,0,4,h+6,39,31,25,.2)
    box(k,0,12,h-4,38,17,22,.18)
    for j in range(-3,4):
        line(cor(k,1+.06*(j%3)),(j*4.9,14,h+15),(j*4.9,19,h-15+abs(j)),6,6,.82)
    if i==10:
        for j in range(-3,4):box(luz,j*5,0,h+20,5.1,36,18)
        return
    for j in range(-3,4):
        x=j*5.2
        a=(x,3,h+20-abs(j)*1.1)
        b=(x+(-4 if i in [2,11] else 1),-14,h+16-abs(j)*1.4+rng.uniform(-2,2))
        line(cor(k,1+.1*(j%3)),a,b,9,10)
        if i in (2,7,12,13):
            line(k,b,(x+(-4 if j<0 else 1),-18,h+(4 if j%2 else 7)-abs(j)*.72),8,6,.23)
    for s in S:
        box(k,s*17,-6,h+6,5,19,17)
        if i in (2,5,7,12):
            for j in range(4 if i!=7 else 2):
                ball(cor(k,1+.09*(j%2)),s*(19+j%2*3),3,h+7-10*j,15,21,18,7)
            if i in (2,5):
                for j in range(5):ball(k,s*14,18,h-10*j,22,23,22,7)
        if i in (1,4,6,8):box(k,s*16,-10,h-1,4,8,9)
def rosto(i,h,k,skin):
    group('Cabeça',(0,0,h-17),'Torso')
    body(skin,(h-16,0,0,26,25),(h-11,0,0,34,31),(h+11,0,0,36,32),(h+16,0,0,31,29))
    for s in S:
        box(skin,s*18,-2,h-3,6,9,10)
        box(cor(skin,.81),s*20,-5,h-3,3,5,6)
        if i in (2,5,7,9):ring(ouro,s*18,-9,h-9,3.8,1.5,n=8)
        if i==0:
            chain(tinta,[(s*3,-17,h),(s*7,-17,h+2),(s*11,-17,h)],1.5)
        elif i==12:
            for a,t in [(1,ouro),(.77,rubi)]:
                plaque(t,-19+a*2,1.5,[(s*8+a*x,h+2+a*z) for x,z in [(-7,3),(-4,6),(0,4),(4,6),(7,3),(0,-6)]])
        else:
            box(branco,s*7.4,-16,h+1,9,1.4,4.8 if i!=10 else 7)
            iris={2:'8e321b',4:'38562c',5:cafe,7:'38648c',8:aco}.get(i,cafe)
            box(iris,s*6.7,-17,h+1,4,1,4.7)
            box(tinta,s*6.7,-17.6,h+1,2.2,.6,3.8)
            box(neve,s*6-1,-18,h+2,1,.6,1)
            slope=2 if i in (1,7,8,9,11,13) else .55 if i in (2,3,4) else -.55
            line(k,(s*2,-17,h+4.6-slope),(s*13,-17,h+5.1+slope),2.6,2.5)
            if i in [2,5,7]:line(tinta,(s*3,-18,h+3),(s*13,-18,h+4.4),1.35)
    box(cor(skin,.89),0,-17,h-3,4,4,3)
    if i in [0,5,8,10,13,14]:
        w={0:15,5:13,8:24,10:16,13:15,14:26}[i]
        box('622529',0,-16,h-9,w,3,9)
        box(neve,0,-17.7,h-7.3,w-2,1,3.3)
        box(rosa if i in (0,5,10,13) else branco,0,-17.6,h-11,w-4,1,3)
        if i in (8,14):
            for j in range(-2,3):box('bc8c76',j*4,-18.2,h-9,.5,.35,6)
    else:
        chain(vinho if i in (2,7) else cafe,[(-5,-17,h-8),(1,-17,h-9),(6,-17,h-7 if i in [4,11,12] else h-8)],1.6)
    if i in (0,3,6):
        for s in S:chain(k,[(0,-18,h-5),(s*8,-19,h-6),(s*13,-18,h-4)],4)
    if i in (0,1,3,4,6,9):
        box(k,0,-13,h-15,9,6,6)
        if i==3:
            for j in range(-3,4):box(k,j*4,-12,h-15+abs(j),4,6,12-abs(j))
    if i==11:
        for s in S:
            ring(ferro,s*7.5,-19,h,5.9,.95,n=12)
            line(ferro,(s*13,-19,h+1),(s*19,-7,h+1),1.2)
        box(ferro,0,-19,h+1,4,2,1)
    if i==9:
        for s in S:box(chumbo,7*s,-18,h+1,12,2,6)
    cabelo(i,h,k)
def chapeu(i,h):
    group('Chapéu',(0,0,h+15),'Cabeça')
    if i==0:
        tube(branco,(0,0,h+13),(0,0,h+27),39,1.1)
        for j in range(8):ball(branco,17*cos(j*pi/4),14*sin(j*pi/4),h+33,22,20,24,8)
        ball(neve,0,0,h+36,30,30,26)
    if i in (3,5):
        k=ouro if i==3 else 'e3a542'
        tube(k,(0,0,h+12),(0,0,h+16),64)
        tube(k,(0,0,h+15),(0,0,h+30),45,.68)
        tube(cedro if i==3 else verde,(0,0,h+17),(0,0,h+21),45,.93)
        if i==5:
            for a in range(6):ball(rubi,-18+cos(a*pi/3)*5,-20,h+13+sin(a*pi/3)*5,8)
            ball(ouro,-18,-24,h+13,6)
    if i==4:
        box(branco,0,0,h+21,44,38,13,.2)
        box(mar,0,-3,h+15,44,36,7)
        box(preto,0,-14,h+11,39,27,3)
        disc(mar,0,-22,h+20,15)
        ancora(0,-24,h+20,7)
    if i in (8,9):
        box(prata if i==8 else branco,0,0,h+10,44,39,9)
        for j in range(-3,4):box(aco if i==8 else rubi,j*6,-20,h+10+2*sin(j*1.7),2 if i==8 else 6,2,3)
        if i==9:line(rubi,(-18,10,h+11),(-34,19,h-3),6)
    if i==12:
        box(chumbo,0,0,h+14,59,49,5)
        box(chumbo,0,0,h+30,32,30,31)
        box(turq,0,0,h+20,33,31,5)
    if i==13:
        chain(folha,[(10,0,h+18),(22,0,h+26),(21,0,h+37),(11,0,h+38),(9,0,h+30),(15,0,h+30)],4)
    if i==14:
        for s in S:line(preto,(s*13,-4,h+13),(s*18,-5,h+28),11,end=.09)
def pessoas(folder,n,i):
    # Ordem das pranchas, da esquerda para a direita. Altura do rosto, ombros e quadris independentes.
    h,w,b,d,skin,hair,coat,pants,trim,scale=[
        (150,64,56,45,pele,cafe,branco,chumbo,rubi,.96),
        (152,72,52,41,'e29868',cafe,'debd9c',couro,madeira,1.06),
        (154,45,37,27,'ffbc93','661b30',vinho,sola,ouro,1),
        (147,55,44,38,'df9565','efdfc5','557451',couro,mar,.97),
        (152,56,44,35,pele,couro,'92282a',chumbo,'ac6429',1),
        (151,46,39,30,'b9663e','462219',creme,folha,verde,.98),
        (153,60,53,42,'eba16f','30202a',creme,preto,mar,1.02),
        (154,44,38,26,'ffc8a4',preto,'292533',preto,mar,1),
        (154,81,57,45,'e5a779','83819b',ouro,'2a2642',uva,1.36),
        (154,46,36,27,'e4a16d',preto,'494250','5e5934',rubi,1.04),
        (142,81,88,66,pele,luz,pele,'633558',mar,1.24),
        (158,46,35,27,'fbbe94',preto,'26222d',preto,branco,1.07),
        (150,45,37,27,'ecaa79','bc8ccc',mar,'594532',azul,1.06),
        (143,46,28,25,pele,'78872a',chumbo,uva,'ac1853',1.03),
        (143,83,92,70,'ffc396',preto,'ffc396','582939',vinho,1.24)
    ][i]
    begin(folder,n,scale)
    fat=i in [10,14];female=i in [2,5,7];slim=i in [11,12,13]
    g=76 if not fat else 53
    waist=g+9;shoulder=h-28
    group('Torso',(0,0,g))
    body(coat,(g,0,0,b,d*.89),(waist+7,0,0,b*(.77 if female else 1),d*.92),(shoulder-11,0,0,w,d),(shoulder,0,0,w*.87,d*.87))
    if fat:ball(skin,0,0,waist+20,b*1.09,d*1.16,79)
    if female:body(coat,(105,0,0,31,24),(116,0,-3,45,32),(124,0,0,40,25))
    tube(skin,(0,0,shoulder-4),(0,0,h-10),19)
    if i not in (7,10,14):
        plaque(skin if i not in [0,11] else branco,-d*.5-1,4,[(-13,shoulder+2),(13,shoulder+2),(0,shoulder-20)])
    rosto(i,h,hair,skin)
    chapeu(i,h)
    group('Cintura',(0,0,waist),'Torso')
    box(pants,0,0,g,b,d*.85,17)
    box(couro if i not in (5,7,8,14) else [rubi,preto,ouro,vinho][[5,7,8,14].index(i)],0,0,waist,b*1.04,d+4,8)
    box(ouro if i!=7 else prata,0,-d*.5-3,waist,12,4,9)
    box(couro,0,-d*.5-5,waist,7,1,5)
    hands=[]
    for s in S:
        u=' D' if s<0 else ' E'
        x=b*.27*s
        fw=x*1.18
        l=17 if female else 15 if slim else 23 if fat else 21
        group('Coxa'+u,(x,0,g),'Cintura')
        leg=pants if i!=7 else '282531'
        line(leg,(x,0,g+4),(fw,0,40),l,l*1.18,1.1 if i==12 else .89)
        group('Canela'+u,(fw,0,40),'Coxa'+u)
        line(skin if i in (10,13,14) else leg,(fw,0,42),(fw,0,8),l*(.48 if i==13 else .86),end=1.42 if i in (9,12) else .87)
        boot=ouro if i==3 else preto if i in (7,9,11,12,13,14) else couro
        if i not in [10,12,13,14]:
            box(boot,fw,0,18,l*.98,l*1.22,24)
            box(cor(boot,1.29),fw,0,29,l*1.08,l*1.28,7)
        group('Calçado'+u,(fw,0,8),'Canela'+u)
        box(sola,fw,-4,2,l*1.09,l+11,4)
        box(boot if i!=10 else skin,fw,-4,8,l*1.09,l+11,10)
        if i in (2,4,8,11):box(ouro,fw,-l*.5-10,12,10,3,5)
        # Braço superior, antebraço, punho e acessórios presos à mão.
        a=V((s*w*.46,0,shoulder-5))
        e=V((s*(w*.55+6),-1,shoulder-29))
        p=V((s*(w*.56+16),-8,shoulder-57))
        if i==7:e=V((s*52,0,shoulder-4));p=V((s*81,0,shoulder-4))
        if i==12:
            if s<0:p=V((-51,-12,119));e=V((-32,-3,93))
            else:e=V((37,0,100));p=V((19,-15,86))
        if fat:p.x=s*(b*.55+13);e.x=s*(b*.55+4)
        if i==13:p.z=55
        hands.append(p)
        r=13 if female else 12 if slim else 23 if i in [1,8,10,14] else 19
        group('Manga'+u,a,'Torso')
        ball(chumbo if i==8 else coat,*a,r*1.12,r*1.2,r*.99,8)
        line(chumbo if i==8 else coat,a,e,r,r*1.14,.91)
        if i not in (7,8,9,10,13,14):line(cor(coat,1.14),a.lerp(e,.75),e,r*1.09,r*1.21)
        group('Antebraço'+u,e,'Manga'+u)
        glove=i in (1,11,13,14)
        line(coat if i in (2,11,12) else cafe if i==8 else skin,e,p,r*.88,end=.78)
        if i in (1,2,5,8,11,12) or glove:line(couro if i==1 else preto if i in (13,14) else branco if i==11 else ouro,e.lerp(p,.60),e.lerp(p,.85),r*1.04)
        group('Mão'+u,p,'Antebraço'+u)
        box(couro if i==1 else preto if glove else skin,*p,r,r,r)
        box(couro if i==1 else preto if glove else skin,p.x-s*r*.43,p.y-r*.39,p.z+1,r*.4,r*.45,r*.64)
        if i in (11,13,14):
            group('Garras'+u,p,'Mão'+u)
            for j in range(4):
                off=j-1.5
                v=V((off*4,-3,-7))+p
                line(preto,v+V((0,0,5)),v,4)
                line(prata,v,v+V((s*10+off*4,-6,-39 if i==11 else -26)),3.4,end=.05)
        if i==9:
            group('Tonfa'+u,p,'Mão'+u)
            v=V((s*14,0,-35))+p
            line(ferro,p+V((-s*5,0,10)),v,5)
            ball(chumbo,*v,22,n=8)
        if i==7:
            group('Tatuagem'+u,a,'Manga'+u)
            for j in range(5):
                ball(uva,s*37+4*cos(j*1.257),-7,shoulder-4+4*sin(j*1.257),4,2,4)
            ball(ouro,s*37,-8,shoulder-4,3)
            for t in S:chain(uva,[(s*37,-7,shoulder-4),(s*(37+t*8),-7,shoulder-5),(s*(37+t*10),-7,shoulder-2)],1.4)
            line(skin,(s*28,0,shoulder-4),e,12,12)
        if i in (7,8):
            group('Ombreira'+u,a,'Manga'+u)
            if i==8:
                ball(ouro,*a,38,43,35)
                box(latao,a.x,0,a.z-8,41,44,6)
                for j in [-1,0,1]:box(luz,a.x+j*11,-22,a.z-8,3,3,3)
            else:
                box(ouro,a.x,0,a.z+11,24,24,5)
                for j in range(6):box(luz,a.x+4*j-10,-10,a.z+7,3.6,5,7)
        if i==10:
            group('Escudo'+u,p,'Mão'+u)
            escudo(p.x,p.y-9,p.z,26)
            ball(creme,*a,33,33,24)
            disc(mar,a.x,-16,a.z,19)
            disc(prata,a.x,-18,a.z,10)
        if i in (2,3,5,6,9,12):
            group('Lapela'+u,(s*14,0,shoulder),'Torso')
            c=trim if i in (3,5,6) else coat
            x=s*w*.31
            box(c,x,-d*.47,106,15 if i!=6 else 21,9,44)
            line(ouro if i in (2,6,12) else cor(c,1.5),(s*11,-d*.57-2,shoulder),(s*14,-d*.57-2,86),2.5)
            for j in range(3):box(ouro,x,-d*.5-4,92+j*10,4,3,4)
            if i in (2,6,12):
                line(c,(s*b*.38,0,86),(s*b*.68,2,43),14,31,1.19)
                line(ouro if i!=12 else azul,(s*b*.36,-17,87),(s*b*.68,-17,43),3.6)
            if i in (3,4,6):
                box(madeira,x,-d*.5-6,78,14,10,15)
                box(ouro,x,-d*.5-12,79,4,3,4)
        if i in (0,11):
            group('Botões'+u,(0,0,waist),'Torso')
            for j in range(3):box(ouro,s*9,-d*.5-1,94+j*10,4,4,4)
        if i==14:
            group('Manto listrado'+u,a,'Torso')
            line(branco,(s*18,0,121),(s*51,0,98),24,54)
            for j in [0,1]:line(uva,(s*(27+11*j),0,115-j*8),(s*(31+11*j),0,112-j*8),25,55)
    group('Traje',(0,0,waist),'Torso')
    if i in [7,8]:
        for s in S:
            body(branco if i==7 else uva,(42,s*24,21,47,12),(94,s*20,19,36,10),(127,s*14,12,26,14))
            line(ouro if i==7 else 'd6b5e5',(s*24,8,127),(s*45,13,43),4)
            line(branco if i==7 else uva,(s*23,10,122),(s*42,16,55),18)
            for j in range(3):box(ouro,s*(26+4*j),3+j*2,113-14*j,4,5,4)
        body(mar if i==7 else '401f50',(45,0,15,82,6),(124,0,13,45,8))
    if i not in (7,8,10,13,14):
        for s in S:line(coat if i!=11 else branco,(s*10,-8,shoulder+3),(s*15,-d*.56,shoulder-6),7)
    if i in (0,1,4):
        c={0:branco,1:madeira,4:trim}[i]
        if i!=0:
            for s in S:
                line(c,(s*15,0,shoulder+2),(s*13,-d*.65,103),6)
                line(c,(s*15,0,shoulder+2),(s*15,d*.55,87),6)
                box(ouro,s*13,-d*.65,110,10,4,8)
            box(c,0,-d*.53,96,37,8,26)
            if i==4:roda(0,-d*.53-6,98,10)
            else:
                for j in S:box(aco,j*6,-d*.55-4,91,5,4,15)
        body(c,(51,0,-d*.5,47,6),(84,0,-d*.5,41,7))
        box(cor(c,.86),0,-d*.5-4,65,25,4,18)
        box(cor(c,.76),0,-d*.5-6,73,26,2,3)
        if i!=4:
            box(creme,-14,-d*.5-7,70,13,4,30)
            for z in [59,63]:box(rubi,-14,-d*.5-9,z,13,1,2)
    if i==0:
        box(rubi,0,0,124,39,39,7)
        for s in S:line(vinho,(0,-24,121),(s*11,-26,111),9,end=.61)
    if i==2:
        disc(ouro,0,-21,121,9);disc(rubi,0,-23,121,6)
        line(couro,(-19,-21,64),(19,-21,89),7)
        sabre(-22,-23,35,56)
    if i==3:
        ancora(18,-26,104,8)
        for j in range(3):ring(areia,-25,-26-j*2,74,10-j,2.2)
    if i==5:
        body(folha,(39,0,0,63,42),(85,0,0,37,32))
        for j in range(-2,3):
            line(creme,(j*7,-17,78),(j*11,-21,43),5)
        box(rubi,0,0,87,45,42,9)
        line(rubi,(13,-24,88),(22,-26,55),11)
        for j in range(9):ball(ouro,(j-4)*3,-21,120+abs(j-4),3.5)
    if i==6:line(couro,(-24,-27,125),(23,-28,81),8)
    if i==7:
        for s in S:
            line(ouro,(s*43,27,42),(s*24,20,121),2)
            for j in range(4):box(ouro,s*(40-4*j),26-j,55+14*j,4,3,5)
        box(preto,0,0,133,23,22,6)
        box(prata,0,-18,85,11,4,8)
        for s in S:box(preto,s*2.5,-20,85,2.2,2,3)
    if i==8:
        for s in S:
            box(ouro,s*14,-22,117,27,12,17)
            for j in range(2):box(luz,s*8,-23,95+9*j,15,10,8)
        group('Lança dourada',(-77,0,65))
        tube(couro,(-77,0,0),(-77,0,137),7)
        for z in [5,37,112,123]:tube(ouro,(-77,0,z-5),(-77,0,z+5),12)
        tube(ouro,(-77,0,129),(-77,0,183),21,.03,6)
        for s in S:line(ouro,(-77,0,126),(-77+s*18,0,153),12,end=.22)
        box(chumbo,-77,-8,137,14,5,4);box(chumbo,-77,-9,142,4,4,20)
    if i==9:
        box(skin,0,-14,105,19,6,41)
        for j in range(4):box(sombra,0,-17,92+6*j,13,1,1)
        box(branco,0,-17,86,23,4,10)
        for s in S:
            for j in range(3):line(rubi,(s*16,-20,95+j*8),(s*20,-20,99+j*8),3)
    if i==10:
        escudo(0,-33,90,41)
        for s in S:disc(aco,20*s,0,h,13,13)
    if i==11:
        box(coat,0,0,82,42,32,14)
        line(preto,(0,-17,131),(0,-17,114),5,end=.6)
    if i==12:
        group('Pêndulo',hands[0],'Mão D')
        for j in range(10):ring(ouro,-51,-19,115-2*j,1.35,.8,n=6)
        for j,k in enumerate([ouro,uva,rosa,uva]):disc(k,-51,-20-j,87,17-j*4,2)
    if i==13:
        ball('29283f',0,0,111,75,52,42)
        for s in S:
            line(trim,(0,-27,106),(s*17,-27,109),9,end=1.8)
            line(trim,(0,-26,106),(s*8,-25,91),7)
    if i==14:
        tube(vinho,(0,0,56),(0,0,71),102,1,16)
        for j in range(8):
            a=j*pi/4
            box(branco,50*cos(a),50*sin(a),64,10,10,15)
        box(vinho,0,0,123,46,48,7)
        ball(ouro,0,-32,114,21);box(cafe,0,-43,114,8,2,2);box(cafe,0,-43,111,2,2,7)
        ball('bf96d6',0,-35,77,26,10,17)
    if i<7:props(i)
    save(10)
def escudo(x,y,z,r):
    for j,(k,f) in enumerate([(creme,2),(mar,1.72),(creme,1.22),(prata,.76)]):
        disc(k,x,y-j*3,z,r*f,6,16)
    ball(prata,x,y-11,z,r*.66)
    for j in range(8):box(luz,x+.74*r*cos(pi*j/4),y-7,z+.74*r*sin(pi*j/4),4,3,4)
for i,n in enumerate(['padeiro','ferreiro','vendedora_de_armas','pescador','vendedor_de_navios','vendedora_de_alimentos','comerciante','doll','don_krieg','gin','pearl','kuro','jango','sham','buchi']):
    idx=0 if i<3 else 1 if i<7 else 2 if i==7 else 3 if i<11 else 4
    run(['oficios','vendedores','doll','bando_krieg','bando_kuro'][idx],f'0{i-[0,3,7,8,11][idx]+1}_'+n,pessoas,i)
