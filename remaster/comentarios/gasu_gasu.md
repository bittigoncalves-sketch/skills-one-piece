# Gasu Gasu no Mi

[Galeria de técnicas](../frutas_12/index.html#gasu) · [Prancha de referência](../imagens%20a%20contruir%20asset/gasu%20gasu%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [gasu_gasu.blend](../0.1/gasu_gasu/gasu_gasu.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [gasu_gasu.glb](../0.1/gasu_gasu/gasu_gasu.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/gasu_gasu/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/gasu_gasu/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/gasu_gasu/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Nuvem Tóxica

**Ação no GLB** `gasu_gasu_Z_Nuvem_Toxica`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 40  ·  local 39

[Vídeo por trás](../0.1/gasu_gasu/previas/costas/Z.mp4) · [Quadro por trás](../0.1/gasu_gasu/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/gasu_gasu/previas/Z.mp4) · [Quadro de estúdio](../0.1/gasu_gasu/previas/Z.png)

### Função da técnica

Lançar uma nuvem de gás venenoso que causa dano contínuo aos inimigos expostos.

### Movimento e efeitos no clipe

Doze volumes de vapor violeta se desprendem da mão em sequência desde 14 e crescem à frente. A caveira aparece de 29 a 37, permanece sobre a massa e desaparece até 56. A névoa se desfaz ao final.

### Visão por trás do personagem

Os volumes roxos se acumulam logo acima do ombro e encobrem o destino. A caveira se mistura com as camadas vistas por trás. O contorno crescente indica a direção da nuvem.

### Proposta de integração no jogo

Criar uma região de exposição acompanhando a nuvem. Contabilizar o tempo dentro do gás por vítima e aplicar pulsos de veneno. Encerrar a exposição na saída. A duração de eventual veneno residual precisa de definição própria.

### Teste de combate sugerido

Manter um alvo no centro e fazer outro atravessar a borda. A exposição longa deve causar mais dano. Sobrepor duas partículas da mesma nuvem não deve duplicar os pulsos.

## X — Explosão Gasosa

**Ação no GLB** `gasu_gasu_X_Explosao_Gasosa`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 95  ·  local 33

[Vídeo por trás](../0.1/gasu_gasu/previas/costas/X.mp4) · [Quadro por trás](../0.1/gasu_gasu/previas/costas/X.png) · [Vídeo de estúdio](../0.1/gasu_gasu/previas/X.mp4) · [Quadro de estúdio](../0.1/gasu_gasu/previas/X.png)

### Função da técnica

Comprimir o gás e detoná-lo em uma área à frente. O principal impacto ocorre no momento em que o volume se expande.

### Movimento e efeitos no clipe

Um fio claro sai da mão. Nove bolsas se condensam junto ao ponto de destino e se afastam entre 23 e 34. Um anel e estilhaços azuis aparecem no 25. A massa se dissipa até 49.

### Visão por trás do personagem

O traço azul liga a mão à detonação. As bolsas se separam em torno do clarão, o que distingue a explosão rápida da nuvem contínua de Z.

### Proposta de integração no jogo

Fixar o centro no ponto atingido e avisar durante a condensação. Liberar um único impacto radial quando a frente de expansão alcançar cada vítima. A fase de preparação permite sair da área antes da detonação.

### Teste de combate sugerido

Fazer um alvo sair na preparação e outro entrar antes da expansão. Conferir qual foi atingido e verificar que o efeito não continua causando pulsos tóxicos depois do estouro.

## C — Paralisia Asfixiante

**Ação no GLB** `gasu_gasu_C_Paralisia_Asfixiante`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/gasu_gasu/previas/costas/C.mp4) · [Quadro por trás](../0.1/gasu_gasu/previas/costas/C.png) · [Vídeo de estúdio](../0.1/gasu_gasu/previas/C.mp4) · [Quadro de estúdio](../0.1/gasu_gasu/previas/C.png)

### Função da técnica

Envolver um inimigo em gás denso para reduzir movimento e capacidade de ataque. A descrição da prancha indica redução, sem exigir paralisia total.

### Movimento e efeitos no clipe

Os braços fecham o gesto de contenção. Quatro camadas de gás sobem em sequência a partir de 14. As cintas luminosas delimitam o corpo da vítima. A coluna gira no ponto frontal e depois se desfaz.

### Visão por trás do personagem

Os anéis azuis delimitam a altura da coluna antes que o gás preencha o espaço. A base fica parcialmente atrás do braço levantado e o miolo da coluna fica oculto.

### Proposta de integração no jogo

Associar as cintas à vítima escolhida. Aplicar redução de deslocamento e definir o aspecto afetado do ataque, como a cadência. Manter os dois modificadores vinculados à mesma fonte e removê-los ao encerrar a asfixia.

### Teste de combate sugerido

Comparar tempo para percorrer o mesmo trecho e frequência de ataque antes, durante e depois. Se a vítima desaparecer, a coluna deve sumir sem prender o próximo alvo.

## F — Forma Gasosa

**Ação no GLB** `gasu_gasu_F_Forma_Gasosa`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 245  ·  local 49

[Vídeo por trás](../0.1/gasu_gasu/previas/costas/F.mp4) · [Quadro por trás](../0.1/gasu_gasu/previas/costas/F.png) · [Vídeo de estúdio](../0.1/gasu_gasu/previas/F.mp4) · [Quadro de estúdio](../0.1/gasu_gasu/previas/F.png)

### Função da técnica

Converter o usuário em gás, aumentar a mobilidade e permitir que atravesse alvos e ataques por tempo limitado.

### Movimento e efeitos no clipe

O revestimento violeta acompanha as articulações. O corpo flutua, nove rolos de fumaça orbitam em alturas diferentes e duas espirais percorrem a silhueta. O corpo volta a assentar quando a fumaça se retrai.

### Visão por trás do personagem

As espirais passam à frente das costas e escondem as pernas durante a flutuação. A cabeça aparece entre as nuvens, que cruzam a região central em parte da órbita.

### Proposta de integração no jogo

Ativar mobilidade e intangibilidade apenas na fase gasosa. Separar as colisões com personagens e ataques das colisões com o cenário. Ao sair, resolver sobreposições em uma posição livre antes de restaurar a colisão normal.

### Teste de combate sugerido

Atravessar um oponente durante a forma e receber um golpe antes e depois da saída. Verificar que o fim do efeito restaura a vulnerabilidade e não deixa o jogador dentro de uma parede.
