"""Personagens em T. O eixo frontal aponta para -Y. As medidas seguem as pranchas reduzidas para 720 x 480."""
from pathlib import Path
for lib in ['base','lotes']:
    src=Path(__file__).with_name(lib+'.py')
    exec(compile(src.read_text(),str(src),'exec'))
home=out
solo=234
colors.update(Marinho='232c50',Calca='282e49',Jeans='384f89',Botina='302831',Couro='593626',Fumo='362b2c',Marfim='fff5e8',Corda='d19b58',Pano='ead2ac',Sombra='211821',Preto='242029',Loiro='f4bc51',Ruivo='b64a21',Neve='fffcf5',Ouro='efae35',Trigo='ffd160',Prata='cbc1bd',Coral='da6251',Cabelo='31272b')
for k in ['772431','254063','54592b','bd7620','215569','9e3528','3b231f','502439','681d28','202241','36351c','193827','e2ba78','233244','56245e','393045']:
    colors[k]=k
def tint(k,d):
    key=k+str(d)
    colors[key]=''.join('%02x'%min(255,int(a*d)) for a in bytes.fromhex(colors[k]))
    return key
def b(p,k,x,v,w,h,y,d,r=.4,n='Detalhe'):
    return B(p,n,k,x,v,y,w,h,d,r)
def poly2(p,k,pts,y,d=2,s=1,n='Recorte'):
    return P(p,n,k,pts,y,d,s,.24)
def ln(p,k,pts,y,w=1,s=1,n='Filete'):
    # Traços segmentados para preservar as quinas do desenho.
    for a,c in zip(pts,pts[1:]):line(p,n,k,[a,c],y,w,s)
def shape(p,n,k,rows,x=0,y=0,r=.48):
    return form(p,n,k,[(v,x,y,w,d,min(w*.2,d*.2,c)) for v,w,d,c in rows],r)
def mark(p,k,x,v,size,y,kind):
    # Emblemas em relevo. Os símbolos são geometria editável em ambos os formatos.
    def path(coords,w=1.1):
        ln(p,k,[(x+u*size,v+t*size) for u,t in coords],y,w*size,n=kind)
    def rect(a,t,w,h,c=k):
        b(p,c,x+a*size,v+t*size,w*size,h*size,y,.82,.07,kind)
    if kind=='Âncora':
        rect(0,.1,1.45,7)
        path([(-4,.9),(-3,2.5),(0,4),(3,2.5),(4,.9)],1.35)
        path([(-1.6,-3.1),(-1,-4.6),(1,-4.6),(1.6,-3.1),(1,-1.8),(-1,-1.8),(-1.6,-3.1)],1)
        rect(0,-.45,5,1)
    elif kind=='Caveira':
        for s in [-1,1]:
            path([(-5,3.8*s),(5,-3.8*s)],.87)
            rect(s*5,3.8,1,1.6)
        rect(0,-1.4,6.7,4.7)
        rect(0,-4,4.9,1.1)
        rect(0,1.6,4.5,1.95)
        for s in [-1,1]:b(p,'Sombra',x+1.64*s*size,v-1.41*size,1.62*size,1.7*size,y+(.87 if y>0 else -.87),1.2,.1,'Órbita')
    elif kind=='Espadas':
        for s in [-1,1]:
            path([(-5,s*3.4),(5,-s*3.4)],.85)
            path([(-4.2,s*1.05),(-2.25,3.5*s)],.8)
    else:
        for i in range(8):
            a=i*pi/4
            m=(5.8 if i%2==0 else 3.9)*size
            poly2(p,k,[(x-math.sin(a)*size,v+math.cos(a)*size),(x+m*math.cos(a),v+m*math.sin(a)),(x+math.sin(a)*size,v-math.cos(a)*size)],y,3.45)
def buckle(p,x,v,y,w):
    b(p,'Ouro',x,v,w,.8*w,y,2,.35,'Fivela')
    b(p,'Escuro',x,v,w*.61,.45*w,y-1.1,1,.18,'Interior')
def config(i,j):
    global marine,pirate,cap,fat,thin,robin,morgan,female,skin,hair,iris,band,coat,eye,shoulder,waist,tw,td,hw,hd,end,arm,boot,legw,sep,style,smile,beard,scar,special,shoe,shirt,legs
    robin=i==1 and j==0
    morgan=i==1 and j==1
    special=i==1
    female=robin or j>2
    marine=i in (0,2,3,8)
    pirate=i in (4,5,6,7)
    cap=i in (3,6)
    fat=i in (2,4)
    thin=i in (0,5)
    # Características individuais na ordem de leitura de cada grupo.
    styles=[
    'preto loiro crespo ruiva rabo chanel','robin morgan','preto ruivo castanho dourada chanel ruiva',
    'preto grisalho ruivo dourada ondas ruiva','preto castanho ruivo tranca ondas ruiva',
    'preto loiro castanho ruiva rabo chanel','preto grisalho ruivo tranca ondas trancaR',
    'preto loiro castanho ruiva rabo chanel','preto loiro crespo dourada ruiva chanel']
    style=styles[i].split()[j]
    dark=j in ({0:[2,5],2:[4],3:[4],4:[1,4],5:[2],6:[4],7:[2],8:[2,5]}.get(i,[]))
    hair=dict(preto='Preto',robin='Preto',morgan='Loiro',loiro='Loiro',crespo='Café',ruivo='Cobre',castanho='Cacau',grisalho='Prata',ruiva='Ruivo',rabo='Loiro',chanel='Preto',dourada='Loiro',ondas='Preto',tranca='Loiro',trancaR='Ruivo')[style]
    skin='Pele'
    colors['Pele']='ac623e' if dark else 'ffd1b3' if robin or (female and j!=4) else 'f5ae7c' if not female else 'ffc598'
    iris='Mar' if robin or j==1 and not dark or style in ['dourada','tranca','rabo'] else 'Floresta' if style in ['ruivo','ruiva','trancaR'] else 'Café'
    band=(['Granada','bd7620','193827','Granada','215569','54592b'] if fat else ['9e3528','254063','54592b','772431','215569','bd7620'])[j]
    coat=(['681d28','36351c','202241','681d28','202241','193827'] if cap else ['681d28','Couro','Musgo','772431','233244','Couro'])[j]
    if fat:coat=['Couro','Caramelo','Couro','772431','Couro','Couro'][j]
    smile= j in {0:[1,2,3,5],1:[],2:[0,1,3,4,5],3:[4,5],4:[0,2,3,4,5],5:list(range(6)),6:[2,3,4,5],7:list(range(6)),8:[1,2,3,4,5]}[i]
    beard={0:['','','bode'],2:['curta','','bigode'],3:['','cheia','bigode'],4:['cheia','bigode','cheia'],5:['bode','','bode'],6:['cheia','cheia','bigode'],7:['curta','curta','curta'],8:['bode','','']}.get(i,['']*3)[j] if not female else ''
    scar=j in {0:[1],1:[1],2:[3],3:[4],4:[0,2,3],5:[1,5],6:[1,3],7:[0,5],8:[0,3]}[i]
    # olhos, ombros, cintura, tronco, cabeça, braços, botas e pernas
    eye,shoulder,waist,tw,td,hw,hd,end,arm,boot,legw,sep=(
        (51,74,113,26,19,28,24,65,10,206,14,8) if robin else
        (23,72,110,65,43,34,32,100,25,194,31,23) if morgan else
        (55,96,135,45,31,47,40,102,21,195,23,14) if cap and marine else
        (57,93,130,48,33,48,40,112,23,192,23,15) if cap else
        (50,89,147,91,60,51,44,112,29,196,44,26) if fat and marine else
        (39,81,136,94,62,53,46,116,30,194,46,28) if fat else
        (49,86,130,36,24,44,38,91,14,198,14,10) if thin and marine else
        (43,81,123,39,24,45,38,101,14,195,16,12) if thin else
        (53,90,132,49,30,47,40,98,17,199,23,15) if marine else
        (44,82,130,54,32,47,40,105,17,197,24,16))
    if female and not robin:
        tw*=.94; arm-=2; legw-=2;hw-=1;shoulder+=2
    shoe='Sapato' if robin else 'Botina' if marine or morgan else 'Couro' if not cap else 'Fumo'
    shirt='56245e' if robin else 'Neve' if morgan or marine else coat if cap else 'Pano'
    legs='393045' if robin else 'Jeans' if morgan else 'Calca' if marine else 'Fumo' if not fat or j in (0,2,3,5) else 'Dobra'
def rosto(t,i,j):
    h=g(t,'Cabeça',0,eye+hw*.42)
    d=-hd/2
    f=g(h,'Expressão',0,eye,d)
    v=eye
    q=hw/46
    shape(h,'Rosto',skin,[(v-hw*.55,hw*.9,hd*.92,4),(v-hw*.35,hw,hd,3),(v+hw*.35,hw,hd,3),(v+hw*.47,hw*.83,hd*.87,3)],r=.9)
    b(h,skin,0,(v+shoulder)/2,hw*.46,shoulder-v,0,hd*.54,.9,'Pescoço')
    for s in [-1,1]:
        b(h,skin,s*hw*.513,v+5*q,hw*.16,hw*.23,-2,hd*.25,.8,'Orelha')
        b(h,tint(skin,.78),s*hw*.533,v+5*q,hw*.07,hw*.11,-2-hd*.13,2,.3,'Interior')
        if (pirate and (female or j!=1 or fat)) or marine and female and style in ('ondas','chanel'):
            b(h,'Ouro',s*hw*.573,v+12*q,3.8*q,7*q,-hd*.47,hd*.52,.52,'Brinco')
        x=hw*.237*s
        b(f,'Branco',x,v,11.5*q,6.7*q,d-.35,1,.2,'Esclera')
        b(f,iris,x-s*q,v,6.1*q,7*q,d-1,1,.13,'Íris')
        b(f,'Pupila',x-s*q,v-.53*q,3.6*q,5.7*q,d-1.46,1,.12,'Pupila')
        b(f,'Brilho',x+q,v-1.43*q,1.57*q,1.53*q,d-2,.72,.06,'Reflexo')
        ln(f,'Tinta',[(5*q,v-2.7*q),(17.4*q,v-3.88*q)],d-2.65,1.36*q,s,'Cílios')
        brow='Cacau' if hair in ('Loiro','Ruivo','Cobre') else hair
        slope=1.5 if smile and female else 4.8 if cap or morgan or not smile else 3.1
        ln(f,brow,[(4*q,v-5*q),(17*q,v-(5+slope)*q)],d-2.9,(2.18 if female else 3.95)*q,s,'Sobrancelha')
        if (style=='ruiva' or i==2 and j==1):
            for u,z in [(13,6),(17,5),(16,8),(19,7)]:b(f,'Ruga',s*u*q,v+z*q,1.29*q,1.39*q,d-.6,1,.08,'Sarda')
    b(f,tint(skin,.94),0,v+4.1*q,4.2*q,6*q,d-1.38,4.12*q+.98,.45,'Nariz')
    if scar:
        z=-6 if (i,j) in [(5,1),(8,0),(6,1)] else 9
        ln(f,'Lábio',[(13*q,v+(z+4)*q),(19*q,v+(z-5)*q)],d-2.8,1.17*q)
        ln(f,'Lábio',[(14*q,v+(z-3)*q),(19*q,v+(z+2)*q)],d-2.87,q)
    mouth=v+12.6*q
    if smile and (i,j) in [(0,3),(0,2),(2,1),(2,4),(2,0),(4,0),(4,2),(4,3),(5,2),(6,2),(6,4),(8,2),(8,4)]:
        poly2(f,'Boca',[(-10*q,mouth-2*q),(10*q,mouth-2*q),(6*q,mouth+3.7*q),(-6*q,mouth+3.7*q)],d-1.6,2)
        b(f,'Branco',0,mouth-.65*q,15.9*q,2.74*q,d-1.68,1,.21,'Sorriso')
    else:
        z=-2.55 if smile else 1 if cap or fat or morgan else 0
        ln(f,'Boca',[(u*q,mouth+w*q) for u,w in [(-8,z),(-4,0),(4,0),(8,z)]],d-1.59,1.28*q)
        if female and pirate:b(f,'Lábio',0,mouth+1.3*q,8*q,1.55*q,d-.98,1)
    if beard:
        color=tint(hair,.88)
        if beard in ('curta','cheia','bode'):
            for a in range(-3,4):
                if beard=='bode' and abs(a)>1:continue
                ht=(11 if beard=='cheia' else 6)+rnd.randrange(4)
                b(h,color,a*5.4*q,v+(20-abs(a)*.6)*q,5.8*q,ht*q,d,6*q,.43,'Barba')
            for s in [-1,1]:
                if beard!='bode':b(h,color,19*q*s,v+11*q,5*q,15*q,d+4,13*q,.62,'Costeleta')
        if beard in ('bigode','cheia') or (i,j)==(8,0):
            for s in [-1,1]:
                poly2(h,color,[(u*q,v+z*q) for u,z in [(0,8),(9,7),(14,11),(17,9),(16,14),(9,13),(0,11)]],d-4.5,4.8,s,'Bigode')
    if morgan:
        b(h,'Aço',0,40,29,11,d-1.5,9,.8,'Mandíbula de aço')
        b(h,'Grafite',0,36,25,1,d-6.3,1)
        for x in [-11,-4,4,11]:b(h,'Reflexo',x,41,3,3,d-7,2,.27,'Rebite')
        for s in [-1,1]:b(h,'Ferro',s*14.1,36,3,12,-6,22)
    locks=g(h,'Cabelo',0,v-13)
    top=(29 if robin else 3 if morgan else max(14,v-hw*.63))
    long=style in ('ondas','ruiva','chanel','dourada','tranca','trancaR','robin')
    bottom=(116 if robin else shoulder-4 if style in ('ondas','tranca','trancaR') else v+20 if long else v+10)
    w=hw+(13 if long else 6)
    shape(locks,'Nuca',hair,[(top,0.77*w,hd*.78,4),(top+6,w,hd+4,5),(v-10*q,w,hd+4,4)],y=1)
    if robin or morgan:
        b(locks,hair,0,top+6,hw+2,11,d+2,8,.76,'Coroa capilar')
    b(locks,hair,0,(top+bottom)/2,w-3,bottom-top,hd*.41,hd*.39,.88,'Volume traseiro')
    for a in range(-3,4):
        x=a*w*.13
        bt=bottom-rnd.uniform(0,6)
        b(locks,tint(hair,rnd.choice([.91,.96,1.03])),x,(bt+top+4)/2,w*.136,bt-top-4,hd*.59,hd*.14,.52,'Mecha posterior')
    for s in [-1,1]:
        height=(31 if robin else bottom-top-7 if long else hw*.45)
        b(locks,hair,s*(hw*.5+1.5),top+6+height/2,6.3,height,0,hd*.91,.46,'Têmpora')
        if long or style=='rabo':
            stop=(70 if robin else v+20 if style!='rabo' else v+22)
            b(locks,hair,s*(hw*.477+1),(v-12+stop)/2,5 if robin else 7,stop-v+12,d+1,8,.44,'Franja lateral')
        if not special and style not in ('rabo','chanel','loiro','tranca','trancaR'):
            for a in range(3):
                z=v-17+a*8
                far=hw/2+(12 if long else 6)+rnd.randrange(4)
                poly2(locks,tint(hair,[1,.93,1.08][a]),[(hw*.4,z-6),(far,z+5),(far-10,z+6),(hw*.4,z+13)],-12,20,s,'Tufo')
    for a in range(-3,4):
        x=a*hw*.134
        length=(9+abs(a)*1.2 if morgan else (16 if a%3 else 10) if robin else [11,14,19,12,10,9,13][(a+3+j)%7])
        start=max(17 if pirate and not cap else 3,v-(24 if not morgan else 25)*q)
        endz=min(v-4.5*q,start+length*q)
        b(locks,tint(hair,[.94,1,1.06][a%3]),x,(start+endz)/2,hw*.153,endz-start,d-1.1+(a%2)*.75,5,.45,'Franja')
    if style in ('ondas','ruiva','dourada','crespo'):
        for s in (-1,1):
            for a in range(4):
                u=hw*.53+(3 if style=='crespo' else (6 if a%2 else 3))
                z=v-13+9*a
                if style=='crespo' and a==3:continue
                b(locks,tint(hair,1.08 if a%2 else .92),s*u,z,10 if style!='crespo' else 7,12,-4+a,21,1,'Cachos')
    if style=='rabo':
        for a in range(4):
            b(locks,tint(hair,1-.05*a),30+a*2,v-18+a*11,19-2*a,18,14,18-2*a,.86,'Rabo de cavalo')
    if style.startswith('tranca'):
        for a in range(6):
            b(locks,tint(hair,1 if a%2 else .91),-32+(-1)**a*2,v+12+10*a,14-a,13,-td*.76-9,13,.97,'Trança')
        b(locks,band,-33,v+67,12,6,-td*.76-9,13,.51,'Laço')
        b(locks,hair,-33,v+76,9,12,-td*.76-9,10,.43,'Ponta')
    if not special:chapeu(h,i,j)
def chapeu(h,i,j):
    p=g(h,'Chapéu' if marine or cap else 'Bandana',0,20)
    if marine:
        w=hw+20; d=hd+12
        shape(p,'Copa','Neve',[(5,w*.71,d*.72,7),(10,w,d,9),(23,w-3,d-1,7)])
        shape(p,'Faixa','Marinho',[(19,w-3,d,7),(26,w-7,d,6)])
        b(p,'Marinho',0,24,w*.831,4,-d*.45,17,.7,'Pala')
        if cap:b(p,'Ouro',0,23,w*.85,3,-d*.49,17,.4,'Galão')
        if not thin:b(p,'Marinho',0,14,16,18 if cap else 14,-d/2-1,3,.48,'Distintivo')
        mark(p,'Ouro' if not thin else 'Latão',0,14,1.54 if cap else 1.28,-d/2-(1.15 if thin else 3.23),'Âncora')
    elif not cap:
        shape(p,'Lenço',band,[(4,hw*.86,hd*.86,5),(9,hw+10,hd+9,7),(22,hw+13,hd+12,7)])
        shape(p,'Dobra',tint(band,.88),[(14,hw+13,hd+13,6),(22,hw+15,hd+14,8)])
        s=-1 if fat else 1
        b(p,band,s*(hw*.58+3),22,12,12,5,15,.56,'Nó')
        for u in [0,1]:
            poly2(p,tint(band,.95 if u else 1.1),[(hw*.55,21),(hw*.55+14,14+14*u),(hw*.55+23,19+24*u),(hw*.55+12,23+15*u)],0,7,s,'Ponta')
    else:
        c='Preto' if j in [0,4] else coat
        kind=['Caveira','Âncora','Espadas','Caveira','Estrela','Âncora'][j]
        shape(p,'Copa',c,[(9,48,39,7),(22,63,50,8),(42,69,56,6)])
        for side in [-1,1]:
            pts=[(-52,34),(-31,26),(-20,8),(-10,6),(10,6),(20,8),(31,26),(52,34),(45,44),(0,39),(-45,44)]
            y=-32 if side==-1 else 25
            poly2(p,c,pts,y,8,n='Aba')
            ln(p,'Ouro',pts[:8],y-1.8 if side==-1 else y+8,3.3)
        for s in [-1,1]:b(p,c,39*s,37,22,6,0,52,.79,'Aba lateral')
        mark(p,'Creme' if kind=='Caveira' else 'Ouro',0,22,2.11,-35,kind)
        if j in (0,2,3,5):
            for a,(x,z) in enumerate([(28,21),(34,14),(42,13),(50,16),(56,22),(58,30)]):
                b(p,tint('Granada' if j in (0,3) else 'Creme',1-.075*(a%3)),x,z,12-a,11,-17+a*.7,8,.62,'Pluma')
def tronco(t,i,j):
    y=-td/2; v=shoulder; w=waist; half=tw*.5
    width=tw*(.72 if female else .88)
    if fat:width=tw*1.1
    rows=[(v-arm*.55,tw*.91,td*.9,4),(v+3,tw,td,4),(v+arm*.61,tw*.992,td,5)]
    if fat:rows.extend([(v+24,tw*(.97 if female else 1.09),td*.99,7),(w-15,tw*1.19,td+6,10),(w-6,tw*1.2,td+6,10),(w+3,width,td,8)])
    else:rows.extend([(w-8,width,td*.91,4),(w+4,width,td*.88,4)])
    shape(t,'Túnica',shirt,rows)
    if female:
        for s in [-1,1]:
            shape(t,'Busto',shirt,[(v-2,half*.9,td*.34,3),(v+7,half,td*.54,4),(v+14,half*.85,td*.32,3)],s*half*.45,y+2)
    front=y-(td*.24 if female else 0)-1
    if marine and not cap:
        a=half+3
        b(t,'Marinho',0,v-1,tw+2,21,-y,3,.46,'Gola traseira')
        b(t,'Marfim',0,v+6,tw-5,2,2-y,2)
        for s in [-1,1]:
            poly2(t,'Marinho',[(0,v+10),(a-7,v+10),(a+1,v-11),(0,v-11)],front-1,4,s,'Gola')
            for r in ([0,4] if fat else [0]):
                ln(t,'Neve',[(0,v+5-r),(a-11-r,v+5-r),(a-4-r,v-11)],front-2.34,2,s)
            poly2(t,'Mar',[(0,v+9),(4,v+10),(9+6*fat,v+23+18*fat),(0,v+19+16*fat)],front-4,5,s,'Lenço')
        poly2(t,skin,[(-11,v-12),(11,v-12),(0,v+3)],front-2.55,4,n='Decote')
        b(t,'Marinho',0,v+9,10+7*fat,8,front-4,6,.41,'Nó')
        if thin:
            for z in [v+27,v+36]:b(t,'Ouro',0,z,3,3,y-.7,2)
    else:
        # Lapelas e camisa interna
        cut=18 if not fat else 25
        if cap:b(t,'Neve' if marine else 'Pano',0,v+12,tw*.6,46,front,4,.37,'Camisa')
        neckline=8 if robin else 17 if morgan else 12
        poly2(t,skin,[(-neckline,v-10),(neckline,v-10),(0,v+cut*.43)],front-3,4,n='Decote')
        for s in [-1,1]:
            if cap or morgan:
                colr='Marinho' if marine else 'Mar' if morgan else coat
                poly2(t,colr,([(0,v+6),(19,v-16),(27,v-5),(16,v+2),(0,v+9)] if morgan else [(7,v+5),(18,v-15),(half+4,v+1),(half-6,w-1),(11,w),(11,v+12)]),front-4.3,6,s,'Lapela')
                if not morgan:ln(t,'Ouro',[(16,v-12),(21,v+1),(12,v+5),(14,w-4)],front-5.4,2.5,s)
                elif s<0:ln(t,'Mar',[(0,v+8),(18,v+10),(18,w-4)],front-5.4,4,s)
                for z in [v+15,v+26]:
                    b(t,'Ouro',s*(11 if morgan else 7 if marine else 16),z,5 if morgan else 3.5,5 if morgan else 3.5,front-3.2 if morgan else front-6,8 if morgan else 3,.33,'Botão')
                if morgan or marine:
                    b(t,'Neve',s*21,v-20,9,25,1,31,.81,'Gola alta')
            elif pirate:
                x=half-3
                poly2(t,coat,[(10,v-9),(x,v-10),(x+5,w-4),(x*.5,w-5)],front-3.8,9,s,'Colete')
                ln(t,'Creme',[(13,v-10),(0,v+9)],front-4.5,3,s)
                for z in range(1,4 if fat else 3):
                    b(t,'Fivela',s*(x*.62+z*(4 if fat else 1)),v+z*11,4,4,front-5,3,.27,'Botão')
                if fat or thin:ln(t,'Couro',[(6,v+9),(0,v+13),(6,v+16)],front-5,1.69,s,'Cordão')
            else:
                poly2(t,'Orquídea',[(1,v+3),(10,v-9),(12,v+2),(7,v+1)],front-1,3,s,'Gola')
            if cap or morgan or robin:
                length=53 if cap and pirate else 43 if morgan else 23
                colr=shirt
                poly2(t,colr,[(0 if not pirate else 11,w),(width*.5,w),(half+6,w+length),(5 if robin else 15 if pirate else 0,w+length)],y-2,td+4,s,'Aba do casaco')
                if not robin:
                    ln(t,'Ouro' if pirate else 'Marinho',([(11,w),(15,w+length)] if pirate else [(width*.45,w),(half+4,w+length)]),y-3,3,s)
                    if morgan:
                        b(t,'Mar',s*19,w+length,39,5,y-3,3)
                        if s==-1:ln(t,'Mar',[(18,w),(20,w+length)],y-4,4,s)
                        for z in [14,28]:b(t,'Ouro',s*11,w+z,6,6,y-3.6,5)
                    if pirate:
                        for z in [11,26,41]:b(t,'Ouro',s*(half-3+z*.14),w+z,6,4,y-4,3)
        if cap and marine:
            ln(t,'Ouro',[(-16,v-8),(5,v+6),(-12,v+19),(-12,w)],front-7,2.25)
            b(t,'Marinho',0,v,7,13,front-4,4,.38,'Gravata')
            for r in range(3):b(t,'Ouro',13,v+6+3*r,9,2,front-6.81,6,.3,'Insígnia')
        if cap and pirate:
            ln(t,'Ouro',[(-11,v-6),(0,v+15),(11,v-6)],front-6,1.5)
            b(t,'Trigo',0,v+16,4,6,front-6,3,.4,'Medalhão')
        if robin:b(t,'Ameixa',0,v+24,3,45,front-1,2,.3,'Costura')
    if not morgan:
        b(t,legs,0,w+6,sep*2+legw*.88,12,0,legw*1.13,.47,'Quadril da roupa')
    if cap or morgan:
        for s in [-1,1]:
            x=(half+15)*s
            b(t,'Ouro',x,v-arm*.54,26,5,0,td+3,.73,'Ombreira')
            for a in [-9,-4.5,0,4.5,9]:b(t,'Trigo',x+a,v-arm*.54+7,4.15,9,y-1,4,.38,'Franja dourada')
    if cap:
        cape=g(t,'Capa',0,v-7,-y)
        c='Marinho' if marine else tint(coat,.76)
        n=68 if marine else 75
        for s in [-1,1]:
            poly2(cape,c,[(0,v-5),(42,v-6),(n,202),(0,202)],-y,6,s,'Forro')
            poly2(cape,shirt,[(38,v-6),(44,v-6),(n+4,201),(n-7,202)],-y-3,10,s,'Borda')
            ln(cape,'Ouro',[(n-10,192),(n+2,190)],-y-5,5,s)
            if pirate:mark(cape,'Ouro',s*57,181,2.07,-y-4,['Âncora','Âncora','Estrela'][j%3])
        b(cape,shirt,0,148,90,108,8-y,6,.86,'Dorso')
        mark(cape,'Ouro' if pirate else 'Marinho',0,139,4.1,10.81-y,'Caveira' if pirate else 'Âncora')
    if not robin and not (marine and fat):
        belt=g(t,'Cintura',0,w)
        if pirate:
            c=band if not cap else ['Granada','Corda','Azul','Granada','Índigo','Oliva'][j]
            dep=y-6
            b(belt,c,0,w,width+9,14,0,td+11,1.1,'Faixa')
            ln(belt,tint(c,1.18),[(-width*.51,w+3),(width*.51,w-5)],dep-1.3,5)
            x=width*.31
            b(belt,c,x,w,13,13,dep-2,8,1.5,'Nó')
            for q in range(2):
                l=(44 if fat else 32)+q*10
                poly2(belt,tint(c,1-.15*q),[(x-5+q*5,w),(x+2+q*6,w),(x+5+q*8,w+l),(x-3+q*6,w+l-2)],dep-4-q,5,n='Ponta da faixa')
        if not pirate or cap or i==7:
            b(belt,'Botina' if not pirate else 'Couro',0,w,width+3,10 if not thin else 7,0,td+10,.65,'Cinto')
            buckle(belt,0,w,y-5.81,16 if morgan else 12)
def membros(hip,t,i,j):
    for s,side in sides:
        w=waist; v=shoulder; x=s*sep
        leg=g(hip,'Coxa.'+side,x,w)
        k=172 if morgan else (w+boot)*.5
        shin=g(leg,'Canela.'+side,x,k)
        foot=g(shin,'Pé.'+side,x,219)
        d=legw*1.16
        shape(leg,'Calça',legs,[(w+36 if morgan else w,legw-5 if morgan else legw,d,2),(w+46 if morgan else w+12,legw+2,d+2,3),(k,legw,d,2)],x)
        shape(shin,'Calça',legs,[(k-.5,legw,d,2),(boot,legw+1,d,2)],x)
        if fat or not thin and not cap and marine or morgan:
            b(shin,tint(legs,1.12),x,boot-4,legw+2,10,0,d+1,.53,'Barra')
        if fat and pirate:
            for r in [-1,1]:b(leg,tint(legs,.8),x+r*9,(k+w)*.5,7,k-w,-d*.5,2,.17,'Listra')
            if s==-1:
                b(leg,'Caramelo',x-9,k,16,17,-d*.5-2,2,.15,'Remendo')
                for r in [-1,1]:b(leg,'Corda',x-9+r*6,k,1,20,-d*.5-3,1,.1,'Costura')
        sw=min(sep*2-3,legw*.88+4)
        b(shin,shoe,x,(boot+222)*.5,sw-2,222-boot,0,d*.87,.81,'Cano')
        if not marine or cap or thin:b(shin,tint(shoe,1.16),x,boot+4,sw+2,11,0,d*.97,.66,'Dobra da bota')
        if cap or fat and pirate:buckle(shin,x,boot+7,-d*.52,13 if not fat else 17)
        b(foot,shoe,x,225,sw+1,13,-4,d+8,1.22,'Biqueira')
        b(foot,tint(shoe,.67),x,232,sw+1,4,-4,d+8,.45,'Sola')
        start=tw*.45
        wrist=end-(17 if not fat else 25)
        elbow=(start+wrist)/2
        a=g(t,'Braço.'+side,s*start,v)
        f=g(a,'Antebraço.'+side,s*elbow,v)
        hand=g(f,'Mão.'+side,s*wrist,v)
        sleeve=not pirate or cap
        for u,l,r,c in [(a,start,elbow,shirt),(f,elbow,wrist,shirt if sleeve else skin)]:
            b(u,c,s*(l+r)/2,v,r-l+.5,arm,0,arm,.73,'Manga' if c==shirt else 'Pele')
        if morgan and s<0:
            axe=g(f,'Machado',-74,v)
            b(axe,'Grafite',-76,v,14,31,0,34,1,'Braçadeira')
            for z in [-11,-3,6,12]:b(axe,'Ferro',-76,v+z,4,4,-18,3,.37,'Rebite')
            poly2(axe,'Grafite',[(82,59),(112,59),(117,78),(108,93),(88,108),(88,86),(82,86)],-9,18,-1,'Lâmina')
            poly2(axe,'Reflexo',[(112,52),(118,52),(120,79),(113,94),(99,108),(88,109),(88,102),(100,96),(111,83)],-10,20,-1,'Gume')
            continue
        b(hand,skin,s*(end+wrist)/2,v,end-wrist,arm*.93,0,arm*.91,.81,'Punho')
        if pirate and cap or robin:
            for r in [-1,1]:b(hand,tint(skin,.8),s*(end-5),v+r*arm*.135,9,.74,-arm*.46,1,.14,'Dedos')
        cuff=wrist-5 if sleeve else elbow
        b(f,shirt if sleeve else 'Pano',s*cuff,v,10 if not fat else 14,arm+5,0,arm+5,.65,'Punho da manga')
        if marine and not fat or morgan or cap:
            b(f,'Ouro' if pirate else 'Marinho',s*(cuff-3),v,5 if not cap else 8,arm+6,0,arm+6,.46,'Galão')
            if cap:b(f,'Ouro',s*(cuff-9),v,3,arm+4,0,arm+4,.4,'Friso')
        if fat and pirate:b(f,'Couro',s*(wrist+4),v,8,arm+1,0,arm+1,.4,'Pulseira')
def gerar(i,j,n):
    global out
    out=home/lotes[i]
    out.mkdir(exist_ok=True)
    config(i,j)
    root=begin(n,(2.38 if morgan else 1.86 if cap else 2.035 if robin else 1.8)/solo)
    hip=g(root,'Quadril',0,waist)
    t=g(hip,'Tronco',0,waist-3)
    tronco(t,i,j)
    membros(hip,t,i,j)
    rosto(t,i,j)
    save(335,(0,0,117),0,0)
    print('PRONTO',n,flush=True)
for arg in args or map(str,range(9)):
    i=int(arg.split('.')[0])
    for j,n in enumerate(nomes(i)):
        if '.' not in arg or int(arg.split('.')[1])==j:gerar(i,j,n)
