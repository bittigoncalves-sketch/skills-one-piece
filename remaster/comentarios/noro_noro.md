# Noro Noro no Mi

[Galeria de técnicas](../frutas_12/index.html#noro) · [Prancha de referência](../imagens%20a%20contruir%20asset/noro%20noro%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

## Arquivos da fruta

- [noro_noro.blend](../0.1/noro_noro/noro_noro.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [noro_noro.glb](../0.1/noro_noro/noro_noro.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/noro_noro/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/noro_noro/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/noro_noro/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Tiro Noro Noro

**Ação no GLB** `noro_noro_Z_Tiro_Noro_Noro`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 33  ·  local 32

[Vídeo por trás](../0.1/noro_noro/previas/costas/Z.mp4) · [Quadro por trás](../0.1/noro_noro/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/noro_noro/previas/Z.mp4) · [Quadro de estúdio](../0.1/noro_noro/previas/Z.png)

### Função da técnica

Disparar um feixe de lentidão para atingir um inimigo à distância e reduzir sua velocidade.

### Movimento e efeitos no clipe

A mão aponta para a frente. Uma espiral gira na palma desde 13. O feixe se estende de 15 a 28 e a ampulheta cresce entre 24 e 33 sobre o ponto de contato. O clarão termina no 45.

### Visão por trás do personagem

A cabeça esconde a espiral inicial. O risco rosa e a ampulheta no alto indicam o destino, à esquerda do centro da tela. O feixe parece curto nesta perspectiva.

### Proposta de integração no jogo

Traçar o disparo da mão até a primeira vítima válida. Aplicar a lentidão no contato e acompanhar o alvo com a ampulheta. Ao errar, deixar o feixe se dissipar sem criar um estado em outra vítima.

### Teste de combate sugerido

Comparar uma vítima em movimento com outra fora da linha. A primeira deve perder velocidade no contato e voltar ao ritmo inicial quando a ampulheta desaparecer.

## X — Anel de Lentidão

**Ação no GLB** `noro_noro_X_Anel_de_Lentidao`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 100  ·  local 38

[Vídeo por trás](../0.1/noro_noro/previas/costas/X.mp4) · [Quadro por trás](../0.1/noro_noro/previas/costas/X.png) · [Vídeo de estúdio](../0.1/noro_noro/previas/X.mp4) · [Quadro de estúdio](../0.1/noro_noro/previas/X.png)

### Função da técnica

Expandir anéis de energia ao redor do usuário, desacelerando os inimigos que a frente circular alcançar.

### Movimento e efeitos no clipe

O jogador abre os dois braços. Quatro ondas começam nos quadros 12, 16, 20 e 24 e se expandem rente ao solo. As ampulhetas nos quatro lados ilustram alvos possíveis, sem impor um limite de quatro vítimas.

### Visão por trás do personagem

Os aros se afastam dos pés. As ampulhetas laterais ficam bem separadas, enquanto a mais próxima passa sobre a silhueta. A borda do anel sai do quadro embaixo.

### Proposta de integração no jogo

Medir a distância ao centro entre o raio anterior e o atual de cada onda. Reconhecer a passagem da borda mesmo em alta velocidade. Renovar a lentidão da mesma execução sem multiplicar a penalidade a cada anel.

### Teste de combate sugerido

Colocar um inimigo perto e outro na periferia. O próximo deve ser afetado primeiro. Fazer um terceiro entrar atrás da última onda e confirmar que o piso não continua ativo.

## C — Marcação Noro Noro

**Ação no GLB** `noro_noro_C_Marcacao_Noro_Noro`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/noro_noro/previas/costas/C.mp4) · [Quadro por trás](../0.1/noro_noro/previas/costas/C.png) · [Vídeo de estúdio](../0.1/noro_noro/previas/C.mp4) · [Quadro de estúdio](../0.1/noro_noro/previas/C.png)

### Função da técnica

Marcar uma vítima específica com lentidão intensa por alguns segundos. A marca deve continuar identificando o mesmo inimigo enquanto ele se move.

### Movimento e efeitos no clipe

A mão permanece apontada. A ampulheta grande se forma de 18 a 26. Quatro ecos percorrem o ponto marcado e os círculos no chão ajudam a localizar a vítima. A demonstração usa um ponto fixo no espaço.

### Visão por trás do personagem

A marca se mantém acima dos círculos no chão. Vista quase de perfil, a ampulheta parece estreita. A permanência no mesmo ponto ajuda a distingui-la do tiro de Z.

### Proposta de integração no jogo

Validar o alvo na aplicação e guardar sua identidade. Prender o indicador acima da cabeça e aplicar a penalidade somente nele. A marca é mais intensa que o disparo comum, mas a proporção entre as duas intensidades ainda precisa de ajuste.

### Teste de combate sugerido

Fazer duas vítimas trocarem de posição após a marcação. A ampulheta e a lentidão devem permanecer na vítima inicial. Destruir o alvo deve encerrar a marca.

## V — Explosão de Tempo

**Ação no GLB** `noro_noro_V_Explosao_de_Tempo`

Blender 196–268  ·  GLB 2,40 s  ·  imagem no quadro 235  ·  local 39

[Vídeo por trás](../0.1/noro_noro/previas/costas/V.mp4) · [Quadro por trás](../0.1/noro_noro/previas/costas/V.png) · [Vídeo de estúdio](../0.1/noro_noro/previas/V.mp4) · [Quadro de estúdio](../0.1/noro_noro/previas/V.png)

### Função da técnica

Liberar uma explosão temporal ampla que causa forte lentidão em vários adversários na região atingida.

### Movimento e efeitos no clipe

O usuário ergue os braços e surge um mostrador gigante. Os dois ponteiros percorrem arcos de tamanhos diferentes entre 14 e 43. O clarão de 28 a 49 e as ondas no piso indicam a descarga diante do usuário.

### Visão por trás do personagem

O mostrador fica acima dos braços e os ponteiros continuam visíveis durante a descarga. O clarão cobre o miolo por um instante, mas a circunferência continua legível.

### Proposta de integração no jogo

Resolver o centro da explosão na direção escolhida e avaliar os inimigos dentro da área durante a descarga. Aplicar uma lentidão forte por vítima. Congelar completamente o tempo ou pausar o mundo extrapolaria a descrição da prancha.

### Teste de combate sugerido

Verificar a reação simultânea de alvos no centro e nas bordas. Um personagem distante deve continuar em velocidade normal. Conferir que o relógio não altera o tempo global da cena.
