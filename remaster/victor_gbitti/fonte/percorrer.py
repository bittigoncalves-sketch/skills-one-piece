"""Conferir em XY as curvas das raízes na cena gravada, sem depender do gerador."""
from pathlib import Path
from math import dist
import sys,json,bpy
out=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(out/'fonte'))
from plano import TOTAL, partes, eventos

def pontos(nome):
    o=bpy.context.scene.objects[nome]
    assert not o.parent and not o.constraints
    ad=o.animation_data
    curvas=ad.action.layers[0].strips[0].channelbag(ad.action_slot).fcurves
    xy=[curvas.find('location',index=i) for i in (0,1)]
    return {f:tuple(c.evaluate(f) for c in xy) for f in range(1,TOTAL+1)}

corpos={n:pontos(n) for n in ('Victor','Gbitti')}
saltos=set(eventos(281)+eventos(421))
passos={}
for n,trajeto in corpos.items():
    passos[n]={f:dist(trajeto[f],trajeto[f-1]) for f in range(2,TOTAL+1)}
    print(n,sorted(((round(d,3),f) for f,d in passos[n].items()),reverse=True)[:13])
def coord(p):return [round(x,3) for x in p]
inicios=[dict(quadro=f,ataque=a,quem=q,**{n:coord(p[f]) for n,p in corpos.items()}) for f,q,a in partes]
passagens={f:{n:round(p[f],4) for n,p in passos.items()} for f in (1003,1501)}
print(passagens)
campos=[]
for nome,alvo,t,b in [('V • Campo Santo','Victor',638,982),('C • Área elétrica','Gbitti',558,626),('C • Área elétrica.001','Gbitti',1003,1134)]:
    xy=pontos(nome)
    for f,h in zip(eventos(t),eventos(b)):
        centro=xy[f+4]
        campos.append(dict(area=nome,inicio=f,fim=h,centro=coord(centro),alvo=alvo,erro_m=round(dist(centro,corpos[alvo][f]),5),
            deriva_m=round(max(dist(centro,xy[k]) for k in range(f+4,h+1)),5)))
print(campos)
dados=dict(unidade='metros, XY do Blender',passagens_m=passagens,areas=campos,ativacoes=inicios)
(out/'validacao/posicoes.json').write_text(json.dumps(dados,ensure_ascii=False,indent=2)+'\n')

# A passagem de setor continua no mesmo passo. Só F e o avanço temporal
# atravessam mais de dois metros entre quadros seguidos.
assert all(max(p.values())<.5 for p in passagens.values())
assert {f for p in passos.values() for f,d in p.items() if d>2}==saltos
assert len(campos)==6 and all(e['erro_m']<.02 and e['deriva_m']<.001 for e in campos)
for n,t in [('Victor',126),('Gbitti',196),('Victor',325),('Gbitti',397),('Victor',556),('Victor',638)]:
    rotas=[corpos[n][f] for f in eventos(t)]
    assert len(rotas)>=2 and all(dist(a,b)>8 for a,b in zip(rotas,rotas[1:]))

# Vista superior em escala, com o comprimento do pátio na horizontal.
azul,verde,ouro='#61c7ff','#5ee5a5','#ffce7b'
linhas=['<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="752" viewBox="0 0 1440 752">',
    '<rect width="1440" height="752" fill="#0b1120"/>']
def legenda(x,y,txt,cor='#e7edff',tam=18,alinha='start',peso=500):
    linhas.append(f'<text x="{x}" y="{y}" font-family="Noto Sans, sans-serif" font-size="{tam}" font-weight="{peso}" text-anchor="{alinha}" fill="{cor}">{txt}</text>')
def pos(p):return round(240-p[1]*20,1),round(353+p[0]*20,1)
def circulo(x,y,r,cor,base='none',larg=2):
    linhas.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{base}" stroke="{cor}" stroke-width="{larg}"/>')
legenda(65,41,'O ÚLTIMO SEGUNDO    /    COREOGRAFIA EM PLANTA',ouro,16,peso=700)
legenda(64,85,'Do pátio à parede de fundo',tam=35,peso=700)
legenda(1376,84,'90 s     /     2.700 quadros     /     1 quadrícula = 2 m','#a0b1c9',19,'end')
linhas.append('<rect x="70" y="123" width="1300" height="460" fill="#141f32" stroke="#8d704d" stroke-width="3"/>')
for x in range(80,1370,40):
    linhas.append(f'<path d="M{x} 125v456" stroke="#233048"/>')
for y in range(153,581,40):
    linhas.append(f'<path d="M72 {y}h1296" stroke="#233048"/>')
for y in (0,-18,-48):
    for r in (84,88):circulo(*pos((0,y)),r,'#786248',larg=1)
for x in range(120,1370,100):
    for y in [123,583]:circulo(x,y,4,ouro,ouro)
for item in campos[:2]:
    circulo(*pos(item['centro']),74.8,ouro,larg=1.8)
for n,cor in [('Victor',azul),('Gbitti',verde)]:
    rota=[]
    for f,p in corpos[n].items():
        x,y=pos(p)
        modo='M' if f==1 or passos[n][f]>2 else 'L'
        rota.append(f'{modo}{x} {y}')
    linhas.append(f'<path d="{" ".join(rota)}" stroke="{cor}" stroke-width="2.6" stroke-linejoin="round" opacity=".85" fill="none"/>')
for n,cor in [('Victor',azul),('Gbitti',verde)]:
    for t,ch in ([(126,'Z'),(325,'X'),(638,'V')] if n=='Victor' else [(196,'Z'),(397,'X'),(1051,'G')]):
        for f in eventos(t):
            x,y=pos(corpos[n][f])
            if ch=='Z' and f==eventos(t)[1] and n=='Victor':
                circulo(x,y,4,cor,cor)
                linhas.append(f'<path d="M{x} {y}l44 -32" stroke="{cor}" stroke-width="2"/>')
                x+=44
                y-=32
            circulo(x,y,16,'#0b1120',cor,2.5)
            legenda(x,y+6,ch,'#091524',17,'middle',800)
legenda(70,631,'VICTOR',azul,20,peso=700)
legenda(70,665,'Z   Corte de energia   ·   X   Mana   ·   V   Campo Santo')
legenda(740,631,'GBITTI',verde,20,peso=700)
legenda(740,665,'Z   Sopro de Fogo   ·   X   Parada Temporal   ·   G   Pó')
legenda(70,717,'Traços interrompidos indicam troca ou teleporte. Os anéis dourados mostram o alcance da cura.','#b2bfd3',18)
linhas.append('</svg>')
(out/'percurso.svg').write_text('\n'.join(linhas))
print('OK percurso',TOTAL,flush=True)
