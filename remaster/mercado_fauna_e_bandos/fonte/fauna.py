"""Fauna das três pranchas. Grupos articuláveis com pivôs no corpo, patas e asas."""
def olhos(x,y,z,r,angry=True,iris=cafe):
    for s in S:
        box(creme,s*x,y,z,1.5*r,2,r)
        box(iris,s*(x-.1*r),y-1,z,.74*r,1,.92*r)
        box(tinta,s*(x-.12*r),y-1.58,z,.45*r,.58,.79*r)
        box(neve,s*(x-.23*r),y-2,z+.22*r,.2*r,.4,.18*r)
        if angry:line(cafe,(s*(x-r),y-2,z+.15*r),(s*(x+r),y-2,z+.94*r),r*.41,r*.5)
def javali(folder,n,i):
    begin(folder,n,[1.06,.76,.48][i])
    k=['56312a','a04629','ce7835'][i];m=['372126','6d2d22','91441c'][i]
    group('Lombo',(0,0,54))
    body(k,(31,0,2,41,67),(45,0,0,62,94),(70,0,0,68,101),(88,0,-9,54,76),(94,0,-16,35,46),c=.23)
    for s in S:
        for j in range(4 if i!=2 else 0):
            y=25-j*14
            line(cor(k,1.27),(s*30,y,79),(s*34,y-7,62),4,5)
            line(cor(k,1.18),(s*33,y-7,62),(s*29,y-1,49),3,4)
        if i==2:
            for h in [56,68]:box(m,s*32.6,0,h,4,61,5)
        for t in S:
            y=t*30
            group(('Dianteira ' if t<0 else 'Traseira ')+str(s),(s*19,y,52),'Lombo')
            body(k,(9,s*22,y,14,17),(32,s*21,y+2,19,22),(52,s*19,y,24,24))
            box(m,s*22,y,12,15,19,8)
            for u in S:box(sola,s*22+u*4,y-2,4.5,7.6,20,9)
    group('Cauda',(0,46,66),'Lombo')
    chain(k,[(0,45,68),(0,59,65),(0,64,49),(0,60,45)],6)
    group('Cabeça',(0,-34,63),'Lombo')
    body(k,(32,0,-48,32,33),(52,0,-52,62,51),(75,0,-50,63,49),(89,0,-45,52,37))
    for s in S:
        plaque(m,-53,11,[(s*17,80),(s*36,95),(s*35,76),(s*19,70)])
        plaque('d3735b',-59,2,[(s*22,80),(s*32,89),(s*32,78),(s*22,75)])
        if i!=2:
            a=(s*14,-77,50);b=(s*28,-79,53);c=(s*35,-78,63)
            line(creme,a,b,12);line('ffe5be',b,c,13,end=.76)
            line(branco,c,(s*33,-74,83 if not i else 71),10,end=.23)
            ball(creme,*c,10)
            ball(creme,*b,12)
    olhos(11,-76.5,67,6.8 if i!=2 else 8,i!=2)
    box(cor(k,1.22),0,-77,53,31,14,20)
    box('c15a4d',0,-86,51,28,9,18)
    for s in S:box('6b2928',s*6,-91,51,4.9,1.5,10)
    group('Crista',(0,-21,85),'Lombo')
    for j in range([6,5,2][i]):
        y=-46+j*15;z=88-j*j*.78
        body(m,(z-10,0,y,36,24),(z+7,0,y+3,29,23),(z+17-i*4,0,y+16,24,6))
    if i==0:
        group('Coroa de esmeralda',(0,-59,86),'Cabeça')
        box(latao,0,-58,88,36,24,9)
        box(ouro,0,-71,88,37,4,8)
        for x in [-16,-8,0,8,16]:
            body(ouro,(91,x,-70,7,5),(99 if abs(x)!=8 else 95,x*1.07,-70,4,4))
        box('23bb5e',0,-74,91,6,4,9)
        box('8bf295',-1,-76,93,2,1,3)
    save(34)
def fera(folder,n,tigre):
    begin(folder,n,1.12 if tigre else 1)
    k='d07629' if tigre else 'b6672e'
    group('Tronco',(0,0,66))
    body(k,(42,0,0,23,65),(52,0,1,40,88),(74,0,0,43,91),(84,0,1,29,75))
    box(creme,0,-3,48,31,68,14,.26)
    for s in S:
        for t in S:
            y=t*31
            group('Pata %d %d'%(s,t),(s*14,y,65),'Tronco')
            w=18 if tigre else 10
            body(k,(10,s*16,y, w*.81,w),(34,s*16,y+t*5,w,w),(52,s*15,y,w*1.22,w*1.25),(71,s*13,y,w*1.14,w*1.42))
            box(creme if tigre else sola,s*16,y-4,6,w*1.12,w*1.5,12)
            if tigre:
                for j in [-1,0,1]:box(branco,s*16+j*6,y-16,5,5.7,6,10)
                for j in [30,47]:box(cafe,s*16,y+t*(4 if j==30 else 1),j,18.7 if j==30 else 22,19.4 if j==30 else 22,5)
            else:
                body(areia,(10,s*16,y,9,10),(29,s*16,y+t*4,10.4,11.2))
        group('Pelagem '+str(s),(s*18,0,62),'Tronco')
        for j in range(5):
            y=-28+13*j
            if tigre:
                # A listra acompanha as três seções do dorso sem formar espinhos.
                z=53+j%2*8
                body(cafe,(z,s*(19+.07*(z-52)),y-1,3,1.3),
                     (74,s*20.5,y+3,3,6),(84.25,s*13.5,y+1,3,5))
                box(cafe,s*7.2,y+1,84,14.5,5,.55)
            else:box(creme,s*20.5,y,65+(j%2)*8,2.8,5,6)
    group('Cauda',(0,40,69),'Tronco')
    if tigre:
        for j in range(8):line(k if j%2==0 else cafe,(0,40+j*9,68-6*j),(0,49+j*9,62-6*j),11)
    else:line(creme,(0,40,66),(0,53,85),12,end=.6)
    h=82 if tigre else 114
    group('Pescoço',(0,-31,63),'Tronco')
    line(k,(0,-31,55),(0,-47,h),32 if tigre else 23)
    line(creme,(0,-45,53),(0,-56,h),15)
    group('Cabeça',(0,-43,h),'Pescoço')
    box(k,0,-51,h,46 if tigre else 32,38,39 if tigre else 30,.2)
    for s in S:
        box(cafe if tigre else k,s*19,-46,h+16,13,11,16)
        box('f99c77',s*19,-52,h+16,8,3,10)
        if tigre:
            box(creme,s*14,-63,h-6,16,20,16)
            for j in range(3):line(cafe,(s*(4+j*4),-70,h+10+j*3),(s*(8+j*3),-48,h+19),4)
            line(cafe,(s*24,-62,h+9),(s*20,-70,h-5),6)
            line(branco,(s*10,-83,h-9),(s*10,-83,h-19),5,end=.18)
        else:
            group('Galhada '+str(s),(s*9,-50,h+10),'Cabeça')
            chain(areia,[(s*9,-50,h+10),(s*11,-50,h+27),(s*29,-50,h+36),(s*29,-50,h+57)],6)
            for a,b in [((11,27),(11,44)),((22,34),(22,47)),((29,44),(38,49)),((38,49),(38,55))]:
                line(creme,(s*a[0],-50,h+a[1]),(s*b[0],-50,h+b[1]),5)
    group('Cabeça')
    olhos(10 if tigre else 9,-70,h+3,6,tigre)
    box(creme,0,-74,h-6,29 if tigre else 18,20,12)
    box(cafe,0,-84,h-3,12,6,6)
    box('6d2f2c',0,-78,h-13,17,8,4)
    save(42)
def ave(folder,n,voo):
    begin(folder,n,.76)
    z=31 if voo else 0
    group('Peito',(0,0,z+25))
    ball(branco,0,1,z+26,30,42,29)
    line(branco,(0,13,z+25),(0,39,z+18),15,10,.58)
    for s in S:
        group('Pé '+str(s),(s*7,0,z+16),'Peito')
        line(laranja,(s*7,0,z+16),(s*7,10*voo,z+3),3)
        for j in [-1,0,1]:
            if voo:line(laranja,(s*7,10,z+4),(s*7+j*3,15,z-2),2)
            else:box(laranja,s*7+j*3,-4,1.6,3,11,3.2)
        group('Asa '+str(s),(s*12,0,z+30),'Peito')
        if voo:
            line(branco,(s*10,1,z+26),(s*39,0,z+54),15,18,.8)
            for j in range(6):
                a=(s*(14+4*j),4,z+23+5*j)
                b=(s*(31+j*5),5,z+13+7*j)
                c=(s*(40+j*5),5,z+8+9*j)
                line(prata,a,b,9,15)
                line(aco,b,c,8,12,.69)
        else:
            for j in range(4):line(prata if j<2 else aco,(s*12,-8+6*j,z+32-j*3),(s*15,16+5*j,z+24-3*j),10,13,.6)
    group('Cabeça',(0,-10,z+36),'Peito')
    ball(neve,0,-12,z+43,24,24,25)
    olhos(6,-23,z+44,3,voo)
    box(laranja,0,-28,z+40,11,13,6)
    group('Quepe',(0,-11,z+53),'Cabeça')
    box(mar,0,-11,z+55,29,28,8,.28)
    box(preto,0,-23,z+51,23,13,2)
    ancora(0,-26,z+55,3.6)
    group('Correio',(0,-23,z+36) if voo else (11,-13,21),'Cabeça' if voo else 'Peito')
    if voo:
        box(creme,0,-34,z+35,33,12,6)
        for j in [-1,1]:
            box(couro,0,-40,z+35+j,29,1,.5)
            for a in range(4):box(aco,j*8,-37+a*2,z+38,11,1,.6)
    else:
        line(cedro,(-10,-14,40),(11,-22,21),4)
        box(madeira,10,-19,19,18,10,15)
        box(pinho,10,-24,22,19,3,8)
        box(ouro,10,-26,19,4,2,4)
        tube(creme,(12,-20,24),(18,-20,33),6)
    save(-31,12)
def ancora(x,y,z,r):
    ring(ouro,x,y,z+.64*r,.21*r,.18*r,n=8)
    line(ouro,(x,y,z+.48*r),(x,y,z-.8*r),.19*r)
    box(ouro,x,y,z+.24*r,r,.22*r,.17*r)
    for s in S:chain(ouro,[(x,y,z-.78*r),(x+s*r*.68,y,z-.37*r),(x+s*r*.72,y,z)],.19*r)
def macaco(folder,n,i):
    begin(folder,n,[.65,.91,.87,1.1][i])
    k=['894325','b84326','70412a','763820'][i];m=cor(k,.75)
    cloth=[verde,rubi,verde,'1e5e51'][i]
    h=[73,94,90,112][i]
    group('Tronco',(0,0,44))
    w=[28,51,31,45][i]
    body(k,(35,0,3,25,25),(h-27,0,-3,w,32),(h-12,0,-6,w*.89,25))
    box('db9266',0,-16,h-27,w*.57,10,25)
    group('Cauda',(0,11,41),'Tronco')
    pts=[(0,11,41),(-18,30,39),(-39,32,53),(-49,30,81),(-42,27,98),(-29,24,101)]
    chain(k,pts,10)
    for p in pts[1:-1]:ball(k,*p,11)
    for s in S:
        group('Perna '+str(s),(s*9,0,40),'Tronco')
        a=(s*11,2,42);b=(s*21,-6,25);c=(s*23,0,8)
        line(rubi if i==1 else m,a,b,18,end=.84)
        line(k,b,c,14,end=.79)
        box(k,s*23,-4,5,17,20,10)
        for j in range(3):box('e7a679',s*23+(j-1)*5,-14,4,4.9,9,8)
        group('Braço '+str(s),(s*w*.41,-5,h-18),'Tronco')
        p=(s*w*.42,-5,h-18)
        q=(s*(w*.5+10),-7,h-29)
        a=[(s*23,-24,8),(s*35,-24,37),(s*18,-27,55),(s*36,-24,78)][i]
        line(k,p,q,20 if i==1 else 14,end=.9)
        line(creme if i==1 else k,q,a,17 if i==1 else 12)
        box('eba274',*a,15,14,15)
        for j in [-1,0,1]:box('d8885d',a[0]+4*j,a[1]-7,a[2]-2,4,4,9)
        if i==3:
            ball(cloth,*p,25,25,20)
            box(ouro,p[0],-6,h-20,25,24,4)
    group('Cabeça',(0,-6,h-13),'Tronco')
    box(k,0,-9,h,35,32,34,.2)
    box('edaa79',0,-23,h-2,30,10,21)
    for s in S:
        box('d78259',s*19,-10,h,10,9,15)
        box('a54c34',s*20,-15,h,6,3,10)
        line(k,(s*5,-9,h+13),(s*5,5,h+24),12,15,.6)
    olhos(7,-28,h+1,5)
    box('ffc08b',0,-30,h-7,26,13,11)
    for s in S:box(m,s*3,-37,h-4,2,1,1.5)
    box(cafe,0,-37,h-9,17,1,2 if i else 6)
    if not i:box(branco,0,-38,h-8,13,1,3)
    group('Equipamento',(0,0,44),'Tronco')
    if i in (0,2):
        line(cloth,(13,-21,h-12),(-19,-20,38),5)
        box(verde,-19,-17,36,19,13,18)
        box(folha,-19,-24,39,21,3,10)
        box(ouro,-19,-26,36,6,2,6)
        if i==2:
            box('217870',0,-10,h+12,39,34,7)
            for j in S:line('217870',(-16,0,h+12),(-35,1,h+j*8+5),7,end=.65)
            tube(madeira,(-19,-33,56),(41,-44,47),13,1.7)
            for j in range(2):
                tube(ouro,(-18+j*53,-33-j*10,56-8*j),(-13+j*53,-34-j*10,55-8*j),17+8*j)
            tube(ouro,(39,-44,47),(44,-45,46),25)
            tube(cafe,(44,-45,46),(44.6,-45.1,45.9),18)
            box(latao,12,-37,51,4,19,18)
    if i==1:
        box(rubi,0,0,42,39,34,11)
        box(vermelho,0,-18,42,13,7,10)
        for s in S:line(rubi,(0,-20,41),(s*10,-21,21),8)
    if i==3:
        body(cloth,(47,0,0,33,32),(85,0,-5,46,33))
        box(ouro,0,-2,51,40,39,6)
        box(latao,0,-22,51,10,4,9)
        ball(cloth,0,-9,h+12,40,36,22)
        box(ouro,0,-9,h+10,41,38,5)
        line(rubi,(0,-9,h+21),(0,6,h+34),9);line(rubi,(0,6,h+34),(0,20,h+22),10)
        group('Lança',(-36,-27,78),'Braço -1')
        tube(couro,(-36,-28,0),(-36,-28,134),5)
        tube(ouro,(-36,-28,127),(-36,-28,134),9)
        tube(prata,(-36,-28,134),(-36,-28,158),16,.03,6)
        group('Escudo',(36,-30,78),'Braço 1')
        for a,k in [(1,ouro),(.87,cloth)]:
            plaque(k,-32-3*(1-a)/.13,5,[(31+a*x,59+a*z) for x,z in [(-21,29),(21,29),(24,23),(20,-10),(0,-34),(-20,-10),(-24,23)]])
        chain(ouro,[(20,-39,57),(29,-39,56),(37,-39,62),(42,-39,73)],6)
    save(23 if i==2 else -29)
for j,k in enumerate(['rei','adulto','filhote']):run('javalis',f'0{j+1}_javali_'+k,javali,j)
for j,k in enumerate(['coletor','lutador','atirador','sentinela']):run('macacos',f'0{j+1}_'+k,macaco,j)
for j,k in enumerate(['tigre','cervo','gaivota_correio','gaivota_em_voo']):run('montanha_e_correio',f'0{j+1}_'+k,fera if j<2 else ave,j in (0,3))
