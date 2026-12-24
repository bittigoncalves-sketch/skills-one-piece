# Pedido do dono, 23/12/2026 15:46 (texto dele, na íntegra)

Situação: `[ ]` a fazer, `[~]` em andamento, `[x]` feito e testado (com a evidência ao lado). Falta playtest em tudo até o dono ver.

## Mochi Mochi no Mi
- [x] **Clique:** "o braço correspondente ao lado que se está gerando o soco de mochi desaparece até que o soco retorne é como se o braço tivesse virado mochi para atacar."
  - Evidência: `test_mochi_fruta` passa.
- [x] **Z:** "caso o jogador não solte a tecla esse ataque não dispara, e o braço do jogador desaparece durante o ataque, o ataque atinge o alvo mais próximo do centro da mira a uma distância limitada da mira, se segurado no ar o jogador fica parado no ar só conseguindo mecher a camera."
  - Evidência: `test_mochi_fruta` passa.
- [x] **X:** "desaparecer com a grama temporariamente nos locais em que o ataque foi feito para melhor visualização da skill, só pode ser usado em contato com o solo."
  - Evidência: `test_mochi_fruta` + foto da clareira aberta e fechada.
- [x] **V:** "o ponto inicial dos socos deve sair do centro das rosquinhas, para este ataque o jogador deve permanecer segurando o botão enquanto o botão pressionado o ataque continua até o soco final caso contrário corta onde o botão foi solto."
  - Evidência: `test_mochi_fruta` passa.

## Stand
- [x] **Z:** "mira automática na âncora e dobra a distância, após a ancora vem uma surra de socos no inimigo e o ultimo soco gera um knockback."
  - Evidência: `test_ocean_man`: pega a 14,6 m, surra de socos, termina a 7,9 m.
- [x] **V:** "ocorre ao redor do jogador o deixando imune a donos externos e move os inimigos de acordo com a corrente." (lido como "danos externos")
  - Evidência: `test_ocean_man`: vida 100→100, corrente gira o alvo 223° em 1,5 s.
- [x] **F:** "algumas das particulas saindo estão pretas e o rastro d'agua deve sempre apontar para baixo."
  - Evidência: foto antes/depois; rastro para baixo.
- [x] **G:** "a onda causa dano constante aos inimigos e paralizia para que eles não fiquem reagindo."
  - Evidência: `test_ocean_man`: 364 de dano em 13,2 s, 0 quadros livre.

## Fruta do Imu
- [x] "criar poderes rápidos e com perseguição baseados no governante imu de one piece, ataques preferencialmente a longa distância."
  - Evidência: `docs/frutas/IMU.md`, `test_golpes_proprios` + 5 fotos.

## Baratie
- [x] "está em cima de uma superficie de grama onde deveria estar só o navio."
  - Evidência: 6 fotos só com mar; `test_baratie_arco` passa.
- [x] "possivelmente por conta da superficie de grama navios do jogador não spawnam na area."
  - Evidência: `test_barcos_no_baratie` passa.

## Customização do jogador
- [x] "topo da cabeça com erro de colisão alterando entre o cabelo preto e a cor de pele do jogador."
  - Evidência: conferido em foto, em um corpo só.

## Geral
- [x] "remover o npc que ensina a usar o geppo sem custo acabou desestabilizando o jogo para o lado dos jogadores que agora ficam usando o céu para evitar o boss ou para mata-lo."
  - Evidência: `test_geppo`, `test_floresta_macacos` e `test_missoes_macacos` passam.
- [~] "uso das sons e os demais baixados em assets godot(importados pelo usuário), para criação de skills para as frutas que ficaram em branco."
  - 11 kits feitos e fotografados (`docs/frutas/FRUTAS_SEM_KIT_23_12.md`); repetindo o teste depois dos últimos ajustes.
- [~] "quando o jogador correndo com o shift ele não consegue clicar no número 1 especificamente, se clicar o efeito visual do shift desaparece."
  - NÃO REPRODUZIDO: `test_shift_e_numeros` 12/12. Hipótese sem prova: o teclado não envia W+Shift+1 juntos. Conferir em outro programa ou trocar pela roda do mouse.
- [x] "passar para as frutas que não tem um clique próprio o clique do combate corpo a corpo do jogador."
  - Evidência: `test_clique_das_frutas` passa.
- [x] "adicionar uma flecha de stand e uma animação de perfuração no peito para o uso da flecha e obtenção de stand, a vendedora de frutas irá vender a flecha do stand junto as frutas por 1 moeda como ocorre com o stand atual."
  - Evidência: `test_flecha_do_stand` passa + fotos do gesto.
