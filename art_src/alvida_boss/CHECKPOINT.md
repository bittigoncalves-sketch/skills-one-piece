# Alvida chefe — checkpoint

Objetivo: produzir no Blockbench a Alvida chefe baseada em `referencia.png` e integrá-la à missão real no Godot.

Referência: silhueta larga, cabelo preto comprido, chapéu claro com faixa vinho e pluma, casaco vinho com bordas e botões dourados, camisa rosa, faixa roxa, calções claros, botas escuras e maça de espinhos. As quatro vistas e a arma devem orientar geometria e proporções.

Contrato verificado: a cinemática usa `PalcoDaAlvida` e o duelo instancia `PersonagemMinePiece` com `DadosEastBlue.ficha("alvida")`. O atual `mp_alvida.glb` tem nós `body`, `head`, `torso`, `right_arm`, `left_arm`, `right_leg`, `left_leg`, `itemMainHand` e `itemOffHand`, além de animações de repouso, locomoção, dano e golpes. Preservar pivôs, nomes e compatibilidade de animação; verificar arma e boca falante antes da substituição. `DadosEastBlue` prefere `pi_alvida.glb` se existir.

Conexão: Blockbench instalado e plugin MCP presente, mas `127.0.0.1:3000/bb-mcp` não respondeu após abrir o aplicativo. Na última verificação, o Blockbench registrou a página do GitHub como URL do plugin em vez do arquivo mcp.js; foi solicitado ao usuário carregar a URL direta. Foi gerado e aberto no Blockbench `alvida_boss_rascunho.bbmodel`, uma blocagem com 149 elementos e nove grupos; a versão em disco foi atualizada depois da abertura. Não é modelo final e não está integrado ao jogo.

Inspeção: `preview_rascunho.png` é render externo da geometria em vista frontal, não captura do jogo. A silhueta, o rosto e a maça ainda não atingem a referência.

Validação pendente: inspecionar visual no Blockbench em vistas frontal, lateral e traseira; exportar fonte editável e GLB; verificar animações, maça, escala, colisão, cena e chefe em execução no Godot; registrar capturas e testes.
