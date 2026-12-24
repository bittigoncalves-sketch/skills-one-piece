"""Efeitos do jogo, sons espaciais e percussão para a montagem de 90 segundos."""
import sys,wave
from pathlib import Path
out=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(out.parent/'sons'),str(out/'fonte')]
from plano import *
from sintese import *
import sintese as s
iniciar({'quadros':TOTAL-1,'fps':30},221)
cache={}
def amostra(nome):
    if nome not in cache:
        with wave.open(str(out.parents[1]/'assets/audio'/(nome+'.wav'))) as w:
            n=w.getnchannels();hz=w.getframerate()
            assert w.getsampwidth()==2
            x=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,n).mean(1)/32768.
            x=x[np.argmax(abs(x)>.036*abs(x).max()):]
            cache[nome]=(x,hz)
    return cache[nome]
def jogo(f,nome,v,pan=0,tom=1,d=1):
    if '/' not in nome and not nome.startswith('goro'):nome='oficiais/doll/'+nome
    x,hz=amostra(nome)
    idx=np.arange(0,min(len(x),hz*tom*d),tom*hz/FS)
    y=np.interp(idx,np.arange(len(x)),x)
    y*=np.minimum(1,np.arange(len(y))[::-1]/1740)
    por(f-1,y/max(.13,np.max(abs(y))),v,pan)
def vezes(t):return eventos(t)
def lado(f):return -1 if trecho(f)[4]==1 else 1
# Tambores se calam na pausa. O último assalto sobe uma terça.
for j,f in enumerate(range(1,2673,9)):
    t=origem(f)
    if 386<t<506 or 1047<t<1129 or 224<t<233:continue
    oitava=[1,.89,1.19][trecho(f)[4]]
    n=[55,55,65.41,49,41.2,49,51.91,51.91][j//4%8]*oitava
    if j%2==0:
        tom(f-1,.39,.143,[n*1.16,n,n],-.16,3.1)
        tom(f-1,.24,.12,[178,56,47],.05,6.94)
    if j%4==2:
        vento(f-2,.146,.164,.16,228,8900)
        tom(f-1,.129,.073,[197,152],-.15,7)
    if j%8 in [0,3,6]:
        for a in [2,3,4,6]:tom(f-1,.93,.038,[n*(a-.009),n*a],.23,3.36)
    vento(f+3,.055,.047,.36*(-1)**j,3450,7710)
for h,i,tipo,k in trocas:
    for f in vezes(h):
        pan=lado(f)*(.22 if i else -.22)
        chute=tipo=='chute'
        jogo(f-4,'kick_air' if chute else 'soco_ar',.36,pan,1.24,.26)
        jogo(f,'kick' if chute else 'hit_light',.42,-pan,1.13,.276)
        jogo(f,'corpo/dano_'+('pesado' if chute else 'leve')+'_'+str(1+f%3),.49,-pan,1.07,.38)
        pancada(f-1,.69 if chute else .57,-pan,.86 if chute else 1.19)
        if chute:fragmentos(f,.23,.17,9)
for j,t in enumerate([-70,-7,26,183,204,216,234,528,565,687,872,904,956]):
    for f in vezes(t):
        jogo(f,'sprint' if j%3==0 else 'dash',.37,.38*(-1)**j,1.18,.47)
        vento(f-1,.285,.294,[.47,-.47] if j%2 else [-.53,.53])
        for k in range(3):jogo(f+k*5,'corpo/aterrissagem_leve_'+str(k+1),.17,.19,1.29,.19)
for t in [230,522]:
    for f in vezes(t):
        jogo(f,'wall_run' if t==230 else 'knockdown',.47,-.42 if t==230 else .42,.91,.53)
        estrondo(f-1,.85)
        fragmentos(f,.5,.54)
        jogo(f+7,'dash_air',.38,0,1.31,.34)
for f in vezes(96):
    for j in range(5):vidro(f-1+j*2,.11,365+j*126,-.47)
for f in vezes(126):
    vento(f-6,.366,.94,[-.72,.72],387,7850)
    pancada(f-1,.65,-.51,.87)
    if trecho(f)[4]==1:vento(f,.27,.82,[.77,-.58],779,5470)
for t in [143,281,499,790,937,1051,1134,1164]:
    for f in vezes(t):
        estrondo(f-1,.89)
        fragmentos(f-1,.72,.37)
for t in [172,179,754,1031]:
    for f in vezes(t):tom(f-1,.139,.13,[917,1250],.22)
for f,h in zip(vezes(196),vezes(255)):
    d=(h-f)/30
    vento(f-1,d,.68,[.71,-.64],74,1790,5)
    vento(f+2,d*.93,.38,[.42,-.44],470,5700,13)
    for j in range(f,h-3,4):
        fragmentos(j,.143,.154,10)
        tom(j,.12,.084,[187,73,51],s.ru(-.63,.63))
for f in vezes(281):
    jogo(f-2,'goro_shunshin',.53)
    for k in [-1,1]:tom(f+k*2,.26,.24,[385,1501,101],k*.77)
for j,t in enumerate(tiros):
    h=t+17 if t<380 else t+119
    for f,q in zip(vezes(t),vezes(h)):
        tom(f-1,.124,.18,[1759,496,107],.46*lado(f))
        pancada(f-1,.227,.42*lado(f),1.83)
        vento(f-1,.184,.177,[.55,-.5])
        jogo(q,'hit_light',.257,-.4*lado(f),1.39,.123)
for t in [382,390,396,407,420,504,853,863,874,887,902,919,938,960]:
    for f in vezes(t):
        vidro(f-1,.17,1320 if t%2 else 844,-.13)
        tom(f-1,.047,.281,[2600,200],.4)
for f in vezes(397):
    tom(f-1,3.58,.112,[202,81,49],0,1.47)
    jogo(f,'stun',.18)
for f in vezes(421):jogo(f-2,'soru',.55)
for j,t in enumerate(socos):
    for f in vezes(t):
        pan=.34*(-1)**j
        vento(f-4,.112,.27,pan)
        jogo(f,'corpo/dano_leve_'+str(j%3+1),.47,pan,1+s.ru(-.12,.13),.169)
        pancada(f-1,.54,pan,1.01+.19*(j%2))
        if j==11:
            jogo(f,'uppercut',.64,-.15,.88)
            fragmentos(f,.5,.39,53,True)
for t in [553,998]:
    for f in vezes(t):
        jogo(f-8,'goro_carga',.28,.42,1.6,.49)
        jogo(f,'goro_sango',.47,.42,1.1,.33)
        jogo(f+9,'goro_mamaragan',.35,-.12,.72)
for t in raios:
    for f in vezes(t):
        jogo(f,'goro_elthor',.43,-.26,1.31,.44)
        vento(f-3,.198,.38,0,934,9050)
        estrondo(f+2,.63)
for t in [636,666,981,1108,1124]:
    for f in vezes(t):
        for j,n in enumerate([330,495,659,987]):vidro(f+2*j,.113,n,.34)
for f,h in zip(vezes(734),vezes(780)):
    for j in range(f,h,4):tom(j,.24,.105,[233+16*(j-f),318+15*(j-f)],-.41)
    vento(h-4,1.36,.91,[-.68,.61],117,5843,9)
    jogo(h,'goro_mamaragan',.44,0,1.33,.96)
    for j in range(12):tom(h+2*j,.366,.102,[244,103,51],.25)
for t in [851,902,963]:
    for f in vezes(t):tom(f,1.16,.26,[287,88,48],-.31)
vento(vezes(1051)[0],1.95,.287,[.65,-.41],2700,8999)
fragmentos(vezes(1051)[0],1.56,.21,100,True)
for j,n in enumerate([55,110,164.8,220]):tom(2673,.84,.17,n,0,3.7)
# Galeria. Som parte da posição da ação e se alterna nos dois canais.
for n in salvas:
    f=n+670
    tom(f-1,.103,.226,[2203,724,179],.44 if n<516 else -.44)
    jogo(f+7,'hit_light',.21,0,1.6,.115)
for n in cortes_ar:
    vento(664+n,.36,.65,[-.74,.71],315,6280)
    pancada(672+n,.39,-.47,1.4)
    vidro(671+n,.22,1040,.54)
for a,b in sopros:
    vento(a+670,(b-a+11)/30,.73,[.57,-.49],94,2100,4)
    for n in range(a,b,4):fragmentos(n+672,.17,.17,16)
for a,b in feixes:
    for n in range(a-13,a+5,2):tom(n+670,.18,.095,[416+17*(n-a),297,1240],.42)
    jogo(a+670,'goro_mamaragan',.44,.41,1.2,1.08)
    vento(670+a,(b-a)/30,.94,[.57,-.52],108,3824,8)
    for n in range(a,b,5):tom(n+670,.24,.131,[186,207,67],-.39)
for n in (316,363,903,1035,1086,1303,1331):
    jogo(n+668,'wall_run',.56,.51 if n<900 else -.38,1.12,.64)
for n in (85,172,285,389,528,582,762,914,1011,1125,1280,1354):
    jogo(n+668,'dash_air',.47,.31,1.14,.37)
    vento(n+667,.37,.28,[.42,-.5])
for n in (436,612,791,993,1156,1404,1494):
    jogo(n+670,'knockdown',.44,-.13,.96,.45)
    fragmentos(n+669,.42,.29,21)
for n in (516,1368):
    jogo(n+667,'goro_shunshin',.53,.2,1.08,.38)
    estrondo(n+670,.91)
    vidro(n+672,.32,876,-.33)
gravar(out/'duelo.wav',fechar())
print(len(cache),'amostras do projeto',sorted(cache),flush=True)
