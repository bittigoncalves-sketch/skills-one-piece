# AUDITORIA — rodada 1 (agente-chefe, 22/12/2026)

Método: só leitura (grep, sed, leitura de GLB em Python). **O Godot não foi rodado** (há fila). Portanto "CONFIRMADA" quer dizer
"o código ou o arquivo mostra isso agora", não "reproduzido em jogo". A árvore está sendo editada em paralelo: as linhas valem para este instante.
Caminhos sem prefixo: `src/historia/`.

## Veredito geral
- A frase "ReacaoDeGolpe ligado em TODAS as classes de NPC com take_damage" é **FALSA** como está.
- `docs/PLANO_CONSEQUENCIAS.md`: os achados principais se sustentam (convidado sem vila destruída; `FALHOU` trava cadeia), com uma ressalva e alguns erros menores.
- `CONHECIMENTO.md`: afirmações de código amostradas quase todas conferem. **Todo o CÂNONE é ESPECULAÇÃO** até ter fonte.

## (c) Sessão principal — `src/combat/reacao_de_golpe.gd`

Comandos: `grep -rn "func take_damage" src`; `grep -rn "ReacaoDeGolpe\.\|RecepcaoDeDano\." src`; leitura de cada corpo de `take_damage`.

| Afirmação | Classe | Evidência |
|---|---|---|
| Ligado em todas as classes de NPC com `take_damage` | FALSA | lista abaixo |

**Escaparam (não passam por `ReacaoDeGolpe`):**
| Classe | Onde | Situação |
|---|---|---|
| `BossActor` | `src/bosses/BossActor.gd:108` | usa `RecepcaoDeDano` e flash próprio (`:88`); só usa `e_chefe` dentro de `ReacaoDeGolpe` |
| `NavioPirata` (ficha com `chefe`) | `mar/perigos_do_mar.gd:41` | sem piscada/tranco/paralisia (é um navio; decidir se conta) |
| `McCorpoDoMod` | `src/minecraft/mc_corpo_do_mod.gd:77` | nada; conferir se ainda nasce em jogo |
| `BauMimico` | `resgate_bau/bau_mimico.gd:216` | nada; cai em um golpe |
| `TrainingDummy` / `AutoDummy` | `src/entities/TrainingDummy.gd:136-137` | parcial: chama `flash_dano` e `paralisar_por_dano` direto, sem `ao_ferir`/tranco |

Fora da conta (objetos, não NPCs): `barco.gd`, `conves_do_navio.gd`, `pata_nikyu.gd`, `tornado_moku.gd`, `entulho_ope.gd`, `municao_mine_piece.gd`.

**Passam por `ao_ferir` sem paralisia** (6º argumento `false`): morador da Dawn (`:226`), aliado da tripulação (`:202`), tripulante (`:249`), gaivota (`:455`), caranguejo (`:300`). Se o pedido é "todo NPC paralisa", falta; se é só inimigo, declarar a exceção.

**Recebem a paralisia mas a ignoram** (FALSA para "paralisado não age"):
1. `captura/personagem_selvagem.gd:112-175`: `_physics_process` não consulta `paralisado`; anda e golpeia.
2. Javali-Rei: `dawn/eventos/javali_rei_da_ilha.gd:14-20` chama `combate.atualizar` sem o portão que gorila (`:33`) e harpia (`:16`) têm; `combate_javali_rei.gd` também não consulta.
3. `east_blue/desvio_de_chefe.gd:41`: o teleporte de chefe checa preso/congelado, não `paralisado` (chefe paralisado 0,25 s ainda pode teleportar).

Efeito colateral visto no código, a testar: `personagem_selvagem.gd` chama `take_damage(0.001)` para abrir o duelo ("desafia"), o que agora dispara piscada e tranco sem ninguém ter batido.

Cobertura: `test_paralisia_npcs.gd` instancia personagem, animal e boneco. Não cobre selvagem, Javali, desvio de chefe, `BossActor` nem os sem paralisia.

## (a) `docs/agentes/CONHECIMENTO.md` (estudo-geral)

| Afirmação | Classe | Evidência |
|---|---|---|
| Todos os golpes canônicos, armas e nomes marcados CÂNONE | ESPECULAÇÃO | o próprio arquivo diz "memória do modelo, não conferida"; inclui "teleporte genérico é infiel (exceto Kuro)" e a coluna de cânone inteira |
| `ReacaoDeGolpe` existe, piscada/tranco/paralisia, chefe 0,25 s + 1,75 s | CONFIRMADA | constantes `DUR_CHEFE`, `IMUNIDADE_CHEFE` |
| `mp_/mpe_/mpi_` viram caixa branca salvo substituto/corpo/oficial | CONFIRMADA | `src/world/conteudo_do_mod.gd:20-21`; `variantes_de_humanoide.gd:24-36` |
| Corpos "caixa"/"ok" da tabela de chefes (Smoker, Mr. 5, Dorry, Brogy, Crocodile, Richie = caixa; Mohji = ok via meta) | CONFIRMADA | ausentes/presentes em `SUBSTITUTOS`; `arco_do_buggy.gd:174` passa `pi_mohji_ref` |
| Mr. 3 e Wapol usam a ficha `mp_mr_1` | CONFIRMADA | `arco_de_little_garden.gd:124`, `arco_de_drum.gd:132` |
| Linhas de nascimento dos chefes (Morgan, Kuro, Krieg, Arlong, etc.) | CONFIRMADA | `grep -n 'nascer("mp_'` nos arcos |
| Chefe genérico em Skypiea a Marineford | NÃO VERIFICADA | não conferido nesta rodada |
| `PISO_CHEFE` 6 (x5 = 30); combo soco/soco/chute | CONFIRMADA | `cerebro_mine_piece.gd:429-440` |
| "Todo chefe usa só o combo" | SUPERADA | `golpes_de_chefe.gd` (18:50) e `executor_de_golpes_de_chefe.gd` surgiram depois; atualizar |
| `pi_*_ref.glb`: sem skin, 6 nós, ~87 clipes, nenhum de dano | CONFIRMADA | leitura dos GLB: 0 com skin, 87 nomes, 0 de hit/hurt/damage |
| "são 106 modelos" | FALSA | `ls mapas/modelos/pi_*_ref.glb` = 100 |
| Espelho do co-op "só replica posição, giro e vida" (a verificar: convidado vê piscada) | SUPERADA | `espelho_de_entidades.gd:223-229` já chama `ao_ferir` no convidado; falta teste em 2 processos |
| Só a Alvida usa `FALHOU`; persiste no save | CONFIRMADA | `grep -rn FALHOU`; `serializacao_do_progresso.gd:204` |
| `FALHOU` trava a cadeia do NPC | CONFIRMADA com ressalva | ver (b) |
| Disco ~3 GB; testes citados existem | CONFIRMADA | `df -h .` = 3,2 G; `ls tools/dev_tests/` |
| 4,9 ms de corpo com 81 personagens | CONFIRMADA como registro, não remedida | comentário em `personagem_mine_piece.gd:440` |
| `DesvioDeChefe` respeita paralisia? (pergunta aberta) | respondida: não | ver (c) item 3 |

## (b) `docs/PLANO_CONSEQUENCIAS.md` (narrativa-consequencias)

| Afirmação | Classe | Evidência |
|---|---|---|
| Convidado não aplica a vila destruída (defeito atual) | CONFIRMADA por leitura | `ModoHistoriaConvidado.gd:40-73` monta o mapa inteiro, sem `VilaDestruida` (nenhuma referência no arquivo). O espelho só remove chaves que o anfitrião já enviou (`espelho_de_entidades.gd`, `_vistos`/`sumidos`), então NPCs que nunca existiram no anfitrião ficam. Falta a sonda de 2 processos |
| `FALHOU` trava a cadeia | CONFIRMADA com ressalva | `missoes.gd:2044-2060`: exige `ENTREGUE`. **Hoje ninguém fica travado**: a única missão que falha (`alvida_no_navio`) é `por_evento` e `atual_do_npc` a pula. É risco do sistema novo, não bug ativo. Não trava missão de outro NPC |
| `proximas` e janela do NPC usam a mesma regra | CONFIRMADA | diff não commitado de `missoes.gd` |
| Cadeia só prende o mesmo NPC: dá para aceitar o Kuro sem a ladeira | CONFIRMADA | `a_ladeira` = Usopp, `os_gatos_de_guarda` = Merry, `o_capitao_kuro` = Kaya |
| Migração devolve o Merry | CONFIRMADA | `serializacao_do_progresso.gd:273-277` |
| Nami e Sanji saem na roleta | CONFIRMADA | `catalogo_de_tripulantes.gd:39-42` |
| `preco_de_teste = 1` | CONFIRMADA | `itens_do_remaster.gd:28`, `perfil_de_frutas.gd:178` |
| Derrota para Higuma apaga a missão; Alvida perdida destrói a vila | CONFIRMADA | `missao_do_higuma.gd:473-485`; `missao_da_alvida.gd:515-519` |
| `sistemas` salvo sem migração; save < v4 reinicia | CONFIRMADA | `serializacao_do_progresso.gd:5,14,249-252` |
| `ModoHistoria.gd` 2146 e `progressao.gd` 1370 linhas | CONFIRMADA | `wc -l` |
| Linhas de `arco_de_ilha.gd` (108, 128, 221-227) | FALSA | são 118, 135, 209-213; arquivo sem diff |
| "`CONHECIMENTO.md` não existe no repositório" | FALSA | existe (18:38; o plano é de 18:40). O plano não o incorporou |
| `ModoHistoria.gd` (500-651, 744, 2103), limite de 900 linhas, Gray Terminal além do fogo de 150 s | NÃO VERIFICADA | fora da amostra |
| Janelas (3 quedas, 20-25 min, 60 s), custos P/M/G | PROPOSTA | sem medição; dono confirma |
| Se a punição é justa e o aviso se entende | SÓ O DONO | |

## Pendentes (em andamento, não auditados)
| Frente | Agente | Situação |
|---|---|---|
| Animação dos NPCs | animador-npc | sem relatório (`src/anim/vida_do_npc.gd`, `test_animacao_npcs.gd` já existem) |
| Golpes de chefes | especialista-chefes | sem relatório |
| OCEAN MAN | artista-vfx-stand | sem relatório |
| Articulações | articulador-de-criaturas | sem relatório; `src/anim/articulacoes.gd` ainda não existe |
| Regressão | testador-qa | relatório **parcial** apareceu durante esta auditoria ("lote final rodando"); não auditado |
| Custo e co-op | desempenho-e-rede | sem relatório |
| Combate | engenheiro-de-combate | sem relatório (só as afirmações da sessão principal, item c) |

Relatórios que FALTAM em `docs/agentes/relatorios/`: todos menos `testador-qa.md`. `estudo-geral` e `narrativa-consequencias` entregaram o documento citado, sem relatório separado.

## Devoluções
1. **engenheiro-de-combate / sessão principal**: corrigir ou declarar exceção para `BossActor`, `NavioPirata`, `McCorpoDoMod`, `BauMimico`, bonecos; decidir morador/aliados/pets; fazer selvagem, Javali-Rei e `DesvioDeChefe` respeitarem `paralisado`; não usar `take_damage(0.001)` como gatilho de duelo (ou isentar da reação). Retirar o "TODAS" até lá.
2. **testador-qa**: cobrir selvagem, Javali-Rei durante técnica, chefe com desvio e um teste que percorra todas as classes com `take_damage`; mostrar que cada teste falha sem a mudança.
3. **estudo-geral**: dar fonte (capítulo/episódio ou URL) a cada item CÂNONE ou manter como "não conferido"; corrigir 106 para 100; atualizar as duas linhas superadas.
4. **especialista-chefes**: não usar a coluna CÂNONE como prova de fidelidade; entregar fonte por golpe.
5. **narrativa-consequencias**: corrigir as linhas de `arco_de_ilha.gd` e a nota sobre `CONHECIMENTO.md`; dizer que a trava por `FALHOU` é latente hoje.
6. **desempenho-e-rede**: provar em 2 processos (a) convidado vê a vila intacta com o anfitrião destruído e (b) convidado vê piscada/tranco.

---

## Rodada 2 (23/12/2026, 04:30)

Só leitura de relatórios, código e logs guardados em `.cache_testes/`. `bateria_0430.txt` **ainda sem FIM** (parada em "rede ocean"): a proposta H
tem os testes locais (articulações 2104/0, repouso 141/0, reação 0 falhas; animação 1 falha), mas não a rede.

Corrigido desde a rodada 1 (SUSTENTA): selvagem (`personagem_selvagem.gd:127`), Javali-Rei (`javali_rei_da_ilha.gd:18`) e `DesvioDeChefe` (`:41`) passam a respeitar `paralisado`.

| Afirmação | Evidência | Veredito | Dono | O que falta |
|---|---|---|---|---|
| "A–G provadas" sem ressalva; animação "0 falhas, 102 ok" | `test_animacao_npcs` com 1 falha em `bateria_0245` e de novo às 04:24 (`21c71478c7e8.log`: "e volta ao parado"). Causa provável por leitura: amaciamento da proposta F (`espelho_de_entidades.gd:141`) contra um teste que dá 1 quadro (`test_animacao_npcs.gd:402`) | NÃO SUSTENTA | desempenho-e-rede / animador-npc | decidir se é o teste ou o atraso de parada; rodar verde |
| Juntas dobram no convidado | `net_coop_host_probe.gd:143` aprova quando `flex == 0.0`; bicho: "0.00 rad; aqui 0.00" PASS | NÃO SUSTENTA (para bicho; a sonda não falha) | desempenho-e-rede | exigir dobra > 0 nos dois lados |
| Troca de fruta no V "não deixa sobra" | asserção `:222-226` não olha `avisos`; log mostra `avisos: 1` nos dois lados | NÃO SUSTENTA | desempenho-e-rede / artista | conferir o aviso depois do prazo e incluí-lo na asserção |
| Juntas + animador "cabem em 1 ms" | `test_articulacoes.gd:275` soma a constante 442, não o custo medido; contradiz desempenho (1,36 ms, 60+20 NPCs, antes de H) | NÃO SUSTENTA como prova | articulador | somar o animador medido na mesma execução. Após H: 535 + 426 µs (80 humanoides, headless) |
| H: total 0,94 ms | 4 rodadas na cópia; não remedido no jogo com o mesmo método | NÃO SUSTENTA (no jogo) | desempenho-e-rede | repetir a medição pareada no jogo atual; GPU segue sem medida |
| OCEAN MAN: co-op "0 falhas" | só a tecla X por chamada; desempenho achou clipe aéreo, teclado 0 de 6 e aviso preso; bateria atual: 2 falhas no anfitrião | NÃO SUSTENTA (superada) | artista | citar `run_net_coop_reacao.sh ocean`; resolver o clique do anfitrião que não fere |
| OCEAN MAN: tabela "roteiro = jogo: igual" | `test_ocean_man` mede dano, andar e aviso, não os quadros de contato/paralisia | NÃO SUSTENTA (é leitura de código) | artista | teste por quadro ou marcar "por leitura" |
| Cobertura da paralisia completa (26 arquivos) | `grep "^func take_damage"` ignora classe interna: `NavioPirata` (`mar/perigos_do_mar.gd:41`, `chefe: true`) fora da tabela | NÃO SUSTENTA | sessão principal | incluir ou justificar |
| Números da paralisia "aprovados pelo Codex" | sem arquivo, mensagem ou log citado; não achei registro em `docs/agentes` | NÃO SUSTENTA | sessão principal | citar a resposta |
| Cânone "CONFERIDO" (55) | contagem da tabela confere (55 + 23 = 78, 31 chefes); método é resumo de busca, páginas não abertas; 5 das linhas já trazem parte adaptada | contagem SUSTENTA; "conferido" NÃO SUSTENTA | especialista-chefes | abrir a fonte ou renomear para "citado em busca". Relatório ainda diz 52/20/6 |
| "No co-op o convidado toma o dano mas não fica preso" (`CHEFES_GOLPES.md`) | `bateria_0245`, rede chefe: convidado ficou preso (proposta E) | NÃO SUSTENTA (desatualizada) | especialista-chefes | atualizar doc e relatório; só Jango e Candle Lock foram testados em rede |
| Articulações em "TODA criatura" (pedido) | o próprio doc lista sem medição: Doll/Tashigi, palco da Alvida, arena, pelicano; `mp_*` sem membros. Repouso: 141 idênticos (serpente excluída) | repouso SUSTENTA; "todas" NÃO SUSTENTA | articulador | medir as quatro; o relatório ainda diz que não cobre 105 + 34 um a um (superado) |
| Repouso "idêntico" nos 141 | `test_repouso_de_todos.d7b986c9bb9a.log` 141/0; controle de diferença só na amostra de `test_articulacoes` | SUSTENTA | — | — |
| Provas negativas ("falha sem a mudança": 9, 5, 33 FALHAS) e logs citados | ausentes em `.cache_testes/`: `36b6ab390ecd`, `35f08c61c7af`, `0abae825504f`, `3a70d75ba105`, `ac67497a1dc8`, `4664fc1de488`, `779f9f6f7501` | NÃO SUSTENTA (irreproduzível agora) | testador, animador, articulador, artista, especialista | guardar o log negativo ou citar o log atual |
| testador-qa: estado da regressão | relatório das 01:45, "PARCIAL"; arcos e correções posteriores (02:09-02:46) e tudo após H fora dele | NÃO SUSTENTA como estado final | testador-qa | relatório final após H, com arcos e rede |
| Aparência, sensação, GPU | nenhum playtest; todos os relatórios declaram | SÓ O DONO | dono | playtest |
