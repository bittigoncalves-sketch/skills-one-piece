# Dawn Island — o que o mangá, o anime e o romance têm e o jogo ainda não (auditoria de 04/12/2026)

Pedido do dono: "verificar no anime, novel e mangá se existem mais coisas a fazer na terceira ilha e partir para a quarta caso não tenha".
**Conclusão: ainda há bastante a fazer na Dawn.** A ilha está construída (Foosha, Colubo, Floresta do Meio, Gray Terminal, muro de Goa,
Edge Town, fauna, vegetação, 26 moradores, cartazes de raid), mas só tem **uma missão**, a do Higuma. Os acontecimentos que dão sentido aos
lugares ainda não existem. Por isso não passei para a 4ª ilha.

## Fontes
- **Mangá:**
  - cap. 1, "Romance Dawn": Shanks e o bando no Partys Bar, a Gomu Gomu, Higuma, o Senhor dos Mares e o chapéu de palha;
  - cap. 582–588, flashback de Dawn: Dadan, Ace, Sabo, Gray Terminal, Porchemy e Bluejam, o incêndio, o Dragão Celestial e o barco do Sabo;
  - a partida do Luffy aos 17 anos, com o Senhor dos Mares derrotado.
- **Anime:**
  - ep. 4 (o passado do Luffy);
  - arco do passado (ep. ~495–505). O ep. 504 mostra o Luffy derrotando o Senhor dos Mares com um soco;
  - o anime acrescenta cenas de treino e da partida.
- **Romance:** *One Piece novel A* (*Ace's Story*). O vol. 1 começa com o Ace já fora da Dawn, numa ilha deserta, onde conhece o Deuce e
  forma os Piratas de Espadas. **Nada de lugar nem de missão novos na Dawn.**
- **Limitação:** a busca automática trouxe resumos e títulos, não o texto dos capítulos (a Fandom wiki recusa acesso automático, HTTP 402).
  Detalhes de posição e de diálogo devem ser conferidos no mangá antes de fixar cada cena.

## O que falta (pelo que a ilha já tem no mapa)

| # | Acontecimento (fonte) | Onde, no mapa que já existe | O que viraria no jogo |
|---|---|---|---|
| 1 | **Senhor dos Mares** (cap. 1; ep. 4 e 504) | Mar diante do cais da Foosha | Chefe marinho da costa: aparece no mar perto do cais. Fecha a ilha ("a partida") |
| 2 | **Bando da Dadan** (Dadan, Dogra, Magra) (cap. 582) | Esconderijo da Dadan, já construído | NPCs e missões de "criação": caçar no Colubo, buscar comida |
| 3 | **Porchemy e o bando do Bluejam** (cap. 583–584) | Gray Terminal | Inimigos e chefe pequeno; missão de resgate na Floresta do Meio |
| 4 | **Tesouro escondido do Ace e do Sabo** (cap. 583) | Floresta do Meio | Baú escondido; pista com a bússola |
| 5 | **Juramento dos copos de sakê** (cap. 585) | Casa na árvore, já construída | Cena curta de história; desbloqueio ou título |
| 6 | **Incêndio do Gray Terminal** (cap. 586–587) | Gray Terminal + portão de Goa | Evento com fogo, fuga e salvamento |
| 7 | **Barco do Sabo e o Dragão Celestial** (cap. 588) | Mar ao largo de Goa | Cena de história (sem combate) |
| 8 | **Garp** (cap. 582; anime) | Foosha e Colubo | NPC de treino: provas de resistência e o "punho do amor" |
| 9 | **Prefeito Woop Slap** (cap. 1) | Casa do prefeito, já construída | NPC com fala e missão pequena (só é citado hoje) |
| 10 | **Shanks e o bando no Partys Bar** (cap. 1) | Partys Bar | Cena de abertura; o chapéu de palha |
| 11 | **Partida aos 17 anos** (cap. 1; anime) | Cais da Foosha | A "saída" da ilha: bote, Senhor dos Mares, vila acenando → libera a 4ª ilha |

## Recomendação
- **Primeiro bloco:** 1 + 11 + 9 + 2. Fecham a ilha com começo e fim e ocupam a Foosha e o Colubo, que já estão prontos.
- **Segundo bloco:** 3 + 4 + 6, os conflitos do Gray Terminal.
- **Terceiro bloco:** 5, 7, 8 e 10, as cenas de história e o Garp.
- **Gatilho para seguir à 4ª ilha:** a "partida" (11) entregue. A 4ª canônica é **Shells Town** (Coby e Zoro). A 4ª que existe hoje no jogo é
  a Arlong Island, uma decisão de 02/12/2026; a ordem precisa ser decidida pelo dono.

## Estado
### Bloco 1 — FEITO (04/12/2026)
Pedido: "Bloco 1": o Senhor dos Mares, a partida aos 17, o Woop Slap e o bando da Dadan.

**NPCs** (`tools/mapa_ilha/gerar_ilha_dawn.gd`, zonas; regerado: só as 4 peças novas entraram)
- O prefeito Woop Slap fica na praça do moinho.
- Dadan, Dogra e Magra ficam diante do esconderijo.
- Fichas em `NpcDaIlha.FICHAS`; visual (porte, cabelo, barba) em `VisualDeMorador.APARENCIAS`.
- Dogra e Magra não têm missão: dizem uma fala sorteada (`falas`).

**Cadeia** (`missoes.gd`), depois do Higuma:
1. `recado_do_prefeito` (Woop Slap): falar com a Dadan, 1500 XP + 150. Conta com o novo `falar_<tipo>` em `NpcsDaIlha.interagir`.
2. `trabalho_da_dadan` (Dadan): 3 feras do Colubo (urso, tigre, javali, lobo ou crocodilo), 2500 XP + 200 (`ModoHistoria.FERAS_DO_COLUBO`).
3. `a_partida` (Makino): o Senhor dos Mares na ponta do píer, 6000 XP + 500 + `ilha_quarta`.

**Senhor dos Mares** (`src/historia/dawn/senhor_dos_mares.gd`)
- É a serpente-chefe que já existe, 1,6× maior e com 3500 de vida.
- Surge a 24 m da ponta do píer quando o jogador chega a 14 m da ponta com a missão aceita.
- Afunda se o jogador se afastar 140 m.
- Tem marcador de missão no píer. Não é salvo.

**4ª ilha**
- `Ilhas.QUARTA` = Arlong Island (a 4ª ilha construída).
- A bússola de ilha ganhou `destinos` e `destino_ativo()`: a primeira ilha liberada e não visitada vira o alvo.

**Teste:** `test_dawn_bloco1` 39/39; `test_localizador_e_cartas` 25/25; regressões da Dawn passaram.

**Fotos** (tela oculta): `art_src/validation/dawn_island/bloco1/` (`capturar_dawn_bloco1.gd`). Mostram o prefeito na praça, o bando diante do esconderijo e a fera surgindo diante do píer, com a barra de chefe (10/10, 3500) e a rajada de água.

**Falta:**
- playtest;
- calibrar prêmios e vida da fera;
- modelo próprio da fera (hoje é a serpente comum, maior);
- decidir a 4ª ilha: o mangá diz Shells Town, que não existe; o jogo tem a Arlong.

### Blocos 2 e 3 — FEITOS (04/12/2026)
A meta pede para seguir na Dawn enquanto houver o que fazer. A cadeia linear, depois do trabalho da Dadan, termina na partida.

| Missão | Quem dá | Como | Onde no código |
|---|---|---|---|
| `o_bando_do_bluejam` | Dadan | Porchemy (chefe, 4× a vida) + 5 piratas no Gray Terminal; facção `raid:bluejam`; na volta nascem só os que faltam | `GrayTerminal` |
| `o_tesouro_dos_irmaos` | Dogra | E na árvore oca da Floresta do Meio → cena; 800 moedas | `LugaresDeHistoria` |
| `o_incendio` | Dadan | 8 focos (chama e fumaça do Minecraft, luz) e 5 presos; as chamas queimam; 150 s, senão o fogo apaga e zera, e recomeça numa nova chegada | `GrayTerminal` |
| `os_copos_de_sake` | Magra | E ao pé da casa na árvore → cena com os três copos | `LugaresDeHistoria` |
| `o_barco_do_sabo` | Dadan | E na costa de Goa → cena do barquinho com bandeira, o tiro, o adeus | `LugaresDeHistoria` |
| `o_treino_do_garp` | Garp (NPC novo na praça) | sair da roda dele → 90 s até o topo do Colubo; estourou → "punho do amor" e volta à roda | `TreinoDoGarp` |
| `os_piratas_do_ruivo` | Makino | E na mesa do canto do bar → cena com o bando do Shanks (modelos do mod, só durante a cena) | `LugaresDeHistoria` |
| `a_partida` | Makino | o Senhor dos Mares (bloco 1) → rota da 4ª ilha | `SenhorDosMares` |

**Testes:**
- `test_dawn_blocos_2_3`: 48/48.
- `test_dawn_bloco1`: atualizado, porque a partida agora espera a cadeia inteira.

**Falta:**
- playtest;
- prêmios a calibrar;
- o Bluejam em pessoa (sem modelo próprio);
- cenas com objetos simples: baú, copos, barco e bandeira;
- modelos próprios dos NPCs da Dawn (hoje são o morador padrão com cabelo, barba e porte).

**Os 11 acontecimentos da auditoria estão no jogo.** Próximo passo, pela meta: a 4ª ilha.
