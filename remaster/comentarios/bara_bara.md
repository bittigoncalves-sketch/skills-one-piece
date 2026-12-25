# Bara Bara no Mi

[Sons separados](../0.1/bara_bara/novo_kit/sons/) · [Guia de áudio](../sons/LEIA.md)

[Novo kit de 19/12](../0.1/bara_bara/novo_kit/LEIA.md) · [Prévia completa](../0.1/bara_bara/novo_kit/bara_bara.mp4) · [Cena Blender](../0.1/bara_bara/novo_kit/bara_bara.blend)

[Cortes Z e X em meia velocidade](../0.1/bara_bara/novo_kit/cortes_z_x.mp4) · [Loop no Blender](../0.1/bara_bara/novo_kit/previas/cortes_z_x.blend)

Clique principal com a direita, secundário com a esquerda, Cortes Aéreos, Gran Fiesta, Buggy Ball e Corte Dimensional.

## Versão anterior de quatro técnicas

[Galeria de técnicas](../frutas_12/index.html#bara) · [Prancha de referência](../imagens%20a%20contruir%20asset/bara%20bara%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

## Arquivos da fruta

- [bara_bara.blend](../0.1/bara_bara/bara_bara.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [bara_bara.glb](../0.1/bara_bara/bara_bara.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/bara_bara/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/bara_bara/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/bara_bara/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Lâminas Dispersas

**Ação no GLB** `bara_bara_Z_Laminas_Dispersas`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 33  ·  local 32

[Vídeo por trás](../0.1/bara_bara/previas/costas/Z.mp4) · [Quadro por trás](../0.1/bara_bara/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/bara_bara/previas/Z.mp4) · [Quadro de estúdio](../0.1/bara_bara/previas/Z.png)

### Função da técnica

Separar os segmentos do corpo e soltar lâminas em leque. A prancha mostra várias trajetórias frontais em alturas diferentes.

### Movimento e efeitos no clipe

O tronco se divide em faixas, as extremidades se afastam e os cortes brilham. Sete gumes partem em sequência a partir de 14. As últimas pontas terminam o percurso perto de 50. As partes se juntam novamente ao final.

### Visão por trás do personagem

A separação dos braços é fácil de ver. Os gumes de frente ficam muito finos e alguns somem atrás do tronco. A vista de estúdio mostra melhor a abertura do leque.

### Proposta de integração no jogo

Distribuir as trajetórias em torno da mira e testar cada percurso entre quadros. Definir o limite de acertos por vítima na salva para que o encontro das pontas na origem não concentre todo o dano. Preservar o controle do personagem no centro.

### Teste de combate sugerido

Usar alvos baixo, alto e lateral. Conferir a abertura do leque e as lacunas entre trajetórias. Após cancelar, cabeça, mãos e pernas devem voltar ao corpo sem deslocar a colisão do jogador.

## X — Giro Desmembrado

**Ação no GLB** `bara_bara_X_Giro_Desmembrado`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 94  ·  local 32

[Vídeo por trás](../0.1/bara_bara/previas/costas/X.mp4) · [Quadro por trás](../0.1/bara_bara/previas/costas/X.png) · [Vídeo de estúdio](../0.1/bara_bara/previas/X.mp4) · [Quadro de estúdio](../0.1/bara_bara/previas/X.png)

### Função da técnica

Fazer os membros separados girarem ao redor do eixo do usuário para atingir adversários que o cercam.

### Movimento e efeitos no clipe

As partes se afastam durante a preparação. O corpo executa duas voltas entre 10 e 49. Seis rastros em alturas diferentes acompanham a órbita e se fecham antes da recomposição.

### Visão por trás do personagem

Os aros em alturas diferentes permitem seguir as duas voltas. Os braços entram e saem dos rastros e a cabeça permanece reconhecível acima deles.

### Proposta de integração no jogo

Detectar contato nas faixas varridas ao redor do eixo, inclusive atrás. Se o giro puder acertar novamente, renovar o contato por volta completa. Os rastros seguem uma mesma rotação e não justificam seis danos simultâneos.

### Teste de combate sugerido

Distribuir alvos em quatro direções e manter um além da órbita. Verificar a ordem dos contatos, a cadência por volta e a recomposição mesmo se a segunda volta for interrompida.

## C — Lâminas Cruzadas

**Ação no GLB** `bara_bara_C_Laminas_Cruzadas`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 155  ·  local 32

[Vídeo por trás](../0.1/bara_bara/previas/costas/C.mp4) · [Quadro por trás](../0.1/bara_bara/previas/costas/C.png) · [Vídeo de estúdio](../0.1/bara_bara/previas/C.mp4) · [Quadro de estúdio](../0.1/bara_bara/previas/C.png)

### Função da técnica

Lançar duas lâminas diagonais em sentidos opostos para formar um X à frente. A região central concentra o encontro dos cortes.

### Movimento e efeitos no clipe

Os braços se cruzam enquanto o tronco flutua dividido. As duas lâminas avançam de 15 a 45 com inclinações opostas. De 27 a 47 há um estouro de fragmentos no cruzamento. O quadro 32 mostra bem as duas diagonais.

### Visão por trás do personagem

As pontas aparecem dos dois lados antes do cruzamento. O tronco esconde parte do encontro das lâminas, mas o brilho entre os segmentos revela o X.

### Proposta de integração no jogo

Calcular os dois segmentos móveis e resolver o encontro com a mesma identificação de ataque. Uma vítima que toque as duas diagonais no mesmo instante recebe um único impacto central, salvo decisão explícita de dano duplo.

### Teste de combate sugerido

Posicionar um alvo em cada diagonal e outro na interseção. Confirmar o acerto nas pontas, a ausência de dano entre as faixas e a contagem de um evento no centro.

## V — Chuva de Retalhos

**Ação no GLB** `bara_bara_V_Chuva_de_Retalhos`

Blender 196–268  ·  GLB 2,40 s  ·  imagem no quadro 235  ·  local 39

[Vídeo por trás](../0.1/bara_bara/previas/costas/V.mp4) · [Quadro por trás](../0.1/bara_bara/previas/costas/V.png) · [Vídeo de estúdio](../0.1/bara_bara/previas/V.mp4) · [Quadro de estúdio](../0.1/bara_bara/previas/V.png)

### Função da técnica

Elevar o corpo fragmentado e lançar uma chuva de lâminas para todos os lados. A ação cobre o entorno do usuário.

### Movimento e efeitos no clipe

Os membros sobem e se separam. Vinte e cinco retalhos saem em quatro grupos a partir de 17, 20, 23 e 26. As trajetórias vão do centro para fora e perdem altura. Anéis no chão mostram a propagação antes de o corpo descer.

### Visão por trás do personagem

A primeira leva se concentra na cintura. Depois as pontas se espalham para os lados e para baixo. Os retalhos próximos passam sob a câmera e o anel no piso indica a expansão.

### Proposta de integração no jogo

Disparar do centro elevado nas direções radiais e encerrar cada trajetória no primeiro obstáculo válido. Tratar os anéis como indicação da propagação. Definir o máximo de contatos de uma salva por alvo, sobretudo perto do centro.

### Teste de combate sugerido

Testar à frente, atrás e nos flancos, com uma parede cobrindo parte do círculo. Conferir que uma lâmina bloqueada não aparece do outro lado e que o usuário termina recomposto.
