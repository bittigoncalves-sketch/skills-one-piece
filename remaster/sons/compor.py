"""Partituras sincronizadas aos clipes. Gera WAVs sem música, voz ou amostras externas."""
from pathlib import Path
import json, sys
from sintese import *
root=Path(__file__).resolve().parents[1]/'0.1'
def mochi(c):
    k=c['tecla'];js=c['impactos']
    if k=='M':
        for i,j in enumerate(js):
            p=[.32,-.32,.12,0][i]
            puxar(j-5,.16,.51,p)
            if i<3:pancada(j,.74,p,1.4-.107*i)
            else:estrondo(j,1.04)
            ploc(j+1,.43,p,.73)
            puxar(j+2,.134,.25,-p)
        cola(39,.51,.144)
        vidro(25,.091,1318,.36);vidro(28,.069,1661,-.19)
    if k=='Z':
        cola(0,.68);puxar(1,.36,.63)
        vento(8,.39,.91,[-.33,.36],76,4364)
        for j in [11,13,15,17]:vento(j,.092,.52,.23,300,3350)
        estrondo(19,1.1);fragmentos(19,.45,.47)
        puxar(23,.41,.47,[.5,-.31]);pancada(37,.74,.14,.94)
        fragmentos(37,.46,.42);cola(44,.41)
        goma(48,.69,.128);ploc(52,.56,0,.73)
    if k=='X':
        vento(0,.46,.36);ploc(14,.66);pancada(14,.42)
        vento(12,1.04,.61,[-.42,.32],94,1580)
        cola(13,1,.88);cola(29,.79)
        cola(40,1.23,.23);pancada(40,.81);puxar(39,.195,.55)
        for i,j in enumerate(range(25,40,3)):pancada(j,.17,(-1)**i*.28,1.98)
        tom(43,.18,.103,[694,734,1081,1217],.35,1.96)
        for j in [51,66,81,91]:
            goma(j,.51,.13);puxar(j,.31,.122);ploc(j+4,.21,0,.54)
        puxar(95,.18,.43);fragmentos(100,.32,.38);cola(100,.82)
    if k in 'CF':
        cola(1,.81);puxar(1,.319,.6)
        roda(9,6 if k=='F' else .8,.65)
        if k=='F':
            for j in range(12,181,22):goma(j,.47,.46)
            for j in (23,84,135):vento(j,1.74,.49,[-.68,.71],145,2071)
            for j in js:
                pancada(j,.68,.39,1.28);ploc(j,.51)
                tom(j+1,.28,.32,[132,413,181,352,163,231],.51,3)
                vidro(j+13,.087,1397,.56)
            puxar(188,.33,.51);cola(189,.88);pancada(199,.49)
        else:
            pancada(33,.55)
            puxar(32,.37,.71);vento(38,.24,.86,[-.39,.31],93,2942)
            estrondo(44,1.38);fragmentos(44,.73,.8,48);cola(46,.92)
            pancada(53,.45,.29,.92)
            for i,h in enumerate([55,59,63]):vidro(h,.087,1174+135*i,(-1)**i*.31)
            ploc(68,.44,0,.67);tom(69,.124,.33,[338,118,235])
    if k=='V':
        for i in range(7):ploc(2+i*2,.35,(i-3)*.24,.61+.126*i)
        vento(1,.74,.74,0,79,2324)
        for i,a in enumerate(c['criacao']):
            vento(a-2,.119,.32,(-1)**i*.45,232,2420)
        for i,j in enumerate(js[:-1]):
            p=[-.56,.56,-.29,.41,-.41,.29,0][i%7]
            puxar(j-5,.156,.48,[p,-.26*p])
            pancada(j,.58+.083*(i%3),.63*p,1.49-(i%4)*.139)
            ploc(j+.5,.34,p,.59+.12*(i%5))
        tom(102,.156,.18,[682,376,743,431],0,2.3)
        puxar(102,.27,.76);estrondo(110,1.32);fragmentos(110,.48,.64)
        cola(115,1.26,.55);ploc(122,.79,0,.55)
        for j in [136,156,173]:goma(j,.42,.15);puxar(j,.35,.145);ploc(j+5,.18)
        pancada(185,.65);cola(185,.83);fragmentos(185,.41,.37)
def bara(c):
    k=c['tecla']
    if k.startswith('M'):
        p=.52 if k=='M1' else -.52
        vento(1,.184,.48,p)
        tom(10,.14,.31,[302,870,421,172],p,2.4)
        vento(10,.21,.81,[p,0],201,3590)
        pancada(21,.93,.33*p,1.3-.18*p)
        fragmentos(21,.109,.36,9,True)
        vento(23,.182,.52,[0,p])
        vidro(33,.19,1043+183*p,p);pancada(33,.34,p,1.83)
    if k=='Z':
        for i in range(9):
            vidro(3+i*2.7,.115,612*2**([0,3,7,10,12,15,19,22,24][i]/12),(i-4)*.21)
        vento(14,.44,.49,0,220,4420)
        lamina(27,.22,.63);pancada(36,.61,0,1.7)
        for i in range(9):
            p=.86*np.sin(2.38*i)
            lamina(34+4.5*i,.256,.36,[p,-p],.84+i*.051)
        for j in [39,55,70]:vidro(j,.12,1244)
        pancada(82,1.04);lamina(78,.208,.8,[-.7,.65])
        fragmentos(82,.36,.49,30,True)
    if k=='X':
        vento(1,.72,.64,0,84,2171)
        for f in (223,335,671):tom(8,.53,.142,[f*.42,f*.8,f*1.09,f*1.41],0,.7)
        pancada(42,.73)
        for p in (-.76,.76):
            lamina(38,.373,.71,[p,-p],.73+.17*p)
            for i,j in enumerate([47,62,77,92]):
                lamina(j-6,.203,.37,[p,-p] if i%2 else [-p,p],.56+i*.09)
        estrondo(92,1.12);fragmentos(92,.59,.62,34,True)
        for j in range(96,393,39):
            v=.105*(1-(j-96)/346)**.78
            vidro(j,v,730);tom(j+5,.74,v*.49,[1095,1096,1091],.24);tom(j,.35,v*1.38,[178,83,62])
    if k=='C':
        for i,j in enumerate([5,11,16,23,28,33,39]):
            pancada(j,.364,(-1)**i*.38,1.64-i*.093)
            vidro(j,.13,445-i*37)
        vento(25,.51,.68,0,62,3220)
        estrondo(54,.92);pancada(65,.42,-.43)
        fragmentos(69,.54,.41,33,True)
        vento(59,1.13,.55,[-.65,.58],57,1717)
        tom(57,1.18,.188,[297,462,333,171,89],.29,1)
        estrondo(128,1.43);fragmentos(128,.78,.83,53)
        vento(130,.72,.68,0,53,1234)
    if k=='F':
        vidro(6,.25,837,-.32);vento(4,.48,.43)
        lamina(28,.28,.53);lamina(39,.39,.79,[.48,-.54],.53)
        for j,p in [(39,-.4),(51,.4)]:
            pancada(j,.68,p,.93);vidro(j,.24,612+43*p,p)
            tom(j,1.12,.165,[153,157+8*p,143,161],p,1.1)
        fragmentos(41,.88,.3,42,True)
        vento(75,.45,.81,[.84,-.84],96,4120)
        estrondo(98,.79)
        lamina(105,.295,.54,[-.68,.71])
        pancada(122,.62);vidro(122,.23,923)
        fragmentos(122,.47,.32,31,True)
def fuligem(c):
    k=c['tecla']
    vento(1,.59,.57,0,65,2500)
    fragmentos(3,.62,.31,30)
    if k=='Z':
        for i,j in enumerate([60,68,76,84,92,101]):
            p=.67*(-1)**i
            asas(14+2*i,(j-14-2*i)/30,.186,p,3.81+i*.116)
            vento(j-6,.23,.61,[p,0],81,2290)
            if i==5:estrondo(j,1.17)
            else:pancada(j,.72,p*.45,1.38-i*.07)
            fragmentos(j,.233,.39)
        corvo(15,.34,-.48);corvo(22,.224,.6,1.18);corvo(86,.33,.25,.79)
        tom(30,.115,.18,[1646,1953,1953])
    if k=='X':
        for i in range(5):
            p=(i-2)*.32
            j=41+i*8
            pancada(7+3*i,.36,p,1.52-.13*i)
            fragmentos(7+3*i,.47,.27,16)
            vento(j-3,.33,.74,[p,-p],131,3732)
            tom(j,.23,.235,[808,303,129],p)
            pancada(j+13,.38,p,1.77)
            pancada(j+17,.77,.48*p,1.18)
            fragmentos(j+17,.33,.48,24)
        vento(13,.94,.42,0,59,1742,6)
    if k=='C':
        pancada(14,.8);corvo(13,.32,-.61)
        for i in range(5):
            p=(-1)**i*.61
            asas(13+i,3.31,.29,p,3.5+i*.2)
            vento(15+17*i,1.58,.68,[p,-p],72,1853,3.6)
            corvo(28+i*17,.17,p,.77+.098*i)
        for j in [62,82,102]:
            vento(j-8,.34,.86,[-.69,.66],92,3182)
            pancada(j,.88);fragmentos(j,.39,.54)
        vento(108,.54,.83,0,89,2300)
        estrondo(124,1.43);fragmentos(124,.82,.73,59)
        asas(134,.63,.56);pancada(146,.54)
    if k=='F':
        corvo(11,.36,0);pancada(17,.52)
        for i in range(7):
            asas(11+2*(i%4),4.58,.22 if i else .46,(-1)**i*((i+1)//2)*.26,30*(.68+.021*(i%5))/(2*pi))
        for j,p in [(17,.63),(46,-.75),(83,.79),(112,-.49)]:
            vento(j,1.38,.56 if j!=46 else .74,[p,-p],82,1942)
            fragmentos(j,1.24,.21,32)
        corvo(67,.218,-.42,.83);corvo(109,.194,.49,1.14)
        vento(143,.59,.52);fragmentos(149,.57,.39)
        pancada(165,.67)
if __name__=='__main__':
    for n,(nome,func) in enumerate([('mochi_mochi',mochi),('bara_bara',bara),('susu_susu',fuligem)]):
        if len(sys.argv)>1 and nome not in sys.argv[1:]:continue
        kit=root/nome/'novo_kit'
        pasta=kit/'sons';pasta.mkdir(exist_ok=True)
        for i,c in enumerate(json.loads((kit/'clipes.json').read_text())):
            iniciar(c,721+n*100+i)
            func(c)
            x=fechar()
            k=c['tecla']
            gravar(pasta/(k+'.wav'),x)
            if n==1 and k in 'ZX':
                lento=np.stack([np.interp(np.arange(len(x)*2)*.5,np.arange(len(x)),canal) for canal in x.T],axis=1)
                if k=='X':
                    lento=lento[:121*1600]
                    lento[-4800:]*=np.linspace(1,0,4800)[:,None]
                gravar(pasta/(k+'_lento.wav'),lento)
            print(nome,k,round(len(x)/FS,3),round(20*np.log10(np.mean(x*x)**.5),1),'dB RMS')
