# Cutscenes do Unity dentro do jogo (27/11/2026)

**Projeto Unity:** `~/dev/unity-assets-cutscenes` (Unity 6000.5.9f1, URP, Timeline + Cinemachine 3; ver o `README.md` e `Docs/MISSAO3_CUTSCENE.md` de lá). Conecta ao Claude/Codex pelo MCP oficial `unity-editor-mcp` e pelo painel do Unity CLI do JJJ.

## Cadeia
1. Unity: o construtor `Assets/Editor/CutsceneMissao3Builder.cs` monta a cena e as Timelines; `Renderizar("1"|"2", 24)` grava os quadros (`Exports/video/ato<N>/`).
2. `ffmpeg -framerate 24 -i frame_%05d.png -c:v libtheora -q:v 7 -pix_fmt yuv420p assets/cutscenes/<nome>.ogv` (Theora é o único formato de vídeo do Godot 4).
3. Godot: `src/historia/cutscenes/cutscene_de_video.gd` toca o `.ogv` em tela cheia, com o jogo pausado; Esc/Enter/Espaço/clique pulam (depois de 0,4 s).

## Missão 3 — Resgate o Baú
- `assets/cutscenes/missao3_oferta.ogv` (20 s): toca quando a missão COMEÇA (`RegrasDoResgateDoBau.fase` vai de "" a "procurando").
- `assets/cutscenes/missao3_entrega.ogv` (29 s): toca quando a missão é ENTREGUE (`estado_da_missao` vira "entregue"; a recompensa 20 moedas + 700 XP + Ushi Ushi no Mi (Girafa) já foi paga pela tabela `Missoes` — o vídeo só apresenta).
- Gatilho em `ResgateDoBau._observar_cutscenes` (a cada 0,5 s): só transições vistas AO VIVO; a 1ª leitura grava a linha de base, então carregar um save (ou uma missão já entregue) não toca nada. Espera o menu (janela do Barba Negra) fechar. `cutscenes_ligadas = false` desliga; `tocador` é trocável (testes).
- Testes: `test_cutscene_missao3` 19/19 (arquivos, pausa/despausa, pulo e graça, os 5 casos do gatilho, recompensa intacta).
- Captura real do jogo: `tools/dev_tests/captura_cutscene_missao3.gd` (display invisível; fotos em `art_src/validation/cutscene_missao3/`).

## Evidência no jogo real (27/11/2026)
Modo História real, com renderizador (software, display invisível): `art_src/validation/cutscene_missao3/`. Ao aceitar a missão, a OFERTA tocou em tela cheia com o jogo pausado ("Esc · pular", título e fala legíveis); ao pular, o jogo voltou despausado com a missão "Resgate o baú 0/1" e a bússola do Baú; ao entregar, a recompensa foi paga (XP 0 → 700) e a ENTREGA tocou. NÃO conferido nessa rodada: a fruta guardada em N › FRUTAS (a propriedade lida deu "?"; a regra de entrega não foi tocada e já tem teste próprio) e o áudio (não há).

## Decisões (benefício / custo / risco / gatilho)
- **Vídeo pré-renderizado, não Timeline no Godot.** Benefício: leva o que se faz no Unity ao jogo sem reimplementar Timeline/Cinemachine; custo: ~2–3 MB por ato, sem áudio ainda, não reage ao visual do jogador (roupa, fruta, tamanho). **Gatilho:** quando a cutscene precisar do corpo real do jogador, refazer em Godot (AnimationPlayer).
- **Recompensa continua no código do jogo** (tabela `Missoes`), não no vídeo: o vídeo não pode pagar nem deixar de pagar. Por isso os "Signal Emitters" do Unity (próximo passo anterior) deixaram de ser necessários nesta abordagem.
- **Ordem:** a recompensa é paga e depois o vídeo apresenta (a janela do Barba Negra paga na hora; o vídeo toca ao fechar). Aceita o custo de a HUD já mostrar o texto de recompensa antes.

## Limitações conhecidas
- Personagens/baú/moedas/fruta do vídeo são PROVISÓRIOS (cápsulas, cubos); sem áudio; cortes secos.
- Em multiplayer o vídeo pausaria só quem o vê (o jogo é offline hoje); revisar se virar online.
- O vídeo é fixo em 1280×720; em telas maiores é esticado (`expand`).
- Em máquina lenta (renderizador por software, medido) o vídeo pode tocar mais devagar que o relógio.
