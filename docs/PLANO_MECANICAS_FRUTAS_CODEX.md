# Plano de mecânicas das 10 frutas — Codex

Data: 13/12/2026. Responsável pelo plano: Codex; implementação e testes: Claude.
Escopo: somente este documento. Estado: planejamento completo e conferido estruturalmente; implementação e validação em jogo pendentes.

## Decisões e contrato de leitura

O nome determina a ação. Está revogada, para estas dez frutas, a distribuição Z investida / X projétil / C área / V ultimate, inclusive onde ainda aparece em comentários ou skills locais. Não transplantar a restrição antiga para as novas máquinas de estado.

Manter todos os golpes do catálogo, incluindo B e N. Aro terá Z/X; Imu Z; Pachy Z/X/C; Ptera Z/X. As teclas ausentes não executam fallback nem aparecem como técnicas disponíveis. Não inventar ataques para completar quatro slots. A quantidade de técnicas não define a força do kit.

**Origem:** M = nome/slot do mod; C = ação reconhecível na obra, descrita com fonte; A = adaptação de gameplay. Todos os números, janelas, custos, condições e geometrias abaixo são **A**, propostas de balanceamento, não medições nem valores canônicos. Um nome em inglês presente no mod não prova que seja nome oficial na obra. Pesquisa com fontes secundárias; sem alegar leitura direta dos capítulos. Quando a identidade não está confirmada, conservar o nome do mod e explicitar a incerteza.

**Unidades e testes:** metros e segundos; dano bruto antes de defesa, bônus e multiplicador da História. Nos testes-base, sem bônus/defesa, aplicar ×0,5 exatamente uma vez: 100 bruto = 50 de vida. Inimigo padrão 250 HP, energia inicial 600. Tempos relativos ao início do cast; P/A/R significam preparo, fase ativa e recuperação, em sequência, salvo cronograma explícito. Recarga por técnica começa na aceitação; energia cobrada uma vez nesse instante. Rejeição por falta de energia, terreno ou alvo obrigatório não cobra nem inicia recarga. Interrupção após aceitação não restitui custo. Carga não aumenta custo sem indicação.

**Contrato comum de combate:** servidor valida tecla, estado, direção, distância e terreno; tempo avança no tick físico. Só uma técnica corporal por vez; recuperação impede outro cast, com exceção da continuação expressamente indicada. Cada acerto tem chave cast/alvo/etapa: uma cápsula varrida não aplica dano por frame. Tiros param na primeira parede sólida; perfuração de inimigos deve ser explícita. Destroços são cosméticos, sem dano físico. Alvos aliados e dono ficam excluídos. Empurrões são deslocamentos máximos com varredura contra parede, não teleporte através dela.

Correção de integração recebida do Claude (#599): inimigos NÃO têm guarda/aparo por decisão do dono. Não implementar guarda inimiga nem usar quebra-guarda como diferencial. Menções a guarda abaixo valem somente para jogador que já disponha desse recurso; conservar a redução real do sistema, sem criar valor novo. Contra NPCs, defesa significa sair da geometria, interromper preparo ou usar cobertura. Chefes (grupos `chefes`/`boss`) recebem dano, mas não agarrão/sono/lançamento/queda/atordoamento; nesses casos só reação visual, sem dano compensatório. Após fim de sono/agarrão/atordoamento, imunidade compartilhada a esses controles por 2 s; nunca estender controle por hit de outro cast. Lentidão usa o maior efeito, sem empilhar. Cancelar estado, vínculos e modelo temporário em morte, água impeditiva, troca de fruta/cena, desconexão ou alvo removido; projéteis já emitidos expiram pelo TTL, salvo saída de cena.

**Apresentação comum:** dimensões Blender em escala de personagem de 1,8 m; ajustar ao rig real mantendo a geometria de gameplay. Modelos parciais são temporários, sem exigir sistema de formas completas. Sem copiar estética cirúrgica da Ope: a referência é acabamento, peso e legibilidade. Tremor L = 0,08°/0,10 s; M = 0,20°/0,16 s; F = 0,40°/0,22 s, local, atenuado por distância até 12 m, com opção de reduzir. Hit-stop não existe no jogo atual: não é requisito deste remake. Usar tremor local e reação corporal; não pausar relógio do servidor nem `Engine.time_scale` global em coop. Não acumular tremor a cada tick de feixe. Som espacial próprio por ação; sem exigir vozes extraídas do anime.

**Base local consultada:** `docs/PEDIDO_CODEX_MECANICAS_FRUTAS.md`, `docs/frutas/tecnicas_do_mod.json`, seções das dez frutas em `docs/frutas/SKILLS_FRUTAS_DO_MOD_GERADO.md` e leitura dos controladores genéricos `src/combat/akumas/akuma_regras.gd`/`akuma_efeito.gd`. Procedures aproximados e medições antigas do relatório não são validação do remake. Exemplos como dano 999999 de Afterimage não serão reproduzidos.

## 1. Aro Aro — aro_aro

Identidade: vetores materiais dirigem trajetórias; não é arco e flecha convencional. Z/X apenas. Gunko manipula setas vetoriais tangíveis; isso sustenta a linguagem, não cada regra inventada abaixo. [Fonte: Aro Aro](https://onepiece.fandom.com/wiki/Aro_Aro_no_Mi).

### Z — Arrow → HUD: Seta Vetorial

- **Origem/referência:** M; C para o poder de Gunko; A para desenhar um cotovelo na trajetória. Não atribuir essa sequência a capítulo específico.
- **Entrada/fases:** segurar até 0,8 s mostra caminho; soltar após mínimo 0,2 s lança. Toque usa reta. Uma segunda amostra de mira na soltura define um único cotovelo, com giro máximo 60°; servidor limita os dois segmentos ao total de 14 m. Ativo até 0,7 s; R 0,25 s. Não há perseguição posterior.
- **Acerto:** ponta em cápsula de raio 0,30 m, velocidade 20 m/s; para no primeiro alvo/obstáculo; 1 × 100 bruto. Empurra até 2 m na direção do último segmento, sem prender. Energia 40; recarga 4 s.
- **Corpo/visual/som:** braço desenha o vetor, pé permanece apoiado; seta larga em fita coral, ponta marfim inequívoca. Prévia fina no ar, chão apenas recebe projeção do caminho, sem círculo de explosão. Estalo direcional e assobio no cotovelo; tremor L ao acertar. Blender: ponta 0,55 × 0,35 × 0,08 m; fita deformável 0,20 m de largura.
- **Tática/defesa:** contornar uma quina com caminho realmente livre; defensor vê o caminho e sai lateralmente. A prévia não permite atravessar a quina. Carga expõe o usuário e não dá mais dano.
- **Aceite sem tela:** reta contra alvo a 6 m registra exatamente 1 hit de 100; alvo 1 m lateral recebe zero. Parede antes do cotovelo cancela contato no segundo segmento. O deslocamento final usa a tangente final, não a direção do lançador.

### X — Two-Hit Combo → HUD: Combo de Duas Setas

- **Origem/referência:** M, despacho aproximado no relatório; A para encadeamento e controle. Inspiração C na manipulação de vetores de Gunko, sem afirmar nome canônico da técnica.
- **Entrada/fases:** toque; P 0,25 s; primeira seta varre adiante em 0,15 s. Novo toque entre t=0,40 e 0,80 confirma a segunda; esta ativa em t=0,95 durante 0,15 s; R 0,35 s. Sem novo toque, termina em t=0,80 com R 0,20. Não precisa acertar a primeira para emitir a segunda.
- **Acerto:** primeira cápsula horizontal de 4 m, raio 0,45, seleciona primeiro alvo; 70 bruto e deslocamento lateral de até 1 m para o lado indicado pela mira inicial. Segunda cápsula de 5 m, raio 0,45, nova direção congelada ao confirmar; 110 bruto, empurra 2 m. Máximo 2 hits/alvo; sem homing nem vínculo automático. Energia 75 total; recarga 7 s.
- **Corpo/visual/som:** pivô do quadril e dois gestos de braço opostos, sem corrida. Duas setas materiais, primeiro vetor curvo curto e segundo reto; números discretos de etapa na prévia, sem chuva de flechas. Mesmo GLB de Z; dois estalos de alturas diferentes e tremor L/M nos contatos; nenhum dano no chão.
- **Tática/defesa:** reposicionar e reorientar a segunda seta; intervalo permite sair, guardar ou interromper. Primeiro hit não garante o segundo.
- **Aceite sem tela:** alvo imóvel no cruzamento de ambas as trajetórias recebe 70+110 em eventos separados; sem repetição recebe só 70. Repetição fora da janela não cria terceiro hit nem cobra outro custo.

## 2. Supa Supa — supa_supa

Identidade: corpo-lâmina e esgrima corporal. Daz Bonez contra Zoro: pés de lâmina em Atomic Spurt, mãos juntas em Daisy e cortes cruzados em Spar Break. Atomic **Spurt** não é Atomic **Spar**; conservar a distinção. [Fonte: Supa Supa, técnicas](https://onepiece.fandom.com/wiki/Supa_Supa_no_Mi).

### Z — Projectile Slash → HUD: Corte Projetado

- **Origem/referência:** M; não localizado como nome próprio de Daz. A fiel ao corte aéreo solicitado, usando braço-lâmina; não rebatizar como Atomic Spar.
- **Entrada/fases:** toque; P 0,22 / A 0,60 / R 0,28 s. Corte vertical segue direção inicial a 25 m/s por até 15 m.
- **Acerto:** lâmina viajante 0,25 m de largura × 2 m de altura × 0,25 m de profundidade, varrida; atravessa até 3 inimigos, para na parede. 1 × 90 por alvo; sem controle extra. Energia 35; recarga 3,5 s.
- **Corpo/visual/som:** ombro gira e braço desce como sabre; silhueta vertical de aço branco, filete cinza e faísca só no contato. Chão recebe risco visual onde a lâmina o toca. Blender indispensável: antebraço-lâmina 0,65 m, fio espesso 0,025 m; som de aço cortando ar, tremor L.
- **Tática/defesa:** punir alinhamento e saltos baixos; largura pequena permite passo lateral. Não explode ao terminar alcance.
- **Aceite:** três alvos colineares a 4/7/10 m recebem 90 cada; quarto a 12 m e alvo 1 m lateral recebem zero; parede a 6 m protege os seguintes.

### X — Atomic Spurt → HUD: Patinação Atômica

- **Origem/referência:** M+C, Atomikku Supāto: deslocamento cortante com lâminas nos pés; adaptação A permite orientar a patinação.
- **Entrada/fases:** segurar; P 0,18 s, patinar até 1,20 s a 9 m/s; soltar freia em R 0,32 s. Direção gira no máximo 75°/s. Só inicia no chão; termina ao perder apoio.
- **Acerto:** duas cápsulas nos antebraços, raio 0,25, comprimento 0,85 m; varrer trajetória real do corpo. 1 × 105 por alvo no cast, mesmo se circular e tocar novamente; empurra 1 m. Energia 45; recarga 5 s.
- **Corpo/visual/som:** joelhos flexionados, patins realmente apoiados, braços abertos baixos; sem teleporte. Blender indispensável: lâminas de sola 0,35 × 0,035 × 0,12 m e braços de Z. Trilhos rasos no chão, faísca metálica, raspagem contínua que termina na freada; tremor L no contato.
- **Tática/defesa:** atravessar uma lateral e reposicionar; terreno quebrado e curva limitada impedem perseguição automática. Corpo vulnerável durante todo o percurso.
- **Aceite:** manter tecla 1 s desloca 9 m após preparo em piso livre; reencontrar o mesmo alvo não duplica 105; degrau sem apoio encerra e libera controle.

### C — Sparkling Daisy → HUD: Margarida Cortante

- **Origem/referência:** M+C, Supākuringu Deijī; mãos com lâminas se unem pelos punhos e perfuram à frente. A para distribuição do dano.
- **Entrada/fases:** toque; P 0,35 / A 0,18 / R 0,42 s. Passo corporal máximo 1 m, interrompido por obstáculo.
- **Acerto:** cone frontal 45° de abertura total, 3 m de comprimento, até 1,5 m de altura a partir das mãos. 1 × 150 por alvo. Corte residual visual continua 2 m atrás, mas só causa 70 a alvos fora do cone em cápsula axial raio 0,25; exclusão impede dano duplo. Energia 65; recarga 7 s. Empurrão 1,5 m somente nos alvos do cone.
- **Corpo/visual/som:** mãos abertas, punhos juntos, centro do peito avança; cinco fios irradiam frontalmente como pétalas metálicas, nunca círculo no chão. Blender: dez dedos-lâmina 0,22 m e palmas 0,25 m, indispensáveis. Estalo de aço mais baque seco; tremor M.
- **Tática/defesa:** perfurar pequena frente e quem se alinha atrás; flancos ficam livres. Preparação de mãos denuncia a direção, fixada ao início da fase ativa.
- **Aceite:** alvo central a 2 m recebe 150, alvo axial a 4 m recebe 70, alvo atrás do usuário recebe zero; ninguém recebe 220 por sobreposição.

### V — Spar Break → HUD: Ruptura Cruzada

- **Origem/referência:** M+C, Supā Bureiku: cruzamento dos braços-lâmina gera cortes horizontais; não é giro tornado nem explosão radial.
- **Entrada/fases:** toque; P 0,50 s; dois planos de corte em t=0,50 e 0,70; A total 0,30 / R 0,60 s. Sem deslocamento.
- **Acerto:** dois prismas horizontais de 5 m largura × 0,5 m altura × 6 m alcance, centrados à altura do tórax, orientação congelada; 2 × 95 por alvo; segundo empurra 2 m. Parede bloqueia segmento correspondente. Energia 95; recarga 12 s.
- **Corpo/visual/som:** braços cruzam e abrem com contra-rotação do tronco; duas faixas de aço, cicatriz horizontal no cenário apenas cosmética. Braços GLB de Z; sem modelo adicional. Dois golpes de guilhotina em estéreo espacial, tremor M só no segundo.
- **Tática/defesa:** cortar formação larga; salto acima dos planos, recuo e flanco evitam. Recuperação longa pune erro.
- **Aceite:** alvo no centro a 5 m recebe 95 em t=0,50 e 0,70; alvo atrás e a 3 m lateral não recebem; nada acerta em raio circular.

## 3. Batto Batto — batto_batto

Identidade: precisão do Rokushiki, engano defensivo e mordida de sono. O rótulo **Batto Batto** é preservado como id do mod; a fonte consultada atualmente também o associa a Stussy, mas o kit abaixo se ancora nas ações mostradas. Não importar automaticamente poderes do morcego vampiro de jogos. Referência de Stussy: esquiva com imagem residual e mordida usada em Kaku/Lucci no arco Egghead. [Fonte: Stussy](https://onepiece.fandom.com/wiki/Stussy). Os três primeiros slots são técnicas Rokushiki fornecidas pelo mod, com assinatura corporal A; não afirmar que todos foram mostrados individualmente por Stussy.

### Z — Finger Pistol → HUD: Pistola de Dedo

- **Origem/referência:** M; C na base Shigan, perfuração com dedo; A na execução leve deste kit.
- **Entrada/fases:** toque; P 0,12 / A 0,08 / R 0,20 s. Sem avanço automático.
- **Acerto:** cápsula dedo→mira, 1,6 m, raio 0,16 m; primeiro alvo, 1 × 60. Nenhum projétil distante, sangramento ou stun. Energia 18; recarga 1,5 s.
- **Corpo/visual/som:** punho solto, indicador preciso, passo de apoio mínimo; punho retorna junto ao queixo. Asa parcial pequena fecha junto ao ombro, não vira lâmina. Ponto branco e acento vinho no ar; nada no chão. Modelo compartilhado de asa membranosa, envergadura aberta 2,6 m, dispensável para Z mas necessário no conjunto B/V. Estalo seco, tremor L.
- **Tática/defesa:** castigar recuperação sem lançar inimigo para fora de B. Alcance curto e guarda frontal bastam para responder.
- **Aceite:** alvo a 1,2 m recebe 60 uma vez, a 2,2 m recebe zero, mesmo após esperar 1 s.

### X — Tempest Kick → HUD: Chute Tempestade

- **Origem/referência:** M+C na base Rankyaku; A na postura suspensa breve, sem transformar o golpe em ataque de asa.
- **Entrada/fases:** toque; P 0,28 s inclui salto de 0,7 m; chute e onda em A 0,65 s; R 0,30 s até aterrissar. Sem voo mantido.
- **Acerto:** crescente horizontal 2,8 m de largura × 0,35 m de altura/profundidade; 20 m/s, máximo 13 m; 1 × 90 por alvo, atravessa até 2 inimigos, parede bloqueia. Empurra 1 m. Energia 35; recarga 4 s.
- **Corpo/visual/som:** quadril inclinado, perna chicoteia, asas equilibram; vento pálido com contorno vinho, sem enxame. Sem marca de área no chão. Asa GLB compartilhada; meia-lua pode ser malha procedural. Assobio cortante, tremor L.
- **Tática/defesa:** corte horizontal para cobrir duas posições, distinto do tiro pontual de C. Saltar acima ou sair da faixa evita; aterrissagem é punível.
- **Aceite:** dois alvos na mesma faixa recebem 90 cada; alvo 1 m acima do plano e alvo atrás da parede não recebem.

### C — Flying Finger Pistol → HUD: Pistola de Dedo Voadora

- **Origem/referência:** M+C, Tobu Shigan: Stussy perfura Lu Feld à distância com pressão pelo dedo; A para cadência de até três toques.
- **Entrada/fases:** primeiro toque tem P 0,16 s e emite em t=0,16; até dois novos toques nas janelas [0,20;0,40] e [0,42;0,62] emitem em t=0,44 e 0,72. R 0,25 após a última emissão. Sem tecla nova, não completar automaticamente.
- **Acerto:** cada bala raio 0,10 m, 35 m/s, 18 m; para no primeiro contato. Até 3 × 36, um hit por bala/alvo. Energia 38 cobrada no primeiro toque; recarga 5 s. Sem empurrão nem stun por bala.
- **Corpo/visual/som:** mão junto ao rosto, três movimentos curtos do indicador; membrana acompanha o equilíbrio. Anéis minúsculos de pressão, sem projétil mágico grande ou crateras; não exige Blender adicional. Três estalos discretos, tremor L apenas no primeiro contato por cast.
- **Tática/defesa:** pressionar janela de aproximação com mira reamostrada em cada toque; paredes e deslocamento lateral respondem. O usuário fica preso ao ritmo se insistir nos três tiros.
- **Aceite:** três toques válidos geram exatamente três balas e 108 bruto total no alvo imóvel; tecla mantida não auto-repete. Repetição tardia durante recarga não abre novo cast.

### V — Paper Art: Afterimage → HUD: Arte de Papel: Pós-imagem

- **Origem/referência:** M+C, Kami-e «Zanshin»: Stussy deixa imagem residual ao evitar ataque de Lucci; A para janela reativa. Não causa dano automático.
- **Entrada/fases:** toque; P 0,08 / janela 0,55 s / R 0,25. Primeiro ataque direto elegível que atingiria o corpo consome a janela e move até 2 m lateralmente em 0,12 s, à esquerda/direita conforme entrada. Sem ataque, apenas expira.
- **Acerto/defesa:** dano 0, nenhum alvo ofensivo. Nega **um** contato direto de melee/projétil na janela; não nega explosão, chão persistente ou dano já aplicado. Servidor testa destino livre antes de esquivar: se ambos os lados bloqueados, recebe o golpe normalmente e encerra. Energia 45; recarga 9 s. Não teleporta para trás do atacante.
- **Corpo/visual/som:** corpo relaxa e dobra lateralmente, asas deixam rastro; imagem parada dura 0,30 s e dissolve. Mesh duplicada sem colisão; asa compartilhada. Sopro curto, tremor L só no sucesso; nenhum anel no chão.
- **Tática/defesa:** bait de golpe único e reposicionamento para B. Inimigo pode esperar a janela ou usar segundo ataque/área. Não garante mordida, pois há recuperação.
- **Aceite:** hits diretos em t=0,20/0,35: só o primeiro é negado; segundo acerta se a nova posição estiver em alcance. Área em t=0,20 causa dano. Expiração sem ataque não move nem fere ninguém.

### B — Forgive Me...♡ → HUD: Me perdoe...♡

- **Origem/referência:** M; C na mordida que põe Kaku/Lucci para dormir, sem assegurar que a fala seja nome formal. A para duração curta, defesa e resistência de chefes; não dar roubo de vida sem evidência.
- **Entrada/fases:** toque exige alvo no cone frontal 50°, até 1,5 m e linha livre; P 0,30 / contato 0,12 / R 0,45 s. Revalidar contato no fim do preparo; se fugiu, erra. Não teletransporta.
- **Acerto:** um alvo, cápsula boca→ombro raio 0,22 m; 1 × 70 e sono de 1,8 s após o dano. Qualquer dano posterior encerra o sono; chefes só tomam 70. Guarda frontal evita sono e aplica redução comum. Energia 65; recarga 12 s.
- **Corpo/visual/som:** mão se apoia no ombro, pescoço aproxima, pequena abertura de asas e mordida inequívoca; sem sexualizar a animação. Blender indispensável: presas de 0,06 m e asas 2,6 m. Pequeno ícone de sono acima do alvo, vinho apagado; som de mordida abafada e suspiro sem voz; tremor L. Chão sem efeito.
- **Tática/defesa:** interrupção de alvo isolado; dano aliado acorda, evitando cadeia gratuita. Recuo no preparo, guarda ou ataque interrompem a tentativa.
- **Aceite:** alvo a 1 m sofre 70 e dorme 1,8 s; novo dano após 0,4 s o acorda imediatamente. Chefe nunca fica preso. Alvo que sai para 2,5 m no preparo não sofre dano nem sono.

## 4. Imu — imu

Identidade: uma perfuração sombria ameaçadora, não gravidade de Yami. Manter somente Z. Não atribuir espécie de fruta, transformação completa ou sistema de possessão ao id do mod. A cena de Cobra/Sabo mostra apêndice escuro pontiagudo; o nome Devil's Arrow é tratado como M, não como nome oficial confirmado. [Fonte: capítulo 1085, resumo](https://onepiece.fandom.com/wiki/Chapter_1085).

### Z — Devil's Arrow → HUD: Flecha do Demônio

- **Origem/referência:** M; C na perfuração sombria da cena de Mary Geoise; A na extensão/retração e carga. Sem dano de execução instantânea.
- **Entrada/fases:** segurar 0,35–1 s; direção pode acompanhar mira até soltar. Toque solta no mínimo. P = carga; A extensão 0,20 s + retração 0,25 s; R 0,45 s. Alcance interpolado 6–12 m conforme carga; dano 140–220 linear. Não nasce sob o inimigo.
- **Acerto:** ponta em cápsula raio 0,30 m saindo do corpo, varrida ao longo da linha; atravessa até 2 inimigos, para na parede. Um hit por alvo apenas na extensão; retração não causa novo dano. Lentidão 25% por 0,6 s, sem prisão. Energia 65; recarga 6 s.
- **Corpo/visual/som:** tronco imóvel, braço indica a vítima, apêndice emerge atrás do ombro; silhueta preta contínua ligada ao usuário, borda carmim apenas na ponta. Prévia direcional estreita no chão; sem círculo, trono invocado ou explosão no fim. Blender indispensável: apêndice deformável de 12 m máximo, haste 0,18 m, ponta triangular de 0,8 × 0,5 m. Grave crescente e estalo seco no impacto; tremor M.
- **Tática/defesa:** punir corredor e alinhamento. Carga longa expõe e fixa a direção ao soltar; passo lateral e cobertura respondem. Não puxa o alvo nem compartilha a absorção de Yami.
- **Aceite:** carga máxima em dois alvos a 6/10 m gera 220 cada; terceiro a 11 m recebe zero. Retração não repete dano. Carga mínima não alcança alvo a 8 m; muro a 4 m interrompe a ponta. Usuário não se desloca.

## 5. Neko Neko Leopard — neko_neko_leopard

Identidade: predador de curta distância, cortes aéreos e descarga de pressão por contato. Lucci combina garras e Rokushiki; Gaichō sai das garras, Shugan usa a mão inteira e Rokuōgan usa os dois punhos próximos do alvo. [Fonte: Leopard, técnicas](https://onepiece.fandom.com/wiki/Neko_Neko_no_Mi%2C_Model%3A_Leopard). O slot X continua Rankyaku básico: não promover silenciosamente a Hyōbi. Shugan é visto na forma desperta; usar só a mão parcial é A, sem conceder passivas de despertar.

### Z — Finger Pistol → HUD: Pistola de Garra

- **Origem/referência:** M+C, Shigan de Lucci; A para passinho e ferida leve. Base reconhecível: indicador perfura, não soco genérico nem projétil.
- **Entrada/fases:** toque; P 0,14 / A 0,10 / R 0,22 s. Avanço máximo 0,65 m durante ativo, sem seguir alvo.
- **Acerto:** cápsula frontal 1,8 m, raio 0,18; primeiro alvo; 1 × 70, mais 2 × 8 de ferida em +0,5/+1 s. Ferida do mesmo caster substitui, não empilha. Energia 22; recarga 2 s; sem stun.
- **Corpo/visual/som:** postura baixa, escápula projeta, indicador com garra dourada; rosetas na mão parcial. Blender indispensável: mão/antebraço de 0,55 m, garra 0,10 m. Traço âmbar curto, dois pontos discretos de ferida, sem sangue necessário; chão sem efeito. Estalo de perfuração, tremor L.
- **Tática/defesa:** abrir pressão e manter alcance; alvo pode recuar durante preparo. Diferente do Batto: pequeno compromisso para frente e ferida, em vez de precisão estacionária.
- **Aceite:** alvo a 1,5 m toma 70+8+8; sem acerto inicial não há ferida. Um cast não registra duas perfurações apesar do avanço.

### X — Tempest Kick → HUD: Chute Tempestade

- **Origem/referência:** M+C, Rankyaku; A no plano vertical para diferenciar da versão horizontal suspensa de Batto.
- **Entrada/fases:** toque; P 0,23 / onda A 0,55 / R 0,27 s; chute ascendente, usuário permanece no chão.
- **Acerto:** crescente vertical 2,4 m alto × 0,35 m largo × 0,25 m profundo, 24 m/s, até 13,2 m. Atravessa até 2 alvos, 1 × 100 cada, impulso vertical máximo 0,8 m nos comuns; parede bloqueia. Energia 38; recarga 4,5 s.
- **Corpo/visual/som:** perna sobe de baixo para cima com contrapeso do braço; pé felino parcial 0,35 m obrigatório, garra curta. Fio branco com borda âmbar, risco vertical no contato, nenhum disco no chão. Som de chicote de vento, tremor L.
- **Tática/defesa:** alcançar alvo em salto; passo lateral basta. Não combina prisão aérea automática com C.
- **Aceite:** alvo 1 m acima do centro da onda é atingido; alvo 1 m lateral não é. Lançamento é limitado a 0,8 m e inexiste em chefe.

### C — Tempest Kick "Victory Bird" → HUD: Rankyaku: Pássaro da Vitória

- **Origem/referência:** M+C, Rankyaku «Gaichō»; Lucci produz o corte largo pelas garras. Nome histórico Rankyaku não obriga animar um chute.
- **Entrada/fases:** toque; P 0,55 / A até 0,9 / R 0,50 s. Direção fixa ao emitir, 20 m/s, 18 m de alcance.
- **Acerto:** frente viajante em V raso, duas cápsulas formando asas de 3 m cada, raio 0,25; envergadura total 6 m; 1 × 160 por alvo por cast mesmo na interseção. Atravessa até 5 inimigos; parede corta cada asa localmente, sem atravessar cobertura. Sem explosão ou guia. Energia 70; recarga 9 s.
- **Corpo/visual/som:** mãos-garra abrem de dentro para fora, peito exposto; silhueta nítida de ave abstrata feita de ar, não invocação animal. Malha V 6 × 0,5 × 1 m, procedural; mãos GLB de Z. Ar branco com duas pontas âmbar; poeira apenas ao raspar chão. Assobio longo de lâmina, tremor M no contato inicial.
- **Tática/defesa:** cobrir formação larga com preparo punível; agachar não será defesa garantida se a cápsula do alvo ainda interceptar. Recuar, saltar acima ou usar cobertura funciona.
- **Aceite:** alvo central na junção das asas recebe 160 e não 320; alvos ±2 m laterais na frente recebem um hit; atrás do usuário recebe zero.

### V — Hand Pistol → HUD: Pistola de Mão

- **Origem/referência:** M+C, Shugan contra Sentomaru; A na adaptação parcial e janela de carga. Mão inteira estendida, diferente do indicador de Z.
- **Entrada/fases:** segurar 0,25–0,70 s; liberar produz extensão A 0,12 / R 0,50 s. Toque usa mínimo. Sem avanço, alcance exige proximidade.
- **Acerto:** cápsula frontal de 2 m, raio 0,30; um alvo, 130–180 bruto linear com carga; empurra até 1,2 m. Sem dano periódico e sem propriedade quebra-guarda. Energia 60; recarga 7 s.
- **Corpo/visual/som:** cinco dedos unidos como lança, mão amplia parcialmente; ombro recua na carga e gira ao soltar. Blender indispensável: mão felina 0,35 m, dedos rígidos e garras 0,12 m. Cinco fios convergem num único impacto âmbar escuro; não disparar cinco balas. Chão sem marca. Som seco e grave, tremor M.
- **Tática/defesa:** punir inimigo ocupado em animação; não substitui o tiro rápido de Z, pois cobra tempo imóvel. Recuar 2,5 m antes da soltura evita.
- **Aceite:** carga mínima/máxima gera 130/180 em um evento; cinco dedos nunca causam cinco hits. Alvo a 3 m não recebe dano.

### B — Six King Gun → HUD: Pistola dos Seis Reis

- **Origem/referência:** M+C, Rokushiki Ōgi: Rokuōgan, descarga pelos dois punhos em curta distância contra Luffy. Não usar a variante de cauda Sai Dai Rin sem nome correspondente.
- **Entrada/fases:** toque; P 0,65 / A 0,12 / R 0,80 s. Sem salto, dash, aura periódica ou alvo teleguiado.
- **Acerto:** cápsula entre punhos e frente, 1,6 m, raio 0,45; primeiro alvo, 1 × 260 bruto, empurra 3 m; sem bypass genérico de defesa. O cone de pressão de 6 m atrás é apenas VFX, não dano radial escondido. Energia 110; recarga 16 s.
- **Corpo/visual/som:** dois punhos paralelos quase encostam no tórax do alvo; cotovelos fechados, pernas fincam apoio. Mãos GLB de Z; anéis comprimidos no contato abrem atrás do alvo. Branco e cinza com acento âmbar; chão só poeira no apoio. Um baque surdo de pressão e deslocamento de ar, tremor F.
- **Tática/defesa:** grande punição de erro confirmado; longo preparo sem agarrão permite fugir/interromper. Mesmo nome não significa seis hits.
- **Aceite:** alvo a 1 m sofre exatamente 260 uma vez; alvo a 3 m e alvo atrás dele a 5 m sofrem zero, embora o VFX os alcance. Sem alvo não cria explosão.

## 6. Neko Neko Sabertiger — neko_neko_sabertiger

Identidade: prender ritmo em curta distância, picotar com dedos e ameaçar com presas. Who's-Who usa Shigan Madara em rajada, Gagan como mordida de ar e Tekkai Kibasen como bote com presas endurecidas contra Jinbe. [Fonte: Saber Tiger, técnicas](https://onepiece.fandom.com/wiki/Neko_Neko_no_Mi%2C_Model%3A_Saber_Tiger). Nada de substituir Fang Pistol por duas facas comuns.

### Z — Finger Pistol → HUD: Pistola de Dedo

- **Origem/referência:** M+C na base Shigan; A no recuo corporal felino desta versão. O dedo continua sendo o contato principal.
- **Entrada/fases:** toque; P 0,18 / A 0,10 / R 0,30 s. Perfura em posição e recua até 0,8 m durante recuperação, com varredura de obstáculo, sem invulnerabilidade.
- **Acerto:** cápsula frontal 2 m, raio 0,22; primeiro alvo, 1 × 80 e lentidão 20% por 0,5 s. Energia 25; recarga 2,5 s. Não ferir durante o recuo.
- **Corpo/visual/som:** braço maior e mais pesado que Batto, pé traseiro carrega o recuo; mão listrada, garra visível. Blender: antebraço 0,65 m e garra 0,12 m. Traço marfim curto com acento vermelho queimado; pequeno arrasto de sola, sem área no chão. Estalo grave, tremor L.
- **Tática/defesa:** cutucar e abrir distância para C; recuo pode tirar o próprio usuário do alcance de X. Defender com cobertura corporal/afastamento, ou perseguir a recuperação.
- **Aceite:** alvo a 1,5 m recebe 80 uma vez; usuário recua 0,8 m em piso livre e zero quando há parede encostada atrás; nenhuma segunda hitbox acompanha o recuo.

### X — Finger Pistol Spots → HUD: Pistola de Dedo: Manchas

- **Origem/referência:** M+C, Shigan «Madara»; dedos de ambas as mãos atacam repetidamente. “Manchas” descreve o padrão de perfurações, não projéteis manchados no chão.
- **Entrada/fases:** segurar; P 0,22 s; A 0,75 s, seis golpes em t=0,22/0,37/0,52/0,67/0,82/0,97; R 0,38 s. Soltar cancela os golpes futuros e inicia R; sem reembolso.
- **Acerto:** alternar cápsulas dos dedos, comprimento 2,2 m, raio 0,18, eixos ±0,12 m do centro. Primeiro inimigo em cada golpe; 6 × 24 bruto máximo por alvo. Direção pode girar até 30°/s, corpo parado. Sem stun por golpe. Energia 55; recarga 6 s.
- **Corpo/visual/som:** ombros alternam, cotovelos retornam, patas estabilizam. Mãos GLB de Z; pontos marfim no ar e no contato, sem explosão. Seis estalos com dinâmica crescente, tremor L somente no último contato.
- **Tática/defesa:** pressionar quem permanece perto; sair do alcance interrompe dano, não cria auto-follow. Compromisso corporal permite flanquear.
- **Aceite:** alvo imóvel recebe seis eventos de 24 separados por 0,15 s; sair em t=0,55 limita a três hits. Soltar em t=0,40 limita a dois.

### C — Fang Pistol → HUD: Pistola de Presas

- **Origem/referência:** M+C, Gagan; maxilar projeta ar com desenho de presas que se fecha no contato. A para velocidade e seleção do alvo.
- **Entrada/fases:** toque; P 0,32 / voo A até 0,8 / R 0,35 s; emissão no fim do preparo.
- **Acerto:** um projétil composto de duas presas, cápsula central raio 0,45 m, 22 m/s, alcance 17,6 m; primeiro alvo/parede. 1 × 130 bruto; duas presas não dobram dano. Sem explosão, captura ou ricochete; empurra 1 m.
- **Custo:** energia 48; recarga 5,5 s.
- **Corpo/visual/som:** pescoço projeta focinho e mandíbula fecha; transformação parcial indispensável. Blender: focinho 0,6 m e duas presas curvas 0,45 m; VFX repete contorno vazio do maxilar, branco/marfim com borda vermelha apagada. Chão sem decal de área; som de ar comprimido e mordida seca, tremor M.
- **Tática/defesa:** pressão média distância, pontual, não chuva. Ler abertura da boca e sair do eixo; parede absorve.
- **Aceite:** alvo a 8 m recebe 130 em um evento; alvos a 1 m de cada lado recebem zero. Colidir com parede não gera dano além dela.

### V — Fang Flash → HUD: Clarão das Presas

- **Origem/referência:** M+C, Tekkai «Kibasen»; bote frontal com presas endurecidas. A para resistência temporária de dano, sem invulnerabilidade ou quebra-guarda.
- **Entrada/fases:** toque; P 0,40 s agachado; A 0,32 s em linha reta por até 6,4 m, sem corrigir rumo; R 0,60 s. Durante ativo recebe 75% do dano normal, apenas nesse intervalo; não anula controle que já interromperia o cast.
- **Acerto:** cápsula do focinho raio 0,55 m, primeiro inimigo/parede encerra avanço; 1 × 190; empurra até 2,5 m. Energia 80; recarga 10 s.
- **Corpo/visual/som:** costas contraem, cabeça entre ombros, impulso de ambas as pernas e mandíbula à frente; focinho/presas de C indispensáveis. Presas escurecem no preparo e deixam dois rastros breves; trilho de poeira estreito, sem círculo final. Estalo de endurecimento e baque de mordida, tremor M.
- **Tática/defesa:** entrar sob fogo leve; não atravessa grupo inteiro. Esquiva lateral deixa recuperação longa ao lado do inimigo; paredes encurtam o bote.
- **Aceite:** alvo a 4 m recebe 190 e encerra avanço; alvo atrás dele não recebe. Em ativo, dano de entrada 100 vira 75 antes dos demais modificadores; em preparo/recuperação continua 100.

## 7. Uo Uo Seiryu — uo_uo_seiryu

Identidade: alternar arma pesada, pressão e respiração de dragão. Todos os seis slots entram. Raimei Hakke, Kongō Kabura e Kōsanze Ragnaraku usam o kanabo de Kaido; não são seis poderes elementais intrínsecos da fruta. [Fonte: Hassaikai](https://onepiece.fandom.com/wiki/Hassaikai). Kaifū produz lâminas de vento; Bolo Breath é sopro de fogo concentrado. [Fonte: Seiryu](https://onepiece.fandom.com/wiki/Uo_Uo_no_Mi%2C_Model%3A_Seiryu).

### Z — Thunder Bagua → HUD: Bagua do Trovão

- **Origem/referência:** M+C, Raimei Hakke; golpe veloz de kanabo contra Luffy. A para avanço curto e único arco.
- **Entrada/fases:** toque; P 0,28 / A 0,18 / R 0,45 s. Avança no máximo 3 m durante o ativo; direção fixada no fim do preparo.
- **Acerto:** arco horizontal de 100°, raio 2,2 m a partir do ombro, espessura 0,35 m, varrido com movimento do corpo; 1 × 155 por alvo, máximo 3 alvos. Empurra 2 m; sem paralisia elétrica. Energia 55; recarga 5 s.
- **Corpo/visual/som:** duas mãos no kanabo, pé traseiro impulsiona e quadril conduz. Blender indispensável: kanabo de 1,8 m, cabeça de 0,35 m de diâmetro, espinhos legíveis. Rastro preto-violeta estreito e faíscas como linguagem do impacto, sem tempestade no chão. Chicote grave e baque, tremor M.
- **Tática/defesa:** punir a curta distância; leitura do ombro permite esquiva lateral, distância longa evita. Não atravessa parede nem ganha invulnerabilidade.
- **Aceite:** inimigo no arco recebe 155 uma vez apesar da varredura; alvo atrás não recebe; deslocamento nunca excede 3 m.

### X — Vajra Arrow → HUD: Flecha Vajra

- **Origem/referência:** M+C, Kongō Kabura; o kanabo lança onda de choque, não flecha de arco nem raio do céu.
- **Entrada/fases:** toque; P 0,42 / voo A até 0,75 / R 0,40 s. Emissão única no final do movimento do kanabo.
- **Acerto:** cápsula viajante raio 0,65 m, comprimento 1,5 m, 24 m/s, 18 m; atravessa até 3 alvos, 1 × 135 cada, empurra 1,5 m. Parede encerra. Energia 50; recarga 6 s.
- **Corpo/visual/som:** giro curto dos ombros, pés no chão, kanabo aponta a linha final. GLB de Z; onda branca comprimida, contorno violeta e rastro curto, chão sem área. Som de pressão liberada, tremor M no primeiro contato.
- **Tática/defesa:** derrubar distância com linha estreita, sem sair do lugar; cobertura e passo lateral respondem. Recuperação impede emendar instantaneamente Bagua.
- **Aceite:** três alvos alinhados recebem um hit cada; não há segundo hit de explosão ao TTL ou ao muro.

### C — Demolition Gust → HUD: Vendaval Demolidor

- **Origem/referência:** M+C, Kaifū; dragão expele cortes de vento. Não usar Tatsumaki Kaifū para justificar tornado permanente, pois é outro nome.
- **Entrada/fases:** toque; P 0,50 s; exalar cinco lâminas em t=0,50/0,60/0,70/0,80/0,90; R 0,45 s após última emissão. Direções fixas relativas à mira inicial: −24°, −12°, 0°, +12°, +24°.
- **Acerto:** cada crescente tem largura 1,8 m, altura/profundidade 0,25 m; velocidade 18 m/s, alcance 16 m. Cada um para no primeiro inimigo/parede; 55 bruto por lâmina, teto 3 hits/165 por alvo por cast. Sem sucção/atordoamento.
- **Custo:** energia 70; recarga 9 s.
- **Corpo/visual/som:** cabeça e pescoço de dragão surgem ao redor da cabeça humana, que fica oculta; mandíbula aberta e pescoço alterna ligeiramente os ângulos. Blender indispensável: cabeça 1,4 × 0,8 × 0,9 m, pescoço 1,5 m, bigodes sem colisão. Lâminas branco-azuladas com vazios entre elas; riscos breves no chão só onde passam. Exalação cortada em cinco sopros, tremor L na emissão inicial.
- **Tática/defesa:** negar leque de aproximação, com corredores entre trajetórias; alvo próximo pode tomar até três, nunca cinco empilhados. Usuário fica parado enquanto exala.
- **Aceite:** um alvo largo interceptando cinco lâminas toma no máximo 165; alvo entre duas trajetórias sem sobreposição real recebe zero; remover partículas não muda acertos.

### V — Blast Breath → HUD: Sopro Destruidor

- **Origem/referência:** M+C, Bolo Breath; fogo concentrado pela boca do dragão. A para canalização e giro limitado, sem explosão obrigatória ao terminar.
- **Entrada/fases:** segurar; P 0,70 s; A até 1,20 s; R 0,60. Toque produz só um tique no início do ativo; manter permite seis, a cada 0,20 s. Soltar após preparo interrompe tiques futuros. Giro máximo 15°/s; não andar durante emissão.
- **Acerto:** feixe em cápsula segmentada de 20 m, raio 0,65 m, truncado na primeira parede; até 6 × 35 bruto por alvo (210). Tiques em tempo ativo 0/0,2/0,4/0,6/0,8/1,0; sem dano residual invisível. Energia 90; recarga 12 s.
- **Corpo/visual/som:** pescoço recua com pressão, peito se expande antes da exalação; cabeça GLB de C indispensável. Núcleo branco-amarelo, casca laranja, fumaça que não esconde o limite do feixe; escurecimento no chão somente cosmético. Rugido de ar/fogo sem voz, tremor M na abertura, não em cada tique.
- **Tática/defesa:** varrer lentamente corredor; expõe flancos e prende o usuário. Cobertura bloqueia; correr transversalmente reduz os tiques recebidos.
- **Aceite:** alvo dentro do feixe o período todo recebe 210, não dano por frame; soltura após 0,45 s ativa limita a três tiques/105. Muro a 7 m protege alvo a 10 m.

### B — Conqueror of Three Worlds Ragnaraku → HUD: Ragnaraku dos Três Mundos

- **Origem/referência:** M+C, Kōsanze Ragnaraku; Kaido ergue o kanabo e desfere golpe descendente após salto. A para salto curto controlável, sem invocar meteoros.
- **Entrada/fases:** toque mirando chão livre a até 7 m; P 0,60 inclui salto de 2,5 m; descida A 0,30 s; impacto ao tocar chão, R 0,75 s. Destino congela em t=0,30. Teto baixo limita altura; se não houver espaço mínimo de 1 m acima, rejeitar antes de cobrar.
- **Acerto:** contato do kanabo em cápsula raio 0,50 m, comprimento 2 m, 240 bruto; onda de chão em disco raio 2,5 m e altura 0,5 m causa 100 a quem não tomou contato. Um único dano por alvo (maior faixa); chefes sem queda, comuns tombam 0,5 s. Energia 110; recarga 16 s.
- **Corpo/visual/som:** braços altos, quadril dobra na descida, pés recuperam apoio; kanabo de Z e braço escamoso parcial 0,7 m. Marcação oval do destino e fenda radial curta no solo, sem crateras obrigatórias. Violeta/preto no arco, poeira bege, estrondo de madeira/pedra, tremor F.
- **Tática/defesa:** castigar alvo comprometido no chão; telegráfico, fugir do marcador ou interceptar o salto. Nada de perseguir alvo após congelar destino.
- **Aceite:** alvo sob arma recebe 240, não 340; alvo a 2 m do impacto recebe 100; alvo acima de 1 m fora da cápsula da arma recebe zero. Sem chão válido, rejeitar sem custo.

### N — Ikoku Sovereignty → HUD: Soberania Ikoku

- **Origem/referência:** M em Seiryu, com procedure aproximado. C para a técnica de Big Mom com Napoleon; **não é um golpe solo confirmado de Kaido nem sinônimo de Hakai**, a técnica conjunta. Manter o slot exigido, explicitamente A na execução com kanabo. [Fonte: Ikoku em Soru Soru](https://onepiece.fandom.com/wiki/Soru_Soru_no_Mi).
- **Entrada/fases:** segurar 0,8–1,4 s; liberar lança frente larga, A 0,90 / R 0,90 s. Carga altera largura de 3 para 5 m, não dano. Usuário parado, direção congela ao soltar.
- **Acerto:** frente de pressão retangular viajante, largura 3–5 m, altura 3 m, profundidade 1 m, 25 m/s, alcance 22,5 m; 1 × 280 por alvo, até 8 alvos, empurra até 4 m. Parede interrompe localmente a frente; nunca dano radial em torno do lançador. Energia 150; recarga 24 s.
- **Corpo/visual/som:** arco amplo de duas mãos com kanabo, pés plantados; adaptar o gesto de varrida, sem invocar Big Mom ou Napoleon. GLB de Z; onda de pressão com borda clara, centro transparente, acento violeta discreto. Trilha larga de poeira ao chão, sem destruir automaticamente toda a faixa. Grave crescente e estampido único, tremor F.
- **Tática/defesa:** atravessar formação e controlar corredor amplo; a maior janela de interrupção do kit e alto custo impedem uso sem preparo. Cobertura lateral e sair antes da emissão respondem.
- **Aceite:** alvo na faixa recebe 280 uma vez; atrás do usuário recebe zero. Carga máxima aumenta largura, mas não dano/quantidade de hits. Mensagem duplicada de N não gasta 300 nem cria segunda frente.

## 8. Ryu Ryu Brachiosaurus — ryu_ryu_brachiosaurus

Identidade: massa do pescoço e arsenal cibernético de Queen. Black Coffee, Brachio Launcher e Sparking Queen são armamentos/modificações do personagem, não poderes biológicos universais da fruta. Conservados porque o mod os incluiu. **Brachio Launcher não é Brachiotoguros**: não trocar os mísseis por constrição de pescoço. [Fonte: Queen](https://onepiece.fandom.com/wiki/Queen).

### Z — Brachio Bomber → HUD: Bomba Braquio

- **Origem/referência:** M+C na queda de cabeça de Queen contra Big Mom; A no corpo parcial e escala reduzida. Não lançar uma bomba solta.
- **Entrada/fases:** toque mirando chão até 6 m; P 0,75 s ergue corpo 2 m e pescoço; descida A 0,35; R 0,80 s. Ponto fixa ao iniciar subida. Exigir espaço de 3 m e chão; rejeitar sem custo se impossível.
- **Acerto:** cabeça parcial desce, esfera raio 0,8 m no contato causa 230; disco no solo raio 3 m/altura 0,5 causa 90 aos demais. Máximo um dano/alvo, escolher contato se sobreposto; empurra comuns até 2 m para fora. Energia 85; recarga 11 s.
- **Corpo/visual/som:** tronco inclina quase invertido, pescoço pesado guia mergulho e comprime ao tocar solo; não é soco com decal. Blender indispensável: pescoço articulado 3 m × 0,55 m, cabeça 1 × 0,6 × 0,65 m; contrapeso de cauda visual 1,5 m se necessário ao rig. Pele oliva, placas/cobre próprias de Queen; sombra de impacto crescente no chão, poeira e 12 fragmentos cosméticos. Baque pesado e estalo de solo, tremor F.
- **Tática/defesa:** queda muito anunciada pune agrupamento, mas deixa corpo exposto. Sai-se do marcador; interromper subida cancela o ataque. Não pode ser dirigido no último instante.
- **Aceite:** alvo sob cabeça recebe 230 uma vez; a 2,5 m recebe 90; a 3,5 m zero. Teto que obstrui espaço mínimo impede aceitação e gasto.

### X — Black Coffee Beam → HUD: Raio Café Negro

- **Origem/referência:** M+C, Black Coffee: laser cibernético de Queen que explode no contato; A para breve janela de disparo e explosão delimitada. Não é café líquido ou veneno.
- **Entrada/fases:** toque; P 0,65 s carrega a boca; A 0,10 s de emissão única; R 0,55 s. Direção congela nos últimos 0,15 s do preparo. Sem canalização por tiques.
- **Acerto:** linha de raio 0,25 m, comprimento 18 m, truncada no primeiro alvo/parede. Alvo direto recebe 150; esfera de explosão raio 1,5 m no contato causa 65 aos demais, com linha de visão e exclusão do alvo direto. Um dano por alvo, sem somar 215. Sem contato até alcance máximo: dissipa sem explosão. Energia 65; recarga 8 s.
- **Corpo/visual/som:** mandíbula mecânica destrava, pescoço se firma; recuo curto ao liberar. Blender indispensável: módulo de garganta/canhão 0,4 m dentro da cabeça de Z. Núcleo amarelo-branco fino, aros mecânicos e vapor no emissor; clarão pequeno e fumaça no ponto de contato, marca queimada cosmética no cenário. Carga eletrônica, estampido laser e detonação curta, tremor M uma vez.
- **Tática/defesa:** acertar posição anunciada e punir agrupamento em torno dela; bem diferente de V, postura móvel de salvas oculares sem explosão. Cobertura bloqueia linha, mas é necessário afastar-se do ponto de explosão. Boca é origem física, não a câmera.
- **Aceite:** alvo direto recebe 150; vizinho a 1 m do contato recebe 65; nenhum recebe 215. Parede entre boca e alvo bloqueia mesmo com câmera livre. Tiro no vazio não cria explosão no fim.

### C — Brachio Launcher → HUD: Lançador Braquio

- **Origem/referência:** M+C, lançadores do torso de Queen. A para módulos parciais presos ao jogador; não requer deixar o torso inteiro para trás nem recriar a piada do comando de voz.
- **Entrada/fases:** toque mirando chão até 16 m; P 0,55 s abre dois pods; emite mísseis em t=0,55 e 0,80; cada voo dura 0,70 s em parábola com ápice +3 m; R 0,45 s após segunda emissão. Destinos fixos ao aceitar: ponto mirado ±1,2 m no eixo lateral.
- **Acerto:** mísseis raio 0,20, colisão varrida; explosão ao tocar obstáculo/alvo ou destino, esfera raio 1,8 m; 2 × 80 máximo por alvo, só dano de explosão (contato não soma). Linha de visão do centro protege atrás de parede; empurrão 1 m por explosão, sem stun. Energia 75; recarga 10 s.
- **Corpo/visual/som:** torso abre e braços protegem a cabeça do recuo; Blender indispensável: dois pods 0,55 × 0,35 × 0,40 m nos flancos; mísseis 0,6 × 0,18 m. Metal grafite/cobre, chama pequena laranja, dois círculos de destino de 1,8 m; sem canhão invisível. Clique mecânico, dois lançamentos e impactos separados, tremor M por impacto com teto de uma aplicação a cada 0,2 s.
- **Tática/defesa:** bombardear posição marcada por cima de cobertura baixa, sem homing. Teto alto insuficiente intercepta a parábola; sair dos dois círculos evita. Não dar auto-dano acidental do gag canônico.
- **Aceite:** alvo entre os dois centros recebe no máximo 160; alvo atingido diretamente por míssil não recebe dano extra. Teto intercepta e muda ponto da explosão no servidor, reproduzido nos peers.

### V — Sparking Queen → HUD: Queen Cintilante

- **Origem/referência:** M+C, adaptação por Queen do Sparking de Ichiji com raios pelos olhos. A para postura de mira com salvas discretas; sem concluir que são raios biológicos.
- **Entrada/fases:** toque liga postura por até 2,4 s depois de P 0,35 s; outros dois toques V podem emitir salvas, respeitando mínimo 0,45 s. Primeira salva em t=0,35; máximo 3 salvas totais. Cada emissão trava a direção por 0,12 s. R 0,50 s após terceira ou timeout. Andar a 40% da velocidade; nenhuma outra técnica durante postura.
- **Acerto:** dois raios de olhos paralelos, separados 0,12 m, raio 0,08, alcance 22 m, duração 0,08 s; cada um causa 30 por salva (até 180 total). Para na primeira parede ou inimigo. Sem dano entre salvas. Energia 90 por postura; recarga 13 s; sem reembolso por salvas não usadas.
- **Corpo/visual/som:** cabeça acompanha alvo entre salvas; piscar mecânico visível antecede cada uma, sem mover boca. Blender indispensável: duas lentes de 0,08 m em suporte facial, sem alterar aparência permanente. Raios rubros, clarão branco nas lentes, pontos de impacto pequenos; chão não recebe área. Carga em três notas e estampidos duplos; tremor L no primeiro hit de cada salva.
- **Tática/defesa:** mirar novamente entre tiros e manter pressão móvel; diferente de X contínuo e imóvel. Defensor aproveita 0,45 s entre salvas e cobertura. Não depende de acertar ponto fraco inexistente.
- **Aceite:** três toques válidos no alvo central geram seis hits de 30; segurar V sem novo toque dá só a primeira salva/60. Intervalo menor que 0,45 s é rejeitado sem gastar energia extra.

## 9. Ryu Ryu Pachycephalosaurus — ryu_ryu_pachycephalosaurus

Identidade: crânio, quadril e disputa de distância. Só Z/X/C. Headbutt é nome genérico M; Ulti-Mortar corresponde a Ul-Zugan; Ulti-Meteor corresponde a Ul-Meteor, anunciado enquanto Ulti segura Luffy e interrompido por Yamato. A finalização completa de C abaixo é **A**, não cena confirmada nem chuva de meteoros. [Fonte: Pachycephalosaurus, técnicas](https://onepiece.fandom.com/wiki/Ryu_Ryu_no_Mi%2C_Model%3A_Pachycephalosaurus).

### Z — Headbutt → HUD: Cabeçada

- **Origem/referência:** M; C na especialidade corporal de Ulti; A como cabeçada rápida estacionária. Não é um novo ataque nomeado atribuído ao anime.
- **Entrada/fases:** toque; P 0,16 / A 0,10 / R 0,26 s. Pé da frente apoia, sem avanço automático.
- **Acerto:** esfera varrida do crânio, raio 0,35 m, trajeto de 0,55 m à frente da cabeça; alcance total a partir do corpo até 1,25 m. Primeiro alvo, 1 × 80, empurra 0,5 m. Energia 20; recarga 2 s.
- **Corpo/visual/som:** cabeça recua junto ao peito e testa avança; pescoço não vira borracha. Blender indispensável: calota craniana 0,55 × 0,45 × 0,4 m, osso claro/ameixa, chifres laterais sem hitbox própria. Pequeno arco branco na testa, nada no chão. Som de baque ósseo abafado, tremor L.
- **Tática/defesa:** interromper espaço muito próximo sem dar stun garantido; recuar impede. Recuperação pode ser punida por arma mais longa.
- **Aceite:** alvo a 0,9 m toma 80 uma vez; a 2 m zero; posição do usuário fica inalterada.

### X — Ulti-Mortar → HUD: Morteiro da Ulti

- **Origem/referência:** M+C, Ul-Zugan; cabeçada de forte propulsão, não disparo de canhão. A para corrida curta com compromisso de direção.
- **Entrada/fases:** segurar 0,25–0,75 s; A 0,25 s avança de 2 a 5 m conforme carga; R 0,55 s. Direção trava ao soltar; dano não escala com carga, só distância. Toque usa mínimo.
- **Acerto:** cápsula craniana raio 0,45 m; primeiro alvo/parede encerra avanço. 1 × 150; empurra 2 m. Sem onda radial nem fragmentos ofensivos. Energia 50; recarga 6 s.
- **Corpo/visual/som:** pés comprimem postura de partida, cabeça fixa alinhada ao tronco; calota de Z e ombreiras escamosas parciais 0,4 m. Poeira estreita de apoio e impacto circular pequeno **no contato**, não área de dano. Osso/ameixa com dois filetes negros; estalo de arranque e colisão grave, tremor M.
- **Tática/defesa:** fechar distância e deslocar alvo, mas só em linha reta; esquiva lateral e parede punem erro. Não precisa de guarda inimiga para ter utilidade.
- **Aceite:** carga máxima percorre 5 m livre; alvo a 3 m interrompe caminho e toma 150; segundo atrás recebe zero. Carga mínima não alcança alvo a 4 m.

### C — Ulti-Meteor → HUD: Meteoro da Ulti

- **Origem/referência:** M+C no agarrão/preparo de Ulti; A na resolução em uma cabeçada pesada. Opto por um impacto, sem inventar como fato uma rajada que a cena interrompida não demonstra.
- **Entrada/fases:** toque exige inimigo a até 1,6 m, cone 50°, linha livre. P 0,25 s para tentar segurar; A 0,65 s de puxada de cabeça para trás e golpe, contato em t=0,90; R 0,70. Se o alvo sair antes de t=0,25, erra. Usuário não anda durante captura.
- **Acerto:** um alvo comum validado fica preso até o contato, máximo 0,65 s, sem deslocar através do cenário. Cabeçada única 230 bruto, empurra 2 m e solta. Chefes/imunes não são presos: a cápsula frontal de 1,6 m/raio 0,45 no contato ainda pode acertar 230 se permanecerem no alcance. Energia 85; recarga 12 s.
- **Corpo/visual/som:** ambas as mãos seguram ombros/braços; crânio parcial aumenta para 0,8 m, pescoço curto 0,5 m contrai, testa encontra alvo. Blender indispensável: crânio grande e duas mãos escamosas 0,3 m, sem corpo Zoan completo. Sombra curta no chão, faísca óssea e anel de pressão **atrás do alvo** sem dano; baque forte, tremor F.
- **Tática/defesa:** capturar erro de proximidade; alvo evita entrando fora do cone antes da captura; aliado pode interromper o usuário durante os 0,65 s. Não permite nova captura durante imunidade comum de 2 s.
- **Aceite:** alvo comum permanece preso no máximo 0,65 s e recebe um hit de 230; matar/interromper usuário em t=0,5 solta imediatamente e cancela dano futuro. Chefe continua livre e pode sair, tomando zero se já fora da cápsula no contato.

## 10. Ryu Ryu Pteranodon — ryu_ryu_pteranodon

Identidade: asa como arma e plataforma aérea breve. Z/X apenas. Imperial Archer é **Tankyūdon**, voo baixo seguido de varrida de asa; **não** é Tempuraudon, o bico esticado. Imperial Slings And Arrows é **Barizōdon**, salvas pelas asas. Referência: King contra Zoro. Não conceder fogo/invulnerabilidade racial lunarian como passiva da fruta. [Fonte: Pteranodon, técnicas](https://onepiece.fandom.com/wiki/Ryu_Ryu_no_Mi%2C_Model%3A_Pteranodon).

### Z — Imperial Archer → HUD: Arqueiro Imperial

- **Origem/referência:** M+C, Tankyūdon. Tradução do mod é válida, mas “arqueiro” não implica arco, flecha ou bico disparado. A na sustentação parcial.
- **Entrada/fases:** toque; P 0,30 s abre asas e eleva 0,6 m; A voo baixo 0,35 s até 7 m, seguido de varrida de asa 0,15 s; R 0,50 s aterrissando. Direção fixa ao iniciar voo. Se encontra inimigo, encerra aproximação a 1,5 m e varre; parede encerra sem atravessar.
- **Acerto:** somente a varrida final fere, não o trajeto do corpo. Arco de 120°, raio 2,6 m, espessura 0,30; 1 × 170 por alvo, até 3 alvos; empurra até 3 m na direção final da asa. Energia 60; recarga 7 s.
- **Corpo/visual/som:** peito inclina à frente, asas assimétricas, uma sustenta e outra fecha como lâmina; pés recolhem e voltam a apoiar. Blender indispensável: duas asas **membranosas**, envergadura 4,8 m e corda 0,9 m; braço-asa com dobra de cotovelo real. Grafite/ferrugem e bordo marfim, rastro único na asa ativa, poeira estreita sob voo baixo; sem penas soltas. Batida de membrana e golpe de vento grave, tremor M.
- **Tática/defesa:** aproximar e varrer, distinto de dano automático em toda investida. Alvo que esquiva no momento da asa evita; atacar o usuário durante aproximação é possível. Sem voo permanente ou travessia de abismos por repetição.
- **Aceite:** alvo atravessado lateralmente no percurso mas fora do arco final recebe zero; três alvos no arco recebem 170 cada. Caster nunca fica suspenso ao fim e parede interrompe avanço.

### X — Imperial Slings And Arrows → HUD: Flechas e Fundas Imperiais

- **Origem/referência:** M+C, Barizōdon: asas lançam cortes elípticos. A para cadência, deslocamento lateral e ausência de fogo racial.
- **Entrada/fases:** segurar; P 0,45 s sobe 1,8 m; A até 0,90 s, três batidas em t=0,45/0,75/1,05; cada batida emite dois cortes. R 0,40 s de pouso. Andar permite deriva lateral até 2 m/s, deslocamento total máximo 1,8 m; soltar termina emissão e pousa. Não renovar altura com recast no ar.
- **Acerto:** duas elipses por batida, cada uma 1,2 m de largura × 0,3 de altura/profundidade, raio geométrico não esférico. Direções ±5° da mira amostrada por batida; velocidade 22 m/s, alcance 18 m; cada corte para no primeiro alvo/parede. 6 × 32 bruto máximo por alvo (192); sem stun nem homing. Energia 70; recarga 9 s.
- **Corpo/visual/som:** duas asas-lâmina alternam flexão e abertura, corpo tem suspensão curta, cabeça não cospe. Asas GLB de Z indispensáveis; elipses brancas abertas com bordas ferrugem. Chão mostra sombra do corpo, sem marcador explosivo; três batidas de membrana e seis silvos, tremor L só na primeira emissão.
- **Tática/defesa:** tiro aéreo em salvas com deriva, não clone de Gaicho (uma frente larga única) nem Tempest Kick (um chute). Defensor cruza espaços entre salvas ou entra sob a linha da mira; o pouso expõe.
- **Aceite:** segurar todo o ativo cria seis cortes em três pares espaçados por 0,30 s; soltar após primeira batida cria só dois. Sem dano ao pousar; interromper no ar restaura gravidade/controle e não deixa voo persistente.

## Matriz golpe × mecânica e auditoria de repetição

“Verbo” abaixo significa a operação dominante de gameplay, não apenas um sinônimo de atacar. A distinção precisa sobreviver sem cor, áudio ou VFX. Há fundamentos compartilhados (Rokushiki, projéteis e contatos), exigidos pelos nomes; não se promete eliminar toda geometria comum. Nenhum kit repete a sequência mecânica integral de outro, nem contém duas técnicas com a mesma combinação de entrada, compromisso e resolução.

| Fruta/tecla | Verbo dominante | Resolução que precisa existir | Dano bruto máximo/alvo | História sem bônus |
|---|---|---|---:|---:|
| Aro Z | Redirecionar | Um vetor, cotovelo escolhido antes do disparo | 100 | 50 |
| Aro X | Encadear | Dois golpes confirmados, deslocamento lateral e nova mira | 180 | 90 |
| Supa Z | Projetar | Corte vertical atravessa até três | 90 | 45 |
| Supa X | Patinar | Movimento sustentado curvável; só um contato por alvo | 105 | 52,5 |
| Supa C | Perfurar | Mãos juntas, cone curto e corte axial residual exclusivo | 150 | 75 |
| Supa V | Cruzar | Dois planos horizontais separados no tempo | 190 | 95 |
| Batto Z | Picar | Indicador estacionário curto e rápido | 60 | 30 |
| Batto X | Chicotear | Chute suspenso produz crescente horizontal | 90 | 45 |
| Batto C | Cadenciar | Até três disparos pontuais mediante novos toques | 108 | 54 |
| Batto V | Evadir | Janela reativa consome uma ameaça direta, zero dano | 0 | 0 |
| Batto B | Adormecer | Mordida em alvo único, dano posterior acorda | 70 | 35 |
| Imu Z | Estender | Apêndice ligado ao corpo, alcance carregado, retração inofensiva | 220 | 110 |
| Leopard Z | Marcar | Perfuração breve com ferida em dois tempos posteriores | 86 | 43 |
| Leopard X | Erguer | Chute vertical e lançamento baixo | 100 | 50 |
| Leopard C | Ceifar | Frente em ave produzida pelas garras | 160 | 80 |
| Leopard V | Carregar | Estocada estacionária de mão inteira, potência variável | 180 | 90 |
| Leopard B | Descarregar | Dois punhos, um único impacto curto de pressão | 260 | 130 |
| Saber Z | Recuar | Perfuração que termina em retirada corporal vulnerável | 80 | 40 |
| Saber X | Metralhar | Seis perfurações alternadas enquanto mantém a tecla | 144 | 72 |
| Saber C | Morder à distância | Projétil de maxilar com acerto único composto | 130 | 65 |
| Saber V | Saltar sobre | Bote de presas endurecidas, interrompido no primeiro contato | 190 | 95 |
| Seiryu Z | Rebater | Arco do kanabo junto a avanço curto | 155 | 77,5 |
| Seiryu X | Arremessar pressão | Cápsula de onda emitida pelo kanabo | 135 | 67,5 |
| Seiryu C | Dispersar | Cinco lâminas em leque, teto de três por alvo | 165 | 82,5 |
| Seiryu V | Exalar | Canalização com giro lento e até seis tiques | 210 | 105 |
| Seiryu B | Esmagar | Salto e kanabo vertical, contato/onda exclusivos | 240 | 120 |
| Seiryu N | Varrer corredor | Carga muda largura de uma frente de pressão | 280 | 140 |
| Braquio Z | Mergulhar | Queda de cabeça/pescoço com alvo de chão fixado cedo | 230 | 115 |
| Braquio X | Detonar | Laser bucal único e explosão terminal exclusiva | 150 | 75 |
| Braquio C | Bombardear | Dois mísseis em arcos para dois pontos fixos | 160 | 80 |
| Braquio V | Mirar salvas | Postura móvel, três pares de raios oculares confirmados | 180 | 90 |
| Pachy Z | Cabecear | Contato craniano parado, sem avanço | 80 | 40 |
| Pachy X | Impulsionar | Carga define distância da cabeçada em linha reta | 150 | 75 |
| Pachy C | Agarrar | Captura curta seguida de cabeçada, interrompível | 230 | 115 |
| Ptera Z | Golpear com asa | Aproximação não fere; varrida terminal fere | 170 | 85 |
| Ptera X | Planar e fustigar | Deriva aérea curta com três pares de cortes | 192 | 96 |

Os nomes Shigan/Rankyaku permanecem reconhecíveis sem virar o mesmo kit: Batto usa precisão, suspensão breve e evasão; Leopard aplica ferida, elevação e pressão de contato; Saber usa retirada, rajada e maxilar. O fato de dois ataques perfurarem não basta para diferenciá-los: validar as entradas, pausas, deslocamentos e acertos tardios desta matriz. Se a implementação acabar apenas mudando parâmetros do mesmo cast, o aceite de variedade falha.

**Leitura do balanceamento:** máximos da tabela não são DPS, nem combos garantidos. Comuns de 250 HP sobrevivem a qualquer golpe isolado nas condições-base, mas bônus/progressão podem mudar isso. Não aplicar multiplicador especial às frutas de kit pequeno para compensar quantidade de slots. Exemplos de orçamento: Aro Z+X = 115 energia e 140 HP teóricos; Supa kit = 240 energia e 267,5 HP; Leopard kit = 300 energia e 393 HP; Seiryu seis golpes = 525 energia e 592,5 HP, com longas exposições e recargas. São tetos aritméticos de um alvo estacionário, não resultados de teste. Quando houver resistência/defesa/nível, recalcular com o caminho real da História. Preservar frações conforme contrato real do dano; não arredondar cada efeito antes de somar inadvertidamente.

## Ordem de implementação e sistemas compartilhados

Os lotes enviados pela ponte foram lotes de **redação**, não ordem obrigatória de código. A ordem recomendada abaixo parte de menos infraestrutura nova e termina nos estados que exigem mais integração. Não alterar Yami/Suna/Magu/Moku nem regrar globalmente as outras frutas por causa deste plano.

| Lote de implementação | Entrega | Infraestrutura nova/reutilizável | Porta de saída |
|---|---|---|---|
| 0 — contrato | Eventos de cast, teclas variáveis, dano por etapa | Validar energia/recarga no servidor; idempotência; fases com cancelamento; lista explícita de teclas; ampliar slots B/N; geometrias varridas e filtro de parede | Um cast duplicado produz um custo e um conjunto de hits; teclas ausentes rejeitam; ×0,5 uma vez |
| 1 — contatos e lâminas | Supa Z/C/V, Leopard Z/X/C/V/B, Saber Z/X/C | Compartilhar consultas de contato, planos/arcos/cápsulas, deduplicação por etapa, ferida curta, entrada repetida; modelos de mãos/lâminas | Aceites específicos de alcance, planos, tempos e limites por alvo |
| 2 — corpo e cargas | Supa X, Saber V, Pachy Z/X, Imu Z, Aro Z/X | Movimento corporal varrido com apoio, limite de curva, amostras de carga/mira, trilha com um cotovelo, retração visual e combo confirmado | Parar em parede, não renovar hits por frame, liberar movimento ao cancelar |
| 3 — armamento e emissão | Seiryu Z/X/C/V/N; Braquio X/C/V | Feixe em tiques; frente larga; disparo explosivo com dano exclusivo; trajetória parabólica; postura com salvas; limites de mira e total por cast | Cobertura por segmento, tetos de dano, custo único, mesma geometria em peers |
| 4 — voo curto e queda | Seiryu B; Braquio Z; Ptera Z/X | Validar chão/teto, fixar destino, voo de duração finita, aterrissagem, contato vs onda exclusiva, origem de projéteis em asas/boca | Cancelamentos no ar não deixam voo, pose ou gravidade presos |
| 5 — reação e captura | Batto Z/X/C/V/B; Pachy C | Janela defensiva de um contato; destino lateral livre; sono que acorda com dano; captura interrompível; imunidade compartilhada e grupos de chefes | Sem lock infinito, sem controle em chefe, soltar no fim/morte/remoção |
| 6 — integração final | Todos os kits no Modo História | HUD e teclado/toque B/N; servidor/cliente; save/troca/respawn; revisão visual e áudio no caminho real | Checklist abaixo concluído com evidências separadas |

Não criar um enum que apenas renomeie os quatro tipos antigos. Compor primitivas reutilizáveis (trajetória, hitbox, fase, movimento, estado) em sequências próprias por técnica. Estado vivo pertence ao caster/instância de cast, não ao catálogo global de frutas. HUD lê o estado autoritativo; animação não decide acerto. As regras antigas podem permanecer para frutas fora deste escopo, sem fallback para teclas removidas destas dez.

### Contrato de rede e colisão a implementar

1. Comando do cliente contém técnica, sequência de entrada, direção e ponto pretendido. Servidor valida monotonicidade, energia, cooldown, janela de continuação, distância/ângulo e espaço livre. Não aceitar alvo/resultado de dano como verdade enviada pelo cliente.
2. Evento aceito contém cast_id, caster_id, fruit_id, técnica, instante do servidor, semente, origem e parâmetros resolvidos. Atualizações necessárias de mira, pontos, colisão e término também vêm do servidor. **Semente sozinha não reproduz mira móvel, bloqueio por parede ou movimento real do alvo**; replicar os pontos-chave/contatos autoritativos.
3. Interpolação visual usa relógio do cast; o cliente atrasado não reexecuta dano nem cobra energia. Ataques já emitidos têm TTL explícito; eventos duplicados são descartados por id/etapa. Dono que reconecta não recupera postura ativa antiga do save.
4. Hitboxes usam consultas varridas entre posições, inclusive em disparos rápidos. Para figuras largas, cobertura deve ser testada no trecho correspondente, não só num raycast central. Na dúvida, bloquear o contato, não atravessar paredes por decoração.
5. Modelos GLB nunca são necessários para a simulação headless: sockets/pontos de origem têm equivalentes de dados no servidor. Troca de rig não altera alcance sem mudança explícita das regras.
6. Todas as propostas usam terreno intacto para o dano. Fendas, marcas, faíscas e blocos lançados são cosméticos; destruição real fica opcional e sujeita às regras existentes do mapa. Não adicionar custo de sincronizar mineração/destruição só para ornamentação.

### Validação exigida ao implementador

- **Cobertura de catálogo:** 10 ids e 36 golpes: 2/4/5/1/5/4/6/4/3/2 na ordem deste documento. Nomes originais preservados como metadado; HUD usa a tradução escolhida. B em Batto/Leopard/Seiryu, N em Seiryu. C/V ausentes em Aro/Ptera, X/C/V ausentes em Imu, V ausente em Pachy. Entrada ausente não consome nada.
- **Sem tela:** executar cada aceite em fixture com alvos de cápsula conhecida, tick fixo e sem defesa/bônus; logar cast_id, etapa, instante, dano bruto/final, energia e estado. Testar geometria em centro, borda ±0,1 m, trás e parede; usar cápsulas de raio 0,30 m e altura 1,8 m, exceto testes de alvo largo explicitados. Para testes de planos, declarar altura inicial dos alvos. Checar que o visual desligado não altera resultados.
- **Integração real:** repetir dano na História com bônus zero e com uma progressão conhecida, incluindo fruta equipada, teclas B/N, HUD, morte/respawn, troca de fruta, save/load e passagem de cena. Não salvar capturas, sono ou voo como estado permanente. Confirmar mineração e movimento após cancelamento.
- **Rede:** servidor e cliente remoto, alvo visto por ambos; duplicar comandos, atraso/salto de atualização, desconexão durante captura e saída de cena durante feixe. Exigir uma cobrança e mesmo dano/estado final; medir atraso visual, sem alegar sincronia só porque a semente coincide.
- **Visual:** capturar preparo, contato e recuperação na câmera real, frente e perfil. Verificar apoio de pés, joelhos, origem boca/mão/asa, transformação parcial e limite da hitbox. Aro precisa parecer seta-vetor; Ptera precisa de membrana, não penas; Supa precisa de lâmina corporal; cabeçadas precisam tocar pela testa. Revisão artística separada da aprovação headless.
- **Áudio e legibilidade:** ouvir três golpes simultâneos e um kit inteiro; contato deve permanecer audível sem clipar e sem tremor contínuo. Não dar a todos o mesmo som de explosão. VFX deve permitir ver alvo, próxima entrada e saída da área.
- **Balanceamento:** medir dano, gasto e tempo de uma sequência realmente executável contra comum e chefe, com equipamento/fruta corretos. Registrar mobilidade e controles além do dano. Ajustar números se houver sequência garantida excessiva; não corrigir identidade canônica transformando tudo novamente em área.
- **Performance:** medir pior quadro/renderizador/hardware em cenário real com múltiplos peers e emissores, informando baseline e mudança. Não declarar “leve”, “melhor” ou “sem regressão” sem medição. Headless não prova qualidade visual nem custo de GPU.

## Checkpoint e estado de entrega

Plano textual completo das dez frutas, com 36 fichas, matriz e lotes. As regras do briefing substituem as instruções antigas de quatro tipos; atualização recebida #599 incorporada (NPC sem guarda/aparo, chefes por grupo, tremor local sem hit-stop global). Apenas este arquivo foi escrito por Codex nesta tarefa. O relato do Claude de que iniciou implementação não comprova integração ou aprovação visual.

Pesquisa serviu para corrigir nomes e gestos; números são propostas. Não foram executados testes de gameplay, rede, capturas ou medições de performance nesta tarefa de planejamento. Próximo passo do Claude: conferir o diff das seções recebidas, implementar em lotes e registrar resultados dos aceites no fluxo real. Dúvidas editoriais de tradução não bloqueiam as técnicas já definidas; eventual resposta direta do dono prevalece sobre estas escolhas reversíveis.

**Validação documental executada:** comparação programática com `tecnicas_do_mod.json`: 10 ids, 36 pares nome/tecla, todos correspondentes; 36 fichas com origem, defesa e aceite. Conferência de custo/recarga por ficha e de 36 linhas na matriz. Essa verificação valida cobertura do plano, não comportamento do jogo.
