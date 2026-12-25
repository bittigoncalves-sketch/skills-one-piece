# 3ª ilha — Vila de comércio (plano de 02/12/2026; CONSTRUÍDA no mesmo dia — ver "Estado")

> **Substituído em 03/12/2026:** a 3ª ilha virou a Dawn Island (docs/DAWN_ISLAND_PLANO.md). As lojas desta vila foram para a Vila Foosha; o Buggy saiu. Fica como histórico.

Pedido do dono (02/12/2026): "projetar a terceira ilha, uma vila de comércio, quando o jogador terminar as missões da ilha dos macacos
exceto por matar o chefe, a qual não deve ser uma missão obrigatória". Respostas dele às perguntas de alinhamento: o comércio é **lojas e
economia** (não estaleiro/porto como foco); entregar agora = **plano** (esta nota), sem construir a ilha.

Ordem das ilhas da campanha: 1ª Ilha Inicial, 2ª Ilha dos Macacos, **3ª Vila de comércio (esta)**, 4ª Arlong Island (já construída:
`tools/mapa_ilha/gerar_ilha_arlong.gd`, `docs` abaixo). As ilhas do East Blue / Mine Piece (id `ilha_east_blue`, Marinha, acampamentos, Foosha,
Shimotsuki, Water Seven, Wano, Shandora) seguem cadastradas e fora desta ordem narrativa.

## Estado (02/12/2026, depois das respostas do dono)

Respostas: (1) liberar = **apontar com a bússola** (sem barrar); (2) **o único chefe que nasce nesta ilha é o Buggy**; (3) **construir agora**.
- **Construída:** `tools/mapa_ilha/gerar_ilha_vila_comercio.gd` (prefixo `vc_`, `baseplate_comercio`, `Ilhas.COMERCIO`): praça com NPCs de provisões, frutas,
  armeiro e ferreiro; cais com vendedor de barcos e pescador; armazéns (guarda); taverna (só a construção); **circo do Buggy** (`mp_buggy`, o único chefe).
- **Liberação:** `ProgressaoDoPersonagem.MISSOES_DOS_MACACOS` (5, sem `rei_da_selva`) → `desbloqueios.ilha_comercio`; a bússola (`bussola_hud.gd`, `caixa_comercio`)
  aponta a vila até o jogador chegar nela; a tela de entrega avisa "BÚSSOLA: aponta para a Vila de Comércio". Teste: `test_liberacao_comercio`.
- **NÃO feito:** as 4 missões de comércio (props de entrega, venda de peixes, bandidos no cais, rumores), o fator de preço por loja, a taverna com NPC. Gatilho: o dono pedir.
- **Visto:** capturas aéreas e de praça/cais/circo (`art_src/validation/vila_comercio/`). Não andei pela ilha, não testei loja por loja e o Buggy só foi conferido por posição no mapa.

## Critério de sucesso (observável)

1. Entregar as **5 missões de NPC da Ilha dos Macacos** (`cesto_de_bananas`, `pesca_do_cais`, `os_saqueadores`, `fruto_dourado`,
   `os_quatro_totens`) libera a 3ª ilha **sem** exigir `rei_da_selva` (Gorila-rei).
2. A 3ª ilha existe no mapa, é cadastrada em `Ilhas.TABELA` e chega-se a ela de barco (o bote do pescador serve).
3. A vila vende e compra coisas de verdade (lojas existentes reaproveitadas) e tem missões de comércio próprias.
4. Sem chefe: nada nasce com `boss` (regra do dono: só o Gorila-rei).

## Liberação (o que significa "liberar")

- **Interpretação (a confirmar):** a ilha é fisicamente alcançável de barco desde sempre (o mar é aberto); "liberar" = o jogo **avisa e
  aponta**: ao entregar a última das 5 missões, aparece o aviso "Há uma vila de comerciantes a leste" e a **bússola** passa a apontar a ilha
  (a bússola já existe: `desbloqueios.bussola`, hoje aponta a Ilha dos Macacos). Não há muro invisível.
- **Mecanismo previsto:** novo desbloqueio `ilha_comercio` em `ProgressaoDoPersonagem.desbloqueios`, ligado em `entregar_missao` quando as 5
  estiverem `ENTREGUE` (função pequena `missoes_da_ilha_dos_macacos_entregues()`); `rei_da_selva` nunca entra na conta. **Gatilho para revisar:**
  se o dono quiser barrar a chegada (não só avisar), acrescentar teste em `DetectorDeIlha.chegou` / `Ilhas`.
- Quem não fez as 5 e chega de barco **pode** entrar; só não recebe o aviso nem a bússola até completar (decisão a confirmar).

## Lugar e tamanho

- Placa **256 × 256 m**, centro **(2250, 0)** — entre a Ilha dos Macacos (1500, 0) e o East Blue (3000, 0); o espaço está livre (Vila Foosha em
  (2250, 600), acampamento bandido em (2250, −500)). Id proposto `ilha_vila_comercio`, base `baseplate_comercio`, mar `east_blue`.
- Gerador novo derivado dos que já existem (`gerar_ilha_arlong.gd` é o mais curto: relevo, praia, píer, zonas, personagens). Prefixo de peças
  `vc_`. Rodar de novo não duplica; guarda backup do mapa.

## Layout (coordenadas locais; praça plana de terra como nas outras)

| Zona | Centro | Conteúdo |
|---|---|---|
| **Praça do mercado** (hub) | (0, 0), raio 30 | `village_market` + `town_center`; barracas; fonte/poço; NPCs de loja |
| **Cais comercial** | (−96, 0), raio 16 | píer `dock_long`, `port`, vendedor de navios (já existe a loja), 2 caixotes de carga como prop |
| **Armazéns** | (50, −40), raio 18 | 2–3 casas grandes; destino das entregas das missões |
| **Fazenda/horta** | (45, 60), raio 20 | vendedor de comida, animais mansos (reaproveita `PopulacaoDeAnimais`) |
| **Taverna** | (−45, −55), raio 14 | `fantasy_inn`; fala de rumores que apontam as próximas ilhas |

Trilhas de terra: píer → cais → praça; praça → cada zona. Morros baixos (≤ 6 m): cidade de comércio é plana.

## Lojas (reaproveitar o que existe em `src/historia/npcs/`)

| NPC | Script existente | Observação |
|---|---|---|
| Vendedor de comida | `loja_de_comida.gd` | preços da vila inicial; pão para a tripulação |
| Armeiro | `loja_do_armeiro.gd` | mosquete/pólvora/bala (tiro ainda pendente, ver memória) |
| Ferreiro | `loja_do_ferreiro.gd` | espadas/lâminas |
| Vendedor de frutas | `loja_de_frutas.gd` | **preço por PODER** (regra do pacote 18/11): 1000/2500/6000/15000/40000 |
| Pescador | `loja_do_pescador.gd` | compra peixes — a economia de pesca da Ilha dos Macacos desemboca aqui |
| Vendedor de navios | `loja_de_barcos.gd` | segundo ponto de venda; `Comando.lancar(id, npc)` já lança no cais de qualquer NPC |

Novidade pequena e justificada (fecha o laço de "economia"): **preço de compra/venda varia por loja** — o mesmo item vale mais na vila de
comércio do que onde é produzido (`FATOR_DE_LOJA` por NPC em `FichaDeNpc`). Benefício: dá motivo para viajar; custo: 1 campo + 1 multiplicação
na tabela de preço; extensão: fácil de ajustar por ilha; risco: precisa de teste para não permitir ciclo de lucro infinito (comprar na A e vender na B sem teto).
**Gatilho:** só implementar o fator depois de a vila existir e o dono jogar; sem isso, mesmos preços.

## Missões da vila (propostas, 4; uma por vez como no resto)

| # | Nome | Quem dá | O que fazer | Evento |
|---|---|---|---|---|
| 1 | Entrega no armazém | Mestre do mercado | levar 3 caixotes (props com E) do cais ao armazém | `entrega` (prop interativo, padrão `props_de_missao.gd`) |
| 2 | Preço justo | Vendedor de comida | vender 5 peixes ao pescador (usa a pesca da ilha 2) | `peixe_vendido` |
| 3 | Ladrões no cais | Guarda do porto | derrotar 6 bandidos comuns que rondam o cais (sem chefe) | `bandido` |
| 4 | Rumores da taverna | Taverneiro | falar com 3 NPCs da vila e voltar | `conversa` |

Prêmios: 400–1200 XP e 150–500 moedas escalonados; a 4ª aponta **Arlong Island** (bússola/aviso), encadeando a 4ª ilha. **Sem chefe** nesta ilha.

## Rede e testes (a fazer ao construir)

- Rede: lojas e missões são locais ao personagem (como as demais); sem novidade de replicação.
- Testes previstos: `test_ilha_vila_comercio` (mapa/peças/trilhas), `test_liberacao_comercio` (5 missões sem a do Gorila-rei liberam; só a do
  Gorila-rei não libera), teste de loja por NPC, captura renderizada (`capturar_ilha_vila_comercio.gd`, modelo em `capturar_ilha_arlong.gd`).

## Riscos e decisões em aberto (do dono)

1. "Liberar" = avisar/apontar (proposto) ou barrar a chegada?
2. Nome da ilha e da vila (placeholder "Vila de comércio").
3. Quanto de economia nova (preço por loja) entra já ou só depois do playtest.
4. Arte: construções são as da loja de modelos (`village_market`, `town_center`, `port`, `fantasy_inn`); modelagem própria (Blender) só se o dono pedir
   acabamento diferente; imagens/texturas pelo Codex.

## Manutenção

- Custo estimado de implementar: ~1 gerador (cópia adaptada), ~1 desbloqueio na progressão, 4 entradas em `missoes.gd`, 3 NPCs novos em
  `NpcDaIlha.FICHAS`, ~3 testes. Sem mudança de motor.
- **Gatilho de revisão:** quando existir uma 5ª ilha comercial, extrair o gerador comum (`tools/mapa_ilha/` já tem 3 cópias: East Blue, Arlong, esta).
