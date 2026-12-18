# Checkpoint — remake das Akuma (06/12/2026)

Pedido do dono (/goal): Magu dano maior; Suna X sugar/carregar, C sem knockback + sugar ao centro; Moku sem pose de dano + knockback maior; Pika acerto/otimização; Yami, Mori e Riki refeitas (Z investida, X projétil, C área, V ultimate em área; tremor de tela, VFX 2D/3D, otimização). **Decisão do dono (06/12, 12:10): refazer Yami/Mori/Riki SEM o Skills Builder e desligá-lo de novo, usando as skills `scenario-godot-*`.**

## Estado atual
- **Builder desligado por padrão** (`SkillsPublicadas.ativo()` só com `SOP_BUILDER=1`). Mapas/skills/frutas.json voltou ao original do HEAD; as 12 skills JSON e `tools/criar_akumas_builder.gd` foram apagadas.
- **Yami, Mori e Riki em código nativo** — `src/combat/akumas/`: `akuma_regras.gd` (números), `akuma_nativa.gd` (controle, dash, tremor, rede), `akuma_efeito.gd` (investida | projétil | campo | pulsos), `akuma_acerto.gd` (alvos, dano, puxar/prender/atirar, blocos), `akuma_visual.gd` + `akuma_disco.gdshader` (disco HDR, partículas CPU com teto, sons do `AudioFX`). Ligadas em `frutas_do_mod/controlador.gd` (`akuma`, `mostrar_akuma` RPC) com os ids do jogo `yami_yami`, `mori_mori`, `riki_riki` (sem `_remake`; `SessoesDoMod` não roda mais Yami/Mori do mod). Passiva da Riki em `ModoHistoria._aplicar_passiva_do_builder` (corpo 1,3, dano 1,25, defesa 0,8). Modelos Blender em `assets/akumas_vfx/` (`tools/blender/gerar_modelos_akumas.py`).
- **Teste:** `tools/dev_tests/test_akumas_nativas.gd` — 76 verificações, 0 falhas (12 golpes ferem; Yami puxa, Mori prende, Riki atira; passiva; sem efeito sobrando; Builder desligado).
- **Rede (2 processos):** `net_historia_yami_{host,client}_probe.gd` com `SOP_FRUTA`/`SOP_TECLA` (resultado abaixo, quando medido).
- Mantidos da 1ª fase: Magu ~2× dano (test_magu_nova 29/0); Suna X/C (test_suna_suna_jogo 62/0); Moku knockback + reação de dano (test_reacao_de_dano_inimigo 4/4); Pika mira assistida/custo (test_pika_mira_assistida 5/0, test_pika_mine_piece 37/0).

## Incidentes 06/12
- 12:05 o atalho da área de trabalho não abria: a skill `godot-ability-system` instalada DENTRO do projeto trouxe `class_name` que o `checar_cache.sh` recusava. Movida para `~/.claude/skills`. Regra: skill de terceiros com `.gd` só com `-g`.
- 12:10 instaladas `scenario-godot-{expert,vfx,shaders,animation}` (global) + skill de projeto `construir-skill-one-piece` + hook `UserPromptSubmit` (`.claude/hooks/construir_skill.py`, `.claude/settings.json`).

## Falta (gatilhos)
- **Playtest e aprovação visual** (dono): nada foi visto em tela; só headless. Ajustar cor/escala/duração depois.
- Baseline de `test_inimigos_com_skills` e `test_pika_builder` no HEAD (rodar `validar.sh` completo na máquina do dono).
- Blender ao vivo (addon desatualizado: `uvx mcp-for-blender install-addon` + reiniciar o Blender); hoje só `blender -b -P`.
- Mori sem fonte canônica; pesquisa de anime só feita para Yami e Riki.
- Riki: `PODER_DAS_FRUTAS` ainda 1 (Comum) no `perfil_de_frutas.gd`; revisar o preço/poder agora que a fruta tem 4 golpes fortes.
- Código do Builder sem uso (`gravidade_de_skill.gd` etc.): remover se nada o usar até fim de janeiro/2027.
- Commit: não pedido.

## Remake das frutas no inventário (06/12/2026)
- **Ícones (44):** `tools/akuma_no_mi/tratar_icones.py` (idempotente; parte dos originais em `art_src/akuma_no_mi/icones_originais_06_12/`): saturação +14 %, luz de cima-esquerda, brilho especular de 2 px, contorno contínuo de 1 px. Depois `--import`.
- **Slot:** `mochila_minecraft.gd::_brilho_das_frutas` — moldura + miolo pulsante na cor da raridade (poder 1–5) atrás de cada Akuma; redesenha a 20 quadros/s só com a janela aberta.
- **Dica:** `ItensDeFruta.ficha` — nome, raridade/poder, Z/X/C/V (Hie, Gura, Moku, Suna, Magu, Mera, Yami, Mori, Riki; as demais mostram só raridade), "botão direito: comer"; borda na cor da raridade.
- **Modelo 3D no chão:** `TreeAndFruitGenerator._aura_de_raridade` (1 OmniLight suave na cor da raridade, sem sombra) + flutuação senoidal de 6 cm.
- **Pendente (gatilho):** golpes das frutas do mod/Mine Piece restantes na dica (preencher `ItensDeFruta.golpes` quando cada fruta ganhar `*Regras.NOME`); trocar os modelos voxel por versões com mais identidade só após o dono ver o inventário em tela (nada foi visto em jogo).
- **Co-op Z (investida do convidado):** o servidor agora segue o trajeto previsto (`AkumaEfeito._corpo`) quando o dono é remoto; a bateria de rede X/C/V passou nos 3; Z em reteste.

## Co-op do Z (investida) do convidado — RESOLVIDO em 06/12/2026
- Causa: a cópia do convidado no servidor não roda física; a sincronia de `position` a devolvia ao ponto de partida (z oscilava a cada ~3 quadros).
- Correção: `AkumaNativa` — o servidor liga o dash também para convidados e empurra a cópia com `move_and_collide` durante a investida; `AkumaEfeito._corpo` usa o trajeto previsto para o dano.
- Bateria de rede com 2 processos (Z): Yami, Mori e Riki 5 passam / 0 falhas, host e cliente. X, C e V já passavam.
- Falta: playtest em 2 máquinas (nada foi visto em tela).
