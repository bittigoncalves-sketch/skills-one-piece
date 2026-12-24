---
name: construir-skill-one-piece
description: Use ao CONSTRUIR, criar, refazer ou ajustar qualquer skill/golpe/técnica de fruta do SKILLS ONE PIECE (Skills Builder, tools/criar_*.gd, mapas/skills/*.json, VFX, shader, animação, modelo Blender). Frases gatilho - "construir skill", "construir skills", "criar skill", "fazer skill", "construir skill para o skills one piece", "skill builder", "remake de fruta/akuma". Carrega as skills scenario-godot-* e liga o fluxo código nativo + Blender (Builder desligado).
---

# Construir skill no SKILLS ONE PIECE

Orquestra as quatro skills globais `scenario-godot-*` (instaladas em `~/.claude/skills`) com o código nativo das frutas e o Blender (o Skills Builder está desligado). Invoque-as com a ferramenta Skill conforme a necessidade (não todas sempre):

| Preciso de… | Skill a carregar |
|---|---|
| protocolo de trabalho com Godot (headless, medir, capturar, não confiar num sinal só) | `scenario-godot-expert` |
| partículas, impacto, tremor de tela, hit-stop, "juice", custo de VFX | `scenario-godot-vfx` |
| shader (dissolver, flash de acerto, contorno, aura, buraco negro, água) | `scenario-godot-shaders` |
| animação (clipes, AnimationTree, retarget, tween, câmera) | `scenario-godot-animation` |

## Adaptações obrigatórias (as skills miram Godot 4.7.2 em macOS/Windows; aqui é 4.6.3 no Linux)
- Binário: `$(./find_godot.sh)`. **Não** rode `gd_env.py` (ele baixa o Godot). Não use caminhos/atalhos de macOS ou Windows.
- Nunca abrir janela do Godot na tela do dono (capturas deixam a tela cinza): sempre `--headless`. Captura visual só se o dono pedir e houver display próprio.
- APIs só de 4.7 devem ser conferidas no 4.6.3 antes de usar (rode `--check-only`/o teste).
- Não instale skills com `.gd` dentro do projeto (quebra o `checar_cache.sh` e o atalho do jogo): sempre `-g`.

## Fluxo
1. **Regras do dono para skills de fruta:** Z investida · X projétil · C ataque em área · V ultimate em área; cada uma com tremor de câmera, VFX 2D/3D, som e custo medido. Referência de imagem do Codex em `art_src/references/` (Codex só gera imagens; Claude edita código).
2. **Código nativo (decisão do dono, 06/12/2026: "refazer sem o skill builder, pode desabilitar"):** o Skills Builder está DESLIGADO por padrão (`SOP_BUILDER=1` liga, só para os testes dele). Skills novas de fruta vão em `src/combat/<fruta>/` no molde de `src/combat/akumas/` (Yami/Mori/Riki: `AkumaRegras` números, `AkumaNativa` controle, `AkumaEfeito` golpe, `AkumaAcerto` dano/puxão, `AkumaVisual` visual) ou da Suna/Magu, ligadas em `src/combat/frutas_do_mod/controlador.gd` (campo da fruta, `mostrar_*` RPC, teclas, HUD). Só use o Builder se o dono pedir de novo.
3. **Blender (modelos/VFX 3D):** script reproduzível em `tools/blender/` (`blender -b -P …`) exportando GLB para `assets/`, no estilo aprovado para a peça; renderize um preview para conferir contra a referência; depois importe (`--import`) e carregue no `AkumaVisual.modelo`. Blender ao vivo (MCP) só se o addon estiver atualizado.
4. **VFX/shader/animação:** consulte a skill `scenario-godot-*` do tema para a técnica e o orçamento (partículas, overdraw, mobile); traga como camada do `AkumaVisual`/efeito da fruta, não como código solto.
5. **Validar:** teste headless que cada skill fere (`tools/dev_tests/test_akumas_nativas.gd` é o molde), rede com 2 processos (`net_historia_yami_*_probe.gd`, `SOP_FRUTA`/`SOP_TECLA`), medir custo (pior quadro) em skills de área.
6. **Registrar:** doc da fruta em `docs/frutas/`, checkpoint, e dizer com honestidade o que não foi validado (playtest, visual, co-op).
