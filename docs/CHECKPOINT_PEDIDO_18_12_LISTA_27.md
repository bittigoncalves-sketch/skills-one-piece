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
- [x] 12 Espada/katana corta o golpe do inimigo comum por 0,7 s (soco, aviso e técnica); chefe e mini-chefe seguem. test_lamina_interrompe 0 falhas. Falta playtest
- [x] 15 Ferir marinheiro chama os marinheiros a até 20 m contra quem feriu (test_brigas_de_npc)
- [x] 17 Marinha x pirata brigam. A briga NÃO mata (piso de 10 % da vida): morte conta missão/XP sem olhar quem matou. Falta playtest
- [x] 22 Chefes e mini-chefes de facções diferentes brigam (mesma regra; bandos diferentes)
- [x] 16 Spawn natural de pirata não nasce a menos de 45 m de vila (77 casas de vila achadas). Piratas fixos de missão/mapa seguem. test_spawn_natural: só o Baratie falha, igual sem a mudança
- [x] 21 Recrutador oferece todo NPC/chefe derrotado (aparência dele, combate e vida de pirata comum, 40 moedas). test_recrutar_derrotado 0 falhas; test_comercio_macacos velho (espera 100 moedas)
- [x] 28 Doll copia o combo do estilo que o jogador tem na mão (nº de golpes, peso, ritmo, arma), com os clipes dela e aviso vermelho; esqueleto dela não aceita as poses do jogador. 20,4 % da vida no golpe forte (test_doll_espelha)
- [x] 26 Companheiro caído ou morto volta em 60 s ao lado do jogador, vida cheia, com cronômetro na etiqueta e no HUD (test_companheiros 42/0)
- [v] 23 Cards de companheiro com foto 3D parada; botões "Consumir" saíram da aba. Visto em captura

## C — Navio
- [x] 7  Y no barco embarca sozinho (equipe e disponíveis) e vai ao leme, sem janela; com a Nami, ela conduz. test_tripulacao 56/0
- [v] 8  Posto do piloto sobre a cabine nos 4 navios do remaster (visto em captura); nos demais fica o leme, que já era alto. test_navios 42/0, navio_base 16/0
- [x] 9  Clique esq./dir. no leme dispara aquele bordo: alvo mais próximo (70 m) ou à frente; balas = min(canhões do bordo, tripulantes); recarga 4 s, 60 de dano. navio_base ganhou 8 canhões no catálogo. test_canhoes 0 falhas
- [x] 10 Mochila e inventário do navio lado a lado em grade com ícones; E no barco abre; clicar move os itens (test_porao 17/0). Falta ver em tela
- [x] 19 Sobe-e-desce lento: ±0,16 m, ciclo de 4,5 s (barco.gd BALANCO_*). Falta ver em tela

## D — Inventário, personagem, mundo
- [x] 11 Painel da direita (pesca, armas, materiais) oculto; lâminas se empunham pelo botão direito no item
- [x] 13 Tirar a armadura deixa a parte sem roupa (vestes 15/0)
- [v] 14 Personagem novo: cinza, careca, sem rosto, descalço, de cueca; opções "sem …" na personalização. Visto em captura; save existente não muda
- [v] 3  Grama: manchas fixas sem grama (17 %), curta (18 %), alta (18 %) e curta na borda com estrada/pedra/areia. Visto em captura
- [x] 27 Chef com facho amarelo em toda vila (23) e, sem vila, ao lado do cais: 29 de 29 ilhas (test_chefs_das_vilas). Falta ver em tela

## Contexto que continua valendo
- Frutas do Codex: lote 1 entregue e sem playtest (docs/frutas/FRUTAS_CODEX_LOTE_1.md). Nada commitado.
- Testes do Godot: um por vez, com teto de memória.
