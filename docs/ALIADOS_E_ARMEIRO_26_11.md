# Aliados restritos, combate básico, armeiro e ajustes de escala — 26/11/2026

Meta do dono (26/11): teste de câmera dentro de casas/barcos e se o jogador cabe nas casas; bancos da praça maiores; NPCs com tamanho próximo ao do jogador; aliados e pets só pirata e marinheiro
básicos (sem o NPC que vende pets, sem a roleta do Barba Negra); combate básico dos aliados; Codex faz as imagens de mosquete, pólvora e balas; NPC na Ilha Inicial que vende os três.
Respostas do dono: pets antigos DESLIGADOS sem apagar código (a Corrida de Caranguejos fica sem pet); combate dos aliados = básico corpo a corpo, com atiradores (mosquete) mais tarde.

| Item | Onde | Teste |
|---|---|---|
| Quem pode ser aliado/pet | `src/historia/tripulantes/regras_de_aliados.gd` (fichas `pirate` e `marine`; `RESTRINGIR`, `PETS_ANTIGOS_ATIVOS`, `ROLETA_ATIVA`) usada por `recrutamento.gd`, `companhia.gd`, `ModoHistoria._tentar_domar`, `loja_do_barba_negra.gd` | `test_aliados_combate` 21/21 |
| Domador e roleta | NPC `npc_domador_1` saiu do mapa (`Layout.REMOVER`); roleta fora da loja do Barba Negra (código dormante) | idem, `test_barba_negra` |
| Combate básico | `src/historia/tripulantes/combate_do_aliado.gd` (perfis pirata 12 dano/1,1 s, marinheiro 14/1,3 s; guarda 15 m, coleira 26 m, golpe com id único) integrado em `aliado_da_tripulacao.gd` | `test_aliados_combate` (aliado real vs boneco) |
| Itens | `src/inventario/itens_de_polvora.gd` (`arsenal:mosquete|polvora|bala`) ligados ao `RegrasDeItens`; ícones do Codex em `assets/ui/polvora/` | `test_armeiro` 21/21 |
| Armeiro | NPC `npc_armeiro` (`npc_da_ilha.gd`), `loja_do_armeiro.gd` (bala 10, pólvora 12, mosquete 80 moedas), banca voxel `vila_banca_armeiro` (Blender via MCP, `casas_vila.py`), na Rua do Porto | `test_armeiro` |
| Câmera | `test_camera_interiores.gd` (CameraRig real nas 4 casas: nunca atravessa parede, sai só por porta/janela, a mola encurta); barcos: `test_camera_barcos.gd` já existia | 9/9 e 23/23 |
| Jogador cabe nas casas | cápsula do jogador atravessa portas e sobe escadas | `test_casas_voxel_interior` 19/19 |
| Bancos da praça | `Layout.ESCALA_DO_BANCO = 1.6` (3,0 × 1,4 × 1,1 m) | `test_vila_bairros` |
| Tamanho dos NPCs | Mine Piece humanoides (ficha 1,7–1,9 m) eram 1,36× o jogador: `PersonagemMinePiece.ESCALA_HUMANOIDE = 0.75` → 1,02–1,3×; NPCs de loja já estavam certos | `test_personagens_tamanho_do_jogador` 80/80 |

## Decisões (benefício / custo / risco / gatilho)
- **Desligar, não apagar**: reversível por uma constante; risco: saves antigos com pets/tripulantes fora da lista ficam inertes (não migrados). Gatilho para migrar: o dono pedir limpeza de saves.
- **Preços do armeiro** são iniciais (sem base de economia do dono); ajustar no playtest.
- **Tiro do mosquete NÃO existe ainda** (itens e loja sim): atiradores e uso pelo jogador entram depois, como o dono definiu.
- Testes dos sistemas antigos (pets, doma, roleta, captura livre, loja do domador) ligam o modo legado no início, provando que religar é só trocar as constantes.

## Falhas que NÃO vêm desta tarefa (confirmadas com o HEAD limpo)
`test_roleta` (ordenação/linhas), `test_status_recrutamento` ("botão direito consome um pão"), `test_pomar_e_doma` (aviso "Você chegou à…"), `test_formas_gigantes_mine_piece` (fundo da cápsula do JOGADOR),
`test_fidelidade_inimigos_mine_piece` (espera `mp_pirate.glb`; a arte própria `pi_*` é de 25/11), `test_pet_caranguejo` (trava, estoura o tempo). `test_ilha_inicial` oscila (itens "correndo" e "encostando", medidas de física).

## Validação visual
Fotos REAIS do jogo (renderer Vulkan por software num display invisível, método em `docs/VILA_INICIAL_REORGANIZADA.md`) em `art_src/validation/vila_inicial/jogo_armeiro/` (`tools/mapa_ilha/capturar_armeiro_e_praca.gd`): banca do armeiro com toldo, balcão, barris e lampião; banco da praça maior; praça com postes e bancos. O NPC vivo do armeiro aparece só em jogo (a captura monta o mapa, não o `NpcsDaIlha`).

## Não validado
Playtest humano. O tiro do mosquete NÃO existe (decisão do dono: atiradores depois); os itens e a loja existem e funcionam.
