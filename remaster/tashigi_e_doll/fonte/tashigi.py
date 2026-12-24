"""Blazer, camisa estampada e Shigure. O eixo local +Z da peça solta aponta para o pomo."""
parte('Quadril','Torso')
caixa(calca,0,0,287,101,55,46)
caixa('231628',0,0,307,111,63,15)
caixa(ouro,0,-32,307,23,5,15)
caixa('2e2137',0,-35,307,16,2,8)
parte('Camisa','SpineMid')
forma('b33838',(315,0,-2,73,58),(382,0,-4,68,73),(441,0,-2,76,57))
viga('8e2634',(0,-33,316),(0,-41,382),3,2)
viga('8e2634',(0,-41,382),(0,-35,422),3,2)
for i,(x,z) in enumerate([(-20,342),(1,327),(20,346),(-18,374),(1,361),(20,385),(-20,410),(1,400),(20,420)]):
    y=-40.5+abs(z-382)*(.175 if z>382 else .136)
    for j in range(5):
        petala=rot(0,72*j+11*i)@Z*4.4
        disco('f6bb46',x+petala.x,y-2,z+petala.z,3.25)
    disco(marfim,x,y-3,z,2.25)
parte('Gola da camisa','Chest')
recorte(pele,[(-20,445),(20,445),(0,419)],-35,7)
for k,_ in lados:
    recorte('bd4643',[(k*23,452),(k*27,426),(0,417)],-40,7)
parte('Blazer • costas','SpineMid')
forma(casaco,(286,0,25,131,25),(344,0,20,107,27),(434,0,22,114,30),(442,0,22,99,29))
caixa(marfim,0,26,288,132,26,8)
for k,_ in lados:
    parte('Blazer • frente '+str(k),'SpineMid')
    forma(casaco,(286,k*49,0,34,74),(344,k*43,0,27,66),(410,k*46,0,31,77),(439,k*43,0,34,66))
    viga(marfim,(k*32,-38,286),(k*29,-39,437),5,5)
    caixa(marfim,k*49,-1,288,34,76,8)
    caixa(marfim,k*51,-37,317,16,5,6)
    caixa(marfim,k*34,-39,410,10,4,6)
    viga('52487b',(k*58,-34,293),(k*52,-36,402),2,2)
    caixa('655885',k*49,-39,323,21,3,2)
    disco(ouro,k*34,-42,410,3.3)
    parte('Gola de lã','Chest')
    viga(marfim,(k*18,-30,448),(k*53,-31,438),21,21)
    caixa(marfim,k*33,0,448,16,67,16)
caixa(marfim,0,29,450,81,19,17)
# Recortes das costas acompanham o tronco sem atravessar a gola.
parte('Blazer • costas','SpineMid')
for k,_ in lados:
    viga('574e80',(k*42,37,295),(k*37,34,343),3,3)
    viga('574e80',(k*37,34,343),(k*42,37,423),3,3)
    viga('373254',(0,36,398),(k*46,37,411),3.5,2)
    viga('635889',(0,37,400),(k*46,38,413),1.4,1.8)
viga('39325e',(0,38,290),(0,34,344),2,2)
viga('39325e',(0,34,344),(0,36,398),2,2)
caixa('342c55',0,34,345,92,3,11)
caixa(lapela,0,36,346,89,3,8)
for k,_ in lados:
    disco(ouro,k*37,38,346,2.7)
    parte('Blazer • frente '+str(k),'SpineMid')
    recorte('52497a',[(k*26,438),(k*50,434),(k*46,418),(k*52,414),(k*31,381)],-39,4)
    viga('fff0d4',(k*30,-42,382),(k*26,-42,435),4,3)
    viga('302c55',(k*39,-39,312),(k*57,-39,312),3,2)
    disco(ouro,k*47,-40,317,2.4)
    parte('Blazer • costas','SpineMid')
parte('Quadril','Torso')
caixa(luz,0,-35.6,311,22,2,2)
caixa(ouro,3,-36.5,307,9,1.5,1.7)
for k,_ in lados:caixa('54395c',k*20,-33,307,5,3,17)
parte('Gola de lã','Chest')
for k,_ in lados:
    viga('dfc8ac',(k*19,-33,440),(k*53,-33,430),5,18)
    viga('fff4d9',(k*20,-30,454),(k*51,-31,445),8,23)
caixa('fff4d9',0,28,455,76,21,7)
# Arma e bainha usam a mesma curva em coordenadas locais da guarda.
armas='04 • Shigure'
parte('Shigure','Weapon_R',armas)
def local(x,y,z):return boca+qi@V((x,y,z))/S
def metal(c,x,y,z,w,d,h,q=Q()):
    caixa(c,*local(x,y,z),w/S,d/S,h/S,qi@q)
metal('103e35',0,0,cabo*.5,.038,.036,cabo-.018)
for j in range(11):
    h=.025+.0228*j
    for k in [-1,1]:
        metal(luz,0,k*.018,h,.012,.002,.012,rot(0,45))
        metal('f3c565',k*.019,0,h,.002,.012,.012,rot(45))
        for lado in [-1,1]:
            # O trançado envolve o punho sem deslocar os pontos de pega.
            metal('27664b',0,k*.019,h+.0006*lado,.039,.002,.003,rot(0,33*lado))
        metal(luz,0,k*.0205,h,.011,.001,.011,rot(0,45))
metal(ouro,0,0,cabo-.009,.046,.044,.018)
metal(latao,0,0,.004,.11,.093,.014)
metal(ouro,0,0,.006,.116,.101,.008)
metal('244536#',0,0,.010,.097,.082,.003)
metal(latao,0,0,.017,.043,.04,.008)
metal(luz,0,0,.021,.044,.041,.002)
metal(latao,0,0,cabo-.019,.044,.041,.006)
for k in [-1,1]:
    for l in [-1,1]:
        metal(luz,k*.039,l*.032,.012,.008,.008,.002,rot(0,0,45))
    metal('b7771d#',0,k*.022,cabo-.010,.014,.002,.013,rot(0,45))
metal(luz,0,0,.012,.057,.05,.008)
metal(ouro,0,0,-.014,.049,.019,.029)
# Seções contínuas com nervura, bisel claro e ponta afilada.
# A linha de têmpera separa o aço polido do bisel claro. A seção
# estreita perto da ponta e respeita a curva compartilhada com a bainha.
pontos=[]
for t in np.linspace(0,1,73):
    largura=1-.145*t-.85*e(t,.905,1)
    onda=.006+.0021*sin(t*75)+.0012*sin(t*142)
    secao=[(-.021,-.002),(-.012,-.006),(onda,-.0042),(onda+.002,-.0039),(.021,0),
           (onda+.002,.0039),(onda,.0042),(-.012,.006),(-.021,.002)]
    for x,y in reversed(secao):
        pontos.append(local(fio(t).x+x*largura,y*largura,-lamina*t))
g.grid(pontos,9,73,aco)
g.cols[-650:]=[prata]+['7187a4#','b5cee1#','dbeffc#','f5feff#','f5feff#','dbeffc#','b5cee1#','7187a4#','46546d#']*72+[prata]
parte('Bainha','Torso',armas)
# Casco contínuo oco, com filetes de latão e anéis de laca verde.
def oval(w,d,b):
    return [(w-b,d),(-w+b,d),(-w,d-b),(-w,-d+b),(-w+b,-d),(w-b,-d),(w,-d+b),(w,d-b)]
def aro(t,w,d):
    return [local(fio(t).x+x,y,-(lamina+.022)*t) for x,y in oval(w,d,.005)]
verde='1e5940'
def faixa(t):
    for a,b in [(0,.066),(.324,.391),(.662,.73),(.934,1)]:
        if a<=t<b:
            return ouro if min(t-a,b-t)<.006 else verde if a<.9 else latao
    return 'faf6ed'
tiras=sorted(set([round(j/30,6) for j in range(31)]+[v for a,b in [(0,.066),(.324,.391),(.662,.73),(.934,1)] for v in (a,a+.006,b-.006,b)]))
for a,b in zip(tiras,tiras[1:]):
    cor=faixa((a+b)/2)
    for w,d,c,rev in [(.032,.021,cor,True),(.025,.012,'19392f',False)]:
        va=aro(a,w,d);vb=aro(b,w,d)
        faces=[(j,(j+1)%8,8+(j+1)%8,j+8) for j in range(8)]
        g.add(va+vb,[f[::-1] if rev else f for f in faces],c)
g.add(aro(0,.032,.021)+aro(0,.025,.012),[(j,(j+1)%8,8+(j+1)%8,8+j) for j in range(8)],ouro)
metal(ouro,fio(1).x,0,-lamina-.022,.065,.044,.012)
for k in [-1,1]:
    metal(ouro,.033*k,0,-.028,.003,.014,.014,rot(45))
