"""Retratos articulados em repouso. Origem sob os pés, frente em -Y."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from formas import *
nomes='makino higuma woop_slap boodle kaya ninjin piiman tamanegi'.split()
for i,n in enumerate(nomes):
    begin('aldeoes',f'{i+1:02}_{n}',[1,1.12,.99,1.05,1,.78,.76,.78][i])
    mulher=i in (0,4);menino=i>=5
    pele1=['ffd1aa','e5925e','f8b984','e6a172','ffdbbe','ffbc7a','fdba79','ffce93'][i]
    roupa=['77333a','49281f','d18c2b','6d1e33','f9f3f5','f5deba','447a31','ec9e28'][i]
    perna=['4b2636','302530','6a653e','e6bd8e','eee9f8','543121','ae7434','6e4025'][i]
    cabelo=['152e24','21181b','c4abab','ede2d7','ffdf89','de521c','4a791a','f8cd79'][i]
    claro=cor(cabelo,1.17)
    manga='ffedde' if i==0 else roupa
    h=138 if not menino else 124
    w=[35,39,33,41,35,43,44,43][i]
    d=w*.84
    cintura=77 if not menino else 65
    ombro=h-30
    l=[31,45,34,48,30,34,40,34][i]
    group('Quadril',(0,0,cintura))
    box(perna,0,0,cintura-5,l,24,14)
    for s in S:
        x=(l*.30+1)*s
        lado='D' if s<0 else 'E'
        group('Coxa '+lado,(x,0,cintura),'Quadril')
        m=13 if mulher else l*.49
        body(perna if not mulher else pele1,(31,x+s*2,0,m+3,18),(cintura,x,0,m,18))
        if i in (3,6):box(cor(perna,1.2),x+s*2,0,34,m+4,19,6)
        group('Canela '+lado,(x+s*2,0,32),'Coxa '+lado)
        box(perna if i==1 else pele1,x+s*2,0,21,m*.68,12,27)
        group('Pé '+lado,(x+s*2,0,9),'Canela '+lado)
        box(sola,x+s*2,-3,1.5,m,22,3)
        box(pele1 if i==2 else cafe,x+s*2,-3,6,m,22,8)
        if i==2:
            box(couro,x+s*2,-2,9,m+1,6,5)
            for j in range(2):box(cafe,x+s*2,0,21+j*5,m*.72,13,2)
        elif not mulher:
            box(sola,x+s*2,0,13,m*.93,15,13 if i!=3 else 29)
    group('Tronco',(0,0,cintura),'Quadril')
    body(roupa,(cintura-2,0,0,l+4,24),(ombro-9,0,0,l+5,27),(ombro+5,0,0,l,23))
    box(pele1,0,0,h-22,15,16,14)
    plaque(pele1,-13,2,[(-10,ombro+5),(10,ombro+5),(0,ombro-10)])
    if mulher:
        body(perna,(18,0,0,53,41),(cintura-1,0,0,33,25))
        if i==0:
            body('ffe8dd',(37,0,-17,34,5),(78,0,-11,29,4))
            for s in S:line('ffeddd',(s*13,-11,ombro+4),(s*8,-14,ombro-16),4,2)
        else:
            body('bdc3db',(24,0,0,52.8,40.8),(30,0,0,51,39))
            box('d9d8f3',0,-13,ombro-12,30,3,5)
        box('c9c9de' if i else '5b252b',0,0,cintura+3,36,27,8)
    if i in (1,3):
        for s in S:
            body(roupa,(25,23*s,0,16,36),(cintura,19*s,0,10,26),(ombro,21*s,0,11,26))
            line(roupa,(s*25,-1,29),(s*27,-2,74),8,34)
            line(cor(roupa,1.24),(s*20,-13,103),(s*19,-19,27),4,3)
            for j in range(5):box(ouro,s*17,-16,44+j*13,4,4,5)
            line(cor(roupa,1.28),(s*23,-11,114),(s*12,-16,87),10,5)
        box(roupa,0,14,68,47,7,78)
        if i==1:
            plaque(pele1,-15,3,[(-12,115),(13,115),(11,88),(-12,88)])
            line(couro,(-6,-17,108),(1,-17,94),1.2)
            box(vinho,0,0,82,40,33,15)
            box(rubi,0,-17,84,38,3,5)
            line(vinho,(12,-17,86),(17,-21,49),10,5)
            group('Sabre',(21,-20,81),'Tronco')
            line(preto,(21,-20,81),(32,7,24),7)
            line(couro,(21,-20,81),(13,-26,103),5)
            box(ouro,21,-20,81,15,8,4)
            box(ouro,13,-26,103,6,6,5)
        else:
            body('293729',(58,0,-9,33,13),(106,0,-8,30,13))
            for z in range(67,99,10):box(ouro,0,-17,z,4,2,4)
            for j in range(3):box(branco,0,-19,110-j*5,22-j*4,7,6)
            for s in S:
                box(ouro,s*27,0,110,22,28,6)
                for j in range(5):box(luz,s*(18+j*4),-13,105,3.3,5,9)
    if i==2:
        box(cafe,0,-13,92,10,4,33)
        for s in S:
            for j in range(3):
                x=s*(11+j%2*3);z=83+j*9
                for w1,h1 in [(7,3),(3,7)]:box(creme,x,-14,z,w1,2,h1)
        group('Bengala',(8,-20,72),'Tronco')
        tube('784327',(8,-20,0),(8,-20,73),5)
        box(couro,8,-20,73,17,6,5)
    if menino:
        box(couro if i!=5 else areia,0,0,65,l+5,26,5)
        if i==5:
            line(areia,(6,-15,68),(10,-17,48),5)
        if i==7:
            for s in S:box('35304b',s*15,0,79,10,28,32)
            line('493238',(17,-16,99),(-16,-16,59),6,4)
        if i==6:
            for s in S:box(ouro,s*16,-14,61,6,4,8)
    for s in S:
        x=s*(l/2+5);b=(x,0,ombro-1)
        mid=(x*1.18,-5,ombro-24)
        hand=(x,-10,ombro-42)
        if mulher or i==2:hand=(4*s,-21,72)
        if i==3 and s==-1:hand=(-20,-29,91)
        if i==5:mid=(x*1.49,-2,78);hand=(x,-13,66)
        if i==6:hand=(-s*14,-21,83+s*3)
        if i==7 and s==1:mid=(29,-5,84);hand=(41,-10,103)
        group('Braço '+str(s),b,'Tronco')
        ball(manga if i!=5 else pele1,*b,15,15,14,8)
        ball(manga if i in (1,3) else pele1,*mid,11,12,11,8)
        line(manga if i!=5 else pele1,b,mid,14 if i!=3 else 19,15)
        line(cor(manga,1.1) if i!=5 else pele1,b,V(b).lerp(V(mid),.53),16,17)
        group('Antebraço '+str(s),mid,'Braço '+str(s))
        line(pele1 if i not in (1,3) else manga,mid,hand,10 if i not in (1,3) else 16)
        if i in (1,3,5,7):line(cafe if i!=3 else creme,V(mid).lerp(V(hand),.59),V(mid).lerp(V(hand),.87),14 if menino else 18)
        group('Mão '+str(s),hand,'Antebraço '+str(s))
        box(pele1,*hand,12,12,13)
        for j in range(3):box(pele1,hand[0]+(j-1)*3.65,hand[1]-5,hand[2],3.4,4,9)
    group('Cabeça',(0,0,h-19),'Tronco')
    box(pele1,0,0,h,w,d,36)
    y=-d/2
    for s in S:
        box(pele1,s*w/2,0,h-6,5,8,10)
        x=s*w*.22
        box(branco,x,y-.2,h,9 if mulher else 7,1,8)
        box(tinta,x-s,y-1,h,6 if mulher else 4,1,8)
        box(neve,x-s-1,y-1.7,h+2,1.9,.6,2)
        line(cafe,(x-s*5,y-1.5,h+(7 if mulher or i==7 else 4)),(x+s*5,y-1.5,h+6+(-1 if mulher or i==7 else 3)),1.6 if mulher else 2.7)
        if i in (2,7):
            for t in S:
                box(preto,x+t*7,y-3,h,2,3,15)
                box(preto,x,y-3,h+t*6.6,14,3,2)
            box(preto,0,y-3,h,7,3,2)
        if mulher or menino:box('f38e78',x*1.36,y-.6,h-6,5,1,1.5)
    if i in (1,2,3):box(cor(pele1,.94),0,y-2,h-4,6,5,5)
    if i==1 or menino and i!=6:
        box('71282c',0,y-1,h-10,17,3,8)
        box(branco,0,y-3,h-8,16,1,3)
        box(rosa,0,y-3,h-12,10,1,2)
    else:chain(cafe,[(-4,y-1,h-9),(0,y-1,h-10),(4,y-1,h-9)],1)
    if i==1:
        line(bronze,(-6,y-2,h+16),(-11,y-2,h+5),1.6)
        for x in range(-12,13,4):box(preto,x,y-1,h-16,2,2,4)
    if i in (2,3):
        for s in S:
            line(cabelo,(0,y-4,h-6),(s*15,y-5,h-10),7,5)
            for j in range(3):box(claro,s*(6+j*4),y-1,h-18,6,7,12-j*2)
        box(cabelo,0,y-1,h-20,17,7,8)
    group('Cabelo',(0,1,h+10),'Cabeça')
    box(cabelo,0,5,h+12,w+4,d-4,20)
    box(cabelo,0,0,h+18,w+3,d+4,10)
    if i in (0,1,4):
        for s in S:
            for j in range(3):
                line(cabelo if j%2 else claro,(s*(10+j*3),-8,h+19),(s*(17+j*2),-10+j*6,h-[11,5,34][[0,1,4].index(i)]-j*3),8,12)
        if i==4:
            for j in range(-3,4):
                line(cabelo if j%2 else claro,(j*5,11,h+18),(j*7,17,h-50+abs(j)*4),10,11)
        if i==0:
            for j in range(6):box(laranja if j%2 else 'ffb035',0,1+3*j,h+23-1.05*j*j,39+j*2,11,10)
            box('f79d2a',0,4,h+20,42,28,9)
            box(laranja,0,20,h-12,17,14,13)
    if i==2:
        for j in range(6):box(vinho if j%2 else branco,0,0,h+11+j*4,42-j*3,37-j*2,4.1)
    if i==3:
        for j in range(-4,5):ball(claro if j%2 else cabelo,j*5,-4,h+20-abs(j)*2,13,22,14,7)
        for s in S:
            for j in range(4):ball(cabelo,s*(19+j*2),4,h+13-6*j,15,23,15,7)
    if menino:
        for j in range(-4,5):
            if i==5:line(cabelo if j%2 else 'fa7929',(j*5,-4,h+10),(j*7,-2,h+29+7*cos(j*3)-abs(j)*2),9,18,end=.76)
            else:ball(claro if j%2 else cabelo,j*5,0,h+16-j*j*.59,13,d+7,20,8)
        if i==6:chain(verde,[(0,0,h+22),(4,0,h+36),(10,0,h+38)],8)
        if i==7:
            for s in S:line(creme,(0,0,h+24),(s*7,0,h+36),6)
    save(14,6)
