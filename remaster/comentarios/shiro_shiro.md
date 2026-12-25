# Shiro Shiro no Mi

[Galeria de técnicas](../frutas_12/index.html#shiro) · [Prancha de referência](../imagens%20a%20contruir%20asset/shiro%20shiro%20no%20mi.png)

A função segue a prancha e as teclas escolhidas para o remaster. As regras de acerto e os testes são propostas para a integração. O GLB reproduz o movimento e os efeitos visuais. Dano, alcance jogável, custo, recarga e duração de estados ainda dependem do jogo.

As contagens do movimento começam no quadro local 0 de cada clipe, a 30 quadros por segundo. Some o início indicado ao quadro local para localizá-lo na linha do tempo do Blender. O quadro da imagem é uma referência visual e pode ser diferente do momento do acerto.

A prévia por trás usa a perspectiva do ombro direito com o pivô parado, a 4 m de distância e com campo de visão de 68°. A cena mostra a geometria do Blender em espaço livre, sem inimigos, interface ou correção de mira.

Toda transformação usa F. Na Shiro, F tem dois estágios. Os marcadores permitem rever a entrada e a saída de cada forma separadamente. A volta à guarda no vídeo encerra a demonstração e não define o tempo de permanência no jogo.

## Arquivos da fruta

- [shiro_shiro.blend](../0.1/shiro_shiro/shiro_shiro.blend) — Cena editável com corpo, fruta e coleções de efeitos. O Editor de Texto contém o índice 00 e uma ficha numerada por técnica. Os marcadores indicam o início dos movimentos.
- [shiro_shiro.glb](../0.1/shiro_shiro/shiro_shiro.glb) — Corpo e efeitos sincronizados. Selecione pelo nome de ação abaixo para reproduzir só a técnica desejada.
- [fruta.glb](../0.1/shiro_shiro/fruta.glb) — Modelo isolado da fruta. Para editar o item no Blender, reative a coleção Fruta • modelo isolado.
- [clipes.json](../0.1/shiro_shiro/clipes.json) — Mapa de tecla, título, nome da ação, início, duração em intervalos de quadro, capa e câmera. A prévia inclui o quadro zero e o último quadro.
- [previas/fruta.png](../0.1/shiro_shiro/previas/fruta.png) — Vista do item isolado. Cada técnica tem ainda seu próprio vídeo MP4 e sua imagem PNG.

## F · 1º estágio — Castelo Humano

**Ação no GLB** `shiro_shiro_F_etapa_1_Castelo_Humano`

Blender 1–91  ·  GLB 3,00 s  ·  imagem no quadro 50  ·  local 49

[Vídeo por trás](../0.1/shiro_shiro/previas/costas/F_etapa_1.mp4) · [Quadro por trás](../0.1/shiro_shiro/previas/costas/F_etapa_1.png) · [Vídeo de estúdio](../0.1/shiro_shiro/previas/F_etapa_1.mp4) · [Quadro de estúdio](../0.1/shiro_shiro/previas/F_etapa_1.png)

### Função da técnica

Primeiro estágio de F. Transformar o corpo em Castelo Humano, aumentando defesa, porte e força. Na prancha original essa forma aparece em Z.

### Movimento e efeitos no clipe

A partir de 10 surgem as couraças de braços e pernas. Duas torres laterais, peito com brasão e coroa de ameias atingem o tamanho completo no 26. O conjunto acompanha os ossos durante a postura fortificada e se recolhe de 70 a 83.

### Visão por trás do personagem

As torres e bandeiras se destacam sobre os ombros. Mesmo com a armadura aberta, sobra espaço à direita da cabeça para acompanhar o que há à frente.

### Proposta de integração no jogo

Registrar a forma humana fortificada como estágio 1. Aplicar uma vez os modificadores de força e defesa. Em uma nova ativação válida de F, substituir este conjunto pelo estágio gigante. Os dois clipes começam na base cinza, por isso a passagem direta entre formas exige transição no jogo.

### Teste de combate sugerido

Ativar F a partir do corpo base, andar e usar os canhões. Conferir o porte e os bônus. Ativar F novamente e verificar que as torres do primeiro estágio não ficam duplicadas dentro do gigante.

## X — Muralha do Castelo

**Ação no GLB** `shiro_shiro_X_Muralha_do_Castelo`

Blender 92–152  ·  GLB 2,00 s  ·  imagem no quadro 126  ·  local 34

[Vídeo por trás](../0.1/shiro_shiro/previas/costas/X.mp4) · [Quadro por trás](../0.1/shiro_shiro/previas/costas/X.png) · [Vídeo de estúdio](../0.1/shiro_shiro/previas/X.mp4) · [Quadro de estúdio](../0.1/shiro_shiro/previas/X.png)

### Função da técnica

Erguer uma muralha larga com torres para proteger a área atrás do usuário e bloquear ataques que venham de frente.

### Movimento e efeitos no clipe

O jogador levanta os braços. A parede cresce do piso entre 12 e 29. Os dois bastiões com bandeiras delimitam as extremidades. Nove nuvens de poeira acompanham a subida. A estrutura fica erguida até 42 e baixa até 56 na demonstração.

### Visão por trás do personagem

As torres laterais indicam a largura da proteção. Quando a parede sobe, o centro fica fechado e perde-se a visão do outro lado. A poeira sinaliza o contato com o solo.

### Proposta de integração no jogo

Orientar a parede transversalmente à ameaça e ajustar a base ao chão. Validar espaço livre antes de erguer. Ativar a barreira física de acordo com a altura alcançada. Definir a duração e a resistência da muralha no sistema de combate.

### Teste de combate sugerido

Disparar contra o centro e ao lado de cada torre. O centro deve proteger quem está atrás e os flancos devem continuar acessíveis. Ao baixar a parede, testar a passagem pelo local.

## C — Canhões da Fortaleza

**Ação no GLB** `shiro_shiro_C_Canhoes_da_Fortaleza`

Blender 153–243  ·  GLB 3,00 s  ·  imagem no quadro 197  ·  local 44

[Vídeo por trás](../0.1/shiro_shiro/previas/costas/C.mp4) · [Quadro por trás](../0.1/shiro_shiro/previas/costas/C.png) · [Vídeo de estúdio](../0.1/shiro_shiro/previas/C.mp4) · [Quadro de estúdio](../0.1/shiro_shiro/previas/C.png)

### Função da técnica

Abrir os canhões da fortaleza e disparar uma salva de longa distância. Cada boca de fogo tem seu próprio recuo e sua própria bala.

### Movimento e efeitos no clipe

Os quatro canhões aparecem entre 13 e 22. As saídas ocorrem nos quadros locais 24, 32, 40 e 48, nos dois superiores e depois nos dois inferiores. Cada bala faz um arco de 17 quadros. O tubo recua, a fumaça cresce e a peça volta à posição.

### Visão por trás do personagem

As torres escondem os tubos inferiores. Os clarões sobre as ameias e os projéteis em arco são as melhores indicações da salva. O recuo aparece melhor na vista de estúdio.

### Proposta de integração no jogo

Criar cada projétil na boca correspondente no instante de saída. Acompanhar a trajetória até atingir algo ou esgotar o alcance. Distinguir o clarão junto ao cano do impacto à distância. A prancha não especifica se o uso exige uma forma já ativa.

### Teste de combate sugerido

Observar a salva de perfil e contar quatro saídas. Posicionar uma barreira diante de apenas um canhão e conferir que o bloqueio afeta a trajetória correta. Interromper antes do terceiro tiro para testar o cancelamento.

## F · 2º estágio — Castelo Gigante

**Ação no GLB** `shiro_shiro_F_etapa_2_Castelo_Gigante`

Blender 244–334  ·  GLB 3,00 s  ·  imagem no quadro 293  ·  local 49

[Vídeo por trás](../0.1/shiro_shiro/previas/costas/F_etapa_2.mp4) · [Quadro por trás](../0.1/shiro_shiro/previas/costas/F_etapa_2.png) · [Vídeo de estúdio](../0.1/shiro_shiro/previas/F_etapa_2.mp4) · [Quadro de estúdio](../0.1/shiro_shiro/previas/F_etapa_2.png)

### Função da técnica

Segundo estágio de F. Assumir o Castelo Gigante e avançar com massa suficiente para esmagar inimigos no caminho. A prancha coloca essa transformação em V.

### Movimento e efeitos no clipe

O conjunto cresce entre 10 e 26. A prévia usa escala visual de 1,88 em relação às peças da forma humana e acrescenta duas torres nas costas. Os passos deslocam o corpo para a frente e dezenove fragmentos acompanham a marcha. As peças se recolhem de 70 a 83.

### Visão por trás do personagem

As torres das costas ocupam o centro durante a marcha. Os pés e os fragmentos indicam o avanço, mas o caminho à frente fica encoberto. Vale testar um recuo da câmera durante essa forma.

### Proposta de integração no jogo

Substituir o estágio 1 pelo estágio 2 e validar altura e largura disponíveis antes de crescer. Varrer o espaço da investida conforme o gigante avança. Separar o impacto nos inimigos da destruição de objetos permitidos pelo cenário. O fator visual de escala não é um multiplicador de dano.

### Teste de combate sugerido

Executar a sequência de dois F em campo livre e perto de um teto baixo. Conferir os contatos durante a marcha, a parada em barreiras sólidas e a restauração de porte, câmera e colisão ao encerrar. O comando de saída ainda precisa ser definido.
