# Tashigi e Doll • oficiais da Marinha

Use o arquivo de combate para ver as ações. Espaço reproduz e Shift + seta esquerda retorna ao início. Os marcadores identificam as tomadas. A câmera, o porto e o manequim cinza pertencem à demonstração. Os sons são faixas estéreo empacotadas nas cenas de combate e disponíveis em WAV.

## Tashigi

A Shigure mede 1,10 m do pomo à ponta. O cabo tem 28,2 cm. No modelo em repouso a espada fica dentro da bainha ajustada. As duas peças continuam editáveis e têm GLBs próprios. No combate, a mão direita segura perto da guarda e a esquerda fica 12,6 cm atrás. A mão esquerda acompanha Weapon_R para conservar a pegada durante a interpolação. As pernas e cotovelos são resolvidos antes da exportação. O esqueleto tem 69 ossos.

Os oito clipes rodam a 45 fps. As seis ações originais mantêm a aceleração de 50% e os dois lançamentos laterais seguem o mesmo ritmo. Ao importar no Godot, use 45 fps para amostrar a animação da Tashigi. O GLB já traz os tempos acelerados. Mantenha a velocidade de reprodução em 1.

1. Dash. Avanço de 3,25 m em guarda baixa. As duas mãos levam a lâmina para o lado enquanto o corpo inclina e as passadas se alternam.
2. Pulo. A raiz sobe 1,32 m e avança 2,35 m. A lâmina sobe até a guarda alta e baixa com o pouso no quadro 34.
3. Corte veloz no solo. A imagem residual marca a saída no quadro 8. O tronco arma a espada por baixo, a lâmina cruza a frente no quadro 15 e termina alta no lado oposto.
4. Corte veloz no ar. Começa em guarda alta, cruza o contato no quadro 15 e termina em diagonal descendente com um joelho elevado.
5. Corte aéreo no solo. Uma varredura lateral inclinada cruza a frente do corpo e libera o crescente no quadro 16. O projétil percorre o espaço até o contato no quadro 27.
6. Corte aéreo no ar. A preparação começa do outro lado. A onda avança com a inclinação invertida. A espada continua além da liberação antes de voltar para a guarda.
7. Corte lateral no solo. A lâmina passa mais alta e quase paralela ao piso, no sentido inverso ao movimento 05. O tronco continua girando depois que a onda se solta.
8. Corte lateral no ar. A passagem volta para o outro lado com o joelho dobrado e o corpo suspenso.

A face afiada é o bisel claro do lado +X da lâmina em coordenadas locais. Durante a passagem, a rotação da Shigure acompanha o sentido do movimento. Nos quatro lançamentos, uma única onda nasce na ponta, abre e avança até o quadro 27. O rastro usa as posições do terço externo da lâmina. O arco luminoso tem profundidade e bordas azul e branca visíveis por trás. A câmera lateral abre ativa. Para trocar, selecione “Câmera | terceira pessoa” no Outliner e use Ctrl + 0 do teclado numérico. A câmera de ombro acompanha Raiz com recuo de 4 m, deslocamento de 1,10 m, pivô de 1,80 m e campo vertical de 68°. A inclinação de 10° é uma escolha de demonstração.

## Doll

O modelo em repouso inclui as tatuagens, as ombreiras, a fivela e o sobretudo. Capa e BarraCapa articulam o tecido e a insígnia nas mudanças de direção.

1. Dash. Arrancada de 3,25 m com troca de passada e rastro lilás.
2. Pulo. Impulsão de 1,32 m de altura na raiz, guarda fechada, capa levantada e pouso amortecido.
3. Soco no solo. Transferência de peso com avanço de 1,33 m. O punho chega no quadro local 15. O arco branco e as lascas marcam o golpe.
4. Soco no ar. Ataque em suspensão, com joelho elevado e sem poeira de chão.
5. Metralhadora no solo. Os braços alternam em dez tempos de três quadros, de 12 a 39. As réplicas dos punhos prolongam o alcance visual. O último impacto é mais forte.
6. Metralhadora no ar. A mesma cadência com deslocamento vertical e capa solta.

**Locomoção e travessia** · 07–23

A caminhada e a corrida têm fases de apoio e de balanço dos pés. Use 02 para um salto completo. Se o pouso depender da altura do cenário, use 17 jump, 18 fall e 19 land, alinhando a raiz a cada troca. Os clipes incluem o deslocamento. O trecho de queda tem altura definida e precisa ser adaptado à distância real até o chão.

**Combate e reação** · 24–37

Os golpes incluem chute frontal e aéreo, rasteira, gancho e um combo com dois socos e uma joelhada nos quadros 9, 18 e 30. Há guarda, bloqueio, desvio, impacto leve e pesado, atordoamento, derrubada, recuperação e derrota. A posição final de knockdown coincide com a inicial de get_up no espaço da raiz.

**Mobilidade** · 38–40

No Soru, a Doll comprime a postura antes de percorrer 5,8 m. A escala do tronco cai nos quadros 9 a 12 para dar lugar às imagens residuais. O corpo reaparece no 13. Geppo usa uma impulsão vertical apoiada no anel de ar. Dash aéreo privilegia o deslocamento à frente.

**Exploração** · 41–52

Flutuação, nado, mergulho, escalada, suspensão, subida na borda, corrida na parede e salto sobre obstáculo usam um cenário de demonstração. Para o ciclo de escalada, a raiz sobe 66 cm por repetição. A tomada de transporte utiliza as mãos próximas às laterais de uma caixa de 36,8 cm. Água, paredes, caixas e alvos ficam no Blender e nas prévias. Posicione os objetos de jogo de acordo com o cenário real.

## Reprodução e integração

Os tempos e distâncias são escolhas de animação para avaliação. O GLB de combate traz oito ações para a Tashigi e 52 para a Doll, com movimento no osso Raiz. No Blender o avanço segue −Y e a altura segue +Z. Em glTF e Godot o avanço segue +Z e a altura segue +Y. As tomadas aéreas 04, 06 e a 08 da Tashigi já começam no ar e terminam em suspensão. Para ligar uma delas ao pulo, alinhe a raiz do primeiro quadro à posição corrente. Evite aplicar o deslocamento duas vezes.

Os números em clipes.json usam quadros locais desde zero, a 45 fps na Tashigi e 30 fps na Doll. O campo inicio indica o primeiro quadro na cena Blender e quadros indica o último índice local inclusivo. A lista raiz registra o percurso em coordenadas Blender. Os contatos orientam a sincronização. O campo ciclo marcado como verdadeiro identifica as 15 ações repetíveis da Doll. Configure a repetição no importador e acumule somente o delta de Raiz. No GLB, uma variação intermediária de 0,02 mm nas translações estáticas da raiz impede que o importador descarte sua reinicialização. As pontas da curva continuam idênticas. A escala do tronco também recebe proteção contra descarte. Dano, colisões, controle, som em jogo e teletransporte programado ficam a cargo da integração.

## Arquivos

Em cada pasta, o arquivo com o nome da personagem é o modelo de descanso. O prefixo combate_ identifica a sequência editável no Blender e as ações independentes no GLB. Em previas estão as vistas, as imagens de ação e os vídeos. A pasta fonte contém os geradores, o renderizador de prévia e as verificações.
