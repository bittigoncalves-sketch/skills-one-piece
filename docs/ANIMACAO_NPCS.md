# Animação dos NPCs (22/12/2026)

Só visual: nenhuma velocidade, hitbox, dano ou tempo de golpe mudou.

## Como estava (medido nos .glb)

| Clipe (humanoide `pi_*`) | Movimento |
|---|---|
| `idle` (4 s) | só os braços, 2 graus: estátua; todos começando no mesmo ponto |
| `walk` (2 s) | pernas e braços 43 graus, tronco 4 graus; sem peso ao arrancar, parar ou virar |
| `punch_right`, `kick_left` (0,5 s) | amplos (90 a 150 graus) |
| `death` (1 s) | tomba; o corpo sumia seco a 1,6 s |

Rig do jogador (moradores, vendedores, aliados, boneco): idle completo, mas com o mesmo relógio em todos. Peças do mapa: paradas.
Quem não tinha clipe de morte ou era removido (morador, aliado, selvagem, peça do mapa, boneco) sumia no mesmo quadro.

## O que há agora

`src/anim/vida_do_npc.gd` (`VidaDoNpc`) anima um único nó, o **pivô** (raiz do .glb dentro do nó do modelo). O nó do modelo
continua sendo do `ReacaoDeGolpe` e os ossos/partes do `AnimationPlayer`.

- respiração e troca de peso, fase sorteada (também no clipe em laço e no rig);
- inclinação ao arrancar e ao virar, com mola que passa do ponto ao parar;
- golpe: recuo, avanço e rebote, disparado pelo nome do clipe (`punch`, `kick`, `attack`...);
- morte: com clipe, afunda no fim; sem clipe, tomba; quem some deixa uma cópia que cai, quica, afunda e se apaga
  (`VidaDoNpc.queda`, no máximo 24 ao mesmo tempo);
- repouso imediato se preso, petrificado ou invisível; paralisado, a inclinação e o golpe se apagam.

Distância da câmera: até 18 m todo quadro; 18 a 40 m, um em cada três; além de 40 m, repouso.

A tabela de cobertura por família está no fim ("Todas as famílias").

Para um NPC novo com .glb: `VidaDoNpc.instalar(corpo, modelo)`; antes de `queue_free` na morte, `VidaDoNpc.queda(corpo, modelo, de)`.

## Teste e custo

`tools/dev_tests/testar.sh test_animacao_npcs`

80 humanoides andando: 0,37 a 0,44 ms por quadro perto (4,6 a 5,5 µs cada, duas rodadas); 0,04 ms com todos além de 40 m.
Medido headless (só CPU do script; custo de GPU não medido).

## Segunda rodada: famílias que tinham ficado de fora

| Família | O que entrou |
|---|---|
| Gorila-rei, Harpia, Javali-Rei e demais bichos com esqueleto (inclui pets domados) | `VidaDoNpc` no esqueleto: respiração e peso (chefe 45 %, outros 75 %), sem inclinação no ar, repouso se morto ou com habilidade no comando (`animador.exclusivo`); encolhe ao perder vida quando não há clipe de dano |
| Bestas do mar | já têm idle e `recebendo_dano`; só a fase do idle passou a ser sorteada. Sem camada: a origem do golpe (boca) é lida do esqueleto |
| Gaivota | respiração no chão e fase sorteada (a dor já era o tranco) |
| Caranguejo (pet e gigantes do mar) | fase sorteada e casco que pende ao arrancar e parar |
| Lobos da alcateia | `VidaDoNpc` |
| Convidado do co-op | bichos espelhados passam a tocar parado/andar/correr e dor; companheiros e marcadores com a camada; quem some logo depois de apanhar cai |
| Humanoides em corrida (inimigos, aliados, tripulantes, NPC da ilha) | clipe `sprint` acima de 4 m/s (volta a `walk` abaixo de 3,4) |
| Atores de cena, presos, jóqueis, pets mortos | camada ou fase sorteada; gaivota e caranguejo caem em vez de sumir |

## Todas as famílias

Levantamento por grep em `src/` (quem cria corpo de personagem, quem tem `take_damage`, `PlayerRig.new`, `vestir_corpo`, `objeto_de_cena`).
"camada" = `VidaDoNpc`. "piscada+tranco" = `ReacaoDeGolpe` (território do engenheiro de combate; aqui só está registrado o que cada um já chama).

| Família (arquivo) | Idle | Andar | Correr | Ataque | Dor | Queda |
|---|---|---|---|---|---|---|
| Inimigo humanoide, chefes e invocados (`east_blue/personagem_mine_piece.gd`, `minecraft/mc_aliado_do_mod.gd`) | clipe + camada | clipe + camada | `sprint` | clipe + camada | piscada+tranco (caído: só piscada) | clipe + afunda, ou tomba |
| Boneco de duelo (`combat/direcional/boneco_de_duelo.gd`) | rig, fase sorteada | rig | rig | rig | piscada; tranco só sem `combate_direcional` (D1) | queda |
| Peça parada `InimigoDoMapa` e ninho (`inimigo_do_mapa.gd`, `ninho_de_inimigo.gd`) | camada | N1 | N1 | N1 | piscada+tranco | queda |
| Selvagem capturável (`captura/personagem_selvagem.gd`) | clipe + camada | clipe + camada | `sprint` | clipe (+ camada nos clipes punch/headbutt) | piscada+tranco | queda |
| Morador da Dawn (`dawn/moradores/morador_da_dawn.gd`) | rig, fase sorteada | rig | rig (fuga) | N2 | piscada+tranco | queda |
| Vendedor, recrutador, instrutor (`npcs/npc_da_ilha.gd`) | clipe + camada, ou rig com fase | `walk`/rig | `sprint`/rig | N2 | N3 | N3 |
| Aliado e tripulante (`navios/tripulante_humano.gd`, `tripulantes/aliado_da_tripulacao.gd`, Zoro) | clipe + camada, ou rig com fase | `walk`/rig | `sprint`/rig | clipe + camada, ou rig | piscada+tranco | queda |
| Atores de cena com remaster e `npc_boodle` (`arco_de_ilha.gd`, `buggy_cais/chegada_do_buggy.gd`) | clipe + camada (boodle: só camada) | camada quando a cena o desloca | N4 | N4 | N3 | N3 |
| Atores de cena `mp_*` sem remaster, palco da Alvida, Sabo (`alvida/palco_da_alvida.gd`, `dawn/lugares_de_historia.gd`) | N5 | N5 | N5 | N5 | N3 | N3 |
| Presos do Gray Terminal (`dawn/gray_terminal.gd`) | rig, fase sorteada | N1 | N1 | N2 | N3 | N3 |
| Jóqueis da corrida (`corrida/corrida_de_caranguejos.gd`) | rig, fase sorteada | N6 | N6 | N2 | N3 | N3 |
| Animal sem esqueleto (`animais/animal_da_ilha.gd`, `animador_de_animal.gd`) | procedural, fase sorteada | procedural | procedural | antecipação | piscada + recuo do animador | queda acelerada com quique |
| Animal com esqueleto, pet domado, Gorila-rei, Harpia, Javali-Rei | clipe + camada | clipe + camada | clipe de corrida | clipe / habilidade própria | piscada + clipe de dano (sem clipe: camada encolhe) | clipe |
| Gaivota (`pets/gaivota.gd`) | respira, bica, olha (fase sorteada) | passo do animador | voo do animador | mergulho do animador | piscada+tranco | queda (nova) |
| Caranguejo, pet e gigantes (`pets/caranguejo.gd`, `mar/caranguejos_gigantes.gd`) | fase sorteada | patas + casco que pende | idem, no ritmo da velocidade | animador próprio | piscada+tranco (gigantes: N3) | pet: queda (nova); gigantes: N3 |
| Lobo da alcateia (`jabra/lobo_da_alcateia.gd`) | `Idle` + camada | `Walk` + camada | `Run` | `Bite` | N3 | `Vanish` (clipe) |
| Bestas do mar (`bestas_mar/`) | clipe, fase sorteada | clipe (nado) | N7 | clipe | piscada+tranco + `recebendo_dano` | clipe/sumiço do próprio script |
| Convidado do co-op (`espelho_de_entidades.gd`) | bicho: clipe; companheiro/cápsula: camada | bicho: `walk` | bicho: `run`; companheiro: N8 | N8 | bicho: piscada + clipe; outros: piscada+tranco | queda se apanhou há menos de 4 s |

Motivos:
- D1: com `combate_direcional` a reação de dor é do sistema de duelo, e um tranco por cima disputaria a pose.
- N1: nunca se desloca. N2: não ataca. N3: não tem vida (`take_damage`), não apanha nem morre.
- N4: a cena só posiciona e desloca; não há corrida nem golpe encenado por clipe.
- N5: o `.glb` `mp_*` foi retirado com o mod (zero arquivos `mapas/modelos/mp_*.glb`): o ator é uma caixa branca, não há corpo a animar.
- N6: montado no caranguejo; quem anda é o bicho. N7: só há um ritmo de nado.
- N8: o espelho não envia o estado de ataque nem a velocidade do companheiro (pendente: desempenho-e-rede).

## Sem a camada (e por quê)

- Baú mímico: parado ele precisa parecer um baú.
- `BossActor` da arena: sistema próprio (`BossVisual`, `BossReactionPose`), fora do Modo História.
- `TrainingDummy` / `AutoDummy`: bonecos de treino da arena.
- Navios, cardumes: não são NPCs com corpo.
- Projéteis (`McCorpoDoMod`), forma Zoan do jogador (`prontos/`), esqueleto do naufrágio (cenário): não são NPCs.
- Convidado do co-op: inimigos humanoides que nascem em tempo de jogo aparecem como cápsula (o espelho não envia o modelo).

Gatilho para revisitar os valores: playtest do dono.
