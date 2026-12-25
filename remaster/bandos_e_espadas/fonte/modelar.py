"""Bandos de East Blue. Geometria editável na escala local da prancha."""
from pathlib import Path
for lib in ['base','lotes']:
    path=Path(__file__).with_name(lib+'.py')
    exec(compile(path.read_text(),str(path),'exec'))
home=out
solo=260
colors.update(Neve='fff8ef',Ouro='f7b52d',Marinho='212b58',Jeans='314776',Azul='314e91',Vinho='74233c',Rosa='f67aad',Doce='ff9aaa',Pink='bb3367',Pessego='ffcd9b',Tranca='172828',Salvia='a6c796',Coral='da5d68',Malva='9c498d',Uva='492960',Ceu='81bfd3',Violeta='939bc8',Arenito='bb8054',Oceano='6f99ce',Gelo='b3bfd4',Roxo='7651a1',Algas='235341',Terno='201e27',Noz='503224',Preto='211c20',Mel='dc9231',Mostarda='d59b29',Linho='ece0cc',Louro='ffdc36',Areia='dfac69',Tijolo='bb5025',Marrom='8d4828',Cobalto='3b719c',Agua='2b9b9f',Ameixa='573155',Tangerina='e46414',Vermelho='cb2342')
def tint(c,x):
    n=c+str(x)
    colors[n]=''.join('%02x'%min(255,round(v*x)) for v in bytes.fromhex(colors[c]))
    return n
def b(p,c,x,v,w,h,y,d,n='Detalhe',r=.39):return B(p,n,c,x,v,y,w,h,d,r)
def pl(p,c,points,y,d=3,s=1,n='Recorte'):return P(p,n,c,points,y,d,s,.24)
def l(p,c,points,y,w=1,s=1,n='Traço'):
    for a,z in zip(points,points[1:]):line(p,n,c,[a,z],y,w,s)
def form3(p,n,c,rows,x=0,y=0):
    return form(p,n,c,[(v,x,y,w,d,min(5,w*.13,d*.15)) for v,w,d in rows],.55)
def radial(p,c,x,v,r,y,N=8,alt=1,depth=3,n='Emblema',angle=0):
    pl(p,c,[(x+sin(2*pi*i/N+angle)*r*(alt if i%2 else 1),v-cos(2*pi*i/N+angle)*r*(alt if i%2 else 1)) for i in range(N)],y,depth,n=n)
def spot(p,c,x,v,y,r,n='Botão'):
    b(p,c,x,v,r,r,y,3,n)
def patch(p,c,x,v,r,y,kind):
    if kind=='flor':
        for a in range(5):radial(p,'Vermelho',x+r*.61*sin(a*1.257),v+r*.61*cos(a*1.257),r*.41,y)
        radial(p,'Ouro',x,v,r*.26,y-1)
    elif kind=='anel':
        radial(p,'Trigo',x,v,r,y)
        radial(p,c,x,v,r*.59,y-1)
    elif kind=='onda':
        for a in range(5):
            b(p,'Marinho',x+cos(a*.68)*r*.65,v-sin(a*.68)*r*.67,5,4,y,3)
    elif kind=='coracao':
        pl(p,c,[(x+r*a,v+r*z) for a,z in [(-1,-.5),(-.55,-.86),(0,-.45),(.55,-.86),(1,-.5),(.84,.21),(0,1),(-.84,.21)]],y)
    else:radial(p,c,x,v,r,y,10 if kind=='estrela' else 18,.47)
S=[-1,1]
# olhos, ombros, cintura, barra, largura da cabeça, tronco, braço, envergadura média, afastamento e largura da perna
dados=[
('Pele','Neve','Pele','Jeans','Ouro',41,79,136,207,36,69,24,110,26,43),
('Pessego','Tranca','Pessego','Neve','Ceu',37,75,124,226,41,41,13,104,17,29),
('Pessego','Preto','Pessego','Linho','Ouro',46,77,121,196,31,36,11,105,11,18),
('Pessego','Rosa','Neve','Marinho','Neve',78,117,168,222,57,56,14,83,15,25),
('Pele','Preto','Pele','Noz','Palha',57,110,155,219,48,52,15,89,20,31),
('Pessego','Louro','Terno','Terno','Terno',47,91,149,226,49,60,20,97,14,24),
('Violeta','Preto','Violeta','Noz','Folha',25,73,128,196,36,64,16,137,22,34),
('Gelo','Preto','Gelo','Azul','Linho',32,74,119,200,34,62,17,135,21,32),
('Doce','Violeta','Doce','Neve','Preto',47,80,150,194,33,52,15,137,20,30),
('Ceu','Loiro','Ceu','Couro','Couro',31,77,142,201,34,48,15,136,19,30),
('Oceano','Nogueira','Oceano','Areia','Doce',40,96,157,209,43,78,19,153,24,43),
('Doce','Rosa','Doce','Linho','Roxo',52,99,157,224,42,63,20,149,19,27),
('Oceano','Preto','Oceano','Ameixa','Vinho',52,105,159,207,42,64,20,151,20,34),
('Doce','Nogueira','Doce','Areia','Azul',52,101,161,219,43,72,18,151,22,35),
('Pele','Preto','Pele','Vinho','Musgo',41,83,136,197,32,42,16,120,16,27),
('Arenito','Preto','Arenito','Linho','Oliva',30,81,157,229,59,129,26,137,38,64),
('Pele','Tangerina','Malva','Fumo','Agua',39,84,139,228,42,68,22,123,24,44)]
colors['Fumo']='39343a'
def pernas():
    p=g(root,'Quadril',0,W)
    b(p,calca,0,W+7,2*gap+leg-4,20,0,leg*.89,'Cós')
    for s in S:
        x=s*gap
        a=g(p,'Perna '+str(s),x,W)
        f=g(a,'Pé',x,244)
        vol=k in (0,15,16)
        rows=[(W,leg*.85,leg*.88),(W+14,leg,leg*.94)]
        if vol:rows.extend([(max(W+16,K-32),leg*1.19,leg),(K-12,leg*1.19,leg),(K,leg*.8,leg*.83)])
        else:rows.append((K,leg,leg*.95))
        if k in (14,16,4,8,10):rows=[(v,w,d) for v,w,d in rows]
        form(a,'Calça',calca,[(v,x+s*(v-W)*(.095 if k in (14,16,4,8,10) else .032),0,w,d,3) for v,w,d in rows],.66)
        if k in [0,1,2,4,6,8,9,12,14]:b(a,'Linho' if k in (2,4) else tint(calca,1.14),x+s*3,K-4,leg+3,10,0,leg+1,'Barra')
        if k in (10,13,15):
            for q in range(6):
                b(a,tint(calca,rnd.choice([.82,1.09])),x+rnd.uniform(-12,12),rnd.uniform(W+13,K-6),6,7,-leg*.482-.14*q,3,'Retalho')
        if k==8:
            for r in [W+10,W+30]:b(a,'Preto',x+s*2,r,leg+1,10,0,leg+1,'Listra')
        if k==15:
            for r in [-1,0,1]:b(a,tint(calca,.86),x+16*r,W+39,7,48,-leg*.48,4,'Listra')
        ankle=leg*(.39 if vol else .57)
        if k in (3,5):ankle=20
        shoe='Preto' if k in (3,5) else 'Neve' if k in (0,1) else 'Couro'
        b(a,shoe if k in [0,3,5] else skin,x,(K+245)/2,ankle,249-K,0,ankle,'Canela')
        if k==12:
            for j in range(4):radial(a,'Cobalto',x+(-1)**j*4,K+5+j*9,5,-ankle*.5-1)
        if k in [0,4,14,15,16,5]:b(f,shoe,x,241,ankle+6,17,0,ankle+7,'Cano')
        if k==0:
            for j in range(4):b(f,'Neve',x-14+j*9,219+(j%2)*3,10,12,-11,13,'Pelo')
        if k==7:
            b(f,skin,x,252,28,16,-4,32,'Pata')
            for a1 in range(4):b(f,skin,x+(a1-1.5)*8,255,7,10,-19,16,'Dedo')
        elif 6<=k<=13 or k==2:
            width=min(2*gap-2,leg+2)
            b(f,shoe,x,256,width,8,-4,35,'Solado')
            b(f,skin,x,248,width-4,10,-4,29,'Pé')
            for j in range(4):b(f,skin,x+(j-1.5)*(width-3)/4,249,(width-4)/4,8,-17,10,'Dedo')
            b(f,'Pink' if k==2 else 'Preto' if k==8 else 'Couro',x,244,width-1,6,-8,8,'Tira')
        else:
            sw=min(gap*2-1,ankle+13)
            x+=s*3
            b(f,shoe,x,251,sw,15,-6,ankle+18,'Sapato',1)
            b(f,tint(shoe,.61),x,258,sw+1,4,-6,ankle+19,'Sola')
def bracos(t):
    for s in S:
        for j in range(3 if k==8 else 1):
            base=T*.43
            v=A+j*20
            p=g(t,('Braço.D' if s<0 else 'Braço.E')+str(j+1),s*base,v)
            cot=(base+end-16)/2
            f=g(p,'Antebraço',s*cot,v)
            h=g(f,'Mão',s*(end-18),v)
            if j:p.rotation_euler.y=math.radians(s*j*17)
            for ob,start,stop,wt in [(p,base,cot,1.17),(f,cot,end-17,.96)]:
                c='Terno' if k==5 else skin
                loft(ob,'Antebraço' if ob==f else 'Braço',c,[[(s*x,u,solo-v+z) for u,z in profile(w/2,w/2,1.7)] for x,w in [(start,arm*wt),(stop,arm*.84)]],.48)
            if 6<=k<=13:b(f,skin,s*cot,v,13,arm+3,0,arm+3,'Cotovelo')
            b(h,skin,s*(end-9),v,19,arm+1,0,arm+2,'Mão',.77)
            if k not in (2,3,4,5):
                b(h,tint(skin,.93),s*(end-15),v+2,8,arm*.69,-arm*.44,7,'Polegar')
                if 6<=k<=13:
                    for a in [-1,1]:b(h,skin,s*(end-1),v+a*arm*.26,10,arm*.49,-2,arm,'Dedos')
            if k==4 and s==1:
                for r in range(5):b(f,'Azul' if r%2==0 else 'Neve',cot+5+r*6,v,6,arm+1,0,arm+1,'Atadura')
            if k in (3,5):
                b(p,'Neve' if k==3 else 'Terno',s*(base+10),v,24,arm+6,0,arm+6,'Manga')
                b(f,'Azul',s*(end-22 if k==5 else base+18),v,5,arm+6,0,arm+6,'Punho')
            if k in [6,7,10,11,12,13,14]:
                b(p,coat,s*(base+9),v,22,arm+10,0,arm+10,'Manga')
                if k in (6,10,11,12,13):patch(p,motif,s*(base+11),v,8,-arm/2-7,pattern)
                if k==14:b(p,'Vinho',s*(base+21),v,7,arm+10,0,arm+10,'Viés')
            if k==8:
                for a in range(4):
                    x=s*(base+9+10*a)
                    spot(p,'Creme',x,v,-9,6)
                    spot(p,'Vinho',x,v,-11,3)
            if k==12:
                for a in range(3):
                    for z in [-4,4]:radial(p,'Cobalto',s*(base+24+a*8),v+z,5,-10)
            if k==1:b(f,'Uva',s*(end-25),v,9,16,0,16,'Pulseira')
def torso():
    global coat,motif,pattern
    d=T*.62 if T<65 else 42 if T<100 else 69
    y=-d/2
    v=A;w=W
    coat={0:'Neve',1:'Uva',2:'Rosa',6:'Ouro',7:'Marinho',9:'Marinho',10:'Roxo',11:'Tangerina',12:'Linho',13:'Algas',14:'Casaca',15:'Preto'}.get(k,shirt)
    motif={6:'Marinho',10:'Rosa',11:'Tangerina',12:'Marinho',13:'Vermelho'}.get(k,coat)
    pattern={6:'sol',10:'estrela',11:'anel',12:'onda',13:'flor'}.get(k,'')
    t=g(root,'Tronco',0,W)
    waist=T*(.75 if k in (0,2,6,7,10,11,12,13) else .92)
    form3(t,'Tronco',shirt,[(v-12,T*.86,d*.88),(v+5,T,d),(v+22,T*.98,d),(w-5,waist,d*.91),(w+6,waist+2,d*.94)])
    b(t,skin,0,(E+A)/2,H*.52,A-E+5,0,H*.46,'Pescoço')
    bracos(t)
    if k in (0,1,6,9,10,11,12,13,14,15):
        for s in S:
            b(t,tint(skin,1.035),s*T*.205,v+8,T*.38,20,y+2,8,'Peitoral',1.5)
            if k!=15:
                for j in range(2 if k in [1,14] else 3):
                    b(t,tint(skin,1.055),s*T*.094,v+24+j*10,T*.17,9,y+1,5,'Abdômen',.91)
        if k==15:spot(t,'Nogueira',0,w-17,y,6)
    if k in (0,1,6,9,10,11,12,13,14,15):
        p=g(t,'Casaco',0,v)
        low={0:w+3,1:211,6:w+8,9:w+5,10:w+2,11:w+3,12:w+4,13:w+5,14:w-3,15:w-7}[k]
        half=T/2
        outer=half+(26 if k==1 else 9)
        inner=half*(.63 if k in (0,15) else .36)
        b(p,coat,0,(v-12+low)/2,T,low-v+12,-y-1,6,'Costas')
        for s in S:
            poly=[(inner,v-15),(half+2,v-11),(outer,low),(inner+(13 if k==1 else -1),low)]
            pl(p,coat,poly,y-6,11,s,'Aba')
            pl(p,coat,[(half-6,v-11),(half+2,v-10),(outer,low),(outer-9,low)],y-1,d+2,s,'Lateral')
            if k==0:
                for r in range(6):
                    b(p,'Neve',s*(23+r*2.5),v-9+r*13,16,19,y-8,12+r*.4,'Pelo',1)
                    b(p,'Linho',s*(18+r*2.5),v-1+r*13,8,11,y-11,10,'Tufo')
            if k==1:
                for r in range(5):spot(p,'Ouro',s*(13+2*r),v+20+r*19,y-7,5)
            if pattern:
                for r in range(3):patch(p,motif,s*((half+inner)/2+1+2*r),v+3+21*r,9,y-8,pattern)
            if k==9:
                for a in range(3):
                    b(p,'Azul',s*(17+a),v+5+22*a,22,11,y-6,3,'Listra')
        if k==14:
            for s in S:ln2=[(16,v-9),(0,w-4)];l(p,'Vinho',ln2,y-9,6,s)
        if k==1:
            for r in range(3):
                for a in range(-3,4):b(t,'Azul' if (a+r)%2 else 'Neve',a*7,v-25+r*8,7,8,-4,43,'Cachecol')
            for a in range(9):
                for j in range(2):b(t,'Neve' if (a+j)%2 else 'Azul',14+10*j+a*1.6,v-3+a*11,10.2,11.3,y-11,6,'Xadrez')
            for r in range(5):b(t,'Azul',23+r*4,168,2,11,y-11,5,'Franja')
        if k==6:
            radial(t,'Vinho',15,A,10,y-6,18,.72)
            radial(t,skin,15,A,5,y-7)
            spot(t,'Vinho',15,A,y-8,5)
        if k==10:patch(t,'Vermelho',0,v+11,14,y-7,'estrela')
        if k in (9,10,15):
            for a in range(-4,5):
                x=a*T*.067
                z=v-6-abs(a)*2 if k!=15 else v+12-abs(a)*5
                b(t,'Ouro' if k==15 else 'Linho',x,z,6 if k!=10 else 10,6 if k==15 else 15 if k==10 else 10,y-7,19+.2*a,'Colar')
            if k==15:
                radial(t,'Ouro',0,v+22,11,y-11)
                radial(t,'Nogueira',0,v+22,7,y-12)
    if k in (3,5,7,8,16,4):
        if k in (3,5,7):
            for s in S:
                l(t,'Linho' if k==7 else 'Marinho' if k==3 else 'Preto',[(T*.38,v-12),(T*.25,v+1),(0,v+18)],y-4,8 if k!=3 else 7,s)
                if k==3:
                    l(t,'Neve',[(21,v-12),(15,v),(0,v+15)],y-5,2,s)
                    pl(t,'Marinho',[(0,v+13),(5,v+17),(12,v+34),(1,v+30)],y-6,6,s,'Lenço')
                if k==5:
                    pl(t,'Azul',[(0,v-8),(15,v-8),(0,v+17)],y-3,5,s)
                    for r in range(3):spot(t,'Ouro',s*12,v+18+16*r,y-1,5)
                if k==7:l(t,'Linho',[(0,v+18),(12*s,w)],y-4.5-s*.33,8)
            if k==5:
                pl(t,'Preto',[(-4,v-6),(4,v-6),(2,v),(4,v+12),(0,v+18),(-4,v+12),(-2,v)],y-5,4)
                b(t,'Terno',0,w+4,57,13,0,d,'Paletó')
            if k==3:
                for r in range(3):spot(t,'Ferro',0,v+23+11*r,y-2,5)
                b(t,'Neve',0,w-3,61,17,0,d,'Barra')
        if k in [8,16]:
            for r in range(4 if k==8 else 3):
                b(t,'Preto' if k==8 else 'Ouro',0,v-4+20*r,T+1,10,0,d+2,'Listra')
        if k==4:
            b(t,'Noz',0,v+24,T,40,0,d+1,'Jardineira')
            for s in S:
                b(t,'Noz',s*15,v+5,9,37,y-1,6,'Alça')
                spot(t,'Trigo',s*15,v+5,y-5,9)
                spot(t,'Noz',s*15,v+5,y-7,5)
            bag=g(t,'Bolsa',-16,v-10)
            l(bag,'Mostarda',[(-17,v-12),(28,w+15)],y-10,7)
            b(bag,'Mel',33,w+15,26,31,y-7,17,'Bolsa')
            b(bag,'Mostarda',33,w+9,27,15,y-16,4,'Aba')
            spot(bag,'Couro',33,w+15,y-19,5)
    if k not in [3,5,8]:
        p=g(t,'Cintura',0,w)
        dep=y-(11 if k in [0,7,10,11,12,13,14,15,16] else 2)
        if k==1:dep=y-2
        b(p,band,0,w,waist+7,16,0,-2*dep,'Faixa',1.3)
        l(p,tint(band,.85),[(-waist*.46,w+2),(waist*.46,w-3)],dep-1,2)
        if k==2:b(p,'Ouro',0,w,13,10,dep-1,4,'Fivela')
        elif k==7:
            for s in S:b(p,'Linho',s*8,w,14,14,dep-3,9,'Laço')
        elif k!=9:
            for a in range(2):
                x=waist*.28+a*8; length=36+a*8
                pl(p,band,[(x-5,w-5),(x+4,w-5),(x+10,w+length),(x-3,w+length)],dep-5+a,6,n='Ponta')
    if k==2:
        p=g(t,'Capa de corações',0,v)
        for s in S:
            pl(p,'Rosa',[(20,v),(38,v-4),(71,217),(43,223)],-4,14,s,'Cetim')
            pl(p,'Vinho',[(0,v),(31,v),(65,212),(0,212)],21,6,s,'Forro')
            for r in range(4):patch(p,'Vermelho',s*(32+r*5),v+31+27*r,7,-7,'coracao')
            b(t,'Malva',s*8,v+12,18,18,y,13,'Top',2)
            b(t,'Rosa',s*33,v,18,12,-6,18,'Ombreira')
            for a in range(4):b(t,'Trigo',s*(26+a*4),v,3,7,-16,4,'Franja')
            for a in range(4):radial(t,'Neve',s*(2+a*3),v-5-a,2.2,y-7,depth=7)
        b(t,'Malva',0,v+23,33,4,0,d+3)
def cabeca():
    h=g(root,'Cabeça',0,E+H*.41)
    v=E; w=H/2; y=-H*.425
    form3(h,'Rosto',skin,[(v-H*.56,H*.91,H*.8),(v-H*.25,H,-2*y),(v+H*.39,H,-2*y),(v+H*.53,H*.82,H*.74)])
    f=g(h,'Expressão',0,v,y)
    q=H/42
    mouth=v+H*.314
    for s in S:
        b(h,skin,s*(w+1),v+6,6,11,-2,8,'Orelha')
        x=s*w*.468
        b(f,'Neve',x,v,11.6*q,7*q,y-.3,2,'Olho')
        b(f,'Folha' if k==2 else 'Tinta',x,v,3.25*q,6*q,y-1.61,1,'Íris')
        spot(f,'Branco',x+q,v-1.4*q,y-2,1.07*q)
        slope=-3 if k==3 else 1 if k==4 else 5
        l(f,'Tinta',[(3*q,v-19),(15*q,v-13)] if k==3 else [(3*q,v-3*q),(16*q,v-(3+slope)*q)],y-3,2.1*q,s,'Sobrancelha')
        if k==2:l(f,'Tinta',[(3,v-2),(10,v-3),(14,v-6)],y-3,1.8,s)
        if k==3:
            for a in range(8):
                ang=a*pi/4
                l(f,'Marinho',[(x+10*cos(u),v+10*sin(u)) for u in (ang,ang+pi/4)],y-4,2.8)
            for a in (15,18):b(f,'Coral',s*a,v+13,1,5,y-1,2)
        if k==4:
            for a in range(3):l(f,'Nogueira',[(14+a*2,v+4),(13+a*2,v+7)],y-2,.94,s)
        if k in [8,9,10,11,12,13]:
            ext=28 if k==11 else 14
            pl(h,skin,[(w-3,v-7),(w+ext,v-17),(w+ext,v+18),(w-3,v+8)],-10,7,s,'Barbatana')
            for a in [-1,0,1]:
                l(h,'Cobalto' if k!=13 else 'Coral',[(w,v+4*a),(w+ext+2,v+13*a)],-12,3,s)
    if k not in (6,8,9,10,11,12,13):
        depth=21 if k==4 else 4
        b(f,tint(skin,.94),0,v+5,5*q,6*q,y-depth/2,depth+1,'Nariz')
    if k in (0,9,10,11,13):
        c='Coral' if k!=10 else 'Pink'
        size=31 if k!=9 else 36
        x=9 if k==9 else 0
        front=y-15 if k==9 else y-6
        b(f,c,x,mouth,size,10,front/2+y/2,y-front+3,'Lábios',1)
        l(f,'Boca',[(x-size*.43,mouth+1),(x,mouth-(3 if k in (10,11,13) else 0)),(x+size*.43,mouth+1)],front-2.2,1.5)
    elif k in (6,12,4):
        b(f,'Boca',0,mouth,w*1.62,11*q,y-1,4,'Boca',1)
        if k==4:
            b(f,'Neve',0,mouth-4,28,4,y-3,3,'Sorriso')
            b(f,'Coral',0,mouth+4,19,3,y-3,3,'Língua')
        else:
            for s in S:
                for a in range(6):
                    x=w*(a-2.5)*.26
                    pl(f,'Neve',[(x-2,mouth+s*5),(x+2,mouth+s*5),(x,mouth-s*.6)],y-4,3,n='Dente')
    elif k==8:
        b(f,'Coral',0,mouth,16,18,y-6,17,'Tubo',1)
        b(f,'Boca',0,mouth,8,9,y-15,2,'Abertura')
    else:
        z=-2 if k in [2,5] else 1
        l(f,'Batom' if k==2 else 'Boca',[(-7*q,mouth+z),(0,mouth),(7*q,mouth+z)],y-2.6,1.9 if k!=2 else 2.4)
    if k==3:b(f,'Marinho',0,v,10,2.6,y-3,3,'Ponte')
    if k==5:
        l(f,'Tinta',[(-12+(.6+i*.16)*cos(i*.6),v-11+(.6+i*.16)*sin(i*.6)) for i in range(20)],y-6,1.48)
        for x in [-3,0,3]:b(f,'Tinta',x,v+22,1.4,4,y+1,5,'Barba')
    if k==6:
        p=g(h,'Nariz serrilhado',0,v+3,y)
        pl(p,skin,[(-3,v),(43,v+11),(42,v+17),(-3,v+7)],y-13,15,n='Serra')
        for a in range(7):
            x=6+a*5.6
            pl(p,skin,[(x,v+2+x*.25),(x+2,v-4+x*.25),(x+4,v+3+x*.25)],y-12,10,n='Dente da serra')
        for a in range(3):l(f,'Marinho',[(-17,v+12+a*3),(-11,v+16+a*3)],y-1,1)
    if k==8:patch(f,'Vinho',0,v-12,7,y-3,'sol')
    if k==12:
        b(f,'Preto',0,v-12,2,12,y-1,2,'Tatuagem')
        b(f,'Preto',0,v-13,9,2,y-1,2)
        pl(f,skin,[(-3,v),(4,v),(1,v+23)],y-12,14,n='Nariz')
    if k in [11,13]:
        for s in S:l(f,'Ouro' if k==11 else 'Preto',[(0,v-9),(6,v-14),(10,v-11),(13,v-15)],y-2,2,s)
    if k==15:
        for s in S:
            l(f,'Preto',[(0,v+19),(18,v+19),(26,v+8),(27,v-6)],y-2,7,s)
            l(f,'Preto',[(0,v+8),(13,v+8),(17,v+15)],y-4,4,s)
    a=g(h,'Cabelo e adornos',0,v-15)
    if k not in (8,11,15):
        ht=v-H*.62
        form3(a,'Topo',hair,[(ht-3,H*.86,H*.83),(ht+4,H+7,H+6),(v-10,H+7,H+6)])
        for s in S:b(a,hair,s*w,v-5,6,23,0,H*.8,'Têmpora')
        endhair={1:v+11,2:132,4:89,6:65,12:99}.get(k,v+8)
        b(a,hair,0,(ht+endhair)/2,H+4,endhair-ht,H*.41,H*.36,'Nuca')
        if k in (1,3,5,9):
            for r in range(7):
                x=(r-3)*w*.292
                if k==1 and x>4 or k==9 and x>0 or k==5 and x<-4:continue
                low=v+8+6*sin(r) if k!=3 else v-23+abs(x)*.65
                x2=x+(-5 if k in (1,9) else 6 if k==5 or x>0 else -6)
                pl(a,tint(hair,[.91,1.03,1][r%3]),[(x-6,ht+1),(x+5,ht+1),(x2+5,low),(x2-4,low+3)],y-7-r*.22,10,n='Franja')
        if k==1:b(a,'Salvia',15,v-12,10,18,y,6,'Lateral raspada')
        if k==6:
            for s in S:
                for r in range(6):
                    z=v+6+r*5
                    pl(a,hair,[(w-4,z-7),(w+11+3*r,z+9),(w-4,z+8)],3,17,s,'Mecha')
    if k in (0,14,11,6):
        c='Linho' if k==6 else hair if k!=11 else 'Mostarda'
        b(a,c,0,v-15,H+9,15,0,H+10,'Chapéu',1)
        if k==14:radial(a,'Folha',0,v-28,7,-6,depth=12)
        if k==0:
            for s in S:
                radial(a,'Neve',s*19,v-23,10,-8,depth=17)
                radial(a,'Doce',s*19,v-23,5,-10)
                b(a,'Neve',s*13,v-10,7,9,y,7,'Pelo')
        if k==6:
            b(a,"Linho",0,7,39,9,0,38,"Copa")
            for r in range(4):l(a,'Couro',[(-19+r*9,v-12),(-15+r*9,v-18),(-10+r*9,v-12)],-23,2)
        if k==11:
            b(a,'Rosa',0,v-12,H+4,14,0,H+3,'Testa')
            b(a,'Mostarda',0,v-22,H+12,7,0,H+9,'Aba')
            b(a,'Ouro',0,v-31,28,14,0,26,'Copa')
            b(a,'Ameixa',0,v-26,29,5,0,28,'Fita')
    if k in (2,4,10,13,16):
        for s in S:
            for r in range(7):
                z=v-21+r*(16 if k==2 else 7)
                x=s*(w+(r*5 if k==2 else 7+sin(r*.65)*7))
                if k==16:z-=11
                b(a,tint(hair,[.93,1,1.09][r%3]),x,z,18 if k!=16 else 25,22 if k==2 else 14,6,26+r*.37,'Cachos',2)
            if k==2:
                pl(a,hair,[(w-2,v),(w+4,v),(54,132),(0,132)],14,12,s,'Cabelos longos')
        if k in (10,13,16):
            for x in range(-2,3):b(a,hair,x*12,v-26-3*(x%2),15,14,0,42,'Cacho',1)
    if k==2:
        pl(a,'Neve',[(-39,24),(-29,18),(-18,23),(-13,12),(11,12),(20,22),(31,18),(41,24),(32,37),(-30,37)],-20,40,n='Chapéu')
        for r in range(8):b(a,tint('Vermelho',1-.07*(r%3)),20+26*sin(r*.34),20-10*cos(r*.42)+r*1.9,15,17,3,16+r*.5,'Pluma',1.7)
    if k==4:
        for z in range(3):
            for x in range(-3,4):b(a,'Creme' if (x+z)%2 else 'Caramelo',x*8,v-31+8*z,8,8,-4,52,'Xadrez')
        b(a,'Caramelo',36,v-12,14,11,0,15,'Nó')
        for sign in S:pl(a,'Caramelo',[(36,v-12),(46,v-12+sign*12),(41,v-12+sign*15)],-8,11)
    if k==7:
        b(a,'Preto',0,v-14,34,9,0,H+5,'Cabelo preso')
        for i in range(6):b(a,hair,10+i*5,v-18-10*sin(i*.67)+3*i,12,12,10,13,'Rabo de cavalo',1)
    if k==8:
        for i in range(-3,4):
            theta=i*.49
            pl(a,hair,[(17*sin(theta-.61),v-17*cos(theta-.61)),(41*sin(theta),v-41*cos(theta)),(17*sin(theta+.61),v-17*cos(theta+.61))],1,18,n='Espinho')
    if k in (12,13):
        if k==12:
            for s in S:b(a,'Preto',s*29,v+17,9,50,0,14,'Mecha lateral')
        else:
            for s in S:l(f,'Vinho',[(0,v-8),(7,v-11),(11,v-9),(14,v-12)],y-5,2.2,s)
        r=65 if k==12 else 48
        pl(a,'Doce',[(0,v),(10,v-r*.86),(40,v-23),(57,v-3),(38,v+22)],6,6,n='Crista') if k==12 else pl(a,'Doce',[(-4,v-22),(9,v-48),(22,v-23)],5,11,n='Crista')
        if k==12:
            for x,z in [(18,-48),(38,-28),(57,-4),(38,21)]:l(a,'Pink',[(10,v),(x,v+z)],4,3)
def personagem(i,j,n):
    global k,skin,hair,shirt,calca,band,E,A,W,K,H,T,arm,end,gap,leg,root
    k=[0,0,3,6,10,14][i]+j
    skin,hair,shirt,calca,band,E,A,W,K,H,T,arm,end,gap,leg=dados[k]
    if k==8:shirt='Neve'
    if k==7:shirt='Marinho';calca='Azul'
    root=begin(n,(2.01 if 6<=k<=13 or k in (0,15) else 1.83)/260)
    pernas();torso();cabeca()
# As lâminas seguem a ordem da referência. O gume acompanha o perfil escalonado.
def espada(j,n):
    global root
    root=begin(n,.0056)
    p=g(root,'Espada',0,221)
    cabo=g(p,'Empunhadura',0,221)
    guarda=g(p,'Guarda',0,187)
    blade=g(p,'Lâmina',0,184)
    c=['Marinho','Neve','Marinho','Couro','Vinho','Couro'][j]
    for a in range(6):
        cor='Neve' if j==2 and a%2 else tint(c,1.09 if a%2 else .95)
        b(cabo,cor,0,196+a*10,17 if j<3 else 21,10.1,0,16,'Enrolamento')
    b(cabo,'Ouro',0,253,24,12,0,21,'Pomo',.92)
    b(cabo,'Latão',0,259,17,2,0,16,'Remate')
    b(guarda,'Ouro',0,187,35 if j in (1,3,4) else 58,10,0,21,'Cruzeta',.88)
    b(guarda,'Trigo',0,182,23,3,0,18,'Anel')
    if j in (1,3,4):
        pts=[(13,185),(28,192),(27,225),(16,242),(6,244),(6,237),(13,236),(21,222),(21,196),(12,191)]
        pl(guarda,'Ouro',pts,-5,10,n='Proteção da mão')
        if j!=3:b(guarda,'Ouro',-16,180,9,16,0,19,'Gancho')
    else:
        for s in S:
            x=26*s
            b(guarda,'Ouro',x,181 if j==2 else 187,10,16,0,17,'Ponta')
            if j in (2,5):b(guarda,'Trigo',30*s,175 if j==2 else 179,15,8,0,18,'Remate')
        if j==2:
            b(guarda,'Ouro',0,174,5,33,-9,7,'Haste')
            b(guarda,'Ouro',0,156,15,15,-9,9,'Joia')
            b(guarda,'Marinho',0,156,6,6,-14,3,'Pedra')
        if j==5:
            for face in S:
                b(guarda,'Ouro',0,186,25,21,face*13,9,'Caveira',1.6)
                b(guarda,'Ouro',0,196,17,9,face*13,8,'Mandíbula')
                for x in [-6,6]:b(guarda,'Sombra',x,185,7,6,face*18,3,'Órbita')
                pl(guarda,'Escuro',[(-2,193),(0,189),(2,193)],face*18-1,3,n='Narinas')
                for x in [-4,4]:b(guarda,'Latão',x,198,1,5,face*17,2,'Dentes')
    colors.update(PrataClara='c5c6d4',Fio='e7e9f4',FerroVelho='73666a',AcoNegro='373447',GumeEscuro='625c73')
    metal=['PrataClara','PrataClara','PrataClara','FerroVelho','Ferro','AcoNegro'][j]
    edge='Fio' if j<3 else 'GumeEscuro' if j==5 else 'Reflexo'
    steps=[
    [(183,0,20),(19,0,20)],
    [(183,0,16),(116,0,16),(94,6,16),(75,11,16),(56,17,16),(38,22,16),(20,27,16),(7,31,12)],
    [(183,0,22),(20,0,22),(13,0,13)],
    [(183,0,21),(154,6,22),(131,12,24),(112,18,25),(91,24,25),(58,24,25)],
    [(183,0,21),(157,6,24),(135,12,26),(114,18,27),(93,23,29),(72,29,30),(50,31,31),(31,26,28),(19,19,22)],
    [(183,0,24),(162,6,25),(141,11,26),(118,18,27),(95,24,29),(74,28,30),(49,31,30),(29,27,28),(16,20,21)]][j]
    for i,((base,x,w),(top,_,_)) in enumerate(zip(steps,steps[1:])):
        r=w*.26
        b(blade,tint(metal,1-.044*(i%2)),x-r/2,(base+top)/2,w-r,base-top,0,10,'Dorso')
        loft(blade,'Gume',edge,[[(x+w/2-r,-5,solo-z),(x+w/2,-1,solo-z),(x+w/2,1,solo-z),(x+w/2-r,5,solo-z)] for z in (base,top)],.21)
    v,x,w=steps[-1]
    if j!=1:
        x,w=steps[-2][1:] if j!=2 else (0,13)
        pl(blade,edge,[(x-w/2,v+.5),(x+w/2,v+.5),(x if j in (0,2) else x-w/2,3 if j!=3 else 40)],-5,10,n='Ponta')


for arg in args or list(map(str,range(6))):
    i=int(arg)
    out=home/lotes[i];out.mkdir(exist_ok=True)
    for j,n in enumerate(nomes(i)):
        if i:personagem(i,j,n)
        else:espada(j,n)
        if i==3 and j==2:
            # Incorporar a inclinação dos seis braços sem perder seus pivôs.
            bpy.context.view_layer.update()
            matrices=[(o,o.matrix_world.copy()) for o in bpy.context.scene.objects]
            for ob,m in matrices:
                if ob.data:ob.data.transform(m.to_3x3().to_4x4())
                ob.rotation_euler=(0,0,0)
                ob.location=m.translation-(next(t.translation for a,t in matrices if a==ob.parent) if ob.parent else Vector())
        save(350,(0,0,130),-12 if not i else 0,4)
        print('OK',n,flush=True)
