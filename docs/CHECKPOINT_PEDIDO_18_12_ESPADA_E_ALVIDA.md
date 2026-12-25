# Pedido 18/12 — Alvida, esgrima e V

- Alvida: vitória e derrota levam à Ilha dos Macacos (`missao_da_alvida.gd::_ir_para_a_ilha`). Derrota sem ter vencido o Buggy ainda destrói a vila.
- Animações: lâmina no jogo x `esgrima.glb` = média ~2° nos 8 golpes; duas mãos proporcionais ao original (escala ~1,37). Não precisou reassar.
- Efeitos: `efeitos_de_esgrima.gd` (mistura normal, mais largo) e `corte_horizontal.gd` (`forte`, `inclinacao`, miolo, faíscas, clarão).
- V: `src/combat/preso_no_combo.gd` prende o alvo e imuniza o jogador pela duração do clipe (1,6 s).
  - Gatilho: quando co-op usar o V, replicar o preso no host (hoje é meta local). Chefes de `BossActor`, bestas do mar e Senhor dos Mares não são presos.
- Teste desatualizado: `test_alvida_no_mapa.gd` ainda espera o barril no vendedor de navios (hoje é o Pescador).

## Validação final (18/12, um teste por vez)
- test_esgrima 46/47 (só a falha antiga do save), empurrão 2/2, derrota/vitória da Alvida TUDO OK, vila destruída 0 falhas.
- test_inimigo_lutador não roda: falta `assets/models/boneco_de_duelo.glb` (anterior a este pedido).
