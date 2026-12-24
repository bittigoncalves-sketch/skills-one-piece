"""Reabre as cenas entregues e mede as malhas e a posição da arma a cada quadro."""
import bpy, json, sys
from pathlib import Path
import numpy as np
out=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(out/'fonte'),str(out.parent/'frutas_12/fonte')]
from shigure import bainha_q,Z,X,separacao,fio
for nome in ['tashigi','doll']:
    pasta=out/nome
    for combate in [False,True]:
        arquivo=pasta/(('combate_' if combate else '')+nome+'.blend')
        bpy.ops.wm.open_mainfile(filepath=str(arquivo))
        s=bpy.context.scene
        rig=next(o for o in s.objects if o.type=='ARMATURE')
        assert len(rig.data.bones)==(69 if nome=='tashigi' else 71)
        assert '00 • Modelo' in bpy.data.texts
        if nome=='tashigi':assert s.objects['Bainha'].get('junta')=='Torso' and s.objects['Shigure'].get('junta')=='Weapon_R'
        print(arquivo.name,len(rig.children),'peças',flush=True)
        if not combate:continue
        assert len([st for st in s.sequence_editor.strips if st.sound.packed_file])==len(json.loads((pasta/'clipes.json').read_text()))
        assert '00 • Guia dos golpes' in bpy.data.texts
        dg=bpy.context.evaluated_depsgraph_get()
        for c in json.loads((pasta/'clipes.json').read_text()):
            menor=(1000,'',0)
            desvio=0.
            if nome=='tashigi':
                for sub in range(c['quadros']*4+1):
                    s.frame_set(c['inicio']+sub//4,subframe=(sub%4)*.25)
                    p=rig.pose.bones
                    w=p['Weapon_R']
                    eixo=(w.matrix@w.bone.matrix_local.inverted()).to_3x3()@(bainha_q@Z)
                    desvio=max(desvio,(p['Grip_L'].head-w.head-eixo*separacao).length,(p['Grip_R'].head-w.head).length)
                print('Pegada máxima em mm',desvio*1000,flush=True)
                assert desvio<.0001

                if int(c['tecla'])>=3:
                    eixos=[];pontos=[]
                    for t in range(11,20):
                        s.frame_set(c['inicio']+t)
                        q=(w.matrix@w.bone.matrix_local.inverted()).to_quaternion()@bainha_q
                        pontos.append(w.head+q@fio(.83))
                        eixos.append((q@X,q@Z))
                    for j in range(1,8):
                        x,z=eixos[j]
                        d=pontos[j+1]-pontos[j-1]
                        assert x.dot((d-z*d.dot(z)).normalized())>.9,(c['acao'],j+11)
            for t in range(c['quadros']+1):
                s.frame_set(c['inicio']+t)
                pb=rig.pose.bones
                assert np.max(np.abs(np.array(pb['Raiz'].head)-c['raiz'][t]))<.0001
                if t==0 or t==c['quadros']:
                    relativo=np.array([np.array(pb['Raiz'].matrix.inverted()@b.matrix) for b in pb])
                    if t==0:
                        if c['acao'] in ('fall','land','get_up'):
                            assert np.max(abs(relativo-anterior))<.0002,c['acao']
                        inicio=relativo
                    else:
                        anterior=relativo
                        if c.get('ciclo'):
                            assert np.max(abs(relativo-inicio))<.0002,c['acao']
                if nome=='tashigi':assert (pb['Grip_R'].head-pb['Weapon_R'].head).length<.0001
                for o in rig.children:
                    m=o.evaluated_get(dg).data
                    v=np.empty(len(m.vertices)*3,np.float32)
                    m.vertices.foreach_get('co',v)
                    assert len(v)>0 and np.isfinite(v).all()
                    menor=min(menor,(round(float(v[2::3].min()),5),o.name,t))
            print(c['acao'],c['quadros']+1,menor,flush=True)
            assert menor[0]>-.0001,menor
