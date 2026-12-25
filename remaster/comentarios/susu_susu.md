# Susu Susu no Mi

[Sons separados](../0.1/susu_susu/novo_kit/sons/) · [Guia de áudio](../sons/LEIA.md)

[Novo kit de Fuligem](../0.1/susu_susu/novo_kit/LEIA.md) · [Vídeo completo](../0.1/susu_susu/novo_kit/susu_susu.mp4) · [Cena Blender](../0.1/susu_susu/novo_kit/susu_susu.blend) · [GLB](../0.1/susu_susu/novo_kit/susu_susu.glb)

Caçada de Karasu em Z, Lanças de Fuligem em X, Enxame de Corvos em C e Voo dos Sete Corvos em F.

## Versão anterior de quatro técnicas

[Galeria de técnicas](../frutas_12/index.html#susu) · [Prancha de referência](../imagens%20a%20contruir%20asset/susu%20susu%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [susu_susu.blend](../0.1/susu_susu/susu_susu.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [susu_susu.glb](../0.1/susu_susu/susu_susu.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/susu_susu/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/susu_susu/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/susu_susu/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Nuvem de Fuligem

**Ação no GLB** `susu_susu_Z_Nuvem_de_Fuligem`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 40  ·  local 39

[Vídeo por trás](../0.1/susu_susu/previas/costas/Z.mp4) · [Quadro por trás](../0.1/susu_susu/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/susu_susu/previas/Z.mp4) · [Quadro de estúdio](../0.1/susu_susu/previas/Z.png)

### Função da técnica

Disparar uma massa de fuligem que empurra o inimigo e prejudica temporariamente sua visão.

### Movimento e efeitos no clipe

O braço projeta filamentos escuros. Doze massas de cinza saem em sequência desde 14, se acumulam à frente e cobrem a região de contato. As partículas se desfazem até 59.

### Visão por trás do personagem

A massa escura cresce acima do ombro e se mistura com o fundo. A borda violeta ajuda a localizar a ponta da nuvem, mas é difícil distinguir os filamentos na saída da mão.

### Proposta de integração no jogo

Resolver o primeiro contato da frente de fuligem com cada vítima. Aplicar um empurrão e associar a perda de visibilidade a quem foi atingido. Limitar a obstrução à visão da vítima e restaurá-la quando a cinza se dissipar.

### Teste de combate sugerido

Comparar a visão de quem lançou, de quem foi atingido e de um observador. Apenas o atingido deve sofrer a obstrução. Verificar que o recuo não se repete por partícula.

## X — Corvos de Fuligem

**Ação no GLB** `susu_susu_X_Corvos_de_Fuligem`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 96  ·  local 34

[Vídeo por trás](../0.1/susu_susu/previas/costas/X.mp4) · [Quadro por trás](../0.1/susu_susu/previas/costas/X.png) · [Vídeo de estúdio](../0.1/susu_susu/previas/X.mp4) · [Quadro de estúdio](../0.1/susu_susu/previas/X.png)

### Função da técnica

Formar corvos de fuligem que perseguem a vítima e atacam em sequência.

### Movimento e efeitos no clipe

O personagem levanta os braços e seis corvos se destacam do bando. Os primeiros saem no 14 e os últimos no 26. As duas asas de cada ave batem separadamente. As curvas abrem espaço entre os corvos e convergem sobre o alvo de demonstração.

### Visão por trás do personagem

Os corvos se separam em arco acima dos braços. As asas escuras perdem contraste contra o fundo e se sobrepõem na convergência. A vista lateral mostra melhor cada voo.

### Proposta de integração no jogo

Manter uma trajetória por ave, ajustada à posição da vítima. Detectar o contato com o corpo do corvo e desfazê-lo depois da investida. As asas acompanham a curva. A perseguição de um alvo móvel precisa ser calculada pelo jogo.

### Teste de combate sugerido

Fazer a vítima correr lateralmente e trocar de altura. Conferir que as aves ainda em voo acompanham o alvo e que as já consumidas não voltam para outro ataque.

## C — Cúpula de Sufocação

**Ação no GLB** `susu_susu_C_Cupula_de_Sufocacao`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/susu_susu/previas/costas/C.mp4) · [Quadro por trás](../0.1/susu_susu/previas/costas/C.png) · [Vídeo de estúdio](../0.1/susu_susu/previas/C.mp4) · [Quadro de estúdio](../0.1/susu_susu/previas/C.png)

### Função da técnica

Formar uma cúpula de fuligem densa que reduz a visão e a velocidade dos inimigos dentro dela.

### Movimento e efeitos no clipe

Quatro camadas de fumaça surgem de baixo para cima a partir de 14. O raio diminui no topo para fechar a abóbada. Aros violetas mostram os limites enquanto a fuligem gira e se dispersa.

### Visão por trás do personagem

As espiras violetas desenham a cúpula antes de a fuligem fechar o volume. A região central fica encoberta por boa parte do efeito. Os contornos laterais permitem acompanhar a dissipação.

### Proposta de integração no jogo

Usar uma região com base e altura coerentes com a cúpula. Aplicar a redução de visão e movimento na entrada e removê-la na saída. Manter o limite legível para quem se aproxima. O nome da técnica não determina dano por asfixia.

### Teste de combate sugerido

Atravessar a borda, o centro e o topo em alturas diferentes. Confirmar que a penalidade só se mantém dentro da região e que sair de uma cúpula não cancela outra ainda ativa.

## F — Corpo de Fuligem

**Ação no GLB** `susu_susu_F_Corpo_de_Fuligem`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 245  ·  local 49

[Vídeo por trás](../0.1/susu_susu/previas/costas/F.mp4) · [Quadro por trás](../0.1/susu_susu/previas/costas/F.png) · [Vídeo de estúdio](../0.1/susu_susu/previas/F.mp4) · [Quadro de estúdio](../0.1/susu_susu/previas/F.png)

### Função da técnica

Converter o corpo em fuligem, melhorar mobilidade e resistência e aumentar o controle da fumaça.

### Movimento e efeitos no clipe

O revestimento escuro se forma entre 11 e 23. Volumes compactos engrossam os membros. Olhos e faixas violetas mantêm a silhueta legível. Nove nuvens giram ao redor do corpo de 12 a 85 e se dispersam na saída.

### Visão por trás do personagem

A fuligem passa na frente das costas e esconde parte dos braços. As partículas violetas e o anel dos pés dão referências de posição quando o corpo se mistura às nuvens.

### Proposta de integração no jogo

Manter a fumaça ligada ao corpo durante a locomoção. Aplicar os bônus uma vez e definir qual aspecto do controle será ampliado, como alcance ou condução das nuvens. A referência não concede a intangibilidade descrita para a Gasu.

### Teste de combate sugerido

Comparar deslocamento, resistência e comportamento da fumaça nas duas formas. Usar Z e C durante F e confirmar que os efeitos lançados se distinguem da fumaça que segue o jogador.
