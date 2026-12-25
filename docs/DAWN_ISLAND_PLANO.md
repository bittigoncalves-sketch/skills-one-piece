# Dawn Island — 3ª ilha refeita como início da jornada do Luffy (plano de 03/12/2026)

Pedido do dono (03/12/2026): "pesquisar [a história] de One Piece e, em conjunto com o Codex, desenvolver o jogo a partir da
jornada do Luffy desde a primeira ilha; o objetivo atual é descobrir as características da primeira ilha e replicá-la;
o responsável pelas imagens de alta qualidade para modelagem é o Codex."

Respostas às perguntas de alinhamento (mesmo dia):
- **Qual ilha:** Dawn Island **completa** (Vila Foosha, Monte Colubo, Gray Terminal, Reino de Goa).
- **Onde entra:** **refazer a 3ª ilha** (`Ilhas.COMERCIO`, hoje a Vila de Comércio em (2250, 0)) e **contar a jornada a partir dela**.
- **Fonte:** **mangá/anime** (não as light novels).

Divisão: **Codex = só imagens** em `art_src/references/dawn_island_codex/` (e texturas finais em `assets/textures/dawn_island/`).
**Claude = pesquisa, mapa (gerador), Blender, Godot, NPCs, missões, testes.**

---

## 1. O que a pesquisa confirmou (fonte: mangá cap. 1 e 582–588; wiki/arquivos de fãs citando os capítulos)

Legenda: **[C]** confirmado em mais de uma fonte · **[M]** de memória do mangá/anime, conferir nos capítulos antes de fixar ·
**[A]** só no anime / adaptação.

### Visão geral
- Ilha do **East Blue**, pertence ao **Reino de Goa** (o poder político da ilha). [C]
- Quatro regiões: **Vila Foosha** (sul, litoral, campos calmos), **Monte Colubo** (montanha baixa e muito arborizada atrás da vila),
  **Floresta do Meio / Midway Forest** (entre o Colubo e o Gray Terminal), **Gray Terminal** (lixão fora do muro de Goa) e o
  **Reino de Goa** (cidade murada). [C]
- Posição relativa: Foosha ao **sul** do Colubo e um pouco afastada da base; Gray Terminal ao **norte**, junto ao muro de Goa. [C, fontes
  divergem no detalhe — conferir com o mapa do cap. 583]

### Vila Foosha ("Vila dos Moinhos")
- Vila **portuária pequena e rural**: casas de **madeira rústica**, **cais** e **alguns moinhos de vento**. [C]
- **Moinho no centro** é o marco do plano de abertura do cap. 1. [C (arquivo de fã)]
- **Partys Bar** da **Makino** (onde Shanks e o bando bebem; Luffy perde o chapéu e ganha o chapéu de palha aqui). [C]
- **Prefeito Woop Slap** (contra a ideia de piratas). Banca de peixe do **Gyoru**. [C]
- Colinas verdes e gramado com vista para o mar; telhados coloridos/pastéis, muros brancos. [M]
- O **Senhor dos Mares** (Lord of the Coast, Rei dos Mares) vive no mar perto da vila: engoliu o bandido Higuma e arrancou o braço
  esquerdo do Shanks; 10 anos depois o Luffy o derrota com Gomu Gomu no Pistol ao zarpar (cap. 1). [C]
- Luffy parte num **bote pequeno com um barril**, do cais da vila. [M]

### Monte Colubo
- Montanha **baixa**, **floresta densa**, animais perigosos (feras gigantes: ursos, tigres, crocodilos, javalis) e **bandidos**. [C]
- **Casa da Curly Dadan** (bando de bandidos que cria Ace e Luffy). [C]
- **Casa na árvore** dos três irmãos e o **juramento dos copos de sakê** (cap. 585, "Brothers' Sake Cups"). [C nos títulos; local exato M]
- **Penhasco/mirante** de onde se vê o mar e o túmulo/marco do Sabo e do Ace (pós-timeskip). [M]

### Gray Terminal
- **Lixão fora do muro principal** de Goa, onde vai todo o lixo do reino; pobreza, crime, doença; os moradores **não são cidadãos**.
  Inspirado em Smokey Mountain (Manila). [C]
- Esconderijo do Ace no Terminal (cap. 583). Pirata **Bluejam** e o incidente **Porchemy** (cap. 584). [C]
- O reino **incendeia o Terminal** para impressionar um Dragão Celestial (cap. 586–587); Exército Revolucionário salva moradores. [C]

### Reino de Goa
- Cidade **murada e dividida por classe**: **High Town** (nobreza, luxo), **Middle Town** e **Edge Town** (decadente, gangues). [C]
- O Sabo é nobre de High Town; zarpa num barco próprio e é atingido pelo tiro do Dragão Celestial (cap. 588, "Sabo's Ocean"). [C]

### Clima e luz
- Clima **temperado e ensolarado** do East Blue; céu claro, mar azul-turquesa no raso. [M]

## 2. Fontes consultadas

- One Piece Wiki (Fandom) — Foosha Village, Dawn Island, Goa Kingdom, capítulos 583 e 588 (vistas pelos resumos de busca; a leitura
  direta foi recusada pelo site, HTTP 402).
- Grand Line Archives — Foosha Village; Sportskeeda Wiki — Mt. Colubo e Dawn Island; Wikipedia — lista de capítulos.
- **Pendente:** conferir no mangá os capítulos 1, 582–588 e o mapa da ilha (posições e silhuetas) antes de fixar o layout final.

## 3. Proposta de layout (a confirmar com o dono)

Espaço livre em volta de (2250, 0): Ilha dos Macacos acaba em x≈1628, East Blue começa em x≈2808, acampamento bandido acaba em
z≈−404, Vila Foosha do Mine Piece começa em z≈504. **Cabe uma placa de 512 × 512 m** (4× a atual) com mar entre as ilhas.

Orientação: **sul (+z) = mar e Vila Foosha; norte (−z) = Goa**. Coordenadas locais (centro da placa = (0, 0)).

| Zona | Centro aprox. | Conteúdo | Relevo |
|---|---|---|---|
| Vila Foosha | (0, +170) | moinho central, Partys Bar, casa do prefeito, banca do Gyoru, casas de madeira, cais com bote | plana, colinas suaves até 6 m |
| Campos e colinas | (±120, +120) | gramado, moinhos isolados, cercas, trilha para o Colubo | ondulado |
| Monte Colubo | (0, 0) | floresta densa, casa da Dadan, casa na árvore, mirante, feras | montanha até ~45 m |
| Floresta do Meio | (0, −110) | mata mais baixa, trilha | descida |
| Gray Terminal | (0, −170) | montes de lixo, barracos, esconderijo do Ace | plano irregular |
| Reino de Goa | (0, −225) | muro com portão; Edge Town junto ao muro, High Town no alto (fase 2) | platô |
| Mar do Senhor dos Mares | ao sul do cais | encontro/luta de saída | — |

Fases sugeridas (para caber em entregas verificáveis):
1. **Fase A:** relevo da ilha inteira + Vila Foosha completa + trilha ao Colubo (marcos: moinho, Partys Bar, cais).
2. **Fase B:** Monte Colubo (Dadan, casa na árvore, feras) + Floresta do Meio.
3. **Fase C:** Gray Terminal + muro/portão e Edge Town de Goa. High Town como silhueta vista de fora.
4. **Fase D:** história jogável (missões do início da jornada, Senhor dos Mares na saída).

## 4. Imagens pedidas ao Codex (`art_src/references/dawn_island_codex/`)

Estética própria do jogo (blocos/voxel legíveis, acabamento Ope — ver `design-padrao-ope`), **não** cópia de quadros do anime.
Prioridade: Fase A primeiro.

| # | Arquivo | Conteúdo |
|---|---|---|
| A1 | `dawn_mapa_conceito.png` | mapa ilustrado de cima com as 6 zonas da tabela acima |
| A2 | `foosha_vista_geral.png` | vista em 3/4 da vila: moinho central, bar, cais, colinas, Colubo ao fundo |
| A3 | `foosha_moinho_tres_vistas.png` | moinho central: frente, perfil, costas, escala humana |
| A4 | `foosha_partys_bar_tres_vistas.png` + `foosha_partys_bar_interior.png` | bar da Makino por fora e por dentro |
| A5 | `foosha_casas_variantes.png` | 4–6 casas de madeira (prefeito incluso) em vistas ortográficas |
| A6 | `foosha_cais_e_bote.png` | cais, banca de peixe, bote com barril |
| A7 | `dawn_paleta_materiais.png` + `assets/textures/dawn_island/*.png` | tiles 16/32 px: grama, terra, madeira, telha, pedra, pano do moinho |
| B1 | `colubo_vista_geral.png`, `colubo_casa_dadan_tres_vistas.png`, `colubo_casa_na_arvore.png` | Fase B |
| C1 | `gray_terminal_vista.png`, `goa_muro_portao_tres_vistas.png`, `goa_edge_town_casas.png` | Fase C |
| D1 | `senhor_dos_mares_tres_vistas.png` | Fase D |

Cada folha: fundo neutro, vistas alinhadas, régua de escala em metros, sem texto dentro do desenho além de rótulos de vista.
Ao terminar cada lote: `LEIA-ME.md` na pasta + mensagem pela ponte.

## 5. Decisões do dono (03/12/2026)

- **Placa 512 × 512 m** em (2250, 0). Medir FPS depois de gerar (gatilho: se cair abaixo das outras ilhas, reduzir a densidade da floresta).
- **Lojas da Vila de Comércio passam para a Foosha** (comida, frutas, armeiro, ferreiro, pescador, barcos); **o Buggy sai** (cânone: Orange Town, depois).
- **`ilha_vila_foosha` do Mine Piece é removida** do mapa e do cadastro (backup do mapa guardado pelo gerador).
- **Continua sendo a 3ª ilha**: liberada pelas 5 missões da Ilha dos Macacos, como hoje; a jornada canônica começa nela.
  O id interno `ilha_vila_comercio` / `Ilhas.COMERCIO` é mantido para não quebrar saves e o desbloqueio; só o nome exibido muda para "Dawn Island".

## 6. Estado (checkpoint)

**03/12/2026 — Fase A (layout) construída no mapa; arte provisória.**
- Gerador: `tools/mapa_ilha/gerar_ilha_dawn.gd` (prefixo `dw_`, idempotente, backup em `art_src/backups/mapa_historia/baseplate_antes_dawn_*.json`).
  Substituiu `gerar_ilha_vila_comercio.gd` (removido; está no git) e apaga as peças `vc_` e a ilha `ilha_vila_foosha` do Mine Piece (377 peças).
- Relevo 512 × 512 com **costa irregular** (o mar entra até 55 m pela borda; costas do cais e de Goa protegidas), Monte Colubo até 24,3 m,
  platô de Goa (+4 m) atrás do muro. Solo: mata no Colubo e na Floresta do Meio, terra nas trilhas/zonas, rocha em Goa, areia na costa.
- Zonas: praça do moinho (moinho, Partys Bar provisório = `fantasy_inn`, casa do prefeito), mercado com as 4 lojas da antiga vila,
  casas, fazenda, cais com pescador e vendedor de barcos + píer ao sul; Dadan, casa na árvore, Gray Terminal (barracos + 58 peças de lixo),
  muro de Goa (26 segmentos + portão) e Edge Town. **Sem chefes.**
- Vegetação: `decorar_ilhas.gd` ganhou o campo `regiao` por grupo; estilo `baseplate_comercio` = 479 peças (mata do Colubo, jardins da Foosha).
- Nome exibido "Dawn Island" (`Ilhas.TABELA`, texto da bússola na entrega de missão); id `ilha_vila_comercio` mantido.
- Validação: `test_liberacao_comercio` 0 falhas (atualizado: peças `dw_`, nenhum `mp_`, sem restos), `test_decoracao_ilhas` 0 falhas
  (mínimo de 250 para a Dawn), `test_suna_v_outra_ilha` 0 falhas (carrega a história real; a ilha aparece nas caixas).
  Planta de cima gerada dos dados: `tools/dev_tests/planta_ilha_dawn.gd` → `art_src/validation/dawn_island/planta.png`.
- **NÃO validado:** vista 3D no jogo (captura abre janela; pedir ao dono), FPS da ilha com 479 peças de vegetação
  (gatilho: abaixo do East Blue ~45 FPS → reduzir a mata), orientação do píer (giro 180° por suposição), andar pela ilha.
**03/12/2026 — lote A do Codex recebido e modelado.**
- `tools/blender/construcoes_dawn.py` (reaproveita o construtor de `casas_vila.py`): `dawn_moinho` (torre de pedra em faixas, varanda a 6 m,
  telhado de musgo, mó e sacos dentro; pás no objeto `Helice` com origem no eixo, giro de 45° aplicado nos vértices para a loja medir certo),
  `dawn_partys_bar` (oitão caiado, toldo listrado, placa, varanda; balcão, banquetas, mesas), `dawn_casa_prefeito` (telhado azul, mansarda,
  jardim cercado) e `dawn_banca_gyoru`. Prévias: `art_src/validation/dawn_island/construcoes/`. Registro: `tools/mapa_ilha/registrar_construcoes_dawn.gd`.
- O gerador usa esses modelos em tamanho natural (largura 0); casas comuns seguem `vila_casa_*` (arte própria da vila inicial).
- Pedido ao Codex (#441): letreiro `placa_partys_bar.png` + lote B (Colubo: vista, casa da Dadan, casa na árvore).
**03/12/2026 — letreiro + lote B modelados; captura 3D real.**
- Letreiro do Codex no Partys Bar em painel 2,8 × 0,7 m (4:1, proporção da textura; `uv_norm` mostra a textura inteira uma vez).
- `dawn_casa_dadan` (paliçada pontuda, puxado com pano, telhado remendado, mesa do bando, camas, baú) e `dawn_casa_arvore`
  (tronco com raízes, plataforma a 4,5 m, cabana, escada de corda `Escada_b/_t`, copa em blocos, bandeira dos três copos) no mapa.
- `CasasInterativas` liga também `dawn_*` (antes só `vila_*`: portas/cadeiras dos modelos novos ficariam paradas) e gira a `Helice`.
- Teste `test_construcoes_dawn` (6 modelos, loja, colisão, peças interativas, hélice girando em Z, presença no mapa): 0 falhas.
  `test_casas_interativas` 82 ✅ e `test_casas_voxel_interior` 19/0 seguem sem falhas.
- Captura 3D real SEM janela (weston headless + Xwayland :98 + Vulkan lavapipe; ver memória vila-inicial): praça, mercado, Gray Terminal e
  Edge Town conferidos. A câmera da captura usava y fixo e ficava dentro do Colubo (Dadan/árvore): agora mede o chão por raio.
  FPS da captura (~20) é do renderizador por software — NÃO serve de medida de desempenho.
- **Próximo:** revisar a 2ª captura; aprovação visual do dono; lote C/D com o Codex; Fase B (animais do Colubo, NPCs Dadan/Makino/Woop Slap).

## 7. Aprimoramento (pedido do dono, 03/12/2026)

Pedido: Makino no Partys Bar vendendo bebidas; portas e janelas do BAR sempre abertas (as das outras casas continuam interativas);
missão do bandido que invade o bar quebrando tudo, resolvida num duelo de velho oeste; continuar a ilha; animais quadrados (Minecraft) no Blender.

Decisões (respostas do dono):
- **Bandido = Higuma** (nome canônico do cap. 1; o dono escreveu "Higuruma"). **A Makino dá a missão**; ele entra no bar quebrando mesas
  e garrafas e o duelo é na frente do bar.
- **Duelo:** cada um com uma arma. No início aparece um **Z enorme**: apertar **N vezes, N sorteado entre 3 e 10 e escondido**; cada aperto
  treme a tela; **limite 2 s**. **Z falho = morte**. Z certo → **câmera lenta** e o jogador tem **1,5 s reais** para **clicar no Higuma**
  (mira com o mouse; errar o clique gasta o tiro). Perder = **morte instantânea + renascer**; a missão volta e tem de ser feita de novo.
- **Animais quadrados:** feras do Colubo (urso, tigre, javali, crocodilo — hostis), fazenda da Foosha (vaca, ovelha, galinha, porco — mansos)
  e bichos da vila (cachorro, gato, gaivota).

### 7.1 Desenho da implementação (03/12/2026)
- **Bar aberto:** `CasasInterativas.SEMPRE_ABERTOS = ["dawn_partys_bar"]` — as folhas entram com alvo fixo "aberta"; as outras casas seguem abrindo por perto.
- **Makino** (`npc_makino`, atrás do balcão; posição calculada no gerador a partir da peça do bar): `LojaDoBar` herda a conversa de missão e acrescenta
  `Provisoes.BEBIDAS_DO_BAR` (leite, suco, água e o **saquê**, item novo com modelo voxel próprio).
- **Missão `o_bandido_higuma`** (tabela `missoes.gd`, ilha Dawn, Makino dá e recebe). Aceita → marcador no ponto do duelo, em frente ao bar →
  ao chegar: cena (Higuma entra no bar quebrando mesas e garrafas: estilhaços, tremor e estrondo) → duelo.
- **Duelo** (`src/historia/dawn/`): `RegrasDoDueloOeste` (lógica pura, testável: N ∈ [3,10] escondido, 2 s para o Z, 1,5 s REAIS para o tiro,
  primeiro clique vale), `HudDoDueloOeste` (Z enorme que pulsa a cada aperto, mira no mouse), `MissaoDoHiguma` (orquestrador: trava/câmera/
  câmera lenta `Engine.time_scale = 0,2`/limpeza idempotente, no molde da `MissaoDaAlvida`). Acerto = clique dentro do retângulo de tela do corpo
  do Higuma (não depende de camada de física).
- **Derrota:** o Higuma atira; morte pelo caminho normal (`die_and_respawn`) com `ao_morrer = MorteDoJogador.iniciar` só nessa chamada
  (**pula a reanimação do coração**: é morte instantânea) e o registro da missão é apagado → volta a "disponível" na Makino.
- **Vitória:** `contar_abate("higuma")` → missão pronta → entregar à Makino (3000 XP + 300 moedas, a calibrar).
- **Interrupção:** nada do duelo é salvo; fechar o jogo no meio deixa a missão aceita e a cena recomeça ao voltar ao ponto.

### 7.2 Checkpoint (03/12/2026, aprimoramento)
Feito: bar sempre aberto; Makino atrás do balcão (missão + leite/suco/água/**saquê**, item novo com modelo voxel); missão `o_bandido_higuma` com cena
e duelo (src/historia/dawn/); 11 animais quadrados (tools/blender/animais_dawn.py → `dawn_animal_*`, registrados por
tools/mapa_ilha/registrar_animais_dawn.gd, 14 áreas no gerador). Ordem de regeração: Blender → registrar → gerar_ilha_dawn → decorar_ilhas --so=comercio.
Testes: test_missao_do_higuma, test_animais_dawn (novos) + regressão (construções, casas, alimentos, missões, NPC no mapa, liberação, decoração,
animais voxel — este com isenção de "voxel nativo" para o Gorila-rei e os dawn_animal). `test_animais` já falhava antes (contagens antigas).
Codex: azulejos 16×16 dos animais pedidos (#447), opcionais. Falta: playtest do duelo e dos animais; calibrar prêmio/fichas.

### 7.3 Checkpoint (03/12/2026, 2ª rodada — pedidos após o 1º playtest)
- **Casas elevadas**: os modelos `dawn_*`/`vila_*` têm embasamento de pedra que desce 0,6–0,9 m abaixo do z=0 do Blender para ficar ENTERRADO;
  o gerador apoiava o FUNDO do modelo no chão (+ usava o relevo suave, mas o jogo desenha o relevo em meios blocos de 0,44 m). Agora: origem no
  chão VISÍVEL médio (`_chao_visivel` = `RelevoEmBlocos.altura`). Teste: tools/dev_tests/medir_base_das_casas_dawn.gd (pé da porta +0,29/+0,30 m).
- **Duelo**: Z em 5 s; cartão "DUELO" (passos + regra da morte, 4,5 s), ordem "APERTE Z SEM PARAR!" / "CLIQUE NO HIGUMA!" e barra de tempo.
- **Higuma pela referência do anime** (art_src/references/higuma/, MyAnimeList): duelo = peças novas (tools/blender/higuma_visual.py: cabelo longo
  com coque, bigode fino + cavanhaque, peito aberto com contas laranja) + sobretudo bordô (peças só de NPC: `EXCLUSIVAS_DE_NPC` em
  aparencia_historia.gd). Raid (`mp_higuma`) = pele recolorida (tools/mine_piece/gerar_skin_higuma.py) + as mesmas peças 3D (uniformes_faccoes.gd).
- **Falhas que já existiam**: test_uniformes_faccoes (14, iguais com o arquivo original) e test_moradores_quadrados (tamanho 2,05 m de TODOS os NPCs
  com a escala 1,37 do Modo História — faixa do teste desatualizada).
- Falta: playtest do duelo novo; aprovação visual do Higuma (capturas higuma_*.png e higuma_raid_*.png em art_src/validation/dawn_island/).

### 7.4 Estrada + cavalo da Makino (03/12/2026)
Pedido: "estrada ligando as construções e atravessando a ilha; após a missão a Makino concede um cavalo temporário". Decisões do dono:
cavalo **enquanto estiver na Dawn**; longe demais → **volta ao amarradouro ao lado do bar**; estrada **terra batida + calçada de pedra em Goa**.
- **Estrada** (`gerar_ilha_dawn.gd`): `CAMINHOS` = espinha píer → cais → praça → Colubo → Dadan → Floresta do Meio → Gray Terminal → portão →
  Edge Town + ramais (mercado, casas, fazenda, casa na árvore, chegada oeste). Curva Catmull-Rom a cada 2 m (`curva_da_estrada`), 6 m de largura,
  leito suavizado (±12 m) com **rampa máxima 0,28 m / 2 m** (passada ida + volta, média), interpolado ao longo do segmento, ramais presos à
  altura da espinha nos cruzamentos. `_conferir_estradas` avisa estrada cortando construção (0); o lixo do Gray Terminal não cai na estrada.
- **Solos novos** `estrada` (7) e `calcada` (8) em `TerrenoDoMapa.SOLOS`; `RelevoEmBlocos` guarda cor própria deles e `topo_especial(k)`;
  `GeradorDeRelevo` põe TERRA / PEDREGULHO no topo (as outras ilhas não mudam: cor única). Decoração evita 7/8.
- **Amarradouro** `dawn_amarra_cavalo` (construcoes_dawn.py, registrado) ao sul do Partys Bar.
- **Cavalo** `src/historia/dawn/cavalo_da_makino.gd` (`CavaloDaMakino`, ligado no ModoHistoria): existe se `o_bandido_higuma` = ENTREGUE e o
  jogador está na Dawn; `horse` parado no amarradouro (`CavaloAmarrado` não passeia/segue); Y monta (montaria existente); > 70 m e sem
  cavaleiro → volta ao amarradouro; fora da Dawn some (nunca debaixo do jogador). Não é pet: sem save, sem vaga.
- Testes: `test_cavalo_e_estrada_dawn` 0 falhas (degrau máx. 0,44 m na espinha, topo terra/pedregulho, ciclo do cavalo); regressões da Dawn 0.
  Já falhavam: `test_subir_degrau` (2, iguais sem a mudança); `test_ilhas_mine_piece` (27/30 vendedores — não investigado, nada de NPC mudou).
- Capturas: art_src/validation/dawn_island/estrada_*.png. Falta: playtest montado; FPS não medido (o topo especial custa uma consulta por coluna).

### 7.5 Cena do Higuma: reação da Makino, bala e morte (03/12/2026)
- Chegada: a câmera corta para a Makino atrás do balcão (`_enquadrar_makino`) em duas falas (susto; "não queremos confusão"), volta à porta
  para as respostas do Higuma; ela pede ajuda na quebradeira.
- Vitória: a bala (`_criar_bala`, chumbo + rastro curto + luz) voa do cano ao peito em 1,6 s REAIS com `Engine.time_scale` 0,05 e a câmera
  atrás/ao lado dela; no impacto o tempo volta, clarão e respingo, e a câmera corta para o plano lateral da morte (`_camera_da_morte`, aproxima
  devagar). Morte em 3 tempos (`_derrubar_higuma` → Tween): tranco + pistola caindo, cambaleia com a mão no peito, cai de costas + poeira.
  A câmera fica até o fim da queda +1,4 s (teto no relógio do jogo). O abate conta no clique (progresso não depende da cinemática).
- Teste `test_missao_do_higuma` 0 falhas (bala em câmera lenta, câmera a 0,9 m da bala, Higuma no quadro, queda > 80°).
  Capturas `art_src/validation/dawn_island/tiro_*.png` (`capturar_tiro_higuma.gd`). Na tela oculta cada quadro leva ~0,5 s (renderizador de
  software, igual antes do tiro): os tempos da captura não valem como medida. Falta: playtest; derrota segue sem câmera da bala.
