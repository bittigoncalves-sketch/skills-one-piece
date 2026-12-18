"""Confere exportações animadas em cena vazia, comparando matrizes e movimento."""
from pathlib import Path
import json,bpy,sys,math
from mathutils import Vector
out=Path(__file__).resolve().parents[1]
report={}
for name,tempo,quantidade in [('katana',1123,9),('mosquete',231,4),('visualizar_katana',1123,9),('visualizar_mosquete',231,4),('visualizar_morgan',257,4)]:
    path=out/(name+'.glb')
    data=path.read_bytes()
    d=json.loads(data[20:20+int.from_bytes(data[12:16],'little')])
    assert len(data)==int.from_bytes(data[8:12],'little')
    actions=[a['name'] for a in d['animations']]
    demo=name.startswith('visualizar_')
    assert len(actions)==1 if demo else len([a for a in actions if a.lower().startswith(name+'_')])==quantidade
    bpy.ops.wm.open_mainfile(filepath=str(path.with_suffix('.blend')))
    s=bpy.context.scene
    print(name,s.frame_end,len(s.timeline_markers),flush=True)
    assert s.frame_end==tempo and len(s.timeline_markers)==quantidade
    refs={}
    if demo:
        objs=['Machado','Cabeça','Quadril'] if name.endswith('morgan') else ['Equipamento Weapon_R','Equipamento Head','Equipamento Foot_R']
        if name.endswith('katana'):objs+=['Equipamento Wrist_L','Equipamento Wrist_R','Katana • aço temperado','Alvo móvel','Reação ao impacto']
        for f in range(1,tempo+1):
            s.frame_set(f)
            refs[f]=[bpy.data.objects[n].matrix_world.copy() for n in objs]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps=30
    bpy.ops.import_scene.gltf(filepath=str(path))
    s=bpy.context.scene
    info={'quadros':tempo,'acoes':actions,'malhas':len([o for o in s.objects if o.type=='MESH'])}
    if demo:
        dif=[]
        for f in refs:
            s.frame_set(f-1)
            for n,ref in zip(objs,refs[f]):
                m=bpy.data.objects[n].matrix_world
                for p in (Vector(),Vector((0,-.78,.045))):
                    dif.append(((ref@p-m@p).length,f,n))
        info['maior_erro_m'],info['quadro_erro'],info['objeto_erro']=max(dif)
    print(info,flush=True)
    report[name]=info
    (out/'fonte/reimportacao.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
