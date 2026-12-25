# Plano de correção — bugs dos jogadores de teste (05/12/2026)

Pedido do dono: organizar e montar um plano com as anotações dos jogadores de teste e executá-lo. Cada item tem a causa (confirmada ou
suspeita), a correção e como validar. Ordem: primeiro o que é regra/número (rápido e testável headless), depois o que precisa reproduzir,
por fim o visual (captura em tela oculta).

| # | Anotação | Causa (investigada) | Correção | Validação |
|---|---|---|---|---|
| B1 | Ataques do Gorila-rei matam em qualquer altura | `CombateGorila._ferir` testa só o plano (x,z) (`dentro_disco/faixa` ignoram y) | altura máxima acima do ponto de impacto por golpe (onda no chão ~2,5 m; soco/investida ~3,5 m) | teste: jogador 6 m acima, dentro do disco → sem dano; no chão → dano |
| B2 | Gorila sem regeneração (jogador morre, renasce e volta batendo) | `AnimalDaIlha` não cura fora de combate | fora de combate (voltando/parado, sem alvo vivo perto) por 3 s → cura 20 %/s até cheio; morte do jogador conta | teste: dano → jogador "morre"/sai → vida volta ao máximo |
| B3 | Jogadores abusam de inimigos que não perseguem longe | `CerebroMinePiece`: zona fixa de 28 m da casa, revide também limitado a ela | revide (levou dano) persegue até 70 m da casa (`ZONA_DO_REVIDE`); se o agressor escapar além, o inimigo volta e **se cura por completo** (sem dano "de graça" de longe) | teste: atirar de 40 m → o inimigo vem; fugir a 100 m → ele volta com vida cheia |
| B4 | Vermelho da tela com pouca vida atrapalha | `VisaoDeVida`: dessatura 78 %, escurece 26 %, vinheta até 95 % | reduzir a força (dessatura ~35 %, vinheta ≤ 55 %, centro sempre limpo) | captura + leitura dos parâmetros |
| B5 | Mamaragan (V da Goro) com pouca área perto do Sango | `GoroTempestade.RAIO = 8 m`, raio de cada descarga 2,6 m; o Sango cobre ~13 m | raio 14 m, descarga 3,6 m, mais raios por segundo (mesma densidade), teto por alvo maior | testes da Goro + medição de acertos |
| B6 | Projéteis da Magu com pouco dano (C principalmente) | `C_DANO_METEORO = 8` (teto 87,9); gotas do V 7 | meteoro 18 (teto 150); gota 12 (teto 90) | testes da Magu |
| B7 | Piratas capturados ficam invisíveis | `CapturaDeInimigos._animar_captura` esconde (`visible=false`) e desliga o alvo; se a animação é interrompida o alvo nunca volta; investigar também o tripulante criado | reproduzir em teste; garantir que o tripulante nasce visível e que o alvo é restaurado/removido em qualquer saída | teste headless de captura |
| B8 | Apertar botões durante a aplicação da missão prende o jogador no solo | suspeita: teleporte da conversa/cena com o colisor agachado (meia altura menor) ou repetido | reproduzir (spam de teclas no início da conversa); corrigir a altura do teleporte; rede de segurança: detectar corpo enterrado e subir | teste de spam |
| B9 | Botão de respawn para quem trava na terra | não existe | ação "Destravar" (tecla e botão no menu): volta ao ponto de spawn da ilha atual, com espera curta e sem uso em combate de chefe/cena | teste |
| B10 | Raízes das árvores da Ilha dos Macacos atravessáveis | investigar a colisão das árvores gigantes (malha côncava de face única) | colisão das raízes de verdade (faces dos dois lados ou partes convexas) | teste: andar contra a raiz não atravessa |
| B11 | Luta da Alvida deu tela preta no fim | véu de fade com dois tweens disputando o alfa (saída de 3,8 s ainda correndo quando a chegada clareia) e espera de até 90 s no escuro | um tween só por vez; espera curta com saída garantida (teleporte para o spawn da ilha e véu removido) | teste da missão |
| B12 | Luta da Alvida → combate normal contra boss | hoje é duelo por teclas | Alvida do mod como chefe no convés (barra de chefe, IA do mod, combate normal); vitória = Alvida derrotada; derrota = jogador cai (sem morte real) → mesma penalidade | teste no mapa (vitória e derrota) |
| B13 | Vendedor de cartas na Ilha dos Macacos + recrutador de companheiros | não existem lá | NPC vendedor de cartas (mesma loja da Vila Inicial) e NPC recrutador que vende companheiros (pirata/marinheiro básicos) por moedas | teste de compra |
| B14 | Espadas do Zoro bugando na personalização | a investigar (encaixe no `Torso`) | captura antes/depois; corrigir encaixe | captura |
| B15 | Melhorar as caudas na personalização | caudas presas no `Torso` com posição fixa | captura de todas; corrigir altura/ângulo/escala | captura |
| B16 | Cabelo do jogador pisca | a investigar (sobreposição cabelo×cabeça/chapéu, z-fighting) | captura em movimento; corrigir | captura |

## Decisões declaradas
- B3: perseguição maior só para quem LEVOU dano (revide); quem só viu o jogador continua na zona de casa, para as zonas da ilha não se
  misturarem. Gatilho para revisitar: se os jogadores reclamarem de inimigos atravessando a ilha inteira.
- B9: o "destravar" não funciona durante cena/conversa/luta de chefe (seria fuga da luta); tem recarga de 10 s.
- B12: a derrota não usa a morte real (o jogador não reaparece longe nem perde a ressurreição): a vida chega a 1, a luta termina e a
  penalidade da Alvida (itens não permanentes) continua a mesma.

## Estado
Ver a seção "Execução" abaixo (atualizada a cada item).

## Execução
| # | Feito | Arquivos principais | Validação |
|---|---|---|---|
| B1 | altura máxima por golpe acima do ponto de impacto | `bosses/gorila_rei/combate_gorila.gd` | `test_gorila_rei` |
| B2 | regeneração fora de combate (3 s parado → 20 %/s) | `animais/animal_da_ilha.gd`, `gorila_rei_da_ilha.gd` | `test_gorila_rei` |
| B3 | revide persegue até 70 m; quem escapa faz o inimigo voltar curado | `east_blue/cerebro_mine_piece.gd` | `test_perseguicao_revide` |
| B4 | vinheta mais leve, centro limpo | `visao_de_vida.gd` | fórmula do shader aplicada a uma captura (`art_src/validation/bugs_05_12/vinheta_original_antes_depois.png`): mudança média no centro da tela 0,199 → 0,077 na vida mínima |
| B5 | Mamaragan 14 m, descarga 3,6 m | `goro_mine_piece/goro_tempestade.gd` | testes da Goro |
| B6 | meteoro do C 18 (teto 150), gota do V 12 | `magu/magu_regras.gd` | testes da Magu |
| B7 | recruta usa o modelo visual real; alvo restaurado se a animação de captura sair no meio | `tripulantes/recrutamento.gd`, `navios/tripulante_humano.gd`, `captura/captura_de_inimigos.gd` | `test_recruta_visivel` |
| B8 | teleporte da cena de missão soma a meia altura da cápsula (antes punha o CENTRO no chão: −0,75 m) | `missoes/cena_de_missao.gd` | `test_destravar_e_cena` (falha sem a correção) |
| B9 | "Destravar" (F7 e botão no menu ESC) | `destravar.gd`, `ui/HistoriaHud.gd`, `ui/menu_de_pausa.gd` | `test_destravar_e_cena` |
| B10 | volume convexo das raízes (do corte do tronco desenhado, por faixas de altura) junto do cilindro do tronco; casco calculado uma vez por modelo (20 pontos) | `world/biblioteca_modelos.gd` | `test_raizes_macacos`: 13 tipos × 12 direções, cápsula para na raiz (antes: 6 tipos atravessavam até 2,9 m). Carga da Ilha Inicial 1150 → 1202 ms |
| B11 | um tween de véu por vez; desfecho guardado; véu removido sempre | `alvida/missao_da_alvida.gd` | testes da Alvida |
| B12 | Alvida chefe no convés (barra de chefe, IA do mod); cair do convés = derrota sem morte real | `alvida/missao_da_alvida.gd` | `test_alvida_no_mapa`, `test_alvida_derrota_no_mapa`, `test_alvida_fuzz_e_save` |
| B13 | vendedor de cartas + recrutador (pirata 400, marinheiro 600) na vila dos Macacos | `npcs/loja_do_recrutador.gd`, `npc_da_ilha.gd`, `visual_de_morador.gd`, catálogo, `baseplate.json` | `test_comercio_macacos` |
| B14 | espadas fora da coxa, inclinadas 30° para trás (antes a bainha ficava dentro da coxa e atravessava a perna a cada passo) | `player/detalhes_historia.gd` (`rot` novo no encaixe) | `tools/dev_tests/captura_espadas_caudas.gd` → `art_src/validation/bugs_05_12/antes` e `depois` |
| B15 | caudas saem das costas inclinadas para trás (antes pendiam entre as pernas e sumiam/atravessavam na passada) | idem | idem |
| B16 | 13 cabelos tinham faces exatamente sobre a cabeça (z-fighting = pisca); os vértices a ≤ 3 mm da face vão 4 mm para fora | `player/detalhes_historia.gd` | `medir_cabelo_zfight`: 13 → 0 |

### Decisões e dívidas com gatilho
- Preços do recrutador (400/600) são meus, a confirmar com o dono; ficam só em `loja_do_recrutador.gd`. Gatilho: mudança na economia.
- Teto de dano por golpe na Alvida chefe (igual aos outros chefes do mod).
- Detector automático de corpo enterrado NÃO foi feito: o B8 corrigiu a causa e o Destravar cobre o resto. Gatilho: relato de jogador
  preso num lugar em que o F7 é recusado (cena ou luta de chefe).
- Raízes: um convexo só por árvore cobre também o vão entre duas raízes (o jogador não entra nesse vão). Gatilho: se pedirem para entrar
  entre as raízes, dividir em setores (um convexo por setor).
- Falta playtest humano de tudo; caudas e espadas têm só a aprovação por captura.
