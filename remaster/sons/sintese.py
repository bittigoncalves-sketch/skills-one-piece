"""Banco procedural da sessão. Tempos de entrada em quadros locais, duração dos sons em segundos."""
import numpy as np, wave
from math import pi
FS=48000
def gravar(path,x):
    with wave.open(str(path),'wb') as w:
        w.setparams((2,2,FS,0,'NONE','NONE'))
        w.writeframes(np.rint(np.clip(x,-1,1)*32767).astype('<i2').tobytes())
def ler(path):
    with wave.open(str(path),'rb') as w:
        assert (w.getnchannels(),w.getframerate(),w.getsampwidth())==(2,FS,2)
        return np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)/32767.
def tempo(d):return np.arange(round(FS*d))/FS
def curva(t,val):
    if np.isscalar(val):return val
    return np.interp(t,np.linspace(0,t[-1],len(val)),val)
def banda(t,a,b):
    f=np.fft.rfftfreq(len(t),1/FS)
    ganho=1/np.sqrt((1+(f/b)**8)*(1+(a/(f+.001))**6))
    sinal=np.fft.irfft(np.fft.rfft(random.standard_normal(len(t)))*ganho,len(t))
    return sinal/(np.std(sinal)*2.6+.00001)
def fase(freq):return 2*pi/FS*np.cumsum(freq)
def env(t,a=.001,dec=5):return np.minimum(1,t/a)*np.exp(-dec*t/t[-1])*np.minimum(1,(t[-1]-t)/.014)
def sino(t):return np.maximum(0,np.sin(pi*t/t[-1]))**1.4
def iniciar(c,seed):
    global mix,fps,random,ru
    fps=c['fps']
    random=np.random.default_rng(seed)
    ru=random.uniform
    mix=np.zeros(((c['quadros']+1)*FS//fps,2))
def por(j,y,v,pan=0):
    i=round(j*FS/fps)
    a=max(0,-i);b=min(len(y),len(mix)-i)
    if b<=a:return
    p=np.clip(curva(np.arange(len(y)),pan),-.96,.96)
    for ch in range(2):
        mix[i+a:i+b,ch]+=(y*v*np.sqrt(1+(-1 if ch==0 else 1)*p))[a:b]
def vento(j,d,v,p=0,grave=130,alto=2800,ritmo=0):
    t=tempo(d);u=t/d
    ar=banda(t,grave,grave*3.5)+.55*banda(t,grave*2,alto)*np.exp(-((u-.59)*4)**2)
    ar+=.17*banda(t,alto*.83,alto*1.69)*np.exp(-((u-.48)*8)**2)
    por(j,ar*sino(t)*(.76+.24*np.cos(ritmo*t*2*pi)),v,p)
def tom(j,d,v,f,p=0,dec=5):
    t=tempo(d)
    a=fase(np.full(len(t),f) if np.isscalar(f) else curva(t,f))
    por(j,(np.sin(a)+.22*np.sin(2*a+.3)+.08*np.sin(a*3.01))*env(t,.002,dec),v,p)
def pancada(j,v=1,p=0,baixo=1):
    # Estalo inicial, corpo com queda de afinação, couro e cauda de ar.
    t=tempo(.47/baixo)
    a=fase(baixo*(51+148*np.exp(-85*t)+62*np.exp(-16*t)))
    y=(np.sin(a)+.31*np.sin(2*a)+.24*np.sin(3.04*a))*env(t,.001,7)
    y+=banda(t,76*baixo,326*baixo)*env(t,.002,8)*1.38
    y+=banda(t,510,2600)*env(t,.0004,36)*1.65
    y+=banda(t,3800,9700)*env(t,.0002,84)*1.05
    por(j,y,v,p)
    vento(j+.008*fps,.156,.39*v,p,186,1450)
def estrondo(j,v=1):
    pancada(j,v,0,.77)
    t=tempo(1.14)
    y=banda(t,39,146)*1.55+.74*banda(t,178,522)+.36*banda(t,1100,4600)*np.exp(-t*6)
    por(j,y*env(t,.023,4.8),v,[-.17,.19,0])
    tom(j,1,.55*v,[96,54,43,39,34])
    for i in range(4):pancada(j+fps*ru(.027,.17),.23*v,ru(-.8,.8),ru(.88,1.52))
def fragmentos(j,d,v,n=22,cristal=False):
    for i in range(n):
        z=ru(0,1)**1.48
        t=tempo(ru(.018,.097))
        f=ru(840,4250) if cristal else ru(310,1170)
        a=2*pi*t*f
        y=banda(t,1400,9600)+.77*banda(t,f*.84,f*1.16)
        if cristal:y+=np.sin(a)+.34*np.sin(a*1.52)
        por(j+z*d*fps,y*env(t,.00035,6),v*(1-z*.88)*ru(.35,1),ru(-.94,.94))
def ploc(j,v=.4,p=0,ratio=1):
    t=tempo(.131)
    a=fase(ratio*(184+617*np.exp(-t*64)+109*np.sin(t*65)))
    por(j,(np.sin(a+.34*np.sin(2*a))+.84*banda(t,410,2740))*env(t,.001,7),v,p)
def puxar(j,d,v,p=0):
    t=tempo(d)
    a=fase((107+279*(t/d)**1.34+14*np.sin(t*42))*ru(.84,1.15))
    y=.51*np.sin(a+.37*np.sin(2*a))+banda(t,360,1070)+.45*banda(t,1210,2600)
    por(j,y*sino(t),v,p)
    vento(j,d,v,p,108,1690)
def cola(j,v=1,d=.31):
    goma(j,.85*v,d)
    for i in range(15):
        ploc(j+ru(0,d)*fps,ru(.081,.232)*v,ru(-.64,.64),ru(.39,1.92))
    vento(j,d,.55*v,[-.35,.48],230,1200)
def roda(j,d,v):
    t=tempo(d)
    pulsa=(.53+.21*np.cos(t*2*pi*6.6+np.sin(t*4))+.1*np.cos(t*2*pi*17.5))
    y=pulsa*(banda(t,47,179)+.56*banda(t,291,982)+.13*banda(t,1560,4800))
    por(j,y*np.minimum(1,sino(t)**.38*1.6),v,[0,-.52,.4,-.29,.35,0])
    for i in range(int(d*9)):
        ploc(j+fps*i/9,ru(.062,.145)*v,.42*np.sin(i*.27),ru(.26,.52))
def vidro(j,v,f,p=0):
    for m,g,d in [(1,1,.45),(1.006,.48,.39),(2.72,.36,.23),(4.14,.15,.17)]:
        tom(j,d,g*v,[f*m*1.05,f*m,f*m*.99],p)
def lamina(j,d,v,p=0,ratio=1):
    vento(j,d,1.19*v,p,350*ratio,5200)
    t=tempo(d)
    a=fase(ratio*curva(t,[640,1740,1120,530,326]))
    por(j,sino(t)*(.37*np.sin(a)+.19*np.sin(a*1.51)+.54*banda(t,2730,9810)),v,p)
def asas(j,d,v,p=0,hz=4):
    for i in range(int(d*hz)):
        z=j+fps*(i+ru(-.08,.08))/hz
        k=ru(.56,1.11)*v
        vento(z,.49/hz,k,p,ru(82,145),1640)
        vento(z+.081*fps,.33/hz,k*.5,p,410,3060)
        fragmentos(z,.083,.13*k,4)
def corvo(j,v,p=0,ratio=1):
    # Grasnado com vibração irregular, formantes de garganta e ar na expiração.
    t=tempo(.355/ratio);u=t/t[-1]
    f=ratio*curva(t,[398,542,628,581,543,396,287])*(1+.041*np.sin(113*t)+.066*banda(t,30,120))
    a=fase(f)
    y=np.zeros_like(t)
    for i in range(1,13):
        amp=.18/i+.63*np.exp(-((f*i-1534)/482)**2)+.21*np.exp(-((f*i-2934)/691)**2)
        y+=amp*np.sin(i*a+ru(0,2*pi))
    y+=.73*banda(t,680,3510)
    y*=.56+.39*np.sin(2*pi*(60*t+12*t*t))+.21*banda(t,38,116)
    por(j,np.tanh(1.45*y)*np.interp(u,[0,.08,.24,.61,.85,1],[0,.39,1,.8,.37,0]),v,p)
def fechar():
    # Reflexões laterais breves. A soma direta preserva o ataque no centro.
    x=mix.copy()
    for d,g in [(.023,.115),(.047,.099),(.078,.082),(.118,.068),(.164,.047),(.217,.029)]:
        for ch in range(2):
            n=int(FS*(d+.006*ch))
            x[n:,ch]+=mix[:-n,1-ch]*g
    # Cauda estéreo curta com reflexões decorrelacionadas.
    t=tempo(.65)
    n=len(x)+len(t)
    for ch in range(2):
        ir=banda(t,146,4201)*env(t,.042,6)
        ir*=.136/np.linalg.norm(ir)
        x[:,ch]+=np.fft.irfft(np.fft.rfft(mix[:,ch],n)*np.fft.rfft(ir,n),n)[:len(x)]
    x=np.tanh(x*.91)
    n=round(FS*.055)
    x[-n:]*=np.linspace(1,0,n)[:,None]
    x[:48]*=np.linspace(0,1,48)[:,None]
    assert np.all(np.isfinite(x)) and np.max(abs(x))>.2
    return .65*x/max(.83,np.max(abs(x)))
def goma(j,v,d=.3):
    # Microgotas ascendentes e sucção, com densidade maior no rompimento.
    for i in range(25):
        z=ru(0,1)
        t=tempo(ru(.032,.111))
        f=ru(232,1103)
        a=fase(f*(.54+1.88*(t/t[-1])**1.45))
        por(j+z*d*fps,(np.sin(a)+.27*np.sin(2*a)+.36*banda(t,812,3201))*env(t,.008,4.3),v*ru(.079,.26),ru(-.65,.65))
    tom(j,d,.27*v,[126,269,86,287,118],0,2)
