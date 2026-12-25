# Moku Moku no Mi (nova, 02/12/2026) + Goro Goro V em área

Reconstruída primeiro no Unreal (`~/dev/unreal-akuma`, `MokuRules.h`, `MokuAbilities.*`) e portada para o
Modo História. **Substitui** a Moku Mine Piece antiga: `moku_moku_mine_piece` saiu da loja (`fora_da_loja`) e
saves antigos viram `moku_moku` (`CatalogoFrutasMinePiece.LEGADAS`). Código antigo mantido no repositório.
Regra do dono: **toda técnica solta fumaça (nuvens) e partículas (fiapos)**; logia sem intangibilidade.

| Tecla | Técnica | Custo | Recarga | O que faz |
|---|---|---|---|---|
| Z | White Blow | 20 | 4 s | punho de fumaça reto, 14 m, 28 de dano, empurra e levanta |
| X | White Snake | 35 | 9 s | serpente lenta que **persegue** (curva 3,2 rad/s, procura a 11 m), 22 de dano + prende 1,5 s |
| C | White Launcher | 35 | 10 s | o corpo **vira fumaça** (modelo some; se recompõe 0,3 s depois) e dispara como jato (~9 m em 0,28 s), 24 no caminho, explosão de fumaça no fim |
| V | White Out | 50 | 20 s | nuvem de **14 m** no chão mirado (4–26 m), 5 s, tique de 5 a cada 0,5 s, teto 35 por alvo, puxa para o centro; **inimigos dentro ficam AMARELOS, vistos através da fumaça, só na tela de quem usa a fruta** |
| F | Corpo de Fumaça | 15 + 6/s | 6 s ao sair; **dura no máximo 10 s** | o corpo vira um **núcleo de fumaça que gera e suga a fumaça em volta** (não a silhueta do corpo) e **voa livre** (14 m/s seguindo a câmera; Espaço sobe, Ctrl desce, Shift ×1,35). Sem intangibilidade (apanha normal); Z/X/C/V, F de novo, energia zerada ou morte desfazem. Colide com o mapa |

Segurar e soltar (como a Gura): preparo 0,2/0,35/0,3/0,6 s; o corpo fica preso enquanto segura.

**Código:** `src/combat/moku/` — `moku_regras.gd` (números), `moku_moku.gd` (fluxo no controlador), `moku_efeito.gd`
(as quatro técnicas, servidor dá o dano), `moku_fumaca.gd` (fumaça/fiapos/som). Ganchos em
`frutas_do_mod/controlador.gd` (`moku`, RPC `mostrar_moku`). Assets: `assets/moku/` (textura da bolha e 4 sons
sintéticos gerados por `unreal-akuma/Scripts/gerar_assets_moku_goro.py`).

**Armadilha (medida 02/12/2026):** no Godot 4.6.3, **CPUParticles3D com `vertex_color_use_as_albedo` sai PRETA**
(RTX 3050 e llvmpipe, isolado numa cena mínima); a GPUParticles3D com `ParticleProcessMaterial` sai certa.
Por isso `MokuFumaca` usa GPUParticles3D. Outros efeitos do projeto ainda usam o caminho que sai preto
(`vfx_goro_mine_piece`, `poder_vfx`, `poder_da_fruta`, `rastro_de_poder`, `vfx_fruta_mine_piece`) — não corrigidos aqui.

## Forma, som e cor (pedido do dono 02/12/2026: "falta dar forma e sons à fumaça, esbranquecer")
- **Forma:** `moku_forma.gd` — corpo de LÓBULOS 3D (esferas com ruído que ferve, borda macia por fresnel, shader próprio):
  Z punho (nós dos dedos à frente, antebraço se desfazendo), X serpente de 16 gomos sobre o rastro real, C ponta de lança
  à frente do peito + jato saindo dos pés (rastro no chão; rajada final À FRENTE, não no corpo), V cúpula girando que cresce com o raio. Ao acabar, incha e se dissolve (0,35 s; V 0,9 s).
  Medido: 52 FPS médio / 43 mínimo durante as técnicas (igual a antes das formas).
- **Som por fase:** carga própria de cada técnica, disparo próprio (soco, serpente, tiro do jato, nuvem), impacto ao
  acertar, vento contínuo na V. Vêm de `assets/mine_piece/frutas/moku/sons/` (do mod, local, fora do git); sem eles,
  os sintéticos de `assets/moku/audio/` (`MokuFumaca.RESERVA`).
- **Branco:** textura e cor do material brancas puras, opacidade 0,93.

## Goro Goro (Mine Piece) — V = Mamaragan em área

Só o V mudou (Z/X/C seguem Vari/El Thor/Sango). `src/combat/goro_mine_piece/goro_tempestade.gd`:
círculo de 8 m no chão mirado, **1 s de aviso sem dano** (disco azul pulsando + nuvem crescendo), depois 5 s
de raios a cada 0,2 s (raio 2,6 m, 16 de dano, levanta, 50% de chance de mirar alguém dentro), teto 64 por alvo.
Custo/recarga do V antigo. Raigo (29) ficou inalcançável (dependia do Mamaragan canalizado antigo).

## F e realce do V (pedido do dono 02/12/2026)
- `moku_corpo.gd` (`MokuCorpo`): servidor liga/desliga e drena; estado aos convidados por `mostrar_moku("corpo")`; o voo é
  aplicado na máquina dona do corpo (`MokuMoku.velocidade` com o `MoveFrame`). Modelo escondido por meta
  `moku_corpo_de_fumaca` (`Player._atualizar_visibilidade_corpo`). F roteado em `HistoriaHud` (antes do voo genérico).
- O dreno soma a regeneração real (`HealthController.regen_energia_agora`, fonte única extraída do `regenerar`):
  sem isso a regen da história (+24/s no nível 20) vencia o dreno e o voo nunca acabava.
- Realce: `MokuEfeito._realcar` põe `material_overlay` amarelo (`no_depth_test`, prioridade máxima) nos alvos dentro do
  raio, só onde `dono._is_authority`; restaura o overlay anterior ao sair do raio ou quando a nuvem acaba.
- O Unreal ainda tem o V de 9 m e não tem o F (só o Godot foi alterado neste pedido).

## Testes
- `tools/dev_tests/test_moku_nova_jogo.gd` (47/47, inclui F e realce) e `test_goro_v_area.gd` (11/11), no controlador real da história.
- `tools/dev_tests/captura_moku_goro.gd`: captura renderizada + FPS (`DISPLAY=:98` Xwayland sobre weston headless,
  `VK_ICD_FILENAMES=.../nvidia_icd.json`, nunca na tela do dono). Medido: 45–58 FPS durante as técnicas.
- `test_moku_mine_piece.gd` removido (testava a ficha antiga, que saiu da loja).

## Falta
Playtest humano; ícones das técnicas (HUD mostra nomes); sons reais; o X é o golpe menos visível; Moku não
recebe o ajuste ×4 do ciclo das logias (id novo).

## Rede com 2 processos (02/12/2026)
`tools/dev_tests/net_historia_moku_{host,client}_probe.gd` (`SOP_TECLA=Z|X|C|V|F` nos DOIS processos; host primeiro; headless,
loopback). O convidado pede; o host confere no SERVIDOR, o convidado confere no mundo DELE. Resultado, 0 falhas:
Z 28 / X 22 / C 288 / V 2520 de dano real (anel de 72 alvos; no V o anel vai para onde a nuvem caiu, até 26 m); C: o corpo
vira fumaça no servidor E no convidado e volta; F: liga no servidor, o modelo do convidado some e o LIMITE DE 10 s do
servidor devolve o corpo. Cópias visuais (`MokuEfeito`) chegam em todas.
Limites: sem latência/perda simuladas, sem tela (não valida a fumaça desenhada nem o realce amarelo do V no convidado).
Armadilha: o host precisa esperar o convidado terminar de medir (sair cedo derruba a sessão e o convidado lia um jogador liberado).

## Camada 2D (02/12/2026)
`MokuVeu`: véu de fumaça na tela de quem está na fumaça — F e C leve nas bordas; dentro do V de outro jogador a tela fica
quase branca (o V cega); dentro do próprio V só um véu leve (os alvos amarelos continuam visíveis). Abaixo do HUD.

## Dispersão, tremor e o V que cega em rede (02/12/2026, pedidos do dono)
- **Dispersão como a do V em todos:** a forma de todo golpe (e do F) se desfaz em 0,9 s, e a ZONA do golpe se dispersa
  (`MokuFumaca.dispersar`: bolhas lentas de 2,2 s, a vida do rastro do V, espalhadas pelo volume do golpe — Z no fim do
  alcance, X ao longo do corpo da serpente, C à frente, F onde estava o núcleo).
- **Tremor de impacto** (`TremorDeImpacto` + `CameraRig.pedir_impacto`): trauma², ruído contínuo de senos e coice elástico
  para longe do impacto; queda com a distância (nada além de 28 m). Dispara no CONTATO: Z/X em alvo ou terreno (agora
  batem em parede/relevo em vez de atravessar), C em cada alvo e na rajada final, V quando a nuvem cai. Servidor decide e
  manda o evento "tremor" aos convidados. Teste: deslocamento 0,31 m com força 0,8; assenta em ~1 s.
- **V que cega, em rede com tela:** host lança o V sobre o convidado; o véu do convidado chega a 0,85 (foto: tela quase
  branca, só contornos). Sonda `SOP_TECLA=CEGO` (convidado em DISPLAY=:98; host headless OU também com tela).
  Com tela dos DOIS lados (02/12): host (dono) véu 0,15 e HUD legível; convidado 0,85, quase cego. O cinza na tela do
  dono vem da nuvem 3D quando a câmera dele está junto da borda da cúpula, não do véu.

## C em 3D (02/12/2026, pedido do dono: luta aérea)
O White Launcher segue a mira para cima e para baixo (`MokuEfeito.criar` guarda a direção cheia só no C;
`MokuRegras.velocidade_do_jato`). Não atravessa o chão: no chão, mirando para baixo, o jato desliza rente ao solo.

## Ajuste 06/12/2026
Knockback maior (Z 17, C 15) e o inimigo do Mine Piece agora se inclina ao apanhar (reação procedural em `personagem_mine_piece.gd`). `test_reacao_de_dano_inimigo` 4/4.
