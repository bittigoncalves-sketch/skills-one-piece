from formas import *
# Tons de polpa, relevo, haste e fundo entre os gomos.
cores={
'atsu':'dc1626 ff4930 d4ac13 ff8800+2','bara':'713bc9 c280ff 593981 422170',
'batto':'79168d e353d5 5ab676 390c58','gasu':'9845d6 d697ff 93c338 622ea6',
'mochi':'f3cfe5 fff9ff 1a9385 d997c9','noro':'9e2ae0 e172ff 54aa28 6d169d',
'numa':'71451b af7827 a3aa21 4f3516','ori':'9a5af3 d5a4ff f5af21 6533a2',
'oto':'4847b9 85dbff ffba47 291b68','shiro':'9093a8 e0e4f5 e8ad32 52566c',
'susu':'332c3d 62506c 72527e 18121e','yuki':'d1e4ff ffffff d19a54 7eafff'}
def asa(morcego=True):
    g=G()
    if morcego:
        for a,b in zip([(.08,-.12),(.39,-.29),(.69,-.23)],[(.39,-.29),(.69,-.23),(1,.08)]):
            pts=[(.04,.09),(.44,.52),b]
            pts.extend([(b[0]*(1-t)+a[0]*t,b[1]*(1-t)+a[1]*t+.105*sin(t*pi)) for t in [.2,.4,.6,.8,1]])
            g.prism(pts,.038,'940c36').tube([(.44,-.025,.52),(b[0],-.025,b[1])],[.03,.009],'2b082b')
        g.tube([(0,0,0),(.22,0,.3),(.44,0,.52),(.68,0,.46),(.89,0,.29),(1,0,.08)],[.07,.055,.05,.038,.024,.008],'220e2b')
        g.line((.44,0,.52),(.39,0,.63),[.04,.001],'ff5470')
    else:
        for i in range(8):
            a=i/7
            g.prism([(0,.01),(.44,.54),(.96-.45*a,.6-.83*a),(.72-.48*a,.29-.62*a)],.046,['211631','392440'][i%2])
    return g
def cristal(h='93cdff'):
    return G().tube([(0,0,0),(0,0,.16),(0,0,.69),(0,0,1)],[.11,.185,.135,.0002],h,6,False).line((0,-.15,.19),(0,-.13,.69),[.022,.004],'dffaff+1',4)
def espiral(r,h):
    pts=[];w=[]
    for i in range(48):
        t=i/47;a=3.25*pi*t;d=r*(.043+.88*t)
        pts.append((d*cos(a),d*sin(a),sqrt(r*r-d*d)*.95));w.append(r*(.048+.094*sin(pi*t)**.55))
    return G().tube(pts,w,h)
def fruta(nome,col):
    body,shine,stem,core=cores[nome].split();g=G();s=G();det=G()
    if nome=='bara':
        g.box(O,1.65,body,bevel=.12)
        for q in [rot(90,0,a) for a in range(0,360,90)]+[rot(),rot(180)]:
            for i in [-1,1]:
                for j in [-1,1]:
                    g.put(espiral(.375,shine),q@V((i*.374,j*.374,.80)),q,(1,1,.18))
        det.line((0,0,.85),(0,0,.93),1,'edb849',32).line((0,0,.93),(0,0,1.32),[.64,.56],'ffc451',32)
        det.line((0,0,.95),(0,0,1.09),[.65,.625],'c02b29',32)
    else:
        g.ball(O,(.899,.899,.905),core,28)
        for j,(z,n) in enumerate([(-.80,5),(-.45,8),(.05,9),(.54,7),(.84,4)]):
            for i in range(n):
                t=tau*(i+.44*(j%2))/n;v=V((sqrt(1-z*z)*sin(t),-sqrt(1-z*z)*cos(t),z))
                q=Z.rotation_difference(v)@rot(0,0,i*45)
                r=[.267,.32,.334,.315,.24][j]
                h='69b3ed' if nome=='gasu' and (i+j)%4==1 else body
                g.ball(.79*v,(r,r,r*.85),h,16,q)
                g.put(espiral(r,shine),.79*v,q,(1,1,.91))
        for d in (-1,1):
            if nome=='batto':det.put(asa(),(d*.76,.12,.48),rot(0,-d*12,0 if d>0 else 180),1.14)
            if nome=='oto':
                det.arc((d*.90,0,0),.57,.105,'f8c453#',rot(90,0,90)).ball((d*1.06,0,0),(.21,.48,.48),'262148')
                for k in range(3):det.arc((d*(1.24+k*.15),0,0),.22+.08*k,.032,shine+'+1',rot(0,90))
            if nome=='shiro':
                x=d*.58
                det.line((x,0,.54),(x,0,1.23),.3,body,12)
                for k in range(8):det.box((x+.26*cos(k*pi/4),.26*sin(k*pi/4),1.28),(.14,.13,.18),shine,rot(0,0,45*k))
                det.line((x,0,1.17),(x,0,1.77),.024,stem).box((x+.16,0,1.65),(.32,.035,.19),'b82039')
        if nome=='yuki':
            for i in range(13):
                a=tau*i/13;det.put(cristal(),(.78*cos(a),.78*sin(a),.37*(-1)**i),rot(0,56 if i%2==0 else 134,360*i/13),.67)
        if nome=='ori':
            for k in range(8):
                q=rot(0,0,k*45)
                det.tube([q@V((r,0,z)) for r,z in [(.36,-1),(.99,-.53),(1.13,0),(.99,.53),(.36,1)]],.028,'432b63#')
        if nome=='numa':
            for k in range(12):
                a=k*pi/6;p=V((cos(a),sin(a),0))
                det.tube([p*.32+Z*.92,p*.78+Z*.75,p*.96+Z*.48,p*1.07+Z*(.12+.2*sin(5*a))],[.18,.15,.09,.05],'939523')
        if nome=='susu':
            rng=random.Random(664)
            for k in range(195):
                v=unit([rng.uniform(-1,1) for _ in range(3)])
                det.ball(v*1.063,rng.uniform(.01,.046),'151121',6)
        if nome=='mochi':g.ball((0,0,-.94),.232,body)
        if nome=='noro':det.arc((0,0,.87),.54,.06,'ebbd32#')
    z=1.32 if nome=='bara' else .845
    s.tube([(0,0,z),(.02,0,z+.28),(-.06,0,z+.49),(-.1,0,z+.54)],[.19,.102,.07,.05],stem,12)
    for d in [-1,1]:
        pts=[(-.06,0,z+.48)]
        for i in range(31):
            a=pi*(1.23-i/18);r=(.37-.0094*i)*(.76 if d<0 else 1)
            pts.append((d*(.54+r*cos(a))-.06,0,z+.72+r*sin(a)))
        s.tube(pts,[.084-.00145*i for i in range(32)],stem if nome!='yuki' else 'f4fcff',12)
    obs=[]
    for obj,label in [(g,'Polpa e espirais'),(s,'Haste'),(det,'Adornos')]:
        if obj.v:
            obj.v=[V(v)*.145 for v in obj.v]
            obs.append(obj.make(label,col))
    return obs
