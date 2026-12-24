# Construction • guia de modelagem 3D para Claude Code

**Resultado esperado** — um arquivo Blender que possa ser aberto, examinado de perto, modificado e usado no contexto solicitado. O objeto deve continuar reconhecível em cinza, de outro ângulo e sem os efeitos de apresentação.

| Vista de três quartos | Vista superior |
|---|---|
| ![Jarro com alça e parede canelada](../assets/tres_quartos__full.png) | ![Cavidade, bordo e bico do jarro](../assets/topo__full.png) |

O exemplo é uma peça de cerâmica criada no Blender pelo [script do jarro](../scripts/jarro.py). A vista superior revela a espessura do bordo, a curva do bico e a profundidade que a vista lateral esconde. Escolha provas que revelem problemas equivalentes no seu objeto.

## 1. Como pedir e delimitar o trabalho

Use `/construction` seguido do que deseja criar ou corrigir. Especifique onde salvar, quais referências usar, o que precisa se mover em separado e o que já foi aprovado. Os exemplos abaixo são pedidos independentes.

```text
/construction Reconstrua a luminária das duas fotos em luminaria.blend. Altura 48 cm. Quero o braço articulado, a cúpula oca e a base em peças editáveis. Compare acesa e apagada.

/construction Refaça o arco da ponte do arquivo que enviei. Preserve fundações e largura. Mostre a vista por baixo e o encontro da pedra com a margem. Salve uma nova versão.

/construction Faça um mercado costeiro com telhas curvas e madeira envelhecida. Quero módulos separados e uma montagem .blend. Compare a leitura da rua e da câmera aérea.
```

Se a tarefa só pede abrir o Blender, converter um GLB sem alterar a forma, criar uma imagem ou programar uma mecânica, use o fluxo correspondente. Para revisão sem autorização de edição, apresente o diagnóstico e preserve o arquivo. Se a pessoa pedir explicitamente um protótipo, entregue e rotule a blocagem conforme pedido.

### O que muda enquanto a skill está em uso

Veja [configuração e escopo no Claude Code](CLAUDE_CODE.md) para consultar as opções oficiais. A skill herda o modelo e o esforço da sessão.

| Situação | Conduta |
|---|---|
| Histórico de voxel, low poly, Minecraft ou Blockbench | Confira o briefing atual. Use essas restrições se forem pertinentes ao resultado ou ao formato exigido. O simples fato de o objeto ser destinado a um jogo não estabelece o estilo. |
| Prazo curto presumido ou recomendação genérica de economia | Reduza repetições, reaproveite medições e organize o trabalho por partes. Mantenha as vistas, os detalhes necessários e as correções. Se o usuário estabeleceu prazo ou escopo, respeite-o. |
| **Simplify** ativo | Verifique se esconde subdivisão, detalhe ou textura. Em fonte nova e na prova de autoria, desligue a simplificação da cena. Preserve o original em revisões de arquivos existentes. Verifique também os níveis individuais dos modificadores na viewport e no render. |
| Redução local de referências | Use o [preparador de referência](../scripts/referencia.py). Ele cria cópia idêntica, em diretório temporário privado, com o sufixo `__full` aceito pelo hook local. Apenas essa leitura usa a exceção. |
| Restrição técnica confirmada | Preserve a fonte de alta qualidade. Prepare uma variante que cumpra o orçamento, registre a medição e compare as duas na câmera final. |
| Fim da modelagem | Encerre as instruções específicas da tarefa. Nenhuma alteração persistente de modelo, esforço, permissões, compactação, contexto, hooks ou preferências globais é necessária. |

O único ajuste automático de cena feito pelo revisor acontece em memória em um processo separado. A escolha de evitar atalhos geométricos é uma instrução de trabalho. A skill não reconfigura o funcionamento interno do modelo de linguagem.

## 2. Leitura visual e reconstrução

**Antes de desenhar**, liste as fontes realmente disponíveis. Dê a cada imagem uma função. Exemplos úteis são frente para simetria e alturas, perfil para profundidade e curvatura, três quartos para sobreposições, detalhe para encaixes e materiais. Se houver vistas contraditórias, dê prioridade à orientação explícita do usuário e à vista em que a característica aparece menos distorcida. Anote o conflito.

1. Encontre a horizontal, o chão, o eixo principal, a direção da câmera e os possíveis pontos de fuga. Identifique lentes abertas e oclusões. Perspectiva exagerada pode fazer uma base parecer maior.
2. Trace mentalmente o contorno externo e os espaços negativos. Em um banco, por exemplo, compare o vão sob o assento, a inclinação dos pés e o perfil do encosto. Em um personagem, observe o espaço entre braço e tronco e o apoio dos pés.
3. Escolha uma medida confiável e normalize as demais. Se a largura frontal de 800 px representa 2 m e um vão mede 240 px **no mesmo plano**, a largura estimada é 0,60 m. Em planos diferentes, reconstrua primeiro a câmera ou use outra vista. Sem escala conhecida, declare uma unidade de trabalho e preserve as proporções.
4. Identifique os cortes onde a forma muda. Registre largura, profundidade, centro e orientação em cada corte. Em uma embarcação, use as seções da quilha ao convés e do centro às extremidades. Copiar um único corte ao longo de todo o casco produz um tubo.
5. Separe estrutura, peças montadas e acabamento. Pergunte o que sustenta, atravessa, gira ou encaixa. Marque o que fica escondido. Faça os fundos coerentes com o uso e registre o que foi inferido.
6. Abra a referência inteira e depois os detalhes decisivos. A cópia integral evita a redução pelo hook que reconhece o sufixo. O visualizador ainda pode limitar a exibição. Para microdetalhes, examine regiões em resolução nativa. Preserve o original.

Ficha curta de trabalho para deixar junto ao gerador ou ao relatório do projeto, quando útil.

| Pergunta | Exemplo preenchido |
|---|---|
| Qual forma precisa sobreviver à miniatura? | Corpo bojudo, garganta estreita e bico assimétrico. |
| Que relação veio da referência? | A alça sai do pescoço e retorna no ombro. |
| Qual hipótese precisa de conferência? | A espessura interna não aparece. Adotei uma parede contínua e conferi em corte. |
| Qual vista pode mostrar o erro? | O topo denuncia bico pintado e cavidade rasa. |
| O que precisa ficar editável? | Alça, perfil do corpo e materiais. |

## 3. Escolha da técnica

Escolha a técnica pela seção e pelo comportamento da forma. Uma quina reta pode ser correta. A pergunta é se o contorno, a espessura, as aberturas e a união entre peças foram resolvidos.

| Forma observada | Construção sugerida | Falha a procurar |
|---|---|---|
| Sino, garrafa, coluna, aro | Desenhe o perfil do eixo à borda, gire em torno do eixo e feche o interior. Controle o raio em cada mudança de curvatura. | Gargalo cilíndrico genérico, tampa sem espessura, polos duplicados. |
| Barco, sapato, focinho, tronco | Una anéis de seções diferentes. Desloque e gire os centros. Faça coincidir a primeira aresta de cada anel. | Torção, ponta pinçada, volume simétrico onde a referência é irregular. |
| Cabo, ornamento, trança, tubo | Curva Bézier ou seção varrida sobre uma trajetória. Ajuste alças, raio local, torção e terminação. | Dobras bruscas, seção constante indevida, ponta flutuante. |
| Chapa, tecido, folha de metal | Modele a superfície média, controle as dobras e acrescente espessura real. Confira as duas faces. | Interseção nas dobras, escala desigual e borda sem retorno. |
| Carcaça, dobradiça, máquina | Separe partes funcionais. Construa recortes, rebaixos, assentos, parafusos e folgas. Use Boolean e Bevel em ordem adequada à operação. | Fendas pintadas onde deveria haver passagem, arredondamento igual em todas as peças. |
| Corpo, rosto, criatura | Trabalhe massas anatômicas, planos, articulações e assimetrias. Esculpa onde a transição exigir. Retopologize para deformação se houver movimento. | Corpo inflado por subdivisão, articulação sem volume, ausência de pálpebra ou mandíbula. |
| Cidade, edifício, ruína | Parta da topografia e das circulações. Modele fachadas, paredes de retorno, beirais, vãos, soleiras e encontros com o chão. | Escadas sem chegada, janela colada, repetição de uma fachada em todas as direções. |
| Árvore, pedra, terreno | Trabalhe afilamento, direção de crescimento, fraturas, curvas de nível e assimetria por grupos. | Copas idênticas, raízes suspensas, ruído regular em toda a superfície. |

### Da blocagem à peça acabada

**Primeira passagem.** Compare massas grandes com material neutro. Acerte eixos e proporções antes de adicionar detalhes. Salve uma versão de trabalho se isso proteger uma etapa importante.

**Segunda passagem.** Modele o que altera o contorno ao girar. Abra a passagem sob um arco, dê espessura à borda, afine a ponta e faça o plano lateral acompanhar a mudança de seção. Para objetos ocos, examine o interior. Se a solução se resume a empilhar prismas e esconder a junção, refaça o trecho estrutural.

**Terceira passagem.** Construa encaixes e transições. Meça folgas e profundidades. Em uma alça, as extremidades devem se apoiar no corpo e o vão deve permitir o uso. Em pilares, verifique o apoio em toda a base. Um detalhe de contato costuma comunicar melhor a construção do que dezenas de parafusos aleatórios.

**Quarta passagem.** Teste os materiais com iluminação neutra e com luz rasante. Varie rugosidade, resposta metálica, direção das fibras e acabamento de borda pela natureza do material. Compare os reflexos atravessando curvas. Inspecione as sombras de contato. O efeito deve funcionar sem depender de oclusão exagerada, fundo dramático ou profundidade de campo.

### Casos que exigem tratamento especial

- **Voxel pedido explicitamente.** Preserve o passo da grade e a linguagem em blocos. Escalone arcos, recorte vãos e desenhe transições de cor por plano. Avalie a leitura lateral e a silhueta. Não arredonde o que precisa ser ortogonal.
- **Objeto naturalmente retangular.** Um baú pede espessura de tampa, dobradiças, fecho, cantoneiras, folga e apoio. Preserve faces planas quando são estruturais. Um chanfro uniforme em um cubo não produz uma tampa funcional.
- **Arma ou ferramenta.** Separe empunhadura, guarda, lâmina, ferragens e bainha conforme o uso. Perfis de lâmina precisam de espinha, bisel e afilamento coerentes. Teste mãos, pivô e direção da ponta quando existir rig. Preserve nomes, ações e ossos do jogo.
- **Peça com rig.** Teste repouso e poses extremas. Confira deformação das juntas, volumes preservados, costuras das roupas e interseções. Uma prova estática não valida o movimento.
- **Cena modular.** Termine uma peça representativa e teste o encaixe com a vizinha antes de multiplicar. Use dados compartilhados para repetições e cópias independentes para variantes. Separe água, névoa, luz e fundo quando não fizerem parte do asset.
- **Impressão 3D.** A aparência não prova que o sólido fecha. Confirme unidades, tolerâncias, parede mínima, orientação, normais e volumes internos com os critérios de fabricação fornecidos. O exemplo de jarro é visual.

## 4. Técnicas aplicadas no Blender

### Geometria, modificadores e normais

- Para anéis de N vértices, ligue o par i e (i+1) módulo N aos correspondentes do anel seguinte. Mantenha o sentido das faces. Feche a seção com uma tampa ou continue pelo interior. Evite anéis de raio zero com N vértices coincidentes.
- Para decidir quantos segmentos uma curva pede, meça a aparência na câmera real. Em um círculo regular de raio projetado R pixels e N lados, o desvio no meio da aresta é `R × (1 − cos(π/N))`. Use o erro aparente tolerado pelo estilo e reavalie em aproximação. Essa fórmula não substitui o teste de silhueta.
- Em superfícies de subdivisão, coloque laços de suporte onde a transição precisa apertar. Remova polos de zonas de flexão e reflexos contínuos. Corrija a distribuição dos vértices antes de elevar a subdivisão.
- Ajuste a largura dos chanfros à escala da peça e ao desgaste. Diferencie arestas estruturais de molduras pequenas. Se o objeto tiver escala não uniforme, teste uma cópia com escala normalizada. Aplicar transformações às cegas pode quebrar rig, instâncias e animações.
- Em recortes, procure faces internas, lâminas finas, coplanaridade e sombras quebradas. Para um objeto editável, preserve cortadores e modificadores nomeados em coleção própria. Confirme que o arquivo reabre sem perder dependências.
- Verifique direção das normais e continuidade do sombreado. Uma superfície suave pode esconder um contorno serrilhado em uma vista e revelá-lo na seguinte. A silhueta precisa de geometria suficiente.

### Materiais, UV e detalhe

- Use geometria para contorno, espessura e sombras projetadas. Use relevo ou normais para variações finas e cor para pigmento. Um furo passante precisa mostrar o outro lado se a câmera puder vê-lo.
- Em peças pintadas, compare uma grade UV nas regiões planas, curvas e ocultas. Corrija alongamento, densidade inconsistente e costuras visíveis. Documente sobreposições intencionais. Em material procedural ou de vértice, confira se o destino preserva os atributos necessários.
- Posicione desgaste onde há contato e sujeira onde ela se acumula. Respeite a direção das fibras da madeira, a continuidade dos veios e as diferenças de reflexão entre esmalte, metal e tecido. Evite uma textura uniforme de ruído sobre tudo.
- Se houver exportação, abra a derivação no destino. Materiais procedurais, curvas, modificadores e instâncias podem exigir conversão ou mapas assados. Preserve a fonte editável. Registre origem e direitos dos recursos externos efetivamente usados.

## 5. Exemplos de construção

### Jarro com bico e alça

O [exemplo executável](../scripts/jarro.py) descreve um perfil radial em centímetros e converte as coordenadas para metros. A parede parte do pé, sobe pelo exterior, passa pelo bordo, retorna pela cavidade e fecha acima do fundo. O corpo é uma malha com subdivisão editável. A alça mantém uma curva Bézier com raio variável. A própria posição de cada anel muda para construir o bico.

1. Edite os valores de raio e altura de `perfil`. Compare o ombro com o pescoço sem materiais.
2. Varie a concentração angular do bico na função exponencial. A mudança deve ser local e continuar na parede interna. Examine o topo.
3. O relevo tem 20 caneluras com intensidade que desaparece no alto e embaixo. Mude a frequência e verifique a resolução angular antes de avaliar o reflexo.
4. Ajuste a curva da alça e confira as duas inserções. As tampas de uma curva convertida para inspeção podem aparecer como ilhas separadas. Verifique antes de soldar. Conserve a curva de autoria.
5. Observe os filetes com luz rasante e depois desligue os materiais para validar o perfil. A decoração pode destacar uma curva existente, mas não corrige uma seção errada.

### Shells Town como estudo de arquitetura

Uma vista frontal orientou o contorno da ilha e a hierarquia das torres. Uma vista oblíqua mostrou a extensão dos beirais e das passarelas. Os fundos foram inferidos. O perfil das torres usou um raio variável com a altura, `r(z) = topo + (base − topo) × (1 − z/h)^1,53`. O mesmo raio posicionou alvenaria, janelas e varandas. A potência pertence a esse modelo.

As escadas foram encaixadas pelas cotas dos patamares. A primeira vista superior e o teste de apoio revelaram elementos sem sustentação suficiente. O contorno da plataforma superior foi corrigido sob seis bastiões. O caso ensina a construir relações compartilhadas entre terreno, escadas e edifícios e a testar as extremidades da base além do centro. Neste projeto, veja `remaster/shells_town/PROCESSO.md` e `remaster/shells_town/INVENTARIO.md` se estiverem presentes. Os demais projetos não dependem desses arquivos.

## 6. Reabrir, medir e renderizar

Use o Blender em segundo plano para manter a sessão de trabalho intacta. Os comandos abaixo partem da instalação pessoal no Linux. Cada revisão grava em uma pasta nova. Para usar outro arquivo, substitua o caminho do jarro pelo caminho do modelo salvo. Os scripts de revisão não salvam o arquivo aberto.

```bash
skill="$HOME/.claude/skills/construction"
ensaio=$(mktemp -d)
blender -b --factory-startup --python-exit-code 1 --python "$skill/scripts/jarro.py" -- "$ensaio/jarro.blend"
blender -b --factory-startup --disable-autoexec "$ensaio/jarro.blend" --python-exit-code 1 --python "$skill/scripts/revisar.py" -- "$ensaio/forma" --vistas frente perfil tres_quartos --neutro
blender -b --factory-startup --disable-autoexec "$ensaio/jarro.blend" --python-exit-code 1 --python "$skill/scripts/revisar.py" -- "$ensaio/material" --vistas tres_quartos topo costas --lado 1600 --amostras 16
```

O [revisor](../scripts/revisar.py) usa o grafo avaliado do quadro atual. Desliga Simplify nessa execução, examina ilhas, faces, arestas, atributos, transformações, modificadores e imagens externas do tipo FILE. Gera `revisao.json` e, se pedidas, vistas ortográficas em PNG. Use `--quadro 20` para outro instante, `--colecao "Nome"` para focar uma parte e `--vistas baixo` para conferir apoios. Sem `--vistas`, só há relatório. Uma cena sem superfícies avaliáveis gera erro.

**O que ler no relatório**

| Campo | Como interpretar |
|---|---|
| `simplificar_original` | Indica o estado da cena ao abrir. Se estiver ativo, compare com a versão de autoria e verifique a intenção. |
| `caixas_provaveis` e `ilhas_com_faces` | O teste procura componentes de oito vértices com seis quadriláteros ou doze triângulos e três direções ortogonais de normais. É um indício, inclusive para caixas giradas. Examine o modelo e decida quais partes precisam mudar. |
| `arestas_abertas`, `arestas_mais_de_duas_faces`, `faces_area_zero` | Localize a peça e inspecione a região. Tecidos, superfícies intencionalmente abertas e tampas de curvas podem gerar avisos legítimos. Corrija os defeitos reais antes da entrega. |
| `determinante` | Próximo de zero sugere escala colapsada. Valor negativo sugere espelhamento. Confira normais e a exportação. |
| `triangulos` e `dimensoes_estimadas` | Indicadores da geometria avaliada. A caixa transformada pode superestimar medidas de peças giradas. Meça pontos exatos quando houver tolerância de encaixe. |
| `avisos`, `erros` e `provas` | Leia os alertas, corrija erros e abra as vistas solicitadas. Confira se o arquivo esperado corresponde ao que foi analisado. |

**Limites.** A análise geométrica usa a avaliação de viewport, que pode diferir da avaliação de render. Instâncias procedurais, volumes, partículas, arquivos com drivers Python, materiais especiais, câmeras vinculadas a marcadores e cenas com várias camadas exigem conferência própria. O processo desativa execução automática de scripts do arquivo nos comandos de inspeção. Não habilite código desconhecido para recuperar uma dependência. O modo de coleção pode omitir instâncias ou incluir objetos auxiliares. Confira o enquadramento. O estúdio de prova substitui luz e fundo em memória e pode mudar a aparência de vidro, emissão e metal. Confira também a iluminação de destino quando ela fizer parte do pedido.

O detector de caixas não reconhece todas as formas retangulares e não calcula uma nota de qualidade. Uma caixa chanfrada pode escapar ao detector e continuar parecendo uma caixa. Uma boa torre pode conter centenas de elementos retos. Compare o contorno, as transições e os encaixes, inclusive nas vistas sem material.

### Comparar versões sem esconder diferenças

Para arte assimétrica, confira os dois perfis. O revisor olha da direção −Y na frente e +X no perfil. Ajuste a orientação da cópia de prova se a frente tiver outro eixo. A câmera é ortográfica. Uma folha desenhada em perspectiva ainda exige verificar o ângulo e a lente da referência.

1. Defina a versão anterior que funcionou melhor por região. Compare a mesma peça em repouso e na pose solicitada. Mantenha transformação global, orientação, quadro, resolução e material de inspeção iguais.
2. Na primeira passagem use `--vistas frente perfil perfil_oposto tres_quartos tres_quartos_oposto costas --neutro`. Para excluir efeitos nomeados use, por exemplo, `--excluir-prefixo "Aura" --excluir-prefixo "Faísca"`. Documente cada exclusão e reative os efeitos na câmera final.
3. Na segunda passagem repita as opções e indique `--enquadramento "/caminho/primeira/revisao.json"`. O revisor reutiliza centro, distância e escala por vista. Se faltar uma câmera, gere a primeira passagem novamente. Se aparecer aviso de corte, confira os limites e use como base uma vista que comporte ambas as versões.
4. Abra os renders. Confirme que a região foi capturada e nenhuma animação reintroduziu objetos alheios. Um recorte vazio ou fora do alvo deixa aquela prova pendente. Se a melhoria da frente piorou o perfil, preserve as partes boas e corrija só o trecho afetado.

**Personagens.** Na vista neutra, marque testa, raiz do nariz, ponta, lábios, queixo e orelha. Confira o contorno e as transições de plano em três quartos. Se a ponta parecer uma peça solta, integre a ponte às faces vizinhas. Agrupe o cabelo pelo fluxo da raiz até as pontas. Verifique o vão entre dedos, a pega e as dobras dos punhos na pose. Em armaduras, confira a linha quadril–joelho–tornozelo de ambos os lados. Gire as juntas para distinguir um encaixe funcional de uma placa que apenas oculta o vão. Preserve simplificações intencionais da referência.

### Medir contato com uma superfície

Use [apoios.py](../scripts/apoios.py) em malhas separadas, como duas botas, os pés de uma cadeira ou as bases de uma estrutura. Escolha o piso pelo nome exato. O exemplo supõe dois pés plantados do quadro 198 ao 285 e tolerância de 1 cm. Ajuste à escala e à intenção da cena. Para uma peça estática, use o mesmo quadro no início e no fim.

```bash
skill="$HOME/.claude/skills/construction"
blender -b --factory-startup --disable-autoexec "/caminho/modelo.blend" --python-exit-code 1 --python "$skill/scripts/apoios.py" -- "/caminho/apoio-01" --piso "Patamar" --pecas "Bota D" "Bota E" --quadros 198 285 --tolerancia-cm 1 --exigir
```

- O script usa a malha avaliada no quadro, incluindo modificadores. `--base-rigida` usa os vértices originais da peça com sua transformação animada. Reserve essa opção para peças rígidas com contorno visual que deva ser desconsiderado. Registre o modo e repita sempre no mesmo modo.
- A cada quadro inteiro, lança raios verticais na direção −Z contra a face superior do piso nas posições XY dos vértices. O menor valor em centímetros indica a maior penetração, se negativo, ou a menor folga, se positivo. Sem sistema de unidades, assume 1 m por unidade. O piso precisa ter uma única altura de apoio por posição.
- Consulte `apoios.json` para os piores quadros e os intervalos contínuos. Consulte `apoios.csv` para o valor, o índice do vértice extremo e quantos vértices ficaram fora do piso. Com `--exigir`, folga, penetração além da tolerância ou ausência total de piso geram falha após gravar os resultados. Projeção parcial pede inspeção mesmo quando há contato.
- Separe intervalos por pé. Em corrida, a fase aérea é esperada. Analise o percurso inteiro sem `--exigir` se não conhecer as fases. Depois teste os trechos de apoio com a opção ligada. Verifique a entrada, a saída e os extremos apontados. Ajuste tornozelo, joelho e quadril por perna. Deslocar todo o personagem para corrigir um pé pode enterrar o outro.
- Um ponto em contato não comprova estabilidade da sola, atrito, ausência de deslizamento ou colisão completa. Verifique bordas, rotação e deslocamento lateral na câmera de perfil. Para uma malha corporal única, isole a região de interesse em uma cópia de prova. Para degraus sobrepostos, separe as superfícies. Para tecido, dedos ou empunhaduras, use testes locais de distância e deformação adequados à junta.

## 7. Como decidir se está pronto

| Prova | Procurar | Se falhar |
|---|---|---|
| Silhueta em tamanho de uso | Marcos reconhecíveis, proporção, vazios, hierarquia | Alterar a distribuição das massas e refazer a vista. |
| Perfil, topo, fundo ou corte | Profundidade, cavidades, espessura, apoio | Corrigir a seção que causou o defeito. |
| Luz rasante e argila | Pinças no sombreado, quinas sem controle, reflexo quebrado | Rever topologia, normais e raio local. |
| Material em escala | Densidade, repetição, costuras e rugosidade | Corrigir UV, escala dos mapas ou material. |
| Movimento ou encaixe, se aplicável | Colisões, folga, pivôs e deformação | Conferir os quadros entre poses e repetir após a correção. |
| Reabertura | Fonte editável, recursos resolvidos, cena correta | Reparar caminhos, empacotar recursos autorizados ou declarar a pendência. |

Se o conjunto for grande, aprove primeiro um exemplar de cada família visual. Compare a montagem de longe e os objetos principais de perto. A cada correção, mantenha a mesma câmera ou documente a mudança para que a comparação tenha significado. Encerre quando os requisitos observáveis estiverem atendidos. Se um teste ficou pendente, informe o que foi testado e o que ainda falta.

### Exemplos de decisão

- “Faça uma ânfora grega com duas alças.” Verifique o pé, a transição do ombro, a borda, o espaço interno e as duas inserções de cada alça. Aplique a skill.
- “Abra a última versão no Blender.” Abra o arquivo. Preserve a geometria e as configurações. Não inicie uma reconstrução.
- “Quero uma caixa de ferramentas de aço.” A forma geral pode ser retangular. Aplique a skill ao corpo dobrado, às dobras, ao vão da tampa, à alça, às travas e ao desgaste.
- “Faça esta torre em voxel.” Respeite a grade solicitada. A qualidade será julgada pela graduação da silhueta, pelo ritmo das aberturas e pelo encaixe dos módulos.

### Uso e documentação

A habilidade pessoal usa a estrutura de [skills do Claude Code](https://code.claude.com/docs/en/skills). A leitura da malha avaliada segue a [API de avaliação de cena do Blender](https://docs.blender.org/api/current/bpy.types.Depsgraph.html). Os scripts foram exercitados no Blender 5.2.0 LTS em Linux. As versões de destino podem requerer adaptações.
