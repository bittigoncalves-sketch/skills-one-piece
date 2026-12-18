"""Resume as medições do rasterizador sem interpretar ocupação como acerto."""
from itertools import groupby
from pathlib import Path
import json
from catalogo import fichas,slug
from fichas import chave,nome_fruta

raiz=Path(__file__).resolve().parents[2]
linhas=['''# Visão do jogador em terceira pessoa

[Comparar os ângulos na galeria](../frutas_12/index.html) · [Índice das técnicas](frutas_12.md)

## Cortes e sinais em movimento

[Comparar os 14 golpes antes e depois](../frutas_12/comparacao.mp4) · Mesma perspectiva, mesmo recorte e mesmo instante nos dois lados.

Os quatro golpes da Bara ganharam lâminas curvas ou faixas de espessura variável. A Atsu X mostra a borda de fogo ao girar. Na Batto, Z, X e C usam marcas curvas, arcos de energia e contornos nas asas. A Noro Z e C exibem a ampulheta de frente. A Oto C separa as notas no ar. A Ori Z e C destacam os elos. A Susu X destaca as penas.

O ganho de largura também aumenta a passagem pelo centro em alguns golpes. No giro da Bara X, a ocupação de pelo menos metade da região central passou de 2 para 12 quadros em 61. Cada volta ainda permite ver pelos intervalos entre as faixas.

## O que conferir primeiro

- **Shiro, F do segundo estágio.** As torres nas costas ficam entre a câmera e o caminho. Vale testar uma câmera mais alta ou afastada durante a marcha. Na muralha de X, a própria barreira esconde o outro lado.
- **Batto, F.** A asa direita passa sobre o centro durante a suspensão. Ao integrar, testar a mira com as asas abertas e durante o batimento.
- **Susu, C.** A cúpula encobre seu interior. Conferir separadamente o que o lançador, um aliado e uma vítima deveriam ver.
- **Disparos frontais.** A perspectiva encurta as trajetórias. Com o ombro deslocado, um golpe que segue para a frente do corpo pode terminar à esquerda do centro. Os vídeos mostram especialmente bem esse desvio na Atsu Z e na Noro Z. A orientação de uma técnica contra um alvo real depende da integração.

## Como ler a tabela

A coluna **Quadros** conta as amostras em que a geometria ocupa pelo menos metade do quadrado central de 16 × 16 pixels. **Sequência** é a maior quantidade de quadros seguidos nessa condição. **Pico local** indica o primeiro quadro de ocupação máxima, contado a partir de zero. Um traço indica que a região ficou livre em todo o clipe. Os links abrem os vídeos por trás.

O teste considera o corpo e os efeitos desenhados sobre o piso. Ele exclui sombra, brilho ao redor das peças e interface. O limite de 128 pixels serve para comparar as ações. Ele não mede a visibilidade de um inimigo fora do centro nem determina se uma técnica acerta. Os comentários de cada ficha também consideram contraste, direção e sobreposição.

## Câmera e limites

A câmera fica 4 m atrás do pivô, com deslocamento de 1,1 m para a direita, pivô a 1,8 m do piso, inclinação de −0,25 rad e campo vertical de 68°. As medidas vêm de [CameraRig](../../src/player/camera_rig.gd), [Player](../../Player.gd) e [PlayerRig](../../src/player/player_rig.gd). A projeção foi comparada em 27 pontos com a câmera em repouso no Godot 4.6.3. O desvio máximo ficou abaixo de 0,001 pixel em 960 × 540.

Cada clipe usa a escala do arquivo Blender a 30 quadros por segundo. O pivô permanece na origem enquanto o corpo pode avançar. A iluminação e o piso são do estúdio local. A prévia não simula colisões da câmera, ajuste de escala do personagem, movimento do jogador no mapa ou reação dos inimigos.
''']
total=0
ranking=[]
for nome in fichas:
    pasta=raiz/'0.1'/slug(nome)
    linhas.extend(['## '+nome_fruta(nome),'','| Técnica | Quadros | Sequência | Pico local |','| --- | ---: | ---: | ---: |'])
    for c in json.loads((pasta/'clipes.json').read_text()):
        tag=c['previa']
        path=pasta/'previas'/'costas'/tag
        amostras=json.loads(path.with_suffix('.json').read_text())['centro_16x16']
        assert len(amostras)==c['quadros']+1 and all(0<=n<=256 for n in amostras)
        total+=len(amostras)
        grupos=[len(list(g)) for ok,g in groupby(x>=128 for x in amostras) if ok]
        pico=amostras.index(max(amostras)) if max(amostras) else '—'
        link='../'+str(path.relative_to(raiz))+'.mp4'
        linhas.append(f"| [{chave(c)} · {c['titulo']}]({link}) | {sum(grupos)} de {len(amostras)} | {max(grupos,default=0)} | {pico} |")
        ranking.append((sum(grupos),nome,tag))
    linhas.extend(['',f'[Ver os comentários de {nome.title()}]({slug(nome)}.md)',''])
print(total,'quadros',sorted(ranking,reverse=True)[:6])
(raiz/'comentarios'/'visao_terceira_pessoa.md').write_text('\n'.join(linhas))
