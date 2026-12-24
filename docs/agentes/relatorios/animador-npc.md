# Relatório animador-npc (22/12/2026)

## 1. Pedido e cobertura
"Melhoria das animações de TODOS os npcs" + devolução (Gorila-rei, Harpia, Javali-Rei, bestas do mar, pets, convidado do
co-op, sprint) + tabela de todas as famílias. Lista por grep e célula a célula, com motivo de cada vazia:
`docs/ANIMACAO_NPCS.md`, seção "Todas as famílias". Só visual; aparência (malha, textura, cor, proporção) não foi tocada.

## 2. O que mudou (src/)
- `anim/vida_do_npc.gd` (novo, camada procedural num pivô; não disputa o nó do `ReacaoDeGolpe` nem os ossos).
- Inimigo: `east_blue/personagem_mine_piece.gd:157,467,468,917,972` (camada, morte, sprint).
- Morte com queda: `morador_da_dawn.gd:244`, `tripulante_humano.gd:254`, `aliado_da_tripulacao.gd:207`,
  `personagem_selvagem.gd:109`, `inimigo_do_mapa.gd:162`, `ninho_de_inimigo.gd:145`, `pets/companhia.gd:181` (gaivota e caranguejo).
- Idle/fase: `boneco_de_duelo.gd:76`, `morador_da_dawn.gd:117`, `npc_da_ilha.gd:398`, `arco_de_ilha.gd:182,186`,
  `chegada_do_buggy.gd:277`, `gray_terminal.gd:194`, `corrida_de_caranguejos.gd:345`, `animal_da_ilha.gd:189`,
  `lobo_da_alcateia.gd:47`, `espelho_de_entidades.gd:357,414,455`, `ProceduralAnimator.gd`/`player_rig.gd` (`dessincronizar`),
  `animador_de_animal.gd`, `animador_caranguejo.gd`, `animador_gaivota.gd`, `bestas_mar/animador.gd`.
- Sprint: `tripulante_humano.gd:168-169`, `npc_da_ilha.gd:548,558-559` (aliado segue a 5,5 m/s ou mais tocando `walk`).

## 3. Provas
- `tools/dev_tests/testar.sh test_animacao_npcs` — saída 0, `RESULTADO: 0 falha(s)`, 102 ok, 0 SCRIPT ERROR (log `.cache_testes/test_animacao_npcs.35f08c61c7af.log`).
- Negativa (cópia de base sem os ganchos de atores de cena e pets): 5 FALHA esperadas (3 atores, 2 pets). A 6ª era o sorteio de
  fase (0,48 × 0,51 s); corrigida com semente fixa no teste. Contra o código sem `VidaDoNpc` o teste nem compila (usa a API nova).
- SCRIPT ERROR FruitNet: vinha de `preload` do lobo no teste (compilava antes dos autoloads); trocado por `load`. Log sem SCRIPT ERROR.
- Custo (headless, 80 humanoides): perto 371–442 µs/quadro (4,6–5,5 µs cada); além de 40 m, 38 µs.
- Primeira rodada (antes da segunda leva): reacao_de_golpe e paralisia_npcs 0 falhas. `test_npcs_pes_no_chao` tem as mesmas
  10 falhas com a camada desligada (antigas). `test_animais` sem a camada também falha (8); a rodada atual NÃO foi comparada linha a linha.
- `test_compila`: 11 scripts não compilam, nenhum é arquivo desta tarefa (log `.cache_testes/test_compila.779f9f6f7501.log`; a lista é de gerados, aposentados e ferramentas; não comparada com a base).

## 4. Decisões
Camada única num pivô em vez de código por classe; LOD 18/40 m; folga de sprint 4,0/3,4 m/s; semente fixa no teste;
atores `mp_*` ficam sem animação porque são caixas brancas (`ls mapas/modelos/mp_*.glb` = 0).

## 5. NÃO VERIFICADO / falta playtest
- Sensação e amplitude (respiração, inclinação, antecipação, queda, quique), aparência do clipe `sprint` e o limiar de 4 m/s.
- Gorila-rei, Harpia, Javali-Rei, bestas e pets em tela; LOD com câmera real; custo de GPU.
- Convidado do co-op em duas máquinas (testado só com fantoches num processo).
- Cenas de arco, presos e jóqueis no jogo real (testados os carregadores de ator, não a cena inteira).
- Gancho dos presos, jóqueis e Javali-Rei sem verificação própria no teste (linha única de fase; javali coberto no bloco dos bichos).

## 6. Pedidos a outros agentes
- engenheiro-de-combate: boneco em duelo não tem tranco; selvagem/javali e paralisia já registrados em `AUDITORIA.md`.
- desempenho-e-rede: o espelho não envia estado de ataque nem velocidade do companheiro, nem o modelo de inimigo nascido em jogo.
- testador-qa: comparar `test_animais` atual com a base.
