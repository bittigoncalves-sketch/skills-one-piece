# Fauna retirada e rótulo de dificuldade (27/11/2026, pedidos do dono)

## Fauna retirada
- `src/historia/animais/fauna_removida.gd` (lista de DADOS): cat, beagle, corgi, dog*, bird_2, bird-h5…, chicken, chick, duck, horse, cow, sheep*. `PopulacaoDeAnimais.ligar` pula essas áreas (`area_animais`), então ninguém nasce.
- Mantidos: Chouchou e Suzume (elenco Mine Piece da ilha inicial, `Ilhas.INICIAL`) e o pelicano. A águia (`eagle_*`) NÃO é "pássaro" na lista (o dono não a citou).
- O cavalo da vila (`cavalo_da_vila_leve`) também saiu (decisão do dono, 27/11): `Companhia._ligar_montaria_do_mapa` remove a peça e NÃO concede mais o pet inicial. Quem já tem o "Cavalo da vila" no save o mantém (não apago save). `test_cavalo_guardado` foi reescrito para esse comportamento; `test_barcos_guardados_mapa` agora espera 0 cavalos.
- Devolver uma espécie: tirar o id da lista. Pets domados e o save não são tocados.
- Testes: `test_rotulo_e_fauna` 27/27; `test_casas_no_mapa_real` confere no mapa real que nenhum bicho da lista nasce e o pelicano continua; `test_animais_ilha_toda_e_dano` e `test_animais` atualizados (esperam 0 dessas espécies).
- Já falhavam e continuam (nada a ver com isto): `test_cavalo_guardado`, `test_faixa_de_ativacao`, `test_barras_de_criaturas` ("barra verde"), vários itens de `test_animais` (chefes, comportamentos, 47 de N nasceram).

## Rótulo acima dos inimigos
- `src/ui/barras_de_criaturas.gd`: de "N<nível>" para "L<dificuldade> <nome>" (ex.: "L1 pirata"). Pets e NPCs seguem com "N<nível>".
- **Dificuldade = dano e status (decisão do dono, 27/11)**: `src/historia/dificuldade_do_inimigo.gd`. Golpes para o inimigo matar o jogador × golpes do jogador para matar o inimigo, com as MESMAS contas de dano do jogo: razão = (vida do inimigo ÷ dano de um golpe do jogador nele) ÷ (vida do jogador ÷ dano de um golpe do inimigo nele); L = clamp(ceil(razão), 1, 99). L1 = o inimigo cai antes (ou junto); inimigo que não machuca é L1; imune ao golpe do jogador vai ao teto. Jogador: vida/armadura/tenacidade/Resistência pelo nível (`AtributosMinePiece`), golpe = punho 1 + Força do nível. Inimigo do Mine Piece: golpe `dano_corpo + 3×(Força+1)`, defesa viva (armadura, tenacidade, Resistência), vida máxima atual; bicho/besta: `ficha.dano × ESCALA_DE_DANO`, sem armadura. Ambos × `fator_dano_nivel` e fatores da campanha (`DanoDaHistoria`).
  Exemplos medidos (jogador nível 1): pirata comum L1; inimigo de 70 de vida e golpe 7, L6; urso (200 de vida, golpe 4) L7 para nível 3 e L1 para nível 20.
  Limites: conta UM golpe básico de cada lado (sem velocidade de ataque, alcance, técnicas, frutas do jogador nem esquiva). A conta é guardada 0,5 s por criatura na barra. Gatilho para refinar: se o rótulo enganar em jogo, somar dano por segundo (recarga) e a melhor técnica do jogador.
- Nome: `nome_de_exibicao()` / `nome_exibido` / `ficha.nome`, em minúsculo; ids sem nome PT em `NOMES_PT` ("pirate" → "pirata").
- A HUD passa a progressão à barra em `HistoriaHud.ligar_progressao`.
