# Revisão independente dos personagens de teste

20/12/2026, horário de Salvador. Conferência da v5 salva às 17h57, com prévias das 17h58. O [registro de versões](verificacao/arquivos.sha256) identifica os arquivos lidos. Modelos, scripts de construção e relatório de Claude foram preservados.

**Parecer — os dois testes ainda precisam de correção.** O principal problema reproduzível é o contato com o patamar durante a recuperação do salto. Na v5 também há diferenças de volume que a pintura disfarça de frente.

## 1. O que o relatório cobre

O [relatório das 16h21](../shells_town/RELATORIO_SALTO.md) reconhece que o trabalho está incompleto e que a colisão com o cenário ficou sem teste. A abertura identifica a v4, a tabela da seção 3 ainda chama a v3 de atual e a seção 5 resume a [crítica da v4](../shells_town/previas/v4/critica_r3.md). A v5 foi salva depois. Consulte também as [escolhas da v5](../shells_town/previas/v5/ESCOLHAS.md).

Há dois riscos ao reproduzir a v5. A primeira linha do [gerador](../shells_town/fonte/salto_pirata_v5.py) ainda diz versão 4 e o comando do [preparo](../shells_town/fonte/v5/preparar.py) aponta para v3. O par correspondente ao arquivo analisado é `fonte/v5/preparar.py` e `fonte/salto_pirata_v5.py`. A revisão abriu os arquivos prontos sem executar esses geradores.

### Conferência da crítica publicada às 18h01

A [quarta rodada de crítica](../shells_town/previas/v5/critica_r4.md) já avalia a v5. Concordo com o resultado dos três critérios. A pose na câmera final é reconhecível. A fidelidade às folhas e a ausência de defeitos no salto ainda não passam. Há duas ressalvas importantes.

1. A afirmação de que a v5 não teve regressão é ampla demais. O apoio da bota esquerda piorou de forma mensurável. A composição pode funcionar mesmo quando esse erro fica oculto pelo ângulo. Entre os quadros 176 e 196 da amostra do crítico falta o 183, onde a outra bota mais atravessa o patamar.
2. A crítica classifica 250 e 285 como livres de defeitos e também aponta falhas de ombro e peitoral de 214 a 285. É preciso distinguir o que aparece na câmera inteira do que exige ampliação e indicar os quadros exatos. Parte das provas citadas fica em diretório temporário. Convém preservar os recortes com a revisão antes de remover os temporários.

## 2. Contato depois do salto

Medi todos os quadros inteiros a partir do impacto no quadro 130, a 30 fps. Foram 111 quadros do personagem-base e 156 de cada uma das versões v4 e v5, totalizando 423 observações com dois pés por quadro. Distância negativa indica penetração e positiva indica folga em relação ao patamar.

| Cena | Região e intervalo | Medida relevante |
|---|---|---|
| Base | Base sola, quadros 209–226 | Mais de 1 cm abaixo do piso. Mínimo de −40,470 cm no 217 |
| Base | Base sola.001, quadros 208–226 | Mínimo de −17,085 cm no 218. Ambas terminam em −0,149 cm no 240 |
| Pirata v4 e v5 | bota_d, quadros 182–185 | Mínimo de −15,781 cm no 183. Termina em 0,000 cm |
| Pirata v4 | bota_e, quadro 285 | +0,104 cm |
| Pirata v5 | bota_e, quadros 185–285 | Acima de 5 cm nos 101 quadros. Mantém +10,229 cm do 198 ao 285 |

A v5 piorou o apoio esquerdo na pose de dois pés sugerida pela arte. A pequena depressão programada para amortecer o impacto no quadro 134 é uma decisão separada. A [montagem da base](../shells_town/previas/salto_personagem.png) salta o quadro 217 e a [montagem da v5](../shells_town/previas/v5/quadros.png) passa de 168 para 196. Ambas escondem os pontos de maior penetração.

**Diagnóstico provável.** O [script da base](../shells_town/fonte/salto_personagem.py) passa da pose baixa no 204 à postura ereta no 228. Os testes no fim do script não percorrem essa transição. Na v5, as funções `mais_baixo` e `altura` usam uma única altura para o corpo, interpolada entre poses. Apoiar a bota mais baixa deixa a outra livre. No quadro 183 o corpo também está entre duas poses calculadas.

**Primeira correção recomendada.** Marcar em que trechos cada pé precisa estar fixo. Ajustar tornozelo, joelho e quadril por perna, preservar a inclinação do tronco e conferir os quadros intermediários. Abaixar a raiz inteira na pose final enterraria a bota direita. Repetir a medição e assistir de perfil, incluindo 180–198 no pirata e 204–228 na base.

## 3. Fidelidade à referência

### Personagem-base de cinco vistas

A [comparação](../teste_skill_cc0/comparacao__full.png) usa cinco recortes da [mesma folha](../teste_skill_cc0/referencias/folha_original.png), com rotações desiguais. O segundo recorte é quase frontal e o quinto ainda mostra parte da frente. Não são cinco câmeras ortográficas calibradas.

A camisa, a calça e a massa do cabelo conservam a leitura geral. O nariz quase desaparece de frente e forma uma cunha muito marcada de perfil. A orelha arredondada e a silhueta dos dedos diferem do desenho. O autor construiu seções de largura e profundidade variáveis e peças faciais separadas. Há 48 objetos de malha e 14 controles vazios animados na coleção da base. Para a próxima prova, alinhar o ângulo de cada vista antes de retocar nariz, orelha e mãos.

### Pirata e guardião v5

- Na [pose final](../shells_town/previas/v5/comparacao_pose.png) o indicador aponta em diagonal, o punho do guardião sobe e a aura deixa o peito visível. No quadro 61 os braços estão recolhidos. A postura ainda é mais frontal, a diagonal da perna é menor e as abas do casaco abrem menos. A ilustração vertical e o render horizontal dificultam comparar distâncias diretamente.
- Nas [quatro vistas do pirata](../shells_town/previas/v5/comparacao_pirata.png), há uma faixa triangular clara na aba de perfil. A calça perdeu as manchas e também as dobras. No [rosto em três quartos](../shells_town/previas/v5/rosto_3q.png), há uma mudança brusca da pintura para a lateral lisa junto à costeleta. O nariz se projeta como uma ponta isolada. A mão que aponta tem dedos grossos para o gesto.
- Nas [quatro vistas do guardião](../shells_town/previas/v5/comparacao_stand.png), voltaram detalhes pintados dos braços. Timão, âncoras e mangueira têm volume. A lateral do capacete termina em um plano horizontal e a passagem do joelho à canela forma um degrau. A [prova cinza](../shells_town/previas/v5/cinza.png) revela quanto do relevo do peitoral e do rosto depende da textura. O [script de prévias](../shells_town/fonte/v5/previas_v5.py) oculta elementos para essa vista. Ausências nessa imagem isolada não comprovam peças faltantes.
- Priorizar o perfil do capacete, a continuidade da perna, os planos do rosto e a junção do chapéu. Repetir a comparação em cinza e com material, na mesma câmera e sem efeitos na primeira passagem.

## 4. Geometria e custo

| Coleções | Faces antes dos modificadores | Triângulos avaliados pelo revisor |
|---|---:|---:|
| [Base no 217](verificacao/cc0.json) | 10.091 | 40.444 |
| [Pirata v5 no 285](verificacao/pirata.json) | 12.613 | 42.512 |
| [Guardião v5 no 285](verificacao/guardiao.json) | 20.933 | 62.472 |

A estimativa de 650 mil faces do relatório confere para as duas coleções da **v3** somadas, com 653.076 faces. Na v4 são 33.082 e na v5 são 33.546. A coleção de aura e onomatopeias cresceu de 28.991 para 405.542 faces, quase metade das 812.155 faces da cena v5. Sete ondas respondem por 405.531 dessas faces. Medir o custo das ondas separadamente antes de simplificar personagens. A contagem sozinha não mede desempenho.

Simplify estava desligado nas cenas examinadas. O revisor não sinalizou caixas prováveis nas três coleções da tabela. As 68 arestas abertas do pirata ficam no cabelo (44) e no fundo da aba (24). Conferir se são superfícies intencionais antes de fechá-las. A armadura de deformação do pirata é usada no casaco. O corpo articula peças por controles separados.

## 5. Reprodução e limites

Na pasta `remaster/construction`, execute com Blender 5.2 e um destino CSV novo.

```bash
(cd ../shells_town && sha256sum -c ../construction/verificacao/arquivos.sha256)
blender -b --factory-startup --disable-autoexec --python-exit-code 1 --python verificacao/contato.py --python-expr 'import os,sys; sys.stdout.flush(); os._exit(0)' -- ../shells_town contato-novo.csv
diff -u verificacao/contato.csv contato-novo.csv
```

A expressão final encerra somente o processo em segundo plano após o fechamento do CSV. Neste ambiente, o áudio travou durante a saída normal do Blender. A repetição com a expressão terminou com sucesso e produziu o mesmo CSV. Não execute essa expressão em uma sessão interativa.

O [script de contato](verificacao/contato.py) mede a altura do vértice inferior de cada sola ou bota em coordenadas globais e lança um raio vertical contra o maciço do patamar 00 nesse ponto. Adota 1 unidade = 1 m. A [tabela completa](verificacao/contato.csv) exclui contorno gráfico e entulho. Ela não avalia a planta inteira dos pés, todas as colisões, subquadros ou possíveis apoios em pedras. A avaliação visual usou prévias estáticas. Reprodução em tempo real, desempenho e integração no Godot permanecem sem validação.
