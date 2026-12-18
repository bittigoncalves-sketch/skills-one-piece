import bpy, json, struct, sys, numpy as np
from pathlib import Path
out=Path(__file__).resolve().parents[1]
asset='rei_gorila'
assert bpy.app.background
bpy.ops.wm.open_mainfile(filepath=str(out/(asset+'.blend')))
sc=bpy.context.scene
rig=bpy.data.objects['Rei Gorila']
keys=[(m.name,m.frame) for m in sorted(sc.timeline_markers,key=lambda m:m.frame)]
def vertices(ob):
    obj=ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    arr=np.empty(len(obj.data.vertices)*3,np.float32)
    obj.data.vertices.foreach_get('co',arr)
    return arr.reshape(-1,3)@np.array(obj.matrix_world)[:3,:3].T+np.array(obj.matrix_world)[:3,3]
def bounds():
    result={}
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH':continue
        pts=vertices(ob)
        assert np.isfinite(pts).all()
        result[ob.name]=np.stack([pts.min(0),pts.max(0)])
    return result
report={}
checks={}
heights=[]
for frame in range(1,sc.frame_end+1):
    sc.frame_set(frame)
    mesh=bounds()
    checks[frame]=mesh
    heights.append([mesh[n][0,2] for n in ['Pernas','Mãos','Braços','Faixa','Tronco','Rosto']])
a=np.array(heights)
print('altura',a.min(0),a.argmin(0)+1,'contato',a[564],flush=True)
blob=(out/(asset+'.glb')).read_bytes()
doc=json.loads(blob[20:20+struct.unpack_from('<I',blob,12)[0]])
print('acoes',[(ac['name'],doc['accessors'][ac['samplers'][0]['input']]['min']) for ac in doc['animations']])
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.fps=60
bpy.ops.import_scene.gltf(filepath=str(out/(asset+'.glb')))
rig=next(o for o in sc.objects if o.type=='ARMATURE')
print('rig',len(rig.data.bones),[(a.name,list(a.frame_range)) for a in bpy.data.actions],[(o.name,len(o.data.vertices)) for o in sc.objects if o.type=='MESH'],flush=True)

for track in rig.animation_data.nla_tracks:track.mute=True
report['ossos']=len(rig.data.bones)
report['clipes']={}
for i,(name,start) in enumerate(keys):
    end=keys[i+1][1]-1 if i+1<len(keys) else len(checks)
    ac=bpy.data.actions[name]
    rig.animation_data.action=ac
    errors=[]
    for f in range(start,end+1):
        sc.frame_set(round(ac.frame_range[0])+f-start)
        gb=bounds()
        for n,limits in checks[f].items():
            diff=np.abs(limits-gb[n]).max()
            errors.append((float(diff),f,n))
    print('desvio',name,max(errors),flush=True)
    report['clipes'][name]={'inicio':start,'fim':end,'desvio_maximo':max(errors)}
report['minimos']=a.min(0).tolist()
report['contato']=float(a[564,1])
(out/'fonte/validacao.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
assert all(v['desvio_maximo'][0]<.002 for v in report['clipes'].values())
assert a.min()>-.00001 and abs(report['contato'])<.015
print('VALIDACAO OK',flush=True)
