# Pedido de 18/12 (tarde): 27 itens — checkpoint

Estados: [ ] a fazer · [~] em andamento · [x] feito e testado · [v] falta ver no jogo

## A — Defeitos
- [x] 1  Velocidade: ganho máximo +35 %, inteiro só no nível 100 (era ×4,2 no 31). Pulo não foi mexido (ainda chega a ×2,7)
- [x] 2  Mosquete atira (clique; 1 pólvora + 1 bala; recarga 2,5 s; 45 de dano). test_mosquete_do_jogador 7/7
- [v] 4  Baseplate: era o relevo distante cinza (cor única #9b9c92) em volta dos blocos de grama; agora é verde (#769c4c, cache VERSAO 11). Visto em captura de cima; o tom final não foi recapturado
- [x] 5  Engasgos: 23 procedures eram compiladas no meio da luta. 183 aquecem na carga, 676 em segundo plano. Pior quadro 260 → 58–79 ms (headless, sem render). Sobra um pico ao teleportar para ilha nova. Falta playtest
- [x] 18 Tela tremendo no leme: era o balanço de cabeça da câmera (piloto "correndo" parado). Camera recebe velocidade zero no leme. test_camera_barcos/ondas/porao ok; test_navios 41/1 (small_ship 0,17 m, igual sem a mudança). Falta ver em tela
- [x] 20 Árvores "antigas" de longe: eram as bolas lisas do LOD distante (copas); agora são cubos no verde das árvores de blocos (lod_das_ilhas.gd). Perto, os modelos antigos já estavam todos escondidos (medido). Falta ver em tela
- [v] 24 Arma entregue aparece na mão e muda os golpes (mosquete atira a 18 m); espada/machado de ferro agora são aceitos. Armadura continua só como número (sem visual)
- [x] 25 Inimigos miram e ferem companheiros (Doll: 65 de vida em 7 s; antes 0). Falhas antigas sem relação: test_melee_trava, test_avisos_de_comum, 2 linhas de test_aliados_combate

## B — Combate, facções e companheiros
- [v] 6  Espada/katana: arco com volume e ondas com as camadas sólidas (antes NUNCA ligavam: `forte` era definido depois do _ready). Visto em captura 3ª pessoa; test_esgrima só com a falha antiga do save
- [ ] 12 Golpe de espada/katana trava a ação do inimigo (menos chefe e mini-chefe)
- [ ] 15 Ferir um marinheiro faz os marinheiros próximos atacarem quem feriu
- [ ] 17 Piratas e marinheiros brigam entre si
- [ ] 22 Chefes e mini-chefes de facções diferentes brigam
- [ ] 16 Piratas não nascem perto das vilas
- [ ] 21 Recrutador: recruta qualquer NPC inimigo ou chefe; todos entram em nível baixo, força de pirata comum
- [ ] 28 Doll luta com o corpo a corpo que o jogador está usando (combo e animações do jogador)
- [ ] 26 Companheiro morto volta em 1 min, ao lado do jogador, com cronômetro
- [ ] 23 Companheiros em cards com foto; tirar "consumir" da aba

## C — Navio
- [ ] 7  Pilotar coloca a tripulação no navio sozinho (sem menu)
- [ ] 8  Leme atrás e no alto (sobre a cabine do capitão, se houver)
- [ ] 9  Clique esquerdo/direito dispara os canhões daquele lado no alvo mais próximo (senão, em frente); nº de tiros = canhões do lado e tripulantes
- [ ] 10 Inventário do navio: segundo inventário ao lado do do jogador, com desenhos 2D
- [x] 19 Sobe-e-desce lento: ±0,16 m, ciclo de 4,5 s (barco.gd BALANCO_*). Falta ver em tela

## D — Inventário, personagem, mundo
- [ ] 11 Tirar os textos à direita do inventário (pesca, armas, materiais)
- [ ] 13 Tirar a armadura tira também a roupa
- [ ] 14 Personagem inicial cinza, sem rosto, só de cueca; o jogador personaliza
- [ ] 3  Grama baixa e sem grama conforme o bloco; regiões de grama alta pré-programadas
- [ ] 27 Chef que vende comida em todas as vilas de todas as ilhas, com facho de luz amarela

## Contexto que continua valendo
- Frutas do Codex: lote 1 entregue e sem playtest (docs/frutas/FRUTAS_CODEX_LOTE_1.md). Nada commitado.
- Testes do Godot: um por vez, com teto de memória.
