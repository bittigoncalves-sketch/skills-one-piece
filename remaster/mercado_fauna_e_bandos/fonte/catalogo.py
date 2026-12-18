"""Índice por prancha com medidas, vistas individuais e folhas de contato."""
import subprocess,json
from pathlib import Path
from urllib.parse import quote
src=Path(__file__).resolve().parent
out=src.parent
rem=out.parent
esg=rem/'personagem_base_de_esgrima'/'esgrima_basica'
ref=sorted((rem/'imagens a contruir asset').glob('*'))
assert len(ref)==20
def link(label,path):
    assert path.is_file() or path==out/'previa.png',path
    return '['+label+'](../'+quote(str(path.relative_to(rem)))+')'
doc=['# Esgrima, mercado, bandos e fauna','',
    'As 20 referências deram origem a oito golpes e 33 modelos. '+link('Ver todos os modelos em uma prancha',out/'previa.png')+'.',
    '','## Esgrima básica','',
    ' • '.join(link(a,esg/b) for a,b in [('Vídeo','esgrima.mp4'),('Câmera lenta','esgrima_lenta.mp4'),('Quadros','previa.png'),('Editar clipes','esgrima.blend'),('Rig com ações','esgrima.glb'),('Editar demonstração','visualizar_esgrima.blend'),('Demonstração contínua','visualizar_esgrima.glb'),('Quadros de impacto e reprodução','fonte/etapa.md')]),
    '', 'O GLB do jogador mantém o corpo cinza da base, a espada e o rig com 69 ossos. Os quatro cortes de clique, Z, X, C e V ficam em ações separadas. A cena de demonstração inclui o alvo, o deslocamento e os efeitos. Sua animação é contínua e o arquivo é mais pesado. O vídeo usa iluminação e brilho de estúdio.',
    '', 'Referências de movimento — '+' • '.join(link(ref[j].stem,ref[j]) for j in [16,7,6,0,5]),'',
    '## Modelos estáticos','',
    'O nome do arquivo começa pela posição da peça na referência. No Blender, a frente aponta para −Y e a altura usa +Z. Os grupos têm pivôs locais. No modo de edição, selecione uma peça conectada com L para separá-la. Acessórios dos comerciantes ficam em Expositor. Materiais de cor e metal estão no próprio arquivo. Não há atlas UV, colisão ou armadura nos 33 modelos estáticos.',
    '', 'As costas e profundidades foram interpretadas. A gaivota em voo fica 21 cm acima da origem. As medidas incluem os acessórios. Cada imagem tem enquadramento próprio.']
groups=[('oficios','Padeiro, ferreiro e vendedora de armas',[17]),('vendedores','Pescador, navios, alimentos e comércio geral',[18]),('barracas','Barracas',list(range(8,15))),('doll','Doll em pose T',[15]),('bando_krieg','Bando de Don Krieg',[1]),('bando_kuro','Bando de Kuro',[3]),('javalis','Javalis',[2]),('macacos','Ilha dos Macacos',[4]),('montanha_e_correio','Tigre, cervo e gaivota',[19])]
paths=[p for folder,_,_ in groups for p in sorted((out/folder).glob('*.glb'))]
assert len(paths)==33
def sheet(paths,n,filename):
    # O fundo escuro das legendas separa as linhas de miniaturas.
    rows=(len(paths)+n-1)//n
    data=b''
    for p in paths:
        nome=p.stem[3:].replace('_',' ').capitalize()
        if nome=='Don krieg':nome='Don Krieg'
        filtro=f"scale=360:360:flags=lanczos,pad=360:398:0:0:color=0x1b2635,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='{nome}':fontcolor=white:fontsize=17:x=(w-tw)/2:y=371"
        data+=subprocess.check_output(['ffmpeg','-v','error','-i',str(p.with_suffix('.png')),'-vf',filtro,'-frames:v','1','-f','image2pipe','-c:v','png','-'])
    subprocess.run(['ffmpeg','-v','error','-y','-f','image2pipe','-c:v','png','-i','-','-vf',f'tile={n}x{rows}:padding=3:color=0x1b2635','-frames:v','1',str(filename)],input=data,check=True)
sheet(paths,6,out/"previa.png")
for folder,title,idx in groups:
    doc+=['','### '+title,'',' • '.join(link('Referência '+str(i+1),ref[j]) for i,j in enumerate(idx)),'',
    '| Modelo | Arquivos | Vistas | L × P × A em metros | Triângulos |','|---|---|---|---|---:|']
    for p in sorted((out/folder).glob('*.glb')):
        d=json.loads((src/'medidas'/(p.stem+'.json')).read_text())
        name=p.stem[3:].replace('_',' ').capitalize().replace('Don krieg','Don Krieg')
        sizes=' × '.join(f'{a:.2f}'.replace('.',',') for a in d['dimensoes_xyz_m'])
        doc+=['| '+' | '.join([name,link('Blender',p.with_suffix('.blend'))+' · '+link('GLB',p),link('Frente',p.with_suffix('.png'))+' · '+link('Costas',p.with_name(p.stem+'_costas.png')),sizes,str(d['triangulos'])])+' |']
doc+=['','## Conferência e edição','',
    'O Blender reabriu os 33 pares, comparou hierarquias e contagens de triângulos e conferiu os volumes das malhas de origem. As vistas foram calculadas com os triângulos dos GLBs reimportados. O teste isolado do Godot 4.6.3 instanciou os 35 GLBs e amostrou as oito ações da esgrima e a demonstração. O editor em ambiente restrito registrou falha ao abrir o servidor TCP local. A importação foi concluída e o teste de execução passou.',
    '', 'O remaster permanece separado do jogo. Esta entrega não inclui lógica de combate, IA, salvamento ou avaliação de desempenho na campanha. Guarde as edições manuais em cópia antes de executar os geradores. '+link('Comandos e arquivos de validação',src/'etapa.md')+'.','']
(rem/'comentarios'/'esgrima_mercado_fauna_e_bandos.md').write_text('\n'.join(doc))
