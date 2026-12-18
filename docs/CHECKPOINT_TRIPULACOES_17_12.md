# Tripulações do Codex no jogo (17/12/2026)
- 49 corpos: `python3 -I tools/mine_piece/montar_tripulacoes.py` (36 comuns misturados aos 4 `_ref` anteriores, 12 capitães, Morgan). Nico Robin ficou de fora (não foi pedida).
- Capitão = mini-chefe (`east_blue/tropa_do_capitao.gd`): 1 em 10, vida 3×, golpe 1,5×, 5 comandados, barra no topo, não é capturável, nunca na Ilha Inicial.
- Morgan: `pi_morgan_ref`, 1,45× a altura do jogador, braços abertos 0,32 rad.
- Chouchou branco (textura em `art_src/reconstrucao/texturas/chouchou.png`). Vaca do mar sem `besta_mar_bovina.voxel.scn` (não rodar `voxelizar_animais.gd -- besta_mar_bovina`).
- Os `.glb` `pi_*_ref` não estão no git.
- Falta: ver em tela em movimento e calibrar o capitão no playtest.
- Corrigido junto: golpe ou desvio de chefe com dono já removido dava erro de script (DamageZone, desvio_de_chefe).

## Elenco nomeado (17/12/2026, 2º pedido)
- `python3 -I tools/mine_piece/montar_elenco.py`: 18 corpos (bando e homens-peixe do Arlong, Mohji/Cabaji/Alvida e 3 capangas do Buggy, Koby, Usopp, Sanji, Robin).
- Alvida do Codex = versão magra (Loguetown, `mp_alvida_2`); a chefe do East Blue continua `sop_alvida_boss`.
- Robin: selvagem capturável em Whiskey Peak (escolha minha), classe própria.
- Braços extras do Hatchan ficam presos ao tronco (não animam).
- **Pendente:** Rei Gorila (`remaster/rei_gorila`) tem 5 clipes (repouso, investida, pulo, rocha, terremoto); o chefe do jogo usa 12. Faltam andar, correr, giro, rugido, fúria, dano e morte.
