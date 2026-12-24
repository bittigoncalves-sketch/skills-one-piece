# Como construí Shells Town

Em 20 de dezembro de 2026, usei as três imagens fornecidas em
[`remaster/imagens a contruir asset`](../imagens%20a%20contruir%20asset/)
para modelar a ilha no Blender. O objetivo era reconhecer a cidade pelo mar e
poder retirar uma casa, uma árvore ou uma torre da cena e usá-la separadamente.
Por isso, construí uma biblioteca de **34 modelos** e usei **457 instâncias**
para montar a cidade. O [inventário](INVENTARIO.md) liga cada modelo aos dois
arquivos, às medidas e ao número de cópias.

| Referência frontal | Vista do modelo pelo mar |
|---|---|
| [![Vista frontal fornecida](../imagens%20a%20contruir%20asset/shells%20town.png)](../imagens%20a%20contruir%20asset/shells%20town.png) | [![Render frontal](previas/frente.png)](previas/frente.png) |
| **Referência oblíqua** | **Vista oblíqua do modelo** |
| [![Vista lateral fornecida](../imagens%20a%20contruir%20asset/refer%C3%AAncia%202.png)](../imagens%20a%20contruir%20asset/refer%C3%AAncia%202.png) | [![Render oblíquo](previas/perspectiva.png)](previas/perspectiva.png) |

**Navegação** · [Leitura das imagens](#1-o-que-extraí-de-cada-imagem) · [Cronologia](#2-quando-e-onde-cada-etapa-aconteceu) · [Modelagem](#3-do-desenho-das-peças-à-geometria) · [Montagem](#4-como-distribuí-a-cidade) · [Correções](#5-o-que-mudou-depois-das-primeiras-imagens) · [Prévias](#6-como-fiz-as-prévias-e-o-catálogo) · [Mar](#7-a-água-das-imagens-e-o-mar-do-arquivo-de-trabalho) · [Testes](#8-o-que-a-validação-demonstra)

## 1. O que extraí de cada imagem

![Imagem original fornecida](../imagens%20a%20contruir%20asset/Referencia%20original%20do%20anime.jpg)

Abri as imagens locais em sequência no visualizador de imagens do Codex
(`view_image`). A leitura foi visual, do contorno geral aos detalhes. Comparei
a linha d’água, a posição relativa das torres, os trechos de mata e as diagonais
claras das escadas. Usei a sobreposição dos telhados para decidir quais ruas
ficariam mais altas. A vista oblíqua ajudou a distinguir os recuos dos prédios
dos desníveis da encosta.

| Arquivo, na ordem de leitura | Onde olhei e o que levei para o modelo |
|---|---|
| [Referencia original do anime.jpg](../imagens%20a%20contruir%20asset/Referencia%20original%20do%20anime.jpg) · 848 × 480 | Li a silhueta da esquerda para a direita. A massa rochosa sobe até a torre grande, a segunda torre aparece mais baixa à direita e a costa termina numa ponta baixa. O barco em primeiro plano dá uma referência visual de distância. |
| [referência 2.png](../imagens%20a%20contruir%20asset/refer%C3%AAncia%202.png) · 1672 × 941 | A encosta esquerda mostra a espessura dos blocos, os troncos sob as copas e os planos laterais da muralha. Na torre, a vista revela a projeção das passarelas, os guarda-corpos e a variação de azul entre blocos. Usei esses sinais para dar volume às laterais. |
| [shells town.png](../imagens%20a%20contruir%20asset/shells%20town.png) · 1672 × 941 | Usei a frente como guia de composição. O casario ocupa o centro em faixas, as escadas quebram a sequência de fachadas, a mata emoldura os dois lados e as torres dominam o topo. A faixa de pedra se prolonga mais à direita. |

**Como passei da imagem ao espaço.** A água definiu a horizontal e o zero
vertical. A torre maior serviu de referência para a hierarquia das alturas.
Primeiro mantive as relações visuais, como “torre principal à esquerda da menor”
e “casas abaixo da muralha”. Em seguida escolhi medidas em metros que permitissem
repetir módulos de rua e encaixar as escadas. Por fim comparei as renderizações
com as vistas fornecidas e corrigi a montagem.

**Limite da leitura.** As três imagens olham para a mesma face da ilha.
Elas não fornecem planta, distância focal, profundidade de cada lote, contagem
segura de casas ou escala métrica. Escolhi esses valores durante a modelagem.
Também desenhei a costa norte, os fundos dos prédios, a implantação interna do
forte e a vegetação oculta. A [planta](previas/planta.png) e a
[vista de trás](previas/costas.png) mostram essas escolhas. A posição exata de
cada janela e de cada casa pode divergir das imagens.

Não usei fotogrametria, extração automática de profundidade, traçado por pixels,
projeção das fotos sobre as malhas ou conversão automática de imagem em 3D.
O gerador não abre os três arquivos de referência. As decisões da leitura visual
estão nos parâmetros, nas cores e nas regras de distribuição do código.
As cores hexadecimais foram escolhidas visualmente. As imagens continuam na
pasta de origem e só são necessárias para consultar e comparar o resultado.

## 2. Quando e onde cada etapa aconteceu

Trabalhei no Linux em
`/home/gabriel-bitti/dev/skills-one-piece/remaster/shells_town`.
Os horários abaixo são de **20/12/2026, America/Bahia, UTC−03**. São marcos
da sessão e das gravações locais, arredondados ao minuto. A hora de modificação
de uma imagem não informa quando ela foi desenhada ou o instante em que a abri.

| Hora local | Etapa e evidência |
|---|---|
| 13h15–13h17 | Horários registrados nos três arquivos recebidos. A inspeção visual ocorreu no início da tarefa, antes do primeiro gerador. Não há um horário individual de leitura para cada imagem. |
| 13h20–13h24 | Criei as pastas, as peças e a primeira montagem. A primeira exportação de teste tinha 33 modelos e 289 raízes. |
| 13h25–13h26 | Comparei as primeiras vistas frontal, oblíqua, superior e de perto. Ajustei iluminação, céu, recuos, escadas e vegetação. A segunda montagem chegou a 348 raízes. |
| 13h27–13h28 | Testei os apoios, redesenhei o contorno do planalto, reposicionei peças e acrescentei o mastro costeiro. A biblioteca chegou a 34 modelos. A versão intermediária tinha 376 raízes. |
| 13h29 | Concluí a distribuição da vegetação e das rochas, exportei a cidade e os modelos avulsos, gravei as transformações e conferi os pares. O GLB da cidade foi gravado às 13h29min29s. |
| 13h29–13h34 | Renderizei as seis vistas e as três pranchas de peças, ampliei o teste de interseções e registrei a importação no Godot. |
| 13h37 | Etapa posterior à exportação. O arquivo de trabalho recebeu o objeto **Mar do jogo**. O GLB e as prévias originais permaneceram como estavam. |

O Blender **5.2.0 LTS** executou Python em segundo plano pela linha de comando.
Usei `bpy` para criar e salvar a cena e `mathutils` para vetores, orientações e
testes de geometria. O exportador glTF do Blender produziu os GLBs.
O Cycles renderizou as imagens. Usei FFmpeg para reduzir cópias temporárias das
prévias durante a inspeção. O teste em GDScript rodou no **Godot 4.6.3** em
um projeto temporário. As instruções para repetir a sequência estão no
[README](README.md#validação-e-reprodução).

## 3. Do desenho das peças à geometria

O arquivo principal é [fonte/modelar.py](fonte/modelar.py). Para localizar uma
decisão, procure os nomes de função ou de variável destacados a seguir.

### Como uma peça é construída

1. `asset` registra o modelo e a coleção. `part` reúne os elementos que precisam
   ser editados juntos, como as esquadrias de uma casa ou a copa de uma árvore.
2. `solid` acumula vértices, faces e cores. `loft` une dois contornos de mesmo
   tamanho, fecha fundo e topo e forma as paredes. Com isso, `rect` e `box`
   permitem cortes nos cantos e topos menores que as bases. O Z de `box` é a
   base da peça.
3. `pole` liga anéis poligonais, usado em troncos, mastros e coroas. `beam`
   calcula duas direções perpendiculares ao segmento entre dois pontos para
   construir travessas, escoras, corrimãos e linhas da insígnia.
4. A etapa `meshes` cria uma malha para cada parte com `from_pydata` e verifica
   os dados com `validate`. A peça ganha um objeto pai vazio em `spawn`.
   As partes são filhas dele. Outras ocorrências reutilizam as malhas.
   Deslocar a raiz muda só aquela ocorrência. Editar vértices de uma malha
   compartilhada afeta as outras cópias até torná-la independente.

O acabamento em blocos segue as duas referências PNG. Mantive volumes grandes
nas fachadas, degraus nas copas e planos de pedra nas falésias. Reservei as
curvas segmentadas para o perfil das torres, passarelas, insígnias e velas.
Os detalhes finos que projetam sombra, como parapeitos e caixilhos, têm volume.

### Casas e sobrados

[Ver as nove variações e as árvores](previas/casas_e_arvores.png) ·
[Ver as fachadas no terreno](previas/casario.png)

A lista `houses` traz a cor da parede, a cor da cobertura, a largura, a
profundidade, a altura de parede e o tipo de telhado. As medidas abaixo são do
corpo básico em metros, antes das saliências e da escala aplicada em cada lote.

| Modelo | Largura × profundidade × parede | Parede | Cobertura | Tipo |
|---|---|---|---|---|
| casa_marfim | 8,2 × 7,2 × 5,7 | #FFF3D6 | #80736A | 0 |
| casa_lima | 7,7 × 7,1 × 5,1 | #E2E79D | #B38A53 | 1 |
| casa_rosa | 8,5 × 7,4 × 6,1 | #F8D8C6 | #C45031 | 2 |
| casa_menta | 7,4 × 7,1 × 6,6 | #C7E3CD | #637780 | 0 |
| casa_ocre | 7,9 × 7,5 × 5,9 | #F4D479 | #DD7135 | 2 |
| casa_perola | 7,6 × 7,0 × 4,9 | #ECECE2 | #AE6044 | 1 |
| sobrado_celeste | 8,4 × 7,3 × 8,3 | #D9E8E7 | #708086 | 0 |
| sobrado_palha | 7,6 × 7,2 × 8,0 | #F8E6AA | #AC4833 | 2 |
| casa_do_cais | 6,4 × 6,0 × 4,4 | #F6E4C5 | #997A65 | 1 |

A cobertura 0 é plana com beiral. A 1 acrescenta um volume recuado e a 2 tem
um plano inclinado com nervuras. As variantes marfim, rosa e sobrado celeste
recebem chaminés. A função `facade` usa uma coordenada ao longo da parede e outra
para a projeção externa. Girei esse sistema em quartos de volta para reutilizar
o desenho nas quatro faces. As janelas têm fundo escuro, vidro, peitoril e
travessas. As fachadas lima, pérola e sobrado palha têm venezianas. Acima de
7 m de parede, acrescentei uma segunda fileira de janelas. A porta tem seis
tábuas, travessas, maçaneta e soleira. As aberturas são detalhes de fachada,
sem passagem para ambientes internos.

### Torres, muralhas e quartéis

[Vista próxima do forte](previas/quartel.png) · [Prancha dos modelos](previas/fortaleza_e_costa.png)

O contorno das torres abre perto do chão e quase se endireita no alto.
Em `tower`, dividi a volta em 40 setores e usei o raio local para apoiar
a alvenaria, as vigias e as passarelas. Para uma altura local z entre 0 e h,
a fórmula é `r(z) = topo + (base − topo) × (1 − z/h)^1,53`. O expoente controla
a curvatura e foi escolhido para aproximar a silhueta observada.

| Modelo | Centro X, Y e base Z | Raios de base e topo | Altura do corpo | Fiadas | Passarelas |
|---|---|---|---|---|---|
| torre_principal | −10,4 / 52,6 / 42,5 | 19,4 e 11,2 m | 35 m | 22 | 3 pares |
| torre_leste | 21,7 / 59,95 / 42,5 | 12,3 e 7,1 m | 20,7 m | 13 | 2 pares |

Cada passarela é um arco de 2,45 radianos com 19 trechos e subida de 0,131 m
por trecho. As duas laterais começam em cotas diferentes e deixam uma abertura
na frente. Acrescentei guarda-corpos, montantes e escoras. A insígnia foi
desenhada com duas metades simétricas, arcos de 12 segmentos e dois relevos de
azul. A coroa tem 20 blocos elevados. O mirante dourado e a bandeira ficam acima
da altura do corpo. As medidas externas totais estão no [inventário](INVENTARIO.md).

No planalto, o portal ocupa o eixo central. Os quartéis têm corpo de 18 × 10 × 6 m
e as guaritas de 7 × 7 × 5,7 m. Distribuí muralhas e bastiões em pares laterais,
fechando também o fundo da fortificação. A distribuição das vigias e a
posição dos edifícios internos são interpretações para completar a vista superior.

### Vegetação, pedras e batel

Cada árvore tem tronco poligonal afilado, cinco ramificações com raízes e uma
copa separada. As variantes turquesa, esmeralda e azul usam respectivamente
7, 8 e 9 agrupamentos periféricos, com volumes centrais mais altos. As cores
mais escuras ficam abaixo e as mais claras no topo. Concentrei os bosques nas
laterais para manter a frente das torres e o centro do casario visíveis.
O arbusto combina sete volumes baixos. O rochedo combina quatro blocos de
alturas e inclinações de contorno diferentes.

O barco pequeno da referência virou o `batel`. Liguei quatro faixas de contorno
para formar o casco, acrescentei nove tábuas no convés, um mastro, vergas,
cabos, bandeira e dois panos. Cada pano tem nove trechos e uma barriga dada por
uma curva de seno. Posicionei o barco em (47, −79, 0), com giro de −0,62 rad
e escala 1,02. Ele é uma peça estática independente da superfície de água.

### Cor e resposta à luz

`rgb` converte os valores hexadecimais para componentes lineares. `tone` altera
o brilho e `jitter` sorteia uma variação dentro de uma faixa. Na torre, por
exemplo, as fiadas combinam #5794AE, #609FB4, #65A1B8, #528AA9 e #5494B1 com
variação de até 9% no multiplicador. A repetição de #609FB4 na lista torna esse
tom mais frequente. Outros exemplos são madeira #865039, sombra #443134,
vidro #244055 e lona #FFF0C9.

A cor fica no atributo `Cor`, tipo `BYTE_COLOR`, domínio `CORNER`. Assim duas
faces vizinhas podem receber tons diferentes mesmo compartilhando vértices.
Um nó de cor alimenta a cor base do Principled BSDF. A rugosidade é 0,24
para Vidro, 0,43 para Metal, 0,72 para Madeira e 0,93 para Pedra, Folhagem e
Tecido. O GLB leva a cor em `COLOR_0`. Os modelos da biblioteca dispensam
imagens externas e não possuem mapas UV de pintura.

## 4. Como distribuí a cidade

![Planta da montagem](previas/planta.png)

Uma unidade do Blender equivale a um metro. Vista do mar, a esquerda
corresponde a X negativo e a direita a X positivo. O interior avança em +Y.
Z mede a altura sobre a água. As portas apontam para −Y antes de qualquer
giro. No GLB, a exportação com Y para cima converte as coordenadas para
(X, Z, −Y). As posições a seguir estão nos eixos do Blender.

### Oito níveis de pedra

Para o nível `j`, defini a frente em `Y = −56 + 12j` e o piso em
`Z = 4 + 5,5j`. A base do primeiro nível desce a −3 m para esconder o
corte na linha d’água. Os outros começam 5 cm abaixo do piso anterior
para que as camadas se sobreponham. As origens dos patamares ficam na
base, enquanto casas e árvores ficam na cota do piso.

| Patamar | Y frontal | Z da origem | Z do piso | Moradias | Centros X das três vias |
|---|---:|---:|---:|---:|---|
| 00 | −56 | −3,00 | 4,0 | 13 | −34 / −4 / 37 |
| 01 | −44 | 3,95 | 9,5 | 11 | −38 / −2 / 32 |
| 02 | −32 | 9,45 | 15,0 | 10 | −35 / 4 / 34 |
| 03 | −20 | 14,95 | 20,5 | 10 | −31 / 1 / 38 |
| 04 | −8 | 20,45 | 26,0 | 9 | −33 / −4 / 34 |
| 05 | 4 | 25,95 | 31,5 | 7 | −36 / −2 / 31 |
| 06 | 16 | 31,45 | 37,0 | 6 | −33 / 0 / 34 |
| 07 | 28 | 36,95 | 42,5 | 0 | Portal e fortaleza |

A lista `bounds` em `modelar.py` guarda os limites de cada camada. A função
`platform` liga os contornos da base e do piso. Ao longo da frente, o muro
recebe fiadas e remates. Nas laterais e atrás, acrescentei blocos afunilados
com variações de profundidade, altura e cor para quebrar o contorno. O nível
07 tem um polígono próprio para sustentar os seis bastiões. O piso central
e as rochas de acabamento são partes separadas. O contorno é mais longo no
lado direito da orla e vai estreitando em direção ao topo.

### Escadas e lotes

Na frente de cada nível reservei três faixas de circulação. A lista `lanes`
muda seus centros a cada rua. Os três modelos de escada sobem 5,5 m em
26 degraus e avançam 10,65 m em Y. O deslocamento lateral nominal é −4 m,
0 ou +4 m. Em cada degrau, movi o centro em X e mantive a borda paralela
à fachada. Isso permite o zigue-zague sem girar a escada inteira. As muretas
sobem a cada dois degraus. São 21 lances entre ruas e três módulos retos
redimensionados na chegada do mar.

**Exemplo de encaixe.** A primeira escada oeste começa em (−32, −54,65, 4).
O avanço termina em Y = −44 e a subida em Z = 9,5, exatamente na frente e
na altura do patamar 01. Na chegada do mar, as três raízes ficam em X = −5,12,
0 e 5,12, com Y = −63,74 e Z = 0. A escala vertical de 4/5,5 adapta a subida
ao primeiro piso de 4 m.

Para encaixar as casas, deixei 5 m de cada lado do centro de cada via e dividi
os intervalos restantes em lotes. O número inicial de lotes é a parte inteira
do comprimento disponível dividido por 9,05. Em trechos largos, cabe mais um
quando o novo lote ainda supera 8,6 m. Reduzi a largura de cada casa quando
necessário, reservando 1,23 m da divisão para a folga. A profundidade varia
com escala de 0,87 a 0,98 e a altura de 0,91 a 1,17. O recuo varia de −0,62
a +1,35 m em relação ao centro da rua e o giro entre −0,062 e +0,062 rad.
Três moradias da ponta leste têm posições explícitas fora dessa distribuição.

### O que é fixo e o que varia

As coordenadas das torres, do portal, dos quartéis, dos bastiões, do batel e
dos centros das vias são explícitas. A semente **153** fixa a sequência
pseudoaleatória para a paleta, o casario, as copas e a pedra. A ordem das
chamadas também importa. Incluir um sorteio antes da montagem pode deslocar
as escolhas seguintes, mesmo mantendo 153.

[fonte/montagem.json](fonte/montagem.json) registra o resultado completo, em
ordem de criação. Cada linha lógica tem a estrutura
`[nome, x, y, z, giro_em_radianos, [escala_x, escala_y, escala_z]]`.
O gerador escreve o JSON ao terminar. Editar o JSON sozinho não move a cidade.
Para mudar o desenho de uma peça, procure seu bloco em `modelar.py`. Para
mudar sua distribuição, procure `add`, as listas de coordenadas e os laços de
montagem. Para mudar uma ocorrência manualmente, selecione o pai no Blender.

A entrada 12 mostra uma casa real da primeira rua. Aqui os números estão
arredondados para leitura.

```json
["casa_lima", -65.417, -48.662, 4, -0.05747, [1.0872, 0.9663, 1.0022]]
```

Ela usa o arquivo [casa_lima.blend](pecas/casa_lima.blend), está no primeiro
patamar e gira aproximadamente −3,29° em torno de Z. O arquivo individual
guarda a forma original. A escala acima pertence à ocorrência na cidade.

## 5. O que mudou depois das primeiras imagens

| O que identifiquei | O que alterei | Como conferi |
|---|---|---|
| As três vias e os telhados pareciam uma grade uniforme. | Desloquei os centros das vias, distribuí lotes por intervalo, variei os recuos e evitei variantes consecutivas iguais dentro de um mesmo trecho. | [Frente](previas/frente.png) e [casario](previas/casario.png) |
| As laterais precisavam de mais relevo e a costa de trás parecia repetitiva. | Interrompi a orla com conjuntos de rochedos, dei mais profundidade aos bosques, alternei alturas no fundo e acrescentei vegetação à enseada leste. | [Perspectiva](previas/perspectiva.png) e [costas](previas/costas.png) |
| O teste encontrou nove apoios incompletos. | Ampliei o contorno superior sob os seis bastiões, movi a casa do cais de Y = −31 para −28 e corrigi duas árvores. A primeira correção deixou duas ocorrências fora do piso. O ajuste seguinte levou essas árvores de Y = 36 para 39. | [apoio.py](fonte/apoio.py) passou com zero divergências nos pontos testados. |
| Surgiram riscos entre nuvens, horizonte inclinado e uma faixa vazia embaixo da vista frontal. | Corrigi o intervalo de vértices de cada nuvem, girei o fundo junto com a vista e afastei a câmera ortográfica. Também ajustei luz, exposição e enquadramento da costa traseira. | Comparei as seis vistas renderizadas. |
| As placas de terreno sombreavam umas às outras no catálogo. | Acrescentei luz de preenchimento e desativei as sombras projetadas entre peças apenas naquela prancha. | [Prancha do terreno](previas/terreno_e_escadas.png) |

As prévias de teste foram substituídas pelas finais. A tabela registra o processo
de revisão e não pressupõe a existência de arquivos de antes e depois.

## 6. Como fiz as prévias e o catálogo

[fonte/previas.py](fonte/previas.py) abre a montagem e cria câmera ortográfica,
sol, céu em gradiente, nuvens, superfície de água e reflexos na memória. A semente
**132** controla os detalhes do fundo. Usei Cycles, remoção de ruído, até dois
rebotes, transformação de cor Standard e exposição +0,32. As provas têm 1080 px
de largura e 4 amostras por pixel. As vistas finais têm 2048 px de largura e
10 amostras. A vista chamada “perspectiva” é uma tomada oblíqua ortográfica.

| Vista | Alvo X / Y / Z | Escala ortográfica | Giro horizontal | Elevação |
|---|---|---:|---:|---:|
| [Frente](previas/frente.png) | 10 / 10 / 33 | 230 | 0° | 2,75° |
| [Perspectiva](previas/perspectiva.png) | 7 / 8 / 33 | 268 | −24° | 7° |
| [Planta](previas/planta.png) | 9 / 11 / 15 | 246 | 0° | 89,98° |
| [Quartel](previas/quartel.png) | 0 / 44 / 61 | 97 | 19° | 17° |
| [Casario](previas/casario.png) | −10 / −27 / 18 | 53 | −25° | 21° |
| [Costas](previas/costas.png) | 8 / 23 / 25 | 293 | 151° | 29° |

[fonte/catalogo.py](fonte/catalogo.py) carrega os objetos dos arquivos Blender
avulsos em cenas temporárias. Enquadra cada peça pelos extremos dos vértices,
gira a raiz, escreve o nome e renderiza com seis amostras. As duas primeiras
pranchas têm três colunas e a de terreno tem duas. Cada item ocupa o espaço
disponível. Para comparar tamanhos reais, consulte as medidas do inventário.

## 7. A água das imagens e o mar do arquivo de trabalho

> **Atualização (20/12, 14h):** o mar do jogo descrito abaixo foi substituído no arquivo de trabalho por um mar
> modelado (ver [README](README.md#mar)). O texto e as contagens desta seção registram a versão das 13h37,
> que continua reproduzível por [mar_jogo.py](fonte/mar_jogo.py).

Há três situações diferentes na pasta.

- **Prévias** — a água azul com reflexos foi criada por `previas.py` só para
  os renders. As seis imagens foram produzidas antes de acrescentar o mar animado.
- **Cidade em GLB** — contém a ilha e o batel. A superfície de água fica a
  cargo da cena que receber o arquivo. A exportação é estática.
- **Cidade em Blender** — a etapa posterior [mar.py](fonte/mar.py) incorporou
  o grupo de Geometry Nodes **Mar do jogo** de
  [mar_do_jogo.blend](../mar/mar_do_jogo.blend), na coleção **Mar**. Apenas
  o grupo foi solicitado à biblioteca com `link=False`. Os cinco navios do
  arquivo de origem não foram acrescentados à montagem.

No arquivo montado, o modificador registra 1.000 m de lado, 451 vértices por lado,
altura de onda 0,65 m, velocidade 1, largura de raso 85 m, influência da ilha ativa
e ângulo 0°. O retângulo de influência mede 212 × 158 m e está centrado em
(10,5, 23, 0). É uma aproximação da costa. O intervalo da cena vai do quadro
1 ao 900 a 30 quadros por segundo. Consulte as [notas da fonte do mar](../mar/LEIA.md).

A contagem da cidade exportada exclui esse objeto. Ao abrir os arquivos para
documentar a etapa, conferi **1.409 objetos e 457 raízes** na versão anterior e
**1.410 objetos e 458 raízes** na versão com água. O único nome adicional era
`Mar do jogo`. Os objetos compartilhados mantinham nomes, pais, transformações e
nomes dos dados. Essa comparação não mede a malha avaliada das ondas em cada quadro.

## 8. O que a validação demonstra

| Arquivo | Evidência e alcance |
|---|---|
| [verificar.py](fonte/verificar.py) | Lê o bloco JSON do GLB e reabre cada Blender. Confere cabeçalho, buffer interno, nomes, relações entre pais e filhos, raízes, presença dos atributos de posição, normal e cor e contagens de triângulos. A etapa é feita antes do mar. Não compara cada coordenada ou cor individualmente. |
| [apoio.py](fonte/apoio.py) | Lança raios verticais de Z = 90 contra os maciços, compara alturas com tolerância de 3 cm e acrescenta os vértices de base de determinadas construções. Exclui patamares, rochedos, batel e escadas do teste de apoio. Para moradias vizinhas e pares de moradia e escada com raízes a até 22 m, compara superfícies com árvores de volumes delimitadores (BVH). Encontrou zero divergências e zero interseções nos pares testados. |
| [medidas.json](fonte/medidas.json) | Registra 35 pares. Na cidade exportada, 135 malhas distintas, 952 objetos de malha e 461.500 triângulos contando repetições. |
| [conferir.gd](fonte/conferir.gd) e [godot.txt](fonte/godot.txt) | O Godot instanciou os 35 GLBs e conferiu quantidade de objetos de malha, transformações finitas e uso da cor de vértice na primeira superfície. O teste foi feito sem interface gráfica em um projeto isolado. |

A conferência visual foi feita com os renders do Blender. Os testes não cobrem
desempenho em jogo, todas as interseções possíveis ou navegabilidade. As casas
são exteriores. A montagem não inclui interiores jogáveis, colisões, rotas de
NPCs nem alterações no Modo História.


## Identificação das referências

Para reconhecer os arquivos mesmo que sejam renomeados ou retirados da pasta
de entrada, estes são os resumos SHA-256 das três imagens consultadas.

| Arquivo | SHA-256 |
|---|---|
| Referencia original do anime.jpg | `4a9041067fc09d143bc4d5013ad1c3b8b104664b45ade9192258cc5e177b8086` |
| referência 2.png | `14c337430bd24179f78e8d9d10bb549cec1c3c8628a68e15e5909fe66a81fbf2` |
| shells town.png | `cf428169cb6f02a48c20a2cd3c9afe32a4a50850a56c4aba69651d71caaf2d92` |
