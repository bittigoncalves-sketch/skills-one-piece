# Ori Ori no Mi

[Galeria de técnicas](../frutas_12/index.html#ori) · [Prancha de referência](../imagens%20a%20contruir%20asset/ori%20ori%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

## Arquivos da fruta

- [ori_ori.blend](../0.1/ori_ori/ori_ori.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [ori_ori.glb](../0.1/ori_ori/ori_ori.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/ori_ori/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/ori_ori/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/ori_ori/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Algemas Negras

**Ação no GLB** `ori_ori_Z_Algemas_Negras`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 33  ·  local 32

[Vídeo por trás](../0.1/ori_ori/previas/costas/Z.mp4) · [Quadro por trás](../0.1/ori_ori/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/ori_ori/previas/Z.mp4) · [Quadro de estúdio](../0.1/ori_ori/previas/Z.png)

### Função da técnica

Lançar algemas negras e imobilizar um inimigo. As correntes fazem a ligação visual entre a mão do usuário e a vítima capturada.

### Movimento e efeitos no clipe

O braço se estende e duas correntes se desenrolam. A algema viaja da mão ao ponto de captura entre 14 e 28. Um pulso violeta de 24 a 41 assinala o fechamento do aro.

### Visão por trás do personagem

A algema aparece quase de perfil acima da cabeça. Os elos têm pouco contraste com o fundo e se sobrepõem. O pulso violeta identifica o instante do fechamento.

### Proposta de integração no jogo

Verificar a trajetória antes de prender. Fechar a algema sobre a vítima atingida, bloquear o deslocamento e atualizar as duas extremidades da corrente se o lançador se mover. Liberar o vínculo ao término da contenção.

### Teste de combate sugerido

Acertar uma vítima em corrida e depois errar o disparo. Confirmar que a primeira para no fechamento e que o erro não deixa ninguém preso. Trocar de cena com o vínculo ativo e conferir a limpeza.

## X — Gaiola de Ferro

**Ação no GLB** `ori_ori_X_Gaiola_de_Ferro`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 94  ·  local 32

[Vídeo por trás](../0.1/ori_ori/previas/costas/X.mp4) · [Quadro por trás](../0.1/ori_ori/previas/costas/X.png) · [Vídeo de estúdio](../0.1/ori_ori/previas/X.mp4) · [Quadro de estúdio](../0.1/ori_ori/previas/X.png)

### Função da técnica

Erguer uma gaiola de ferro ao redor do alvo para limitar o espaço em que ele pode se mover.

### Movimento e efeitos no clipe

O jogador baixa o gesto em direção ao solo. Os pilares se estendem entre 17 e 30. As barras, os aros horizontais e as pontas fecham uma cela quadrada, acompanhada por partículas e ondas no piso.

### Visão por trás do personagem

As barras sobem acima dos ombros e deixam frestas visíveis. A cabeça do jogador encobre a parte baixa da cela. O teto e os cantos mostram quando a montagem termina.

### Proposta de integração no jogo

Assentar a base em terreno válido. Ativar a barreira no fechamento e permitir movimento dentro da cela. Resolver sobreposição de personagens com as barras antes de criar a colisão. Liberar a passagem quando a gaiola recolher.

### Teste de combate sugerido

Testar uma vítima dentro, outra junto à borda e uma fora. A de dentro pode mudar de posição sem atravessar as grades. Ao terminar, verificar que nenhuma parede invisível permanece.

## C — Correntes de Repressão

**Ação no GLB** `ori_ori_C_Correntes_de_Repressao`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/ori_ori/previas/costas/C.mp4) · [Quadro por trás](../0.1/ori_ori/previas/costas/C.png) · [Vídeo de estúdio](../0.1/ori_ori/previas/C.mp4) · [Quadro de estúdio](../0.1/ori_ori/previas/C.png)

### Função da técnica

Prender vários inimigos com correntes independentes e trazê-los para perto do usuário.

### Movimento e efeitos no clipe

Três destinos ilustrativos recebem dois cabos e uma algema cada. Os aros fecham por volta de 28. O corpo recua os braços e, entre 36 e 51, os pontos presos se aproximam da mão enquanto os cabos encurtam.

### Visão por trás do personagem

Os caminhos se abrem em leque e depois convergem para a mão. O par central se mistura com a cabeça do jogador. As correntes laterais mostram melhor o puxão.

### Proposta de integração no jogo

Criar um vínculo por vítima válida e iniciar a tração apenas após o fechamento. Aproximar cada alvo até uma distância livre de colisão. Se um caminho estiver bloqueado, interromper aquela tração sem soltar os outros alvos.

### Teste de combate sugerido

Usar três vítimas, uma atrás de um obstáculo. Comparar o comprimento dos cabos e confirmar que as vítimas livres se aproximam, sem atravessar o usuário ou amontoar os corpos no mesmo ponto.

## V — Prisão Absoluta

**Ação no GLB** `ori_ori_V_Prisao_Absoluta`

Blender 196–268  ·  GLB 2,40 s  ·  imagem no quadro 237  ·  local 41

[Vídeo por trás](../0.1/ori_ori/previas/costas/V.mp4) · [Quadro por trás](../0.1/ori_ori/previas/costas/V.png) · [Vídeo de estúdio](../0.1/ori_ori/previas/V.mp4) · [Quadro de estúdio](../0.1/ori_ori/previas/V.png)

### Função da técnica

Fechar uma prisão reforçada em uma região maior, retendo em conjunto os inimigos capturados durante o fechamento.

### Movimento e efeitos no clipe

A cela se ergue de 17 a 30. Duas correntes diagonais se cruzam de 26 a 34 e a fechadura aparece de 31 a 37. O cadeado central marca o fim da montagem. A prévia mostra a estrutura completa no 41.

### Visão por trás do personagem

A prisão ocupa mais largura que a gaiola de X. As diagonais ficam visíveis nos dois lados, mas a cabeça se sobrepõe à parte inferior do cadeado. O aro no chão delimita a base.

### Proposta de integração no jogo

Delimitar a área antes de subir a grade. Resolver quais vítimas estão dentro ao selar e manter uma única prisão compartilhada. Desativar a colisão no momento da abertura e remover correntes e cadeado junto com as barras.

### Teste de combate sugerido

Prender várias vítimas e remover uma delas antes do fim. A cela deve continuar para as demais. No encerramento, todas devem sair sem restrição e sem nova captura pelo efeito que se dissipa.
