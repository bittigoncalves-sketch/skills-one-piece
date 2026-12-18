#!/usr/bin/env python3
"""Experimento: adiciona compensacao vertical amostrada ao walk_loop do prototipo.

Entrada de medicoes gerada por captura_piratas_referencia.gd; nao altera a fonte.
"""
import json
import struct
import sys
from montar_piratas_referencia import read_glb, add_binary, write_glb

if len(sys.argv) not in (4, 5):
    raise SystemExit('Uso: corrigir_apoio_pirata.py entrada.glb apoios.json saida.glb [fator]')
source, measurements, out = sys.argv[1:4]
factor = float(sys.argv[4]) if len(sys.argv) == 5 else 1.0
if not 0.0 <= factor <= 1.0:
    raise ValueError('Fator deve estar entre 0 e 1')
doc, data = read_glb(source)
support = json.load(open(measurements, encoding='utf-8'))
heights = support['apoios']
duration = float(support['duracao'])
if len(heights) < 3 or duration <= 0:
    raise ValueError('Medicao invalida')
animation = next(a for a in doc['animations'] if a['name'] == 'walk_loop')
body_index = next(i for i,n in enumerate(doc['nodes']) if n.get('name') == 'body')
if any(c['target'] == {'node':body_index, 'path':'translation'} for c in animation['channels']):
    raise ValueError('Walk ja possui translacao de corpo; nao sobrescrever')
base = doc['nodes'][body_index].get('translation', [0,0,0])
times = [duration*i/(len(heights)-1) for i in range(len(heights))]
points = [[base[0], base[1]-float(y)*factor, base[2]] for y in heights]
def accessor(raw, typ, count, lo, hi):
    view = add_binary(doc,data,raw)
    idx=len(doc['accessors'])
    doc['accessors'].append({'bufferView':view,'componentType':5126,'type':typ,'count':count,'min':lo,'max':hi})
    return idx
ti = accessor(b''.join(struct.pack('<f',t) for t in times),'SCALAR',len(times),[times[0]],[times[-1]])
tr = accessor(b''.join(struct.pack('<fff',*p) for p in points),'VEC3',len(points),[min(p[i] for p in points) for i in range(3)],[max(p[i] for p in points) for i in range(3)])
sampler = len(animation['samplers'])
animation['samplers'].append({'input':ti,'output':tr,'interpolation':'LINEAR'})
animation['channels'].append({'sampler':sampler,'target':{'node':body_index,'path':'translation'}})
write_glb(out,doc,data)
print('Experimento gravado em',out,'com',len(points),'amostras')
