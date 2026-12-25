"""Verifica por proximidade das caixas das peças se há componentes isolados."""
import os
from pathlib import Path
os.chdir(Path(__file__).resolve().parents[1])
import json,struct,glob,numpy as np
for fn in sorted(glob.glob('*/*.glb')):
 buf=open(fn,'rb').read()
 doc=json.loads(buf[20:20+struct.unpack_from('<I',buf,12)[0]])
 names=[];boxes=[]
 def rec(i,p):
    n=doc['nodes'][i]
    pt=p+n.get('translation',[0]*3)
    if 'mesh' in n:
        a=doc['accessors'][doc['meshes'][n['mesh']]['primitives'][0]['attributes']['POSITION']]
        names.append(n['name'])
        boxes.append([pt+a['min'],pt+a['max']])
    for j in n.get('children',[]):rec(j,pt)
 rec(doc['scenes'][0]['nodes'][0],np.zeros(3))
 boxes=np.array(boxes)
 lo=boxes[:,0];hi=boxes[:,1]
 dist=lo[:,None,:]-hi[None,:,:]
 touch=np.maximum(dist,dist.transpose(1,0,2)).max(2)<.004
 used=touch[0]
 for _ in range(len(names)):
    new=touch[used].any(0)
    if (new==used).all():break
    used=new
 if not used.all(): print(fn,used.sum(),len(used),[names[j] for j in np.where(~used)[0]][:40])
 assert used.all(),fn
print('Encaixes verificados',len(glob.glob('*/*.glb')))
