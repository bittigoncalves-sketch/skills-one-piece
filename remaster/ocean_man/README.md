# 「OCEAN MAN」 · Capitão das Marés

[Trailer contínuo com rival, dano e som](trailer/README.md) · [Assistir ao combate](trailer/trailer.mp4) · [Clique e Z a meia velocidade](trailer/rajadas_05x.mp4)

[Comparar as duas versões a 0,5×](previas/balanco_lento.mp4) · [Ver o G isolado](previas/onda_final.mp4) · [Assistir aos 15 capítulos](ocean_man.mp4) · [Abrir a pose em alta resolução](previas/dupla.png) · [Cena Blender](ocean_man.blend) · [GLB animado](ocean_man.glb)

O vídeo tem 42,70 segundos, 30 quadros por segundo e legendas em português. Os primeiros sete capítulos apresentam a dupla, o combo X → Z → clique → C → V e a saída com F. Depois vêm as variações aéreas e as duas resoluções alternativas da âncora. A ultimate G fecha a sequência a partir de 36,97 s. O vídeo é silencioso.

| Modelo em repouso | Fonte | Intercâmbio | Frente e perfis | Costas |
|---|---|---|---|---|
| Capitão · 2,04 m com as penas | [Blender](modelos/capitao.blend) | [GLB](modelos/capitao.glb) | [Frente](previas/capitao_0.png) · [Perfil 1](previas/capitao_1.png) · [Perfil 2](previas/capitao_2.png) | [Costas](previas/capitao_3.png) |
| OCEAN MAN · 2,51 m com o leme | [Blender](modelos/stand.blend) | [GLB](modelos/stand.glb) | [Frente](previas/stand_0.png) · [Perfil 1](previas/stand_1.png) · [Perfil 2](previas/stand_2.png) | [Costas](previas/stand_3.png) |

## G · Onda Final

O capitão sobe em uma prancha de água com leme dourado na proa. O Stand ergue a onda e conduz a crista por trás. A câmera passa da formação da onda para a captura do inimigo, acompanha os três de lado e abre para a quebra. A última tomada mostra a recuperação do capitão.

**Paralisia do inimigo.** Durante o efeito de controle de uma habilidade, o inimigo fica paralisado para que a animação do golpe ocorra por completo. Ele perde temporariamente a capacidade de andar, atacar e esquivar. A força do golpe continua podendo puxá-lo, carregá-lo ou lançá-lo. A indicação “ALVO PARALISADO” e a barra turquesa mostram quando esse bloqueio está ativo e quanto tempo resta. A Marca da Maré sozinha não paralisa.

A indicação faz parte da cena de ensaio, inclusive no Blender. O texto interno “LEIA • Onda Final e paralisia” reúne a descrição e os intervalos absolutos. Em [clipes.json](clipes.json), os campos `tomadas` e `paralisia` usam quadros locais, a partir de zero, com extremos inclusivos.

| Técnica | Quadros locais com controle bloqueado | O que a câmera destaca |
|---|---|---|
| X | 33–38, 45–50, 57–64 | Linha de tiro, recuo e aplicação da marca no terceiro acerto |
| Z | 29–62 com marca, 29–54 sem marca | Trajeto, captura e puxão. O soco adicional só ocorre com marca. A colisão no piso não paralisa |
| Clique | 10–55 | Contatos alternados, empurrão ou queda |
| C | 7–19 e 31–90 | Puxão inicial do alvo marcado e prisão. O aviso sozinho não bloqueia o alvo |
| V | 24–122 | Entrada no redemoinho, punho gigante e onda circular |
| F | 19–25 | Impacto breve no inimigo marcado, sem parar o avanço |
| G | 54–122 | Captura, deslocamento por 7,99 m e soltura na arrebentação |

## Balanço e efeitos

A revisão usa as seis ilustrações de ataques em [imagens a contruir asset](../imagens%20a%20contruir%20asset/). A comparação em câmera lenta mantém as duas versões sincronizadas pelos quadros de contato. Na esquerda está a versão anterior. Na direita aparecem a nova antecipação, a freada curta e a continuidade do movimento da espuma e do casaco.

| Golpe | O que observar na revisão |
|---|---|
| X | O Stand abre os braços, comanda cada disparo e recua com o tiro. A saída dos redemoinhos acompanha a direção dos canos. |
| Z | O ombro recua antes do lançamento. A corrente curva acompanha o anel da âncora, estica e volta a ter folga no puxão. |
| Clique | O capitão aponta. Ecos de manoplas se alternam com os punhos, e os rastros seguem o arco dos pulsos. O quarto soco tem preparação mais longa. |
| C | Os dois punhos tocam o chão. O Stand recolhe as pernas e volta à guarda enquanto os elos dourados e azuis giram em torno do alvo suspenso. |
| V | A rotação do tronco acompanha o leme. A arrebentação e os raios cercam a área antes da descida do punho. |
| F | O capitão estende um braço. O Stand o acompanha por trás e freia antes de assumir a pose final. |
| G | O capitão transfere o peso de um lado ao outro. O Stand conduz a onda e a espuma se solta da crista em movimento. |

## Como revisar

A cena principal abre no quadro 1194, com o G em curso. Volte ao quadro 1110 para ver a ultimate desde o começo ou ao quadro 1 para assistir à sequência inteira. Pressione Espaço para reproduzir. Os marcadores na linha do tempo separam os clipes. Para inspecionar a iluminação, a espuma e a transparência, renderize um quadro com F12. A prévia sólida simplifica os materiais. A câmera, o convés e o alvo de madeira pertencem à coleção 04 de ensaio. Essa coleção fica fora do GLB.

Os números nas colunas de solo e ar são quadros absolutos do Blender, inclusive os extremos. Os eventos são deslocamentos a partir do primeiro quadro de cada clipe. Por exemplo, o impacto do V é o quadro 382 + 108 = 490.

| Técnica | Solo | Ar | Eventos locais |
|---|---|---|---|
| Pose do Capitão | 1–49 | — | Dedo apontado, leme, guarda alta e maré em torno da dupla |
| X · Maré de Canhões | 50–129 | 591–670 | Tiros em 22, 34 e 46. Contatos em 33, 45 e 57. A marca surge no terceiro acerto |
| Z · Âncora Fantasma | 130–205 | 671–746 | Impacto em 29, retenção até 34, puxão e soco em 56 no alvo marcado |
| Clique · Rajada do Capitão | 206–276 | 747–817 | Punhos alternados em 10, 21, 32 e 47. O último golpe marca e empurra. No ar, derruba |
| C · Prisão das Profundezas | 277–381 | 818–922 | Aviso em 2, alvo marcado puxado ao centro até 19, punhos em 24, elos em 31, pulsos em 42, 56 e 70 |
| V · Domínio dos Sete Mares | 382–527 | — | Aviso em 4, vórtice em 25, três voltas do leme, punho ampliado em 108 e onda de expulsão |
| F · Passagem das Marés | 528–590 | 923–985 | Avanço de 7 a 34, impacto de passagem em 19, pose e retorno do Stand |
| Z · Inimigo sem marca | 986–1053 | — | Mesmo lançamento com puxão simples |
| Z · Impacto no solo | 1054–1109 | — | Impacto em 29 e recolhimento visual até 32 |
| G · Onda Final | 1110–1281 | — | Prancha em 7, captura em 54, transporte até 122, quebra em 123 e chegada em 146 |

A Marca da Maré é a insígnia azul com âncora dourada. A cena encena os resultados em alvos predeterminados. Cada clipe começa com seu próprio estado. Para ilustrar a prisão, o Stand recua enquanto a coluna continua ativa. O GLB contém as trajetórias de efeito e os gestos. No G, o nó `G • Transporte do alvo` registra o movimento do inimigo, inclusive a queda após a soltura. Mira dinâmica, dano, hitboxes, condição de marca, duração do estado, recargas, controle independente durante a prisão e reação física dos inimigos ficam a cargo do jogo. A câmera animada só aparece no Blender e no vídeo.

## Edição e procedência

A dupla usa as duas [folhas de quatro vistas e a arte da pose](../imagens%20a%20contruir%20asset/). A modelagem deriva dos volumes e atlas locais da [v7 de Shells Town](../shells_town/fonte/v7/). A cena de salto original foi preservada. As proporções e a expressão séria seguem as fichas. A pose, o balanço do casaco e os efeitos são interpretações em 3D da ilustração.

As raízes são `Leme capitao` e `Leme guardiao`. O eixo frontal é −Y no Blender e +Z após a conversão para glTF. Cada membro roda em torno de um objeto de articulação. O casaco usa uma armadura de nove ossos. O leme da cabeça tem pivô próprio. As mãos do pirata alternam entre punho, indicação e palma aberta. Os deslocamentos para a frente são gravados na raiz, com 4,55 m no F e 12,51 m no G. Evite duplicá-los se um controlador externo mover a raiz. Os efeitos mantêm coordenadas de palco, inclusive a marca. As pistas de escala recolhem os efeitos ao fim dos clipes.

O [mapa dos clipes](clipes.json) guarda o quadro inicial e a duração em intervalos de 1/30 s. O [gerador](fonte/gerar.py) organiza a montagem, [dupla.py](fonte/dupla.py) constrói as figuras, [arsenal.py](fonte/arsenal.py) gera as peças de VFX e [tecnicas.py](fonte/tecnicas.py) determina as trajetórias. [direcao.py](fonte/direcao.py) guarda os 53 planos de combate e os intervalos da paralisia. [onda_final.py](fonte/onda_final.py) constrói a prancha, a onda e o percurso do capitão e do alvo. [balanco.py](fonte/balanco.py) interpola as poses por articulação. [correnteza.py](fonte/correnteza.py) acompanha os pulsos e calcula a trajetória das gotas. [referencias.py](fonte/referencias.py) modela os ecos, a espuma, os raios e as espirais. Os dois controles de deformação da onda se chamam Subida e Rebentação. [pistas.py](fonte/pistas.py) intercala seus pesos no clipe G do GLB. A exportação reutiliza o recortador de [frutas_12](../frutas_12/fonte/) e preserva pistas de reposição de pose para a troca de clipes no Godot.

Para reconstruir na pasta original, use `bash fonte/reproduzir.sh` seguido de uma etapa. A etapa `montar` sobrescreve os três arquivos Blender. Guarde outra cópia antes de editar à mão. Use `exportar` para o GLB animado, `retrato` para a imagem da dupla, `render` e depois `video` para o MP4 e `validar` para os testes. Para refazer a comparação, execute `python3 fonte/comparar.py caminho/versao_anterior.mp4` na pasta do pacote, com a versão anterior de mesmos tempos. Dependências usadas no projeto incluem Blender 5.2, Python 3, FFmpeg com libx264 e Noto Sans/Serif. A variável GODOT pode indicar o executável 4.6.3. Os arquivos Blender e GLB têm as texturas incorporadas.

## Conferências e limites

- [Blender](validacao/blender.txt) · reabertura das três cenas, texturas internas, apoio das botas, quatro contatos da rajada, altura dos punhos no C e no V. A medida dos punhos usa a malha sem o modificador de contorno.
- [Movimento](validacao/movimento.txt) · variação da velocidade dos punhos nos quatro quadros anteriores e nos dois posteriores a cada contato. A conferência acompanha também o pulso, as sete seções da corrente e o anel da âncora em todas as versões de Z.
- [Godot na ordem direta](validacao/godot.txt) e [inversa](validacao/godot_inverso.txt) · leitura dos três GLBs em memória, 15 clipes, 1.281 quadros por ordem. Foram comparadas as posições do peito, de uma mão e de um pé do pirata, dos dois pulsos do Stand e do leme. O maior desvio foi inferior a 0,5 mm. O teste verifica a escala de recolhimento dos efeitos nas extremidades, as três voltas do leme, os dois pesos de deformação da crista e o trajeto do alvo na Onda Final.
- O vídeo e as vistas são renders do Blender. A avaliação do Godot foi sem janela. A aparência e o desempenho durante o combate ainda precisam de avaliação na cena do jogo. O pacote usa geometria detalhada e inclui no GLB principal as malhas dos efeitos recolhidos. Para uso em tempo real, vale medir o custo dos elos e ocultar ou instanciar efeitos por técnica.
- Os binários ficam locais, fora do Git. A pasta remaster tem .gdignore. Nada aqui substitui o personagem, o combate ou o save da campanha.
