# Articulações das criaturas (22/12/2026)

Medição: `python3 -I tools/medir_articulacoes.py` (giro de cada nó/osso nos clipes, lido do GLB). Teste: `tools/dev_tests/testar.sh test_articulacoes`.
Código: `src/anim/articulacoes.gd`, ligado por `VidaDoNpc.instalar` (+ atores de cena, Chouchou e gaivota). Desligar tudo: `Articulacoes.ligado = false`.

## Famílias

| Família | Modelos | Antes | Junta | Como |
|---|---|---|---|---|
| Humanoide voxel `pi_*` | 105 | braço/perna em peça única | 2 cotovelos + 2 joelhos | malha cortada no meio (cache por malha), dobradiça na face de fora, tampa nas bocas |
| Bicho voxel com 1 osso por membro | 34 | pata/asa/braço de um osso | joelho por pata, cotovelo (macaco), ponta de asa, pata do caranguejo | osso `junta_*` novo + metade de baixo da malha presa nele |
| Cão Chouchou, pardal Suzume, gaivota pet | 3 | pata em peça única | joelho em cada perna | corte (nós) |
| Gorila-rei | 1 | joelho dobra; antebraço parado ao andar/correr | cotovelo | osso que já existia (`forearm_L/R`), só nos clipes walk/run |
| Esqueleto completo (humanoides, quadrúpedes, aves, lobos, bestas, peixes) | 47 | já dobram a junta intermediária nos clipes | sem mudança | `AnimationPlayer` |
| Rig do jogador (moradores, vendedores sem remaster, boneco de duelo) | rig | já tem `Shin_*`/`ForeArm_*` | sem mudança | `ProceduralAnimator` (medido no teste) |

## Cobertura pelas famílias do animador (`docs/ANIMACAO_NPCS.md`, "Todas as famílias")

J = cotovelos + joelhos cortados (`Articulacoes`); R = juntas do rig (`ProceduralAnimator`); E = ossos do próprio modelo.

| Família | Juntas que dobram | Exceção / motivo |
|---|---|---|
| Inimigo humanoide, chefes, invocados (inclui `sop_alvida_boss` e `pi_pirate_*` do palco) | ✔ J | corpo `mp_*` sem arte = caixa branca, sem membros |
| Doll e Tashigi (`of_*`) | ✔ E: Doll joelho 38–55° e cotovelo 18° andando (84–99° e 29° correndo); Tashigi joelho 38–55° | cotovelo da Tashigi parado ao andar (guarda da espada, braços imóveis de propósito); sem clipe de correr; nada é cortado (triângulos iguais) |
| Boneco de duelo | R (medido) | — |
| Peça parada `InimigoDoMapa`/ninho | J se `pi_*` | `bandido.glb` tem juntas de nó, mas nunca anda nem tem animador: fica parado |
| Selvagem capturável | J | — |
| Morador da Dawn, presos, jóqueis, recruta civil | R (medido com `vestir_corpo`) | jóquei montado não anda |
| Vendedor, recrutador, instrutor | J (remaster `pi_*`) ou R | — |
| Aliado e tripulante (inclui Zoro) | J ou R | recruta vindo da biblioteca com esqueleto: E |
| Atores de cena com remaster e Chouchou | J (ligado em `arco_de_ilha.gd`, `chegada_do_buggy.gd`, `arco_do_buggy.gd`) | `npc_boodle`: peça de nós parada, sem clipe |
| Atores `mp_*`, Sabo | exceção | caixa branca, sem membros. O palco da Alvida já usa `sop_alvida_boss` e `pi_pirate_*` (acima) |
| Animal sem esqueleto | nenhuma nova | malha única, sem membros separados (animador procedural move o corpo todo) |
| Animal com esqueleto de 3 segmentos, pet domado | E | — |
| `dawn_animal_*`, `fauna_*`, Javali-Rei, Harpia da fauna | J em osso novo (joelhos; cotovelo no macaco; ponta de asa em voo; patas do caranguejo) | serpente: já segmentada |
| Gorila-rei | E (joelho) + cotovelo no osso que já existia (walk/run) | — |
| Gaivota pet | J nas duas pernas | asa: já tem ponta própria |
| Caranguejo pet e gigantes | E (duas barras por pata no animador próprio) | — |
| Lobo da alcateia | E (`Leg_*_2`, `Paw_*`) | — |
| Bestas do mar e peixes | E (pescoço, cauda) | sem pernas |
| Convidado do co-op | J (via `VidaDoNpc.instalar` em `espelho_de_entidades.gd`) | inimigo nascido em jogo chega como cápsula (limite do espelho) |
| Arena: `BossActor` (Buggy) | ✔ R: joelho 106–109°, cotovelo 106–120° | — |
| Arena: `TrainingDummy`, `AutoDummy` | ✔ R: mesmo `PlayerRig` "base" e `ProceduralAnimator` do boneco de duelo | são alvos parados; dobra medida no rig, não nestas cenas |

## Aparência em repouso
`test_articulacoes` compara os triângulos visíveis (posição, UV, cor, material, área) com e sem as juntas: idênticos em humanoides
(`pi_morgan_ref` e `sop_alvida_boss` inclusos), bichos de osso novo, Chouchou, pardal, gaivota e Gorila-rei; dobrada, a medição
acusa diferença (controle). As tampas do corte são malhas à parte, escondidas em repouso; a metade de baixo só afina 1% dobrada.
Arestas soltas do Morgan (rodada anterior): eram lascas de 1–3 mm em enfeites (`Remaster_right_arm__3`) que o arredondamento de
1 mm da própria medição fundia; o teste agora ignora arestas < 5 mm. O corte não perde triângulo (área igual, filtro só de degenerados).

## Modelos por família
- **pi_ (105):** pi_alvida_ref, pi_arlong_ref, pi_bandit_f1, pi_bandit_f2, pi_bandit_m1, pi_bandit_m2, pi_bandit_m3, pi_boodle_ref, pi_buchi_ref, pi_buggy_ref, pi_buggy_secundario_01_ref, pi_buggy_secundario_02_ref, pi_buggy_secundario_03_ref, pi_cabaji_ref, pi_chew_ref, pi_dadan_ref, pi_doll_ref, pi_gin_ref, pi_hatchan_ref, pi_helmeppo_ref, pi_higuma_ref, pi_jango_ref, pi_kaneshiro_ref, pi_kaya_ref, pi_koby_ref, pi_krieg_ref, pi_kuro_ref, pi_kuroobi_ref, pi_loja_alimentos_ref, pi_loja_armas_ref, pi_loja_comerciante_ref, pi_loja_ferreiro_ref, pi_loja_navios_ref, pi_loja_padeiro_ref, pi_loja_pescador_ref, pi_makino_ref, pi_marine_f_capitao4_ref, pi_marine_f_capitao5_ref, pi_marine_f_capitao6_ref, pi_marine_f_gordo4_ref, pi_marine_f_gordo5_ref, pi_marine_f_gordo6_ref, pi_marine_f_magro4_ref, pi_marine_f_magro5_ref, pi_marine_f_magro6_ref, pi_marine_f_normal4_ref, pi_marine_f_normal5_ref, pi_marine_f_normal6_ref, pi_marine_f_ref, pi_marine_m_capitao1_ref, pi_marine_m_capitao2_ref, pi_marine_m_capitao3_ref, pi_marine_m_gordo1_ref, pi_marine_m_gordo2_ref, pi_marine_m_gordo3_ref, pi_marine_m_magro1_ref, pi_marine_m_magro2_ref, pi_marine_m_magro3_ref, pi_marine_m_normal1_ref, pi_marine_m_normal2_ref, pi_marine_m_normal3_ref, pi_marine_m_ref, pi_mohji_ref, pi_morgan_ref, pi_nami_ref, pi_ninjin_ref, pi_pearl_ref, pi_piiman_ref, pi_pirate_f_capitao4_ref, pi_pirate_f_capitao5_ref, pi_pirate_f_capitao6_ref, pi_pirate_f_gordo4_ref, pi_pirate_f_gordo5_ref, pi_pirate_f_gordo6_ref, pi_pirate_f_magro4_ref, pi_pirate_f_magro5_ref, pi_pirate_f_magro6_ref, pi_pirate_f_normal4_ref, pi_pirate_f_normal5_ref, pi_pirate_f_normal6_ref, pi_pirate_f_ref, pi_pirate_m_capitao1_ref, pi_pirate_m_capitao2_ref, pi_pirate_m_capitao3_ref, pi_pirate_m_gordo1_ref, pi_pirate_m_gordo2_ref, pi_pirate_m_gordo3_ref, pi_pirate_m_magro1_ref, pi_pirate_m_magro2_ref, pi_pirate_m_magro3_ref, pi_pirate_m_normal1_ref, pi_pirate_m_normal2_ref, pi_pirate_m_normal3_ref, pi_pirate_m_ref, pi_pisaro_ref, pi_rika_ref, pi_robin_ref, pi_sanji_ref, pi_sham_ref, pi_shioyaki_ref, pi_take_ref, pi_tamanegi_ref, pi_usopp_ref, pi_woop_slap_ref, pi_zoro_ref
- **Osso novo (34):** dawn_animal_cabra, dawn_animal_cachorro, dawn_animal_caranguejo, dawn_animal_cervo, dawn_animal_coelho, dawn_animal_corvo, dawn_animal_crocodilo, dawn_animal_gaivota, dawn_animal_galinha, dawn_animal_gato, dawn_animal_javali, dawn_animal_javali_rei, dawn_animal_lobo, dawn_animal_lobo_alfa, dawn_animal_ovelha, dawn_animal_porco, dawn_animal_rato, dawn_animal_sapo, dawn_animal_serpente, dawn_animal_tigre, dawn_animal_urso, dawn_animal_vaca, fauna_aguia, fauna_alce, fauna_bisao, fauna_bufalo, fauna_gorila_montanhas, fauna_harpia, fauna_lagarto, fauna_macaco, fauna_macaco_alfa, fauna_papagaio, fauna_pelicano, fauna_raposa
- **Esqueleto completo (47):** CH_Jabra, CH_Lobo_Branco, CH_Lobo_Preto, CH_Lucci, anne, beagle, bear, besta_mar_bovina, besta_mar_girafa, besta_mar_javali, besta_mar_serpente, bird-h5izaudltz, bird_2, bizon, bufalo, cat, chick, chicken, corgi, cow, cozinheiro_beto, cozinheiro_iara, cozinheiro_otto, cozinheiro_ravi, cozinheiro_sanji, deer, deer-blt2gjhppt, dog, dog-9bqpcxoyrk, dog_final_, duck, eagle_-_animated_low_poly, fox, frog, gorilla_-_animated_low_poly, harpia_-_animated_low_poly, horse, lizard, monkey_-_animated_low_poly, piranha, pirate_captain, rabbit, sharky, sheep, sheep_-_animated_low_poly, skeleton, skeleton-yq5atpujst
- **Nós do rig, sem clipe próprio (45):** bandido, boneco_de_duelo, npc_armeiro, npc_barba_negra, npc_boodle, npc_coby, npc_comida, npc_corrida, npc_cricket, npc_crocus, npc_dadan, npc_dogra, npc_domador, npc_ferreiro, npc_garp, npc_genzo, npc_igaram, npc_ipponmatsu, npc_kaya, npc_macaco_cozinheira, npc_macaco_curandeiro, npc_macaco_pescador, npc_macaco_vigia, npc_mae_da_rika, npc_magra, npc_makino, npc_merry, npc_mestre_ferreiro, npc_mestre_geppo, npc_missao_bandidos, npc_nami_arlong, npc_nami_ot, npc_nojiko, npc_pescador, npc_recrutador, npc_rika, npc_sanji_baratie, npc_treinador, npc_usopp, npc_vendedor_barcos, npc_vendedor_cartas, npc_vendedor_frutas, npc_vivi, npc_woop_slap, npc_zeff

## Exceções (sem junta nova) e motivo
- `dawn_animal_serpente`, peixes, `shark_2`: sem membros; o corpo já é segmentado (`seg*`, `Tail*`, `main*`).
- `dawn_animal_sapo` e os demais de osso novo: cabeça e cauda continuam com um osso (dobram na base).
- ✔ `pelican_-_animated_low_poly`: perna em 4 ossos (`Foot_01..04`) já animada: 65–106° andando; nada a criar. `fauna_pelicano`: joelho novo 52–53°, ponta de asa 45° em voo.
- `tentacle`: sem clipe de andar (os ossos existem); é peça do mar, não caminha.
- `mordu`: tem esqueleto com joelhos e nenhum clipe; nenhum uso encontrado em `src/` por grep.
- `worm`: malha única sem membros. `caranguejo_grande` (pet): já tem duas barras por pata no animador próprio.
- `animals__farm__horse_1__base`, `cavalo_da_vila_leve`, cavalos/vacas/ovelhas de `FaunaRemovida`: fora do jogo (`fauna_removida.gd`).
- Modelos do mod (`mp_/mpe_`): caixa branca, sem membros.
- ✔ Chefe da arena (`src/bosses`): `ProceduralAnimator`, medido em `test_articulacoes`.

**Custo somado, medido no jogo (sessão principal, 23/12):** vida + juntas + golpes com 80 NPCs perto = 0,84 a 0,92 ms por quadro (teto 1 ms); prova em `docs/agentes/provas/custo_80_npcs_23-12.txt`.
