"""Confere os pares no Blender e rasteriza os triângulos efetivamente importados."""
import bpy,os,sys,struct,subprocess,tempfile,json,bmesh
from pathlib import Path
import numpy as np
out=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
args=[k for k in args if not k.endswith('.py')]
def hierarchy():
    return {o.name:o.parent.name if o.parent else None for o in bpy.context.scene.objects}
def count():
    return sum(len(o.data.loop_triangles) for o in bpy.context.scene.objects if o.type=='MESH')
for path in sorted(out.glob('*/*.glb')):
    lote=path.parent.name
    if lote!='aldeoes':continue
    if args and lote not in args and path.stem not in args:continue
    bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
    tree=hierarchy();nf=count()
    for o in bpy.context.scene.objects:
        if o.type!='MESH':continue
        bm=bmesh.new();bm.from_mesh(o.data)
        assert all(e.is_manifold for e in bm.edges),o.name
        assert bm.calc_volume(signed=True)>0,o.name
        bm.free()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    assert tree==hierarchy(),(tree,hierarchy())
    assert nf==count()
    vs=[];fs=[];cs=[]
    for o in bpy.context.scene.objects:
        if o.type!='MESH':continue
        m=o.data
        colors=[]
        for mat in m.materials:
            sh=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            rgb=[255*(1.055*x**(1/2.4)-.055) for x in sh.inputs['Base Color'].default_value[:3]]
            colors.append(rgb+[sh.inputs['Emission Strength'].default_value if mat.name.endswith(('ffaf33','fff589')) else 0,sh.inputs['Metallic'].default_value])
        for t in m.loop_triangles:
            fs.append([len(vs)+i for i in t.vertices]);cs.append(colors[t.material_index])
        vs.extend([tuple(o.matrix_world@v.co) for v in m.vertices])
    a=np.array(vs)
    assert np.isfinite(a).all() and a.min(0)[2]>-.025
    log=dict(dimensoes_xyz_m=np.ptp(a,axis=0).round(4).tolist(),base_m=round(float(a.min(0)[2]),5),triangulos=nf,nos=len(tree))
    info=out/'fonte'/'medidas';info.mkdir(exist_ok=True)
    (info/(path.stem+'.json')).write_text(json.dumps(log,indent=2))
    angle={'javalis':32,'montanha_e_correio':42 if path.name[1] in '12' else -35,'macacos':-24,'barracas':-17}.get(lote,17)
    if path.stem=='03_atirador':angle=25
    with tempfile.NamedTemporaryFile() as f:
        for arr,typ in [([len(vs),nf,1],np.int32),(fs,np.int32),(cs,np.float32),(vs,np.float32)]:
            f.write(np.asarray(arr,dtype=typ).tobytes())
        f.flush()
        for az,suffix in [(angle,''),(154,'_costas')]:
            raw=subprocess.check_output(['/tmp/katrefs/ficha',f.name,str(az),'14' if lote=='barracas' else '9'])
            assert len(raw)==1250*1250*3
            subprocess.run(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-s','1250x1250','-pix_fmt','rgb24','-i','-','-vf','scale=900:900:flags=lanczos','-frames:v','1',str(path.with_name(path.stem+suffix+'.png'))],input=raw,check=True)
    print('CONFERIDO',path.name,log,flush=True)
