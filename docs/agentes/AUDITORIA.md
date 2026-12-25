# AUDITORIA — rodada 3 (agente-chefe, 23/12/2026, 14:20 às 14:50)

Rodadas 1 e 2 completas: `provas/auditoria_rodadas_1_2.md`. Caminhos sem prefixo: `src/historia/`. Os golpes acrescentados hoje à tarde em `golpes_de_chefe.gd` ficaram de fora.

**Cobrança no topo:** sem relatório próprio: `construtor-de-agentes`, `estudo-geral`, `narrativa-consequencias` (só entregaram o documento) e `engenheiro-de-combate` (coberto por
`relatorios/sessao-principal-reacao.md`). `testador-qa.md` continua "PARCIAL ~01:45": falta a regressão final.

**Rodado por mim:** `test_feras_gigantes`, `test_ilha_animais_raros`, `test_mero_atsu`, `test_animacao_npcs` saída 0; `test_imobilizacao` saída 1; sonda própria (`provas/chefe_prisao_ignorada_23-12.txt`).
O resto vem de log guardado ou de leitura, e está dito.

## As 7 partes da meta
| # | Parte | Classe | Evidência | Falta |
|---|---|---|---|---|
| 1 | Stand na loja | CONFIRMADA (log guardado 11:52) | `test_ocean_man` saída 0, compra pelo botão | GLB fora do git (`.gitignore:87`) |
| 2 | Paralisia por dano | CONFIRMADA para inimigo comum; chefe só 0,25 s a cada 2 s, por decisão | `test_paralisia_npcs` 0 falhas; nas 3 feras o relógio do golpe para (sonda) | D1 e D2: prisão por HABILIDADE |
| 3 | Piscada e reação | CONFIRMADA, com exceções declaradas | todo `take_damage` de NPC com vida chega à piscada; feras piscam (sonda) | exceções abaixo |
| 4 | Animação | CONFIRMADA por teste; beleza é SÓ O DONO | `test_animacao_npcs` 0 falhas às 14:42 (não estava na bateria da meta; o último era das 05:54, antes de ~40 corpos) | playtest |
| 5 | Plano de consequências | CONFIRMADA SÓ POR LEITURA | plano completo; P1 e P2 corrigidos (§2.4 itens 4 e 8) | 9 respostas do dono (§9) |
| 6 | Golpes de chefes | CONFIRMADA (existem e ferem na faixa); fidelidade depende de sites de fãs | `test_golpes_de_chefes`, `test_faixa_de_dano` saída 0 | D5 |
| 7 | Equipe | CONFIRMADA | 12 agentes novos em `.claude/agents/`, com os 6 papéis pedidos | relatórios cobrados acima |

**Fora da paralisia (de propósito):** morador da Dawn, aliado, tripulante, gaivota, caranguejo, invocados do jogador.
**Fora da piscada:** baú mímico (morre no 1º golpe) e navio pirata (`mar/perigos_do_mar.gd:41`, tem barra de chefe mas é navio). `BossActor` (arena) tem reação própria.
Lobos da alcateia, vendedores e NPCs de missão não têm vida: não apanham.

## Devoluções abertas
| # | Gravidade | Defeito | Onde | Dono |
|---|---|---|---|---|
| D1 | média | **Selvagem e besta do mar ignoram a prisão por habilidade** (`PresoNoCombo`: Mero, Soru, esgrima V, Mochi). Preso por 4 s, anda igual ao solto: selvagem 3,86 m = 3,86 m e fere igual; besta 9,99 m = 9,99 m | `captura/personagem_selvagem.gd:124-132`, `bestas_mar/besta_do_mar.gd:237-244`: não consultam `PresoNoCombo.preso` | engenheiro-de-combate |
| D2 | média | **Chefe-bicho preso segue o golpe e fere.** Medido: 3 feras, Gorila-rei e Javali-Rei (relógio anda, dano sai com `preso_ainda=true`). Harpia: igual, só por leitura. Chega neles por Mero (0,8 a 1,2 s) e esgrima V, que não filtram chefe | `bosses/gorila_rei/gorila_rei_da_ilha.gd:33` (feras herdam), `dawn/eventos/javali_rei_da_ilha.gd:18`, `bosses/harpia/harpia_da_ilha.gd:16` | engenheiro-de-combate |
| D3 | média | `test_imobilizacao` saída 1: a Doll escapa do X e do V da Mochi (4 FALHAS). Falha ANTIGA (igual em `provas/imob_SEM_REACAO.log`), mas não está em "Falhas antigas conhecidas". Causa do X: teleporte (QA); do V: não apurada | `tools/dev_tests/test_imobilizacao.gd:156,163` | engenheiro-de-combate |
| D4 | baixa | Luffy do mapa sofre, revida e morre com golpe do jogador. **Causa achada:** a proteção era evento da IA do mod, retirada em 19/12 (`ia_do_mod=null`). Vale para todo "aliado" do mapa. O teste cobra a regra velha. Decidir: imune, ou corrigir o teste | `east_blue/personagem_mine_piece.gd:827-829` só protege `invocados_do_jogador` | sessão principal, com o dono |
| D5 | baixa | Kogatana do Mihawk sem faca: não há faca no modelo nem no golpe | `east_blue/golpes_de_chefe.gd:391`, `tools/blender/mihawk_visual.py` | especialista-chefes |
| D6 | baixa | Na pausa por dano o CLIPE de feras, Gorila e Javali continua (~0,11 s medidos em 8 quadros); o gesto termina antes do vermelho. O teste só imprime "NOTA", não reprova | `combate_de_fera.gd:313`, `combate_gorila.gd:564`, `combate_javali_rei.gd:290` | engenheiro-de-combate |
| D7 | baixa | `test_feras_gigantes.gd:207` diz provar que a paralisia "segura o relógio", mas nenhuma verificação mede isso. O comportamento está certo (sonda) | `parada_ao_apanhar` | sessão principal |
| D8 | baixa | Relatório final do testador-qa, com as falhas antigas num lugar só; relatórios que faltam | topo | testador-qa e os citados |

**Pronto quando (D1 e D2):** `test_imobilizacao` cobrir selvagem, besta, Gorila, Javali, Harpia e uma fera, falhando sem a correção.

## Trabalho de hoje
| Afirmação | Classe |
|---|---|
| Ilha dos Animais Raros: 3 chefes nascem no covil, atacam, não saem; estrada e cais com chão; fora da jornada | CONFIRMADA (rodei, 0 falhas) |
| 10 golpes das feras: aviso, dano na faixa, área que não se move | CONFIRMADA (rodei, 0 falhas) |
| Co-op 203/203 | CONFIRMADA por contagem do log (203 PASS, 0 falhas, saída 0 e 0); não repeti. Mesma máquina, sem atraso |
| Desempenho §9: 134 falhas antes, 0 depois | CONFIRMADA pelo log; não repeti |
| Modelos de chefes 1949/1949, bichos 91/91, sem caixa branca | CONFIRMADA por log; `test_modelos_de_chefes` saída 0 de novo às 14:41 (outro agente) |
| 6 dos 7 bichos nunca nascem sozinhos | declarado pelo autor; não conferi |
| `preso_no_combo.gd`: "vale para QUALQUER prisão... o inimigo é INTERROMPIDO" | **FALSA** (D1, D2) |

## Devoluções anteriores
| Origem | Situação |
|---|---|
| R1/R2: selvagem, Javali e desvio ignoravam a paralisia por dano | RESOLVIDA (`test_paralisia_npcs`) |
| R2: animação com 1 falha | RESOLVIDA (rodei) |
| R2: juntas, aviso na troca de fruta (sonda de rede) | RESOLVIDA na sonda (`net_coop_host_probe.gd:148,237`), por leitura; bicho sem dobra nos dois lados só é anotado (`:145`) |
| R2: cânone conferido só por busca | RESOLVIDA em parte: páginas abertas, mas sites de fãs lidos por modelo |
| R2: aprovação do Codex sem registro | RESOLVIDA (`provas/codex_paralisia_22-12.md` existe) |
| R2: custo somado | RESOLVIDA para CPU (`provas/custo_lote2_23-12.txt`: 0,75 ms); GPU sem medida |
| R2: logs negativos perdidos | EM PARTE: há de paralisia e articulações; os demais seguem irreproduzíveis |
| R2: relatório final do QA | **ABERTA** (D8) |
| Validador D1, C1, C2, P1, P2 | RESOLVIDAS |
| Validador C3 a C7 | RESOLVIDAS: corpos, onda da Tashigi (`oficial_da_marinha.gd:252`), pausa, lápide de remoção (`espelho_de_entidades.gd:517,549`, por leitura), documento |
| Validador R1 (som) / R2 (GLB fora do git) | feita / **ABERTA**, o dono decide |

## Placar
| Agente | Situação |
|---|---|
| sessão principal | entrega de hoje confirmada; D4, D7 |
| engenheiro-de-combate | D1, D2, D3, D6 |
| especialista-chefes | D5 |
| testador-qa | D8 |
| desempenho-e-rede, animador-npc, articulador, artista, modelos-de-chefes | nada aberto além de GPU e playtest |
| estudo-geral, construtor-de-agentes, narrativa-consequencias | entrega existe, relatório não |

## Só o dono
Aparência, som e sensação; se a trava curta do chefe agrada; dificuldade das feras de nível 200; Luffy e aliados podem ou não morrer; 9 perguntas do plano; GLB do Stand no git.
