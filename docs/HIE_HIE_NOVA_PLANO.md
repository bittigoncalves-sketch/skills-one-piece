# Hie Hie nova no Skills One Piece — plano e checkpoint (27/11/2026)

**Pedido do dono (27/11/2026):** a Hie Hie recriada na Unreal (`~/dev/unreal-hie-hie`) passa a ser a ÚNICA Hie Hie do jogo: eliminar a da arena e reconstruir esta por cima do modo história. Detalhe: na Ice Ball (C) o jogador estica um braço para cima e a bola nasce em cima da mão (não colide com o chão).
**Respostas do dono:** a Hie **sai da arena** (só existe na história); a **bicicleta de gelo (F) continua**.

## O kit (igual ao da Unreal; números em `HieRegras`)
| Tecla | Técnica | Efeito |
|---|---|---|
| Z | Tridentes | 5 tridentes lado a lado, TODOS mirando o mesmo ponto sob a mira; cada acerto dá dano e congela |
| X | Águia de gelo | águia percorre o caminho à frente rente ao chão, congela o CHÃO e o que acertar |
| C | Ice Ball | braço esticado para cima, a bola azul nasce na mão (cresce), é DISPARADA como projétil, se despedaça em fragmentos ao atingir algo e congela o local |
| V | Ice Age | os blocos ao redor viram branco (tom claro) ou azul (tom escuro); quem pisa no chão congelado congela; quem está no ar: velocidade ×0,5 e gasto de energia ×2 |

## Onde pluga (mesmo molde da Ushi Ushi/Kira)
`src/combat/frutas_do_mod/controlador.gd` (`_ready`, `_executar`, `mapa_de_teclas`, `estado_das_tecnicas`) → novo nó `src/combat/hie/hie_hie.gd`. Congelar = `IceFX.congelar` (compartilhado com o Skills Builder e a rede: PRESERVAR). Dano = `CombatResolver.aplicar` (padrão `kira_pedra.gd`). Blocos = zonas de gelo lidas pelo shader dos blocos (`HieGelo`, `bloco_minecraft.gdshader`): branco/azul pelo tom da textura de cada bloco.

## O que sai
Mod: `src/combat/frutas_mine_piece/{hie,lanca_de_gelo_hie,gelo_hie,era_do_gelo_visivel,frente_de_gelo_visivel}.gd`, `mapas/skills/mp_hie_*.json`. Arena: as 4 técnicas de `IceFX` (`cast`, `_ice_age`…; ficam `congelar`/`_congelar_alvo`/`bullet` se ainda usados), `mapas/skills/Z_ice.json` + `tools/criar_hie_hie.gd`, entradas da Hie na tabela/loja/sorteio da arena, testes e sondas da Hie antiga.

## Etapas e estado
| # | Etapa | Estado |
|---|---|---|
| 1 | Ativos: GLB (Blender) + texturas/ícones (Codex) em `assets/hie/` | **feito** |
| 2 | `HieRegras` + testes puros (`test_hie_nova.gd`) | **feito** (25 verificações) |
| 3 | Gelo nos blocos: `HieGelo` (zonas) + shader (tom branco/azul) | **feito** (decisão: máscara no shader e não tipos novos: não há ids livres <32 para laje/escada sem renumerar blocos salvos; vale para todas as formas; nada escrito na grade) |
| 4 | Projéteis: tridente, águia, Ice Ball + fragmentos | **feito** (`test_hie_hie_jogo.gd`) |
| 5 | Ice Age (zona, chão congelado congela, ar lento, energia ×2) | **feito** (ganchos em `Player.gd`: `_no_ar_gelado`, `gastar_energia`, `_etapa_mover`) |
| 6 | `HieHie` (controlador), pose do braço (`HiePoses`), HUD (inclui a linha F da bicicleta), plugado no `ControladorFrutaDoMod` | **feito** |
| 7 | Remover a Hie antiga (mod + arena) e atualizar docs | **feito** (ver abaixo) |
| 8 | Testes headless + captura | **feito** (ver evidência) |

## Limites declarados
Offline (história), sem replicação em rede nesta etapa. Sem playtest humano até o dono jogar. Texturas da Ice Ball azul e fragmentos: Codex (pedido #332); até lá, tingidas por código.

## O que foi removido (27/11/2026)
- **Mod/Mine Piece:** `src/combat/frutas_mine_piece/{hie,lanca_de_gelo_hie,gelo_hie,era_do_gelo_visivel,frente_de_gelo_visivel}.gd`; `mapas/skills/mp_hie_*.json`; ficha `HIE` do `catalogo.gd`; fruta/árvore `hie_hie_no_mi_mine_piece`; geradores `_hie_*` de `tools/criar_mine_piece.gd`.
- **Arena/Builder:** as 4 técnicas e o `cast` de `IceFX` (ficam `congelar`, `bullet`, `_crystal_mat`); `src/effects/era_do_gelo.gd` (+ `EraDoGelo.preparar()` do `ModoHistoria`); `mapas/skills/Z_ice.json`, `tools/criar_hie_hie.gd`; entradas `hie_hie` de `SkillSystem`, `Balance`, `TreeAndFruitGenerator` (a passiva em `FruitPassiveSystem` fica); ramos da Hie em `Player.gd`/`cast_controller.gd`.
- **Testes apagados (eram só da Hie antiga):** `test_hie_{builder,mine_piece,paralelo,v_gelo,z_imunidade}`, `test_builder_gelo`, `capturar_hie_builder`, `net_hie_{host,client}_probe`. Ajustados: listas de `test_mine_piece`, `capturar_mine_piece`, `test_dano_soco_e_tecnicas`, `test_arvores_mine_piece` (14 árvores), `test_frutas_na_historia`.
- **Mantido:** bicicleta de gelo (F), passiva `speed_mod 1,15`, `IceFX.congelar` (Builder e rede).

## Evidência (headless e captura real, 27/11/2026)
- `test_hie_nova.gd` 25 verificações, 0 falhas · `test_hie_hie_jogo.gd` 38 verificações, 0 falhas (Z convergente 5/5 e 5 acertos, X 14 zonas, C bola a 2,26 m dos pés + 14 fragmentos + local congelado, V raio 15 m, chão, ar ×2).
- Passam depois da remoção: `test_frutas_na_historia`, `test_frutas_no_inventario`, `test_morte`, `test_npcs_e_lojas`, `test_jogador_mod`, `test_bicicleta_de_gelo`, `test_arvores_mine_piece`, `test_mine_piece`, `test_dano_soco_e_tecnicas`, `test_boss_mobilidade`.
- **Falha que NÃO é desta mudança (mesmo resultado com o módulo novo desligado):** `test_sharkman_manobras` 33/34 (`nado normal = corrida`, 6,300 × 4,939 m/s). Não consegui compará-la com o estado anterior (árvore com centenas de arquivos modificados).
- `test_compila`: 11 scripts não compilam, todos de antes e fora da Hie (aposentados/, anim_editor/studio, RenderSkyProcedure).
- Captura REAL (weston headless + Vulkan, sem janela): `tools/dev_tests/captura_hie_nova.gd` → braço esticado com a bola em cima da mão; alvo congelado; fragmentos; Ice Age pintando os blocos (azul rachado no escuro, branco no claro).

## Limites que ficam
Sem playtest humano; offline; casas/árvores/pedras (GLB) não congelam, só blocos da grade; só PINTA (sem gelo escorregadio); sem ícones das técnicas no HUD (o fluxo do mod mostra só nomes); ícone/texturas do Codex em `assets/hie/` (a bola usa `ice_ball.png`).

## Migração de saves antigos (27/11/2026, achada no 1º playtest do dono)
No 1º playtest os golpes gastavam energia e animavam, mas não saía projétil nem aparecia o painel. Causa (conferida no save dele): `fruta = "hie_hie_mine_piece"` e item `akuma:hie_hie_mine_piece` no inventário, ids que a remoção da Hie antiga tinha apagado; a fruta equipava "vazia" (sem perfil/controlador/técnica). Correção: `CatalogoFrutasMinePiece.LEGADAS` (`hie_hie_mine_piece`, `hie_hie_no_mi_mine_piece` → `hie_hie`), usado em `atual()`, no carregamento do save (fruta, compradas, pomar, itens do inventário) e em `comer_fruta`. Testes: `test_hie_save_antigo.gd` (5), `test_hie_teclas_reais.gd` (6; `-- --save-real` usa uma cópia do save real). Lição: ao remover um id de fruta, migrar o id nos saves antes.

## 2º pedido do dono (27/11/2026): knockback, segurar e gelo no V
- **Knockback:** valores por técnica em `HieRegras` (antes 5–8, fracos perto das outras frutas).
- **Segurar:** apertar paraliza o corpo (inclusive no ar) até soltar, e soltar dispara; só a direção muda (decisão do dono, resposta à pergunta). Energia e recarga ao soltar; trava de segurança de 5 s.
- **V:** onda em 0,35 s, raio 15 → 25 m, gelo também em casas/árvores/pedras (overlay), textura de gelo no personagem.
- Testes: `test_hie_hie_jogo.gd` 63 verificações; captura real `captura_hie_nova.gd`.
