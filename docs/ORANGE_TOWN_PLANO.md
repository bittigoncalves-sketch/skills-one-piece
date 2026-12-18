# Orange Town — a 5ª ilha da jornada do Luffy (plano de 10/12/2026)

## Origem
- **Meta do dono (10/12/2026):** "prosseguir no desenvolvimento do modo história dando procedência nas ilhas e nas missões, loop até o fim
  dos tokens, responsável pelos gráficos e imagens de alta qualidade Codex, Blender aberto em caso de modelagem".
- Shells Town (4ª) está feita; o próprio `docs/SHELLS_TOWN_PLANO.md` registra a rota da 5ª ilha como pendência: **Orange Town**, na ordem
  do mangá (cap. 8–21), a mesma regra que o dono escolheu para a 4ª.
- O dono pediu para não parar para perguntar. As escolhas abaixo são minhas e podem ser trocadas.

## 1. O que o arco tem (memória do mangá; conferir antes de fixar fala ou cena)
| Lugar / acontecimento | No jogo |
|---|---|
| Cidade evacuada, casas destruídas pela **Buggy Ball** | construções inteiras e em ruínas |
| **Nami**, a ladra que quer o mapa da Grand Line | NPC que abre a ilha e entra na tripulação no fim |
| **Chouchou** guardando a loja de ração do dono morto | missão: defender a loja contra **Mohji e o leão Richie** |
| **Prefeito Boodle** | NPC da vila |
| **Canhão da Buggy Ball** e **Cabaji** | missão: tomar o canhão |
| **Circo do Buggy** (tenda) | o chefe **Buggy** |
| Partida rumo à Vila Syrup | gancho da 6ª ilha |

## 2. Cadeia de missões (depois de `a_despedida_do_coby`)
| Missão | Quem dá | Alvo | O que acontece |
|---|---|---|---|
| `a_ladra_do_mapa` | Nami (cais) | `espiar_o_circo` | observar o circo do Buggy de perto |
| `a_loja_do_chouchou` | Boodle (praça) | `richie` | Mohji e Richie atacam a loja; cai o leão, cai o domador |
| `o_canhao_do_buggy` | Boodle | `cabaji` | a Buggy Ball bombardeia (área avisada em vermelho); vencer o Cabaji e tomar o canhão |
| `o_palhaco` | Nami | `buggy_de_orange` | o chefe Buggy no picadeiro |
| `rumo_a_syrup` | Boodle | `partida_de_orange` | despedida no píer; a Nami já na tripulação; libera a rota da 6ª |

Inimigos usam a IA e as técnicas do mod (`PersonagemMinePiece`), como manda a decisão do dono. Prêmios são iniciais, a calibrar.

## 3. Abordagens
**Onde guardar as peças (o mapa tem 5374 de 6000 peças; o código manda particionar perto de 6000):**
1. Subir o teto para 8000: uma linha, mas adia o problema e aumenta o arquivo que o editor reescreve inteiro.
2. **Anexos por ilha (escolhida):** o mapa principal lista `anexos`; `MapaArquivo.carregar` junta e `salvar` separa de volta. Jogo,
   convidado do co-op e editor não mudam. Custo: ~40 linhas e um teste.
3. Um arquivo por ilha para todas: mais limpo, mas migra 5374 peças aprovadas e todos os geradores de uma vez. **Gatilho:** quando o
   arquivo principal precisar de nova ilha ou passar de 5800 peças.

**Chefe Buggy:** (a) IA do mod no `mp_buggy` (**escolhida**: decisão vigente do dono para inimigos); (b) reaproveitar o `BossController`
do Buggy da arena (mais rico, mas é outro sistema, feito para a arena).

## 4. Lugar
Placa de 384 × 384 m, centro **(3750, −1050)**, a leste de Shells Town (≈300 m de mar entre as placas). Id `ilha_orange_town`,
base `baseplate_orange_town`, prefixo `ot_`, anexo `mapas/historia/orange_town.json`. Porto no sul, rua principal, praça, loja do
Chouchou, bairro em ruínas e o circo no norte.

## 5. Fases
- **A:** anexos no `MapaArquivo` (+ teste) → gerador da ilha → vegetação → fotos.
- **B:** NPCs, missões, arco, desbloqueio/bússola, Nami na tripulação (+ teste headless da cadeia).
- **C:** modelos no Blender a partir das folhas do Codex (`art_src/references/orange_town_codex/`).

## 6. Estado (10/12/2026) — fases A, B e C feitas; falta playtest
- **Mapa:** anexo `mapas/historia/orange_town.json` (99 peças + 280 de vegetação); principal inalterado. `test_mapa_anexos` 9/9.
- **Arco:** `src/historia/orange_town/arco_do_buggy.gd` (base comum `src/historia/arco_de_ilha.gd`, também usada por Shells Town).
  `test_orange_town_arco` 35/35, `test_shells_town_arco` 59/59.
- **Save antigo:** quem já entregou `a_despedida_do_coby` recebe `ilha_quinta` ao carregar.
- **Arte própria:** `tools/blender/construcoes_orange_town.py` → `ot_circo_buggy` (oco, 33 m), `ot_canhao_buggy` (cano separado, gira
  para o alvo), `ot_loja_chouchou`, 3 casas + 3 ruínas (a ruína é a casa menos o buraco, classe `Ruina`). Registrar com
  `registrar_construcoes_orange_town.gd`. Fotos: `tools/dev_tests/run_captura_orange_town.sh`.

### O que falta
- Playtest do dono: dificuldade (Mohji vida ×6, Cabaji ×2,5, Buggy ×3), dano da bala (6) e escala da tenda.
- Boodle e Nami usam aparência de morador; a folha O5 ainda não virou modelo. Mohji é um pirata do mod com outro nome.
- Navio Big Top (folha O6) não modelado. Interior da loja não modelado (a casa é fechada).
- 6ª ilha: Vila Syrup (folhas pedidas ao Codex, mensagem #520).

**10/12 (depois):** o Boodle ganhou elmo, bigode e couraça com capa (`tools/blender/orange_town_visual.py`). A Nami segue com o catálogo.
O Mohji é um mob (`mp_pirate_pirate4`): colete de pelo e cabelo pedem mexer no modelo do inimigo, não no sistema de aparência.
