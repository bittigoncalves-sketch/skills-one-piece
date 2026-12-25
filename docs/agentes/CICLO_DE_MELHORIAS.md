# Ciclo contínuo de melhorias (pedido do dono, 22/12/2026)

> "loop infinito de melhorias no jogo tanto mecânicas quanto estéticas"; ao restarem 5% dos tokens da janela de 5 h, parar e retomar
> na recarga com a mensagem **continuar**, repetindo sempre.

**Começa só quando** as tarefas de 22/12 passarem pelo `agente-chefe` e pelo `validador-de-tarefa`. **Para** quando o dono mandar.

## Uma volta
1. **Limite:** `python3 tools/limite_de_tokens.py` (antes de cada volta e antes de lançar agente). PAUSAR (5% ou menos) → "Pausa" abaixo. SEM DADO → uma melhoria pequena por vez e avisar o dono. Também conferir a cada volta de espera: agentes gastam a mesma janela. Perto disso, não lançar agente nem começar melhoria grande.
2. **Escolher UMA melhoria** da fila, alternando mecânica e estética. Prioridade: defeito que o jogador sente > devolução da validação >
   lacuna conhecida > ideia nova. Pontuar valor para o jogador × confiança ÷ custo.
3. **Medir antes** (teste, número ou descrição verificável do defeito).
4. **Fazer**, com um agente dono do território (`EQUIPE.md`); no máximo 2 agentes ao mesmo tempo, porque o Godot é um só.
5. **Provar:** teste da mudança que falha sem ela + `test_compila`. A cada 5 melhorias: regressão ampla e `agente-chefe`.
6. **Registrar** uma linha no diário (abaixo) e atualizar a fila.

## Limites do ciclo
- Não commitar, não publicar, não apagar trabalho do dono, não mexer em `remaster/`.
- Decisão grande de jogabilidade (preço, progressão, kit de fruta, regra nova): consultar o Codex pela ponte e anotar; se mudar o rumo do jogo,
  deixar em "Para o dono" e seguir com outra.
- **Arte (regra do dono, 22/12/2026):** qualquer arte já está aprovada, sem limite de melhorias seguidas, EXCETO a aparência dos inimigos
  alterados nas últimas ~3 semanas (desde 01/12/2026). Inimigos em caixa branca não entram na exceção: podem ser refeitos à vontade.
  - Protegidos (data do `.glb` desde 01/12): todos os `pi_*` de inimigo (piratas, marinheiros, bandidos, capitães, Alvida, Arlong, Buggy e trupe,
    Cabaji, Mohji, Chew, Hatchan, Kuroobi, Morgan, Helmeppo, Doll, Gin, Higuma, Jango, Krieg, Kuro, Pearl, Buchi, Sham...), `sop_alvida_boss`,
    e os animais `dawn_animal_*` e `fauna_*`. Na dúvida, conferir antes de tocar: `git log -1 --format=%ad -- <arquivo>` e `ls -l <arquivo>`.
  - Protegido = malha, textura, cor, proporção e roupa. Golpe, IA, dano, efeito e movimento seguem livres.
  - Dobrar junta em modelo protegido foi pedido à parte pelo dono: vale, desde que em repouso o modelo fique idêntico ao de hoje.
- Sem melhoria que valha o custo na fila: dizer isso ao dono e parar. Não inventar trabalho.

## Pausa nos 5%
1. Terminar ou deixar íntegro o que está aberto; nenhum arquivo pela metade.
2. Gravar aqui: melhoria em curso, arquivos tocados, próximo passo, testes pendentes.
3. Parar os agentes em curso depois de gravarem o relatório. Agendar `continuar` com CronCreate (uma vez, `recurring: false`) no horário
   que `limite_de_tokens.py` imprime (3 min depois da recarga) e encerrar a vez.
4. Ao receber `continuar`: conferir o limite, reler este arquivo e o estado real do projeto, seguir do próximo passo.

**Como a medida funciona:** a barra de status do JJJ grava o limite em `~/dev/jjj/dados/status_claude.json` e `tools/limite_de_tokens.py` lê de lá.
O agendamento vive na sessão: só dispara com o Claude Code aberto e ocioso.

## PONTO DE PARADA (retomado em 22/12/2026 às 23:23)
As tarefas de 22/12 ainda NÃO fecharam; o ciclo não começou.
1. FEITO: dano de chefe na faixa (maior golpe do Arlong = 35,0 antes do nível; três testes passaram às 20:23).
2. Religar por SendMessage, já com o pedido completo no histórico deles: testador-qa `a12edfff49d2c1739`, animador `aec9694a9cfa459c5`,
   articulador `a98c420f5b8d1f153`, desempenho-e-rede `a66f175926b2f9911`. No máximo 2 por vez: os quatro juntos gastam a janela depressa.
3. Com os relatórios: agente-chefe (rodada 2), depois validador-de-tarefa (`docs/agentes/VALIDACAO.md`), consertos, e só então a fila abaixo.

## Fila inicial (origem: relatórios de 22/12)
| # | Tipo | Melhoria | Origem |
|---|---|---|---|
| 1 | mecânica | Golpe que prende (Jango, Mr. 3) também prender o convidado do co-op | especialista-chefes |
| 2 | mecânica | Consequências: Kaya de ponta a ponta — no código desde 23/12 com os padrões do plano; estado em `docs/PLANO_CONSEQUENCIAS.md` | narrativa |
| 3 | mecânica | Convidado do co-op ver a vila destruída | AUDITORIA |
| 4 | estética | Som do OCEAN MAN | artista-vfx-stand |
| 5 | estética | Modelos dos 14 chefes em caixa branca (Smoker, Crocodile, Mr. 1, Bon Clay...) | especialista-chefes |
| 6 | mecânica | Golpes próprios dos chefes genéricos (Water 7, Enies Lobby, Sabaody, Marineford...) | especialista-chefes |
| 7 | estética | Jogador preso por hipnose/cera com visual próprio, não o de gelo | especialista-chefes |

## Para o dono

## Diário
| Data | Melhoria | Antes → depois | Prova | Falta |
|---|---|---|---|---|
| 23/12 | Ilha dos Animais Raros (o dono mandou começar 10:43): terreno, mata e URSO-TIGRE com 4 golpes; base por tabela para as próximas feras (`src/historia/bosses/feras/`) | com TIGRE-ELEFANTE e TARTARUGA-VACA: `test_feras_gigantes`, `test_ilha_animais_raros`, `test_gorila_rei`, `test_mapa_anexos` 0 falhas; montar 422 ms, +15,1 MB (+19,1 com jogador e 3 chefes) | `provas/fera_*_prancha.png` | co-op, playtest |
| 23/12 | Custo dos corpos novos (80 NPCs): vida+juntas 0,75 ms (teto 1); quadro andando 10,1 → 12,9 ms | 2 rodadas alternadas | `provas/custo_lote2_23-12.txt` | GPU não medida |
| 23/12 | Raros lotes A, B e C: 23 personagens, lista em `relatorios/modelos-de-chefes.md` | `test_modelos_de_chefes` 1697/1697 (relato do agente) | `provas/raros_lote_{a,b,c}_prancha.png` | Jinbe não nasce solto (regra `red_line`) |
| 23/12 | Bando do Ruivo completo: Lime Juice, Hongo, Gab, Bonk Punch, Monster e Building Snake com corpo próprio (pranchas olhadas) | `test_sem_caixa_branca` TUDO OK; `test_modelos_de_chefes` 1081/1081 (rodado por mim 10:34) | `provas/{lime_juice,hongo,gab,bonk_punch,monster,building_snake}_prancha.png` | co-op, custo, playtest |
| 23/12 | 39 golpes próprios para 15 personagens: bando do Ruivo, Mihawk, Law, Ace, Brook e Fullbody | `test_golpes_de_chefes` (2660), faixa de dano e raid passam (relato do agente); `test_modelos_de_chefes` pede o patch das linhas "sem golpes próprios" | `relatorios/especialista-chefes.md` §000 | playtest |
| 23/12 | Shanks sem o braço esquerdo (decisão do dono), manga vazia com nó; capa não corta mais a coxa nas poses da prancha | `test_modelos_de_chefes` 949/949, cena do Ruivo e articulações passam (relato do agente, prancha olhada) | `provas/shanks_prancha.png` | o dono ver |
| 23/12 | Luffy, Yosaku, Johnny, Fullbody, Mihawk (2 versões), Law (3), Ace, Franky e Brook com corpo próprio | `test_modelos_de_chefes` 947/947, articulações e ilhas passam (relato do agente, pranchas olhadas); co-op e custo NÃO VERIFICADOS | `provas/{quatro_do_mapa,raros_lote_1}_prancha.png` | o dono ver |
| 23/12 | Smoker 2 anos, Crocodile Cross Guild, Bellamy do Novo Mundo, Jango da Marinha e Waporu usam os golpes do personagem | golpes e faixa de dano passam | `test_golpes_de_chefes` | – |
| 23/12 | Shanks, Benn Beckman, Lucky Roux, Yasopp e Sabo criança com corpo próprio; bando virado para a roda e Sabo dentro do barco nas cenas de Dawn | `test_cena_do_ruivo` (novo), `test_barco_sabo`, `test_dawn_blocos_2_3`, `test_modelos_de_chefes` 571/571 passam (relato do agente, pranchas olhadas) | `provas/{shanks,benn_beckman,lucky_roux,yasopp,sabo_crianca}_prancha.png` | o dono ver a cena |
| 23/12 | 16 macacos saqueadores da 2ª ilha (3 roupas) e Girl Icecream com corpo próprio | `test_modelos_de_chefes` 571/571; ilha, floresta, marcadores, raid e Loguetown passam (relato do agente, pranchas olhadas); FPS com os 16 NÃO VERIFICADO | `provas/{macaco_saqueador,girl_icecream}_prancha.png` | o dono ver |
| 23/12 | Richie: pata acompanha a velocidade e golpes com gesto de preparo | a 1,8 m/s recua 1,71; a 3,6, 3,42; `test_modelo_do_richie` 21/21 | `test_modelo_do_richie` | – |
| 23/12 | Os 12 chefes iguais no convidado | `corpos` 0 falhas nos 2 processos | `provas/coop_12_chefes_23-12.txt` | – |
| 23/12 | 7 versões de personagem usam o corpo que já existia (Mr. 1 solto, Waporu, Bellamy do Novo Mundo, Jango da Marinha, Smoker 2 anos, Crocodile Cross Guild, Alvida da raid 2) | fichas em caixa branca 73 → 66 | `test_sem_caixa_branca` (novo censo) | o dono ver |
| 23/12 | Chefes novos provados no co-op e no custo | `corpos` 0 falhas com Crocodile, Mr. 3, Richie e Dorry; vida+juntas de 80 NPCs 0,79 ms (teto 1) com 6 chefes novos na lista; GPU NÃO VERIFICADA | `provas/coop_chefes_novos_23-12.txt`, `provas/custo_chefes_novos_23-12.txt` | – |
| 23/12 | Richie com modelo próprio (leão): 12 de 12 fora da caixa branca | `test_modelo_do_richie` 16/16; golpes, arco de Orange Town e desafio do Buggy passam (relato do agente) | `provas/richie_prancha.png` | o dono ver |
| 23/12 | Mr. 3, Wapol, Dorry e Brogy com modelo próprio (11 de 12); gigante anda no ritmo do passo | `test_modelos_de_chefes` 297/297; articulações, golpes, Little Garden e Drum passam (relato do agente, pranchas olhadas) | `provas/{mr_3,wapol,dorry,brogy}_prancha.png` | o dono ver |
| 23/12 | Bellamy, Mr. 5 e Mr. 9 com modelo próprio | `test_modelos_de_chefes` 171/171; articulações, golpes e arcos de Jaya, Whiskey Peak e Cabo Gêmeo passam (relato do agente, pranchas olhadas) | `provas/{bellamy,mr_5,mr_9}_prancha.png` | o dono ver |
| 23/12 | Crocodile, Mr. 1 e Bon Clay com modelo próprio | `test_modelos_de_chefes` 101/101; golpes, articulações e arco de Alabasta passam (relato do agente, pranchas olhadas) | `provas/{crocodile,mr_1,bon_clay}_prancha.png` | o dono ver |
| 23/12 | Clipe `speed_attack_sword` partia o corpo ao meio: fora dos 7 golpes que o usavam (Mr. 1, Cabaji, Kuro 2, Hatchan, Ryuma 2) | antes/depois na imagem; dano, aviso e área iguais | `provas/clipe_quebrado_antes_depois.png` | o dono ver |
| 23/12 | Convidado sai no meio da partida sem encher o log de erros (`_atravessar_jogadores`, `jogador_local`) | erros de motor 15/6 → 1/1 (o do encerramento); `ocean` 0 falhas | `run_net_coop_reacao.sh ocean` | – |
| 23/12 | Convidado vê o corpo de NPC, morador, selvagem, boneco e besta do mar; laser do mosquete; onda da Tashigi; pausa do vermelho | `chefe`, `reacao`, `ocean`, `corpos`: 0 falhas nos 2 processos; 80 corpos: 4,5 ms de CPU (cápsulas 1,1), pior travada ao nascer 210 → 54 ms; GPU NÃO VERIFICADA | `provas/coop_volta3_23-12.txt`, `provas/coop_custo_misto_parcial.txt` | – |
| 23/12 | Smoker com modelo próprio (piloto dos 12) | `test_repouso_de_todos` 142 modelos 0 falhas; modelos, golpes, articulações, reação e arco de Loguetown passam | `provas/smoker_prancha.png` | o dono ver |
| 23/12 | Desafio do Buggy no cais voltou a ter cobertura (só o teste mudou) | teste travava (125) → 53 verificações, 0 falhas | `test_desafio_buggy_no_mapa` | – |
| 23/12 | Som do OCEAN MAN (20 WAVs sintetizados, 7 técnicas) | mudo → som no quadro do contato, 8 vozes no máximo | `test_ocean_man` 125/125 (98/124 sem); rede ocean 0 falhas; `provas/ocean_man_som.txt` | o dono ouvir |

## Ponto de parada — 23/12/2026 11:50 (tokens em 9 %; retomar às 14:24)
- **Ilha dos Animais Raros PRONTA para playtest:** 3 chefes; `test_feras_gigantes`, `test_ilha_animais_raros`, `test_gorila_rei`, `test_streaming_de_ilhas`, `test_npcs_do_cais`, `test_mapa_anexos` 0 falhas; co-op 203/203 (`provas/coop_feras_gigantes_23-12.txt`, `SOP_LOTE=2 ... feras`). Falta: playtest, FPS com GPU, Gaimon no baú (sem modelo). Próximo: lote 3 de `docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md`.
- **Fera nova = 4 passos:** função em `tools/blender/feras_raras.py` → `registrar_feras.gd` → entrada em `golpes_de_fera.gd` → área no gerador da ilha (depois `decorar_ilhas.gd -- --so=<ilha>`).
- **Falhas antigas conhecidas:** convés do navio da Alvida (`test_ilhas_mine_piece`), Baratie sem gente solta (`test_spawn_natural_mine_piece`), 11 scripts em `test_compila`, `test_eventos_dawn` (1), `test_harpia_investida` (2), `test_harpia_voo` (1).
- **Convidado ainda não vê:** gesto de ataque das feras, pedra do Gorila-rei, bala do canhão do Buggy, preparo de água da besta do mar.
- **Raros D e E entregues** (`AINDA_FALTAM` vazia; relato do agente: `test_bichos_soltos` 91/91, `test_modelos_de_chefes` 1949/1949). 6 dos 7 bichos nunca nascem (pedem deserto, neve ou água): as ilhas de deserto e tundra do plano são o lugar deles. `shanks_knightsof_god` tem os dois braços (flashback); o dono foi avisado.
- **Depois:** agente-chefe e validador-de-tarefa sobre a meta de 22/12; prova pronta em `provas/bateria_meta_23-12.txt`.

## Ponto de parada — 23/12/2026 02:45 (tokens; a META de 22/12 ainda NÃO terminou, o ciclo não começou)
Feito nesta janela: juntas (141/141 modelos idênticos em repouso), piscada/tranco/clipes no convidado do co-op (5/5), cena da Alvida e tripulação
sem caixa branca, perfil do aliado capturado, relatório do QA (nenhuma regressão da entrega) e as propostas A–G de `relatorios/desempenho-e-rede.md`
APLICADAS no jogo às 02:43 (OCEAN MAN no convidado, aviso preso, guardião, prisão de chefe, bicho walk/run, vila destruída).
Bateria rodando sozinha, resultado em `.cache_testes/bateria_0245.txt` (termina com FIM).
Falta, nesta ordem:
1. Ler a bateria; consertar o que falhar. Repetir `run_net_coop_reacao.sh ocean|chefe|vila|reacao` no jogo real (as provas de A–G são da cópia do agente).
2. Custo JUNTO com 80 NPCs: `tools/dev_tests/medir_custo_npcs.*` (agente parado antes de entregar; soma separada deu 842–1007 µs, teto 1 ms). V e G do OCEAN MAN.
3. agente-chefe rodada 2 → validador-de-tarefa → consertar reprovações → relatório final ao dono.
Abertos: Doll escapa da imobilização pelo teleporte (antigo; decisão do dono); papagaio fora da altura (antigo); GPU e aparência em tela: playtest.
- O agente de rede disse ter terminado o custo com 80 NPCs antes de parar (saída NÃO revisada): procurar a tabela em `relatorios/desempenho-e-rede.md` ou nos logs antes de medir de novo.

### Ponto atual (23/12 04:55)
Auditoria rodada 2 e validação feitas. Em aberto: resultado de D1 (`test_paralisia_npcs`, `test_oficiais`) e C1/C2 com o especialista-chefes (`a8adc8a474ea4201e`).
Depois: relatório final ao dono e a fila. Entram na fila: modelo próprio dos chefes em caixa branca; `test_desafio_buggy_no_mapa` (espera teleporte retirado em 17/12);
som do OCEAN MAN; `FxUtil.flash_dano` (35 us por corpo); convidado quase imortal (calibração, decisão do dono).

### Ponto atual (23/12 05:25)
- D1 corrigido e provado (`provas/oficiais_pausam_23-12.txt`). C1/C2 entregues pelo especialista (7 chefes, 23 golpes; convidado vê nome, projétil e impacto).
- **Em curso (sessão principal):** convidado via CÁPSULA para todo inimigo nascido em jogo. `espelho_de_entidades.gd`: `_descrever` manda `pers|id|visual|nome|marcas|vida`,
  `_fantoche_de_personagem`, clipe por marcador, `_aviso_cancelado`, lote por bytes. Peça do mapa leva a meta `peca_do_mapa`. Prova: `run_net_coop_reacao.sh corpos|chefe|reacao`.
- Depois: validador relê D1, C1/C2 e este conserto; relatório final; fila.
- Limite conhecido: a pausa do chefe não pausa o enchimento do vermelho no convidado (até 0,25 s de diferença).

## CICLO INICIADO — 23/12/2026 05:35 (a meta de 22/12 terminou: validação rodada 2 sem reprovação)
### Fila atual (substitui a inicial onde repetir)
1. EM CURSO (mecânica, desempenho-e-rede): convidado ainda vê cápsula em `PersonagemSelvagem`, `MoradorDaDawn`, `NpcDaIlha`, `BonecoDeDuelo`, `BestaDoMar` (C3); laser do mosquete,
   onda da Tashigi (C4), pausa do vermelho (C5), fantasma por pacote atrasado (C6); atualizar `docs/COMO_TESTAR_COOP.md` (C7).
2. FEITO: som do OCEAN MAN.
3. EM CURSO: modelo do Smoker (piloto dos 12 em caixa branca; método em `docs/MODELOS_DE_CHEFES.md`). Depois os outros 11 e os 7 capitães de arco.
4. Pico em golpe de área: `FxUtil.flash_dano` 35 us por corpo (R3). BAIXA: só pesa com ~60 atingidos no MESMO quadro.
5. FEITO: `test_desafio_buggy_no_mapa` nas regras de hoje (sem teleporte, copos só com E).
6. DISPENSADO: `henry`, `mako` e `boneco_de_treino_voxel` (A1) não aparecem em `src/`; articular só se entrarem no jogo.
7. Itens da fila inicial ainda abertos.
### Para o dono decidir
Convidado quase imortal no co-op (vida 2048, dano ~5); Doll escapa do `PresoNoCombo` por teleporte; as 9 perguntas da §9 de `PLANO_CONSEQUENCIAS.md`; levar o GLB do OCEAN MAN (20,6 MB) ao git; commit.

## PAUSADO PELO DONO — 23/12/2026 06:18 (mensagem "pausar"; sem `continuar` agendado: só retomar quando o dono mandar)
Agentes parados no meio; o que entregaram NÃO foi revisado. `test_compila` depois da parada: só os 11 scripts antigos.
- **Smoker** (`aa55318829c0db4ff`): modelo ligado no jogo (`pi_smoker_ref.glb`, `tools/blender/{smoker_visual,chefe_voxel,prancha_de_chefe}.py`, `arma_guardada.gd`, `docs/MODELOS_DE_CHEFES.md`).
  Passaram: `test_modelos_de_chefes`, `test_golpes_de_chefes`, `test_articulacoes`, `test_loguetown_arco`. FALTA: `test_repouso_de_todos`, piscada e relatório final.
- **Co-op C3–C7** (`ac820a97ab5474487`): `fantoches_do_coop.gd`, `espelho_de_entidades.gd` e ganchos em NPC, selvagem, besta, atirador, oficial, executor. Rede `corpos`: 0 falhas (`provas/coop_corpos_volta1.txt`).
  FALTA: `chefe`, `reacao` e `ocean` de novo no jogo atual; fechar o custo do convidado (parcial em `provas/coop_custo_misto_parcial.txt`); terminar `docs/COMO_TESTAR_COOP.md`; relatório; revisão do código.
- **Ao retomar:** limite de tokens → revisar os dois diffs → testes que faltam → próximo chefe da fila (Crocodile).

**RETOMADO 23/12 06:42** (mensagem `continuar`): as pendências dos dois itens acima foram fechadas (Diário). Em curso: Crocodile, Mr. 1, Bon Clay.
Os 12 chefes têm modelo. **Próximo (depois da recarga, `continuar` às 09:24):** Richie sem gesto de preparo e com pata escorregando; `test_expressoes_do_buggy` abre `mp_buggy_corpo.png`, que não existe; co-op e custo por quadro com os 12 modelos; `mp_bellamy_new_world` e os 7 capitães de arco sem corpo próprio; agente-chefe e validador na 4ª tarefa; então o resto da fila.
**PONTO DE PARADA 23/12 08:15 (tokens):** 12 chefes ligados; repouso e reação conferidos por mim com os 12. Nenhum agente rodando. `continuar` agendado para 09:24.
Rede 08:15 com os 12 no jogo: `corpos` e `chefe` 0 falhas, mas nenhum dos dois usa os corpos novos: FALTA pôr 3 deles (Crocodile, Dorry, Richie) no caso `corpos`.
Custo NÃO medido: `medir_custo_npcs.sh` exige `<rodadas> <saida.txt>` e a lista do .gd não tem os novos: acrescentar. `chefe`: 14 erros de motor no convidado a mais que o normal (ver log/repetir).
08:22: as duas pendências acima (corpos novos na rede e custo) FEITAS. Os 14 erros do convidado eram pacotes chegando antes de a cena carregar. Retomar pelos 7 capitães, Bellamy do Novo Mundo e Richie.

**RETOMADO 23/12 09:24.** CORREÇÃO: os "7 capitães de arco" NÃO estavam em caixa branca: usam o corpo de capitão pirata (protegido). Item RETIRADO; dar rosto a eles é a decisão já listada para o dono.
O censo `test_sem_caixa_branca` achou o que faltava de verdade: Shanks e bando + Sabo (cenas de Dawn e raid; agente `af23b0c7eac40d320` em curso), Girl Icecream (raid de Loguetown), macacos, e ~45 personagens raros que nascem soltos na Grand Line/Novo Mundo.
FILA DA 4ª TAREFA (09:40): (a) Shanks, Benn, Lucky Roux, Yasopp, Sabo, depois o resto do bando (agente `af23b0c7eac40d320`); (b) 16 macacos saqueadores da 2ª ilha + Girl Icecream (agente `a00ebdeabaa554ce0`);
(c) Luffy, Yosaku, Johnny, Fullbody (peças do mapa); (d) raros soltos da Grand Line/Novo Mundo em lotes; (e) agente-chefe e validador.
`test_expressoes_do_buggy`: a arte antiga (`mp_buggy_corpo.png`) saiu com o mod; `ExpressoesDoBuggy` não tem efeito no `pi_buggy_ref`. Aposentar o teste ou refazer expressões na malha nova.
`test_uniformes_faccoes` falha desde a retirada do mod (19/12): cobra roupa em `mp_marine`/`mp_pirate*`, que não existem mais. Aposentar.
DECISÃO DO DONO (23/12 10:12): Shanks SEM um dos braços (o esquerdo), na cena de Dawn e na raid. FEITO.
Bando do Ruivo sem golpes próprios em `golpes_de_chefe.gd` (raid): próxima tarefa do especialista-chefes.
EM CURSO 10:16: `af23b0c7eac40d320` (Shanks sem o braço esquerdo + resto do bando) e especialista-chefes (golpes do Ruivo, Mihawk, Law, Ace, Brook...). DEPOIS: mais raros em lote (agente `a00ebdeabaa554ce0`).
`test_east_blue_personagens`: falha "aliado Luffy não sofre o golpe do jogador" (220 → 218). Essa imunidade vinha da `IaDoMod`, desligada em 19/12; conferir com o testador-qa se o aliado deve voltar a ser imune.

## TAREFA PEDIDA PELO DONO — 23/12/2026 10:16 (fazer DEPOIS das atuais: 4ª tarefa e validação)
> "as ilhas que não possuem boses no caso as secundárias para o qual as bússolas geralmente não apontam no east BLUE colocar animais gigantes de one piece como boses uma diferente das outras, as ilhas podem ser ilhas normais, montanhosas, de pedra, árvores gigantes, desertos, desertos congelados, tundras, mini ilhas, giga ilhas e por aí vai"
- Um chefe por ilha: animal GIGANTE de One Piece, nenhum repetido.
- As ilhas variam entre si: normal, montanhosa, de pedra, árvores gigantes, deserto, deserto congelado, tundra, mini ilha, giga ilha e outras.
- Só ilhas SECUNDÁRIAS do East Blue: sem chefe e sem bússola apontando. As da história não mudam.
- Antes de construir: estudo-geral lista os animais gigantes da obra com fonte; escolher ilha × bioma × animal; medir custo de memória e FPS (o mapa completo já usa ~3,5 GB). Aparência de `dawn_animal_*` e `fauna_*` protegida: criar modelos novos.
- Fora da `JORNADA` no East Blue hoje (`ilhas.gd:68-103`): Ilha do East Blue, Acampamento Pirata, Acampamento Bandido, Vila Shimotsuki. São 4; os biomas pedidos exigem ILHAS NOVAS. Falta conferir quais das 4 já têm chefe.
### Chefes definidos pelo dono (23/12 10:16)
| Chefe | Ilha | Luta |
|---|---|---|
| Híbrido tigre-elefante | Ilha dos Animais Raros | presas, tromba e pisão em área |
| Híbrido urso-tigre | Ilha dos Animais Raros | agarrões, mordidas e modo furioso |
| Tartaruga-vaca gigante | Ilha dos Animais Raros | chefe tanque, com casco e investida |

DECISÃO DO DONO (23/12 10:17): os animais das DEMAIS ilhas são escolha nossa, entre os da obra ("pode ir selecionando da obra"). Não perguntar; cada um com fonte citada, sem repetir.
Primeiro passo quando houver vaga (máx. 2 agentes): estudo-geral monta a tabela animal × bioma × ilha × golpes, com fonte.

Leitura adotada (não confirmada pelo dono): os três na MESMA ilha nova, cada um no seu território, sem lutar juntos; as outras ilhas secundárias recebem outros animais. A alternativa é um por ilha.
Nome da ilha: de memória, é a do Gaimon, entre Orange Town e a Vila Syrup; conferir em fonte antes de posicionar no mapa e de dar nível.
Todo golpe com aviso vermelho (mín. 0,6 s), dano de chefe 25–35, corpo articulado (patas, tromba, mandíbula, cauda), paralisia de chefe.
EM CURSO 10:36: estudo-geral (docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md). DEPOIS: co-op e custo dos corpos novos; raros soltos restantes; agente-chefe; validador.
Plano das ilhas ACEITO (10:45): `docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md` (3 ilhas existentes + 9 novas, 14 chefes; começa pela Ilha dos Animais Raros com o urso-tigre). Ainda sem construir.
Co-op dos 18 corpos novos: 0 falhas (`provas/coop_lote2_23-12.txt`). EM CURSO: raros em lotes A/B/C (`ad0e81dd26864bb70`); desempenho-e-rede (aviso vermelho do Gorila-rei, Javali-Rei, Buggy e oficial no convidado); custo do lote 2.

### Parada de 23/12 18:35 (tokens em 6%)
Retomar pelo último "Ponto de retomada" de `docs/PEDIDO_23_12_LISTA_2.md`. Nenhum teste nem agente rodando.
- Na pausa roda `bat15` (testes das partes da meta: paralisia, piscada, animação, consequências, Stand); ler antes de chamar o `validador-de-tarefa`.
- PAUSADO 18:50 (5%). `bat15` terminou: resultado em `docs/agentes/bat15_meta_23_12.txt`; ler e separar falha nova de antiga.

### 24/12/2026, 01:00
- Testes antigos relidos e verdes: mero_atsu, harpia_investida, modelos_de_chefes, animais, comportamento_bestas_mar, eventos_dawn, captura_ampla, desafio_buggy_no_mapa. `test_harpia_voo` se declara PULADO (chefe desligada).
- Defeitos reais corrigidos: gaivotas do Baratie dentro d'água, serpente do rio na tabela-fonte, Estouro da Fazenda, dano das bestas do mar (bolha da serpente 51,2 → 24,8 medido), golpe do jogador em aliado do mapa.
- Co-op corpos, chefe, reacao, feras: 0 falhas nos dois lados.
- EM CURSO: `validador-de-tarefa`, rodada 3 (consequências fase 1 e ressalvas). Depois: corrigir o que ele achar; então lote 3 das ilhas de animais gigantes.

### 24/12/2026, 01:35
- Rodada 3 REPROVOU a crise da Kaya (E1–E8). Corrigido: faixa própria de aviso, pausa no menu, nível da ilha, cena só na ilha e depois da tela de morte, avisos e ilha ocupada no co-op, loja que fecha, botão com o nome da missão que falta. Jato das bestas do mar 2,0× → 1,4× da bolha (~35, conta).
- Verde: kaya_no_mapa, regras, syrup_arco, cenas_de_missao, missao_perdida, missoes_por_ilha, bestas do mar; co-op kaya antes/durante (antes da correção da tela de morte). test_compila: os 11 antigos.
- EM CURSO: `validador-de-tarefa`, rodada 4. Depois: lote 3 das ilhas de animais gigantes.
- 01:50: rodada 4 APROVADA (falta playtest). N1–N4 corrigidos e testados (mapa e co-op `kaya durante` 0 falhas); N5 (relógio some com mochila/loja aberta e o tempo corre) é decisão do dono.
- EM CURSO: lote 3 das feras (komainu em Shimotsuki, besouro-hércules no Acampamento Pirata, Leão Gordo no Acampamento Bandido).

### 24/12/2026, 03:25
- Lote 3 das feras: `tools/blender/feras_lote3.py`, `golpes_de_fera.gd`, `registrar_feras.gd`, `areas_de_animais.json`. Mapa: só 3 peças novas, nenhuma antiga mudou.
- Verde: feras_gigantes, feras_ilhas_antigas, avisos_de_tecnica, golpes_de_chefes, gorila_rei, prisao_de_criaturas, bichos_soltos, articulacoes, zona_de_combate. Fotos em `art_src/validation/feras_lote3/`.
- `test_spawn_natural_mine_piece` falha no Baratie (0 nascidos); ontem também saiu com erro. Covil mais perto a 767 m: não é do lote 3. Causa não investigada.
- 03:50: urso-tigre explicado (chefe só ataca quem está dentro do covil; o teste punha o jogador fora). `test_ilha_animais_raros` 4 rodadas seguidas sem falha.
- Co-op `feras` (`SOP_LOTE=2`, seis feras): 0 falhas nos dois lados. Barra de chefe limitada a 200 m; barras_de_chefes, rotina_oceano_bestas e feras_ilhas_antigas verdes.
- 05:10: rodada 5 REPROVOU (F1 vermelho do salto flutuando; F2 corrida parando em degrau). Corrigidos e medidos com as sondas dele: vermelho a 0,06 m; 4 paradas em 64, todas em barranco de 3,5 m ou mais. F3 (dano do salto atravessa parede): corrigir ANTES de pôr fera com `salta` perto de construção. F4 (Komachiyo pequeno segue nascendo solto): decisão do dono.
- EM CURSO: lote 4, começando pela mini ilha do pássaro gigante; nada escrito ainda.
- 24/12 05:10, pedido novo do dono ANOTADO: oito Stands em `docs/PEDIDO_24_12_LISTA_5.md`. Não começou; vem depois das ilhas de animais.
- Pássaro gigante: modelo e clipes em `tools/blender/feras_lote4.py` (GLB gerado); faltam ficha, golpes, ninho, ilha e testes.
- 24/12 05:30: ILHA DO NINHO pronta (gerador, ficha, golpes, ninho, decoração, `test_ilha_ninho` e `test_feras_gigantes` verdes antes da troca do solo; fotos em `art_src/validation/feras_lote4/`).
  EM CURSO: regressões + co-op das sete feras em segundo plano. Depois: repetir `test_ilha_ninho` (solo da arena e ninho mudaram), trocar SOLO_TERRA por SOLO_ESTRADA nos três covis da Ilha dos Animais Raros
  (SOLO_TERRA sai verde, com capim sobre o vermelho), validar e seguir para o tricerátops (ilha de pedra).
- 24/12 06:00: ILHA DO CÂNION pronta (tricerátops, `elos` = investidas emendadas); `test_ilha_canion`, `test_ilha_ninho`, `test_feras_gigantes` (8 feras) verdes; covis dos Animais Raros com solo limpo.
  Co-op das feras agora em lotes (`SOP_FERAS=ids`): o convidado tem 400 s. EM CURSO: regressões e co-op em segundo plano; depois validador (rodada 6, lotes 3 e 4) e lote 5 (frio: White Walkie, Lapahn).
- 24/12 06:20: LOTE 4 FECHADO. `test_ilha_canion` cobre a parede (leste 13,3 m e norte 14,4 m dos 17,2; tonto, sem emendar); regressões verdes; co-op das 8 feras em dois lotes, 0 falhas nos dois lados. Validador na rodada 6 (lotes 3 e 4). PRÓXIMO: lote 5 (frio).
- 24/12 06:45: LOTE 5 (frio) começado enquanto o validador examina 3 e 4. Prontos: `tools/blender/feras_lote5.py` (GLBs e pranchas do White Walkie e do Lapahn; `separar_planos` e `assentar` em `feras_raras.py`), `pecas_de_gelo.py` (3 GLBs),
  geradores `gerar_ilha_tundra.gd` e `gerar_ilha_congelada.gd` ESCRITOS E NÃO RODADOS. FALTA, só depois do parecer: registrar feras e gelo, golpes na TABELA, `ilhas.gd`, `ESTILOS`, gerar/decorar, `test_ilha_*`, contagens (+2: 26 píeres, 34 ilhas), fotos, co-op.
- 24/12 07:50: validador APROVOU lotes 3 e 4 (rodada 6). G1 (gesto fora do compasso ao apanhar), G2 (emendar contra morto), G3 (testes cegos) e a pendência F3 (dano do salto atravessa parede) corrigidos no cérebro das feras.
  LOTE 5 no jogo: Tundra (650,850) e Deserto Congelado (0,1200), White Walkie e Lapahn; 26 píeres, 34 ilhas; `decorar_ilhas` ganhou "livres"; fotos em `art_src/validation/feras_lote5/`. EM CURSO: regressões e co-op das 10 feras.
- 24/12 08:15: dono anotou a LISTA 6 (`docs/PEDIDO_24_12_LISTA_6.md`: áreas vermelhas estilo Attack Telegraph; imagens ainda não encontradas). Co-op das 10 feras: 0 falhas do jogo (1 da distância do teste, ajustada). FALTA repetir: `test_feras_gigantes` inteiro, `test_prisao_de_criaturas`, co-op do Lapahn. Depois lote 6.
- 24/12 08:20: as duas imagens da LISTA 6 chegaram e estão descritas nela. ORDEM: lotes 6 e 7 das ilhas → LISTA 5 (Stands) → LISTA 6. Coluna protege do salto: provado em komainu, leão e Lapahn.
- 24/12 08:20: LOTE 5 fechado do nosso lado (10 feras: `test_feras_gigantes` 0 falhas, prisão 0; ver co-op do Lapahn na linha seguinte); falta validador e playtest.
  LOTE 6 em curso: `tools/blender/feras_lote6.py`, `pecas_quentes.py`, `gerar_ilha_arvores.gd` (1300,1000), `gerar_ilha_deserto.gd` (4850,700), forma XIS (6) em `aviso_vermelho.gd` + espelho. 28 píeres, 36 ilhas. Anexo antes do lote: scratchpad `anexo_antes6.json`. FALTA: ver fotos em `art_src/validation/feras_lote6/`, testes das ilhas, regressões, co-op `louva_a_deus,escorpiao`.
- 24/12 08:55: LOTE 6 testado (12 feras em 597 s, 0 falhas; ilhas 0; co-op `louva_a_deus,escorpiao` 0/0). Escorpião enterrado passa por baixo das pessoas (`_atravessar` em `combate_de_fera.gd`).
  Dono autorizou MAIS DE UM teste por vez com ele fora do PC: `SOP_PISTA=2` abre a 2ª fila (espera 5,5 GB livres; nunca o mesmo teste nas duas).
  LOTE 7 no mapa: `feras_lote7.py`, `gerar_ilha_montanha.gd` (4250,900; 320 m), `gerar_ilha_gigante.gd` (1100,-950; 640 m); luta das duas 0 falhas. FALTA: fotos em `art_src/validation/feras_lote7/`, `test_ilha_montanha/gigante/arvores`, custo da giga x ilha de 512 m, regressões (30 píeres, 38 ilhas), co-op, validador nos lotes 5-7.
- 24/12 09:14: o dono pausou e às 09:15 mandou continuar. A sessão anterior caiu às ~09:00 com testes no meio.
  LOTE 7: a luta do dragão e do tiranossauro passou (0 falhas). Depois disso a montanha e o vulcão ganharam degraus de rocha e a selva foi adensada: o mapa foi regerado, mas NÃO retestado.
  RETOMAR: 1) refazer e olhar as fotos (`SOP_ILHA=montanha|gigante`, `captura_ilhas_grandes`, pasta `art_src/validation/feras_lote7/`); 2) `test_ilha_montanha`, `test_ilha_gigante`, `test_ilha_arvores` e regressões (30 píeres, 38 ilhas, spawn natural com o Baratie corrigido, prisão, articulações, golpes de chefes, gorila-rei, compila); 3) co-op `SOP_LOTE=2 SOP_FERAS=dragao_milenar,tiranossauro` e a Harpia (vento/tornado); 4) custo da giga x ilha de 512 m; 5) validador nos lotes 5-7; 6) plano, memória e skill da fera; depois LISTA 5 (8 Stands) e LISTA 6.
- 24/12 10:20: LISTA 5, lotes A e B no jogo (Magician's Red, Silver Chariot, Star Platinum, Emperor, Sex Pistols, Aerosmith) com os pacotes baixados do dono (tabela em `docs/PEDIDO_24_12_LISTA_5.md`).
  `test_golpes_proprios` dos seis verde; co-op 0 falhas em cinco; Magician's Red com 1 aberta: clique do ANFITRIÃO não fere, o anfitrião anda 19 m sozinho (repetiu 2x, causa desconhecida). Emperor mudou depois do co-op (imã da bala): repetir.
  Peças novas: `stand_objeto.gd` (Stand sem corpo; `posto()`), `tecnica_de_arma.gd` (`Salto`, `trajeto`), `rasto()` e `explodir()` em `tecnica_de_stand.gd`. `test_animais` verde; `test_compila` = os 11 antigos.
  `test_frutas_no_inventario` com 3 falhas, sem registro anterior para comparar. PRÓXIMO: essas duas pendências, depois lote C (Cream 1711, White Album 1721).
- 24/12 11:00: LISTA 5 COMPLETA no jogo (lote C: Cream e White Album; `docs/frutas/STANDS_LISTA_5.md`). `test_golpes_proprios` com 8 Stands: 0 falhas; co-op dos dois novos, `reacao` e `feras`: 0 falhas.
  DEFEITO DE CO-OP corrigido: dois jogadores no mesmo ponto subiam sem parar (era a falha do M1 do Magician's Red). `ModoHistoria._atravessar_companheiros`: no modo história os jogadores não se bloqueiam mais.
  Recargas do Aerosmith tinham os números da Bomu Bomu (1701-1707): agora 1811-1817; Cream 1821, White Album 1831; livres a partir de 1841.
  `test_frutas_no_inventario` consertado (23/23; o teste não compilava). `test_npcs_e_lojas`: 12 divergências do exportador antigo de modelos de NPC, sem relação com os Stands: atualizar ou aposentar.
  PRÓXIMO: LISTA 6 (Attack Telegraph).
- 24/12 12:20: LISTA 6 no jogo (áreas de ataque com cor por dano; 14 feras, chefes, Gorila-rei e co-op com 0 falhas). LISTA 7: 15 links resolvidos e efeitos em 11 Stands (`efeitos_prontos.gd`).
  FIM DO GOAL por ordem do dono (11:07): commit e push de tudo e parar. O ciclo de melhorias está ENCERRADO; não retomar sem pedido novo.
