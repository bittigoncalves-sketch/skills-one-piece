"""Renderiza as malhas avaliadas, inclusive skinning e transformações de cada quadro."""
import subprocess as sp,os
from formas import *
def render(obs,frames,cam,saida,medidas=None):
    video=saida.suffix=='.mp4'
    ff=sp.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','960x540','-r',str(bpy.context.scene.render.fps),'-i','-',*(['-c:v','libx264','-pix_fmt','yuv420p','-crf','16','-threads','2','-preset','fast','-movflags','+faststart'] if video else ['-frames:v','1']),str(saida)],stdin=sp.PIPE)
    p=sp.Popen([os.environ.get('ESTUDIO','/tmp/oficiais-run/estudio')],stdin=sp.PIPE,stdout=ff.stdin,stderr=sp.PIPE if cam[2]<0 else None,env=dict(os.environ,OMP_NUM_THREADS='3'))
    ff.stdin.close()
    def put(d,fmt='f'):p.stdin.write(np.asarray(d,dtype=fmt).tobytes())
    dg=bpy.context.evaluated_depsgraph_get();count=0;tri=[];cores=[];cache={}
    for o in obs:
        m=o.evaluated_get(dg).data
        mats=[]
        for mat in m.materials:
            n=mat.node_tree.nodes.get('Principled BSDF')
            mats.append([*(max(0,255*(1.055*t**(1/2.4)-.055)) for t in mat.diffuse_color[:3]),n.inputs['Emission Strength'].default_value,n.inputs['Metallic'].default_value,mat.diffuse_color[3]])
        for t in m.loop_triangles:
            tri.append([i+count for i in t.vertices]);cores.append(mats[t.material_index])
        count+=len(m.vertices)
    put([count,len(tri),len(frames)],'i');put(tri,'i');put(cores)
    for f in frames:
        bpy.context.scene.frame_set(int(f),subframe=float(f-int(f)))
        for o in obs:
            ob=o.evaluated_get(dg)
            if o not in cache or o.modifiers:
                a=np.empty(len(ob.data.vertices)*3,'f')
                ob.data.vertices.foreach_get('co',a)
                cache[o]=a.reshape((-1,3))
            m=np.array(ob.matrix_world,'f')
            put(cache[o]@m[:3,:3].T+m[:3,3])
        p.stdin.write((' '.join(map(str,cam))+'\n').encode())
    p.stdin.close()
    # A saída de diagnóstico tem uma contagem de pixels por quadro.
    dados=p.stderr.read().splitlines() if p.stderr else []
    rc,video_rc=p.wait(),ff.wait()
    assert rc==video_rc==0,(rc,video_rc,dados[-2:])
    if medidas:
        import json
        assert len(dados)==len(frames)
        medidas.write_text(json.dumps({'centro_16x16':list(map(int,dados))})+'\n')
