"""Cinemática de corpo inteiro. Os ecos amostram exatamente a mesma atuação com atraso."""
poses=[{},{}]
def atuar(i,nome,eco=0):
    rig,H,R=jogador(i,nome,eco)
    bones=rig.data.bones
    periodo=range(850,993) if eco else range(INICIO,2701)
    print(nome,flush=True)
    prev={}
    blocos={}
    for f in periodo:
        t=f-eco*9
        relogio=t
        if not i and 397<=t<=499:t=397
        w=lambda a,b,c,d:janela(t,a,b,c,d)
        p=lambda a,b,c:pul(t,a,b,c)
        correr=w(-72,-64,-51,-45)+w(-9,-4,3,7)+w(26,31,40,45)
        if i:correr+=w(237,244,257,264)+w(506,511,542,552)+w(561,575,605,620)+w(676,685,700,704)+w(862,879,925,934)+w(954,963,977,986)
        else:correr+=w(174,189,222,229)+w(242,246,255,264)+w(534,541,545,550)+w(965,975,985,999)+w(286,299,313,324)
        novo=t>=BASE
        n_ar=t-BASE
        passo=passo_ar(i,n_ar) if novo else min(1,correr)
        fase=t*.625
        embate=0
        peito=6+14*passo+embate*15+2*sin(t*.16)
        giro=-12-18*embate+16*passo*sin(fase)
        baixo=.035+.037*passo+.024*embate+.007*cos(.21*t)
        costas=0;salto=0;agachar=0
        # Posição das mãos relativa ao ombro. O alvo passa pelo solver de cotovelo.
        maos={k:P(-.123*k,-.237-.061*k,.012-k*.053) for k in [1,-1]}
        def gesto(k,a,x,y,z):maos[k]=maos[k].lerp(P(x,y,z),a)
        def ambos(a,x,y,z):
            for k in [-1,1]:gesto(k,a,k*x,y,z)
        for k in [-1,1]:
            gesto(k,passo,-k*.072,.304*sin(fase)*k,-.174)
            gesto(k,embate,-k*.19,-.372,.075)
        ambos(w(265,276,288,300),.223,-.161,-.26)
        salto+=.128*p(269,280,293)
        baixo+=.088*p(281,292,309)
        if i==0:
            lado=w(70,91,104,115)
            gesto(1,lado,.431,-.043,-.022)
            lev=w(102,115,118,126)
            gesto(1,lev,.044,-.17,.351)
            golpe=w(117,126,140,162)
            gesto(1,golpe,-.285,-.343,-.187)
            gesto(-1,golpe,.024,.212,-.315)
            giro+=42*lado+38*lev-53*golpe;peito+=22*golpe-14*lev
            baixo+=.061*golpe+.05*lev
            # Mudanças de direção em vez de bloquear o sopro.
            esquiva=p(201,210,218)+p(236,241,249)
            baixo+=.152*esquiva
            peito+=38*esquiva
            ambos(esquiva,.116,.297,-.129)
            parede=w(221,230,234,245)
            gesto(1,parede,.09,-.351,.161)
            salto+=1.6*p(217,232,250)
            peito+=18*parede
            tiro=w(301,324,499,505)
            gesto(1,tiro,-.197,-.397,.064)
            gesto(-1,tiro,.222,-.32,.024)
            recuo=sum(p(j-1,j+1,j+3.5) for j in tiros)
            ambos(w(391,397,499,518),.137,-.033,-.239)
            costas+=recuo*6;giro+=tiro*17;baixo+=tiro*.052
            pancada=w(499,505,517,523)
            salto+=1.47*p(499,514,541)+.87*p(525,531,544)
            costas+=pancada*54;ambos(pancada,.131,-.213,.285)
            agachar+=p(519,523,530)+p(538,544,550)
            raio=w(544,554,566,580)+w(986,999,1009,1020)
            gesto(1,raio,.115,-.098,.384);gesto(-1,raio,-.144,.117,-.27)
            peito-=raio*18;giro+=raio*28
            poder=w(635,654,679,693)
            ambos(poder,.332,-.061,-.174)
            salto+=poder*.19;peito-=17*poder
            defesa=w(752,783,818,896)
            ambos(defesa,-.218,-.266,.154)
            costas+=(25+3*sin(t*1.28))*w(787,796,820,850)
            lento=w(842,913,938,979)
            gesto(1,lento,-.115,-.289,.213)
            peito+=12*lento;giro+=28*lento
            costas+=41*p(934,946,985)
            ambos(w(1043,1062,1128,1143),.258,-.059,-.33)
        else:
            defesa=w(132,143,153,181)
            ambos(defesa,-.24,-.233,.185)
            costas+=39*p(142,150,179)
            gesto(1,w(161,177,187,203),-.139,-.389,.103)
            fogo=w(194,205,232,248)
            peito+=24*fogo-24*p(178,194,204)
            ambos(fogo,.132,.229,-.269)
            baixo+=.089*fogo
            guarda=w(330,351,379,392)
            ambos(guarda,-.204,-.239,.139)
            costas+=sum(11*p(352+j,355+j,360+j) for j in range(0,33,4))
            gesto(-1,w(380,395,411,425),-.094,-.369,.178)
            for j,h in enumerate(socos):
                k=1 if j%2==0 else -1
                levantar=p(h-5,h-2,h)
                golpe=p(h-3,h,h+3)
                # O cotovelo sobe pelo lado. O punho cruza por fora e gira para o queixo.
                gesto(k,levantar,.146*k,-.21,.143)
                gesto(k,golpe,-.196*k,-.392,.088 if j!=11 else .129)
                gesto(-k,golpe,-.11*k,-.145,.07)
                giro+=k*(-29*levantar+13*golpe)+12*golpe
                peito+=golpe*17-levantar*4
            agachar+=p(408,420,431)+.57*p(494,496,499)
            for j in raios[:3]:
                a=p(j-2,j+2,j+14)
                costas+=a*28;giro+=a*27;ambos(a,.199,-.227,.263)
            agachar+=w(613,624,642,688)
            carregar=w(737,752,768,779)
            disparo=w(768,780,815,843)
            for k in [-1,1]:gesto(k,carregar,.215-.208*k,-.195,-.198+k*.073)
            ambos(disparo,-.199,-.382,.006)
            giro+=56*carregar+13*disparo;baixo+=.098*carregar+.071*disparo
            peito+=14*disparo-20*p(778,785,801)
            ambos(w(837,854,864,879),.281,-.116,.234)
            gesto(1,w(979,1026,1115,1138),.072,-.192,.339)
            peito-=19*w(992,1024,1111,1140)
        # Mistura entre ataque e resposta em espaço local. Cada lado tem sua fase de recuo.
        if novo:
            dp,dg,db=animacao_extra(i,n_ar,maos,gesto,ambos)
            peito+=dp;giro+=dg;baixo+=db
        cabeca=inclina=impulso=0
        for h,j,tipo,k in trocas:
            if not h-11<=t<h+13:continue
            atk=p(h-6,h,h+6);pre=p(h-10,h-5,h);rec=p(h,h+3,h+12)
            if i==j:
                if tipo=='soco':
                    gesto(k,pre,k*.08,-.061,.07)
                    gesto(k,atk,-.16*k,-.379,.092)
                    gesto(-k,atk,-.083*k,-.221,.094)
                    peito+=atk*14;giro+=k*(atk*6-29*pre)+atk*12
                else:
                    gesto(k,atk,.28,.18,-.177)
                    gesto(-k,atk,.071,-.239,.173)
                    giro+=28*k*atk
                    costas+=28*atk;baixo+=.08*pre
                    salto+=.325*atk
            else:
                costas+=rec*(31 if tipo=='soco' else 45)
                cabeca+=k*rec*43;inclina+=k*rec*17;impulso+=rec*.145
                ambos(rec,.083,-.18,.115)
        if not i:
            # Pernas e projéteis permanecem travados. Só os contatos movem o tronco e o rosto.
            for j,h in enumerate(socos):
                k=1 if j%2==0 else -1
                a=pul(relogio,h,h+2,h+6)
                cabeca+=k*52*a;inclina+=k*18*a;costas+=a*15
                giro+=k*13*a
            costas+=28*p(231,234,241)+23*p(786,791,808)
        else:
            for h in [143,*raios,*[x+17 for x in tiros[:9]]]:
                rec=p(h,h+2,h+6)
                costas+=rec*10;cabeca+=rec*17*(-1)**h
        queda=0 if novo else e(t,1143,1164)
        agachar+=p(1134,1146,1159)
        baixo+=.146*agachar;peito+=39*agachar
        ambos(0 if novo else e(t,1134,1159),.195,-.045,-.324)
        giro*=1-queda;peito=peito*(1-queda)-9*queda
        D={'Raiz':M.Identity(4)}
        def pivot(b,pos,q):
            D[b]=M.Translation(pos)@q.to_matrix().to_4x4()@M.Translation(-H[b])
        hip=P(.017*sin(fase)*passo,.047*agachar,.553-baixo)
        pivot('Torso',hip,rot(0,0,giro*.4))
        for n,m in [('SpineLower',.34),('SpineMid',.66),('Chest',1),('Neck',.78),('NeckUpper',.45),('Head',.24)]:
            pivot(n,D[bones[n].parent.name]@H[n],rot((peito-costas)*m+(-.29*costas if n=='Head' else 0),giro*m*.1+inclina*(1 if n=='Head' else m*.32),giro*m+cabeca*(1 if n=='Head' else m*.22)))
        for suf,k in [('_R',1),('_L',-1)]:
            a=D['Torso']@H['Thigh'+suf]
            foot=P(.135*k,-k*(.097+.192*passo*sin(fase)),.071+.16*max(0,k*cos(fase))*passo)
            if novo:
                ar=min(1,caminho(i,n_ar).z*2)*(1-abs(apoio(i,n_ar)))
                foot=foot.lerp(P(.136*k,-.231*k,.251+.122*k*sin(.137*n_ar)),.81*ar)
            for h,j,tipo,perna in trocas:
                if tipo!='chute' or i!=j or k!=perna:continue
                foot=foot.lerp(P(.14*k,-.225,.41),p(h-9,h-4,h))
                foot=foot.lerp(P(.025*k,-.596,.684),p(h-5,h,h+7))
            if not i and 217<=t<=245:
                foot=foot.lerp(P(k*.067,-.364,.51+k*.138),w(217,229,234,245))
            knee,foot=ik(a,foot,P(.31*k,-1,.02),.28125,.2109375)
            qa=(-Z).rotation_difference(knee-a);qb=(-Z).rotation_difference(foot-knee)
            pivot('Thigh'+suf,a,qa);pivot('Knee'+suf,knee,qa.slerp(qb,.55))
            pivot('Shin'+suf,knee,qb);esticar=sum(p(h-5,h,h+7) for h,j,tipo,perna in trocas if tipo=='chute' and i==j and k==perna)
            pivot('Foot'+suf,foot,rot(79*esticar,0,k*11))
            cl='Clavicle'+suf
            pivot(cl,D['Chest']@H[cl],rot(0,0,giro-k*6))
            ombro=D[cl]@H['UpperArm'+suf]
            elbow,hand=ik(ombro,ombro+maos[k],P(k*.5,.42,-1),.234375,.1640625)
            qa=(-Z).rotation_difference(elbow-ombro);qb=(-Z).rotation_difference(hand-elbow)
            pivot('UpperArm'+suf,ombro,qa);pivot('Elbow'+suf,elbow,qa.slerp(qb,.5))
            pivot('ForeArm'+suf,elbow,qb);pivot('Wrist'+suf,hand,qb)
        for b in bones:
            if b.name not in D:D[b.name]=D[b.parent.name]
        for n in ('Index','Middle','Ring','Little','Thumb'):
            for l in ['_R','_L']:
                for j in range(1,4):
                    pb=rig.pose.bones[n+str(j)+l]
                    if f==periodo.start:
                        pb.rotation_mode='XYZ'
                        pb.rotation_euler.x=rad([31,52,67][j-1])
        yaw=frente(i,t)*90
        if 281<=t<=294:yaw+=180*(1-e(t,281,294))
        if not i and 174<=t<=262:
            yaw+=linha(t,(174,0),(191,-135),(207,-160),(219,-210),(229,-180),(236,-42),(245,-28),(260,0))
        if (i and 185<t<254) or 750<t<840:
            d=curso(1-i,t)-curso(i,t)
            yaw+=math.degrees(math.atan2(d.y*frente(i,t),abs(d.x)))
        rq=rot(0,0,yaw)@rot(-90*queda)
        pos=curso(i,t)+P(-frente(i,t)*impulso,0,salto+.005)
        if novo:
            rq=corpo_ar(i,n_ar)
            pos=raiz_ar(i,n_ar)-direcao(i,n_ar)*impulso+Z*(salto+.005)
        if queda>0:
            pos+=rot(0,0,yaw)@P(0,.23*queda,0)
            lo=min((rq@(D[n]@H[n])).z-r for n,r in [('Head',.232),('Chest',.128),('Torso',.13),('Foot_R',.073),('Foot_L',.073),('Wrist_L',.095),('Wrist_R',.095)])
            pos.z+=max(0,-lo)
        escala=janela(f,850+eco*7,862+eco*7,963+eco*5,990) if eco else 1
        if not i:escala*=1-w(1050,1068,1110,1129)
        escala=max(.00001,escala)  # Matrizes inversíveis também durante a ocultação dos ecos.
        if f==periodo.start:chave(rig,f,pos,rq,escala)
        elif rig.rotation_quaternion.dot(rq)<0:rq=-rq
        rig.rotation_quaternion=rq
        for campo,valor in [('location',pos),('rotation_quaternion',rq),('scale',vec(escala))]:
            blocos.setdefault(campo,[]).append(tuple(valor))
        if not eco:
            xf=M.Translation(pos)@rq.to_matrix().to_4x4()
            poses[i][f]=dict(peR=xf@(D['Foot_R']@H['Foot_R']),peL=xf@(D['Foot_L']@H['Foot_L']),rosto=xf@(D['Head']@(H['Head']+Z*.17)),R=xf@(D['Wrist_R']@(H['Wrist_R']-.054*Z)),L=xf@(D['Wrist_L']@(H['Wrist_L']-.054*Z)),boca=xf@(D['Head']@(H['Head']+P(0,-.202,.078))),centro=xf@(D['Chest']@H['Chest']))
        for b in bones:
            n=b.name
            if not b.parent or D[n] is D[b.parent.name]:continue
            local=R[n].inverted()@D[b.parent.name].inverted()@D[n]@R[n]
            q=local.to_quaternion()
            if n in prev and prev[n].dot(q)<0:q=-q
            prev[n]=q
            pb=rig.pose.bones[n];pb.rotation_mode='QUATERNION'
            pb.location=local.translation;pb.rotation_quaternion=q
            for prop in ['location','rotation_quaternion']:
                if f==periodo.start:pb.keyframe_insert(prop,frame=f,group=n)
                blocos.setdefault(pb.path_from_id(prop),[]).append(tuple(getattr(pb,prop)))
    ad=rig.animation_data
    for fc in ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves:
        if fc.data_path not in blocos:continue
        dados=np.array(blocos[fc.data_path],'f')[:,fc.array_index]
        pontos=fc.keyframe_points
        pontos.clear();pontos.add(len(periodo))
        pontos.foreach_set('co',np.column_stack((periodo,dados)).astype('f').ravel())
        pontos.foreach_set('interpolation',np.ones(len(periodo),'i'))
        fc.update()
    return rig
vitor=atuar(0,'Victor')
gbitti=atuar(1,'Gbitti')
for eco in [1,2,3]:atuar(1,'Eco %d'%eco,eco)
