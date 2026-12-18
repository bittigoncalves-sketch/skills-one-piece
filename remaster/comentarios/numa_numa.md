# Numa Numa no Mi

[Galeria de técnicas](../frutas_12/index.html#numa) · [Prancha de referência](../imagens%20a%20contruir%20asset/numa%20numa%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

## Arquivos da fruta

- [numa_numa.blend](../0.1/numa_numa/numa_numa.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [numa_numa.glb](../0.1/numa_numa/numa_numa.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/numa_numa/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/numa_numa/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/numa_numa/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Prisão de Pântano

**Ação no GLB** `numa_numa_Z_Prisao_de_Pantano`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 33  ·  local 32

[Vídeo por trás](../0.1/numa_numa/previas/costas/Z.mp4) · [Quadro por trás](../0.1/numa_numa/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/numa_numa/previas/Z.mp4) · [Quadro de estúdio](../0.1/numa_numa/previas/Z.png)

### Função da técnica

Criar uma poça de pântano sob o inimigo e conter seu deslocamento com lama que sobe ao redor do corpo.

### Movimento e efeitos no clipe

O braço conduz a lama ao ponto frontal. A poça se abre e quatro laços grossos começam a subir entre 13 e 19. Cada volta atinge uma altura diferente e as gotas se desfazem quando a lama baixa.

### Visão por trás do personagem

A poça se distingue do piso pelo contorno irregular. A mão cobre parte da base e as voltas superiores mostram a lama subindo no ponto de captura.

### Proposta de integração no jogo

Validar a posição no solo e selecionar quem ocupa a poça no fechamento. Conter a translação horizontal da vítima presa até a lama ceder. Definir separadamente se ela ainda pode atacar. Evitar afundar fisicamente o corpo através do piso.

### Teste de combate sugerido

Entrar antes e depois do fechamento. O alvo contido deve recuperar o movimento ao sair do estado. Conferir que a poça vazia não prende alguém fora dos limites.

## X — Jato Lamacento

**Ação no GLB** `numa_numa_X_Jato_Lamacento`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 94  ·  local 32

[Vídeo por trás](../0.1/numa_numa/previas/costas/X.mp4) · [Quadro por trás](../0.1/numa_numa/previas/costas/X.png) · [Vídeo de estúdio](../0.1/numa_numa/previas/X.mp4) · [Quadro de estúdio](../0.1/numa_numa/previas/X.png)

### Função da técnica

Projetar uma rajada de lama em linha frontal. A força visual vem da massa concentrada lançada pela mão.

### Movimento e efeitos no clipe

O jogador avança o ombro. Sete filamentos grossos se esticam entre 15 e 27. Vinte e quatro respingos saem em momentos diferentes, seguem trajetórias curvas e desaparecem além da ponta do jato.

### Visão por trás do personagem

O jato sai por trás da cabeça e parece curto. Os respingos que se separam da ponta indicam a direção do disparo. A vista de estúdio revela melhor o alcance visual.

### Proposta de integração no jogo

Testar o volume central da rajada entre a palma e o ponto de colisão. Fazer os respingos se espalharem no impacto. A descrição não especifica prisão, cegueira ou lentidão para este disparo.

### Teste de combate sugerido

Comparar contato com o centro e passagem sob respingos laterais. O primeiro deve produzir impacto. Uma parede deve encurtar o jato e impedir dano atrás dela.

## C — Mergulho no Pântano

**Ação no GLB** `numa_numa_C_Mergulho_no_Pantano`

Blender 123–213  ·  GLB 3,00 s  ·  imagem no quadro 172  ·  local 49

[Vídeo por trás](../0.1/numa_numa/previas/costas/C.mp4) · [Quadro por trás](../0.1/numa_numa/previas/costas/C.png) · [Vídeo de estúdio](../0.1/numa_numa/previas/C.mp4) · [Quadro de estúdio](../0.1/numa_numa/previas/C.png)

### Função da técnica

Afundar o próprio corpo na lama, deslocar-se pelo pântano e emergir no destino. É um recurso de mobilidade.

### Movimento e efeitos no clipe

O usuário abaixa o tronco e submerge entre 11 e 23. A cabeça e os olhos ficam próximos da superfície. Cinco marolas acompanham o percurso. O corpo sobe entre 66 e 80. A prévia usa um piso opaco para ocultar a parte submersa.

### Visão por trás do personagem

A cabeça continua visível sobre a lama e as marolas dão uma referência de deslocamento. O piso opaco oculta as pernas durante o mergulho.

### Proposta de integração no jogo

Manter a colisão de navegação sobre o terreno e baixar apenas a representação visual. Guiar a trilha pela direção real. Validar o ponto livre de saída e manter o jogador no destino, sem reproduzir a volta da demonstração. Invulnerabilidade não foi especificada.

### Teste de combate sugerido

Mergulhar em terreno plano e junto a uma quina. Bloquear a passagem por paredes. Cancelar no meio e confirmar que o corpo reaparece acima do chão, com câmera e controle restaurados.

## V — Monstro do Pântano

**Ação no GLB** `numa_numa_V_Monstro_do_Pantano`

Blender 214–304  ·  GLB 3,00 s  ·  imagem no quadro 258  ·  local 44

[Vídeo por trás](../0.1/numa_numa/previas/costas/V.mp4) · [Quadro por trás](../0.1/numa_numa/previas/costas/V.png) · [Vídeo de estúdio](../0.1/numa_numa/previas/V.mp4) · [Quadro de estúdio](../0.1/numa_numa/previas/V.png)

### Função da técnica

Erguer uma criatura de lama de grande porte e usar os braços pesados para atacar a região à sua frente.

### Movimento e efeitos no clipe

A base se espalha no piso. O colosso cresce entre 14 e 32 e as duas garras se armam entre 21 e 37. Os golpes são defasados, com os braços atingindo a maior inclinação perto de 47 e 59. A massa desaba até 84.

### Visão por trás do personagem

Os olhos brancos da criatura ficam voltados para a câmera. Os braços abrem dos dois lados do jogador e descem em momentos diferentes. O corpo da criatura esconde parte da poça.

### Proposta de integração no jogo

Orientar a criatura para a região escolhida. Usar volumes separados para as duas garras durante a descida. Cada braço pode produzir um contato próprio. Os dedos e o lodo pendente pertencem à mesma mão. Encerrar a invocação ao terminar a sequência.

### Teste de combate sugerido

Dispor vítimas sob cada mão e uma atrás da criatura. Conferir a ordem dos ataques e a ausência de colisão ofensiva durante o surgimento e após o colapso.
