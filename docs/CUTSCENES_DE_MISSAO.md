# Cutscenes de missão (todas as missões)

> **03/12/2026: o estilo da Missão 3 vale para TODAS as missões** (pedido do dono). Base comum `CenaDeMissao` (`src/historia/missoes/cena_de_missao.gd`),
> disparada por `CenasDeMissao` (`cenas_de_missao.gd`, ligado no `ModoHistoria`). O Baú herda da base e mantém a cena própria (abaixo).

## Cena genérica (as 11 outras missões)
| Ato | Planos (s) | O que acontece |
|---|---|---|
| Oferta (13,2) | 3,0 · 4,2 · 2,2 · 3,8 | ampla com o título ("MISSÃO 1…5" na Ilha Inicial; "MISSÃO · ILHA DOS MACACOS" nas ilhas), o NPC acena · close com a fala `oferta` · o jogador acena · os dois de lado, cartão do OBJETIVO (`tarefa`) e a fala `andamento` |
| Entrega (11,0) | 3,4 · 4,2 · 3,4 | close com `pronta` · "MISSÃO CUMPRIDA", chuva de moedas (se paga moedas), cartões (XP, moedas, fruta, barco, pães, equipamento — só o que a tabela paga), o jogador comemora e o NPC aplaude · fala `concluida` sobre o ombro do jogador |
| Entrega solo (7,2) | 4,2 · 3,0 | NPC a mais de 14 m (missões de evento terminam em luta/duelo): a câmera gira à frente do jogador comemorando, título e cartões |

- **Gatilho:** transições vistas ao vivo, lidas no próprio sinal `mudou` (`→ aceita` de missão oferecida por NPC = oferta; `→ entregue` = entrega).
  O **treino** não tem "aceita" ao vivo (aceita e entrega no fim da 1ª sessão): a oferta toca ao **chegar perto do instrutor** (≤ 5 m), uma vez por save
  (`sistemas.cenas_de_missao.ofertas_vistas`, gravado só quando a cena toca). Espera 1,2 s de respiro (quem causou a entrega fecha o próprio fim),
  menu fechado, nenhuma outra cutscene (`CenaCinematografica.alguma_rodando`), nenhuma sessão de treino e o jogador livre; pedido com mais de 45 s é descartado.
- **Ordem com o Buggy:** entregar o treino também chama a chegada do Buggy; ela espera `CenasDeMissao.ocupado()` (a recompensa vem antes do evento).
- **NPC em cena:** a cena marca o NPC com `em_cena`; o instrutor deixa de aplicar a pose animada própria enquanto isso (senão apagava o gesto da cena).
- **Lugar livre:** o jogador vai para a 1ª direção (girando de 30 em 30°) com chão na altura do NPC, sem parede no meio e com espaço; as câmeras
  de lado ficam do lado sem parede (ver docs/erros.md, 03/12/2026).
- **Textos e recompensas:** sempre da tabela `Missoes` (a cena não paga nada). Missão nova na tabela ganha cutscene sem código novo.
- **Som:** SEM MÚSICA (pedido do dono, 03/12/2026: "tira a musiquinha"; as trilhas saíram do jogo e do sintetizador). Só efeitos, em
  `assets/audio/missoes/` (`tools/audio/sintetizar_missao3.py`): moedas (genérica) e, no Baú, `bau_pousa`, **`bau_abertura`** (som próprio da
  abertura, pedido do dono: fecho destrava 0 s · dobradiça range 0,25–1,05 s · batente 1,05 s · brilho do tesouro até 2,5 s; a tampa e as moedas seguem
  esse tempo) e `fruta_surge`.
- **Arte:** `assets/ui/missoes/` (Codex): faixa, cartão, ícones de XP, moedas, objetivo, barco, pão, item.
- **Testes:** `tools/dev_tests/test_cenas_de_missao.gd` (gatilho + oferta/entrega de cada missão com o NpcDaIlha real + solo + pular);
  captura no jogo real: `tools/dev_tests/captura_cenas_de_missao.gd` → `art_src/validation/cenas_de_missao/`.
- **GATILHO:** 2ª missão com cena própria → gestos em recurso de dados compartilhado.

# Cena própria da Missão 3 — Resgate o Baú

> **03/12/2026: a cutscene agora roda NO MOTOR (Godot), não é mais vídeo.** Decisão do dono: personagens reais, som (trilha retirada depois, a pedido), animação de corpo,
> transições suaves e arte de UI do Codex. Os vídeos `.ogv` e o tocador `CutsceneDeVideo` saíram do jogo (ficam no histórico do git). O projeto Unity
> `~/dev/unity-assets-cutscenes` continua existindo como protótipo de roteiro; o histórico da versão em vídeo está no fim deste arquivo.

## Como funciona
- **Roteiro:** `src/historia/resgate_bau/cena_do_resgate_do_bau.gd` (`CenaDoResgateDoBau`). Monta os planos de câmera a partir da posição REAL do
  Barba Negra do mapa e do jogador (o jogador é posto a 3 m dele, de frente) e toca pelo motor de cutscenes `CenaCinematografica` (o mesmo da chegada
  do Buggy: tarjas, legendas, vinheta, fades, ESC pula).
- **Poses:** cada plano tem um método `_o<N>` / `_e<N>` que calcula a pose de corpo (`pose_de_skill`) do Barba Negra e do jogador em função do tempo
  do plano: rir ("Zehahaha"), falar gesticulando, apontar, comemorar; o jogador acena, carrega o baú, estende, ergue a mão para pegar a fruta.
  Pular no meio não deixa nada pela metade: `_limpar` devolve jogador, Barba Negra, câmera, HUD e apaga os objetos da cena.
- **Objetos da cena:** o Baú misterioso (texturas do mímico, tampa num pivô na dobradiça), 14 moedas com balística própria (sem física),
  a Ushi Ushi no Mi (Girafa) no modelo voxel de `assets/models/akuma_no_mi/`, luzes.
- **Tela:** `src/historia/missoes/painel_de_missao.gd` (`PainelDeMissao`): faixa de título e cartões de recompensa com a arte do Codex em `assets/ui/missoes/`
  (originais em `art_src/references/cutscene_missao3/`). Sem a arte, cai numa moldura da `EstiloDaHistoria`.
- **Som:** só efeitos (sem música desde 03/12/2026, pedido do dono): baque do baú, `bau_abertura` (som próprio da abertura), moedas, a fruta surgindo.
- **Gatilho:** `ResgateDoBau._observar_cutscenes` (a cada 0,5 s), sem mudança de regra: só transições vistas AO VIVO (carregar save não toca); espera
  o menu do Barba Negra fechar. `cutscenes_ligadas = false` desliga; `tocador(ato)` é trocável (testes). Sem o Barba Negra no mapa, a cena não começa.
- **Recompensa:** continua paga pela tabela `Missoes` (20 moedas + 700 XP + Ushi Ushi Girafa) ANTES da cena; os cartões só leem a mesma tabela.

## Roteiro
| Ato | Plano (s) | O que acontece |
|---|---|---|
| Oferta | 1 (3,2) | ampla por trás do jogador, título "MISSÃO 3 · RESGATE O BAÚ", o Barba Negra ri |
| | 2 (4,0) | close: 1ª fala da oferta (`data/dialogos/bau.json`) |
| | 3 (4,0) | plano médio do outro lado: 2ª fala (a recompensa), gesticulando |
| | 4 (2,2) | sobre o ombro dele: o jogador acena |
| | 5 (4,2) | perfil → por cima do ombro: ele vira e APONTA para a direção real do mímico; fala "andamento" |
| Entrega | 1 (3,0) | o jogador com o baú nos braços |
| | 2 (3,4) | close: "pronta", rindo |
| | 3 (2,6) | o jogador estende e pousa o baú entre os dois (baque) |
| | 4 (3,0) | a tampa ABRE, luz dourada, moedas saltam; "MISSÃO CUMPRIDA", +700 XP, +20 moedas |
| | 5 (4,0) | a fruta sobe girando; ele ergue os braços; cartão da fruta |
| | 6 (3,0) | a fruta voa até a mão do jogador e é guardada |
| | 7 (3,6) | fala final ("concluida"), rindo; corta para o jogo |

## Testes e evidência
- `tools/dev_tests/test_cutscene_missao3.gd` (headless): áudio e arte presentes, os 5 casos do gatilho, os dois atos num mundinho com o NpcDaIlha real
  (trava/destrava, câmera, poses, título, virar para o mímico, tampa abre, 14 moedas no chão, fruta sobe, 3 cartões, nada sobra na árvore), recompensa intacta.
- `tools/dev_tests/captura_cutscene_missao3.gd`: o jogo real (mapa de verdade) num display invisível; fotos de cada plano em `art_src/validation/cutscene_missao3/`.

## Limitações conhecidas
- Em multiplayer a cena é LOCAL (quem aceitou/entregou vê); o jogo para quem vê não pausa (o jogador fica travado e imune).
- As poses são ângulos de osso escritos à mão (não há clipe de animação do Barba Negra); a leitura final depende do playtest.
- **GATILHO:** uma 4ª cutscene com gestos → levar as poses para um recurso de dados compartilhado (hoje Higuma, Buggy e esta têm as suas).

---
## Histórico: versão em vídeo (27/11/2026 → 03/12/2026)
Unity 6000.5 (Timeline + Cinemachine 3, `Assets/Editor/CutsceneMissao3Builder.cs`) → quadros → `ffmpeg … -c:v libtheora` → `assets/cutscenes/missao3_*.ogv`
tocados por `CutsceneDeVideo` com o jogo pausado. Personagens eram cápsulas/cubos, sem áudio, cortes secos — por isso o dono pediu a versão no motor.
