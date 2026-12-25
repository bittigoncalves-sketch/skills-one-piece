"""Reimporta a geometria publicada e produz as três vistas ortográficas."""
import bpy, os, subprocess, tempfile, json
from pathlib import Path
import numpy as np
out=Path(__file__).resolve().parents[1]
binario=os.environ.get('FICHA','/tmp/oficiais-run/ficha')
for path in sorted(out.glob('*/*.glb')):
    if os.getenv('SOMENTE') and path.parent.name!=os.environ['SOMENTE']:continue
    if 'combate' in path.name:continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    vs=[];fs=[];cs=[]
    dg=bpy.context.evaluated_depsgraph_get()
    for o in bpy.context.scene.objects:
        if o.type!='MESH' or o.name.startswith('Icosphere'):continue
        o=o.evaluated_get(dg);m=o.data
        colors=[]
        for mat in m.materials:
            sh=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            rgb=[255*(1.055*x**(1/2.4)-.055) for x in sh.inputs['Base Color'].default_value[:3]]
            colors.append(rgb+[0,sh.inputs['Metallic'].default_value])
        for t in m.loop_triangles:
            fs.append([len(vs)+i for i in t.vertices]);cs.append(colors[t.material_index])
        vs.extend([tuple(o.matrix_world@v.co) for v in m.vertices])
    nf=len(fs);a=np.array(vs)
    assert np.isfinite(a).all()
    print(path.name,nf,'triângulos',np.ptp(a,axis=0),a.min(0),flush=True)
    with tempfile.NamedTemporaryFile() as f:
        for arr,typ in [([len(vs),nf,1],np.int32),(fs,np.int32),(cs,np.float32),(vs,np.float32)]:f.write(np.asarray(arr,dtype=typ).tobytes())
        f.flush()
        env=dict(os.environ,OMP_NUM_THREADS='4')
        if path.parent.name=='tashigi':env['RETRATO_TASHIGI']='1'
        angulos=[(0,'frente'),(90,'lado'),(180,'costas'),(29,'perspectiva')] if path.stem in ['doll','tashigi'] else [(35,'livre')]
        for az,vista in angulos:
            raw=subprocess.check_output([binario,f.name,str(az),'9' if vista=='perspectiva' else '.15'],env=env)
            dest=out/'previas'/(path.stem+'_'+vista+'.png')
            subprocess.run(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-s','1250x1250','-pix_fmt','rgb24','-i','-','-vf','crop=812:1250:219:0,scale=682:1050:flags=lanczos','-frames:v','1',dest],input=raw,check=True)
    if len(angulos)>1:
        subprocess.run(['ffmpeg','-v','error','-y',*[v for _,n in angulos[:3] for v in ['-i',out/'previas'/(path.stem+'_'+n+'.png')]],'-filter_complex','hstack=inputs=3',out/'previas'/(path.stem+'.png')],check=True)
