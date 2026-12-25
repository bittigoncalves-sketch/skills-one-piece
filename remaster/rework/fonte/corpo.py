"""Cinemática da base. Um quadro local por amostra, sem alterar a pose de descanso."""
from formas import *
def u(t,a=0,b=1):return max(0,min(1,(t-a)/(b-a)))
def e(t,a,b):
    x=u(t,a,b);return x*x*(3-2*x)
def janela(t,a,b,c,d):return e(t,a,b)*(1-e(t,c,d))
def ik(a,b,pole,l1,l2):
    v=b-a;d=min(l1+l2-.00001,max(abs(l1-l2)+.001,v.length));w=v.normalized()
    m=(l1*l1+d*d-l2*l2)/(2*d)
    return a+m*w+unit(pole-w*pole.dot(w))*sqrt(max(0,l1*l1-m*m)),a+w*d
# Elevação e abertura de cada braço, giro do tórax, inclinação e flexão das pernas.
gestos={
 'tiro':(91,-9,28,58,-26,12,.054),'corte':(114,-53,24,83,-51,16,.076),
 'campo':(66,72,66,72,0,14,.102),'corrida':(85,-31,32,120,-26,29,.081),
 'leque':(95,56,57,85,27,0,.038),'giro':(86,84,92,86,0,7,.025),
 'cruz':(107,-38,79,-38,5,15,.074),'chuva':(132,68,132,68,0,-13,.02),
 'mordida':(39,117,49,111,5,34,.065),'bando':(116,46,82,73,-12,-6,.022),
 'asas':(48,68,48,68,0,-6,.016),'bruma':(94,-4,72,-25,-12,15,.06),
 'estouro':(104,-8,42,85,-34,16,.09),'prender':(72,-10,107,42,-18,7,.049),
 'flutuar':(64,77,44,64,10,0,.012),'soco':(89,-11,22,74,-32,18,.065),
 'terra':(26,-4,56,81,-23,37,.153),'combo':(97,12,92,13,0,9,.049),
 'massa':(53,77,53,77,0,-7,.015),'anel':(90,88,90,88,0,0,.038),
 'apontar':(102,-12,33,13,-23,7,.026),'relogio':(137,51,137,51,0,-8,.047),
 'mergulho':(41,92,40,98,7,20,.129),'evocar':(151,22,123,53,13,-14,.044),
 'puxar':(43,51,57,56,19,-11,.09),'selar':(92,-25,90,-25,-6,9,.063),
 'onda':(94,7,58,83,-27,10,.055),'notas':(98,1,112,53,-20,3,.029),
 'grande':(108,71,108,71,0,-4,.04),'forte':(33,75,33,75,0,0,.017),
 'muro':(121,60,121,60,0,-10,.029),'canhao':(65,67,65,67,0,-6,.045),
 'gigante':(56,62,30,83,-9,8,.04),'cupula':(114,-17,114,-17,0,11,.068),
 'sombra':(41,64,41,64,0,12,.068),'gelo':(48,66,48,66,0,4,.034)}
def animar(rig,nome,gesto,inicio,N):
    bones=rig.data.bones;head={b.name:b.head_local.copy() for b in bones};rest={b.name:b.matrix_local.copy() for b in bones}
    prev={};poses=[]
    for t in range(N+1):
        D={'Raiz':M.Identity(4)}
        def pivot(n,p,q):D[n]=M.Translation(p)@q.to_matrix().to_4x4()@M.Translation(-head[n])
        a,b,c,d,tw,tilt,down=gestos[gesto]
        duplo=gesto in ('terra','puxar','selar','campo','cupula','muro')
        pre=janela(t,0,10,10,18);atk=janela(t,10,19,N-17,N)
        sustain=janela(t,16,22,N-20,N-6)
        hit=janela(t,13,18,18,26)
        ritmo=sin((t-16)*pi/5)*sustain
        if gesto=='puxar':
            v=janela(t,10,18,33,44)
            a+=55*v;c+=42*v;b-=42*v;d-=48*v;tilt+=24*v
        if gesto=='corte':
            b+=116*(1-e(t,14,26));a-=69*(1-e(t,14,26));tw+=68*(1-e(t,14,26))
        if gesto=='combo':tw+=ritmo*26;a+=ritmo*12;c-=ritmo*12
        if gesto=='notas':a+=12*ritmo;b+=22*ritmo
        if gesto=='canhao':tilt+=5*ritmo
        if gesto=='giro':tw+=13*sin(t*.24)
        if gesto=='mergulho':tilt+=7*sin(t*.17)
        caida=.022+.068*pre+down*atk+.021*hit
        giro=-7+(-tw*.62+8)*pre+(tw+7)*atk
        inc=4+(-12 if duplo else 11)*pre+(tilt-4)*atk+4*hit
        hip=V((giro*.00095,.054*pre-.044*atk-.022*hit,.533-caida))
        pivot('Torso',hip,rot(0,0,giro*.42))
        for n,w in [('SpineLower',.35),('SpineMid',.67),('Chest',1),('Neck',.62),('NeckUpper',.37),('Head',.17)]:
            pivot(n,D[bones[n].parent.name]@head[n],rot(inc*w,giro*.12*w,giro*w))
        for suf,k in [('_R',1),('_L',-1)]:
            thigh=D['Torso']@head['Thigh'+suf]
            step=janela(t,4,16,N-12,N)
            foot=V((k*(.122+.046*step),-k*(.08+.093*step),.0703125+.041*sin(pi*step)))
            if gesto in ('corrida','gigante','mordida'):
                stride=sin((t-14)*(.35 if gesto=='corrida' else .22))*k
                foot.y+=.151*stride*sustain;foot.z+=.176*max(0,cos((t-14)*(.35 if gesto=='corrida' else .22))*k)*sustain
            if gesto in ('asas','flutuar','chuva'):foot.z+=(.08+.042*k)*sustain
            knee,foot=ik(thigh,foot,V((k*.39,-1,.02)),.28125,.2109375)
            qa=(-Z).rotation_difference(knee-thigh);qb=(-Z).rotation_difference(foot-knee)
            pivot('Thigh'+suf,thigh,qa);pivot('Knee'+suf,knee,qa.slerp(qb,.55))
            pivot('Shin'+suf,knee,qb);pivot('Foot'+suf,foot,rot(0,0,k*14))
            elev,ab=(a,b) if k==1 else (c,d)
            wind=(143 if gesto=='terra' else 96 if duplo else 29 if k==1 else 71)
            elev=23+(wind-23)*pre+(elev-23)*atk
            ab=28+((4 if duplo else 84 if k==1 else -13)-28)*pre+(ab-28)*atk
            cl='Clavicle'+suf
            pivot(cl,D['Chest']@head[cl],rot(0,-k*max(0,elev-63)*.18,giro-k*11))
            shoulder=D[cl]@head['UpperArm'+suf]
            bend=49+33*pre-(39 if (k==1 or duplo or c>60) else 17)*atk
            if gesto=='combo':bend+=29*(1+k*ritmo)*sustain
            if gesto=='puxar':bend+=73*janela(t,35,44,N-19,N)
            yaw=k*ab
            qa=rot(-elev+bend*.48,0,yaw);qb=rot(-elev-bend*.52,0,yaw)
            elbow=shoulder+qa@(-Z*.234375);hand=elbow+qb@(-Z*.1640625)
            pivot('UpperArm'+suf,shoulder,qa);pivot('Elbow'+suf,elbow,qa.slerp(qb,.55))
            pivot('ForeArm'+suf,elbow,qb);pivot('Wrist'+suf,hand,qb)
            for digit in ('Index','Middle','Ring','Little','Thumb'):
                for j in (1,2,3):
                    n=digit+str(j)+suf;par=bones[n].parent
                    while par.name not in D:par=par.parent
                    m=D[par.name];ang=[23,59,63][j-1]
                    if gesto in ('apontar','notas','tiro') and digit=='Index':ang*=1-atk
                    if digit=='Thumb':ang*=.52
                    pivot(n,m@head[n],m.to_quaternion()@rot(ang))
        for bone in bones:
            if bone.name not in D:D[bone.name]=D[bone.parent.name]
        # Retalhamento em grupos rígidos. A peça volta à sua matriz original no fim.
        if nome=='bara':
            for n in D:
                side=1 if n.endswith('_R') else -1 if n.endswith('_L') else 0
                off=V((0,0,.32 if n=='Head' else .19 if n in ('Neck','NeckUpper','Chest') else .09 if n=='SpineMid' else 0))
                if side:
                    if n.startswith(('Foot','Ball','Shin','Knee','Thigh')):off=V((.13*side,0,-.09))
                    else:off=V((side*(.49 if n.startswith(('Fore','Wrist','Hand','Grip','Weapon','Thumb','Little','Ring','Index','Middle')) else .25),.06,.18+.13*sin(t*.26+side)))
                    if gesto=='giro':off*=1.36
                if n!='Raiz':D[n]=M.Translation(off*atk)@D[n]
        spin=360*(2 if nome=='bara' else 1)*e(t,10,N-11) if gesto=='giro' else 0
        lift=(.39 if gesto in ('asas','flutuar','chuva') else .22 if nome=='bara' else 0)*atk
        if gesto=='mergulho':lift=-.921*janela(t,11,23,N-24,N-10)
        dist={'corrida':2.67,'mordida':1.33,'mergulho':2.65,'gigante':1.21}.get(gesto,0)
        y=-dist*janela(t,10,21 if gesto=='mordida' else N-21,N-19,N)
        xf=M.Translation((0,y,lift))@rot(0,0,spin).to_matrix().to_4x4()
        for n in D:
            if n!='Raiz':D[n]=xf@D[n]
        poses.append((D,head))
        for bone in bones:
            n=bone.name
            if not bone.parent:continue
            m=rest[n].inverted()@D[bone.parent.name].inverted()@D[n]@rest[n]
            if m.is_identity and n not in prev:continue
            q=m.to_quaternion()
            if n in prev and q.dot(prev[n])<0:q.negate()
            prev[n]=q
            pb=rig.pose.bones[n];pb.rotation_mode='QUATERNION'
            pb.location=m.translation;pb.rotation_quaternion=q
            for prop in ('location','rotation_quaternion'):pb.keyframe_insert(prop,frame=inicio+t,group=n)
    return poses
