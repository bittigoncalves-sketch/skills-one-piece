# Golpes próprios dos chefes (22/12/2026)

Dados em `src/historia/east_blue/golpes_de_chefe.gd` (`GolpesDeChefe.TABELA`), executor em `executor_de_golpes_de_chefe.gd`,
efeito voxel em `efeito_de_golpe.gd`. Teste: `tools/dev_tests/test_golpes_de_chefes.gd`.

## Regras
- Aviso vermelho (disco, cone, faixa ou anel) com a mesma geometria do dano; nunca menos de 0,6 s. No co-op o aviso é difundido.
- Dano em vida do jogador (base 100), soma dos contatos: chefe 25–35; o mesmo personagem sem a marca de chefe, 8–12.
- O combo básico (soco, soco, chute) continua: entre dois golpes há 2,0–3,6 s de respiro, e ele também vale quando nenhum golpe alcança.
- Paralisia: chefe pausa (relógio, aviso, projétil e animação); sem chefia o golpe é cancelado. Preso, congelado, interrompido, caído ou morto: cancela.
- O nome do golpe aparece sobre o chefe.

## Cânone e adaptações
Conferência de 23/12/2026: uma ou duas páginas ABERTAS por chefe (lista em "Páginas abertas"), lidas pelo WebFetch, que devolve a leitura feita
por um modelo, não o texto bruto. São sites de fãs, não a obra. Total: 176 CONFERIDO, 2 RESUMO, 59 ADAPTAÇÃO = 237 golpes em 85 chaves.
Nos 32 raros da 6ª rodada (Foxy em diante) as páginas foram baixadas e lidas em texto bruto, sem o WebFetch.
- **CONFERIDO**: li na página aberta o golpe nomeado, ou a arma sendo usada daquele jeito. A nota diz o que ainda é do jogo.
- **RESUMO**: só resumo de busca; nenhuma página aberta confirma.
- **ADAPTAÇÃO**: criado para o jogo. Se a página confirma só a posse da arma, a nota diz, e a marca continua ADAPTAÇÃO.
- Em TODAS as linhas, forma da área, alcance, tempos e dano são do jogo.

| Chefe | Golpe | Forma | Aviso | Dano | Origem |
|---|---|---|---|---|---|
| Higuma | Sabre do Bandido | cone | 0,7 s | 26 | ADAPTAÇÃO: a página só diz que a arma é uma espada |
| Higuma | Tiro de Pistola | faixa | 0,9 s | 25 | ADAPTAÇÃO: a página não cita pistola |
| Alvida | Maça de Ferro | disco | 0,9 s | 32 | CONFERIDO: "Iron Mace", bate com a maça; o disco é do jogo |
| Alvida | Giro da Maça | disco | 0,8 s | 27 | ADAPTAÇÃO: o giro não está na página |
| Alvida (Loguetown) | Sube Sube: Deslize | faixa + investida | 0,8 s | 27 | ADAPTAÇÃO: a página dá "Sube Sube Spur", descida de rampa para se deslocar, não ataque |
| Alvida (Loguetown) | Sube Sube: Maça | disco | 0,9 s | 31 | ADAPTAÇÃO |
| Helmeppo | Pistola do Filhinho | faixa | 1,0 s | 25 | ADAPTAÇÃO: a página não cita pistola |
| Helmeppo | Coronhada de Pânico | cone | 0,7 s | 25 | ADAPTAÇÃO |
| Morgan | Mão de Machado: Ceifa | cone | 1,0 s | 32 | ADAPTAÇÃO: o machado no lugar da mão direita está na página; nenhum golpe nomeado |
| Morgan | Machado Rachador | faixa | 1,1 s | 35 | ADAPTAÇÃO: idem |
| Morgan | Execução do Capitão | disco | 1,0 s | 33 | ADAPTAÇÃO: idem |
| Mohji | Ordem: Bote do Leão | disco | 1,0 s | 27 | CONFERIDO: ele manda o Richie atacar o Luffy; o bote em disco é do jogo |
| Mohji | Chicote do Domador | cone | 0,7 s | 25 | ADAPTAÇÃO: o chicote está na página; o golpe de lá é o "Special Sideshow" (laça e gira) |
| Richie | Patada | cone | 0,7 s | 26 | CONFERIDO: patada que joga o Luffy através de uma casa |
| Richie | Mordida | disco | 0,7 s | 30 | CONFERIDO: mandíbula que quebra a jaula |
| Richie | Bote | faixa + investida | 0,8 s | 30 | ADAPTAÇÃO |
| Cabaji | Monociclo: Investida | faixa + investida | 0,8 s | 28 | ADAPTAÇÃO: o monociclo está na página; a investida não |
| Cabaji | Sōtennenshoku Carnival | disco | 0,7 s | 30 | CONFERIDO: espada em "8", corta tudo em volta; na obra o corte tem as cores do arco-íris |
| Cabaji | Kaji Oyaji | cone | 0,9 s | 29 | CONFERIDO: baixa o lenço e sopra fogo de perto |
| Cabaji | Kamikaze Hyakkoma Gekijō | disco | 0,9 s | 26 | CONFERIDO: arremessa muitos piões |
| Buggy | Bara Bara Hō | faixa | 0,8 s | 28 | CONFERIDO: dispara a mão com facas |
| Buggy | Bara Bara Festival | disco | 1,0 s | 32 | CONFERIDO: separa o corpo inteiro e lança as partes |
| Buggy | Buggy Ball | disco | 1,3 s | 35 | CONFERIDO: segunda página; na obra sai de um canhão |
| Buggy | Bara Bara Kick | faixa | 0,7 s | 26 | CONFERIDO: solta a metade de baixo, que chuta |
| Sham | Neko-Yanagi Daikōshin | cone | 0,6 s | 27 | CONFERIDO: na obra é em dupla com o Buchi; aqui só o Sham |
| Sham | Salto do Gato Ladrão | disco | 0,8 s | 29 | ADAPTAÇÃO |
| Buchi | Cat the Funjatta | disco | 1,1 s | 34 | CONFERIDO: salta e cai com um pé sobre o alvo |
| Buchi | Garras Nyaban | cone | 0,7 s | 26 | ADAPTAÇÃO: só as garras estão na página |
| Jango | Chakram | faixa | 0,8 s | 27 | RESUMO: a página aberta só usa as lâminas em anel para hipnotizar; o arremesso vem de resumo de busca (22/12) |
| Jango | Um, Dois, Jango! | cone + prende 1,2 s | 1,5 s | 25 | CONFERIDO: balança a lâmina e hipnotiza; "ficar preso" é a tradução do transe |
| Kuro | Neko no Te: Garras Cruzadas | cone | 0,7 s | 29 | CONFERIDO: segunda página: luvas 猫の手, uma varrida abre vários cortes; "Garras Cruzadas" é do jogo |
| Kuro | Nukiashi | disco | 0,8 s | 31 | CONFERIDO: passos tão rápidos que parece teleporte; o corte ao chegar é do jogo |
| Kuro | Shakushi | disco | 1,4 s | 35 | CONFERIDO: balança o corpo, some e corta tudo ao acaso |
| Gin | Tonfas de Ferro | cone | 0,7 s | 30 | CONFERIDO: tonfas com bolas de ferro |
| Gin | Golpe do Homem-Demônio | faixa + investida | 0,9 s | 33 | ADAPTAÇÃO: "Man-Demon Tactics" na página é o estilo, não um golpe; a investida é do jogo |
| Krieg | Balas da Armadura | cone | 1,0 s | 29 | CONFERIDO: "Dangan": dez canos na armadura e pistolas |
| Krieg | Manto de Espinhos | disco | 0,8 s | 28 | CONFERIDO: "Kenzan Manto"; na obra é defesa, ferir em volta é do jogo |
| Krieg | Gás Venenoso MH5 | disco | 1,4 s | 33 | CONFERIDO: projétil que vira nuvem de gás |
| Krieg | Daisensō | disco | 1,2 s | 35 | CONFERIDO: lança que explode no impacto |
| Pearl | Pearl Present | faixa + investida | 0,9 s | 29 | CONFERIDO: soco com o escudo de mão; a investida é do jogo |
| Pearl | Fire Pearl Daitokuten | anel | 1,2 s | 32 | CONFERIDO: lança pérolas em chamas; o anel é do jogo |
| Hatchan | Takoashi Kiken | faixa + investida | 0,9 s | 33 | CONFERIDO: investe cortando com as seis espadas |
| Hatchan | Rokuto no Waltz | disco | 0,8 s | 29 | CONFERIDO: gira as espadas e corta quem encosta |
| Chu | Mizudeppō | faixa | 0,8 s | 27 | CONFERIDO: jato de água pela boca |
| Chu | Hyappatsu Mizudeppō | cone | 1,1 s | 33 | CONFERIDO: rajada pela boca, como metralhadora |
| Kuroobi | Hyakumaigawara Seiken | faixa | 1,0 s | 35 | CONFERIDO: soco de caratê que quebraria 100 telhas |
| Kuroobi | Jōdan Bakushō | cone | 0,7 s | 26 | CONFERIDO: golpe de palma no rosto |
| Arlong | Shark on Darts | faixa + investida | 1,1 s | 34 | CONFERIDO: lança-se como torpedo, de nariz |
| Arlong | Kiribachi | cone | 1,0 s | 35 | CONFERIDO: segunda página: arma brandida com força bruta; o cone é do jogo |
| Arlong | Tooth Gum | disco | 0,7 s | 30 | CONFERIDO: arranca as dentaduras e morde com elas nas mãos, como castanholas |
| Arlong | Shark on Tooth | faixa + investida | 0,9 s | 29 | CONFERIDO: investe de boca aberta, girando |
| Smoker | White Blow | faixa | 0,8 s | 29 | CONFERIDO: soco de fumaça à distância |
| Smoker | White Out | disco | 1,1 s | 30 | CONFERIDO: fumaça que engolfa e prende até vários alvos; aqui só fere, não prende |
| Smoker | Jutte de Kairōseki | cone | 0,7 s | 32 | CONFERIDO: segunda página: só a ponta é de kairōseki; primeira: estoca com ela |
| Mr. 9 | Tacos de Metal | cone | 0,7 s | 27 | CONFERIDO: dois tacos de ferro; o cone é do jogo |
| Mr. 9 | Nekketsu Nine Konjō Bat | disco | 0,9 s | 30 | CONFERIDO: sequência de mortais até o alvo e pancada dos tacos; aqui um salto só |
| Mr. 5 | Nose Fancy Cannon | disco | 1,0 s | 31 | CONFERIDO: meleca que explode ao tocar |
| Mr. 5 | Kick Bomb | cone | 0,8 s | 33 | CONFERIDO: chute que explode no contato |
| Mr. 5 | Breeze Breath Bomb | faixa | 0,9 s | 27 | CONFERIDO: sopro no tambor do revólver, balas invisíveis explosivas |
| Dorry | Espada do Gigante | cone | 1,4 s | 34 | ADAPTAÇÃO: a espada (Terry Sword) está na página; o golpe não |
| Dorry | Hakoku | faixa | 1,5 s | 35 | CONFERIDO: aura azul do Dorry; na obra é em dupla |
| Brogy | Machado do Gigante | disco | 1,4 s | 34 | ADAPTAÇÃO: o machado está na página; o golpe não |
| Brogy | Hakoku | faixa | 1,5 s | 35 | CONFERIDO: aura vermelha do Brogy; na obra é em dupla |
| Mr. 3 | Candle Lock | disco + prende 1,0 s | 1,0 s | 26 | CONFERIDO: algema de cera que imobiliza |
| Mr. 3 | Tokudai Service Candle Wall | faixa | 1,0 s | 29 | CONFERIDO: parede grande com espinhos, a versão que também ataca |
| Mr. 3 | Candle Champion | disco | 1,1 s | 34 | CONFERIDO: armadura com punhos de boxe; o disco é do jogo |
| Wapol | Baku Baku: Dentada | disco | 0,8 s | 32 | ADAPTAÇÃO: a página tem a tentativa de engolir de uma vez no "Yukigeshou", sem golpe com este nome |
| Wapol | Bero Cannon | faixa | 1,2 s | 33 | CONFERIDO: abre a boca e a língua vira canhão; na obra é surpresa de perto, o alcance é do jogo |
| Mr. 1 | Spiral Hollow | cone | 0,7 s | 30 | CONFERIDO: lâminas girando nos antebraços |
| Mr. 1 | Sparkling Daisy | cone | 0,9 s | 32 | CONFERIDO: mãos juntas pelos pulsos e estocada |
| Mr. 1 | Atomic Spurt | faixa + investida | 1,0 s | 34 | CONFERIDO: lâminas nos pés, como patins, e corte |
| Bon Clay | Ano Natsu no Hi no Memoir | disco | 0,8 s | 28 | CONFERIDO: gira e chuta como chicote |
| Bon Clay | Bombardier | faixa + investida | 0,9 s | 34 | CONFERIDO: rajada de chutes e um chute final saltando; aqui só o final |
| Crocodile | Desert Spada | faixa | 1,0 s | 32 | CONFERIDO: lâmina de areia da mão direita, corre pelo chão |
| Crocodile | Sables | disco | 1,3 s | 33 | CONFERIDO: tornado de areia |
| Crocodile | Gancho Envenenado | cone | 0,7 s | 35 | ADAPTAÇÃO: o gancho com veneno na mão esquerda está na página; nenhum golpe com ele |
| Bellamy | Spring Snipe | faixa + investida | 0,9 s | 33 | CONFERIDO: pernas viram mola e ele se lança |
| Bellamy | Spring Hopper | disco | 1,0 s | 30 | CONFERIDO: ricocheteia em vários objetos antes de bater; aqui um salto com dois contatos |
| Capitão da Guarda (Skypiea) | Drop Mountain | disco | 1,1 s | 34 | CONFERIDO: salta alto e cai esmagando |
| Capitão da Guarda (Skypiea) | Jūbai Axe: Axe Mountain | faixa + investida | 0,9 s | 32 | CONFERIDO: pano com dez Axe Dials, bate de corpo e corta |
| Capitão da Guarda (Skypiea) | Punch Mountain | cone | 0,8 s | 28 | CONFERIDO: soco com o peso do corpo |
| Chefe do Bando (Water 7) | Strong Right | faixa | 0,8 s | 28 | CONFERIDO: dispara o punho direito preso a uma corrente |
| Chefe do Bando (Water 7) | Fresh Fire | cone | 1,0 s | 30 | CONFERIDO: respira fundo e sopra fogo |
| Chefe do Bando (Water 7) | Coup de Vent | faixa | 1,4 s | 35 | CONFERIDO: une os braços e dispara ar comprimido |
| Chefe do Bando (Water 7) | Strong Hammer | disco | 0,8 s | 29 | CONFERIDO: soco com o punho de ferro |
| Capitão da Ponte (Enies Lobby) | Rankyaku | faixa | 0,9 s | 30 | CONFERIDO: chute que manda uma lâmina de ar |
| Capitão da Ponte (Enies Lobby) | Soru: Shigan | disco | 0,8 s | 29 | CONFERIDO: some da vista e fura com o dedo; na página são dois golpes, a junção é do jogo |
| Capitão da Ponte (Enies Lobby) | Rokuōgan | cone | 1,3 s | 35 | CONFERIDO: os dois punhos juntos, onda de impacto |
| Capitão do Cemitério (Thriller Bark) | Gavotte Bond Avant | faixa + investida | 0,8 s | 30 | CONFERIDO: investe para uma estocada |
| Capitão do Cemitério (Thriller Bark) | Hanauta Sanchō: Yahazu Giri | disco | 1,3 s | 35 | CONFERIDO: corte de saque rápido, um ou vários alvos; na obra fere três passos depois, aqui no contato |
| Capitão do Cemitério (Thriller Bark) | Polka Remise | cone | 0,8 s | 28 | CONFERIDO: várias estocadas |
| Capitão do Cemitério (Thriller Bark) | Aubade Coup Droit | cone | 1,1 s | 32 | CONFERIDO: golpe de espada com onda de choque |
| Capitão dos Caçadores (Sabaody) | Arpões do Escorpião | faixa | 0,9 s | 28 | CONFERIDO: arma de arpões que dispara quatro de uma vez, com veneno; nome do jogo, sem dano de veneno |
| Capitão dos Caçadores (Sabaody) | Rajada de Arpões | cone | 1,2 s | 33 | CONFERIDO: lançador que esvazia o pente numa salva; nome do jogo |
| Capitão dos Caçadores (Sabaody) | Chute de Duval | disco | 0,7 s | 27 | CONFERIDO: um chute que espalha três inimigos; nome do jogo |
| Capitã das Guardas (Amazon Lily) | Flecha de Haki | faixa | 0,8 s | 29 | CONFERIDO: arco-serpente, flechas com Haki; nome do jogo |
| Capitã das Guardas (Amazon Lily) | Saraivada das Kuja | disco | 1,2 s | 32 | CONFERIDO: ela comanda as kuja que flecham o Luffy; nome do jogo, as flechas saem todas dela |
| Capitã das Guardas (Amazon Lily) | Bote do Arco-Serpente | cone | 0,7 s | 26 | ADAPTAÇÃO: só a arma está na página |
| Capitão da Base (Marineford) | Genkotsu Meteo | faixa | 0,9 s | 31 | CONFERIDO: lança bala de canhão com a mão |
| Capitão da Base (Marineford) | Genkotsu Ryūseigun | disco | 1,3 s | 33 | CONFERIDO: uma bala atrás da outra (na obra, mil) |
| Capitão da Base (Marineford) | Galaxy Impact | disco | 1,4 s | 35 | CONFERIDO: soco com onda de choque |
| Shanks | Kamusari | cone | 1,4 s | 35 | CONFERIDO: corte horizontal carregado de Haki do Rei; o alcance é do jogo |
| Shanks | Corte do Gryphon | disco | 0,7 s | 27 | ADAPTAÇÃO: a página só confirma o sabre Gryphon |
| Shanks | Investida do Ruivo | faixa + investida | 0,8 s | 30 | ADAPTAÇÃO |
| Shanks | Haki do Rei | disco | 1,4 s | 25 | ADAPTAÇÃO: a página diz que ele tem o Haki do Rei, não como o usa; prende 0,8 s |
| Benn Beckman | Bala de Haki | faixa | 0,9 s | 30 | CONFERIDO: cobre as balas do fuzil com Haki; nome do jogo |
| Benn Beckman | Coronhada | cone | 0,7 s | 28 | CONFERIDO: fuzil usado como porrete contra os bandidos do Higuma; nome do jogo |
| Yasopp | Tiro Infalível | faixa | 1,0 s | 32 | CONFERIDO: dizem que nunca erra; nome do jogo |
| Yasopp | Bala Explosiva | disco | 1,2 s | 33 | CONFERIDO: mosquete de balas explosivas; nome do jogo |
| Lucky Roux | Jibun Boringu | faixa + investida | 0,9 s | 32 | CONFERIDO: vira bola e rola sobre os inimigos |
| Lucky Roux | Barrigada | disco | 0,8 s | 27 | ADAPTAÇÃO |
| Lime Juice | Bastão Elétrico | cone | 0,7 s | 28 | CONFERIDO: bastão com carga elétrica; nome do jogo |
| Lime Juice | Raio do Alto | disco + salto | 1,0 s | 32 | CONFERIDO: a página diz que o bastão é próprio para a luta aérea e que ele salta alto; nome do jogo |
| Hongo | Sabre do Médico | cone | 0,7 s | 26 | ADAPTAÇÃO: a página só confirma o sabre |
| Hongo | Incisão | faixa + investida | 0,8 s | 29 | ADAPTAÇÃO |
| Gab | Uivo Cortante | faixa | 0,9 s | 30 | CONFERIDO: o rugido solta lâminas de ar pela boca; nome do jogo |
| Gab | Uivo Paralisante | disco | 1,3 s | 25 | CONFERIDO: a página lista paralisia; prende 0,8 s; nome do jogo |
| Bonk Punch | Soco Carregado | cone | 1,4 s | 35 | CONFERIDO: acumula força e solta socos esmagadores; nome do jogo |
| Bonk Punch | Contragolpe | faixa + investida | 0,8 s | 27 | ADAPTAÇÃO: a página cita contragolpes; aqui é uma investida, não uma resposta |
| Monster | Arranhão do Macaco | cone | 0,6 s | 25 | ADAPTAÇÃO: a página não descreve golpe |
| Monster | Salto do Macaco | disco + salto | 0,9 s | 27 | ADAPTAÇÃO |
| Building Snake | Malabarismo de Duas Espadas | faixa | 0,9 s | 29 | CONFERIDO: "Juggling Two Sword Style", joga as lâminas no ar; o arremesso no alvo é do jogo |
| Building Snake | Pisão Acrobático | disco + salto | 0,8 s | 28 | CONFERIDO: chutes de pisão com acrobacia; nome do jogo |
| Mihawk | Kokutō Issen | faixa | 1,1 s | 34 | CONFERIDO: corte voador; o nome vem dos jogos, no mangá não tem nome |
| Mihawk | Kogatana Hitotsuki | faixa + investida | 0,7 s | 26 | CONFERIDO: estocada única com a faca pequena; a Yoru fica nas costas (o corpo não tem a faca) |
| Mihawk | Kokutō Arahoshi | disco + salto | 1,1 s | 33 | CONFERIDO: salta e desce de ponta (página de fã com o nome em inglês, "Black Blade Violent Star"); nome dos jogos |
| Mihawk | Kokutō Kogetsu | cone | 1,0 s | 32 | RESUMO: várias ondas de corte de perto a média distância; nome dos jogos, listado sem descrição na página da Yoru |
| Trafalgar Law | Room: Amputate | cone | 1,2 s | 32 | CONFERIDO: corta à distância pela Kikoku; na obra separa sem ferir, aqui fere |
| Trafalgar Law | Shambles | disco | 0,9 s | 28 | CONFERIDO: troca posições dentro do Room; o corte pelas costas é do jogo |
| Trafalgar Law | Injection Shot | faixa + investida | 0,8 s | 30 | CONFERIDO: corre com a espada à frente e crava |
| Trafalgar Law | Counter Shock | cone | 0,8 s | 33 | CONFERIDO: as duas mãos no peito, descarga elétrica |
| Ace | Hiken | faixa | 1,0 s | 34 | CONFERIDO: punho gigante de fogo |
| Ace | Hotarubi: Hidaruma | disco | 1,2 s | 31 | CONFERIDO: vaga-lumes de fogo cercam o alvo e explodem |
| Ace | Enjōmō | disco | 0,9 s | 29 | CONFERIDO: fogo em volta de si |
| Ace | Kyō Kaen | cone | 0,9 s | 28 | CONFERIDO: fogo do braço esquerdo em forma de muralha |
| Brook | Gavotte Bond Avant | faixa + investida | 0,8 s | 29 | CONFERIDO: avança para uma estocada |
| Brook | Hanauta Sanchō: Yahazu Giri | disco | 1,2 s | 34 | CONFERIDO: corte de saque rápido; na obra fere três passos depois, aqui no contato |
| Brook | Aubade Coup Droit | cone | 1,0 s | 30 | CONFERIDO: estocada com onda de choque |
| Fullbody | Punho de Ferro | cone | 0,7 s | 27 | CONFERIDO: boxe com soqueiras ("Ironfist"); o cone é do jogo |
| Fullbody | Direto do Tenente | faixa + investida | 0,9 s | 30 | ADAPTAÇÃO |
| Foxy | Noro Noro Beam | faixa + prende 0,8 s | 1,1 s | 25 | CONFERIDO: raio que deixa tudo lento por 30 s; aqui prende 0,8 s |
| Foxy | Kyūbi Rush | cone | 0,8 s | 29 | CONFERIDO: rajada de socos |
| Foxy | Megaton Kyūbi Rush | faixa + investida | 1,0 s | 33 | CONFERIDO: a mesma rajada, mais forte e rápida; na obra usa um acessório nos braços; a investida é do jogo |
| Perona | Negative Hollow | cone + prende 0,8 s | 1,3 s | 25 | CONFERIDO: fantasmas que tiram a vontade de lutar; aqui prende 0,8 s |
| Perona | Mini Hollow: Ghost Rap | disco | 1,0 s | 28 | CONFERIDO: estala os dedos e detona os fantasminhas em cadeia |
| Perona | Toku Hollow: Kamikaze Rap | anel | 1,4 s | 34 | CONFERIDO: cerca a vítima com fantasmas grandes e detona; o anel é do jogo |
| Jinbe | Uchimizu | faixa | 0,8 s | 27 | CONFERIDO: água lançada como tiro de fuzil |
| Jinbe | Karakusa-gawara Seiken | cone | 1,2 s | 33 | CONFERIDO: soco cuja onda de choque chega depois |
| Jinbe | Nanasenmaigawara Mawashigeri | disco | 0,8 s | 30 | CONFERIDO: chute giratório de costas |
| Jinbe | Samegawara Seiken | disco + salto | 1,0 s | 31 | CONFERIDO: golpe ao cair depois do salto; na obra mira o pescoço |
| Miss Goldenweek | Colors Trap: Nagomi no Midori | disco + prende 1,0 s | 1,4 s | 25 | CONFERIDO: símbolo verde que deixa a vítima calma demais para lutar; aqui prende 1 s. O dano é do jogo: na obra a tinta não fere |
| Miss Valentine | Ichiman Kilo Press | disco + salto | 1,2 s | 34 | CONFERIDO: flutua com a sombrinha e cai com dez toneladas |
| Miss Valentine | Ichiman Kilo Guillotine | faixa + investida | 0,8 s | 28 | CONFERIDO: cai com a perna esticada; aqui a queda virou avanço curto |
| Mr. 13 | Garras de Concha | cone | 0,7 s | 25 | ADAPTAÇÃO: a página dá as conchas com garras como arma dele; nome nosso |
| Mr. 13 | Bomba dos Unluckies | disco | 1,2 s | 31 | ADAPTAÇÃO: a página diz que os Unluckies largam bombas do alto; nome nosso |
| Killer | Kamaa Sonic | faixa + investida | 0,8 s | 31 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Killer | Jin Sonic | cone | 1,0 s | 30 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo (a outra página fala em lâminas que geram onda de som) |
| Killer | Zanshu Claw | disco | 0,8 s | 32 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Urouge | Inga Zarashi | cone | 1,4 s | 35 | CONFERIDO: o golpe do corpo inchado pelo dano recebido; aqui não depende do dano |
| Urouge | Queda do Pilar | faixa | 1,1 s | 32 | ADAPTAÇÃO: o pilar de metal é a arma dele na página; nome nosso |
| Urouge | Giro do Monge | disco | 0,9 s | 28 | ADAPTAÇÃO: idem |
| Kalgara | Lança de Shandora | faixa + investida | 0,8 s | 29 | ADAPTAÇÃO: a página dá a lança como arma; nome nosso |
| Kalgara | Bola de Ferro | disco | 1,1 s | 33 | ADAPTAÇÃO: a página dá a bola de ferro com corrente, que afunda navio num golpe; nome nosso |
| Kalgara | Varrida do Guerreiro | cone | 0,7 s | 26 | ADAPTAÇÃO: lança; nome nosso |
| Noland | Corte da Serpente | cone | 0,8 s | 30 | ADAPTAÇÃO: a página conta que ele decepou a serpente gigante; nome nosso |
| Noland | Avanço do Explorador | faixa + investida | 0,8 s | 28 | ADAPTAÇÃO: katana; nome nosso |
| Sentomaru | Ashigara Dokkoi | faixa | 1,0 s | 32 | CONFERIDO: palma de sumô com haki que empurra sem tocar |
| Sentomaru | Queda do Machado | disco | 1,0 s | 33 | ADAPTAÇÃO: o machado gigante está na página; nome nosso |
| Sentomaru | Ceifa do Machado | cone | 0,8 s | 28 | ADAPTAÇÃO: idem |
| Vergo | Oni Take | cone | 1,0 s | 33 | CONFERIDO: bambu coberto de haki |
| Vergo | Shigan | faixa | 0,7 s | 26 | CONFERIDO: dedo endurecido que fura como bala |
| Vergo | Soru | disco + costas | 0,9 s | 29 | CONFERIDO: passo rápido demais para os olhos; a pancada ao chegar é do jogo |
| Pacifista | Laser da Boca | faixa | 1,2 s | 33 | ADAPTAÇÃO: raio de luz pela boca está na página; nome nosso |
| Pacifista | Laser das Palmas | cone | 1,3 s | 32 | ADAPTAÇÃO: raio pelas palmas está na página; nome nosso |
| Pacifista | Pisão de Aço | disco | 1,1 s | 30 | ADAPTAÇÃO: só a força enorme está na página; nome nosso |
| Kumacy | Patada de Cratera | disco | 1,0 s | 33 | ADAPTAÇÃO: racha pedra e abre cratera com um golpe; nome nosso |
| Kumacy | Investida do Urso | faixa + investida | 0,9 s | 29 | ADAPTAÇÃO: a página diz que ele é rápido; nome nosso |
| Charlos | Tiro do Nobre Mundial | faixa | 1,2 s | 25 | ADAPTAÇÃO: atira no Hatchan no leilão; nome nosso |
| Aokiji | Ice Block: Partisan | faixa | 0,9 s | 30 | CONFERIDO: lança de gelo tirada da umidade do ar |
| Aokiji | Ice Ball | disco | 1,1 s | 32 | CONFERIDO: bola que fecha a vítima num bloco de gelo; aqui só fere |
| Aokiji | Ice Saber | cone | 0,8 s | 28 | CONFERIDO: espada de gelo |
| Aokiji | Ice Time | faixa + investida + prende 1,0 s | 1,4 s | 25 | CONFERIDO: congela por contato e deixa vivo; aqui prende 1 s |
| Kuzan | Ice Block: Pheasant Beak | faixa | 1,2 s | 34 | CONFERIDO: faisão de gelo com bico e asas |
| Kuzan | Ice Glove | cone | 0,8 s | 30 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Kuzan | Ice Age | disco | 1,5 s | 35 | CONFERIDO: na obra congela o mar; aqui, o chão em volta |
| Kuzan | Ice Time Capsule | disco + prende 0,8 s | 1,2 s | 25 | CONFERIDO: congela parte do corpo e prende ao chão; aqui 0,8 s |
| Boa Hancock | Mero Mero Mellow | cone + prende 1,0 s | 1,4 s | 25 | CONFERIDO: feixe em forma de coração que vira a vítima em pedra; aqui prende 1 s |
| Boa Hancock | Slave Arrow | disco | 1,2 s | 32 | CONFERIDO: flechas tiradas de um coração enorme; aqui só ferem |
| Boa Hancock | Pistol Kiss | faixa | 0,8 s | 27 | CONFERIDO: beijo disparado pelo dedo |
| Boa Hancock | Perfume Femur | disco | 0,8 s | 30 | CONFERIDO: sequência de chutes; aqui não vira pedra |
| Coby (capitão) | Honesty Impact | cone | 1,4 s | 35 | CONFERIDO: golpe único de haki que despedaçou a mão gigante do Pizarro |
| Coby (capitão) | Soru | disco + costas | 0,9 s | 28 | CONFERIDO: passo rápido demais para os olhos; o soco ao chegar é do jogo |
| Sabo | Ryū no Kagizume | faixa + investida | 0,8 s | 30 | CONFERIDO: garra de dragão com haki, de frente |
| Sabo | Ryūsōken: Ryū no Ibuki | disco | 1,4 s | 34 | CONFERIDO: aperta a superfície até ela ceder |
| Sabo | Cano de Ferro | cone | 0,7 s | 26 | ADAPTAÇÃO: nome nosso; o cano é o do corpo |
| Sabo (Imperador das Chamas) | Hiken | faixa | 1,0 s | 33 | CONFERIDO: punho de fogo do Ace |
| Sabo (Imperador das Chamas) | Moeru Ryūsōken: Kaen Ryūō | cone | 1,2 s | 35 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Sabo (Imperador das Chamas) | Ryū no Kagizume | disco | 0,7 s | 27 | CONFERIDO: garra de dragão com haki |
| Sabo (Imperador das Chamas) | Ryūsōken: Ryū no Ibuki | disco | 1,4 s | 34 | CONFERIDO: aperta a superfície até ela ceder |
| Yamato | Raimei Hakke | faixa + investida | 1,1 s | 35 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Yamato | Namuji Hyōga | cone | 1,1 s | 31 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo; o sopro de gelo está na outra página |
| Yamato | Himorogiri | disco | 0,8 s | 29 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Yamato | Narikabura | faixa | 0,9 s | 28 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Tashigi, 2 anos depois | Kirishigure | faixa + investida | 0,9 s | 32 | CONFERIDO: saque que corta de passagem |
| Tashigi, 2 anos depois | Soru | disco + costas | 0,9 s | 28 | CONFERIDO: passo rápido demais para os olhos; o corte ao chegar é do jogo |
| Tashigi, 2 anos depois | Corte da Shigure | cone | 0,7 s | 26 | ADAPTAÇÃO: a espada é a da página; nome nosso |
| Big Mom (Wano) | Elbaph no Yari: Ikoku | faixa | 1,5 s | 35 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo; o corpo não traz a espada Napoleon |
| Big Mom (Wano) | Heavenly Fire | cone | 1,3 s | 32 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Big Mom (Wano) | Mama Raid | disco + salto | 1,4 s | 34 | CONFERIDO: segunda página: salta e gira na vertical num corte de raio |
| Big Mom (Wano) | Tenman Daijizai Tenjin | anel | 1,5 s | 34 | CONFERIDO: segunda página: tempestade de raios na área em volta; o centro livre é do jogo |
| Chinjao | Butō | disco + salto | 1,1 s | 32 | CONFERIDO: cai de cabeça sobre o rival |
| Chinjao | Butō Kaiten | disco | 0,9 s | 30 | CONFERIDO: gira como pião; só no anime |
| Chinjao | Hasshōken | cone | 0,8 s | 29 | CONFERIDO: soco cuja vibração fere por dentro |
| Chinjao | Hasshōken Ōgi: Mukiryū Mukirikugi | faixa | 1,5 s | 35 | CONFERIDO: a cabeçada que abre o continente, no nome que ele usa com a cabeça achatada |
| Elizabello II | King Punch | faixa | 1,5 s | 35 | CONFERIDO: na obra pede uma hora de aquecimento; aqui, aviso de 1,5 s e recarga de 18 s |
| Elizabello II | Light Ban: King Punch | cone | 0,9 s | 28 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo (versão leve) |
| Gunko | Gavotte Bond Avant | faixa + investida | 0,8 s | 30 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Gunko | Aro Aro: Chuva de Flechas | faixa | 1,1 s | 32 | ADAPTAÇÃO: lançar as flechas está na página; nome nosso |
| Gunko | Aro Aro: Amarras | disco + prende 0,8 s | 1,3 s | 25 | ADAPTAÇÃO: amarrar com as faixas está na página; aqui prende 0,8 s; nome nosso |
| Gunko | Aro Aro: Manopla | cone | 0,8 s | 29 | ADAPTAÇÃO: a manopla de faixas está na página; nome nosso |
| Kyros | Trueno Bastard | faixa + investida | 1,1 s | 35 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Kyros | Corte do Gladiador | cone | 0,7 s | 28 | ADAPTAÇÃO: espada do gladiador; nome nosso |
| Kyros | Salto do Coliseu | disco + salto | 1,0 s | 31 | ADAPTAÇÃO: idem |
| Queen | Black Coffee | faixa | 1,1 s | 32 | CONFERIDO: laser (segunda página); sair da boca é do jogo |
| Queen | Brachio Bomber | disco + salto | 1,3 s | 35 | CONFERIDO: dispara o pescoço como foguete; aqui, em forma humana, ele salta de cabeça |
| Queen | Bridal Grapper | cone | 0,9 s | 29 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Queen | Henry Queen | disco | 1,2 s | 31 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Ryokugyu | Kinniku Mori Mori | disco | 1,3 s | 34 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Ryokugyu | Bōkarin | anel | 1,2 s | 31 | CONFERIDO: só o nome está na página; o que o golpe faz aqui é do jogo |
| Ryokugyu | Galhos Empaladores | faixa | 0,9 s | 30 | ADAPTAÇÃO: dedos que viram galhos e empalam estão na página; nome nosso |
| Shamrock | Cerberus | cone | 1,3 s | 35 | CONFERIDO: Cerberus é o nome do sabre; três cabeças com lâminas na boca. A segunda página é de spoiler do capítulo |
| Shamrock | Sabre do Cavaleiro | disco | 0,7 s | 27 | ADAPTAÇÃO: sabre; nome nosso |
| Shamrock | Estocada do Comandante | faixa + investida | 0,9 s | 30 | ADAPTAÇÃO: idem |
| Zephyr (Z) | Smash Buster | cone | 1,1 s | 34 | CONFERIDO: à queima-roupa; só existe no filme Z |
| Zephyr (Z) | Smash Blaster | faixa | 1,1 s | 32 | CONFERIDO: à distância |
| Zephyr (Z) | Smash Tornado | disco | 1,3 s | 33 | CONFERIDO: levanta poeira e dispara em rajada |
| Zephyr (Z) | Garra de Kairōseki | faixa + investida + prende 0,8 s | 1,2 s | 25 | ADAPTAÇÃO: a mão de kairōseki que agarra está na página; aqui prende 0,8 s; nome nosso |

## Chefes de Skypiea a Marineford (23/12/2026)
Nos sete arcos o chefe é um **capitão genérico do jogo** (`nascer("mp_pirate_pirate2", "Capitão da Guarda", ...)`): não é ninguém da obra, e os arcos dizem
"sem modelar personagens do mangá". Nome, missão, contagem e save ficaram como estavam. Cada um recebeu os golpes de quem combina com o posto dele:

| Arco | Nome no jogo | Golpes de | Por quê | Está na página? |
|---|---|---|---|---|
| Skypiea | Capitão da Guarda | Yama | comanda os soldados divinos | sim |
| Water 7 | Chefe do Bando | Franky | assumiu a Franky Family | sim |
| Enies Lobby | Capitão da Ponte | Rob Lucci | episódio 308, luta na Ponte da Hesitação | sim (derrotado em Enies Lobby) |
| Thriller Bark | Capitão do Cemitério | Ryuma | zumbi espadachim da ilha | NÃO VERIFICADO (a página só dá os golpes; a biografia deu 404) |
| Sabaody | Capitão dos Caçadores | Duval | chefe de bando e traficante de escravos | sim |
| Amazon Lily | Capitã das Guardas | Kikyo | comandou as kuja que flecharam o Luffy | sim |
| Marineford | Capitão da Base | Garp | marinheiro ligado a Marineford | em parte (a página cita Marineford, não o posto) |

A escolha do personagem é ADAPTAÇÃO; a marca de cada linha fala do golpe em relação a esse personagem.
**Corpo:** `mp_pirate_pirate2` nasce como um dos 26 corpos `pi_pirate_*` sorteados (não é caixa branca nesta máquina); os 18 clipes usados existem nos 26 e no
`mp_pirate_pirate2`. O sorteio inclui os dois sexos: a Capitã das Guardas pode nascer homem. **Fila de modelo próprio:** os sete.

## Bando do Ruivo, raros e Fullbody (23/12/2026)
- **Dano:** a tabela traz o valor de chefe. Têm a marca de chefe na ficha: Shanks, Mihawk (2 versões) e Law (Wano). Os outros, inclusive os nove oficiais da raid 20, causam 8–12.
- **Shanks sem o braço esquerdo** (decisão do dono): só gestos do braço direito, conferido no teste.
- **Arma na mão:** todo golpe de lâmina, bastão ou fuzil usa `sword*` (a preparação é `right_arm_up`, `sword_overhead` ou, no saque do Brook, `iai1` com a espada
  ainda guardada). `sword_overhead` para com a arma para a frente e serve de mira do fuzil. A arma fica nas costas em Haki do Rei, Kogatana Hitotsuki e Counter Shock.
- **Franky** usa os golpes do Chefe do Bando de Water 7 (`APELIDOS`): são os golpes do próprio Franky e o corpo dele tem os mesmos clipes.
- **Yosaku, Johnny e Luffy: sem golpes.** São "aliado", não estão no spawn natural, em nenhum arco nem na raid (só como peças do mapa): nunca nascem inimigos.
- **Figarland Shanks** (`shanks_knightsof_god`): desde a 6ª rodada tem corpo próprio e usa os golpes do Shanks. ADAPTAÇÃO: nenhuma fonte aberta descreve como ele lutava nessa época.

## Raros que ganharam corpo em 23/12/2026 (6ª rodada)
- **Dano:** têm a marca de chefe na ficha (25–35): Urouge, Aokiji, Kuzan, Hancock, Garp, Sabo Imperador das Chamas, Yamato, Big Mom, Chinjao, Gunko, Kyros, Queen, Ryokugyu,
  Shamrock, Shanks dos Cavaleiros e Zephyr. Os outros 18 causam 8–12.
- **Garp** usa os golpes do Capitão da Base (Marineford), que já eram os dele. **Aokiji e Kuzan** têm golpes diferentes, como os corpos.
- **Um golpe só:** Miss Goldenweek (na obra só pinta) e Charlos (na obra só atira em quem não reage).
- **Prendem:** Noro Noro Beam, Negative Hollow, Ice Time Capsule, Amarras e Garra de Kairōseki 0,8 s; Nagomi no Midori, Ice Time e Mellow 1,0 s; todos com aviso de 1,1 s ou mais e a imunidade de 8 s.
- **Sabo menino** (cena da Dawn) usa a mesma ficha do adulto e continua sem golpes (`CORPOS_SEM_GOLPES`).
- **Fora por falta de descrição ou de corpo:** Aloe (Gunko), Jet Walk (Kyros de brinquedo), Mezameyo (Hancock), Gorilla Puncher (Foxy), Scramble (Shamrock: é o comando que recolhe o sabre).

## Páginas abertas (23/12/2026)
| Chefe | URL |
|---|---|
| Higuma | https://daddyjim.com/one-piece/character/Higuma |
| Alvida | https://daddyjim.com/one-piece/character/Alvida |
| Alvida (Loguetown) | https://www.pirate-king.es/eng_ataques_lAlvida.html |
| Helmeppo | https://daddyjim.com/one-piece/character/Helmeppo |
| Morgan | https://daddyjim.com/one-piece/character/Morgan |
| Mohji | https://daddyjim.com/one-piece/character/Mohji |
| Richie | https://daddyjim.com/one-piece/character/Richie |
| Cabaji | https://www.pirate-king.es/eng_ataques_lCabaji.html |
| Buggy | https://www.pirate-king.es/eng_ataques_lBuggy.html e https://daddyjim.com/one-piece/item/Buggy-Balls |
| Sham | https://www.pirate-king.es/eng_ataques_lSham.html |
| Buchi | https://www.pirate-king.es/eng_ataques_lBuchi.html |
| Jango | https://www.pirate-king.es/eng_ataques_lJango.html |
| Kuro | https://www.pirate-king.es/eng_ataques_lKuro.html e https://daddyjim.com/one-piece/item/Cat-Claws |
| Gin | https://daddyjim.com/one-piece/character/Gin |
| Krieg | https://www.pirate-king.es/eng_ataques_lDon_Krieg.html |
| Pearl | https://www.pirate-king.es/eng_ataques_lPearl.html |
| Hatchan | https://www.pirate-king.es/eng_ataques_lHatchan.html |
| Chu | https://www.pirate-king.es/eng_ataques_lChuu.html |
| Kuroobi | https://www.pirate-king.es/eng_ataques_lKuroobi.html |
| Arlong | https://www.pirate-king.es/eng_ataques_lArlong.html e https://daddyjim.com/one-piece/item/Kiribachi |
| Smoker | https://www.pirate-king.es/eng_ataques_lSmoker.html e https://daddyjim.com/one-piece/character/Smoker |
| Mr. 9 | https://www.pirate-king.es/eng_ataques_lMr._9.html |
| Mr. 5 | https://www.pirate-king.es/eng_ataques_lMr._5.html |
| Dorry | https://www.pirate-king.es/eng_ataques_lDorry.html e https://daddyjim.com/one-piece/character/Dorry |
| Brogy | https://www.pirate-king.es/eng_ataques_lBrogy.html e https://daddyjim.com/one-piece/character/Brogy |
| Mr. 3 | https://www.pirate-king.es/eng_ataques_lMr._3.html |
| Wapol | https://www.pirate-king.es/eng_ataques_lWapol.html |
| Mr. 1 | https://www.pirate-king.es/eng_ataques_lMr._1_-_Daz_Bones.html |
| Bon Clay | https://www.pirate-king.es/eng_ataques_lMr._2_-_Bon_Kure.html |
| Crocodile | https://www.pirate-king.es/eng_ataques_lMr._0_-_Sir_Crocodile.html |
| Bellamy | https://www.pirate-king.es/eng_ataques_lBellamy.html |
| Capitão da Guarda (Skypiea): golpes de Yama | https://www.pirate-king.es/eng_ataques_lYama.html e https://daddyjim.com/one-piece/character/Yama |
| Chefe do Bando (Water 7): golpes de Franky | https://www.pirate-king.es/eng_ataques_lFranky.html e https://daddyjim.com/one-piece/character/Franky |
| Capitão da Ponte (Enies Lobby): golpes de Rob Lucci | https://www.pirate-king.es/eng_ataques_lRob_Lucci.html e https://daddyjim.com/one-piece/character/Rob-Lucci |
| Capitão do Cemitério (Thriller Bark): golpes de Ryuma (zumbi) | https://www.pirate-king.es/eng_ataques_lRyuma.html |
| Capitão dos Caçadores (Sabaody): golpes de Duval | https://daddyjim.com/one-piece/character/Duval |
| Capitã das Guardas (Amazon Lily): golpes de Kikyo | https://daddyjim.com/one-piece/character/Kikyo |
| Capitão da Base (Marineford): golpes de Garp | https://www.pirate-king.es/eng_ataques_lMonkey_D._Garp.html e https://daddyjim.com/one-piece/character/Monkey-D-Garp |
| Shanks | https://daddyjim.com/one-piece/item/Gryphon e https://daddyjim.com/one-piece/character/Shanks e https://www.pirate-king.es/eng_ataques_lShanks.html |
| Benn Beckman | https://daddyjim.com/one-piece/character/Benn-Beckman |
| Yasopp | https://daddyjim.com/one-piece/character/Yasopp |
| Lucky Roux | https://daddyjim.com/one-piece/character/Lucky-Roux |
| Lime Juice | https://daddyjim.com/one-piece/character/Limejuice |
| Hongo | https://daddyjim.com/one-piece/character/Hongo |
| Gab | https://daddyjim.com/one-piece/character/Gab |
| Bonk Punch | https://daddyjim.com/one-piece/character/Bonk-Punch |
| Monster | https://daddyjim.com/one-piece/character/Monster |
| Building Snake | https://daddyjim.com/one-piece/character/Building-Snake |
| Mihawk | https://daddyjim.com/one-piece/item/Yoru e https://daddyjim.com/one-piece/item/Kogatana e https://www.deviantart.com/yellowflash1234/journal/Death-Battle-Moveset-Dracule-Mihawk-603067501 |
| Trafalgar Law | https://daddyjim.com/one-piece/item/Kikoku e https://daddyjim.com/one-piece/character/Trafalgar-D-Water-Law e https://gamerant.com/one-piece-best-moves-trafalgar-law-brilliance/ |
| Ace | https://www.pirate-king.es/eng_ataques_lPortgas_D._Ace.html |
| Brook | https://www.pirate-king.es/eng_ataques_lBrook.html |
| Fullbody | https://daddyjim.com/one-piece/character/Fullbody |
| Foxy | https://www.pirate-king.es/eng_ataques_lFoxy.html e https://daddyjim.com/one-piece/character/Foxy |
| Perona | https://www.pirate-king.es/eng_ataques_lPerona.html e https://daddyjim.com/one-piece/character/Perona |
| Jinbe | https://www.pirate-king.es/eng_ataques_lJinbe.html |
| Miss Goldenweek | https://www.pirate-king.es/eng_ataques_lMiss_Golden_Week.html e https://daddyjim.com/one-piece/character/Marianne |
| Miss Valentine | https://www.pirate-king.es/eng_ataques_lMiss_Valentine.html e https://daddyjim.com/one-piece/character/Mikita |
| Mr. 13 | https://daddyjim.com/one-piece/character/Mr-13 |
| Killer | https://www.pirate-king.es/eng_ataques_lKiller.html e https://daddyjim.com/one-piece/character/Killer |
| Urouge | https://www.pirate-king.es/eng_ataques_lUrouge.html e https://daddyjim.com/one-piece/character/Urouge |
| Kalgara | https://daddyjim.com/one-piece/character/Kalgara |
| Noland | https://daddyjim.com/one-piece/character/Mont-Blanc-Noland |
| Sentomaru | https://www.pirate-king.es/eng_ataques_lSentoumaru.html e https://daddyjim.com/one-piece/character/Sentomaru |
| Vergo | https://www.pirate-king.es/eng_ataques_lVergo.html e https://daddyjim.com/one-piece/character/Vergo |
| Pacifista | https://daddyjim.com/one-piece/character/Pacifista |
| Kumacy | https://daddyjim.com/one-piece/character/Kumashi |
| Charlos | https://daddyjim.ai/one-piece/manga-chapter/Chapter-502 |
| Aokiji | https://www.pirate-king.es/eng_ataques_lKuzan.html e https://daddyjim.com/one-piece/character/Kuzan |
| Kuzan | https://www.pirate-king.es/eng_ataques_lKuzan.html |
| Boa Hancock | https://www.pirate-king.es/eng_ataques_lBoa_Hancock.html e https://daddyjim.com/one-piece/character/Boa-Hancock |
| Coby (capitão) | https://www.pirate-king.es/eng_ataques_lKoby.html e https://daddyjim.com/one-piece/character/Koby |
| Sabo | https://www.pirate-king.es/eng_ataques_lSabo.html |
| Sabo (Imperador das Chamas) | https://www.pirate-king.es/eng_ataques_lSabo.html |
| Yamato | https://www.pirate-king.es/eng_ataques_lYamato.html e https://daddyjim.com/one-piece/character/Yamato |
| Tashigi, 2 anos depois | https://www.pirate-king.es/eng_ataques_lTashigi.html e https://daddyjim.com/one-piece/item/Shigure |
| Big Mom (Wano) | https://www.pirate-king.es/eng_ataques_lCharlotte_Linlin.html e https://fictionhorizon.com/one-piece-why-did-big-mom-replace-zeus-with-hera-is-she-really-stronger/ |
| Chinjao | https://www.pirate-king.es/eng_ataques_lDon_Chinjao.html e https://daddyjim.com/one-piece/character/Chinjao |
| Elizabello II | https://www.pirate-king.es/eng_ataques_lElizabello_II.html |
| Gunko | https://www.pirate-king.es/eng_ataques_lManmayer_Gunko.html e https://daddyjim.com/one-piece/character/Manmayer-Gunko |
| Kyros | https://www.pirate-king.es/eng_ataques_lKyros.html e https://daddyjim.com/one-piece/character/Kyros |
| Queen | https://www.pirate-king.es/eng_ataques_lQueen.html e https://daddyjim.com/one-piece/character/Queen |
| Ryokugyu | https://www.pirate-king.es/eng_ataques_lAramaki.html e https://daddyjim.com/one-piece/character/Aramaki |
| Shamrock | https://comicbook.com/anime/news/one-piece-shamrock-figarland-power-devil-fruit e https://www.animeexplained.com/spoilers/one-piece-chapter-1138-full-spoilers/ |
| Zephyr (Z) | https://daddyjim.ai/one-piece/item/Battle-Smasher |

Recusaram acesso automatizado e não foram usadas: `onepiece.fandom.com` (402) e `wiki.sportskeeda.com` (403), uma tentativa em cada.
Não tentadas de novo: as outras wikis do Fandom e o espelho `breezewiki` (mesmo conteúdo do site que recusou).

## Fora da tabela
- Só combo básico: `mp_girl_icecream` e os mini-chefes capitães.
- Tashigi e Doll: golpes próprios anteriores (`OficialDaMarinha`). Buggy do ringue do cais e Higuma do duelo têm lutas próprias.
- Mr. 3 e Wapol continuam com vida e atributos da ficha do Mr. 1 (não existem fichas deles em `personagens.json`); só os golpes foram separados pelo nome.
- Sem arte (caixa branca, sem animação): Smoker, Richie, Mr. 5, Dorry, Brogy, Mr. 1, Mr. 3, Wapol, Mr. 9, Bon Clay,
  Crocodile, Bellamy. Lá o golpe se lê só pelo aviso, pelo nome e pelos cubos.
- Prender (hipnose do Jango 1,2 s; Candle Lock 1,0 s): usa a paralisia que o jogador já tem; depois 8 s sem prender de novo; o chefe não soca quem está preso.
  No co-op o convidado também fica preso desde 23/12 (RPC `net_paralisar`, `Player.gd:3469`): em 2 processos, hipnose e Candle Lock prenderam
  (0,00 m andados) e soltaram o convidado, 0 falhas nos dois lados (`.cache_testes/bateria_0245.txt`, "rede chefe").
- Co-op, desde 23/12: o convidado vê também o nome, o projétil e os cubos (`golpe_de_chefe_remoto.gd`, só imagem). Prova: `docs/agentes/provas/esp_chefes_coop_golpe_visto_23-12.txt`.
  LIMITE: chefe nascido durante o jogo (arcos) aparece para o convidado como marcador (cápsula), sem corpo nem gesto; e o vermelho de um golpe cancelado continua na tela dele até o prazo.
- Não feitos: Buggy imune a corte, Sham roubando espada.
