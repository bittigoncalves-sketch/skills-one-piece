# Atsu Atsu no Mi

[Kit de clique, Z e X](../0.1/atsu_atsu/novo_kit/LEIA.md) · [Vídeo com som](../0.1/atsu_atsu/novo_kit/atsu_atsu.mp4) · [Câmera lenta](../0.1/atsu_atsu/novo_kit/previas/atsu_atsu_lento.mp4) · [Prancha](../0.1/atsu_atsu/novo_kit/previas/atsu_atsu.jpg)

[Soco Flamejante](../0.1/atsu_atsu/novo_kit/previas/M1.mp4), [Blocos de Calor](../0.1/atsu_atsu/novo_kit/previas/Z.mp4) e [Net Tire](../0.1/atsu_atsu/novo_kit/previas/X.mp4) estão na [cena editável](../0.1/atsu_atsu/novo_kit/atsu_atsu.blend) e no [GLB](../0.1/atsu_atsu/novo_kit/atsu_atsu.glb). O alvo vermelho demonstra as reações no Blender. Os [sons](../0.1/atsu_atsu/novo_kit/sons/) estão empacotados na cena. Este kit é só para revisão de arte.

## Versão anterior

[Galeria de técnicas](../frutas_12/index.html#atsu) · [Prancha de referência](../imagens%20a%20contruir%20asset/atsu%20atsu%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [atsu_atsu.blend](../0.1/atsu_atsu/atsu_atsu.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [atsu_atsu.glb](../0.1/atsu_atsu/atsu_atsu.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/atsu_atsu/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/atsu_atsu/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/atsu_atsu/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Explosão Térmica

**Ação no GLB** `atsu_atsu_Z_Explosao_Termica`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 36  ·  local 35

[Vídeo por trás](../0.1/atsu_atsu/previas/costas/Z.mp4) · [Quadro por trás](../0.1/atsu_atsu/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/atsu_atsu/previas/Z.mp4) · [Quadro de estúdio](../0.1/atsu_atsu/previas/Z.png)

### Função da técnica

Expulsar uma onda de calor pela mão para queimar e empurrar os inimigos à frente. O golpe abre espaço na direção da mira.

### Movimento e efeitos no clipe

O jogador recua o ombro e estende o braço. De 15 a 28, o feixe alcança o ponto frontal. Cinco anéis saem em sequência e aumentam de tamanho ao avançar. O clarão na ponta começa no 25 e termina no 48. A mão baixa na recuperação.

### Visão por trás do personagem

Os anéis amarelos se encaixam como um funil acima da cabeça. A saída da mão fica encoberta pelo corpo. O clarão mais distante ajuda a seguir o disparo.

### Proposta de integração no jogo

Varrer o trecho que a onda acabou de percorrer. No primeiro contato com cada inimigo, aplicar o impacto, empurrar para longe do emissor e iniciar a queimadura. Tratar o dano posterior da queimadura separadamente do empurrão. Os cinco anéis representam a expansão de um disparo.

### Teste de combate sugerido

Alinhar dois alvos à frente e outro atrás. Os dois da frente devem recuar na direção do disparo. O de trás fica intacto. Conferir que os pulsos de queimadura não repetem o empurrão.

## X — Lâmina Incandescente

**Ação no GLB** `atsu_atsu_X_Lamina_Incandescente`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 88  ·  local 26

[Vídeo por trás](../0.1/atsu_atsu/previas/costas/X.mp4) · [Quadro por trás](../0.1/atsu_atsu/previas/costas/X.png) · [Vídeo de estúdio](../0.1/atsu_atsu/previas/X.mp4) · [Quadro de estúdio](../0.1/atsu_atsu/previas/X.png)

### Função da técnica

Concentrar o calor num corte arqueado de alta temperatura. A lâmina deve cobrir a faixa varrida pelo braço e permitir acertar inimigos lado a lado.

### Movimento e efeitos no clipe

O tronco arma o golpe de lado e gira com o ombro. Seis faixas curvas surgem a partir do 12, formam um único fio entre 23 e 29 e se apagam até 46. O brilho concentrado marca a passagem da borda dianteira.

### Visão por trás do personagem

O fio começa à esquerda, passa sobre a cabeça e desce pela direita. As faixas se sobrepõem no meio da curva e cruzam brevemente a região da mira.

### Proposta de integração no jogo

Usar a posição anterior e a atual do fio para testar o arco ao longo da varredura. Registrar um corte por alvo e por execução. A prancha não define queimadura persistente para X, por isso ela fica em aberto.

### Teste de combate sugerido

Colocar inimigos nos dois extremos do arco e um fora da curva. Conferir que o contato acompanha a passagem do fio e que a sobreposição das seis faixas não multiplica o dano.

## C — Campo de Superaquecimento

**Ação no GLB** `atsu_atsu_C_Campo_de_Superaquecimento`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/atsu_atsu/previas/costas/C.mp4) · [Quadro por trás](../0.1/atsu_atsu/previas/costas/C.png) · [Vídeo de estúdio](../0.1/atsu_atsu/previas/C.mp4) · [Quadro de estúdio](../0.1/atsu_atsu/previas/C.png)

### Função da técnica

Criar uma zona de calor extremo ao redor do usuário. Inimigos que permanecerem sobre o piso aquecido devem receber dano contínuo.

### Movimento e efeitos no clipe

O usuário baixa o centro de gravidade e abre os braços. A partir de 13, três frentes se expandem pelo chão. Os círculos de fogo e as labaredas giram em torno do ponto de lançamento e se dissipam durante a recuperação.

### Visão por trás do personagem

O círculo se abre a partir dos pés e deixa os braços visíveis. As chamas mais próximas saem pela borda inferior. A metade à frente do jogador mostra melhor a expansão.

### Proposta de integração no jogo

Fixar o centro no chão onde o golpe começou. Ativar o dano quando a borda aquecida chegar ao alvo. Avaliar a permanência em intervalos regulares e interromper os pulsos ao sair ou quando o campo apagar. A altura das faíscas é decorativa.

### Teste de combate sugerido

Comparar quem cruza rapidamente com quem permanece. O segundo deve receber mais pulsos. Sair e voltar ao campo não deve criar duas contagens simultâneas.

## F — Corpo de Calor

**Ação no GLB** `atsu_atsu_F_Corpo_de_Calor`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 245  ·  local 49

[Vídeo por trás](../0.1/atsu_atsu/previas/costas/F.mp4) · [Quadro por trás](../0.1/atsu_atsu/previas/costas/F.png) · [Vídeo de estúdio](../0.1/atsu_atsu/previas/F.mp4) · [Quadro de estúdio](../0.1/atsu_atsu/previas/F.png)

### Função da técnica

Converter o corpo em calor puro e aumentar velocidade, resistência e dano enquanto a forma estiver ativa.

### Movimento e efeitos no clipe

As placas incandescentes acompanham cabeça, tronco e membros entre 11 e 23. O usuário acelera e deixa rastros de calor que crescem até 28. A corrida atinge a maior distância perto de 69. O corpo retorna à guarda para encerrar a demonstração.

### Visão por trás do personagem

O rastro aponta de volta para a câmera e cobre parte das pernas. A silhueta laranja diminui conforme avança porque o pivô da prévia fica parado.

### Proposta de integração no jogo

Separar ativação, manutenção e saída. Aplicar os três modificadores uma única vez quando o revestimento se completar. Fazer a trilha seguir o movimento real. Na saída, desfazer apenas os bônus dessa forma, sem puxar o jogador à origem do clipe.

### Teste de combate sugerido

Medir corrida, dano causado e dano recebido com o mesmo equipamento antes, durante e depois. Repetir F e interromper a forma por morte para detectar acúmulo ou brilho residual.
