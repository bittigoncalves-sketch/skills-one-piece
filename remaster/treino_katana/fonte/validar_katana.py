"""Confere a posição física das palmas e o rastro na malha avaliada pelo Blender."""
import bpy,json
from pathlib import Path
from mathutils import Vector
out=Path(__file__).resolve().parents[1]
info={}
for nome in ('katana','visualizar_katana'):
    bpy.ops.wm.open_mainfile(filepath=str(out/(nome+'.blend')))
    s=bpy.context.scene
    o=s.objects
    rig=o['Jogador_masculino']
    rastros=[a for a in o if a.name.startswith('Sword Trail')]
    cortes=[a for a in o if a.name.startswith('Slash VFX')]
    demo=bool(rastros)
    assert len(rastros)==len(cortes)==(15 if nome.startswith('visualizar') else 0)
    pegas=[];erros=[];amostras={r.name:0 for r in rastros}
    comprimentos=[];branco=[];apoios=[];guarda=[];pisos=[]
    assert [m.frame for m in sorted(s.timeline_markers,key=lambda m:m.frame)][5:]==[337,637,763,913]
    assert s.render.fps==30
    # As luvas são modeladas em coordenadas de repouso do corpo.
    for f in range(1,s.frame_end+1):
        s.frame_set(f)
        w=o['Equipamento Weapon_R'].matrix_world
        if f in (337,637,763,913,1123):
            guarda.append([b.matrix.copy() for b in rig.pose.bones])
        if demo:
            tr=[o['Trail branco %02d'%k] for k in range(18)]
            comprimentos.append(sum(t.scale.z for t in tr))
        if w.to_scale().length<.01:continue
        for lado,y in [('L',.158),('R',0)]:
            palma=o['Equipamento Wrist_'+lado].matrix_world@rig.data.bones['Grip_'+lado].head_local
            pegas.append(((palma-w@Vector((0,y,0))).length,f,lado))
        ponta=o['Katana • aço temperado'].matrix_world@Vector((0,-.778,.061405))
        if demo:branco.append(((tr[0].matrix_world.translation-ponta).length,f))
        if 804<=f<=879:apoios.append(ponta)
        if f>=913:
            for n in ['Torso','Thigh_R','Thigh_L','Shin_R','Shin_L','Foot_R','Foot_L']:
                parte=o['Equipamento '+n]
                pisos.append((min((parte.matrix_world@v.co).z for v in parte.data.vertices),f,n))
        for r in rastros:
            t=int(r.name.split()[-1])
            fim=r['ultimo_quadro_da_lamina']
            inicio=t-(3 if fim-t==2 else 5)
            if f>=fim+r['duracao_da_cauda']+1:
                assert r.scale.length<1e-5,r.name
            if inicio<f<=fim:
                obs=r.evaluated_get(bpy.context.evaluated_depsgraph_get())
                v=obs.matrix_world@obs.data.vertices[64].co
                erros.append(((v-ponta).length,f,r.name))
                amostras[r.name]+=1
    info[nome]=dict(quadros=len(pegas)//2,erro_palmas_m=max(pegas),erro_ponta_m=max(erros,default=None),
                    rastros=len(rastros),arcos=len(cortes),amostras=amostras)
    desvios=[abs(a-b) for conjunto in guarda[1:] for m1,m2 in zip(guarda[0],conjunto) for r1,r2 in zip(m1,m2) for a,b in zip(r1,r2)]
    info[nome].update(erro_guarda=max(desvios),folga_apoio_m=min(p.z for p in apoios),desvio_apoio_m=max((p-apoios[0]).length for p in apoios),
                      piso_minimo_m=min(pisos),quadros_trail=len(comprimentos),comprimento_minimo_m=min(comprimentos,default=None),erro_trail_m=max(branco,default=None))
    print(info[nome],flush=True)
    assert max(desvios)<1e-4 and min(pisos)[0]>-.0001
    assert info[nome]['desvio_apoio_m']<.00001
    if demo:assert len(comprimentos)==1123 and max(branco)[0]<1e-5 and min(comprimentos)>.01
    assert len(pegas)==2*(1117 if demo else 1123)
    assert max(pegas)[0]<1e-5
    if demo:
        assert min(amostras.values())>=5 and max(erros)[0]<.00002
(out/'fonte/duas_maos.json').write_text(json.dumps(info,indent=2))
