"""Uma fonte de texto para o Blender, as duas fichas Markdown e a galeria."""
from pathlib import Path
import textwrap
from html import escape
from tecnicas import tecnicas
from visao import observacoes
from catalogo import slug, lista

campos=('Função da técnica','Movimento e efeitos no clipe','Proposta de integração no jogo','Teste de combate sugerido')
aviso=('A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.')
tempo=('As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.')
controle=('Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.')
def chave(c):
    return c['tecla'] if '_etapa_' not in c['previa'] else 'F · '+c['previa'][-1]+'º estágio'
def nome_fruta(nome):return (nome.title()+' ')*2+'no Mi'
def duracao(c):return ('%.2f'%(c['quadros']/30)).replace('.',',')+' s'
def local(c):
    return 'Blender %d–%d  ·  GLB %s  ·  imagem no quadro %d  ·  local %d'%(c['inicio'],c['inicio']+c['quadros'],duracao(c),c['inicio']+c['amostra'],c['amostra'])
def roteiro(nome,c):
    partes=list(zip(campos,tecnicas[nome][c['previa']],strict=True))
    partes.insert(2,('Visão por trás do personagem',observacoes[nome][c['previa']]))
    return partes
def referencia(nome):
    chave='bato' if nome=='batto' else nome
    return 'imagens%20a%20contruir%20asset/'+('%20'.join([chave,chave,'no','mi']))+'.png'
camera=('A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.')
def arquivos(nome):
    id=slug(nome)
    return {
    id+'.blend':'Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.',
    id+'.glb':'Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.',
    'fruta.glb':'Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.',
    'clipes.json':'Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.',
    'previas/fruta.png':'Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.'}
def validar(nome,clips):
    assert [(c['tecla'],c['titulo']) for c in clips]==[(t,n) for t,n,_ in lista(nome)]
    assert [c['previa'] for c in clips]==list(tecnicas[nome])
    assert list(tecnicas[nome])==list(observacoes[nome])
    assert all(len(roteiro(nome,c))==5 for c in clips)
def pagina(nome,clips,prefixo,galeria):
    validar(nome,clips)
    ref=('../' if prefixo else '../../')+referencia(nome)
    blocos=['# '+nome_fruta(nome),f'[Galeria de técnicas]({galeria}#{nome}) · [Prancha de referência]({ref})',aviso,tempo,camera]
    if any(c['tecla']=='F' for c in clips):blocos.append(controle)
    blocos+=['## Arquivos da fruta','\n'.join(f'- [{arq}]({prefixo}{arq}) — {info}' for arq,info in arquivos(nome).items())]
    for c in clips:
        tag=c['previa'];url=f'{prefixo}previas/{tag}'
        blocos.extend([f"## {chave(c)} — {c['titulo']}",f"**Ação no GLB** `{c['acao']}`",local(c),
                       f"[Vídeo por trás]({prefixo}previas/costas/{tag}.mp4) · [Quadro por trás]({prefixo}previas/costas/{tag}.png) · [Vídeo de estúdio]({url}.mp4) · [Quadro de estúdio]({url}.png)"])
        for heading,body in roteiro(nome,c):blocos.append('### '+heading+'\n\n'+body)
    return '\n\n'.join(blocos)+'\n'
def detalhes(nome,c):
    partes=''.join(f'<h4>{escape(h)}</h4><p>{escape(s)}</p>' for h,s in roteiro(nome,c)[1:])
    return (f'<p>{escape(roteiro(nome,c)[0][1])}</p><details><summary>Como funciona e o que se vê por trás</summary>'
            f'<p>{local(c)}</p><code>{c["acao"]}</code><p>{escape(tempo)}</p>{partes}</details>')
def internos(nome,clips):
    validar(nome,clips)
    def parrafos(blocos):
        return '\n\n'.join(textwrap.fill(s,width=86,break_long_words=False) for s in blocos)+'\n'
    indice=['GUIA DE TÉCNICAS   /   '+nome_fruta(nome),
            'No seletor de textos, escolha o número da técnica para abrir a ficha completa. Na linha do tempo, vá ao primeiro quadro indicado para reproduzir o movimento.',aviso,tempo,camera]
    if any(c['tecla']=='F' for c in clips):indice.append(controle)
    saida={}
    for j,c in enumerate(clips,1):
        titulo=f"{j:02d} · {chave(c)} · {c['titulo']}"
        assert len(titulo.encode())<64
        indice.extend([titulo,local(c)])
        dados=[titulo,nome_fruta(nome),local(c),'Ação no GLB  '+c['acao'],tempo]
        for h,s in roteiro(nome,c):dados.extend([h.upper(),s])
        dados.extend(['ARQUIVOS DA TÉCNICA',slug(nome)+'.blend  ·  '+slug(nome)+'.glb','previas/'+c['previa']+'.mp4  ·  previas/costas/'+c['previa']+'.mp4',camera,aviso])
        saida[titulo]=parrafos(dados)
    indice+=['ARQUIVOS DA FRUTA']+[k+' — '+v for k,v in arquivos(nome).items()]
    return {'00 · Guia de técnicas':parrafos(indice),**saida}
def gravar_textos(bpy,nome,clips):
    # Textos internos ficam no .blend, sem depender de um arquivo externo no computador.
    for titulo,corpo in internos(nome,clips).items():
        txt=bpy.data.texts.get(titulo)
        if txt is None:txt=bpy.data.texts.new(titulo)
        elif txt.as_string()!=corpo:raise ValueError('Texto preexistente divergente em '+titulo)
        if txt.as_string()!=corpo:txt.write(corpo)
        txt.use_fake_user=True
        txt.cursor_set(0,character=0)
    for tela in bpy.data.screens:
        for area in tela.areas:
            if area.type=='TEXT_EDITOR':
                area.spaces.active.text=bpy.data.texts['00 · Guia de técnicas']
                area.spaces.active.show_word_wrap=True
                area.spaces.active.top=0
