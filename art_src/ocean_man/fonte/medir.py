"""Reabre o .blend e confere apoio, contatos, texturas e pontos para o ensaio no Godot."""
import json,bpy,sys,os
from pathlib import Path
pasta=Path(__file__).resolve().parents[1]
cena=bpy.context.scene
osb=bpy.data.objects
dados=json.loads((pasta/'clipes.json').read_text())
def pontos(o):
    return [o.matrix_world@v.co for v in o.data.vertices]
def validar_imagens():
    imagens={no.image for m in bpy.data.materials if m.node_tree for no in m.node_tree.nodes if no.type=='TEX_IMAGE'}
    assert all(i.packed_file and i.size[0]>0 for i in imagens)
    print('Texturas internas',len(imagens),flush=True)
validar_imagens()
if Path(bpy.data.filepath).stem!='ocean_man':
    print('Modelo neutro',Path(bpy.data.filepath).name,'objetos',len(cena.objects),flush=True)
else:
    rastros={}
    ondas=[]
    chaves=['Leme capitao peito','Leme capitao mao_e','Leme capitao pe_e','Leme guardiao mao_d','Leme guardiao mao_e','Stand timao']
    for c in dados:
        nome=c['acao']
        amostras=[]
        apoios=[]
        for t in range(c['quadros']+1):
            f=c['inicio']+t
            cena.frame_set(f)
            locs=[]
            for chave in chaves:
                x,y,z=osb[chave].matrix_world.translation
                locs.append([x,z,-y])
            amostras.append(locs)
            travado=any(a<=t<=b for a,b in c['paralisia'])
            painel=osb['Estado • paralisia']
            assert (painel.scale.x>.01)==travado,(nome,t,'legenda')
            if travado:
                assert abs(painel.scale.x-cena.camera.data.ortho_scale)<.001
            if nome=='G_Onda_Final':
                ondas.append([k.value for k in osb['G • Onda Final'].data.shape_keys.key_blocks[1:]])
                alvo=osb['Alvo de treino']
                prancha=osb['G • Prancha de água']
                transporte=osb['G • Transporte do alvo']
                assert (transporte.location-alvo.location).length<1e-5
                if 19<=t<=135:
                    for l in 'ed':
                        folga=min(v.z for v in pontos(osb['Leme pirata bota_'+l]))-prancha.location.z
                        assert abs(folga)<.014,(f,l,folga)
                if travado:
                    assert abs(prancha.location.y-alvo.location.y-2.07)<.001
                    assert osb['Leme guardiao'].location.y>prancha.location.y
                if t==54:y_inicial=alvo.location.y
                if t==122:
                    arrasto=y_inicial-alvo.location.y
                    assert arrasto>7.5
                    print('G • deslocamento do alvo',round(arrasto,3),'m em 69 quadros de controle',flush=True)
            if not nome.endswith('_Ar') and not nome.startswith(('F_','G_')):
                for l in 'ed':
                    apoios.append(min(v.z for v in pontos(osb['Leme pirata bota_'+l])))
            if nome.startswith('V_') and t==108:
                for l in 'd':
                    z=min(v.z for v in pontos(osb['Stand mao punho '+l]))
                    print('Contato',nome,l,f,'mínimo Z',round(z,5),flush=True)
                    assert -.005<z<.035
            socos=(list(range(12,40,3)),48) if nome.startswith('Clique_') else (list(range(14,62,2)),72) if nome.startswith('C_') else ([28],-1) if nome.startswith('Z_Ancora') else ([],-1)
            if t in socos[0] or t==socos[1]:
                l='d' if t==socos[1] or socos[0].index(t)%2 else 'e'
                a=osb['Alvo de treino'].location
                # O Stand soca em diagonal: mede no plano, do eixo do alvo (raio ~0,27) ao ponto mais próximo do punho.
                folga=min(((v.x-a.x)**2+(v.y-a.y)**2)**.5 for v in pontos(osb['Stand mao punho '+l]))
                print('Soco',nome,t,l,'do eixo do alvo',round(folga,4),flush=True)
                assert .02<folga<.29
        rastros[nome]=amostras
        if apoios:
            print(nome,'faixa de apoio',round(min(apoios),5),round(max(apoios),5),flush=True)
            assert min(apoios)>-.002 and max(apoios)<.008
    (Path(os.getenv('OM_TMP','/tmp/om'))/'trajetorias.json').write_text(json.dumps(dict(chaves=chaves,rastros=rastros,ondas=ondas)))
    print('Quadros',sum(map(len,rastros.values())),flush=True)
