# Magu Magu no Mi — Akainu (versão nova, 29/11/2026)

A Magu recriada na Unreal (`~/dev/unreal-magu-magu`) é a **única** Magu do jogo: vive só no **Modo História** (fluxo do mod, `ControladorFrutaDoMod` → `MaguMagu`). A antiga (Punho/Onda/Cão/Erupção, `src/effects/magu/`) saiu da arena e do mod. O id `magu_magu` não mudou: saves antigos continuam válidos (comprar, comer, equipar). Plano e checkpoint: `docs/MAGU_MAGU_NOVA_PLANO.md`.

**TODAS as teclas SEGURAM:** apertar carrega (o corpo fica **preso**, também no ar; só a mira gira; o efeito aparece **parado**); soltar dispara. Energia e recarga contam a partir do disparo. Soltar antes do preparo mínimo dispara quando ele acaba; segurar 10 s dispara sozinho (rede de segurança se o soltar da tecla se perder).

| Tecla | Técnica | O que acontece | Dano (escala da história) | Energia | Recarga |
|---|---|---|---:|---:|---:|
| Z | Inugami Guren | cabeça de cão (do tamanho do jogador) à frente, cresce; ao soltar o jogador avança 6 m em 0,25 s com ela, que perfura (1 acerto por alvo) e detona (3 m) | 30 + 18,83 = 48,83 | 60 | 5 s |
| X | Dai Funka | o braço direito some e um braço de lava GIGANTE (6,3 m, punho de 2,6 m) cresce do ombro apontando para o retículo; ao soltar, **o mesmo braço** voa a 18 m/s e explode (6 m) | 68,36 | 120 | 12 s |
| C | Ryusei Kazan | o braço direito some e um braço de lava (1,2 m) ergue-se do ombro; ao soltar, 12 meteoros saem da **ponta do braço** em arco parabólico e caem em volta da mira (6 m) durante 2,5 s; o jogador fica preso 2,9 s | 8 por meteoro, teto 87,89 por alvo | 105 | 14 s |
| V | Corpo de Magma | segurar: o corpo vira o monstro de lava (parado); soltar: forma de 6 s, +35 % de velocidade, aura de 2,2 m que queima (14,65 a cada 0,4 s, teto 117,19), chão em brasa por onde passa. **Clique esquerdo:** os dois braços recuam e arremessam 3 gotas cada (6 por rajada, recarga 0,8 s; segurar repete) | gota 7, teto 58,6 por alvo | 135 | 20 s |

A campanha aplica ×0,5 ao dano causado por **todas** as frutas (`DanoDaHistoria`); os números acima são os brutos (os da Magu antiga: Z 48,83 · X 68,36 · C 87,89 · V 14,65/pulso, 117,19), mantidos por decisão do dono.

## Fontes e contratos
- `src/combat/magu/magu_regras.gd` — todos os números, em metros, e as fórmulas puras (arco balístico, teto por alvo, espiral dos meteoros).
- `src/combat/magu/magu_magu.gd` — controlador (segurar/soltar, Z/X/C/V, rede). Plugado em `src/combat/frutas_do_mod/controlador.gd` (`magu`, `_executar`, `cancelar`, `controla_movimento`/`velocidade`, `estado_das_tecnicas`, `mostrar_magu`).
- `magu_cabeca.gd` (Z), `magu_braco.gd` (braço de lava no ombro e o braço-projétil do X: **o mesmo nó**), `magu_meteoro.gd` (C), `magu_monstro.gd` (V: esqueleto de 10 ossos, animação por código), `magu_gota.gd`, `magu_explosao.gd`, `magu_chao.gd` (chão em brasa por `Decal`), `magu_acerto.gd` (dano), `magu_visual.gd` + shaders `magu_rocha`, `magu_monstro`, `magu_flip`.
- `src/anim/MaguPoses.gd` — Z (soco armado/soco), C (braço erguido), X (braço estendido); `ProceduralAnimator.no_do_papel` dá o ombro onde o braço de lava se prende.
- `Player.gd`: o clique esquerdo com `magu_monstro` vai para as gotas (antes do combate direcional e do soco); o corpo de blocos some com a mesma meta.
- Ativos: `assets/magu/` (GLB do Blender via `tools/magu/exportar_glb_magu.py`, texturas e sons do projeto da Unreal).

## Rede (replicada, como a Kira)
O cliente pede a tecla ao servidor (`_pedido`); o servidor roda a lógica e dá **todo** o dano; os outros peers recebem eventos (`mostrar_magu` → RPC aceito só do id 1 → `aplicar_remoto`) e desenham cópias **sem dano**: cabeça, braço (e o MESMO braço voando), meteoros e gotas por (origem, velocidade), monstro e arremesso. A mira ao vivo de Z/X vai por RPC `unreliable`.

## Evidência (29/11/2026)
- `tools/dev_tests/test_magu_nova.gd`: 29 verificações das regras puras.
- `tools/dev_tests/test_magu_magu_jogo.gd`: 69 verificações no jogo headless (segurar/soltar de cada técnica, braço do jogador some/volta, braço que voa é o mesmo nó e a mesma escala, meteoros nascem na ponta e há meteoro subindo, V monstro/aura/animação/gotas/recarga, cópias remotas sem dano).
- Regressão depois de remover a antiga: `test_logias_do_mod_paralelas`, `test_dano_soco_e_tecnicas`, `test_frutas_na_historia`, `test_frutas_no_inventario` passam; `test_compila` segue com os mesmos 11 scripts que já não compilavam (aposentados, anim_editor/studio, RenderSkyProcedure).
- Captura real (weston headless + Vulkan, sem janela): `tools/dev_tests/captura_magu_nova.gd` → `/tmp/magu_*.png`.

## Limites
Sem playtest humano; **sem sonda de dois processos** (a replicação foi coberta por teste local das cópias remotas e pelo padrão da Kira, não por host+cliente reais); sons sintéticos nunca ouvidos; no mapa de teste (piso liso) as luzes das explosões acendem em blocos (artefato do mapa); brilho do monstro mais fraco que o da Unreal; o corpo do jogador não gira para a mira enquanto segura (só a mira muda).

## Ajuste 06/12/2026
Dano ~2× (Z 60+38, X 140, C meteoro 30/teto 180, V aura 28/teto 230). `test_magu_nova` 29/0.
