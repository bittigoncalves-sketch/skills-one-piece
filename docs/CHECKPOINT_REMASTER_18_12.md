# Checkpoint — 18/12/2026: remaster de 18/12 + pendências de 17/12 no jogo

## Pedido e decisões do dono
- Entra: lote 18/12 (`remaster/treino_katana`) **e** pendências de 17/12 (barracas, fauna, bandos, Rei Gorila, espadas).
- Golpes de katana **só nas katanas**; as outras lâminas seguem com a esgrima de 17/12.
- Going Merry = recompensa da missão da Kaya (vencer o Kuro).
- `remaster/` é só leitura. Mensagem #614 ao Codex (idle concluído?) sem resposta.

## Pacotes (ordem) — marcar ao concluir
- [x] P1 aldeões (8) e bandos Krieg/Kuro (7) → `pi_*_ref` + ligar nos NPCs/arcos
- [x] P2 barracas (7) e padeiro
- [x] P3 fauna (javalis, macacos, tigre, cervo, gaivotas), Rei Gorila, Doll
- [x] P4 espadas de `bandos_e_espadas/espadas` (6)
- [x] P5 Going Merry + recompensa da Kaya
- [ ] P6 Morgan: 4 golpes
- [ ] P7 katana: clique, Z, X, C, V, idles, rastro
- [ ] P8 mosquete: Z, X, C, V

## Andamento de 18/12 (depois de P2)
- P3 fauna: `tools/mine_piece/montar_remaster_fauna.py` (10 animais no rig antigo) e `montar_remaster_gorila.py` (12 clipes; 4 do Codex, 8 retransferidos);
  ligados em `animal_da_ilha.gd` (`CORPOS_DO_REMASTER`). Fotos fora da tela ok; testes em comparação. **Doll**: corpo pronto, sem lugar no jogo.
- P4: cinco espadas novas (`ItensDoRemaster.ESPADAS`, mestre ferreiro; a espada_01 já era a de esgrima). Modelos e ícones gerados; falta testar.
- P5: `navio_going_merry` (catálogo + perfil), presente de `o_going_merry`, migração de save pela marca `navio_merry`, Merry antigo fora da vitrine,
  cinemática da partida usa o novo. Falta testar e ver em tela.

## Pedido extra do dono (18/12, feito)
- Preços de teste: `ItensDoRemaster.preco_de_teste = 1` (espadas, mosquete, 4 navios do remaster). **Gatilho:** voltar a 0 antes de outras pessoas jogarem.
- Doll mini-chefe: `spawn_da_doll.gd` (uma por ilha da Dawn em diante, volta após o tempo de chefe), katana na mão (`assets/models/remaster/katana.glb`),
  golpe ×0,65 (medido no jogador real: 1º golpe 21 % da vida antes do fator de nível).
- Testes: armeiro 3 falhas e spawn natural 2 (Baratie) fora do que mudei (a do spawn não foi confirmada por linha de base); animais 8 e Gorila 1 iguais com o modelo antigo.

## Próximo passo
P6 (Morgan), P7 (katana do jogador: a `katana.glb` de mão já existe), P8 (mosquete). Nada foi visto no jogo pelo dono ainda.

## Ajuste do dono (18/12): braços dos piratas e marinheiros gordos
- `montar_tripulacoes.py` tem `BRACOS_DO_GORDO` (abertura 0,38 rad, ombro +0,08); regerar só eles: `python3 -I tools/mine_piece/montar_tripulacoes.py gordo`.
- 12 modelos regerados; foto parada ok, andar/atacar não vistos. Outros corpos largos (Krieg, Pearl, Buchi, Hatchan) também se sobrepõem e NÃO foram mexidos.
