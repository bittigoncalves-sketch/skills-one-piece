# CONHECIMENTO da equipe (estudo-geral, 22/12/2026)

FATO = lido no código hoje (só leitura, Godot não rodado). SUGESTÃO = proposta. CÂNONE = memória do modelo, **não conferida na web**.
Caminhos sem prefixo são de `src/historia/`. Há agentes editando em paralelo: **confirme linhas com grep antes de agir**.

## Para todos (armadilhas)
- FATO: os golpes do mod SAÍRAM (19/12). `tecnicas`/`comuns` de `mapas/east_blue/personagens.json` e `ia_do_mod` não são usados pelos personagens (só `minecraft/mc_corpo_do_mod.gd:43` cria `IaDoMod`).
- FATO: modelo `mp_/mpe_/mpi_` = **caixa branca** (`ConteudoDoMod.modelo_removido`, usado em `east_blue/personagem_mine_piece.gd:288+`), salvo substituto em `east_blue/variantes_de_humanoide.gd` (`SUBSTITUTOS`), meta `corpo` ou `OFICIAIS` (doll, tashigi).
- Efeito de controle: testar também no convidado e em corpo `StaticBody3D` (`docs/erros.md:517`, `:991`).
- Árvore suja do dono; disco com ~3 GB; Godot só por `tools/dev_tests/godot_seguro.sh`.

## Para engenheiro-de-combate
- FATO: `src/combat/reacao_de_golpe.gd` (`ReacaoDeGolpe`, criado 22/12) já existe: piscada, tranco, paralisia; chefe 0,25 s + 1,75 s imune.
- FATO: ligado em `east_blue/personagem_mine_piece.gd:409,606,838-855`, `cerebro_mine_piece.gd:118`, `oficial_da_marinha.gd:116`, `bandidos/atirador_de_mosquete.gd:103`.
- Conferir quem tem `take_damage` sem passar por ele: `animais/animal_da_ilha.gd:293` (+ gorila, harpia, javali), `dawn/moradores/morador_da_dawn.gd:221`, `bestas_mar/besta_do_mar.gd:560`, `captura/personagem_selvagem.gd:95`, `tripulantes/aliado_da_tripulacao.gd:196`, `navios/tripulante_humano.gd:240`, `pets/{caranguejo,gaivota}.gd`, `inimigo_do_mapa.gd:84`, `src/bosses/BossActor.gd`.
- `DesvioDeChefe` e `TaticaDeMissao` têm `_physics_process` próprio: conferir se respeitam a paralisia.

## Para animador-npc
| Classe | Arquivo | Como anima hoje | Dano | Falta |
|---|---|---|---|---|
| PersonagemMinePiece (todo humanoide hostil, chefes, raid, capitães) | `east_blue/personagem_mine_piece.gd` | `AnimationPlayer` do GLB: `_tocar_base` idle/walk (:720), `tocar_clipe` (:659), morte `death`, derrubado = gira o modelo (:561) | `ReacaoDeGolpe` (tranco no `_modelo`) | corre com `walk`; sem sobreposição |
| Combo corpo a corpo | `east_blue/cerebro_mine_piece.gd:408-495` | `punch_right`→`punch_left`→`kick_right` para TODOS | — | clipe por arma/personagem |
| Doll, Tashigi | `east_blue/oficial_da_marinha.gd` + `assets/models/oficiais/*.scn` | clipes próprios (Codex), teleporte/dash | herda | — |
| Atiradores | `bandidos/atirador_de_mosquete.gd`, `animacao_do_mosquete.gd:83` | clipes mirar/recarregar instalados em código | herda | — |
| NPC de ilha (lojas, missão) | `npcs/npc_da_ilha.gd:537-556, 796-824` | remaster: clipes idle/walk (:553); rig do jogador: `ProceduralAnimator` + meta `pose_de_skill` | sem `take_damage` (não apanha) | — |
| Morador da Dawn | `dawn/moradores/morador_da_dawn.gd` | `ProceduralAnimator` (:311) | `FxUtil.flash_red` + foge (:221) | pose de dor |
| Animais, Gorila, Harpia, Javali, fauna | `animais/animador_de_animal.gd` (clipes por palavra-chave :70; procedural :247) | `tomar_dano()` :145; gorila `reagir_ao_golpe` (`combate_gorila.gd:534`); harpia `pose_harpia.gd` (SkeletonModifier) | `flash_red` | paralisia/tranco padrão |
| Bestas do mar | `bestas_mar/animador.gd` | clipes + esqueleto | `flash_red` :576 | reação |
| Selvagem capturável | `captura/personagem_selvagem.gd:60` | AnimationPlayer | nada visual | piscada+reação |
| Aliado de tripulação / tripulante a bordo | `tripulantes/aliado_da_tripulacao.gd`, `navios/tripulante_humano.gd:205-266` | clipes `descanso`/`caminhada` no tripulante | nada visual | piscada+reação |
| Pets | `pets/animador_{caranguejo,gaivota}.gd` | procedural | `flash_red` | — |
| Inimigo antigo do mapa | `inimigo_do_mapa.gd` (StaticBody3D) | nenhum | `flash_red` | — |
| Elenco do Buggy / instrutor | `buggy_cais/animacoes_do_elenco.gd`, `treino/animacoes_do_instrutor.gd` | clipes `clap`, `enkai`... / pose pura | — | — |
| Jabra (lobos) | `jabra/lobo_da_alcateia.gd` | AnimationPlayer (aliado) | — | — |
| Boss da arena | `src/bosses/BossVisual.gd`, `BossReactionPose.gd` | sistema próprio | `RecepcaoDeDano` | fora do escopo NPC (equipe boss-*) |

- FATO: `pi_*_ref.glb` são 100 modelos SEM skin (nós `head, torso, right_arm, left_arm, right_leg, left_leg`: sem joelho/cotovelo), ~87 clipes: `idle_loop, walk_loop, sprint_loop, death, guard, negative, punch_*, kick_*, iai1, onigiri*, sword_*, speed_attack*, fly_back`... **não há clipe de dano** (usar procedural). O importador tira o `_loop`.
- FATO: há economia de parado (`PASSO_PARADO`, ~:352) e NPC fora da vista pula o animador (`npc_da_ilha.gd:808`); corpo já custou 4,9 ms com 81 personagens. LOD obrigatório; medir com `Cronometro`.
- SUGESTÃO: (1) `sprint` quando velocidade > ~4 m/s; (2) camada procedural única sobre os 6 nós (respiração, atraso de cabeça/braços, fase aleatória) sem brigar com o quaternion do `Tranco` (mexer em filhos, não no `_modelo`); (3) hit alternando esquerda/direita; `_levantar` com interpolação em vez de estalo.

## Para especialista-chefes
FATO SUPERADO em 22/12 à noite (parte dos chefes já tem golpes próprios em `golpes_de_chefe.gd` + `executor_de_golpes_de_chefe.gd`; lista em `docs/CHEFES_GOLPES.md`). Antes: todo chefe `PersonagemMinePiece` usava só o combo soco/soco/chute (disco vermelho, `MELEE_CARGA` 0,5 s), desvio por teleporte (`desvio_de_chefe.gd`, todos os `chefe`) e, se ficha `salta`, pulo. Dano mínimo: `PISO_CHEFE` 6 (×5 = 30). Ou seja, **todo golpe canônico abaixo FALTA**; teleporte genérico é infiel (exceto Kuro).
| Chefe (ficha/modelo) | Nasce em (`arco_*.gd:linha`) | Corpo | Cânone que falta (CÂNONE) |
|---|---|---|---|
| Higuma | `dawn/missao_do_higuma.gd` (duelo de pistola); raid 1 | `pi_higuma_ref` na raid; o duelo usa rig de blocos | sabre + pistola |
| Alvida | `alvida/missao_da_alvida.gd:45` (`sop_alvida_boss`); raid 2 (caixa) | parcial | maça de ferro: golpe vertical, giro |
| Helmeppo / Morgan | `shells_town/arco_do_morgan.gd:320/322` | ok / ok | pistola e refém / machado-mão: corte horizontal largo, vertical que racha |
| Mohji + Richie | `orange_town/arco_do_buggy.gd:174-175` | ok / **caixa** | ordens ao leão; Richie: patada, mordida, bote |
| Cabaji | idem :178 | ok | acrobacia em monociclo, pião com espada, fogo pela boca, lâminas |
| Buggy (Orange) | idem :182; ringue `buggy_cais/luta_do_buggy.gd` (teclas) | ok | Bara Bara Ho (mão voando com facas), corpo se desmonta (imune a corte), Buggy Ball |
| Sham, Buchi | `syrup_village/arco_do_kuro.gd:167-168` | ok | garras Nyaban; Sham rouba espada; Buchi: Cat the Funjatta (queda) |
| Jango | idem :186 | ok | chakram arremessado, hipnose "um, dois, Jango" |
| Kuro | idem :171 | ok | garras nas luvas (Nekote), passo silencioso, Shakushi (investida cega em área) |
| Gin / Krieg / Pearl | `baratie/arco_do_krieg.gd:147/150/164` | ok | Gin: tonfas com esferas; Krieg: balas/lanças, bomba de gás MH5, grande lança Daisensō, armadura com espinhos; Pearl: escudos de pérola e pérolas de fogo |
| Hatchan, Chu, Kuroobi, Arlong | `arlong_park/arco_do_arlong.gd:143-150` | ok | Rokutōryū; tiro d'água; karatê tritão (Senmaigawara Seiken); Shark on Darts, mordida, serra Kiribachi |
| Buggy + Alvida (Loguetown) | `loguetown/arco_de_loguetown.gd:127-128` | ok/ok | Bara Bara; Sube Sube (deslizar, golpes escorregam) + maça |
| Tashigi | idem :131 | oficial Codex | já tem cortes próprios (referência de qualidade) |
| Smoker | idem :134 | **caixa** | White Blow, White Snake, White Out, jitte com kairōseki |
| Mr. 5 | `whiskey_peak/arco_de_whiskey_peak.gd:114` | **caixa** | Bomu Bomu: meleca explosiva, chute explosivo, revólver de sopro |
| Dorry, Brogy | `little_garden/arco_de_little_garden.gd:119-120` | **caixa** | espada/machado gigantes, Hakoku |
| "Mr. 3" | idem :124, usa ficha `mp_mr_1` (**errada**) | **caixa** | cera Doru Doru: trava, muralha, Candle Champion |
| "Wapol" | `drum/arco_de_drum.gd:132`, ficha `mp_mr_1` (**errada**) | **caixa** | Baku Baku (morder), braço-canhão |
| Bon Clay, Mr. 1, Crocodile | `alabasta/arco_de_alabasta.gd:123/126/131` | **caixa** | Okama Kenpō; Supa Supa (corpo-lâmina, Atomic Spurt); Desert Spada, Sables, gancho envenenado |
| Bellamy | `jaya/arco_de_jaya.gd:109` | **caixa** | Bane Bane: Spring Hopper, Spring Snipe |
| Capitão da Guarda (`mp_pirate_pirate2`) | `skypiea/...:110` | genérico | arco sem Enel/sacerdotes |
| Chefe genérico `mp_pirate_pirate2`, `:105` | amazon_lily, enies_lobby, marineford, sabaody, thriller_bark, water7 | genérico | **chefe canônico inexistente** (ex.: irmãs Boa; CP9; almirantes; Pacifista; Moria/Perona; Blueno) |
| Raid EX (Shanks e bando), 8 | `raid/raid.gd:37-45` | maioria caixa | — |
| Criaturas originais | `bosses/gorila_rei/combate_gorila.gd` (soco_chao, giro, pulo_esmagar, investida, arremesso, fúria); `bosses/harpia/combate_harpia.gd` (investida, vendaval); `dawn/eventos/javali_rei_da_ilha.gd` | ok | sem cânone; **são o molde de golpe com aviso** |
| Boxeador da arena | `assets/bosses/buggy/buggy_definition.tres` | — | equipe boss-* (não mexer) |

- SUGESTÃO de molde: um nó por chefe como `OficialDaMarinha` (tabela `GOLPES` de dados: clipe, tipo, contatos, alcance, dano×piso, recarga), ligado em `personagem_mine_piece.gd` junto de `OFICIAIS` (~:190); aviso com `aviso_vermelho.gd`/`AvisosDeTecnica`, mínimo 0,6 s nos fortes, chefe 25–35 de dano. Respeitar `paralisado`/`PresoNoCombo`/`interrompido` como em `oficial_da_marinha.gd:116`.
- Prioridade: Kuro, Arlong, Krieg, Buggy, Morgan (têm corpo); depois corpos em caixa (pedir arte ao Codex; golpe primeiro funciona mesmo na caixa).

## Para narrativa-consequencias
- FATO: tabela de missões em `missoes/missoes.gd` (`TABELA`; estados `disponivel/aceita/pronta/entregue/falhou`, ~:2000). Estado em `progressao.gd`: `estado_da_missao` :968, `aceitar_missao` :983, `entregar_missao` :1033, `gravar_dados/dados` por sistema ~:1063-1070.
- FATO: `FALHOU` persiste (`serializacao_do_progresso.gd:204`); só a Alvida usa (`alvida/regras_da_alvida.gd:90-104`: derrota = falhou + perde itens). `sistemas[nome]` (dicionário) é salvo sem migração (`serializacao...:251-255`).
- FATO/armadilha: `atual_do_npc` devolve a 1ª missão `!= ENTREGUE`; uma `FALHOU` **trava a cadeia daquele NPC para sempre**. `falta_a_anterior` só vale entre missões do MESMO npc. Todo plano precisa de "o que conta como resolvido" para a cadeia e a bússola seguirem.
- FATO: já existe "ilha destruída": `vila_destruida.gd` (`sistemas["vila"]`, filtra peças na partição do streaming, sobra um bote; gatilho: sair da Inicial sem vencer o Buggy). Reaproveitar este padrão.
- FATO: nas lutas de arco, fugir além de `DESISTE` só faz os inimigos sumirem e renascer (`_cuidar_dos_inimigos` de cada `arco_*.gd`); morrer não falha missão. Falta o conceito de falha, vítima com vida e prazo.
- Missões de defesa/resgate (nome → alvo → onde):
  - Syrup (`syrup_village/arco_do_kuro.gd`): `a_ladeira` (jango, 3 levas), `os_gatos_de_guarda`, `o_capitao_kuro` (Kaya) → pedido do dono: Kaya morre; `o_going_merry` é de `npc_merry` (cadeia não bloqueia).
  - Orange: `a_loja_do_chouchou` (loja). Baratie: `a_defesa_do_baratie` (convés). Arlong: `o_pedido_da_nami` → `a_queda_de_arlong` (vila Cocoyasi).
  - Shells: `os_bolinhos_da_rika`, `o_capitao_morgan` (Zoro; recurso: tripulante). Cabo: `a_promessa_a_laboon`. Drum: `o_rei_sem_reino`. Alabasta: `a_liberdade_de_alabasta`. Dawn: `o_bandido_higuma` (hoje derrota = morte e reoferta).
- Regras obrigatórias: aviso antes, janela justa, estado persistente, efeito visível (NPC ausente: `npcs/npcs_da_ilha.gd`; atores de cena em `arco_*.gd` também não podem ressuscitar o morto), co-op = save e decisão do anfitrião (convidado só vê: `espelho_de_entidades.gd`), ilha destruída nunca remove o cais/bote/vendedor sem alternativa.
- SUGESTÃO: `sistemas["consequencias"] = {missao: {resultado, quando}}` + consulta única usada por NPCs, diálogos, partição e missões; gravar no instante do desfecho (como a Alvida), nunca no meio da cena; prazo em tempo de jogo, só com o jogador na ilha.

## Para artista-vfx-stand
- FATO: entrega em `remaster/ocean_man/` (`README.md`, `clipes.json`, `modelos/{capitao,stand}.glb`, `ocean_man.glb` 56 MB — não copiar o combinado sem necessidade). Frente −Y no Blender, +Z no glTF; avanços de F/G já estão na raiz (não duplicar); câmera/convés/alvo ficam fora.
- Registro de fruta Codex: `frutas/perfil_de_frutas.gd` (poder :132, `FRUTAS_DO_CODEX` :153, `FRUTAS_NOVAS` :180 — nova no começo), `src/combat/akumas/akuma_regras.gd:18`, `src/combat/frutas_do_mod/frutas_do_mod.gd:15`, ícone `assets/ui/frutas/akuma/<id>.png`, `tools/bake_frutas_codex.gd`, base de golpe com mira `src/combat/akumas/codex/codex_golpe.gd`.
- Paralisia do roteiro (tabela do README, quadros locais): `ReacaoDeGolpe.paralisar(alvo, s)` — vale inteira em chefe e permite puxar/lançar.

## Para testador-qa
- Rodar: `python3 ~/dev/agent-skills-suite/scripts/resumo_teste.py -- tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/X.gd`. Compilação: `test_compila.gd`/`checar_compilacao.gd` (há falhas antigas em aposentados/editor de animação).
- Reação/paralisia: `test_reacao_de_dano_inimigo`, `test_melee_modo_chefe`, `test_chefes_e_capangas`, `test_barras_de_chefes`, `test_east_blue_personagens`, `test_tatica_de_missao`.
- Arcos (um por ilha): `test_{syrup,orange_town,baratie,arlong,shells_town,loguetown,...}_arco`; save: `test_reinicio_do_save`, `test_alvida_fuzz_e_save`, `test_hie_save_antigo`; loja/frutas: `test_frutas_codex`.
- Rede (2 processos): `tools/dev_tests/run_net_*.sh` (frutas_codex é o molde).
- Exigir: paralisado não anda/ataca/atira mas é empurrado; chefe não fica preso em combo contínuo; morte/renascimento limpa meta, rotação e escala do modelo; convidado vê piscada/tranco (o espelho agora chama `ReacaoDeGolpe.ao_ferir` quando a vida cai; falta teste em 2 processos. Texto antigo: o espelho só replica posição, giro e vida — `espelho_de_entidades.gd`, fantoches não têm animação própria, ~:124); custo com 80+ NPCs antes/depois; save antigo carrega com a chave nova.
- "Falha antiga" só se reproduzida sem a mudança (sem `git stash/checkout`: comparar pelo arquivo/área tocada).

## Para construtor de ilhas e modelador (ilhas de animais gigantes, 23/12/2026)
Plano completo, com fontes, golpes e lotes: `docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md`.
- FATO: das 4 ilhas do East Blue fora da `JORNADA`, só a Ilha do East Blue já tem chefes (9). Acampamento Pirata, Acampamento Bandido e Vila Shimotsuki não têm.
- FATO: fora da `JORNADA` a bússola nunca aponta; ilha nova = gerador + `baseplate_*` + linha na `TABELA` + anexo (17 de 24 usados).
- FATO: a grade do fundo do mar cobre todas as placas: ilha nova dentro de x -256..5800 e z -1274..1392 não a aumenta.
- FATO: chefe animal só nasce com id em `CHEFES_QUE_NASCEM` (`animais/populacao_de_animais.gd:34`); o executor de golpes de chefe humanoide não roda em `AnimalDaIlha`.
- FATO: Gorila-rei e Javali-Rei não difundem o aviso vermelho no co-op (busca no código, não testado em 2 processos).
- FATO: os três híbridos do dono existem na obra: urso-tigre no mangá; tigre-elefante e boi-tartaruga só no anime.
- SUGESTÃO: lote 0 (registro por tabela, `combate_de_fera.gd`, aviso no co-op) e depois a Ilha dos Animais Raros só com o urso-tigre, para medir o custo.
- Fandom, TV Tropes e Sportskeeda recusam leitura automática (402/403): cite como RESUMO; Wikipédia e daddyjim.com abrem.
