# VALIDAÇÃO — tarefas de 22/12/2026 (validador-de-tarefa, 23/12/2026, 04:38 às 04:45)

**Método:** li o código e segui o caminho do jogador até o efeito. Rodei na fila `test_ocean_man`, `test_golpes_de_chefes`, `test_faixa_de_dano` e
uma sonda minha numa cópia (já apagada). Usei o resultado guardado do jogo atual em `test_paralisia_npcs`, `test_avisos_de_comum` e `test_articulacoes`.
As sondas de rede e o custo vêm das baterias guardadas; não repeti.
**Régua:** nota de 0 a 5; abaixo de 4 em qualquer uma, reprova. **Não julgado:** aparência, sensação, som e GPU (falta playtest em todas).

| # | Tarefa | Veredito | Pedido | Bordas | Consistência | Custo | Prova |
|---|---|---|---|---|---|---|---|
| 1 | Stand na loja de frutas | APROVADA COM RESSALVA | 5 | 4 | 4 | 4 | 5 |
| 2 | Paralisia ao receber dano | APROVADA COM RESSALVA (rodada 2; antes REPROVADA por D1) | 5 | 4 | 5 | 5 | 5 |
| 3 | Piscada vermelha e reação | APROVADA COM RESSALVA | 5 | 4 | 4 | 4 | 5 |
| 4 | Animação de todos os NPCs | APROVADA COM RESSALVA | 4 | 4 | 5 | 4 | 4 |
| 5 | Consequências (plano) | APROVADA COM RESSALVA | 5 | 4 | 4 | n/a | 4 |
| 5b | Consequências, fase 1 (a Kaya morre), código | **REPROVADA** (rodada 3: E1, E2, E3) | 4 | 2 | 2 | 5 | 3 |
| 6 | Golpes dos chefes fiéis | APROVADA COM RESSALVA (rodada 2) | 5 | 4 | 4 | 4 | 5 |
| 7 | Equipe de agentes | APROVADA | 5 | n/a | 5 | n/a | 5 |
| 8 | Articulações em todas as criaturas | APROVADA COM RESSALVA | 5 | 4 | 5 | 4 | 5 |
| 9 | Aparência protegida desde 01/12 | APROVADA | 5 | 4 | 5 | n/a | 4 |

**A tabela já traz o veredito final. As seções 1 a 9 são da rodada 1; o que mudou está em "Rodada 2" e "Rodada 3", no fim.**

## 1. Stand (OCEAN MAN)
- Primeira linha da loja do vendedor de frutas (`loja_de_frutas.gd:18-19`, `perfil_de_frutas.gd:181,206,224`). O teste compra pelo botão, come, salva,
  recarrega e aperta G de verdade: 85/85 (`test_ocean_man.ef928eb947c7.log`).
- Trocar de fruta limpa Stand, cena e pose. Rede "ocean": 0 falhas nos dois lados (`bateria_0430.txt`).
- Ressalvas: R1 (sem som) e R2 (GLB fora do git).

## 2. Paralisia
- Todo caminho de decisão consulta `ReacaoDeGolpe.paralisado`: cérebro, atirador, desvio, selvagem, bichos, bestas, boneco e skills do Builder.
  `test_paralisia_npcs`: 0 falhas; sem a paralisia, 9 falhas (`provas/sem_paralisia_test_paralisia_npcs.log`).
- "Uso de itens": o mosquete é o único item que um inimigo usa. Provado em 23/12, 22:28 (`test_paralisia_npcs`, caso "mosquete"): apanhando, não mira, não atira e não recarrega; depois volta.
- Chefe trava 0,25 s e fica 1,75 s imune (decisão com o Codex). O dono deve saber: chefe **não** fica parado durante o combo inteiro.
- **D1 reprova.**

### D1. Doll e Tashigi PERDEM o golpe com um clique; os outros chefes só pausam — gravidade MÉDIA
- **Onde:** `src/historia/east_blue/oficial_da_marinha.gd:116` chama `cancelar()` se `paralisado(corpo)`, sem olhar `ReacaoDeGolpe.e_chefe`.
  O executor dos outros chefes olha (`executor_de_golpes_de_chefe.gd:130-135`).
- **Quem é afetado:** a Doll (mini-chefe, da 3ª ilha em diante) e a Tashigi (chefe em Loguetown, `arco_de_loguetown.gd:131`).
- **Reproduzir:** esperar o disco vermelho e acertar um golpe fraco fora da janela de imunidade. O disco some e o golpe não sai.
- **Medido na sonda:** 9 de 9 golpes perdidos (Doll 6/6, Tashigi 3/3), com `e_chefe=true` nas duas. A recarga do combo é gasta à toa.
- **Por que os testes não pegam:** `test_paralisia_npcs` cobre Alvida, combo básico, Gorila-rei e Javali-Rei, não o `OficialDaMarinha`.
- **Pronto quando:** as duas pausam (relógio, disco e animação) e o golpe sai depois, com esse caso no teste.
- **Responsável:** engenheiro-de-combate; teste: testador-qa.

## 3. Piscada vermelha e reação
- Conferi todos os `func take_damage` de `src/`: todo NPC com vida pisca. Ficam fora o baú mímico (morre no 1º golpe), navios, projéteis e objetos.
- `test_reacao_de_golpe`: 0 falhas. Rede "reacao": o convidado viu piscada e tranco em 5 de 5, sem vermelho preso (`bateria_0245.txt`).
- Vendedores e NPCs de missão não têm vida: não apanham, logo não reagem. Ressalva: R3 (pico em golpe de área).

## 4. Animação dos NPCs
- `VidaDoNpc` está ligado nas famílias de `docs/ANIMACAO_NPCS.md`; `test_animacao_npcs` passa no jogo atual (04:30). A falha "volta ao parado"
  apontada na auditoria não aparece mais.
- 80 NPCs perto: 0,84 a 0,92 ms por quadro com juntas e golpes (`provas/custo_80_npcs_23-12.txt`), só CPU.
- Ressalva: atores de cena `mp_*` e 12 chefes em caixa branca não têm corpo para animar (R4).

## 5. Plano de consequências
- Completo para virar código: Kaya morre, vilas destruídas (Orange Town, Cocoyasi, Nanohana), perda de navio e tripulante, aviso, redenção, save,
  migração, co-op, fases e testes. As 16 missões que conferi existem em `missoes.gd`, e a cadeia Usopp/Merry/Kaya é a do jogo.
- **P1 (baixa):** §2.4 item 4 e a fase 0 dizem que o convidado não vê a vila destruída; isso foi corrigido em 23/12 (rede "vila", 0 falhas).
- **P2 (média, antes da fase 1):** `atual_do_npc` devolve a primeira missão não entregue na ordem da `TABELA` (`missoes.gd:2054`). Se "A vingança"
  vier depois de `o_going_merry`, o Merry oferece a partida antes dela. O plano precisa fixar a ordem.
- As 9 perguntas da seção 9 são do dono. Responsável: narrativa-consequencias.

## 6. Golpes dos chefes
- 31 chefes, 78 golpes; `test_golpes_de_chefes` TUDO OK no jogo atual; `test_faixa_de_dano` 0 falhas.
- Fidelidade, segundo `CHEFES_GOLPES.md`: 57 conferidos em sites de fãs, 1 por resumo, 20 adaptações declaradas. Não abri as páginas.
- **C1 (média, cobertura):** os chefes de Skypiea, Water 7, Enies Lobby, Thriller Bark, Sabaody, Amazon Lily e Marineford são o genérico
  `mp_pirate_pirate2`, só com o combo básico (ex.: `arco_de_water7.gd:105`). Nessas 7 ilhas o pedido não chegou.
- **C2 (baixa):** no co-op o convidado vê o vermelho e o gesto, mas não o nome, o projétil nem o impacto: `_mostrar_nome` e `Efeito.*` são locais
  (`executor_de_golpes_de_chefe.gd:102,155,333`). Por leitura. Responsável: especialista-chefes.

## 7. Equipe de agentes
- 12 agentes novos em `.claude/agents/`, com validador, construtor, animação, estudo geral, articulações e agente-chefe. Áreas distintas e território
  em `EQUIPE.md`; o conhecimento por agente está em `CONHECIMENTO.md`.

## 8. Articulações
- `test_articulacoes`: 2704 verificações, 0 falhas. Sem as juntas, 36 falhas; sem o gancho, 1 (`provas/articulador-negativo-*.log`).
- Doll, Tashigi, pelicano e chefe da arena medidos: a pendência da auditoria está fechada.
- Cruzei os `.glb` animados com `ARTICULACOES.md`. Fora da lista nominal: peixes (sem membros), `gorila_rei`, `pi_chouchou` e `pi_suzume` (cobertos por
  família) e `henry`, `mako`, `boneco_de_treino_voxel`, que têm esqueleto e não aparecem em `src/`. **A1 (baixa):** incluir os três na lista.
- Exceções aceitas: caixas brancas sem membros e o cotovelo da Tashigi ao andar (guarda da espada).
- Juntas novas de **bicho** no convidado não foram provadas: a sonda usou um bicho de esqueleto completo e só anota (`net_coop_host_probe.gd:143`).

## 9. Aparência protegida
- Nenhum `.glb` ou textura de inimigo em `mapas/modelos`, `assets/models` e `assets/textures` mudou desde 22/12 12:00; só entraram os do Stand.
- Em repouso, 141 de 141 modelos cortados idênticos (`test_repouso_de_todos.d7b986c9bb9a.log`).

## Ressalvas que não bloqueiam
| # | O quê | Gravidade | Responsável |
|---|---|---|---|
| R1 | OCEAN MAN sem som; dano, custo e recarga provisórios | média | artista-vfx-stand |
| R2 | `ocean_man.glb` ignorado pelo git (`.gitignore:87`): em outra cópia do projeto a fruta fere, mas não há Stand nem efeitos | média | dono decide |
| R3 | 80 NPCs feridos no mesmo quadro: `take_damage` soma 6,8 ms; a piscada, 2,1 ms para 60 | baixa | desempenho-e-rede |
| R4 | 12 chefes em caixa branca (Smoker, Crocodile, Mr. 1...): golpe sem gesto | média | arte |
| R5 | `test_desafio_buggy_no_mapa` trava (125): espera o teleporte retirado em 17/12 (`desafio_do_buggy.gd:232`). Teste velho, mas o desafio está sem cobertura | baixa | testador-qa |
| R6 | `test_avisos_de_comum` falhou às 04:37 e passou às 04:40, depois de o teste ser editado às 04:38. Explicar o que mudou | baixa | quem editou |

`test_compila` acusa 11 scripts: aposentados, editor de animação e `RenderSkyProcedure.gd`; nenhum é destas tarefas.

## Respostas da sessão principal (23/12, 04:55)
- **D1:** corrigido em `oficial_da_marinha.gd` (chefe e mini-chefe pausam; clipe, vermelho e onda param juntos); casos novos em `test_paralisia_npcs` (grupo `oficiais`). Resultado: ver o fim deste arquivo.
- **P1/P2:** corrigidos em `docs/PLANO_CONSEQUENCIAS.md` (§2.4 itens 4 e 8; fase 0).
- **C1/C2:** com o especialista-chefes.
- **R6:** às 04:37 a sonda esperava 10 quadros depois de tirar o inimigo; um disco que ACABOU de estourar leva 0,3 s (18 quadros) para apagar e contava como preso. Às 04:38 passou a esperar 60.
  Não afrouxou a prova: sem a correção do jogo, a versão de 60 quadros falha nos dois inimigos (`provas/disco_vermelho_preso_23-12.txt`).
- **D1, resultado (04:54):** `test_paralisia_npcs` 0 falhas com os 9 golpes de Doll e Tashigi (relógio e clipe parados, dano 0,42 s depois); `test_oficiais` 45/45.
  Sem a correção, 18 falhas. `docs/agentes/provas/oficiais_pausam_23-12.txt`. Falta o validador reler.

## Rodada 2 (validador, 23/12/2026, 05:25 às 05:31)
Rodei 3 provas no jogo atual, todas com 0 falhas: `test_avisos_de_comum`, rede "chefe" e rede "corpos" (`run_net_coop_reacao.sh`). O resto é leitura do código
e resultado guardado. Tudo continua **FALTA PLAYTEST** em tela; a rede foi só em 2 processos na mesma máquina.

| Item | Situação | Evidência |
|---|---|---|
| D1 | RESOLVIDO | `oficial_da_marinha.gd:125-192`: `e_chefe` pausa relógio, clipe e onda. Prova: 9 golpes certos; sem a correção, 18 falhas |
| C1 | RESOLVIDO | Os 7 nomes de `POR_NOME` são iguais aos dos `arco_de_*.gd`, e as 7 chaves existem na tabela. 23 golpes, dano 26 a 35 (faixa 25 a 35) |
| C2 | RESOLVIDO para golpe de chefe e inimigo `PersonagemMinePiece` | Rede "chefe": nome, projétil, cubos e cancelamento vistos. Rede "corpos": 6 de 6 corpos iguais, somem ao sair |
| P1, P2 | RESOLVIDOS | `PLANO_CONSEQUENCIAS.md` §2.4 itens 4 e 8 e fase 0; a ordem na `TABELA` está fixada |
| R6 | EXPLICADA | A falha das 05:21 era o teste sem contar o laser do atirador; editado às 05:23, separa soco e mosquete e passa |

Fidelidade de C1: `CHEFES_GOLPES.md` soma 101 golpes em 38 chefes (79 conferidos, 1 por resumo, 21 adaptações). Usar golpes de Wyper, Franky, Lucci, Ryuma,
Duval, Kikyo e Garp num capitão genérico é adaptação declarada: o dono deve saber.

### Furos procurados em C2
- **Aliado confundido com inimigo:** não achei. Companheiro vai como `aliado|` e a invocação do jogador sai de `enemy` e `alvo_de_golpe`, então nem é espelhada.
- **Vazamento de nó:** não achei. O golpe remoto se limpa no FIM e em 5 s; "nada sobrou" em todos os casos da rede.
- **Tamanho do pacote:** correto. Teto de 1100 bytes contando chave e descrição, até 8 entidades. Só li a conta; não medi com o mapa cheio.

### Defeitos novos (nenhum reprova)
- **C3 (média) — ainda há cápsula para quem não é `PersonagemMinePiece`.** `_descrever` (`espelho_de_entidades.gd:155-175`) devolve vazio para `PersonagemSelvagem`
  (Dadan, Rika, Zoro, Nami, Helmeppo), `MoradorDaDawn`, `NpcDaIlha`, `BonecoDeDuelo` e `BestaDoMar`. O selvagem provocado vira `enemy`
  (`personagem_selvagem.gd:116`) e continua cápsula. Reproduzir: convidado perto da Dadan ou da Vila Foosha. Responsável: desempenho-e-rede.
- **C4 (baixa) — a onda da Tashigi não aparece no convidado.** `_lancar_onda` (`oficial_da_marinha.gd:245`) é local e não chama `difundir_golpe`; ele vê o vermelho e
  o gesto. Reproduzir: Tashigi a mais de 3,5 m, visto pelo convidado. Responsável: especialista-chefes.
- **C5 (baixa) — na pausa do chefe, o vermelho do convidado não pausa.** Ele enche pelo relógio local (`_avisos_locais_passo`) e nada avisa da pausa: estoura até
  0,25 s antes do dano. Reproduzir: ferir o chefe durante o aviso, com convidado olhando. Responsável: especialista-chefes.
- **C6 (baixa) — possível fantasma em rede ruim.** `_receber` é não confiável e `_remover` é confiável: uma posição atrasada que chegue depois da remoção recria
  a entidade, e nada mais a apaga. Só por leitura, não reproduzi. Responsável: desempenho-e-rede.
- **C7 (baixa) — documento velho.** `docs/COMO_TESTAR_COOP.md` ainda diz que tudo fora animais é cápsula e que os fantoches deslizam sem animação.

**Atualização de 24/12/2026 (sessão principal, por leitura do código; falta o validador repetir):** C3 a C7 já têm correção: `Fantoches.descrever` (moradores,
selvagens, bestas), `difundir_onda`, `difundir_pausa` (chefes, feras, gorila, harpia, Javali-Rei), `_removidos` com número da rodada, e `COMO_TESTAR_COOP.md` revisto.

Seguem abertos da rodada 1: R1 a R5 e A1 (R4 e R5 fecharam na rodada 3). `test_compila` (05:20) acusa os mesmos 11 scripts antigos.

## Rodada 3 (validador, 24/12/2026, 00:50 às 01:10)
**Medi:** uma sonda minha no mapa real, numa cópia já apagada (jogador no nível 11); rede "kaya durante" (0 falhas nos dois lados); `test_sem_caixa_branca`
(TUDO OK). **Li:** código, logs guardados e uma foto da HUD. Falta playtest em tudo; aparência, som, sensação e FPS não julgados.

### A) Fase 1 das consequências: REPROVADA
Notas: pedido 4, bordas 2, consistência 2, custo 5, prova 3. O miolo funciona: regras, save, túmulo, vingança, rota sem navio, compra do Merry e convidado.
Reprova pelo que o jogador vê e pelo relógio, não pela lógica.

| # | Gravidade | Defeito e como reproduzir | Onde | Medido | Quem |
|---|---|---|---|---|---|
| E1 | ALTA | **Os avisos não aparecem.** Quedas, metade do tempo, 2 min, abandono e a própria perda vão para `_hud.avisar`, e essa faixa está desligada a pedido do dono (17/12). Perder faz o quadro da crise sumir sem explicação. Só restam o relógio e "VOLTE À ILHA" no quadro de missões | `HistoriaHud.gd:38,259`; `vigia_de_crises.gd` | texto certo, `visible=false`, nenhum rótulo com "morreu" na tela | narrativa-consequencias |
| E2 | ALTA | **O menu de pausa (Esc) gasta a crise.** 20 min parado nele matam a Kaya para sempre, e o quadro com o relógio fica escondido. O plano (§3.1 e §7) promete relógio parado em pausa | `vigia_de_crises.gd:42`; `menu_de_pausa.gd:41` | 5,00 s gastos em 5 s de menu | narrativa-consequencias |
| E3 | ALTA | **A tela do risco diz "nível 11 recomendado", mas a ilha é 180–230.** É a informação com que o jogador decide aceitar uma perda permanente | `tabela_de_crises.gd:24`; `ilhas.gd:74` | Kuro nível 230, vida 2529, dano ×4,39 | narrativa-consequencias |
| E4 | MÉDIA | **A cena da perda toca em alto-mar** se o jardim já foi medido na sessão, com o jogador a 200 m, e não repete na volta. O comentário promete a volta à ilha | `arco_do_kuro.gd:127` | `cena tocando no mar=true, contada=true` | narrativa-consequencias |
| E5 | MÉDIA | **Convidado sem aviso:** a Kaya some e o túmulo surge sem texto; ele não vê a crise armada nem o relógio (plano §5.5) | `ModoHistoriaConvidado.gd:237` | só leitura | desempenho-e-rede |
| E6 | MÉDIA | **Abandono só olha o anfitrião:** ele sai, o convidado fica lutando na ilha e a crise se perde em 60 s. O plano §5.5 diz "ninguém na ilha"; a diferença não foi declarada | `vigia_de_crises.gd` (`jogador_de`) | só leitura | narrativa-consequencias |
| E7 | BAIXA | Perder com a loja da Kaya aberta deixa a janela "KAYA" aberta, sem fala, por cima da cena; a conversa e a imunidade acabam. Fecha normalmente | `npcs_da_ilha.gd:69` | sim | narrativa-consequencias |
| E8 | BAIXA, dono decide | `exige` volta a prender a ordem entre NPCs em Syrup; em 19/12 a cadeia foi solta a pedido dele. O botão não diz qual missão falta | `missoes.gd:2070` | só leitura | narrativa-consequencias |

**Por que os testes não pegaram:** `test_consequencias_kaya_no_mapa` confere estado e o texto do quadro, nunca se o aviso está visível, nem o menu aberto. Pronto
quando o teste cobrar as duas coisas, o nível vier de `Ilhas.niveis` e a cena esperar o jogador na ilha.

**Procurei e não achei:** NPC ou rota travados depois da perda; perda em save antigo sem novo aceite; recarregar para zerar tempo ou quedas (no máximo ~10 s, se o
jogo for morto à força); renascer fora da ilha (3 quedas no mapa real renascem nela); devolução do Merry pela migração; cena repetida.
**Inconclusivo:** se o jogador apanha durante a cena quando a perda vem no meio de uma luta. A minha sonda não conseguiu provocar a cena nesse caso.

### B) Ressalvas
| Item | Situação | Evidência |
|---|---|---|
| R4 | FECHADO | `test_sem_caixa_branca` TUDO OK (rodei); `test_modelos_de_chefes` 2041/2041 às 00:36. Aparência: dono |
| R5 | FECHADO | `test_desafio_buggy_no_mapa` TUDO OK às 00:51; o teste agora cobra que a cena NÃO teleporte (linha 71) |
| P1, P2 | FECHADOS | Plano corrigido; no código, a vingança está entre `o_capitao_kuro` e `o_going_merry`, e o teste cobra a ordem |
| C3 | FECHADO | Rede "corpos" 00:28: Zoro e Dadan selvagens, moradores, NPCs, boneco e besta com o mesmo corpo |
| C4, C5 | FECHADOS | Mesma rede: onda da Tashigi vista (14 quadros nos dois lados); ferida no aviso, o vermelho enche em 0,85 s aqui e 0,83 s lá. Rede "feras": pausa do gorila |
| C6 | FECHADO | Mesma rede: "pacote atrasado depois da remoção não traz o fantasma" |
| C7 | FECHADO | `COMO_TESTAR_COOP.md` linhas 14 e 15 |

R1, R2, R3 e A1 não foram reavaliados. `test_compila` (01:00): os mesmos 11 scripts antigos.

### C) Mudanças de 24/12
- **Aliado não sofre golpe do jogador: OK.** `test_east_blue_personagens` 0 falhas (vida 220 → 220). Só li: golpe à distância sem autor marcado, a mais de 6 m do
  jogador, não é reconhecido como dele (`_quem_bateu`) e ainda pode ferir o aliado. O teste não cobre.
- **Dano das bestas: PARCIAL.** Bolha da serpente medida em 24,8, dentro do teto de 35. O jato é o dobro (`besta_do_mar.gd:534`), cerca de 49,5 na mesma conta, acima
  do teto, e nenhum teste mede. `erros.md` registra ~34, mas antes do nível. Responsável: engenheiro-de-combate.
- **Ave sobre a água: OK.** `test_animais` 0 falhas às 00:48, com a superfície da água como piso no próprio teste.

## Rodada 4 (validador, 24/12/2026, 01:30 às 01:45): fase 1 das consequências
**Veredito: APROVADA, FALTA PLAYTEST.** E1 a E8 estão corrigidos. Achei cinco defeitos novos; nenhum trava o jogo nem estraga o save, mas N1, N2 e N3
devem ser corrigidos antes da fase 2, porque toda crise nova herda a mesma faixa.
Notas: pedido 5, bordas 4, consistência 4, custo 5, prova 4.

**Medi:** sonda minha no mapa real (duas passadas, já removida), sonda da janela de missão, rede "kaya" antes e durante DEPOIS da correção da tela de morte
(0 falhas nos dois lados), `test_consequencias_regras`, `test_syrup_arco`, `test_comportamento_bestas_mar` (saída 0). `test_consequencias_kaya_no_mapa` (01:29)
ainda vale: o código do jogo não mudou desde então.

| # | Situação | Evidência |
|---|---|---|
| E1 | CORRIGIDO | Faixa visível nas quedas, no abandono e na perda (`test_consequencias_kaya_no_mapa`); aparece também por cima de mochila, status, loja e pausa (sonda). Durante uma cena ela espera e volta depois |
| E2 | CORRIGIDO | Menu de pausa: 0,00 s gastos em 2 s; sem janela ou com outra janela, 2,00 s |
| E3 | CORRIGIDO | O texto diz "inimigos de nível 180 a 230", lido de `Ilhas.niveis` |
| E4 | CORRIGIDO | No mar a cena não toca; toca na volta ao jardim; na 3ª queda só começa depois da tela de morte |
| E5 | CORRIGIDO, com ressalva N3 | Rede "durante": o convidado lê a crise ao entrar e lê a perda. Aviso com a crise armada enquanto ele já está na sala: só li |
| E6 | CORRIGIDO | Rede "durante": anfitrião a 1500 m, convidado na ilha, 0,0 s de abandono |
| E7 | CORRIGIDO | A loja fecha. Fechar qualquer loja NÃO é defeito: perto do túmulo a cena começa no mesmo instante, e a faixa explica (medido com a loja do Merry) |
| E8 | CORRIGIDO | Botões "Antes: A ladeira", "Antes: Os gatos de guarda", "Antes: O Capitão Kuro"; quem perdeu a Kaya recebe a vingança. A ordem em si é decisão do dono |
| Jato | CORRIGIDO | 34,7, teto 35. É conta sobre a bolha medida (× 1,4); o jato da serpente não foi disparado contra o jogador |

### Defeitos novos
| # | Gravidade | Defeito e como reproduzir | Onde | Base | Quem |
|---|---|---|---|---|---|
| N1 | MÉDIA | **Aviso atrasado e falso.** Cada saída da ilha põe mais uma faixa de 6 s na fila, e nada limpa a fila. Cruzei a borda (200 m) 8 vezes em 4 s e salvei a Kaya: "Você está abandonando a ilha! [...] tudo estará perdido" ainda aparecia 37 s depois, com ela salva. Oito vezes é forçado; com duas ou três, o atraso é de 6 a 12 s | `aviso_de_crise.gd` `enfileirar`; `vigia_de_crises.gd` | medido | narrativa-consequencias |
| N2 | MÉDIA | **Salvar a Kaya não avisa nada.** O texto "A Kaya está a salvo!" existe na tabela e ninguém o usa; o "KURO CAIU! A Kaya e a vila estão salvas" vai para a faixa desligada. O relógio some e a missão manda voltar à Kaya. O convidado também não é avisado | `tabela_de_crises.gd:32`; `arco_do_kuro.gd` `_chefe_caiu` | medido (convidado: só li) | narrativa-consequencias |
| N3 | MÉDIA | **Quem entra tarde lê o prazo errado.** Com 100 s restantes e 2 quedas, o texto enviado ao convidado diz "20 min · a 3ª queda perde" | `ModoHistoria.gd:1341`; `vigia_de_crises.gd` `anuncio` | medido no texto do anfitrião | narrativa-consequencias |
| N4 | BAIXA | O convidado lê "Você caiu pela terceira vez" quando quem caiu foi o anfitrião, e "a 3ª queda perde" sem saber que as dele não contam | `tabela_de_crises.gd` `perdeu` | só li | narrativa-consequencias |
| N5 | BAIXA | Com mochila, status ou loja aberta o relógio corre e o quadro com ele fica escondido. O plano só promete parar em pausa, cena e carregamento; os avisos de 10, 5 e 2 min aparecem por cima | `rastreador_de_missoes.gd` `_process` | medido | dono decide |

**Procurei e não achei:** recarregar com 55 s fora da ilha não perde a Kaya (renasce em Syrup, contador volta a 0); perda com a mochila aberta ou com a pausa
aberta: a cena toca e a faixa aparece depois.
**Não verificado:** duas máquinas reais, convidado que sai no meio sendo o único na ilha, aparência e leitura da faixa em tela, sensação dos prazos. Falta playtest.

## Rodada 5 (validador, 24/12/2026, 03:49 às 04:35): lote 3 das feras gigantes
**Veredito: REPROVADO por F1.** Os três chefes existem, nascem, lutam e estão bem modelados, mas o vermelho dos dois golpes de salto fica no ar.
F2 deve ser corrigido junto. Depois disso: APROVADO, FALTA PLAYTEST, se nada novo aparecer.
Notas: pedido 4, bordas 3, consistência 3, custo 4, prova 3.

**Medi** com duas sondas no mapa real, nos três covis (`/tmp/claude-1000/s/528682100767/scratchpad/tools/dev_tests/test_validador_r5.gd` e `test_validador_r5b.gd`; logs
`validador_r5.log` e `validador_r5b.log` no scratchpad). `test_feras_gigantes` rodado por mim: 0 falhas. Só li os resultados guardados de `feras_ilhas_antigas`,
`ilha_animais_raros` e `barras_de_chefes` (saída 0) e o co-op `feras` (0 falhas no convidado).

| # | Gravidade | Defeito e como reproduzir | Onde | Quem |
|---|---|---|---|---|
| F1 | **ALTA** | **O vermelho do Bote (komainu) e da Barrigada (Leão Gordo) flutua.** O centro é a posição do jogador, que fica no meio da cápsula, e não o chão. Bote, 13 lançamentos com o jogador parado: 0,86 m acima do chão mais alto da área em 10 e 0,42 m em 3. Barrigada, 13: 0,42 a 0,86 m em 10; nos outros 3 havia barranco na área. Se o jogador pula quando o golpe arma, o disco fica a **3,2 m** (bote) e **3,3 m** (barrigada), e o dano continua no chão. Os outros golpes ficam a 0,06 m. O convidado recebe o mesmo centro (só li). O Gorila-rei já resolve isso com `_chao_em` (`combate_gorila.gd:173,200`) | `combate_de_fera.gd:127` | especialista-chefes |
| F2 | MÉDIA | **Degrau de 0,44 m às vezes para a corrida e o salto.** O golpe usa só `move_and_slide`, sem a ajuda de subida que o andar do animal tem (`EscaladaDeMob`). Com o jogador fora do caminho, pontos sorteados na área do chefe: Lança de Hércules parou 1,5 m ou mais antes em 3 de 16 (pior: andou 0,8 de 13 m; um dos três era morro de 7 m); Bola de Leão em 4 de 16 (pior: 1,0 de 16,8 m); Barrigada em 1 de 16 (3,5 de 7,5 m, e o dano sai no vermelho com o leão 4 m atrás); Bote em 0 de 16. O vermelho mostra a faixa inteira | `combate_de_fera.gd:185,194,196,210` | especialista-chefes |
| F3 | BAIXA | O salto não atravessa parede, mas o dano atravessa: com parede de 10 m entre os dois, o komainu parou a 5,6 m do centro e o jogador levou o golpe inteiro. Idem o leão, a 5,7 m. Hoje não há parede nos covis, só árvores e pedras | `combate_de_fera.gd:264` | especialista-chefes |
| F4 | BAIXA | O Komachiyo do elenco antigo, também um komainu, nasce solto; vi um no log do Acampamento Pirata. Enfraquece "uma diferente das outras". Decisão do dono | `mapas/east_blue/spawn_natural.json:505` | dono decide |

**Testes que não provam o que dizem:** "o salto cai sobre o vermelho" compara só x e z, por isso não vê F1; e todos os golpes rodam no mapa plano
(`test_feras_gigantes.gd:35,180,188`), por isso não veem F2. `test_feras_ilhas_antigas` só confere que o chefe ataca, não que o golpe chega. As fotos mostram só o primeiro golpe de cada um,
nunca um salto. O teste conta 4 joelhos também no besouro, que tem 6 patas; as duas do meio dobram por osso próprio (`feras_lote3.py`, `tibia_`), e isso só li.

**Procurei e está certo:**
- Vermelho x dano no relevo dos covis: de 0 a 3 % da área mostrada não fere, sempre junto de barranco.
- Água: 0 de 675 pontos em cada covil, com 4 m de folga. O salto não cai no mar.
- Arremesso do besouro: sobe 3,0 m e anda 2,8 m; atingido no ar, 3,2 m e 3,2 m. Sem dano de queda visto. No co-op o convidado leva o dano; o empurrão dele só li (`Player.gd`, `net_apply_knockback`).
- `ARREMESSO_MINIMO`: por busca, nenhum golpe antigo chega ao jogador por esse caminho com vertical de 12 ou mais. A Harpia usa exatamente 12,0, mas por outro caminho (`receber_arremesso`), e não nasce hoje. O Gorila-rei vai até 9.
- Mapa: contra a cópia de 23/12 10:50, 3 peças novas, 0 alteradas. A única que sumiu é o Mestre do Geppo, retirada que `test_geppo.gd` exige.
- Aviso de 0,7 s ou mais em todos os golpes; dano 26 a 34 pela tabela, antes do fator de nível.
- Fidelidade declarada com honestidade: "gigante é ADAPTAÇÃO" (besouro), leão de filme, cores e golpes "interpretação nossa". As cores não foram conferidas em imagem da obra.

**Não verificado:** F1 na tela do convidado; empurrão do arremesso em duas máquinas; causa da falha de `test_spawn_natural_mine_piece`; `_subir_ao_relevo` nos golpes dos outros chefes;
aparência em movimento, som e sensação. Falta playtest.

## Rodada 6 (validador, 24/12/2026): lote 3 de novo, Ilha do Ninho e Ilha do Cânion
**Vereditos: lote 3 APROVADO, FALTA PLAYTEST. Ilha do Ninho APROVADA, FALTA PLAYTEST. Ilha do Cânion APROVADA, FALTA PLAYTEST, com G1 e G2 a corrigir.**

| Notas | pedido | bordas | consistência | custo | prova |
|---|---|---|---|---|---|
| Lote 3 | 4 | 4 | 4 | 4 | 4 |
| Ilha do Ninho | 5 | 4 | 4 | 5 | 4 |
| Ilha do Cânion | 5 | 4 | 4 | 5 | 4 |

**Como medi:** sonda própria no mapa real, nos cinco covis, e sonda própria de co-op com a sequência inteira (`test_r6.gd`, `net_host.gd`, `net_cli.gd` em
`/tmp/claude-1000/s/528682100767/scratchpad/validador6/tools/dev_tests/`; logs uma pasta acima e duas acima). `test_feras_gigantes`, `test_ilha_ninho` e `test_ilha_canion` rodados por mim: 0 falhas.

**F1, corrigido.** Bote (24 lançamentos, metade com o jogador pulando) e Barrigada (48, idem): vermelho no máximo a 0,06 m do chão mais alto da área. Negativo só junto de barranco, onde parte do desenho fica enterrada.
**F2, corrigido no que foi pedido.** Parou 1,5 m ou mais antes: Bote 0 de 24, Lança 0 de 24, Bola de Leão 4 de 48, Barrigada 3 de 48, Rasante 0 de 24, 1ª investida 0 de 24.
As sete paradas, todas do leão: três em barranco de 3,5 m, duas em pedra do mapa (`floresta_rock_05` e `_06`) e duas sem causa registrada (12,3 de 16,8 m em chão plano; 6,6 de 10,1 m com degrau de 0,44).
**F3 e F4:** aceitáveis. F3 não piora: nenhuma fera nova usa `salta`. F4 (Komachiyo solto, `spawn_natural.json:505`) segue com o dono.

| # | Gravidade | Defeito e como reproduzir | Onde | Quem |
|---|---|---|---|---|
| G1 | MÉDIA-BAIXA | **O gesto perde o compasso quando a fera apanha no aviso.** Ao retomar, o clipe volta sempre a 1,0×, e não à velocidade do golpe. Bater no tricerátops no começo do aviso da 2ª investida: o gesto está em 0,84 s no contato, devia estar em 1,25 (0,41 s atrasado, e corta para a corrida). Pisão do Cânion: 0,17 s adiantado. Outras feras medidas: até 0,13 s. Sem apanhar, erro de 0,01 s. Dano e vermelho ficam certos | `combate_de_fera.gd`, `_parar_clipe` | especialista-chefes |
| G2 | BAIXA | **O tricerátops emenda investida contra o jogador morto.** Morrer na 1ª investida: em 3 de 3 ele mirou, avisou e correu de novo durante a cena de morte. `_emendar` confere se o alvo existe e está no covil, não se está vivo (`_vivo_no` já existe no animal). Quem renasce não é perseguido | `combate_de_fera.gd`, `_emendar` | especialista-chefes |
| G3 | BAIXA | **Os testes não cobrem isso:** o co-op do projeto e o teste por golpe travam a sequência na 1ª investida (`_elos = 99`), e nenhum teste mata o jogador ou bate na fera no meio da sequência | `net_coop_host_probe.gd:998`, `test_feras_gigantes.gd` | testador-qa |

**Para o dono decidir:** quem fica parado leva as três investidas (34 de 34 acertaram). Cada uma tira 30 dos 100, dentro da regra, mas a sequência soma 90.
É evitável: andando de lado 0,25 s depois do vermelho, 5 de 35 acertaram; correndo, 0 de 33.

**Procurei e está certo:**
- Sequência: paralisia no 2º aviso pausa o vermelho e a sequência termina; morte da fera no 2º aviso apaga o vermelho; de 145 a 9 quadros por segundo, o vermelho emendado sempre aparece.
- Covil: a investida passa até 8,1 m da borda, o rasante até 4,4 m; nunca na água, nunca subiu a parede (máximo 1,3 m).
- Luta solta de 90 s em cada uma das cinco: todas alternam golpes, sem travar no lugar; no máximo 4,0 s sem golpe.
- Convidado: vê as três investidas no lugar certo, cerca de 0,2 s depois, com um dano por investida; pausa, cancelamento e morte no 2º aviso chegam a ele.
- Fotos e pranchas: vermelho legível, corpo legível, tamanho de gigante. O paredão lê como cânion de dentro da bacia; do alto, a ilha lê mais como monte em degraus.

**Não verificado:** as duas paradas sem causa; o gesto de ataque na tela do convidado (pendência antiga do projeto); fidelidade das cores à obra; FPS com GPU; som, movimento e sensação. Falta playtest.
