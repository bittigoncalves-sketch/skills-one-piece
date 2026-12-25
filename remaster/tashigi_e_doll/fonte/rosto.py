"""Rostos e mechas escalonadas das duas fichas."""
z=queixo
cabelo='1b1721' if doll else '1c203c'
mecha='25212b' if doll else '272b49'
sulco='110e16' if doll else '13162e'
face='01 • Rosto'
parte('Pescoço','Neck',face)
caixa(pele,0,0,z-13,32,33,38)
parte('Cabeça','Head',face)
forma(pele,(z,0,-4,71,69),(z+7,0,-4,86,81),(z+86,0,-3,88,83))
for k,suf in lados:
    caixa(pele,k*46,-7,z+31,13,22,27,b=.095)
    caixa(sombra,k*50,-9,z+32,6,12,15)
parte('Expressão','Head',face)
for k,suf in lados:
    x=k*21
    caixa(branco,x,-45.5,z+36,26,3,14)
    caixa('2b56a7' if doll else '35212b',x-k*1.8,-47.6,z+36,11.5,2.8,14.4)
    caixa(tinta,x-k*1.45,-49.1,z+37.2,6.7,1.3,10.4)
    caixa(branco,x-3.3,-50,z+40.5,3.2,1,3)
    viga(tinta,(x-k*12,-49,z+41),(x+k*14,-49,z+45),3.2,2.4)
    viga(tinta,(k*10,-49,z+47),(k*33,-49,z+53),3.7,3)
caixa('ffcdad',0,-45.2,z+23,6,4,7)
recorte('a33342' if doll else '924b45',[(-10,z+10),(-6,z+13),(5,z+13),(10,z+10),(4,z+11),(-5,z+11)],-45,2.1)
if doll:caixa('ec7469',0,-45.9,z+9.6,13,1.7,2.5)
else:
    run('retrato.py')
if doll:
    parte('Cabelo • nuca','Head',face)
    caixa(cabelo,0,17,z+55,105,78,103)
    caixa(sulco,0,22,z+14,93,62,31)
    caixa(cabelo,0,4,z+102,103,96,20)
    caixa(mecha,0,3,z+114,74,76,10)
    for k,suf in lados:
        caixa(mecha,k*38,33,z+54,25,66,100)
        caixa(cabelo,k*53,22,z+49,16,66,93)
        caixa(sulco,k*59,16,z+40,13,48,58)
        caixa(mecha,k*25,56,z+56,26,17,91)
        caixa(cabelo,k*8,55,z+45,18,19,89)
        caixa(cabelo,k*47,-9,z+51,20,63,96)
        caixa(mecha,k*56,-19,z+47,16,34,72)
        caixa(sulco,k*61,2,z+39,14,32,52)
    parte('Cabelo • franja','Head',face)
    caixa(cabelo,0,-35,z+100,91,39,17)
    franjas=[(-43,16,56),(-28,16,60),(-14,11,54),(1,20,50),(15,11,52),(26,12,61),(40,19,55)]
    for i,(x,w,h) in enumerate(franjas):
        caixa([mecha,cabelo,sulco,cabelo][i%4],x,-44-(i%3)*1.8,z+(103+h)*.5,w,22,103-h,rot(-3,2*sin(i),0))
