# Ilhas de animais gigantes no East Blue: estudo e plano (estudo-geral, 23/12/2026)

Pedido literal do dono: `docs/agentes/CICLO_DE_MELHORIAS.md:147-169`. Só estudo: código e mapa não foram alterados, Godot não foi aberto.
**CONFERIDO** = abri a página citada. **RESUMO** = só vi o trecho que a busca devolveu. **ADAPTAÇÃO** = escolha nossa. **NÃO CONFERIDO** = sem fonte.
Limite das fontes: a One Piece Wiki (Fandom) recusou a leitura automática (erro 402), e TV Tropes e Sportskeeda também (403). Nada foi contornado:
os links do Fandom aqui são sempre RESUMO. As páginas abertas são da Wikipédia (atual e uma cópia de 2006) e do Daddyjim, um site de fãs. Nenhum capítulo foi lido.

## 1. Estado real

### 1.1 As 4 ilhas do East Blue fora da `JORNADA` (`src/historia/ilhas/ilhas.gd:76-80`; a lista da jornada está em `:102`)
| Ilha | Centro (x, z) e placa | Nível | Quem está no mapa | Já tem chefe ou evento? |
|---|---|---|---|---|
| Ilha do East Blue | (3000, 0), 384 m | 100–340 | cerca de 63 personagens `mp_*` e 3 vendedores | **SIM, 9 fichas de chefe**: Higuma, Alvida, Morgan, Buggy, Kuro, Krieg, Arlong, Smoker, Shanks |
| Acampamento Pirata | (3750, -450), 192 m | 30–60 | 8 piratas na praça, 5 em dois navios, 3 vendedores | Sem chefe. Piratas podem nascer como **capitão com tropa de 5** (`tropa_do_capitao.gd:18`) |
| Acampamento Bandido | (2250, -500), 192 m | 30–60 | 6 bandidos, 3 vendedores | Não |
| Vila Shimotsuki | (3750, 600), 256 m | 100–180 | 3 vendedores e o navio do Mihawk vazio | Não |

- Fonte: contagem das peças de `mapas/historia/baseplate.json` e campo `chefe` de `mapas/east_blue/personagens.json`. Nenhuma das 4 tem `area_animais`.
- Os eventos de bichos ficam só na Dawn (`src/historia/dawn/eventos/`) e nas duas primeiras ilhas (`src/historia/animais/eventos_ilhas/`).
- As 4 não têm `elenco_mp`, e lista vazia quer dizer SEM restrição (`east_blue/spawn_natural_mine_piece.gd:208`): também nascem inimigos soltos nelas.
- **Decisão:** a Ilha do East Blue fica de fora, porque já tem chefes. As outras três recebem um animal cada, sem mudar o terreno.

### 1.2 Como uma ilha nova entra no jogo
1. **Gerador** `tools/mapa_ilha/gerar_ilha_<nome>.gd`, herdando de `gerador_de_ilha.gd` (configuração em `:41-68`; ganchos de altura, solo e peças em `:88-140`).
   Solos prontos: rocha 4, mata 5, deserto 6, neve 9 (`:30-38`). As cores estão em `src/world/relevo_em_blocos.gd:67-76`.
2. **Placa** `baseplate_<id>` e uma linha em `TABELA` (`ilhas.gd:68`): nível, nome, base e mar. **Não entra na `JORNADA`.**
3. **Anexo de mapa** (`var anexo`, `gerador_de_ilha.gd:68`). São 17 de no máximo 24 (`src/world/mapa_arquivo.gd:100`), com teto de 6000 peças e 8 MB por arquivo (`:94-97`).
   O gerador só troca peças do próprio prefixo (`:181`), então **as 9 ilhas cabem em um anexo**, `ilhas_de_animais.json`. NÃO VERIFICADO em execução.
4. **Carga**: peças a menos de 700 m da placa e descarga a 950 m (`streaming_de_ilhas.gd:28-29`). Colisão do relevo e fundo do mar distantes vão para `carga_adiada.gd`.
5. **Bússola**: o vendedor só vende `Ilhas.proxima` (`loja_de_barcos.gd:79,133`). Fora da `JORNADA` ela nunca aponta, como o dono descreveu. Nada a fazer.
6. **Cais**: o gerador cria o píer, e `npcs_do_cais.gd:2-8` põe Barba Negra, vendedor de barcos, recrutador e armeiro. Eles ficam 40 m terra adentro (`:21`): a mini ilha precisa de linha em `DISTANCIA_DO_PIER` (`:31`).
7. **Chegada e renascimento** na borda oeste da placa (`ModoHistoria.gd:1578`): o covil fica a leste ou ao norte, longe dela.
8. **Inimigos soltos**: um `elenco_mp` com id que não existe (ex.: `["nenhum"]`) zera o sorteio (`spawn_natural_mine_piece.gd:207-215`). NÃO VERIFICADO em execução.
9. **Chefe animal**: peça `area_animais`. Hoje só o Gorila-rei nasce (`populacao_de_animais.gd:33-34`), e cada chefe é um `if` com o id (`:145-150`): precisa virar tabela.
   O nível do chefe é o topo da faixa da ilha (`nivel_dos_inimigos.gd:83-84`). XP, moedas e baú já servem a qualquer chefe animal (`ModoHistoria.gd:1672-1682`), que renasce em 300 s (`populacao_de_animais.gd:29`).

### 1.3 Espaço livre
- A grade do fundo do mar é UMA, cobrindo todas as placas mais 600 m (`fundo_do_mar.gd:31`, `relevo_marinho.gd:91-94`): hoje cerca de 4,1 milhões de células de 4 m (conta minha).
  **Regra: ilha nova dentro de x de -256 a 5800 e z de -1274 a 1392.** Assim essa grade não cresce.
- Há dois vazios grandes: oeste (x 0–2000, ao norte e ao sul da Ilha Inicial e dos Macacos) e sudeste (x 4000–5700, z -300 a 1100).
- As posições da seção 3 saíram de um cálculo com três regras: 200 m ou mais entre placas, 120 m ou mais das linhas retas entre paradas da jornada, dentro da faixa acima.
  O pior ponto do mapa passa de 6 para 7 ilhas carregadas ao mesmo tempo. Recifes, naufrágios e zonas de perigo no mar NÃO foram conferidos nesses pontos.

## 2. Ilha dos Animais Raros
- **Posição na história: as versões divergem.**
  - Mangá: capítulo 22, entre o 21 (fim de Orange Town) e o 23 (chegada do Usopp). CONFERIDO: https://daddyjim.com/one-piece/manga-chapter/Chapter-22 e
    https://en.wikipedia.org/wiki/List_of_One_Piece_chapters_(1–186). **A hipótese de memória estava certa para o mangá.**
  - Anime: episódio 18, depois da Vila Syrup (9–17) e antes do Baratie (19). CONFERIDO: https://en.wikipedia.org/wiki/One_Piece_season_1
  - **Decisão:** vale o mangá, como no resto da jornada. A ilha fica em **(4450, -150)**, ao sul de Orange Town e Syrup, com níveis 170–200.
- **Aparência:** ilha de floresta aparentemente vazia, com baús vazios no alto do morro (CONFERIDO, Daddyjim cap. 22). A floresta fechada com um morro alto de topo plano e **cinco**
  baús é RESUMO (https://wiki.sportskeeda.com/one-piece-wiki/island-of-rare-animals-in-one-piece). O Gaimon vive ali dentro de um baú e protege os bichos.
- **Os três chefes existem na obra.** Tamanho, golpes e papel de chefe são do dono ou nossos. Fonte dos três, CONFERIDO: https://en.wikipedia.org/wiki/Gaimon_(One_Piece)

| Chefe do dono | Na obra | Criação do dono ou nossa |
|---|---|---|
| Híbrido urso-tigre | **Mangá**: aparece entre os híbridos sem nome (caps. 22 e 47) | tamanho gigante, agarrão, mordida, modo furioso |
| Híbrido tigre-elefante | **Só no anime**, sem nome | tamanho gigante, golpes com presas e tromba, pisão em área |
| Tartaruga-vaca gigante | **Só no anime**: "giant cattle/tortoise hybrid", a única dos três descrita como gigante | papel de tanque, casco, investida |

- NÃO CONFERIDO: cores, proporções e qual parte vem de qual bicho. O modelador precisa ver o episódio 18 ou pedir a folha de referência ao Codex.
- **Território:** placa de 320 m com o morro no centro. Urso-tigre no bosque norte, tigre-elefante na clareira leste, tartaruga-vaca no brejo sul; chegada livre a oeste.
  Covis a 90 m ou mais um do outro. O chefe já é preso à área e volta quando o jogador sai (`animal_da_ilha.gd:15`), então os três não se juntam.
- **Golpes** (aviso mínimo de 0,6 s; dano 25–35 na escala de 100 de vida, como `combate_javali_rei.gd`):

| Chefe | Altura | Golpe: forma do aviso, aviso em s, dano |
|---|---|---|
| Urso-tigre | 5,0 m | Patada dupla: cone 110°, r 5; 0,7; 26 · Agarrão: linha 7×2,4, prende 1 s; 0,9; 30 · Mordida: disco à frente r 2,6; 0,7; 28 · Fúria abaixo de 45 %: rugido em anel, 1,4 s; depois avisos 20 % mais curtos (nunca abaixo de 0,6 s) |
| Tigre-elefante | 7,0 m | Presas: linha 16×4 com investida; 1,0; 32 · Tromba: cone 150°, r 7; 0,8; 27 · Pisão: disco em si r 7 e, 0,6 s depois, anel 7–11; 1,1; 34 |
| Tartaruga-vaca | 6,0 m (9 de comprimento) | Investida de chifres: linha 18×5; 1,1; 33; se errar, 2,2 s atordoada · Casco: 4 s com 80 % menos dano, termina em giro (disco em si r 7); 0,9; 28 · Queda do casco: disco r 6; 1,2; 35 |

## 3. As demais ilhas
Animais já usados no jogo (consulta ao `mapas/modelos/catalogo.json`): Gorila-rei, Javali-Rei, Lobo-Alfa, Macaco-Alfa, Harpia; bestas do mar bovina, girafa, javali e serpente;
urso, tigre, javali, crocodilo, vaca, ovelha, porco, galinha, cachorro, gato, gaivota, caranguejo, cabra, coelho, cervo, lobo, serpente, sapo, rato, corvo; macaco, gorila, raposa, alce,
búfalo, bisão, lagarto, águia, papagaio, pelicano. Há ainda caranguejos gigantes na fossa (`mar/caranguejos_gigantes.gd`) e o Senhor dos Mares.
**Por isso saíram da lista:** Nola (serpente), Lagarto e Caranguejo de Sandora, bananacrocodilo, Urso Alpinista, Deus da Montanha de Wano (javali), babuíno de Wano, sapo Yokozuna.

| Animal | Bioma, ilha, centro e placa | Altura | Golpes (aviso) | Nível | Mar de origem e fonte |
|---|---|---|---|---|---|
| **Pássaro gigante do cap. 8** | **Mini ilha** com ninho; NOVA; (4300, 300), 128 m (Ilha do Ninho, FEITA 24/12) | 5 m, asa de 12 | rasante (linha) · bicada (disco à frente) · vendaval de asas (cone) | 140–180 | **East Blue**: carregou o Luffy no bico até Orange Town. CONFERIDO: https://daddyjim.com/one-piece/manga-chapter/Chapter-8 (fala em pássaro grande) |
| **Dragão milenar (Sennenryu)** | **Montanhosa**, ninho no pico; NOVA; (4250, 900), 320 m | 8 m, asa de 18 | mergulho (disco no alvo) · cauda (cone 160°) · rajada de asas (linha) · rugido (anel) | 340–400 | **East Blue, só no anime** (arco da Ilha Navio de Guerra, 54–61). Dragão idoso, CONFERIDO: https://daddyjim.com/one-piece/episode/Episode-55 ; ninho a leste do pico, RESUMO: https://onepiece.fandom.com/wiki/Episode_58 |
| **Tricerátops** | **De pedra**, cânion; NOVA; (5650, -600), 256 m (Ilha do Cânion, FEITA 24/12) | 6 m | investida tripla (3 linhas) · chifrada (cone) · pisão (disco em si) | 230–280 | **Grand Line** (Little Garden); o Zoro encontra um. CONFERIDO: https://daddyjim.com/one-piece/episode/Episode-70 |
| **Louva-a-deus gigante** | **Árvores gigantes**; NOVA; (1300, 1000), 384 m | 5,5 m | foice dupla (cone) · bote (linha) · corte em X (2 linhas) | 60–100 | **Grand Line** (selva de Jaya); muito agressivo. CONFERIDO: https://wikipedia2006.classicistranieri.com/en/l/i/s/List_of_One_Piece_animals_626a.html |
| **Escorpião gigante** | **Deserto**; NOVA; (4850, 700), 384 m | 4,5 m, cauda de 8 | pinças (cone) · ferrão (disco no alvo) · emergir da areia (disco no alvo) | 280–340 | **Grand Line** (deserto de Alabasta). CONFERIDO, ep. 100: https://en.wikipedia.org/wiki/One_Piece_season_4 ; surgir da areia (ep. 98, só anime), RESUMO: https://onepiece.fandom.com/wiki/Episode_98 |
| **Lapahn** | **Deserto congelado**, dunas de neve; NOVA; (0, 1200), 320 m (FEITA 24/12) | 5 m | salto esmagador (disco no alvo) · garras (cone) · avalanche (3 linhas) | 100–140 | **Grand Line** (Drum). Coelhos enormes e ferozes, CONFERIDO: https://daddyjim.com/one-piece/manga-chapter/Chapter-135 ; avalanche, RESUMO: https://www.tvtropes.org/pmwiki/pmwiki.php/Recap/OnePieceDrumIslandArc |
| **White Walkie** (hipopótamo lanudo) | **Tundra**; NOVA; (650, 850), 320 m (FEITA 24/12) | 5,5 m | pernas que esticam e pisam (disco no alvo) · mordida (disco à frente) · corrida (linha) | 60–100 | **Grand Line** (Drum). Pelo branco e pernas que se estendem, CONFERIDO: https://daddyjim.com/one-piece/character/Robson |
| **Tiranossauro** | **Giga ilha** de selva; NOVA; (1100, -950), 640 m | 9 m | mordida (cone) · cauda (cone atrás) · investida (linha) · rugido (anel) | 340–400 | **Grand Line** (Little Garden); persegue o Sanji. CONFERIDO: https://daddyjim.com/one-piece/episode/Episode-70 |
| **Komainu gigante** (cão-leão) | **Normal**, temperada; EXISTENTE, Vila Shimotsuki | 5 m | mordida (disco à frente) · bote (disco no alvo) · juba (anel) | 100–180 | **Novo Mundo** (Wano). Quadrúpede que mistura leão, cão e porco e ataca mordendo, CONFERIDO: https://daddyjim.com/one-piece/character/Komachiyo |
| **Besouro-hércules** | **Normal**, tropical; EXISTENTE, Acampamento Pirata | 4 m | chifre (linha) · arremesso para cima (disco à frente) · carapaça (20 % da vida bloqueada) | 30–60 | **Grand Line** (Jaya). Existe como inseto, CONFERIDO na lista de 2006; **gigante é ADAPTAÇÃO** |
| **Leão Gordo** | **Normal**, tropical; EXISTENTE, Acampamento Bandido | 5 m | rolar (linha) · barrigada (disco no alvo) · rugido (cone) | 30–60 | **Filme Strong World** (Merveille). Leão inchado de pernas curtas, juba até o fim das costas, RESUMO: https://onepiece.fandom.com/wiki/File:Fat_Lion.png |

- **Só dois são nativos do East Blue:** o pássaro e o dragão. Os outros vêm de outros mares ou de filme. Explicação sugerida: a carga fugiu de um navio de contrabando de animais (ADAPTAÇÃO).
- Komainu em Shimotsuki: a vila do East Blue foi fundada por gente de Wano (RESUMO: https://wiki.sportskeeda.com/one-piece/shimotsuki-village-in-one-piece). A ligação com o bicho é nossa.
- **Alturas, golpes, níveis e papel de chefe são ADAPTAÇÃO em todas as linhas.** As fontes abertas não dão medidas.
- **Parentesco declarado:** o Lapahn é um coelho e o jogo tem coelho comum; há várias aves e nenhuma gigante. Aceitei os dois por serem criaturas próprias da obra, com luta e aparência diferentes.
  Reserva para o Lapahn, se o dono não gostar: White Walkie no deserto congelado, e a tundra fica sem animal escolhido.
- Nos dois acampamentos os inimigos ficam na praça central: o covil vai para o canto oposto, com raio de 25 m. Confirmar que cabe entre barraca, morro e árvores.

## 4. Reaproveitamento
**Corpos.** `tools/blender/animais_dawn.py` desenha em blocos e cria os clipes. Modelo NOVO para cada chefe; `dawn_animal_*` e `fauna_*` são aparência protegida.
| Molde | Onde | Serve para |
|---|---|---|
| `quadrupede` + `clipes_quadrupede(pesado)` | `animais_dawn.py:208`, `:778` | os 3 da Ilha Rara, tricerátops, White Walkie, komainu, leão |
| `ave` + `clipes_ave` | `:245`, `:799` | pássaro; dragão (acrescentar patas e cauda) |
| `saltador` + `clipes_saltador` | `:604`, `:819` | Lapahn |
| `esp_caranguejo` + `clipes_caranguejo` | `:684`, `:862` | escorpião, louva-a-deus, besouro (faltam cauda e foices) |
| `clipes_bipede` | `animais_ilhas.py:56` | tiranossauro (falta cauda) |
| `clipes_serpente` | `animais_dawn.py:837` | ondulação de tromba e caudas longas |

Juntas (joelho, cotovelo, ponta de asa) entram sozinhas se os ossos tiverem os nomes de `OSSOS` (`src/anim/articulacoes.gd:371`). **Tromba, mandíbula e cauda não**: pedem ossos próprios nos clipes.

**Golpes**
| Peça | Onde | Uso |
|---|---|---|
| `AvisoVermelho`: disco, anel, faixa, cone e o teste "está dentro" | `bosses/gorila_rei/aviso_vermelho.gd:80-124`, `:167-184` | todos |
| Investida com atordoamento quando erra | `dawn/eventos/combate_javali_rei.gd:190`, valores em `:19-26` | presas, tricerátops, tartaruga-vaca |
| Pulo no alvo, arremesso, fúria | `bosses/gorila_rei/combate_gorila.gd:391`, `:434`, `:290` | Lapahn, komainu, leão, urso-tigre |
| Voo, rasante, vendaval | `bosses/harpia/combate_harpia.gd`, `voo_harpia.gd`, `tornado_vendaval.gd` | pássaro, dragão |
| Golpes como DADOS e o efeito de prender | `east_blue/golpes_de_chefe.gd:28`, `executor_de_golpes_de_chefe.gd:290` | formato da tabela; o executor exige `PersonagemMinePiece` (`:25`), **não roda em animal** |
| Paralisia de chefe | `animal_da_ilha.gd:306`, `:361` | já herdada |

- **Falta no co-op:** Gorila-rei e Javali-Rei não chamam `EspelhoDeEntidades.difundir_aviso` (busca sem resultado nos dois arquivos). O código indica que o **convidado não vê o vermelho** deles.
- **Decisão:** um `combate_de_fera.gd` único para `AnimalDaIlha`, lendo uma tabela `golpes_de_fera.gd` com os mesmos campos de `GolpesDeChefe`, e difundindo o aviso.
  Benefício: 14 chefes sem 14 cópias de 280 a 560 linhas. Futuro: animal novo vira modelo, linha de tabela e área no mapa. Manutenção: regra de aviso e dano num lugar só.
  Extensão: golpe raro entra como função nomeada na tabela. Custo: um executor e o registro por tabela. Risco: ficar genérico demais.
  **Gatilho:** se um chefe pedir mais de 2 funções só dele, ganha script próprio. Gorila-rei e Javali-Rei não migram agora: já funcionam.

## 5. Peso
**Já medido**
| O quê | Número | Onde |
|---|---|---|
| Memória com carga por distância | 1700 → 1145 MB; 43 mil → 20,6 mil nós | `docs/CARGA_DO_MODO_HISTORIA.md:87` (11 ilhas na época) |
| Mapa completo, tudo carregado | cerca de 3,5 GB, headless | citado em `CICLO_DE_MELHORIAS.md:153`; não achei o registro da medição |
| Acrescentar uma ilha de 512 m | montar em 133–135 ms; cerca de +0,25 s na abertura; ~8 s uma vez, para refazer o cache do fundo | `docs/SHELLS_TOWN_PLANO.md:55-60` |
| Montar ilhas pequenas (testes headless) | Bandido 164 peças, 71 ms; Shimotsuki 367, 78 ms; Little Garden 540, 155 ms | linhas `[Ilhas]` em `.cache_testes/` |
| Evento com chefe animal | 42 ms num único quadro ao nascer o Javali-Rei | `docs/DAWN_FAUNA_E_EVENTOS_PLANO.md:148-151` |
| 80 NPCs com vida, juntas e golpes | 0,84–0,92 ms por quadro (teto de 1 ms) | `docs/ARTICULACOES.md:69` |
| Luta no acampamento do East Blue | 24 ms de média, 26 no pior quadro | `docs/DESEMPENHO_PASSOS_DE_FISICA.md:41` |

| Ilha dos Animais Raros montada (23/12, headless, só com o urso-tigre: 380 peças) | 403 ms, +14,5 MB, +2961 nós | `tools/dev_tests/test_ilha_animais_raros.gd` |

**Falta medir:** memória por ilha nova (relevo sempre carregado e peças montadas); a giga ilha de 640 m, 56 % maior em área que a maior atual (512 m); FPS com GPU; 7 ilhas carregadas no pior ponto; 3 chefes vivos na mesma ilha.
Um chefe voxel pesa pouco: Gorila-rei tem 1188 triângulos e 346 KB, Javali-Rei 636 e 115 KB. O custo está no relevo e nas árvores. **Teto sugerido:** 400 peças por ilha, 700 na giga.

## 6. Ordem de construção
Cada lote passa em `test_compila` e no teste próprio, e fecha com "falta playtest". Medir memória antes e depois com o mesmo comando, um Godot por vez.
| Lote | Entrega | Pronto quando |
|---|---|---|
| **0. Base** | registro de chefes por tabela, `combate_de_fera.gd`, aviso no co-op | um animal de teste usa disco, cone, linha e anel; acerta dentro e não fora; aviso ≥ 0,6 s; convidado recebe o aviso em 2 processos; Gorila-rei e Javali-Rei seguem verdes |
| **1. Ilha dos Animais Raros** (só terreno e urso-tigre) | ilha, cais, Gaimon e 1 chefe | chega de barco, a bússola não aponta, o chefe nasce, não sai da área, usa os 4 golpes e dá XP e baú; memória e montagem anotadas aqui |
| **2.** | tigre-elefante e tartaruga-vaca | os 3 vivos nunca perseguem o jogador ao mesmo tempo; casco reduz o dano; investida errada atordoa |
| **3. Ilhas que já existem** (FEITO 24/12, falta playtest) | komainu, besouro, leão | contagem de peças antigas idêntica antes e depois; covil livre; piratas e bandidos não entram na luta |
| **4. Pequenas** | mini ilha (pássaro) e pedra (tricerátops) | trio do cais com chão na mini ilha; pássaro sempre alcançável em alguma janela |
| **5. Frio** | tundra (White Walkie) e deserto congelado (Lapahn) | reusa o solo de neve; as duas se distinguem numa captura |
| **6. Quente e mata** (FEITO 24/12, falta validador e playtest) | deserto (escorpião) e árvores gigantes (louva-a-deus) | árvores gigantes dentro do teto de peças e com colisão no tronco |
| **7. Grandes** (NO MAPA 24/12, regressão em curso) | montanhosa (dragão) e giga ilha (tiranossauro) | só depois das medidas dos lotes 1 a 6; se a giga custar mais que o dobro da ilha de 512 m, reduzir para 512 m |

**Giga ilha mantida em 640 m (24/12).** Montagem 322 ms de média (554 peças), contra 303 ms da Dawn (726) e 553 ms de Shells Town (641), as duas de 512 m.
O relevo tem 117 mil faces contra 55 mil de Shells Town (2,1×). GATILHO: se o FPS cair nela na placa do dono, reduzir para 512 m (`meia = 256` em `gerar_ilha_gigante.gd`).

**Primeira ilha recomendada: Ilha dos Animais Raros.** Os chefes já foram definidos pelo dono, a ilha é do East Blue na obra e usa o molde quadrúpede, o mais pronto.
Começar com um chefe só mostra o custo real antes de multiplicar por onze ilhas.

## 7. Pendências
- Folhas de referência no Codex para os 14 bichos; as cores não foram conferidas em imagem.
- O jogador precisa de uma pista sem bússola. SUGESTÃO: boato do vendedor de barcos ou cartaz com a silhueta do bicho. Não faz parte do pedido.
- O dono ainda não confirmou os três híbridos na mesma ilha. A alternativa, um por ilha, pede duas ilhas a mais.
