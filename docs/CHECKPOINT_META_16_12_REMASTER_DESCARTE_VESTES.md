# Checkpoint — meta de 16/12/2026 (descarte, cards, vestes, remaster)

Pedido (literal): descartar tudo menos os permanentes (combate básico, água, comida), cards de roupas/partes do corpo com boneco cinza, roupas = armadura de couro retirável,
importar piratas/marinheiros (m+f) e o navio básico do `remaster/`, navegável e interativo.

## Feito e testado (headless)
| Frente | Onde | Teste |
|---|---|---|
| Descarte geral | `InventarioMinecraft.descartar_cursor` / `PERMANENTES` / sinal `descartou`; `ProgressaoDoPersonagem.ao_descartar` tira a posse (espada, vara, machado, fruta) e esconde cartas/bandeira/localizador **na sessão** (`descartados_na_sessao`, não grava) | `test_descarte_geral` 24/0, `test_inventario_minecraft`, `test_mochila_minecraft` |
| Cards com boneco cinza | `src/ui/cards_de_aparencia.gd` (fotografa 1 opção por vez num SubViewport; cinza = igual ao corpo original; cache) + grades `Cards_<categoria>` em `escolha_corpo_historia.gd` (a lista `Opcao_*` fica oculta, mesma lógica) | `test_cards_de_aparencia` 9/0 (estrutura e regra do cinza) |
| Roupas = couro | `src/inventario/vestes.gd` (`veste:<categoria>:<opção>`, chapéu 1 / peitoral 3 / calça 2 / bota 1); `sincronizar_vestes()` slot↔aparência; `JogadorDoMod._ao_mudar_vestes` remonta o corpo (`Player.refazer_visual_historia`) e põe `armadura_veste`; `AtributosMinePiece.dano_recebido(..., armadura_extra)` | `test_vestes_de_couro` 15/0 |
| Piratas/marinheiros remaster | `tools/mine_piece/montar_remaster_humanoide.py` → `mapas/modelos/pi_{pirate,marine}_{m,f}_ref.glb`; `VariantesDeHumanoide.REFERENCIAS` | `test_piratas_referencia` 4 corpos/87 clipes, `test_variantes_humanoides` 945/0, `test_recruta_visivel` |
| Navio básico | `tools/mine_piece/montar_remaster_navio.py` → `mapas/modelos/navio_base.glb` + `.perfil_navio.json` + entrada no `catalogo.json` (chalupa, 2.500 moedas no vendedor) | `test_navio_base` 16/0 (flutua, Y, W/A/S/D, convés) |

Originais antigos dos piratas: `art_src/blender/piratas_referencia/antigos/`. Rigs-base: `tools/mine_piece/rig_humanoide_{m,f}.glb`.

## NÃO visto em tela (limites)
- Nenhuma foto real dos cards (headless não renderiza): conferir no jogo se o enquadramento cabeça/pés/mãos e o cinza ficaram bons.
- Pirata/marinheiro remaster: pose de repouso, braços (descida da T-pose), sabre na mão, hitbox e escala só medidos por números.
- Navio: aparência, colisão fina do convés (55 mil triângulos), escada/cabine, posição do timão (x=4 no arquivo, à frente da cabine) e as saídas.
- Remonte do corpo ao tirar roupa em jogo (`Player.refazer_visual_historia` → `_setup_character_model`): testado só a lógica, não o visual.

## Decisões e gatilhos
- Permanentes = `jogo:luta|agua|comida`. ~~Descarte destrói~~ → desde 16/12 (noite) o descarte larga o item no chão (ver abaixo).
- Descarte de cartas/bandeira/localizador vale só na sessão (protege a campanha). GATILHO: gravar se o dono quiser definitivo.
- Cards: 1 foto a cada ~3 quadros. GATILHO: cache em disco se passar de ~120 fotos por abertura.
- Armadura de couro só conta roupas vestidas; peças de ferro nos slots seguem sem defesa (como antes). GATILHO: somar quando houver defesa por item.
- Vestes só nascem da aparência (criação). GATILHO: loja/baú vender `veste:*` se o dono quiser roupas obtidas no jogo.
- Preço do navio básico (2.500) e ficha (900 de vida, 0 canhões: o modelo não tem canhão) são iniciais.
- `remaster/` continua fora do git; os .glb gerados em `mapas/modelos/` entram no projeto.
- `test_vendedor_de_barcos`: o teste esperava 1 vendedor (hoje 1 por cais, trio do cais) e 12 navios (agora 13) — expectativas atualizadas.

## Pedido seguinte (16/12, noite): item no chão, trio do Codex, árvore dos copos de sakê
Ordem do dono: 1) descarte vira item no chão, 2) demais personagens do Codex, 3) missão dos copos por último.

**1. Item no chão** — `InventarioMinecraft.descartou(id, n, dano)` → `ProgressaoDoPersonagem.item_largado(id, n, dano, extra)` → `ItensNoChao` (src/inventario/itens_no_chao.gd + `item_no_chao.gd`).
O item cai em arco (raio contra o terreno, máscara 1), gira/flutua, mostra o ícone e `xN`; quem passa perto pega (1,6 m; pés −0,5…+2 m). Quem largou espera 1,5 s; some em 5 min; máx. 200.
Itens do jogo voltam com a MESMA posse (`ao_pegar`; a fruta leva o id em `extra`); quem já tem fruta/espada/vara/machado não pega outro; mochila cheia deixa o resto no chão.
Co-op: o SERVIDOR cria/apaga/entrega; convidados desenham (RPCs `_item_chao_*` no `GameFlow`, snapshot por `_item_chao_pedir_tudo`) e pedem para pegar com `capacidade`/`receptor`.
Testes: `test_item_no_chao` 16/0 (jogo, headless); `net_item_chao_host/client` 2 processos 0/0 (item largado antes e depois do convidado entrar; entrega 3 pedra + 2 carvão); regressão do inventário (38/33/22/24/15) verde.
- LIMITE: o convidado do co-op NÃO tem mochila (cena enxuta): vê os itens, mas só o anfitrião largar/pega de fato; a transferência anfitrião→convidado está pronta no protocolo e provada pela sonda. GATILHO: quando o convidado ganhar mochila, ligar `capacidade`/`receptor` e o `item_largado` dele.
- LIMITE: itens no chão não vão para o save (somem ao sair). Ícone do item no chão NÃO foi visto em tela (sem janela nesta tarefa).

**2. Trio do Codex** (`remaster/trio voxel atualização`: Dadan, Rika, Helmeppo) — `montar_remaster_humanoide.py ... sem-sabre` → `mapas/modelos/pi_{helmeppo,dadan,rika}_ref.glb` (87 clipes; mesma escala k=1,219: alturas da imagem preservadas).
- Helmeppo: `VariantesDeHumanoide.SUBSTITUTOS` troca `mp_helmeppo`/`mp_helmeppo_2` (inimigo do arco, raid, peça do mapa) e `ArcoDeIlha._modelo` (objeto de cena, girado para +Z). 2,05 m.
- Dadan e Rika (NPCs): ficha `"remaster"` em `NpcDaIlha` → `_anim_remaster` (idle/walk; o importador tira o `_loop` dos nomes), sem `PlayerRig`. Dadan 2,04 m, Rika 1,42 m.
- Testes: `test_trio_remaster` 16/0; `test_conversa_com_npc` 90/0 e `test_moradores_quadrados` ajustados (NPC sem rig); `test_variantes_humanoides` 945/0; `test_shells_town_arco` 59/59. Conferência visual só em renders do Blender (`tools/blender/avaliar_trio_remaster.py`), não no jogo.
- FICA DE FORA: a Mãe da Rika (placeholder; não é do trio); gestos de fala dos NPCs (só idle/andar). Os outros 10 modelos do remaster (espadas do Zoro, armas de fogo, ferramentas de ferro) são ITENS, não personagens: não importados. GATILHO: dono pedir os itens.

**3. Árvore da missão dos copos de sakê** (`os_copos_de_sake`, Dawn): `dawn_casa_arvore` casava com "arvore" no `LodDasIlhas` e virava árvore de blocos (modelo escondido pelo `ModelosDeArvoreNoAnel`). `ArvoresEmBlocos.DA_HISTORIA` + `vira_blocos()` tiram só ela; o resto da floresta segue em blocos.
Teste `test_arvore_da_missao_dos_copos` (mapa real) 6/0 — sem a exceção ele FALHA 3 verificações (provado); `test_dawn_blocos_2_3` 48/48; `test_arvore_em_blocos` 11/0. Corrigido junto: `ModelosDeArvoreNoAnel` lia nó liberado ao descarregar a ilha (~15 mil erros).
