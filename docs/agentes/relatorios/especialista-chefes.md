# especialista-chefes, 23/12/2026 (rodada 6: os 33 raros com corpo novo; antes: rodadas 5, 4 e 3) e 22/12/2026

## 0000. Rodada 6 (23/12): os 33 raros que lutavam no básico
- **Cobertura: 33 personagens, 34 fichas, todas com golpes.** 32 chaves novas, 97 golpes (69 CONFERIDO, 28 ADAPTAÇÃO com "nome nosso"); Garp e Shanks dos Cavaleiros entraram por apelido.
  Tabela inteira: 237 golpes em 85 chaves. Nota por golpe em `docs/CHEFES_GOLPES.md`.
- **Chefes na ficha (`chefe: true`, 25–35), 16:** Urouge, Aokiji, Kuzan, Hancock, Garp, Sabo Imperador das Chamas, Yamato, Big Mom, Chinjao, Gunko, Kyros, Queen, Ryokugyu, Shamrock,
  Shanks dos Cavaleiros, Zephyr. **Comuns (8–12), 18:** os demais. `NivelDosInimigos.e_chefe` lê a mesma marca. Antes, nenhum dos 34 tinha chave.
- **Um golpe só:** Miss Goldenweek (na obra só pinta) e Charlos (na obra só atira em quem não reage).
- **Só dados:** `golpes_de_chefe.gd` (tabela, 3 cores, 2 apelidos, `CORPOS_SEM_GOLPES`). Executor, efeitos e golpes antigos não mudaram; nenhuma forma nova.
- **Sabo menino da Dawn** usa a ficha do adulto: ficaria com golpes, por isso é barrado pelo corpo.
- **Fonte:** páginas baixadas e lidas em texto bruto (sites de fãs, não a obra). Em 18 golpes a página só dá o nome.
- **Testes (`testar.sh`):** `test_golpes_de_chefes` saída 0, 237 golpes, 4589 verificações (novas: número de golpes das 34 fichas, resposta diferente por golpe, arma na mão dos 12 armados,
  os 8 golpes novos que prendem); `test_modelos_de_chefes` 2041/2041; `test_faixa_de_dano` saída 0; `test_compila` saída 1, os mesmos 11 scripts antigos, nenhum desta entrega.
  A verificação de resposta diferente falhou na 1ª rodada (Gunko, dois cones) e fez trocar a Chuva de Flechas por faixa.
- **NÃO VERIFICADO:** aparência dos gestos, equilíbrio e sensação (falta playtest); luta em ilha real, só arena; co-op em dois processos com estes golpes (o teste só confere a área refeita no convidado).
- **Achado, não mexi:** no clipe `fly_front` as pernas vão 6250 unidades para baixo o tempo todo (medido no `.glb`), ou seja, somem; é o clipe da Barrigada do Lucky Roux. Falta olhar em tela.
- **Limites visuais:** Big Mom sem Napoleon na mão; Queen salta de cabeça em forma humana; Kalgara lança a bola de ferro sem corrente visível.

| Personagem | Golpes | Fonte (dj/pk são sites de fãs) |
|---|---|---|
| Foxy | Noro Noro Beam, Kyūbi Rush, Megaton Kyūbi Rush | pirate-king.es/eng_ataques_lFoxy.html e daddyjim.com/one-piece/character/Foxy |
| Perona | Negative Hollow, Mini Hollow: Ghost Rap, Toku Hollow: Kamikaze Rap | pirate-king.es/eng_ataques_lPerona.html e daddyjim.com/one-piece/character/Perona |
| Jinbe | Uchimizu, Karakusa-gawara Seiken, Nanasenmaigawara Mawashigeri, Samegawara Seiken | pirate-king.es/eng_ataques_lJinbe.html |
| Miss Goldenweek | Colors Trap: Nagomi no Midori | pirate-king.es/eng_ataques_lMiss_Golden_Week.html e daddyjim.com/one-piece/character/Marianne |
| Miss Valentine | Ichiman Kilo Press, Ichiman Kilo Guillotine | pirate-king.es/eng_ataques_lMiss_Valentine.html e daddyjim.com/one-piece/character/Mikita |
| Mr. 13 | Garras de Concha, Bomba dos Unluckies | daddyjim.com/one-piece/character/Mr-13 |
| Killer | Kamaa Sonic, Jin Sonic, Zanshu Claw | pirate-king.es/eng_ataques_lKiller.html e daddyjim.com/one-piece/character/Killer |
| Urouge | Inga Zarashi, Queda do Pilar, Giro do Monge | pirate-king.es/eng_ataques_lUrouge.html e daddyjim.com/one-piece/character/Urouge |
| Kalgara | Lança de Shandora, Bola de Ferro, Varrida do Guerreiro | daddyjim.com/one-piece/character/Kalgara |
| Noland | Corte da Serpente, Avanço do Explorador | daddyjim.com/one-piece/character/Mont-Blanc-Noland |
| Sentomaru | Ashigara Dokkoi, Queda do Machado, Ceifa do Machado | pirate-king.es/eng_ataques_lSentoumaru.html e daddyjim.com/one-piece/character/Sentomaru |
| Vergo | Oni Take, Shigan, Soru | pirate-king.es/eng_ataques_lVergo.html e daddyjim.com/one-piece/character/Vergo |
| Pacifista | Laser da Boca, Laser das Palmas, Pisão de Aço | daddyjim.com/one-piece/character/Pacifista |
| Kumacy | Patada de Cratera, Investida do Urso | daddyjim.com/one-piece/character/Kumashi |
| Charlos | Tiro do Nobre Mundial | daddyjim.ai/one-piece/manga-chapter/Chapter-502 |
| Aokiji | Ice Block: Partisan, Ice Ball, Ice Saber, Ice Time | pirate-king.es/eng_ataques_lKuzan.html e daddyjim.com/one-piece/character/Kuzan |
| Kuzan | Ice Block: Pheasant Beak, Ice Glove, Ice Age, Ice Time Capsule | pirate-king.es/eng_ataques_lKuzan.html |
| Boa Hancock | Mero Mero Mellow, Slave Arrow, Pistol Kiss, Perfume Femur | pirate-king.es/eng_ataques_lBoa_Hancock.html e daddyjim.com/one-piece/character/Boa-Hancock |
| Coby (capitão) | Honesty Impact, Soru | pirate-king.es/eng_ataques_lKoby.html e daddyjim.com/one-piece/character/Koby |
| Sabo | Ryū no Kagizume, Ryūsōken: Ryū no Ibuki, Cano de Ferro | pirate-king.es/eng_ataques_lSabo.html |
| Sabo (Imperador das Chamas) | Hiken, Moeru Ryūsōken: Kaen Ryūō, Ryū no Kagizume, Ryūsōken: Ryū no Ibuki | pirate-king.es/eng_ataques_lSabo.html |
| Yamato | Raimei Hakke, Namuji Hyōga, Himorogiri, Narikabura | pirate-king.es/eng_ataques_lYamato.html e daddyjim.com/one-piece/character/Yamato |
| Tashigi, 2 anos depois | Kirishigure, Soru, Corte da Shigure | pirate-king.es/eng_ataques_lTashigi.html e daddyjim.com/one-piece/item/Shigure |
| Big Mom (Wano) | Elbaph no Yari: Ikoku, Heavenly Fire, Mama Raid, Tenman Daijizai Tenjin | pirate-king.es/eng_ataques_lCharlotte_Linlin.html e fictionhorizon.com/one-piece-why-did-big-mom-replace-zeus-with-hera-is-she-really-stronger/ |
| Chinjao | Butō, Butō Kaiten, Hasshōken, Hasshōken Ōgi: Mukiryū Mukirikugi | pirate-king.es/eng_ataques_lDon_Chinjao.html e daddyjim.com/one-piece/character/Chinjao |
| Elizabello II | King Punch, Light Ban: King Punch | pirate-king.es/eng_ataques_lElizabello_II.html |
| Gunko | Gavotte Bond Avant, Aro Aro: Chuva de Flechas, Aro Aro: Amarras, Aro Aro: Manopla | pirate-king.es/eng_ataques_lManmayer_Gunko.html e daddyjim.com/one-piece/character/Manmayer-Gunko |
| Kyros | Trueno Bastard, Corte do Gladiador, Salto do Coliseu | pirate-king.es/eng_ataques_lKyros.html e daddyjim.com/one-piece/character/Kyros |
| Queen | Black Coffee, Brachio Bomber, Bridal Grapper, Henry Queen | pirate-king.es/eng_ataques_lQueen.html e daddyjim.com/one-piece/character/Queen |
| Ryokugyu | Kinniku Mori Mori, Bōkarin, Galhos Empaladores | pirate-king.es/eng_ataques_lAramaki.html e daddyjim.com/one-piece/character/Aramaki |
| Shamrock | Cerberus, Sabre do Cavaleiro, Estocada do Comandante | comicbook.com/anime/news/one-piece-shamrock-figarland-power-devil-fruit e animeexplained.com/spoilers/one-piece-chapter-1138-full-spoilers/ |
| Zephyr (Z) | Smash Buster, Smash Blaster, Smash Tornado, Garra de Kairōseki | daddyjim.ai/one-piece/item/Battle-Smasher |
| Garp | Genkotsu Meteo, Genkotsu Ryūseigun, Galaxy Impact (já existiam no Capitão da Base) | pirate-king.es/eng_ataques_lMonkey_D._Garp.html |
| Shanks dos Cavaleiros | Kamusari, Corte do Gryphon, Investida do Ruivo, Haki do Rei (os do Shanks) | adaptação: sem fonte de como lutava nessa época |

Testado: as 34 linhas passaram nos dois testes de chefes acima.

## 000. Rodada 5 (23/12): bando do Ruivo, raros e Fullbody
- **Cobertura, 15 chaves novas, 39 golpes (28 CONFERIDO, 1 RESUMO, 10 ADAPTAÇÃO):** ✔ shanks (4), benn_beckman, yasopp, lucky_roux, lime_juice, hongo, gab, bonk_punch, monster_1,
  building_snake (2 cada); ✔ mihawk (4), Law (4), ace_1 (4), brook (3), fullbody (2). Tabela: 140 golpes, 53 chefes. Fontes em `docs/CHEFES_GOLPES.md`.
- **Apelidos:** mihawk_cross_guild; as 2 outras versões do Law; `franky` → `bando_de_water7` (são os golpes do próprio Franky e o corpo dele tem os mesmos clipes).
- **Yosaku, Johnny, Luffy: não entraram.** "aliado", fora do spawn natural, dos arcos e da raid; só existem como peças do mapa. `chave()` não mudou.
- **Na raid 20 a regra "aliado" não atrapalha:** `raid.gd:238` troca a facção antes de o corpo nascer. Lá só o Shanks tem marca de chefe (25–35); os outros nove causam 8–12.
- **Arma:** `sword_overhead` termina com a arma para a frente e dura 2,5 s: usado como preparação, o fuzil fica apontado durante o aviso. Yahazu Giri do Brook prepara em `iai1`
  (espada guardada) e saca no corte. Efeito novo: nenhum. `executor_de_golpes_de_chefe.gd` não mudou.
- **Provas:** `test_golpes_de_chefes` saída 0, 2660 verificações (novas: arma na mão em cada contato e de volta às costas, os 9 armados; só o braço direito no Shanks; sem
  `speed_attack_sword`; os 10 da raid com golpes na raid e sem golpes como aliados). Em cópia com 2 erros plantados (fuzil com `right_arm_front`, Shanks com
  `both_arm_front`): 2 FALHAS, as esperadas. `test_faixa_de_dano` e `test_raid_mine_piece` saída 0. `test_compila` saída 1; nenhum erro cita `golpes_de_chefe`.
- **ABERTO: `test_modelos_de_chefes` saída 1, 9 falhas de 1045**, todas "sem golpes próprios": as linhas de Mihawk (2), Law (3), Ace, Franky, Brook e Fullbody ainda dizem que eles não têm golpes.
  O arquivo é de outro agente. Correção pronta: `patch -p1 < docs/agentes/provas/esp_chefes_test_modelos_23-12.patch`; em cópia, com ela, 1053/1053.
- **Não feito / a saber:** Figarland Shanks (`shanks_knightsof_god`) segue só no combo; Kogatana do Mihawk sai sem faca visível (o corpo não a tem) e as espadas do Building Snake voam como cubos;
  o Haki do Rei e o Uivo Paralisante prendem 0,8 s pela regra já testada com Jango e Mr. 3, sem teste próprio de prisão. Falta playtest de gesto, equilíbrio e aparência.

## 00. Rodada 4 (23/12): C1 e C2 da VALIDACAO
- **C1, 7 arcos, 23 golpes (22 CONFERIDO, 1 ADAPTAÇÃO).** O chefe de cada arco é um capitão genérico do jogo, sem identidade na obra; recebeu os golpes de quem
  combina com o posto: Skypiea = Yama (3), Water 7 = Franky (4), Enies Lobby = Rob Lucci (3), Thriller Bark = Ryuma (4), Sabaody = Duval (3), Amazon Lily = Kikyo (3),
  Marineford = Garp (3). Essa escolha é ADAPTAÇÃO. Duval e Kikyo não têm golpe nomeado na página: nomes do jogo. Total da tabela: 101 golpes, 38 chefes.
- Ligação pelo nome do chefe em `GolpesDeChefe.POR_NOME`; arcos, missões, save e modelo não mudaram. Dano 25–35 (nascem com `chefe = true`), aviso 0,7–1,4 s.
- Premissa corrigida: `mp_pirate_pirate2` não nasce caixa branca aqui; vira um dos 26 corpos `pi_pirate_*` sorteados. Os 18 clipes usados existem em todos.
- **C2:** `golpe_de_chefe_remoto.gd` (novo), `EspelhoDeEntidades.difundir_golpe`/`_golpe_de_chefe` (RPC confiável, uma mensagem por etapa: nome, voo, contato, fim),
  chamado por `_difundir` no executor. O convidado só desenha.
- Provas: sonda chefe com a mudança 0 falhas nos dois lados; sem ela 12 falhas (`docs/agentes/provas/esp_chefes_coop_golpe_visto_23-12.txt`): nome, projétil e cubos de 4 golpes,
  1 cancelado que some, vida do convidado igual, nada sobrando; a prisão continua passando. `test_golpes_de_chefes` 1687 verificações ok (agora confere também clipes e a área refeita
  no convidado); `test_faixa_de_dano` 0 falhas; os 7 arcos 25/25 cada. `test_compila` saída 1, os mesmos 11 scripts de fora, nenhum desta entrega.
- NÃO provado: os testes dos arcos derrubam o chefe, não medem os golpes em luta lá (isso é o `test_golpes_de_chefes`, em arena). `test_faixa_de_dano` mede o combo básico, não estes golpes.
  Posto do Ryuma não verificado (página 404). Falta playtest.
- **Achado (para desempenho-e-rede):** chefe nascido em jogo é filho da cena, não da raiz do mapa: `_achar` devolve null para "~" e `difundir_clipe` exige a raiz. O convidado vê uma
  cápsula, sem corpo nem gesto (medido na sonda: "marcador, sem corpo"). Logo, a frase da C2 "vê o gesto" não vale para os chefes de arco. Sugestão: `_descrever` mandar
  "pers|modelo|nome" e `_marcador` montar o fantoche. Também: o vermelho de golpe cancelado fica na tela do convidado até o prazo (85 quadros na sonda).
- Fila de modelo próprio: os 7 capitães. O sorteio pode dar corpo masculino à "Capitã das Guardas".

## 0. Rodada 3: páginas abertas (devolução da AUDITORIA, rodada 2)
- Cobertura: 31 chefes, 78 golpes. Uma ou duas páginas abertas por chefe, URL na tabela "Páginas abertas" de `docs/CHEFES_GOLPES.md`.
  Resultado: **57 CONFERIDO, 1 RESUMO (arremesso do chakram), 20 ADAPTAÇÃO**.
- Limite: o WebFetch devolve a leitura de um modelo, não o texto bruto; `pirate-king.es` e `daddyjim.com` são sites de fãs, não a obra.
- Recusaram: `onepiece.fandom.com` (402) e `wiki.sportskeeda.com` (403), uma tentativa cada. Não usei outras wikis do Fandom nem o espelho breezewiki.
- Critério: arma que a página só diz existir continua ADAPTAÇÃO (Higuma, Morgan, Dorry, Brogy, chicote do Mohji, gancho do Crocodile, garras do Buchi).
- `golpes_de_chefe.gd`, gestos corrigidos: Chu (2), Bero Cannon e Kaji Oyaji saem da boca (`breath1/2`); Tooth Gum com as dentaduras nas mãos
  (`clap`); Pearl Present soco de um escudo; Fire Pearl lança as pérolas; Jōdan Bakushō palma à frente; Nekketsu Nine Konjō Bat bate com o taco;
  Sparkling Daisy de mãos juntas; gancho do Crocodile na mão esquerda.
- Nomes: Tokudai Service Candle Wall (a parede com espinhos, que ataca), Neko no Te (era "Nekote"), Bara Bara Kick (era "Chute Bara Bara") e, no lugar
  de dois inventados do Cabaji, Sōtennenshoku Carnival (era "Pião de Espada") e Kamikaze Hyakkoma Gekijō (era "Cem Lâminas do Circo").
- Dano, aviso, alcance, tempos e recarga: não alterados.
- Co-op: `executor_de_golpes_de_chefe.gd` (comentário de `_prender`) e o doc agora dizem que o convidado fica preso. Prova: `.cache_testes/bateria_0245.txt`,
  "rede chefe", 0 falhas nos dois lados (não rodei de novo).
- Teste: `testar.sh test_golpes_de_chefes` saída 0, 78 golpes, 1120 verificações ok (log substituído pelo da rodada 4). Ele não
  olha qual gesto toca; conferi à parte que os clipes novos existem nos 8 modelos afetados. `test_compila`: saída 1 por
  outros scripts; nenhum erro cita `golpes_de_chefe`.
- Diferenças que ficaram (mudariam balanceamento ou pedem efeito novo): White Out não prende; Bombardier só o chute final; Spring Hopper sem
  ricochete; Bero Cannon longo (na obra é de perto); piões do Cabaji saem como cubos; água e fogo saem de 65% da altura, não da boca. Falta playtest dos gestos.

As seções abaixo são de 22/12; onde divergirem, vale esta.

## 1. Pedido e cobertura
Golpes próprios e canônicos por chefe; devolução: conferir na web cada "obra", trocar o que for barato e fazer hipnose/cera prenderem.
31 chefes, 78 golpes (todos ✔ no teste): higuma, alvida, alvida_bela, helmeppo, morgan, mohji, richie, cabaji, buggy, sham, buchi, jango, kuro,
gin, krieg, pearl, hatchan, chu, kuroobi, arlong, smoker, mr_9, mr_5, dorry, brogy, mr_3, wapol, mr_1, bon_clay, crocodile, bellamy.
Fora (só combo básico): capitães genéricos de Amazon Lily, Enies Lobby, Marineford, Sabaody, Thriller Bark, Water 7 e Skypiea, bando do Ruivo,
`mp_girl_icecream`. Tashigi e Doll mantêm os golpes anteriores. Buggy do ringue e Higuma do duelo têm lutas próprias.

## 2. O que mudou
- `src/historia/east_blue/golpes_de_chefe.gd` (novo): tabela e chave do chefe. `executor_de_golpes_de_chefe.gd` (novo): `executar` :86, pausa :130,
  `_abrir_aviso` :205, `_acertar` :252, `_prender` :283, limpeza ao recolher :50. `efeito_de_golpe.gd` (novo): cubos.
- `cerebro_mine_piece.gd:72-74` e `_decidir`/`_mover`/`cancelar`: gancho. `personagem_mine_piece.gd:51,188,201`: instala; chefe com golpe não vira atirador.
- `aviso_vermelho.gd:5,124,176`: forma CONE. `espelho_de_entidades.gd:468-500`: co-op desenha anel e cone.
- `tools/dev_tests/test_golpes_de_chefes.gd` (novo). `docs/CHEFES_GOLPES.md`: coluna Origem.
- Trocados pela fonte: Takoashi Kiken, Rokuto no Waltz, Hyakumaigawara Seiken (o Senmaigawara não é usado na obra segundo a busca), Jōdan Bakushō,
  Memoir, Bombardier, Neko-Yanagi Daikōshin, Kaji Oyaji, Nukiashi, Pearl Present, Fire Pearl Daitokuten, Kick Bomb, Breeze Breath Bomb, Bero Cannon,
  Spiral Hollow, Sparkling Daisy (vira estocada), Tooth Gum, Shark on Tooth, Hakoku azul (Dorry) e vermelho (Brogy).

## 3. Provas
- `testar.sh test_golpes_de_chefes`: saída 0, "golpes na tabela: 78 em 31 chefes; 1120 verificações ok", TUDO OK
  (`.cache_testes/test_golpes_de_chefes.ac67497a1dc8.log`). Cobre: cada golpe é escolhido à sua distância, vermelho com a forma do dano, fere dentro
  e não fora, nada antes do aviso, pausa na paralisia, limpa ao morrer/preso/congelado/recolhido, prende e solta, combo básico continua.
- ANTES x DEPOIS de prender (cópia com `_prender` desligado): 6 FALHAS (Jango e Candle Lock, "dentro: preso=false"); no projeto real: 0.
- `test_compila`: saída 1, 12 scripts não compilam (RenderSkyProcedure, `aposentados/`, `tools/anim_editor/`, `test_loja_frutas_precos`);
  nenhum é arquivo desta entrega.
- `test_melee_modo_chefe`: TUDO OK (antes da devolução). `test_chefes_e_capangas`: 19/20 (antes da devolução); falha "mob comum não muda"
  (teste :110 espera `ZONA`; `cerebro_mine_piece.gd:155` devolve `ZONA_DO_REVIDE` após dano, linha que não editei). Sem ANTES x DEPOIS.
- Cânone: contagem de 22/12 superada, ver seção 0.

## 4. Decisões
- Prender usa `RecepcaoDeDano.paralisar_com_animacao` (a paralisia que o jogador já tem): Jango 1,2 s (aviso 1,5), Candle Lock 1,0 s (aviso 1,0);
  8 s de imunidade entre chefes; não renova outro congelamento; golpe recusado não prende; o soco do chefe espera o jogador se soltar + 0,6 s.
- Dano: chefe 25–35 somando contatos; sem a marca de chefe 8–12. Entre golpes há 2,0–3,6 s, quando vale o combo básico.
- Chave por nome para Mohji, Pearl, Mr. 3 e Wapol (nascem com ficha de outro). Vida e atributos deles não mudaram.
- O desvio por teleporte de projétil (pedido antigo do dono) foi mantido para todos os chefes.

## 5. NÃO VERIFICADO / não feito
- Cânone: superado pela seção 0. Forma, alcance, tempos e dano são sempre do jogo.
- Falta playtest: aparência, gesto, efeito, equilíbrio e sensação de ficar preso (usa o estado visual CONGELADO, pode parecer gelo).
- Co-op: prender o convidado provado em 23/12 (seção 0). Em 22/12, por leitura: ele não via nome nem cubos e o vermelho dele não pausava; não reconferido.
- Sem arte (caixa branca): Smoker, Richie, Mr. 5, Dorry, Brogy, Mr. 1, Mr. 3, Wapol, Mr. 9, Bon Clay, Crocodile, Bellamy.
- Não feitos: Buggy imune a corte, Sham roubando espada.
- Testes dos arcos não rodados com a versão final.
- Pelo código (não medido em jogo), o combo básico de Arlong, Hatchan, Chu e Kuroobi (`dano_corpo` 10) passa de 25–35; não alterei.

## 6. Pedidos a outros agentes
- testador-qa: regressão ampla (arcos, alvida, avisos_de_tecnica) e decidir a falha de `test_chefes_e_capangas`.
- desempenho-e-rede: nome do golpe no convidado (prender já feito).
- articulador-de-criaturas: durante a sessão, `class_name Articulacoes` fora do cache quebrou a compilação (`vida_do_npc.gd:79`); o cache foi
  atualizado depois, mas um clone sem abrir o editor volta a quebrar. Sugestão: `preload`.
