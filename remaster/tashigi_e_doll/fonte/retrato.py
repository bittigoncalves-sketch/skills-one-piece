"""Tashigi. Aro chanfrado, haste com dobradiça, costeletas e nuca em camadas."""
parte('Óculos • armação rubi','Head',face)
vinho='962535'
for k,suf in lados:
    # A abertura deixa a íris e as sobrancelhas visíveis.
    x=k*23
    for j in [-1,1]:
        caixa(vinho,x,-52,z+36+j*9.2,32.8,3.9,3.7,b=.12)
        caixa(vinho,x+j*15.7,-52,z+36,3.8,3.9,17,b=.095)
        caixa('cf4040',x,-54.05,z+36+j*9.2+1.15,30.3,.48,.98)
        for t in [-1,1]:
            caixa(vinho,x+j*14.7,-52,z+36+t*8.1,5.3,4,3.9,rot(0,j*t*45))
    viga(vinho,(k*39,-52,z+39),(k*48,-6,z+41),3.6,3.8)
    caixa(ouro,k*40,-54,z+39,2.7,2.1,3.5)
    caixa('f5b687',k*29,-45,z+23,12,1,2)
    caixa('673432',k*19.4,-49.2,z+31.3,9.6,.6,2)
    caixa(branco,k*20.2,-50,z+40,2.6,1.1,2.6)
caixa(vinho,0,-52,z+38,15.9,4,3.3)
caixa('cf4040',0,-54,z+39,14,.5,.75)
# Estratos acima do pescoço, com entalhes assimétricos na linha inferior.
parte('Cabelo • nuca','Head',face)
forma(sulco,(z-6,0,29,80,38),(z+32,0,25,104,61),(z+94,0,16,105,73))
forma(cabelo,(z+40,0,22,110,70),(z+88,0,4,111,86),(z+109,0,3,99,88))
caixa(mecha,0,3,z+112,78,74,11)
caixa('313557',-6,5,z+118,49,46,3.5)
for i,(x,w,baixo,alto) in enumerate([(-47,16,9,87),(-32,17,18,96),(-17,15,1,101),(0,21,11,108),(17,15,4,101),(31,15,25,93),(46,16,7,90)]):
    y=50-abs(x)*.19
    forma([sulco,cabelo,mecha,cabelo][i%4],(z+baixo,x,y-1,w-3,18),(z+baixo+20,x,y,w,24),(z+alto-6,x,y+1,w,23),(z+alto,x,y-3,w-1,19))
    caixa('333655',x-2,y+13,z+69+sin(i*2)*2,w*.67,2.1,5)
    caixa('292e50',x+2,y+12,z+64+sin(i*2)*2,w*.47,2,6)
for k,_ in lados:
    forma(mecha,(z+4,48*k,20,9,35),(z+22,53*k,23,15,38),(z+82,51*k,22,17,50),(z+100,47*k,14,13,60))
    caixa(cabelo,k*59,23,z+43,11,32,49)
    parte('Cabeça','Head',face)
    caixa(pele,k*50,-8,z+30,10,23,28,b=.13)
    caixa('eca17a',k*55,-8,z+31,2,12,15)
    parte('Cabelo • nuca','Head',face)
    lateral=k*49
    forma(cabelo,(z-4,k*44,-32,7,14),(z+27,k*47,-31,12,21),(z+74,lateral,-25,14,36),(z+95,lateral,-19,15,42))
    lateral=k*54
    caixa(mecha,lateral,-17,z+73,9,32,52)
    caixa('313557',k*59,-16,z+76,1.6,23,5)
parte('Cabelo • franja','Head',face)
caixa(cabelo,0,-32,z+97,92,38,23)
# Risca deslocada, duas pontas compridas emolduram o centro da testa.
for i,(x,w,h) in enumerate([(-44,14,46),(-31,14,71),(-20,9,57),(-9,11,94),(5,16,79),(13,8,56),(24,14,65),(36,11,60),(46,12,46)]):
    cor=[mecha,cabelo,mecha,sulco,cabelo,mecha,cabelo,mecha,cabelo][i]
    y=-45-(i%3)*1.35
    topo=107-abs(x)*.16
    forma(cor,(z+h,x,y,w-1,16),(z+min(h+10,topo-2),x,y,w,20),(z+topo,x-1.4,y+2,w+1,19))
    if i not in (3,5):
        caixa('343858',x-1,y-10.2,z+topo-13,w*.67,1.45,4.7)
