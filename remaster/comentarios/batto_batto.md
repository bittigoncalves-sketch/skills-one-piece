# Batto Batto no Mi

[Galeria de técnicas](../frutas_12/index.html#batto) · [Prancha de referência](../imagens%20a%20contruir%20asset/bato%20bato%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [batto_batto.blend](../0.1/batto_batto/batto_batto.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [batto_batto.glb](../0.1/batto_batto/batto_batto.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/batto_batto/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/batto_batto/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/batto_batto/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Mordida Vampírica

**Ação no GLB** `batto_batto_Z_Mordida_Vampirica`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 26  ·  local 25

[Vídeo por trás](../0.1/batto_batto/previas/costas/Z.mp4) · [Quadro por trás](../0.1/batto_batto/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/batto_batto/previas/Z.mp4) · [Quadro de estúdio](../0.1/batto_batto/previas/Z.png)

### Função da técnica

Executar uma mordida rápida de curta distância com as presas. A referência mostra contato direto com a vítima, sem indicar recuperação de vida.

### Movimento e efeitos no clipe

As presas e os olhos surgem entre 6 e 13. O corpo avança com a cabeça inclinada e os braços para trás. A aproximação chega ao máximo no 21. Três rasgos e um clarão junto à boca marcam o contato entre 18 e 42.

### Visão por trás do personagem

A cabeça esconde as presas. A arrancada e os riscos vermelhos que passam acima dela são os principais sinais da mordida. A vista lateral mostra o contato da boca.

### Proposta de integração no jogo

Limitar a investida à superfície livre diante do jogador. Testar um volume curto à frente da boca quando a cabeça alcançar a vítima. Resolver uma mordida por avanço. Manter cura e drenagem como decisões de balanceamento ainda abertas.

### Teste de combate sugerido

Comparar uma vítima ao alcance, outra atrás e um avanço sem alvo. Conferir que a boca coincide com o impacto, que a investida para na parede e que errar não causa dano.

## X — Rajada Sombria

**Ação no GLB** `batto_batto_X_Rajada_Sombria`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 94  ·  local 32

[Vídeo por trás](../0.1/batto_batto/previas/costas/X.mp4) · [Quadro por trás](../0.1/batto_batto/previas/costas/X.png) · [Vídeo de estúdio](../0.1/batto_batto/previas/X.mp4) · [Quadro de estúdio](../0.1/batto_batto/previas/X.png)

### Função da técnica

Disparar energia negra em linha frontal. É a opção de alcance direto da fruta.

### Movimento e efeitos no clipe

O braço se estende e o núcleo escuro parte da mão. Seis caudas negras e magenta se abrem entre 15 e 26. A ponta se concentra no ponto de destino e produz um clarão entre 24 e 46.

### Visão por trás do personagem

O núcleo escuro se confunde com o fundo. As curvas magenta acima do ombro revelam a rajada, mas o comprimento das caudas fica encurtado pela perspectiva.

### Proposta de integração no jogo

Orientar o eixo pela mira no disparo. Colocar a ponta e o clarão no primeiro contato válido ou no fim do alcance. Resolver o impacto uma vez, mesmo com várias caudas visuais. Definir se existe perfuração antes de permitir que continue.

### Teste de combate sugerido

Testar alvo próximo, alvo no limite e parede intermediária. O clarão deve acompanhar o contato real. Uma cauda que ainda se dissipa não deve causar outro golpe.

## C — Enxame de Morcegos

**Ação no GLB** `batto_batto_C_Enxame_de_Morcegos`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 159  ·  local 36

[Vídeo por trás](../0.1/batto_batto/previas/costas/C.mp4) · [Quadro por trás](../0.1/batto_batto/previas/costas/C.png) · [Vídeo de estúdio](../0.1/batto_batto/previas/C.mp4) · [Quadro de estúdio](../0.1/batto_batto/previas/C.png)

### Função da técnica

Invocar uma revoada de morcegos que avança sobre o inimigo. O volume do bando aumenta durante o percurso e se fecha no destino.

### Movimento e efeitos no clipe

O usuário levanta os braços. Quatorze morcegos surgem em grupos entre 14 e 26, com duas asas articuladas por animal. Cada voo dura 33 quadros e descreve uma curva própria. No 36, a revoada está aberta.

### Visão por trás do personagem

Os morcegos se separam acima dos braços e voltam a se agrupar ao longe. Sobre o fundo escuro, as pontas vermelhas são mais visíveis que as asas pequenas.

### Proposta de integração no jogo

Escolher uma direção ou alvo na liberação. Distribuir os contatos ao longo da passagem do bando. Controlar o dano pela sequência, sem gerar um acerto para cada asa. A prancha não especifica perseguição automática.

### Teste de combate sugerido

Mover a vítima transversalmente e observar quais partes do bando realmente passam por ela. Cancelar durante o voo e verificar que as asas e os corpos são removidos juntos.

## F — Transformação Vampírica

**Ação no GLB** `batto_batto_F_Transformacao_Vampirica`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 245  ·  local 49

[Vídeo por trás](../0.1/batto_batto/previas/costas/F.mp4) · [Quadro por trás](../0.1/batto_batto/previas/costas/F.png) · [Vídeo de estúdio](../0.1/batto_batto/previas/F.mp4) · [Quadro de estúdio](../0.1/batto_batto/previas/F.png)

### Função da técnica

Assumir a aparência de um vampiro alado, com presas, casaca e asas abertas. Voo livre, cura e bônus numéricos não estão definidos na prancha.

### Movimento e efeitos no clipe

O corpo escurece e o colete e as abas da casaca acompanham o tronco. As asas se desdobram entre 15 e 32, batem durante a suspensão e se recolhem entre 67 e 81. O personagem desce e recupera a postura.

### Visão por trás do personagem

As asas abertas enquadram a cabeça e a direita passa sobre a mira durante boa parte da suspensão. A casaca aparece entre as asas. As presas só ficam claras de frente.

### Proposta de integração no jogo

Manter a raiz de cada asa presa às costas enquanto a forma estiver ativa. Separar a batida contínua da animação de entrada. Se houver voo controlável, tratar decolagem e aterrissagem como estados próprios, sem presumir que a suspensão do clipe já os implementa.

### Teste de combate sugerido

Ativar de frente, de perfil e perto de uma parede. Verificar simetria, encaixe durante o giro e remoção da casaca, olhos, asas e presas ao encerrar ou trocar de fruta.
