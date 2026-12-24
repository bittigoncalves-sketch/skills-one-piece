# Mochi Mochi no Mi

[Kit novo](../0.1/mochi_mochi/novo_kit/LEIA.md) · [Vídeo](../0.1/mochi_mochi/novo_kit/mochi_mochi.mp4) · [Cena Blender](../0.1/mochi_mochi/novo_kit/mochi_mochi.blend) · [GLB](../0.1/mochi_mochi/novo_kit/mochi_mochi.glb)

[Sons separados](../0.1/mochi_mochi/novo_kit/sons/) · [Guia de áudio](../sons/LEIA.md)

Combo no clique, Soco Mochi no Z, Chão Pegajoso no X, Mochi Espinhoso no C, Metralhadora de Mochi no V e Roda de Mochi no F. A cena inclui o manequim vermelho para demonstrar as reações.

[Reações cômicas para os inimigos comuns](../0.1/mochi_mochi/novo_kit/REACOES.md)

Os contatos e as janelas de resposta ficam em quadros locais. A manga do Z vai até o pulso. Os 16 socos de ar do V correspondem às 16 saídas de punhos. No C a poça some quando o inimigo se solta. No F o lançamento lateral deixa a rota da roda livre. Estrelas e espirais são expressões visuais.

## Versão anterior

[Galeria de técnicas](../frutas_12/index.html#mochi) · [Prancha de referência](../imagens%20a%20contruir%20asset/mochi%20mochi%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [mochi_mochi.blend](../0.1/mochi_mochi/mochi_mochi.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [mochi_mochi.glb](../0.1/mochi_mochi/mochi_mochi.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/mochi_mochi/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/mochi_mochi/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/mochi_mochi/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## Z — Punho Elástico de Mochi

**Ação no GLB** `mochi_mochi_Z_Punho_Elastico_de_Mochi`

Blender 1–61  ·  GLB 2,00 s  ·  imagem no quadro 30  ·  local 29

[Vídeo por trás](../0.1/mochi_mochi/previas/costas/Z.mp4) · [Quadro por trás](../0.1/mochi_mochi/previas/costas/Z.png) · [Vídeo de estúdio](../0.1/mochi_mochi/previas/Z.mp4) · [Quadro de estúdio](../0.1/mochi_mochi/previas/Z.png)

### Função da técnica

Esticar o braço de mochi para acertar um soco pesado à distância e arremessar o alvo na direção do golpe.

### Movimento e efeitos no clipe

O ombro avança e a massa cresce na mão. O punho se projeta entre 14 e 26, permanece estendido até 35 e retorna até 47. O clarão de 24 a 42 está na face dianteira do punho.

### Visão por trás do personagem

O punho cresce acima do ombro e o braço esticado forma uma faixa curta na tela. O punho esconde o clarão da face de impacto. A volta da massa evidencia a retração.

### Proposta de integração no jogo

Varrer o espaço percorrido pelos nós dos dedos durante a extensão. Adaptar o comprimento do braço à distância real de contato e aplicar o impulso no sentido do soco. Recolher o braço sem causar outro impacto no caminho de volta.

### Teste de combate sugerido

Testar a curta e a longa distância, inclusive contra uma parede. O alvo deve sair na direção do punho e a massa deve permanecer ligada ao pulso até se retrair.

## X — Lanças de Mochi

**Ação no GLB** `mochi_mochi_X_Lancas_de_Mochi`

Blender 62–122  ·  GLB 2,00 s  ·  imagem no quadro 99  ·  local 37

[Vídeo por trás](../0.1/mochi_mochi/previas/costas/X.mp4) · [Quadro por trás](../0.1/mochi_mochi/previas/costas/X.png) · [Vídeo de estúdio](../0.1/mochi_mochi/previas/X.mp4) · [Quadro de estúdio](../0.1/mochi_mochi/previas/X.png)

### Função da técnica

Fazer lanças de mochi emergirem do solo em sequência. Os alvos alcançados pela erupção devem sofrer dano em área e ser derrubados.

### Movimento e efeitos no clipe

O jogador golpeia para baixo. Um manto rosa cobre a faixa à frente. Dezessete estacas começam a nascer entre 12 e 28 e atingem a altura máxima entre 19 e 35. A fileira progride para longe do lançador.

### Visão por trás do personagem

As pontas surgem em fileiras até formar uma barreira. As primeiras estacas ocultam a base das seguintes e uma faixa do centro da tela durante a erupção.

### Proposta de integração no jogo

Projetar cada base sobre o terreno e testar a subida das pontas, respeitando o desnível do piso. Aplicar a derrubada na primeira lança que alcançar a vítima. Evitar reiniciar a queda a cada estaca vizinha.

### Teste de combate sugerido

Dispor vítimas perto e longe na mesma faixa. A mais próxima deve reagir primeiro. Conferir que uma vítima ao lado da faixa permanece de pé e que as estacas não atravessam outro andar.

## C — Domínio Pegajoso

**Ação no GLB** `mochi_mochi_C_Dominio_Pegajoso`

Blender 123–195  ·  GLB 2,40 s  ·  imagem no quadro 162  ·  local 39

[Vídeo por trás](../0.1/mochi_mochi/previas/costas/C.mp4) · [Quadro por trás](../0.1/mochi_mochi/previas/costas/C.png) · [Vídeo de estúdio](../0.1/mochi_mochi/previas/C.mp4) · [Quadro de estúdio](../0.1/mochi_mochi/previas/C.png)

### Função da técnica

Espalhar uma superfície pegajosa que desacelera inimigos e os deixa vulneráveis a ataques enquanto permanecem na área.

### Movimento e efeitos no clipe

O personagem abre os braços sobre uma poça larga. Seis colunas com gotas se elevam em volta do centro a partir de 15. Laços helicoidais sobem de 21 a 32 e giram até a dissolução do domínio.

### Visão por trás do personagem

A borda rosa destaca a área no piso. As colunas se separam dos dois lados do jogador e os laços continuam visíveis entre elas. O tronco encobre a parte mais próxima da poça.

### Proposta de integração no jogo

Usar a superfície da poça para detectar permanência. Aplicar a redução de mobilidade e associar a vulnerabilidade à mesma fonte. O tipo de vulnerabilidade, como aumento de dano recebido, é uma escolha pendente. Ancorar os laços às vítimas se elas se moverem.

### Teste de combate sugerido

Entrar por uma borda, atravessar o centro e sair pelo outro lado. Conferir recuperação do movimento e da defesa sem empilhar penalidades ao passar entre colunas.

## V — Metralhadora de Mochi

**Ação no GLB** `mochi_mochi_V_Metralhadora_de_Mochi`

Blender 196–286  ·  GLB 3,00 s  ·  imagem no quadro 247  ·  local 51

[Vídeo por trás](../0.1/mochi_mochi/previas/costas/V.mp4) · [Quadro por trás](../0.1/mochi_mochi/previas/costas/V.png) · [Vídeo de estúdio](../0.1/mochi_mochi/previas/V.mp4) · [Quadro de estúdio](../0.1/mochi_mochi/previas/V.png)

### Função da técnica

Bombardear um alvo com socos de várias direções e, no fim da sequência, envolvê-lo em mochi para prendê-lo por alguns segundos.

### Movimento e efeitos no clipe

Os ombros se alternam. Dezoito punhos partem em tempos diferentes a partir do 13 e convergem sobre o mesmo ponto. A amarra final cresce entre 42 e 57, acompanha os últimos socos e se recolhe de 77 a 87.

### Visão por trás do personagem

Os punhos chegam pelos dois lados e se sobrepõem no destino. Quando eles recuam, a espiral que permanece à frente permite distinguir a prisão final da sequência de socos.

### Proposta de integração no jogo

Separar a cadência dos acertos da prisão final. Atualizar o ponto de convergência durante a sequência. Confirmar o último contato válido antes de prender a vítima. A duração jogável da prisão é independente do tempo em que o laço aparece na prévia.

### Teste de combate sugerido

Interromper a sequência antes do fechamento e confirmar que não sobra prisão. Na execução completa, contar vários impactos e uma única aplicação da amarra, com liberação ao expirar.

## F — Corpo de Mochi

**Ação no GLB** `mochi_mochi_F_Corpo_de_Mochi`

Blender 287–377  ·  GLB 3,00 s  ·  imagem no quadro 336  ·  local 49

[Vídeo por trás](../0.1/mochi_mochi/previas/costas/F.mp4) · [Quadro por trás](../0.1/mochi_mochi/previas/costas/F.png) · [Vídeo de estúdio](../0.1/mochi_mochi/previas/F.mp4) · [Quadro de estúdio](../0.1/mochi_mochi/previas/F.png)

### Função da técnica

Assumir o Corpo de Mochi mostrado na prancha. O volume dos braços, do peito e dos punhos cresce e comunica a elasticidade da massa. A prancha deixa os bônus dessa forma em aberto.

### Movimento e efeitos no clipe

O revestimento acompanha os membros entre 11 e 23. Três camadas de massa em cada lado do peito e duas manoplas aumentam a silhueta. O personagem sustenta os braços abertos e o volume se recolhe no fim.

### Visão por trás do personagem

As manoplas alargam os braços para os lados sem fechar o campo à frente. A massa nas pernas e nos ombros fica visível. A vista de estúdio mostra melhor o volume do peito.

### Proposta de integração no jogo

Conservar uma postura de manutenção depois da entrada. Fazer as manoplas acompanharem os punhos ao usar Z ou V e evitar duplicar a mão na transição para o ataque. Não deduzir redução de dano ou resistência apenas pelo tamanho do modelo.

### Teste de combate sugerido

Ativar F, atacar, voltar à postura e desfazer a forma. Verificar as duas mãos, a ligação entre braço e punho estendido e a restauração do corpo base sem manoplas extras.
