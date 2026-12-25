"""Trilha original do trailer, sem voz. Usa o banco de síntese do projeto."""
from roteiro import *
from pathlib import Path
import sys,json
destino=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(destino.parents[1]/'sons'))
import sintese as s
import numpy as np
s.iniciar(dict(fps=30,quadros=TOTAL-1),522)
# Percussão e baixo em compassos curtos. O silêncio abre espaço para a tosse.
for i in range(70):
    j=i*12
    if j>=TOTAL or 541<j<631:continue
    raiz=[55,55,65.406,49,55,55,73.416,49][i//4%8]
    if i%2==0:
        s.tom(j,.71,.154,[raiz*1.041,raiz,raiz],-.22,2.67)
        s.tom(j,.32,.17,[136,52,43,38],0,8)
    if i%4==2:s.pancada(j,.095,.24,1.62)
    s.vento(j+5,.072,.054,(-1)**i*.5,3200,9600)
    if i%4==0:
        for n in [2,3,4,6]:
            s.tom(j,.95,.028,raiz*n,.31 if n%2==0 else -.34,1.64)
for t in range(0,TOTAL,64):
    s.vento(t,2.7,.069,[-.5,.4],130,4500,2)
s.vento(0,.29,.39,.4)
s.pancada(8,.64,-.4)
for d in DANOS:
    t=d['quadro']-1
    tipo=d['tipo']
    if tipo=='replica':
        p=.34 if d['lado']=='d' else -.34
        s.vento(t-3,.13,.31,[-p,p],260,5360)
        s.pancada(t,.58,p,1.19 if d['alvo']=='Head' else .95)
        s.tom(t,.092,.096,[1440,815,452],p,6)
    if tipo in ('soco','pesado'):
        p=.26 if d['lado']=='d' else -.24
        s.vento(t-4,.175,.48,[-p,p])
        s.pancada(t,.72 if tipo=='soco' else .95,p,.89+.17*p)
        s.ploc(t,.32,-p,1+p)
        if tipo=='pesado':s.estrondo(t,.68)
    if tipo in ('gancho','elo'):
        s.pancada(t,.47)
        for i in range(3):s.vidro(t+i,.13,664+i*220,.33)
    if tipo in ('bomba','ruptura','final'):
        s.estrondo(t,1.14);s.fragmentos(t,.48,.34)
        s.vento(t,.78,.39,[-.7,.5],97,4131)
    if tipo in ('giro','onda'):
        s.pancada(t,.41,.32,.71)
        s.ploc(t,.58,-.2,.64)
        s.vento(t-7,.63,.43,-.27)
for t in (128,146):
    s.puxar(t,.57,.38)
    for j in range(9):s.vidro(t+2*j,.065,860+j*103,.25)
for t in [259,271,283]:
    s.pancada(t,.73,-.41,.64);s.vento(t,.37,.47,[-.52,.65])
for t in (346,527,752):
    s.estrondo(t,.88)
    s.vento(t-13,.69,.45)
for t in (233,239,246,253,259,266,306,556,597,612):
    s.pancada(t,.19,.47,1.34)
for t,d in [(356,1.9),(446,2.64),(656,3.66)]:
    s.roda(t,d,.21)
    s.vento(t,d,.61,[-.56,.47,-.41],134,6301,1.74)
    for j in range(int(34*d)):
        s.ploc(t+j*.85,.095,s.ru(-.89,.89),s.ru(.7,2.2))
for t in (571,578):
    s.vento(t,.24,.49,.23,227,1952)
    for j in range(10):s.ploc(t+j*.73,.198,.32,.7+j*.103)
for i in range(4):s.tom(789+i*2,.83,.13,110*[1,2,3,4][i],.05)
s.gravar(destino/'mare.wav',s.fechar())
(destino/'roteiro.json').write_text(json.dumps(dict(fps=30,quadros=TOTAL,vida=VIDA,ataques=[dict(tecla=k,nome=n,inicio=INI[k],quadros=t,controle_local=CONTROLE[k]) for k,n,t in CAPITULOS],impactos=DANOS),indent=2,ensure_ascii=False)+'\n')
