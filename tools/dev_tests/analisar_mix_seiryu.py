"""Soma amostras das faixas exportadas e mede pico/saturação aproximados.

Não substitui a mixagem do Blender nem a escuta; usa ganho central conservador
para áudio mono e interpolação da biblioteca padrão.
"""
import audioop
from array import array
import json
import math
import wave

d = json.load(open('/tmp/seiryu_faixas_mix.json', encoding='utf8'))
taxa = 48000
duracao = (d['fim']-d['inicio']+1)/d['fps']
mix = array('f', [0.0]) * (int(duracao*taxa)*2)
for faixa in d['faixas']:
    with wave.open(faixa['arquivo'],'rb') as w:
        dados=w.readframes(w.getnframes())
        canais=w.getnchannels()
        if w.getsampwidth()!=2: raise ValueError(faixa['arquivo'])
        if w.getframerate()!=taxa:
            dados,_=audioop.ratecv(dados,2,canais,w.getframerate(),taxa,None)
        if canais==1:
            dados=audioop.tostereo(dados,2,1.0,1.0)
        amostras=array('h',dados)
    inicio=round((faixa['inicio']-d['inicio'])/d['fps']*taxa)*2
    ganho=faixa['volume']/32768
    for i,v in enumerate(amostras):
        if inicio+i < len(mix): mix[inicio+i] += v*ganho
pico=max(abs(v) for v in mix)
saturadas=sum(1 for v in mix if abs(v)>=1.0)
print('SEIRYU_MIX_NUMERICO duracao=',round(duracao,3),'pico=',round(pico,4),'amostras_acima_0dB=',saturadas)
for nome, ini, fim in [('Z impacto',.43,.67),('X onda',4.43,4.8),('B impacto',16.9,17.3),('N disparo',21.4,21.8)]:
    sec=mix[int(ini*taxa)*2:int(fim*taxa)*2]
    rms=math.sqrt(sum(v*v for v in sec)/len(sec))
    print('SEIRYU_MIX_EVENTO',nome,'rms=',round(rms,5),'pico=',round(max(abs(v) for v in sec),4))
if saturadas: raise SystemExit(1)
