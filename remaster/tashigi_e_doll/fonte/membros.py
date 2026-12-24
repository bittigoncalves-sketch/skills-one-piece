"""Membros com cinco dedos articulados e botas independentes do joelho."""
casaco='373258' if doll else '443d70';lapela='473e71';marfim='f4e6ce';calca='27232d' if doll else '40294f'
couro='1e1924' if doll else '36233e'
sola='15111a' if doll else '27182e'
for k,suf in lados:
    a=P['UpperArm'+suf];b=P['ForeArm'+suf];c=P['Wrist'+suf]
    f=Z.rotation_difference((a-b).normalized())
    parte('Braço'+suf,'UpperArm'+suf)
    viga(pele if doll else casaco,a+Z*6,b-Z*5,32 if doll else 35,35)
    if doll:
        viga('211d26',a+Z*8,a.lerp(b,.45),40,44)
        # Flor de cinco pétalas sobre a pele.
        centro=a.lerp(b,.705)-Y*18
        for i in range(5):
            v=centro+rot(0,72*i)@Z*7.3
            disco('934995',*v,5.3)
        disco(marfim,*centro,3.4)
    parte('Antebraço'+suf,'ForeArm'+suf)
    viga(pele if doll else casaco,b+Z*4,c,28 if doll else 34,31)
    direcao=(c-b).normalized()
    viga(ouro if doll else marfim,c-direcao*12,c+direcao*3,35 if doll else 42,39)
    if doll:viga(luz,c-direcao*10,c-direcao*7,36,40)
    parte('Palma'+suf,'Hand'+suf,'03 • Mãos')
    q=rot(0,-k*29)
    caixa(pele,*(c-q@Z*10),26.5,17,22,q)
    for i,dig in enumerate(['Index','Middle','Ring','Little','Thumb']):
        for j in range(1,4):
            n=dig+str(j)+suf
            parte(n,n,'03 • Mãos')
            p=P[n]
            caixa(pele,*(p-q@Z*2.8),6.16 if i<4 else 8.4,12 if i<4 else 10,6.1 if i!=3 else 5.7,q)
    a=P['Thigh'+suf];b=P['Shin'+suf];c=P['Foot'+suf]
    parte('Coxa'+suf,'Thigh'+suf)
    forma(calca,(joelho-6,b.x,0,44,49),(quadril-29,a.x,0,55,58),(quadril+10,a.x,0,51,54))
    if doll:
        caixa('201c26',k*62,0,272,16,44,59)
        caixa('302a34',k*62,-1,291,18,48,19)
        caixa(latao,k*71,0,285,3,9,9)
    parte('Canela'+suf,'Shin'+suf)
    if doll:
        forma(calca,(138,c.x,1,46,47),(joelho+4,b.x,-1,45,49))
        forma(couro,(30,c.x,0,38,42),(152,c.x-5*k,0,48,54))
        caixa('2f2933',c.x-k*5,0,154,56,61,28)
        caixa('2a252e',c.x,0,67,42,46,14)
        for j in range(3):caixa('46384b',c.x,-24-j,79+j*15,20,4,4)
        caixa(ouro,c.x+k*21,0,67,4,11,9)
    else:
        forma(calca,(51,c.x,1,47,51),(joelho+6,b.x,-1,46,49))
        caixa(pele,c.x,-1,44,30,33,27)
    parte('Calçado'+suf,'Foot'+suf)
    if doll:
        forma(couro,(12,c.x,-10,46,75),(25,c.x,-10,45,74),(45,c.x,0,39,43),(59,c.x,0,38,41))
        caixa(sola,c.x,-29,6,47,41,12)
        caixa(sola,c.x,16,7,42,22,14)
        caixa('342e38',c.x,-31,24,45,32,5)
    else:
        caixa(sola,c.x,-9,6,53,73,12)
        caixa(couro,c.x,-10,17,50,71,18)
        caixa('41294b',c.x,-2,27,43,49,10)
        caixa('4c3656',c.x,-20,31,34,15,7)
    if not doll:
        # A costura acompanha a perna e a dobra da manga acompanha o punho.
        caixa('4a3055',c.x,-11,10.8,52,68,2)
        caixa('523762',c.x,-29,27,35,7,3.5)
        caixa('25192f',c.x,-43,17,44,4,6)
        parte('Canela'+suf,'Shin'+suf)
        caixa('462c52',c.x,0,56,48,52,10)
        caixa('4d3257',c.x,-26,59,42,1.3,1.7)
        parte('Antebraço'+suf,'ForeArm'+suf)
        pulso=P['Wrist'+suf]
        viga('564c80',pulso-direcao*17,pulso-direcao*11,36,34)
        viga('dec7ab',pulso-direcao*13,pulso-direcao*10,42,39)
        viga('fff1d4',pulso-direcao,pulso+direcao*2,43,40)
        disco(latao,*(pulso-direcao*6-Y*20),3.4)
        disco(luz,*(pulso-direcao*6-Y*21),2.1)
