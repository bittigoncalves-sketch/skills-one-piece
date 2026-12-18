# Oto Oto no Mi

[Galeria de técnicas](../frutas_12/index.html#oto) · [Prancha de referência](../imagens%20a%20contruir%20asset/oto%20oto%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

## Arquivos da fruta

- [oto_oto.blend](../0.1/oto_oto/oto_oto.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [oto_oto.glb](../0.1/oto_oto/oto_oto.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/oto_oto/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/oto_oto/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/oto_oto/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Onda Sonora

**Ação no GLB** `oto_oto_Z_Onda_Sonora`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 36  ·  local 35

[Vídeo por trás](../0.1/oto_oto/previas/costas/Z.mp4) · [Quadro por trás](../0.1/oto_oto/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/oto_oto/previas/Z.mp4) · [Quadro de estúdio](../0.1/oto_oto/previas/Z.png)

### Função da técnica

Emitir ondas sonoras concêntricas que avançam a partir da mão e atingem os inimigos no caminho.

### Movimento e efeitos no clipe

O ombro gira e a mão aponta para a frente. Oito aros de diâmetro crescente aparecem em sequência desde 13. Cada aro oscila em profundidade. O brilho entre 27 e 43 representa o contato na extremidade do feixe.

### Visão por trás do personagem

Os aros se encaixam uns dentro dos outros acima da cabeça. A abertura deixa o clarão de contato visível entre as linhas. A distância entre as ondas aparece melhor de lado.

### Proposta de integração no jogo

Calcular a progressão da frente sonora a partir do emissor. Usar uma seção transversal que se alarga com a distância. Definir a cadência de acerto pelo pulso sonoro em vez de contar cada aro como um projétil.

### Teste de combate sugerido

Alinhar uma vítima perto e outra longe. O contato deve chegar à primeira antes da segunda. Um alvo lateral pode entrar na parte mais larga da frente sem tocar a parte estreita.

## X — Explosão Sônica

**Ação no GLB** `oto_oto_X_Explosao_Sonica`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 94  ·  local 32

[Vídeo por trás](../0.1/oto_oto/previas/costas/X.mp4) · [Quadro por trás](../0.1/oto_oto/previas/costas/X.png) · [Vídeo de estúdio](../0.1/oto_oto/previas/X.mp4) · [Quadro de estúdio](../0.1/oto_oto/previas/X.png)

### Função da técnica

Produzir um estrondo concentrado num ponto à frente e liberar uma explosão sônica de alta intensidade na área.

### Movimento e efeitos no clipe

O tronco acompanha o golpe para baixo. Quatro anéis verticais começam entre 19 e 25. Um feixe de estilhaços se abre de 21 a 43 sobre o ponto de impacto. Ondas horizontais percorrem o chão.

### Visão por trás do personagem

A estrela branca se abre logo além do ombro e ofusca o ponto de impacto. O arco vertical e os círculos no chão continuam visíveis depois do clarão.

### Proposta de integração no jogo

Usar o ponto indicado pela mira para centralizar a explosão. Avaliar os alvos em torno desse centro e aplicar um impacto concentrado. O lançamento de vítimas para cima aparece na ilustração e pode ser testado como reação complementar.

### Teste de combate sugerido

Colocar um alvo perto do lançador, outro no centro do estrondo e um terceiro fora do raio. Conferir a origem do impacto e a ausência de acertos extras pelas linhas luminosas.

## C — Projéteis Musicais

**Ação no GLB** `oto_oto_C_Projeteis_Musicais`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 160  ·  local 37

[Vídeo por trás](../0.1/oto_oto/previas/costas/C.mp4) · [Quadro por trás](../0.1/oto_oto/previas/costas/C.png) · [Vídeo de estúdio](../0.1/oto_oto/previas/C.mp4) · [Quadro de estúdio](../0.1/oto_oto/previas/C.png)

### Função da técnica

Enviar projéteis em forma de notas musicais que perseguem inimigos e explodem ao contato.

### Movimento e efeitos no clipe

O pulso conduz a melodia. Sete notas saem com intervalo de quatro quadros a partir do 12. Cada uma segue uma curva de 23 quadros e produz um pequeno clarão. O arquivo usa destinos fixos para demonstrar o percurso.

### Visão por trás do personagem

As notas passam por cima da mão e da cabeça. De perfil parecem traços luminosos curtos, com pouco espaço entre si. A vista de estúdio permite distinguir o desenho de cada nota.

### Proposta de integração no jogo

Selecionar um alvo válido por nota e atualizar a direção durante o voo, com limite de curva. Encerrar cada nota no primeiro impacto e gerar a explosão ali. Se o alvo desaparecer, manter a última direção até expirar ou atingir um obstáculo.

### Teste de combate sugerido

Fazer o alvo mudar de direção, esconder-se atrás de uma parede e desaparecer durante a salva. Verificar que as notas acompanham o movimento possível e que cada uma explode no máximo uma vez.

## V — Onda Sônica Massiva

**Ação no GLB** `oto_oto_V_Onda_Sonica_Massiva`

Blender 196–268  ·  GLB 2,40 s  ·  imagem no quadro 236  ·  local 40

[Vídeo por trás](../0.1/oto_oto/previas/costas/V.mp4) · [Quadro por trás](../0.1/oto_oto/previas/costas/V.png) · [Vídeo de estúdio](../0.1/oto_oto/previas/V.mp4) · [Quadro de estúdio](../0.1/oto_oto/previas/V.png)

### Função da técnica

Varrer uma faixa ampla à frente com uma onda sonora colossal, causando dano elevado e empurrando os inimigos alcançados.

### Movimento e efeitos no clipe

O usuário abre os braços. Oito arcos com marcas radiais aumentam de largura e altura desde 12. O último atinge a abertura máxima no 35. Os anéis no piso reforçam a direção da varredura. Os arcos se apagam em sequência.

### Visão por trás do personagem

Os semicírculos ocupam os dois lados e passam por cima do jogador. As marcas radiais deixam clara a largura da onda e os aros no chão mostram até onde ela se abre.

### Proposta de integração no jogo

Deslocar a frente de pressão para longe do lançador. Testar a faixa já percorrida a cada atualização e aplicar impulso no sentido de avanço. Controlar um contato por vítima nessa passagem para evitar que a mesma onda a empurre repetidamente.

### Teste de combate sugerido

Testar um grupo espalhado na largura da onda e um inimigo atrás. Verificar o alcance lateral crescente e o sentido do recuo mesmo quando a câmera gira depois do disparo.
