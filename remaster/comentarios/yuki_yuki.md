# Yuki Yuki no Mi

[Galeria de técnicas](../frutas_12/index.html#yuki) · [Prancha de referência](../imagens%20a%20contruir%20asset/yuki%20yuki%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [yuki_yuki.blend](../0.1/yuki_yuki/yuki_yuki.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [yuki_yuki.glb](../0.1/yuki_yuki/yuki_yuki.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/yuki_yuki/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/yuki_yuki/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/yuki_yuki/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Rajada de Neve

**Ação no GLB** `yuki_yuki_Z_Rajada_de_Neve`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 35  ·  local 34

[Vídeo por trás](../0.1/yuki_yuki/previas/costas/Z.mp4) · [Quadro por trás](../0.1/yuki_yuki/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/yuki_yuki/previas/Z.mp4) · [Quadro de estúdio](../0.1/yuki_yuki/previas/Z.png)

### Função da técnica

Lançar uma rajada de neve gelada que causa dano e reduz a velocidade dos inimigos alcançados.

### Movimento e efeitos no clipe

O personagem avança o ombro. O jato claro se alonga entre 15 e 28. Trinta e oito agulhas saem em tempos diferentes entre 13 e 31 e se espalham ao redor do eixo por 20 quadros de voo cada.

### Visão por trás do personagem

O jato claro se destaca do fundo acima do ombro. A perspectiva aproxima as agulhas umas das outras e os cristais soltos ajudam a acompanhar o avanço da rajada.

### Proposta de integração no jogo

Testar a faixa da rajada enquanto avança. Associar dano e lentidão à exposição ao golpe. Controlar a frequência de aplicação por vítima para que a quantidade de agulhas visuais não determine o dano.

### Teste de combate sugerido

Comparar inimigos no eixo, na borda e atrás do lançador. Conferir a perda de velocidade, sua recuperação e a diferença em relação ao congelamento completo de X.

## X — Pilar Congelante

**Ação no GLB** `yuki_yuki_X_Pilar_Congelante`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 98  ·  local 36

[Vídeo por trás](../0.1/yuki_yuki/previas/costas/X.mp4) · [Quadro por trás](../0.1/yuki_yuki/previas/costas/X.png) · [Vídeo de estúdio](../0.1/yuki_yuki/previas/X.mp4) · [Quadro de estúdio](../0.1/yuki_yuki/previas/X.png)

### Função da técnica

Fazer pilares de gelo crescerem ao redor do alvo para prendê-lo e congelá-lo.

### Movimento e efeitos no clipe

O gesto vai em direção ao piso. Dezesseis cristais se elevam num círculo. A subida começa entre 14 e 19 e termina entre 24 e 33. As pontas ficam inclinadas para fora e os anéis marcam o chão.

### Visão por trás do personagem

As pontas surgem dos dois lados da cabeça e formam uma coroa. A fileira próxima encobre o interior da prisão e o centro da tela durante a subida.

### Proposta de integração no jogo

Escolher o centro no solo e avisar a área de formação. Confirmar quem permaneceu dentro ao fechar o anel. Aplicar o congelamento uma vez por vítima e sincronizar a liberação com a retirada da prisão. Evitar empurrar o alvo para baixo do terreno.

### Teste de combate sugerido

Comparar quem escapou durante a subida com quem ficou no centro. Conferir que o segundo perde movimento e volta a agir depois do degelo, sem uma colisão invisível entre os pilares.

## C — Nevasca

**Ação no GLB** `yuki_yuki_C_Nevasca`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/yuki_yuki/previas/costas/C.mp4) · [Quadro por trás](../0.1/yuki_yuki/previas/costas/C.png) · [Vídeo de estúdio](../0.1/yuki_yuki/previas/C.mp4) · [Quadro de estúdio](../0.1/yuki_yuki/previas/C.png)

### Função da técnica

Criar uma nevasca ao redor do usuário para reduzir a visão e a velocidade dos adversários e causar dano contínuo aos que permanecerem na tempestade.

### Movimento e efeitos no clipe

O corpo gira durante a conjuração. Sete faixas helicoidais com pequenos cristais aparecem em alturas e velocidades diferentes. O redemoinho se abre de 13 a 23 e enfraquece de 55 a 65 antes da volta à guarda.

### Visão por trás do personagem

As hélices brancas cortam a silhueta em alturas diferentes e passam pelo centro. Pelos intervalos entre as faixas ainda é possível acompanhar o giro dos braços.

### Proposta de integração no jogo

Centralizar o efeito no usuário e decidir se o centro acompanha seus passos após a conjuração. Calcular o dano por tempo de exposição e reduzir a visão e a velocidade de quem está dentro. Usar as hélices para sinalizar a borda e deixar legível a posição do lançador.

### Teste de combate sugerido

Manter uma vítima dentro e fazer outra atravessar rapidamente. Comparar o dano e verificar se a visão e a velocidade voltam ao normal na saída. Verificar a limpeza se o lançador for interrompido.

## F — Forma de Neve

**Ação no GLB** `yuki_yuki_F_Forma_de_Neve`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 245  ·  local 49

[Vídeo por trás](../0.1/yuki_yuki/previas/costas/F.mp4) · [Quadro por trás](../0.1/yuki_yuki/previas/costas/F.png) · [Vídeo de estúdio](../0.1/yuki_yuki/previas/F.mp4) · [Quadro de estúdio](../0.1/yuki_yuki/previas/F.png)

### Função da técnica

Assumir a Forma de Neve para aumentar mobilidade e resistência e liberar ataques congelantes.

### Movimento e efeitos no clipe

A cobertura azul-clara acompanha cabeça, peito e membros entre 11 e 23. Cristais se abrem sobre os dois ombros e uma coroa se forma na cabeça. Olhos azuis e partículas ressaltam a forma. As peças retornam ao repouso na saída.

### Visão por trás do personagem

Os cristais nos ombros e a coroa alargam o contorno sem bloquear a frente. Os olhos ficam ocultos neste ângulo. As partículas azuis acompanham o retorno à guarda.

### Proposta de integração no jogo

Aplicar os atributos da forma durante a manutenção. Definir quais técnicas passam a congelar e o que acontece com alvos já congelados. Preservar a diferença entre uma rajada que desacelera e um pilar que prende. A animação de entrada, sozinha, não decide essas regras.

### Teste de combate sugerido

Ativar F e testar os mesmos ataques antes e durante a forma. Conferir a política de congelamento escolhida, a posição dos cristais durante a corrida e a remoção dos bônus na saída.
