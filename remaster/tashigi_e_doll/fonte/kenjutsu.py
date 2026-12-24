def w_fio(t):return janela(t,1,10,21,33)
"""A pose da Shigure determina os dois punhos. Distâncias em metros no espaço da armadura."""
def esgrima(t,D,hip,inc,giro,pivot):
    # Poses de guarda, carga, passagem no alvo, continuação do fio e volta.
    # Cada chave guarda tempo, azimute, elevação e posição do centro da pega em relação aos ombros.
    guarda=(0,18,20,.024,.304,-.156)
    if dash:
        seq=[(5,44,4,.072,.26,-.17),(11,64,-18,.104,.29,-.19),(17,57,-14,.113,.32,-.14),(24,28,9,.066,.34,-.11)]
    elif pulo:
        seq=[(6,47,-16,.1,.27,-.22),(13,43,33,.05,.32,-.04),(21,22,48,-.02,.31,.035),(29,-19,11,-.05,.34,-.09),(35,-24,-18,-.04,.27,-.21)]
    elif corte and not ar:
        seq=[(6,61,-29,.105,.247,-.18),(11,82,-36,.14,.25,-.17),(13,55,-23,.079,.32,-.144),(15,-2,9,0,.382,-.067),(18,-73,44,-.12,.28,.075),(22,-53,50,-.096,.245,.059),(28,-11,27,-.032,.309,-.04)]
    elif corte:
        seq=[(6,-57,64,-.105,.235,.085),(11,-79,56,-.117,.255,.12),(13,-48,34,-.077,.309,.062),(15,0,-5,0,.37,-.06),(18,68,-32,.11,.27,-.174),(22,55,-22,.098,.247,-.192),(28,23,-2,.054,.303,-.16)]
    else:
        # O corte atravessa a linha central no quadro 16. A postura se inverte
        # nos retornos laterais para alternar os dois lados sem repetir a guarda.
        lado=1 if i in (5,8) else -1
        h=.071 if i in (7,8) else -.04
        seq=[(5,-lado*37,16,-lado*.067,.262,h+.018),
             (10,-lado*92,8,-lado*.165,.227,h+.044),
             (12,-lado*81,6,-lado*.148,.25,h+.04),
             (14,-lado*48,4,-lado*.081,.315,h+.018),
             (16,0,0,0,.373,h),(18,lado*49,-4,lado*.103,.317,h-.017),
             (21,lado*97,-7,lado*.151,.235,h-.034),
             (25,lado*78,-4,lado*.119,.248,h-.053),
             (32,lado*28,11,lado*.042,.285,-.113)]
        if i<7:
            seq=[(j,az,alt*3.4 if 10<=j<=24 else alt,x,y,z) for j,az,alt,x,y,z in seq]
    poses=[guarda,*seq,(N,*guarda[1:])]
    for a,b in zip(poses,poses[1:]):
        if a[0]<=t<=b[0]:
            f=u(t,a[0],b[0])
            if i<3 or t<10 or t>20:f=e(f,0,1)
            yaw,ang,x,y,z=[v+(w-v)*f for v,w in zip(a[1:],b[1:])]
            break
    # +X local é o bisel, -Z é o comprimento. O giro axial faz o bisel
    # acompanhar a tangente da varredura, inclusive no golpe de volta.
    base_q=rot(-90-ang,0,yaw)
    rolagem=90
    if i>=3:
        dy=(b[1]-a[1])*cos(rad(ang))
        dz=b[2]-a[2]
        alvo=math.degrees(math.atan2(-dz,dy))
        if alvo < -90:alvo+=360
        lado_positivo=ar if corte else lado>0
        descanso=0 if lado_positivo else 180
        if not lado_positivo and alvo<0:alvo+=360
        if not 12<=t<=18:alvo=descanso+(30 if corte else (15 if i<=6 else 5)*(-1 if ar else 1))
        if corte and ar and alvo>180:alvo-=360
        rolagem+=(alvo-90)*w_fio(t)
    q=base_q@rot(0,0,rolagem)
    punhos_q=q@rot(0,0,-90)
    d=q@(-Z)
    meio=D['Chest']@((H['UpperArm_R']+H['UpperArm_L'])*.5)+V((x,-y,z))
    bracos=[]
    for k,suf in lados:
        n='Clavicle'+suf
        pivot(n,D['Chest']@H[n],rot(inc,0,giro))
        ombro=D[n]@H['UpperArm'+suf]
        # O eixo transversal da mão passa pelo cabo, com o polegar do lado da guarda.
        eixo=-k*d
        dentro=punhos_q@unit(V((-k,.35,0)))
        normal=unit(dentro.cross(eixo))
        transversal=eixo.cross(normal)
        qw=M((eixo,-normal,-transversal)).transposed().to_quaternion()@rot(0,k*29)
        desloc=d*(k*separacao*.5)-qw@(H['Grip'+suf]-H['Wrist'+suf])
        sup=H['ForeArm'+suf]-H['UpperArm'+suf]
        inf=H['Wrist'+suf]-H['ForeArm'+suf]
        bracos.append((k,suf,ombro,desloc,sup,inf,qw))
    # Projeta a pega inteira na região que os dois braços alcançam sem esticar ossos.
    for _ in range(6):
        for k,suf,a,off,sup,inf,qw in bracos:
            v=meio+off-a
            meio-=v.normalized()*max(0,v.length-sup.length-inf.length+.003)
    for k,suf,a,off,sup,inf,qw in bracos:
        b,c=ik(a,meio+off,V((k*.74,.21,-1)),sup.length,inf.length)
        assert (c-meio-off).length<.00005
        qa=sup.rotation_difference(b-a);qb=inf.rotation_difference(c-b)
        pivot('UpperArm'+suf,a,qa);pivot('Elbow'+suf,b,qa.slerp(qb,.54))
        pivot('ForeArm'+suf,b,qb);pivot('Wrist'+suf,c,qw)
        for n in ['Hand','Grip']:D[n+suf]=D['Wrist'+suf]
        for dedo in ['Index','Middle','Ring','Little','Thumb']:
            for j in range(1,4):
                n=dedo+str(j)+suf
                ang=([45,94,146] if dedo!='Thumb' else [39,77,108])[j-1]
                pivot(n,D[bones[n].parent.name]@H[n],qw@rot(0,-k*29)@rot(-ang)@rot(0,k*29))
    emp=meio+d*separacao*.5
    pivot('Weapon_R',emp,q@bainha_q.inverted())
    return emp,q
