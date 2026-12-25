"""Barracas. A bancada, os estoques e cada especialidade são grupos independentes."""
def tábua(x,y,z,w,d,h,k=cedro):
    box(k,x,y,z,w,d,h,.025)
    for _ in range(int(w/31)):
        box(cor(k,rng.choice([1.09,.89])),x+rng.uniform(-.4,.4)*w,y-d*.5,z+rng.uniform(-.32,.32)*h,rng.uniform(6,14),.5,h*.18)
def bau(x,y,z):
    box(couro,x,y,z+14,45,30,28)
    for j in range(4):box(madeira,x,y,z+4+6*j,46,31,5.8)
    box(cafe,x,y,z+19,47,32,2)
    for s in S:
        box(latao,x+s*16,y,z+14,5,33,30)
        for h in [4,24]:box(luz,x+s*16,y-17,z+h,2,2,2)
    box(ouro,x,y-17,z+17,8,3,9);box(cafe,x,y-19,z+17,3,2,3)
def barril(x,y,z,r=21):
    for j in range(14):
        a=j*pi/7
        k=cedro if j%2 else madeira
        line(k,(x+r*cos(a),y+r*sin(a),z),(x+r*cos(a),y+r*sin(a),z+r*2.47),r*.47)
    for j in [.28,1.93]:tube(ferro,(x,y,z+j*r),(x,y,z+(j+.24)*r),r*2.55,1,14)
    tube(cafe,(x,y,z+1),(x,y,z+2.19*r),2*r)
def lanterna(x,y,z):
    ring(ferro,x,y,z+19,6,2.6)
    for a in [-14,14]:box(chumbo,x,y,z+a,22,22,5)
    box('ffaf33',x,y,z,16,16,24)
    box('fff589',x,y,z-2,16.5,16.5,10)
    for s in S:
        for t in S:box(ferro,x+s*9,y+t*9,z,3,3,24)
    box(ferro,x,y,z,21,21,2)
def rolos(x,y,z):
    for i in range(3):
        a=x+(1-i%2*2)*6 if i<2 else x
        h=z+6+(i//2)*10
        tube(creme,(a,y-18,h),(a,y+15,h),11)
        tube(couro,(a,y-19,h),(a,y-18,h),7)
        tube(areia,(a,y-20,h),(a,y-18,h),4)
        tube(rubi,(a,y-5,h),(a,y,h),12)
def mapa(x,y,z):
    box(creme,x,y,z+1,63,40,2)
    for s in S:tube(areia,(x+s*31,y-21,z+4),(x+s*31,y+21,z+4),8)
    for x1,y1 in [(8,1),(-12,-5),(-4,12)]:
        ball(folha,x+x1,y+y1,z+2,16,9,1.8)
    for s in S:line(rubi,(x+14,y+s*6,z+4),(x+22,y-s*4,z+4),1.4)
def estojo(x,y,z,k):
    box(madeira,x,y,z+10,42,31,20)
    for j in range(4):box(k,x+j*10-15,y-15,z+11,9.6,3,18)
    for j in [3,18]:box(pinho,x,y-16,z+j,44,4,4)
    for s in S:box(latao,x+s*17,y-19,z+18,2,2,2)
def painel(x,y,z,w,h,prat=True):
    for j in range(8):box(cor(madeira,1+.09*(j%3)),x+w*((j+.5)/8-.5),y+14,z+h/2,w/8-.35,6,h)
    for s in S:box(couro,x+s*w*.5,y,z+h*.5,6,32,h)
    for a in ([0,h*.5,h] if prat else [0,h]):tábua(x,y,z+a,w+8,36,6)
def mercadorias():
    group('Estante de secos',(0,45,89))
    painel(0,47,94,225,77)
    for j in range(11):
        box([mar,verde,rubi,couro][j%4],-102+j*7,34,111,6.8,21,30)
        for h in [104,120]:box(ouro,-102+j*7,23,h,6,2,2)
    for j,k in enumerate([turq,folha,vermelho,azul,areia,branco,uva]):
        x=-14+j*18
        box(k,x,39,106,14,16,20)
        box(k,x,39,119,7,9,7);box(couro,x,39,124,8,8,4)
        box(creme,x,31,106,9,2,7)
    rolos(-77,44,136);bau(-27,46,136)
    for j,k in enumerate([areia,rubi,mar]):
        x=20+j*32
        ball(k,x,42,150,28,25,30)
        tube(k,(x,42,162),(x,42,170),13,1.3)
        ring(latao,x,42,162,8,3,True)
    group('Balança e moedas',(99,-35,89))
    balanca(103,-38,89);moedas(67,-47,89);mapa(8,-45,89)
    for j in range(5):ring(areia,-46,-40,92+j*4,15,4,True)
    for j,k in enumerate([ouro,rubi,mar]):box(k,-99,-47,94+10*j,43,31,10)
    group('Estoque baixo',(0,0,0))
    barril(-49,-29,9);bau(8,-40,9)
    for j in range(2):estojo(-102,-31,9+j*21,cedro)
    for j,k in enumerate([areia,mar]):ball(k,57+j*42,-32,31,42,42,45)
def cozinha():
    group('Fogão e panelas',(0,40,89))
    box(chumbo,0,35,113,94,51,48)
    box(ferro,0,35,138,100,56,7)
    box(preto,0,8,112,69,4,34)
    for j in range(7):box('ffaf33' if j%2 else cobre,j*8-24,5,111,7,4,21)
    for j in S:
        x=j*21
        tube(ferro,(x,36,141),(x,36,162),31,1.18)
        ring(aco,x,36,161,18,3,True)
        box(ferro,x,36,154,46,5,4)
        tube(laranja,(x,36,160),(x,36,162),29)
        if j>0:ball(aco,x,36,163,37,37,7);box(preto,x,36,169,9,8,6)
        else:
            for t in range(4):box(creme,x+sin(2*t)*4,36,166+t*6,5,6,6)
    box(ferro,29,58,191,20,20,100)
    group('Louça',(-89,47,89));painel(-90,47,93,68,63)
    for a in [96,128,160]:
        for s in S:
            for j in range(4):box(branco,-90+15*s,42,a+3+j*5,24,24,4)
    group('Utensílios',(90,33,178))
    box(couro,90,42,179,79,8,6)
    box(couro,90,58,179,6,41,6)
    for j in range(3):
        x=67+j*23;box(madeira,x,40,164,5,6,34)
        if j==2:disc(ferro,x,40,137,28,6);disc(chumbo,x,36,137,23)
        else:
            box(aco,x,40,140,13,4,21)
            if not j:
                for a in S:box(preto,x+a*3,38,140,2,1,15)
    group('Pratos prontos',(0,-38,89))
    for j in range(5):box(couro,j*51-102,-42,92,48,45,6)
    peixe(-102,-42,102,37,'ce7434')
    for j in range(4):
        x=-69+j*12
        box(pinho,x,-42,98,2,48,2)
        for u in range(4):box([cobre,folha,laranja,madeira][u],x,-55+u*9,101,9,8,9)
    refeicao(0,-42,95)
    for j in range(3):
        x=37+j*13
        ball(pinho,x,-42,102,15,33,17)
        for h in [-1,0,1]:box(creme,x,-42+h*8,110,9,3,2)
    for s in S:
        for t in S:
            ball(ouro,102+s*10,-42+t*10,101,18,18,12)
            ball(rubi,102+s*10,-42+t*10,107,10,10,5)
    for j in S:
        tube(madeira,(j*106,-4,89),(j*106,-4,104),22,1.45)
        tube(laranja,(j*106,-4,103),(j*106,-4,105),28)
def ferraria():
    group('Forja',(62,38,89))
    box(chumbo,67,40,128,94,60,78)
    box(preto,67,8,125,76,4,58)
    for j in range(6):
        for a in range(5):
            k=['fff589','ffaf33','f97811','d53a0f','9d2414'][min(4,a+int(abs(j-2.5)*.65))]
            box(k,37+j*12,5,106+a*9,12,4,10)
    for s in S:
        for j in range(5):box(ferro,67+s*(42-max(0,j-2)*6),4,102+j*14,17,14,13)
    for j in range(5):box(aco,67+(j-2)*14,6,168-abs(j)*2,13,15,15)
    box(ferro,67,40,168,99,59,12)
    box(chumbo,67,40,222,35,37,102)
    box(ferro,67,40,270,44,46,12);box(tinta,67,40,276,31,34,2)
    box(ferro,67,0,98,98,27,12)
    for j in range(13):ball(rng.choice([cobre,cafe,laranja]),rng.uniform(29,103),0,107,9)
    group('Lingotes e ferraduras',(-77,44,89))
    painel(-77,44,92,91,76)
    for j,k in enumerate([prata,cobre,ouro]):
        x=-107+j*30
        ring(aco,x,36,147,9,4,n=9,span=pi*1.42,start=-.21*pi)
        for a in range(3):box(k,x+[-7,7,0][a],43,176+9*(a//2),14,23,9)
    for j in S:estojo(-77+j*21,40,96,couro)
    group('Bigorna',(-3,34,89))
    barril(-4,39,89,15)
    box(ferro,-4,35,133,23,22,22);box(aco,-4,35,146,41,24,9)
    line(aco,(14,35,146),(28,35,149),9,end=.15)
    group('Ferramentas',(0,-41,89))
    for j in range(8):
        x=j*32-112
        if j in (3,4):
            for s in S:line(ferro,(x+s*7,-65,94),(x-s*5,-28,94),4)
            box(aco,x,-43,96,6,6,6)
        else:
            box(cedro,x,-44,94,6,47,6)
            if j<3:box(aco,x,-28,97,24,14,15)
            else:
                box(ferro,x,-28,96,16,16,12)
                box(prata,x+10,-28,96,7,23,10)
def pescaria():
    group('Rede',(48,22,218))
    for j in range(9):
        x=j*13
        chain(areia,[(x,27,220),(x,27,208-38*sin(j*pi/8)),(x,27,203-42*sin(j*pi/8))],1.7)
    for j in range(4):
        chain(areia,[(13*t,27,218-5*j-(13+10*j)*sin(t*pi/8)) for t in range(9)],1.8)
    for j in range(3):vara(-165-j*12,-12+j*15,0)
    barril(-95,37,90,22);barril(-45,37,90,17);barril(161,8,0,22)
    box(rubi,136,-64,164,17,17,36);box(branco,136,-64,164,18,18,16)
    line(areia,(136,-64,182),(136,-64,215),2)
    box(rubi,7,37,109,34,33,39)
    box(aco,7,37,130,45,42,6)
    disc(creme,7,19,108,27);line(cafe,(7,17,105),(12,17,118),2)
    for j in range(3):
        x=-82+j*82
        group('Gelo '+str(j),(x,0,89))
        box(cedro,x,-3,96,81,55,14)
        for a in range(8):
            for b in range(5):box(rng.choice([ceu,branco,prata]),x+a*10-35,b*10-23,104,9,9,rng.uniform(6,12))
        for t in S:
            if j!=1:peixe(x,t*12-4,117,52,mar if j==0 else ouro)
            else:
                ball(vermelho,x,t*13,118,33,20,14)
                for side in S:
                    for l in range(3):line(vermelho,(x+side*13,t*13+5*l-5,117),(x+side*26,t*13+6*l-6,109),4)
                    ball(vermelho,x+side*23,t*13-7,121,11,11,10)
    for j in range(5):
        x=-98+j*49
        estojo(x,-50,89,cedro)
        peixe(x,-50,114,31,[vermelho,prata,rosa,aco,areia][j])
def hortifruti():
    group('Cestos suspensos',(0,0,216))
    for s in S:
        x=s*93
        cesta(x,0,151,22,16,cedro)
        for t in S:line(areia,(x+t*21,0,166),(x,0,233),2)
        for j in range(3):fruta(x-12+j*12,0,171,couro if s>0 else laranja,14)
        for j in range(6):
            a=j*pi/3
            line(verde if j%2 else folha,(s*136,-51,148),(s*136+cos(a)*32,-54,148+sin(a)*32),16,end=.12)
            ball(vermelho,s*136+cos(a)*8,-62,148+sin(a)*8,12)
        ball(ouro,s*136,-67,148,9)
    group('Hortifruti',(0,-40,89))
    for j in range(4):
        x=-87+j*58
        caixa_frutas(x,-42,89,[ouro,laranja,rubi,verde][j])
        if j==3:
            for s in S:
                a=x+s*12
                plaque(verde,-61,6,[(a-15,102),(a+15,102),(a,129)])
                plaque(vermelho,-65,4,[(a-11,105),(a+11,105),(a,125)])
                for t in [-1,0,1]:box(cafe,a+t*4,-68,109+4*(t==0),2,2,3)
        if j==0:
            for t in range(4):chain(ouro,[(x-13,-52+t*7,126),(x,-52+t*7,115),(x+13,-52+t*7,118)],7)
    for j in range(3):
        x=-73+j*73
        box(madeira,x,21,102,66,54,26)
        for t in S:
            a=x+t*16
            if not j:
                ball(ouro,a,22,132,25,25,36)
                for h in range(3):ring(pinho,a,22,124+h*8,12,2,True)
                for r in [-1,0,1]:line(folha,(a,22,146),(a+r*11,22,165-abs(r)*5),9,end=.22)
            else:fruta(a,19,130,verde if j==2 else laranja,31)
        for t in range(2):estojo(x,-22,8+t*21,cedro)
def arsenal():
    group('Armeiro',(-45,43,89))
    painel(-46,44,95,130,86,False)
    box(madeira,-46,21,162,132,11,8)
    for j in range(5):sabre(-93+24*j,10,102,82+7*(j==2),-10 if j>2 else 0)
    for j in range(3):
        x=-122+j*10
        tube(couro,(x,0,89),(x,0,168),4)
        tube(ouro,(x,0,163),(x,0,170),6)
        tube(prata,(x,0,170),(x,0,193),10,.04,6)
    group('Arcos e escudos',(76,46,89))
    painel(76,45,95,92,91,False)
    for j in range(2):
        x=48+j*23
        chain(cedro,[(x,31,101),(x-14,31,125),(x-16,31,152),(x,31,184)],5)
        line(creme,(x,31,101),(x,31,184),.9)
    for f,k in [(1,ouro),(.87,vinho)]:
        plaque(k,4+5*f,5,[(84+f*x,132+f*z) for x,z in [(-21,24),(0,32),(21,24),(17,-15),(0,-33),(-17,-15)]])
    box(ouro,84,3,136,5,3,46);box(ouro,84,3,143,30,3,5)
    disc(ferro,115,1,128,39,8);disc(madeira,115,-3,128,31);disc(prata,115,-6,128,12,5)
    group('Adagas',(-37,-42,89))
    bau(-99,-42,89)
    for j in range(3):
        x=-58+j*21
        line(prata,(x,-62,93),(x,-37,105),6,end=.1)
        box(ouro,x,-38,106,14,3,5)
        line(couro,(x,-36,106),(x,-24,110),5)
        box(couro,x,-40,94,20,42,8)
    for j in [0,1]:
        box(vinho,36,-52+j*19,97,52,15,15)
        for t in S:box(latao,36+13*t,-52+j*19,97,5,16,16)
        ring(couro,90,-39,96+j*7,18,7,True)
    box(ouro,90,-57,99,12,5,10)
def estaleiro():
    group('Maquetes',(0,21,89))
    painel(-88,44,94,64,79)
    barco(-88,42,98,creme,.66);barco(-88,42,137,creme,.65)
    box(couro,0,38,105,86,43,32)
    barco(0,28,121,creme,1.47)
    barco(-96,-40,89);barco(88,-24,89,rubi,1.06)
    group('Painel náutico',(90,52,94))
    painel(87,51,94,72,87,False)
    ancora(68,43,158,13);roda(96,43,158,15)
    for j in range(2):ring(areia,86,43-j*4,118,17-j*3,4)
    group('Navegação',(0,-49,89))
    rolos(-59,-43,89);mapa(-9,-39,89)
    for j in S:
        tube(chumbo,(50+j*6,-60,98),(50+j*6,-29,98),10)
        for y in [-59,-34]:tube(ouro,(50+j*6,y,98),(50+j*6,y+4,98),12)
    disc(ouro,24,-45,100,23,8);disc(branco,24,-50,100,19)
    line(rubi,(19,-52,95),(29,-52,105),3)
    group('Brasão',(0,-81,220))
    plaque(couro,-83,7,[(-25,229),(25,229),(25,202),(0,185),(-25,202)])
    ancora(0,-89,210,20)
    for s in S:
        chain(areia,[(s*(22+12*j),-83,221-26*sin(pi*j/9)) for j in range(10)],4)
        box(mar,s*137,-62,141,29,5,58)
        ancora(s*137,-66,142,12)
def barraca(folder,n,i):
    begin(folder,n)
    pano,borda=[('2538a5',ouro),(rubi,creme),(chumbo,areia),(turq,mar),(folha,ouro),('94122b',ouro),(mar,creme)][i]
    k=[madeira,cedro,madeira,madeira,cedro,couro,madeira][i]
    ferr=ferro if i in (1,2) else ouro if i in (0,5,6) else areia
    group('Estrutura')
    for s in S:
        for t in S:
            x=s*136;y=t*51
            tábua(x,y,115,16,16,226 if t>0 else 218,k)
            box(couro,x,y,8,22,22,16)
            for h in [14,78,193,217]:box(ferr,x,y,h,19,19,6)
            line(k,(x,y,178),(x,y-t*41,224),12)
            line(k,(x,y,181),(x-s*46,y,223),11)
        box(k,s*136,0,216,16,156,11)
        box(k,0,s*51,221,286,12,10)
        box(couro,s*136,0,25,12,115,10)
        box(k,0,s*51,58,277,11,9)
    for j in range(9):tábua(0,-53+j*13,5,266,13,7,k)
    # As laterais abertas e as juntas do balcão continuam visíveis por trás.
    group('Balcão',(0,-46,75))
    for b in range(10):tábua(0,-67+b*14,84,278,14,10,k if b%2 else cor(k,1.16))
    for x in [-122,0,122]:
        box(k,x,-59,41,13,13,78)
        box(couro,x,-59,6,18,18,12)
        line(k,(x,-57,50),(x+(-30 if x>0 else 30),-57,78),8)
    if i in (1,2,5,6):
        for j in range(16):
            x=-112.5+15*j
            box(cor(k,1+.12*(j%3)),x,-57,41,14.8,8,67)
        for h in [12,70]:tábua(0,-64,h,258,8,8,k)
    for s in S:
        box(ferr,s*132,-70,83,14,13,13)
        box(couro,s*132,-77,83,3,2,3)
    if i!=3:
        group('Pano frontal',(0,-75,88))
        box(borda,0,-76,66,81,4,45)
        box(pano,0,-78,68,75,4,42)
        box(pano,0,-58,89,81,40,1.4)
        if i==6:roda(0,-83,67,19)
        elif i==0:
            ring(ouro,0,-82,66,15,2)
            for t in S:line(ouro,(0,-82,66),(t*8,-82,66+t*11),5,end=.08)
        elif i==1:
            for j in [-1,0,1]:disc(creme,j*9,-82,71,13)
            box(creme,0,-82,63,25,3,12)
        elif i==2:
            for t in S:
                line(areia,(-13*t,-83,52),(11*t,-83,76),3)
                line(prata,(4*t,-83,82),(18*t,-83,68),6)
        elif i==4:
            for t in S:line(ouro,(0,-82,56),(17*t,-82,77),12,end=.18)
        elif i==5:
            for t in S:line(ouro,(0,-82,51),(26*t,-82,73),4)
    if i==3:
        for j in [-1,0,1]:estojo(76*j,-35,9,cedro)
        for j in [0,1,2]:ring(areia,0,-38,31+j*4,13,4,True)
    group('Toldo',(0,0,232))
    # Faixas contínuas com curvatura em perfil e pequenas diferenças de tingimento.
    for j in range(17):
        x=(j-8)*18
        faixa=(i in (1,3,4,6) and j%4 in (2,3)) or (i in (0,2,5) and j in [1,5,11,15])
        col=borda if faixa else pano
        z0=224+abs(j-8)**2*.047
        for t in range(11):
            y=-79+t*14
            z=z0+25*((y+79)/154)**1.55
            h=z0+25*((y+93)/154)**1.55
            # Tecido com espessura e borda contínua em Y.
            loft(cor(col,rng.choice([.94,.99,1,1.04])),[[(x-9,y,z+b),(x+9,y,z+b),(x+9,y+14,h+b),(x-9,y+14,h+b)] for b in (0,4)])
        if i in (1,3,4,6):
            box(col,x,-78,z0-6,18,5,15)
            box(creme if i==3 else col,x,-78,z0-14,16,5,3)
        else:
            box(pano,x,-78,z0-5,18,5,14 if j%2 else 7)
            box(borda,x,-79,z0-(12 if j%2 else 9),18,6,3)
    # Travessas sustentam o tecido junto à cumeeira e ao beiral.
    box(couro,0,65,243,293,11,11)
    box(k,0,-72,220,295,8,9)
    for s in S:
        for y,h in [(-77,225),(72,251)]:box(k,s*146,y,h,17,17,17)
        line(k,(s*141,74,249),(s*141,-77,224),10)
        box(k,s*136,54,232,16,15,37)
    if i in (0,1,5,6):
        for s in (S if i in (0,6) else [-1]):
            group('Lampião '+str(s),(s*137,-75,220))
            box(couro,s*137,-62,211,6,46,6)
            lanterna(s*137,-81,185)
    [mercadorias,cozinha,ferraria,pescaria,hortifruti,arsenal,estaleiro][i]()
    save(-17,14)
for i,n in enumerate(['comerciante','padeiro','ferreiro','pescador','alimentos','armas','navios']):run('barracas',f'0{i+1}_barraca_'+n,barraca,i)
