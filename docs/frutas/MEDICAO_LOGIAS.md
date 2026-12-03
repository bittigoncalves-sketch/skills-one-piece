# Medição das logias (Moku, Pika, Goro) — ciclo 1, 02/12/2026

Meta do dono (/goal): aprimorar Goro Goro, Pika Pika e Moku Moku em ciclos — redesenhar, mecânicas únicas, medir custo de FPS, visual,
testes automáticos e dano em combate. **Ferramenta:** `tools/dev_tests/medir_logias.gd` (headless; `SOP_FRUTAS=moku,pika,goro`,
`SOP_TECNICAS=25,30`). Reequipa a fruta entre técnicas (uma técnica deixava estado preso na seguinte e a medição lia 0).
Alvo: `BonecoDeDuelo` imóvel a 9 m, 6 s de janela. Linha de base do jogo parado: ~11,5 ms de script e ~5,4 ms de física por quadro, 2803 nós.
**Limite:** headless não tem draw calls/triângulos (colunas `draw_pico`/`tri_pico` saem 0); ms de script/física é o custo de CPU, não de GPU.

## Linha de base (ANTES do ajuste de combate) — dano por 1 alvo

| fruta | técnica | energia | dano | dano/energia | 1º dano | nós (pico) | emissores (pico) | script extra ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Moku | 21 White Fist | 117 | 18,5 | 0,16 | 0,43 s | 113 | 73 | 3,1 |
| Moku | 23 White Vine | 247 | 30,8 | 0,12 | 0,53 s | 161 | 82 | 2,0 |
| Moku | 25 White Launcher | 247 | 14,0 | 0,06 | 0,78 s | 19 | 4 | 0,7 |
| Moku | 30 White Out | 297 | 18,0 | 0,06 | 1,78 s | 244 | 192 | 2,2 |
| Pika | 21 Laser | 147 | 32,2 | 0,22 | 0,58 s | 26 | 11 | 12,1 |
| Pika | 22 Amano-Iwato | 597 | 40,0 | 0,07 | 1,03 s | 26 | 11 | 7,6 |
| Pika | 24 Yata no Kagami | 197 | 21,9 | 0,11 | 0,88 s | 55 | 45 | 11,8 |
| Pika | 27 Aceleração | 297 | 21,0 | 0,07 | 0,98 s | 200 | 137 | 7,0 |
| Pika | 29 Yasakani no Magatama | 397 | 6,0 | **0,015** | 1,93 s | **844** | 78 | **12,3** (pico 55,7) |
| Goro | 21 Vari | 197 | 29,2 | 0,15 | 0,43 s | 48 | 15 | 4,8 |
| Goro | 22 El Thor | 397 | 48,9 | 0,12 | 0,73 s | 59 | 9 | 2,0 |
| Goro | 23 Sango | 397 | 30,0 | 0,08 | 1,08 s | 433 | 199 | 2,1 |
| Goro | 25 Mamaragan | 797 | **0** | 0 | — | 68 | 30 | 6,8 |
| Goro | 29 Raigo | 1497 | 0 na janela de 6 s (meteoro cai em até 16 s; ver teste, que mede a explosão) | — | — | 67 | 26 | 2,8 |

Referência (Mera nova, mesma régua): dano/energia 0,7–1,3; um X (110) tira 100 de um bandido de 250.

## Achados
1. **Dano 5–10× abaixo da referência.** O número do mod (÷10) é fiel mas rende 0,06–0,22 por ponto de energia: ~14 White Fists para matar um bandido.
2. **Três técnicas quase inúteis para combate:** Yasakani (6 de dano por 397 de energia, e a mais cara em CPU: 844 nós, pico de 55,7 ms de script), Mamaragan (0 de dano: NÃO é golpe, é buff de 60 s de tempestade que libera o Raigo; o dano está no Raigo, 1500 de energia, meteoro que leva até 16 s para cair — medir com janela de 20 s) e White Launcher/Out/Amano-Iwato (0,06–0,07).
3. **Custo de execução:** Yasakani (844 nós), Sango (433 nós/199 emissores), White Out (244/192) e Aceleração (200/137) são as de maior custo; Laser e Yata no Kagami gastam 12 ms de script por quadro enquanto ativos.

## Ciclo 1 — feito
- `PerfilDeFrutas.AJUSTE_DE_COMBATE` (×4 nas três): multiplica o dano de TODAS as técnicas da fruta; `escala_do_mod(id)` é a única porta. Passou a valer em `moku.gd`, `pika.gd`, `luz_pika.gd`, `golpes_mine_piece.gd`, `municao_mine_piece.gd` (punho), `tornado_moku.gd`, `onda_de_impacto_mine_piece.gd`, no corte da espada de luz (`catalogo.gd`, `multiplicador`) e, pelo perfil, em todo o Goro. A vida do tornado do Moku (quebrável) NÃO escala.
- `SessaoDeTecnicaMinePiece.fruta_id` (o executor paralelo recebe a sessão, não o controlador).
- Testes: `test_moku_mine_piece` 27/0, `test_pika_mine_piece` 36/0, `test_goro_mine_piece` 64/0 (as constantes de dano esperadas agora usam ×4).

- **Pika Yasakani redesenhado** (`pika.gd`: `YASAKANI_FLECHAS_POR_TICK 5` (era 8), `YASAKANI_IMPRECISAO 14` (era 35), `YASAKANI_DANO_DA_FLECHA 2,4`): no teste oficial (alvo grande, na altura do salto) a rajada fere **104** (0,26 dano/energia, antes ~0,06 mesmo com ×4) e cria **95 flechas** em vez de ~240 (menos nós/ms). `test_pika_mine_piece` 36/0.
  **Limite da medição:** o `medir_logias.gd` não acerta o Yasakani com o `BonecoDeDuelo` (hurtbox pequena, o corpo salta e atira na horizontal); para essa técnica vale o teste oficial. Corrigir a mira da ferramenta é pendência.

## Medição depois do ×4 (ciclo 2) — dano por 1 alvo, 6 s

| técnica | dano | dano/energia | | técnica | dano | dano/energia |
|---|---:|---:|---|---|---:|---:|
| Moku White Fist | 148 | 1,27 | | Pika Aceleração | 84 | 0,28 |
| Moku White Vine | 123 | 0,50 | | Goro Vari | 117 | 0,59 |
| Moku White Launcher | 56 | **0,23** | | Goro El Thor | 196 | 0,49 |
| Moku White Out | 72 | **0,24** | | Goro Sango | 168 | 0,42 |
| Pika Laser | 129 | 0,88 | | Goro Mamaragan | 0 (buff) | — |
| Pika Amano-Iwato | 160 | **0,27** | | Goro Raigo | meteoro em até 16 s (janela curta) | — |
| Pika Yata no Kagami | 88 | 0,44 | | Pika Yasakani | 104 no teste oficial | 0,26 |

As de golpe único agora ficam em 0,4–1,3 (Mera nova 0,7–1,3). Ainda fracas: Launcher, White Out, Amano-Iwato, Aceleração e Yasakani (0,23–0,28 — são as caras/de utilidade). Custo de execução: Sango 460 nós/211 emissores, Aceleração 200/126, White Out 244/192, Yasakani ~95 flechas.

## Ciclo 2 — mecânica única por fruta (`src/combat/frutas_mine_piece/mecanica_logia.gd`)
Um só gancho, `MecanicaDaLogia.ao_ferir`, chamado por `MundoMinePiece.ataque_em_area` (porta única de dano das três): pilhas por ALVO que se desfazem sozinhas.
- **Goro — Sobrecarga:** 4 acertos → descarga de 40 no alvo + arco de 50 % para quem está a ≤3,5 m (relâmpago e faíscas). É a passiva "Sobrecarga Voltaica" que a ficha declarava e nunca existiu.
- **Pika — Ofuscar:** 1º acerto marca (4 s); cada acerto seguinte com a marca viva solta eco de +20 % do dano.
- **Moku — Sufocar:** 3 acertos → alvo envolto e preso 1,2 s (recarga de 4 s por alvo: sem prisão eterna).
- Teste novo `test_mecanica_logia` 14/14 (inclui o gancho real em `ataque_em_area`); regressão: Moku 27, Pika 36, Goro 64, `test_logias_refatoradas` 30.
- **Limites:** o efeito visual da mecânica só sai no servidor (host); em rede, o cliente vê o dano mas não o relâmpago/eco — pendente replicar (gatilho: teste de 2 processos). Sem HUD de pilha (StatusFX não tem ícone novo): pendente. Números (4/20 %/3, 40, 1,2 s) são de primeira mão, sem playtest.

## Ciclo 3 — ajuste por técnica das fracas (`Balance.gd`, `golpes_mine_piece.gd`)
White Out 18→45, White Launcher 11→28 (só Moku), Amano-Iwato (`laser_pe`) 24→60, Aceleração (`mergulho`/`impacto_mergulho`) 20/21→45/48. Remedido: **Amano-Iwato 432 de dano (0,72/energia)**, **Aceleração 194 (0,65)**. Moku 25/30: a ferramenta mediu 0 (o `BonecoDeDuelo` esquiva do soco/estouro; o teste oficial com alvo próprio passa: `test_moku_mine_piece` 27/0, `test_pika_mine_piece` 36/0) — os valores novos do Moku valem pelo teste, não pela medição.

## Ciclo 3b — draw calls e triângulos (render por software: weston invisível + Xwayland + lavapipe)
`SOP_JANELA=120 DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 -s tools/dev_tests/medir_logias.gd`. Contagem de draw calls/primitivos é exata (não depende da GPU); ms de script no render por software NÃO vale (~190 ms/quadro, é a lavapipe). Cena parada: **325 draw calls, 148.732 triângulos** (o mapa de teste).
Técnicas confiáveis nesta rodada: **White Fist +51 draws / +2.810 tri**, **White Vine +117 / +4.654**, **White Launcher +63 / +1.354** — o efeito custa de 15 a 36 % em draw calls e 1–3 % em triângulos sobre a cena. As demais linhas da rodada (White Out em diante) saíram com `nos_pico=0`: a técnica NÃO disparou no modo renderizado depois da 3ª (a reequipagem entre técnicas é instável com render) — não usar esses números. **Pendência:** estabilizar o disparo no modo renderizado (rodar 1 técnica por processo: `SOP_TECNICAS=30` etc.) e repetir.

## Ciclo 4 — custo do Sango e indicador das pilhas
- **Sango:** o visual (faíscas + coluna do raio + marca de chão) agora sai só no 1º raio de cada tick; o dano continua em TODOS (`tecnicas_goro_mine_piece.gd`, `raio_do_ceu(..., visual)`). Medido (headless): **460→252 nós (−45 %) e 211→125 emissores (−41 %)**, dano 168→360 na janela (a Sobrecarga do Goro soma descargas ao Sango: 0,9 dano/energia — o mais alto do kit; vigiar no playtest). `test_goro_mine_piece` 64/0.
- **Indicador das pilhas no mundo** (`MecanicaDaLogia._indicador`): uma esfera por carga sobre a cabeça do alvo (Goro azul-branco ×4, Pika dourado ×1, Moku branco ×3), acesas até a pilha atual, apagam sozinhas. Só desenha com janela (nada em headless). **Rede:** todo VFX das logias Mine Piece (`fx_*` do Goro, etc.) já é local ao host — não há replicação desses efeitos hoje; o indicador segue a mesma regra (limite do sistema, não só da mecânica novo).
- Medição renderizada confiável: rodando **uma técnica por processo** (`/tmp/gpu_loop.sh`, ~6 min cada).

## Ciclo 4b — draw calls e triângulos das 14 técnicas (uma técnica por processo, lavapipe)
Cena parada: 325 draw calls / 148.732 triângulos. Valores = pico durante a técnica menos essa base.

| técnica | nós (pico) | draw calls + | triângulos + | leitura |
|---|---:|---:|---:|---|
| Moku White Fist | 112 | 54 | 2.832 | confiável (corpo parado) |
| Moku White Vine | 162 | 116 | 4.644 | corpo sobe: câmera vê mais mapa |
| Moku White Launcher / White Out | 15 / 243 | 0 / 0 | 0 / 0 | pico abaixo da base (o enquadramento muda); só os nós valem |
| Pika Laser | 20 | 0 | 3.872 | confiável |
| Pika Amano-Iwato | 48 | 6 | 2.284 | confiável |
| Pika Yata no Kagami | 56 | 367 | 7.538 | corpo salta e zigue-zagueia: câmera vê mais mapa |
| Pika Aceleração | 200 | 0 | 1.080 | corpo sobe; só os nós valem |
| Pika Yasakani | 91 (era 119) | 96 | 64.264 | corpo salta ~5 m: **a maior parte dos triângulos é mapa novo na câmera, não o efeito** |
| Goro Vari / El Thor | 60 / 50 | 10 / 30 | 340 / 3.566 | confiável |
| Goro Sango | 327 | 0 | 542 | só os nós valem |
| Goro Mamaragan | 31 | 0 | 0 | buff |
| Goro Raigo | 40 | 114 | 2.282 | meteoro + clarão |

**Limite honesto:** quando o corpo da técnica muda a posição da câmera (Yasakani, Yata, Vine, Aceleração, Vari), o delta de draw/tri mistura efeito com o MAPA que passou a aparecer — não é custo do efeito. Para isolar, a ferramenta precisa de câmera fixa (pendente). Confiáveis: Fist, Laser, Amano-Iwato, El Thor, Raigo — todas abaixo de 4 mil triângulos e 115 draw calls extras (≤ 35 % da cena). Ação tomada com base na medição de NÓS: Sango −45 % e Yasakani 119→91 nós (o modelo 3D do dardo agora vai em 1 de cada 3 flechas; todas mantêm o traço).

## Ciclo 4c — camada 2D sobre o 3D
`MecanicaDaLogia._tela`: flash de tela (`ScreenFX.flash`) para o jogador local, mais forte quanto mais perto — descarga do Goro (azul-branco, até 14 m) e o véu branco de quem é envolto pela fumaça do Moku (se o alvo for jogador). O arco/fumaça 3D mostra ONDE; o 2D mostra que foi PERTO. **Não validado visualmente** (só compilou e passou o teste headless, onde a camada é inerte); precisa de captura renderizada ou playtest.

## Ciclo 5 — captura renderizada das mecânicas (`tools/dev_tests/captura_mecanica_logia.gd`)
Capturas no mapa de teste (lavapipe), alvo a 5 m. **Vistos:** descarga do Goro (flash azul-branco 2D + arco 3D + faíscas), esferas de pilha do Goro (ciano), marca/eco da Pika (esfera dourada) e 2 cargas do Moku (brancas) — todos legíveis, mas pequenos a 5 m (raio 0,15 já aumentado a partir da 1ª captura, que tinha 0,08 e não lia). **Não lido:** o véu 2D do Moku envolto e a fumaça (a captura é 10 quadros depois; fumaça fraca contra o céu). Goro ganhou recarga de 2,5 s por alvo (Sango enchia a pilha a cada tick); teste 16/16.
**Ainda pendente:** câmera fixa na medição (Yata no Kagami, White Vine), conferir o véu do Moku, playtest humano de equilíbrio, replicação de VFX em rede.

## Ciclo 6 — câmera fixa e cortes de custo (medição que isola o efeito)
`medir_logias.gd` agora, em modo renderizado, cria uma câmera fixa (fov 75, 9 m acima e 16 m atrás do meio jogador–alvo). Base: 550 draw calls / 151.464 triângulos. Valores = pico − base, depois de cada corte:

| técnica | antes (câmera fixa) draw / tri | depois draw / tri | corte |
|---|---|---|---|
| Goro Sango | 360 / 16.130 | **159 / 7.054** | teto de 48 emissores vivos em `VfxGoroMinePiece` (dano não depende do efeito) + visual só no 1º raio |
| Pika Yasakani | 38 / 44.960 | **38 / 2.160** | cilindro do traço da flecha 64→8 faces e sem anéis (era ~1,2 mil tri por flecha com halo); dardo 3D em 1 de cada 6 |
| Pika Aceleração | 279 / 6.544 | — | pendente |
| Moku White Out | 224 / 4.238 | — | pendente |
| Moku White Vine | 184 / 8.672 | — | pendente |
| Moku White Fist | 121 / 5.348 | — | ok |
| Goro Vari | 108 / 9.288 | 108 / 9.284 | ok |
| Pika Yata no Kagami | 130 / 3.932 | — | ok (o +367 anterior era câmera) |
| Pika Laser | 43 / 4.052 | — | ok |

Lição: o dardo 3D NÃO era o custo do Yasakani (45 → 42 mil ao reduzir 3×); era o cilindro de 64 faces. `BeamVisual3D.criar` usa 64 faces por padrão — **outros golpes com muitos feixes finos têm o mesmo custo** (gatilho: ao medir qualquer golpe com >10 feixes, reduzir `radial_segments`). Testes: Goro 64/64, Pika 36/36.

## Ciclo 7 — teto no VFX genérico e replicação em rede das mecânicas
- **Teto de 56 emissores vivos em `VfxFrutaMinePiece.particulas`** (Moku, Pika, Nikyu; dano não depende do efeito). Medido (câmera fixa, antes→depois): **White Out 224→60 draw calls, Pika Aceleração 279→147, White Vine 184→173** (a Vine é malha, não partícula: teto não ajuda; pendente). Testes: Pika 36/36, Moku 27/27.
- **Replicação em rede (2 processos, headless):** `MecanicaDaLogia.apresentar()` separa a APRESENTAÇÃO (descarga do Goro com arcos, fumaça do Moku, onda do eco da Pika, flash 2D) do dano; o host a executa e a manda ao convidado por `FrutaMinePiece.mostrar_logia` → `_logia_visual` (RPC unreliable, só aceita do servidor). Sondas `net_logia_host_probe.gd` + `net_logia_client_probe.gd`: o host aplicou o dano (42) e o convidado viu **2 emissores distintos** (faíscas da descarga + fumaça). **Ainda host-only:** as esferas do indicador de pilha, e o VFX base do Goro (relâmpagos, raios do céu) — limite do sistema inteiro das logias, não só das mecânicas novas.

## Ciclo 7b — véu 2D do Moku validado numericamente
Captura renderizada com o jogador como alvo da Sufocar, sem esperar quadros: `ScreenFX._flash = 0.20` logo após a fumaça (força 0,45 × escala de acessibilidade) e brilho médio da tela **130,6 → 141,6 (+8 %)**, diferença média por pixel 11,2. O véu chega e é **sutil de propósito** (não cega); o valor de força 0,45 pode subir se o playtest achar discreto demais. Limite: aferido por número, não por olho humano.

## Ciclo 8 — hipótese REFUTADA: sombra das partículas
Hipótese: cada emissor entrava também no mapa de sombra, dobrando os draws. Teste: `cast_shadow = OFF` em todas as partículas das logias e remedição (câmera fixa). Resultado: **White Vine 173→174, Aceleração 147→147, White Out 60→60, Laser 43→43, Yata 130→130** — sem ganho em draw calls (triângulos −5 a −35 %: Vine 8.672→6.376, Aceleração 4.510→3.838, White Out 4.242→3.230). A mudança fica (menos triângulos, inofensiva), mas **não explica** os draws. Variância entre rodadas do mesmo golpe aleatório: Sango 159→203 (raios sorteados). **White Vine fica em ~174 draw calls (≈ 32 % da cena, 550)**: aceitável; só reabrir se um perfil real de GPU (não lavapipe) mostrar gargalo. Gatilho: GPU real medindo >16 ms com a Vine.

## Ciclo 9 — tudo que era host-only agora vai ao convidado
- **VFX base do Goro** (faíscas, fumaça, clarão, marca, relâmpago, raio, feixe do El Thor, descarga do Vari, raio do céu): cada `fx_*` de `GoroGoroMinePiece` chama `_espelhar` → RPC `_fx_goro` (unreliable, só aceita do servidor). Todos os raios e faíscas das técnicas do Goro passam por esse funil; **sem teste de 2 processos dedicado** (a sonda cobre as mecânicas, não cada técnica do Goro) — validado só pela compilação e pelo teste de 64 casos do host.
- **Indicador de pilha** replicado (`TIPO_PILHA`): no convidado vira esfera solta na posição do acerto (grupo `indicador_logia`, substituída a <1,5 m, some em 6 s; não segue o alvo que se move). Sonda: **7 indicadores vistos**, 2 emissores (descarga + fumaça), host com 42 de dano — 0 falhas. Armadilha achada: nome do nó que levou `queue_free()` ainda existe no mesmo quadro e o novo vira `@Node3D@N` → usar grupo+meta, não nome.
- **Sons do Goro** também espelhados (`_som_goro`). **Sonda dedicada dos efeitos base** (`net_goro_fx_host_probe.gd` + `net_goro_fx_client_probe.gd`, convidado com a Goro equipada; o host dispara raio do céu, relâmpago, faíscas e clarão): o convidado recebeu 9 nós novos — 4 `MeshInstance3D` (raios/clarão), 1 `CPUParticles3D`, 1 `AudioStreamPlayer3D` e UI — 0 falhas. Armadilha de teste: um host que falha ao compilar fica ocioso segurando a porta 24565 e o host seguinte não sobe (checar `pgrep` antes de repetir). **Sons das frutas do controlador genérico (Moku, Pika, Nikyu) também espelhados** (`VfxFrutaMinePiece.som` → `FrutaMinePiece.mostrar_som` → `_som_fruta`, aceita só caminhos sob `res://assets/` e só do servidor); sonda: o convidado recebeu o som da Pika (1 `AudioStreamPlayer3D`), 0 falhas. **Nada do que as logias mostram ou tocam é host-only agora.**

## Ciclo 10 — GPU real (RTX 3050) e custo PARADO das frutas
Rodar na placa real é possível sem janela na tela do dono: `DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json godot --display-driver x11` (Xwayland sobre o weston headless; a apresentação é por software, então o tempo ABSOLUTO ainda é inflado — vale como comparação). Base 550 draws / 151.464 tri; script ≈ 21–41 ms/quadro na cena parada (varia ±5 ms entre rodadas).
- **Achado:** o custo era **fixo, não por técnica**: ter a fruta equipada, parada, somava Goro +10,6 ms, Moku +12 ms, **Pika +24–27 ms**; todas as técnicas da Pika mediam +17–26 ms mesmo o Laser (20 nós). Os nós novos ao equipar eram do **painel de técnicas** (`TecnicasHud`: Panel/Label/ColorRect/TextureRect por linha) — a Pika tem ~9 linhas, Goro 5, Moku 4: o custo cresce com as linhas. Causa provável: `atualizar_mine_piece` roda a cada quadro e chamava `add_theme_color_override` em 2 controles por linha (refaz o tema do Label mesmo com a cor igual).
- **Correção:** cache por linha (`_ultimo`): só toca nos controles quando texto/cor/bloqueio mudam. Remedição: **Pika 24–27 → 17,7 ms, Moku 12 → 8,9, Goro 10,6 → 11,7** (uma rodada, ±5 ms de ruído: o ganho da Pika parece real, o do Moku/Goro é indistinguível de ruído). **Ainda resta ~18 ms parados na Pika** — fonte não isolada (a espada de luz não é: não estava visível). GATILHO: perfilar a Pika parada com o profiler do Godot numa GPU/janela real antes de mexer mais.
- **GPU real, 14 técnicas** (draw extra / dano na janela): Vari 105/157, El Thor 87/235, Sango 143/208, Mamaragan 50/0, Raigo 90/0, White Fist 107/188, White Vine 174/246, White Launcher 0/0*, White Out 63/180, Laser 43/0*, Amano 163/432, Yata 130/88, Aceleração 147/194, **Yasakani 327/0*** (513 nós: ~150 flechas em 240 quadros; cada flecha = 2 draws do cilindro + halo → o Yasakani é a técnica visualmente mais cara; gatilho: >300 draws num golpe → reduzir flechas visuais). (*alvo esquivou na ferramenta.)
- Os testes `test_barra_de_itens`/`test_machado_habilidades` NÃO compilam com `-s` (armadilha dos autoloads: "Identifier not found: GameFlow/FruitNet" em MainMenu/Player.gd, anterior à mudança) e ficam em loop até o timeout — não servem como verificação do HUD; o painel foi exercitado pelo jogo renderizado das três frutas (sem SCRIPT ERROR).

## Ciclo 11 — CORREÇÃO do ciclo 10: o "custo parado" era aquecimento
O teste decisivo (mesma rodada, sem mudar nada): Pika parada logo após equipar = **29,9 ms**; repetindo a medição 100 quadros depois = **2,8 ms** (e 2,8 de novo). Desligar o painel de técnicas ou o controlador não mudou nada além disso (1,5 / 4,8 ms). Logo:
- **Retirado:** "ter a Pika equipada custa +24 ms parado", "o painel de técnicas era a causa" e "Pika 24→17,7 ms com o cache do painel". Era transitório (shaders/materiais/painel na primeira exibição, ~100 quadros depois de equipar), não custo fixo. O cache `_ultimo` do `TecnicasHud` **fica** (inofensivo, evita refazer tema à toa), mas **seu ganho não está provado**.
- **Todos os `extra_script_ms` medidos com 10–20 quadros de aquecimento estão contaminados** (Pika 17–26 ms, Moku 5–12, Goro 5–8). A ferramenta agora aquece 150 quadros antes de cada técnica. **RETRATAÇÃO:** os números "remedidos aquecidos" de Pika Laser (+1,2 ms), Aceleração (+1,1) e Moku White Fist (+1,7) eram de uma rodada em que a técnica NÃO disparou (gasto 0, nenhum nó criado) — o bloco A/B que desligava/religava o controlador (`process_mode`) deixava Moku e Pika sem disparar. O bloco foi removido; só o Goro Vari (+5,3 ms, gasto 197, dano 157) daquela rodada é válido. **O custo de SCRIPT por técnica de Moku/Pika NÃO está medido com aquecimento** (pendente: rodar `SOP_AQUECER=60` na GPU real). O que vale sobre custo continua sendo o visual (câmera fixa: draw calls, triângulos, nós).
- **Engasgo ao equipar: medido e REFUTADO no lado do script.** O monitor `TIME_PROCESS` do Godot só atualiza **1 vez por segundo** (a "curva" por quadro era uma amostra repetida de 1 s), então o "+30 ms por ~100 quadros" era uma média de 1 s que continha o instante de equipar. Cronometrando a chamada com `Time.get_ticks_usec`: **equipar Pika 21,9 ms, Moku 19,1 ms, Goro 4,7 ms (1ª vez) e 0,1 ms depois** — uma travada de ~1 quadro, única. Fica sem medir o custo de GPU na primeira exibição (shader/painel). GATILHO: só pré-aquecer se o playtest sentir travada ao equipar.
- **Armadilha de método:** `Performance.TIME_PROCESS`/`TIME_PHYSICS_PROCESS` são médias de ~1 s, não por quadro; somar o valor a cada quadro conta a mesma amostra várias vezes. Para custo por quadro, cronometrar com `Time.get_ticks_usec` ao redor do que se quer medir.
- **Lição de método:** qualquer medição de custo por quadro tem que descartar o transitório; checar sempre repetindo SEM mudar nada antes de atribuir causa.

## Ciclo 12 — cálculo de combate (a partir das medições na GPU real)
Alvo: bandido padrão de 250 de vida; barra cheia = 4000 de energia. Dano = o que a técnica tirou do boneco de teste na janela de 4 s (um único alvo, sem esquiva):

| técnica | gasto | dano | usos p/ matar 250 HP | energia p/ matar (% da barra) |
|---|---:|---:|---:|---:|
| Moku White Fist | 117 | 188 | 2 | 234 (6 %) |
| Moku White Vine | 247 | 246 | 2 | 494 (12 %) |
| Moku White Out | 297 | 180 | 2 | 594 (15 %) |
| Pika Amano-Iwato | 597 | 432 | 1 | 597 (15 %) |
| Pika Aceleração | 297 | 194 | 2 | 594 (15 %) |
| Pika Yata no Kagami | 197 | 88 | 3 | 591 (15 %) |
| Goro Vari | 197 | 157 | 2 | 394 (10 %) |
| Goro El Thor | 397 | 235 | 2 | 794 (20 %) |
| Goro Sango | 397 | 208 | 2 | 794 (20 %) |

Leitura: as três logias matam um bandido comum em 1–3 usos gastando de 6 % a 20 % da barra — **bem acima do que o baseline permitia (0,06–0,22 de dano por ponto de energia; agora 0,5–1,3)**. O custo é intencional (o ×4 de `AJUSTE_DE_COMBATE` + os ajustes por técnica) e vale para inimigos comuns; **contra chefes (vida alta) e grupos o balanço NÃO foi calculado**. Sem medição (alvo esquiva/buff): White Launcher, Laser, Yasakani (medido só no teste oficial: 104 de dano), Mamaragan, Raigo. Risco conhecido: se o playtest achar o kit forte demais, o botão é `AJUSTE_DE_COMBATE` em `perfil_de_frutas.gd` (valor único por fruta); se fraco contra chefe, subir só as técnicas de área. GATILHO: revisar com dados de playtest.

### Contra vida alta (cálculo; vida de inimigo comum escala até ×8 — `TETO_DE_VIDA` em `nivel_dos_inimigos.gd` — logo 250 → 2000)
| técnica | dano/uso | 250 HP: usos · % da barra | 1000 HP: usos · % da barra | 2000 HP: usos · % da barra | dano/energia |
|---|---:|---|---|---|---:|
| Moku White Fist | 188 | 2 · 6 % | 6 · 18 % | 11 · 32 % | 1.61 |
| Moku White Vine | 246 | 2 · 12 % | 5 · 31 % | 9 · 56 % | 1.00 |
| Moku White Out | 180 | 2 · 15 % | 6 · 45 % | 12 · 89 % | 0.61 |
| Pika Amano-Iwato | 432 | 1 · 15 % | 3 · 45 % | 5 · 75 % | 0.72 |
| Pika Aceleração | 194 | 2 · 15 % | 6 · 45 % | 11 · 82 % | 0.65 |
| Pika Yata no Kagami | 88 | 3 · 15 % | 12 · 59 % | 23 · 113 % | 0.45 |
| Goro Vari | 157 | 2 · 10 % | 7 · 34 % | 13 · 64 % | 0.80 |
| Goro El Thor | 235 | 2 · 20 % | 5 · 50 % | 9 · 89 % | 0.59 |
| Goro Sango | 208 | 2 · 20 % | 5 · 50 % | 10 · 99 % | 0.52 |

Leitura (valores da tabela): contra 2000 HP, repetir UMA técnica até matar custa de **32 % da barra (White Fist, 11 usos) a 113 % (Yata no Kagami, 23 usos — mais que a barra inteira: **Yata não serve contra vida alta**)**; Amano-Iwato, o maior dano por uso, mata em 5 usos (75 %); Vari 64 %, White Vine 56 %, Sango 99 %, El Thor 89 %, White Out 89 %, Aceleração 82 %. O White Fist é o mais eficiente em dano por energia (1,61); Yata o pior (0,45). Sem regeneração e sem recarga neste cálculo (a recarga limita mais que a energia nas técnicas curtas). **Grupos:** técnicas em área (Sango, White Out, Vari, El Thor) multiplicam o dano pelo número de alvos no raio — não medido (o boneco é 1 alvo). **Chefes** (o Gorila-rei etc.) ficam fora do escalonamento de nível e têm vida própria que não calculei aqui. Pendente: medir o Gorila-rei de verdade (vida e janela de dano) antes de afirmar balanço de chefe.

## Ciclo 13 — golpes em área (grupo de 5 alvos) e alvo estático
`SOP_GRUPO=5` (alvo + 4 num anel de 3 m, dano = soma) e `SOP_ALVO=estatico` (bloco parado de hurtbox larga) em `medir_logias.gd`; `SOP_AQUECER=N` = quadros entre equipar e disparar (**cuidado:** o experimento de `process_mode` quebrava o disparo de Moku/Pika — sempre conferir `gasto>0` e `nos_pico>0` antes de confiar na linha).

| técnica (área) | dano em 1 alvo | dano em 5 alvos | múltiplo |
|---|---:|---:|---:|
| Goro Vari | 157 | 944 | 6,0× |
| Goro El Thor | 235 | 1083 | 4,6× |
| Goro Sango | 208 | 1561 | 7,5× |
| Moku White Out | 180 | 900 | 5,0× |
| Pika Amano-Iwato | 432 | 2161 | 5,0× |

Leitura: Vari, White Out e Amano-Iwato acertam todos os 5 (≈ N×); El Thor ≈ 4,6× (um alvo fica fora da linha); **Sango 7,5×** (raios sorteados caem em vários alvos e a Sobrecarga do Goro soma descargas — o ganho em grupo é o maior do kit). Contra 5 inimigos de 250 HP o Sango/Amano matam o grupo em 1 uso; contra 5 de 2000 HP o custo por uso é o mesmo de 1 alvo, então a área **multiplica a eficiência**: dano por energia vira ≈ 0,5–1,9 × N.
**Alvo estático:** White Launcher (gasto 247), Pika Laser (147) e Yasakani (397) DISPARAM mas medem dano 0 — a ferramenta não os acerta (mira/projétil); **a conferência de dano deles segue sendo o teste oficial** (Yasakani 104). Mamaragan/Raigo: gasto 0 (buff/meteoro; sem dano direto na janela).

### Gorila-rei (vida 1100 no catálogo; fúria a 55 %; todo golpe dele tem aviso e janela de contra-ataque)
| técnica | usos p/ 1100 HP | energia (% da barra) |
|---|---:|---:|
| Moku White Fist | 6 | 18 % |
| Moku White Vine | 5 | 31 % |
| Moku White Out | 7 | 52 % |
| Pika Amano-Iwato | 3 | 45 % |
| Pika Aceleração | 6 | 45 % |
| Pika Yata no Kagami | 13 | 64 % |
| Goro Vari | 8 | 39 % |
| Goro El Thor | 5 | 50 % |
| Goro Sango | 6 | 60 % |

Cálculo analítico (dano medido em alvo parado, sem as esquivas e janelas do chefe; ele NÃO foi medido em luta): o Gorila-rei cai com **3 usos de Amano-Iwato (45 % da barra)** ou 5–6 de White Vine/Sango, e só o Yata no Kagami (13 usos, 64 %) fica pesado. Ou seja, **com a barra cheia qualquer logia sozinha mata o chefe da ilha** — ele foi calibrado para jogador de nível ~14 com 44 de vida (config_gorila.gd), sem prever o ×4 das logias. **Risco real de balanço:** o chefe pode virar trivial. **DECISÃO DO DONO (02/12/2026): deixar como está** — o ×4 vale contra chefes também; nenhum redutor e nenhuma vida nova para o Gorila-rei. REABRIR se o playtest achar a luta trivial (botões: `AJUSTE_DE_COMBATE` em `perfil_de_frutas.gd` ou a vida do chefe no catálogo).

## Ciclo 14 — custo de script por técnica, agora com disparo conferido (GPU real, aquecimento 60 quadros)
Linhas válidas (gasto > 0 e nós > 0): **Moku White Fist +2,5 ms, White Vine +2,6, White Out +1,6**; Pika Amano-Iwato −5,1, Yata no Kagami −17,3, Aceleração −8,8 (**negativos = abaixo da linha de base**: o `TIME_PROCESS` do Godot é uma média de ~1 s e a cena tem ruído de ±10–20 ms nessa máquina; esses três valores só dizem "não distinguível de zero"). Goro Sango: **não disparou** nesta rodada (gasto 0; o aquecimento do Goro não usa `SOP_AQUECER`) — linha inválida. Dano do White Fist variou (188 → 410) entre rodadas do mesmo golpe: a janela de 4 s pega 1 ou 2 socos conforme o aquecimento — **o dano por técnica tem variância; usar a ordem de grandeza**.
**Conclusão honesta:** o custo de SCRIPT das técnicas não é mensurável com esta ferramenta acima de ~±10 ms; nada indica script pesado (Moku ≈ 2 ms; Pika indistinguível de zero). O custo que se mede com confiança é o visual (draw calls/triângulos/nós, câmera fixa). Para custo de script real, é preciso o profiler do Godot em janela (não disponível aqui sem tela).

## Ciclo 15 — dano real da Moku nova e do V da Goro (02/12/2026)

Script: `tools/dev_tests/medir_dano_moku_goro.gd` (headless; controlador real da história; recarga zerada antes de cada
disparo; 1 alvo e grupo de 5). Barra de energia do teste: 4000.

| Fruta | Tecla | 1 alvo | grupo de 5 | custo | dano/energia (grupo) |
|---|---|---|---|---|---|
| Moku nova | Z White Blow | 28 | 140 | 20 | 7,0 |
| Moku nova | X White Snake | 22 | 22 | 35 | 0,6 (só 1 alvo: é a técnica de captura) |
| Moku nova | C White Launcher | 36 | 168 | 35 | 4,8 |
| Moku nova | V White Out | 35 | 175 | 50 | 3,5 |
| Gura (referência) | Z/X/C/V | 30/25/55/40 | 150/75/275/200 | 20/40/35/50 | 7,5/1,9/7,9/4,0 |
| Goro | Z/X/C (1 alvo) | 166/240/196 | — | 200/400/400 | 0,83/0,60/0,49 |
| Goro | V **antes** | 64 | 304 | 800 | 0,38 |

Conclusões:
- A Moku nova está na mesma régua da Gura (as duas vêm do Unreal): ok, sem ajuste. O X dar pouco dano é intencional
  (prende e puxa o alvo).
- O V da Goro custava 20 % da barra e rendia menos que um X num alvo só. Causa: `DANO 16 / TETO 64` eram a escala do
  Unreal, não a do mod. Ajuste: `DANO 60`, `TETO 300` por alvo (`goro_tempestade.gd`). `test_goro_v_area` 11/11.
- **Depois do ajuste:** Goro V = 300 num alvo (0,38/energia, um pouco abaixo do X 0,60 — é técnica de área) e **1080 no
  grupo de 5 (1,35/energia)**, contra 304 antes. Mata o Gorila-rei (1100) com 4 V num alvo ou varre um grupo.
- Moku C (02/12, pedido do dono): o corpo vira fumaça no jato (meta `moku_c_fumaca`, modelo escondido) e se recompõe
  0,3 s depois (`C_RECOMPOR`). Não muda dano nem distância. `test_moku_nova_jogo` 51/51; captura: 53 FPS médio, mínimo 42.

## Ciclo 16 — Pika Yasakani no Magatama: menos flechas, dano de verdade (02/12/2026)

O dano do Yasakani é limitado pela imunidade do alvo entre acertos, não pelo número de flechas. Então: `YASAKANI_FLECHAS_POR_TICK`
5 → **3** e `YASAKANI_DANO_DA_FLECHA` 2,4 → **4,5** (`pika.gd`). Testado 5,5 no meio do caminho: 288 (0,73/energia, acima da faixa).

| medida | antes | depois | fonte |
|---|---:|---:|---|
| dano no teste oficial (alvo na altura do salto) | 125 | **230** | `test_pika_mine_piece` 36/0 |
| dano por energia (397) | 0,31 | **0,58** | (resto da Pika: 0,44–0,72) |
| flechas criadas por rajada | 95 | **57** | idem |
| draw calls extras | 327 (ciclo 14) | **28** | `medir_logias` `SOP_TECNICAS=29`, display :98 (contagem não depende da GPU) |
| triângulos extras | ~42 mil (ciclo 14) | 680 | idem |

Limite: o `medir_logias` continua sem acertar o Yasakani (dano 0 na ferramenta); o número de dano vale pelo teste oficial.

## Ciclo 17 — mecânica única da Pika: "luz como posição" (02/12/2026)

Todo teletransporte de TÉCNICA da Pika (Yata no Kagami, Amano-Iwato/subida, Aceleração, volta do Yasakani) vira um feixe
que fere quem estava no caminho: `pika.gd` `_rastro_de_luz` (servidor fere; todos veem o risco de luz por 0,6 s).
`RASTRO_DANO 8` (×4 na história = 32 por alvo), cubos de 2,5 blocos a cada 2 blocos, só para caminhos ≥ 4 blocos, e
para 2 blocos antes do destino (o golpe da chegada continua da técnica; a imunidade não o engole). A passiva (dodge
de graça) não fere.

Medido: alvo no meio da volta do Yasakani leva **32**; chute do Yata (220) e mergulho da Aceleração (230) **iguais a antes**.
`test_pika_mine_piece` 37/0 (caso novo), `test_mecanica_logia` 16/0. Custo: 1 feixe por teletransporte (desprezível).
Captura: `art_src/validation/frutas_mine_piece/pika_rastro_de_luz.png` (coluna de luz da volta do Yasakani, legível). Limite: sem teste em rede deste rastro.

## Ciclo 18 — Moku nova em rede, 2 processos (02/12/2026)
Sondas `net_historia_moku_{host,client}_probe.gd`: Z/X/C/V/F do convidado, 0 falhas (detalhes em `docs/frutas/moku_moku.md`).
Dano real no servidor: Z 28, X 22, C 288, V 2520 (72 alvos). C e F transformam o corpo nos dois lados; o limite de 10 s do F
é do servidor. Falta: latência simulada, e ver a fumaça/realce desenhados no convidado (precisa tela).

## Ciclo 19 — Moku: camada 2D sobre o 3D e "fumaça como terreno" (02/12/2026)
`src/combat/moku/moku_veu.gd` (`MokuVeu`, CanvasLayer 2, abaixo do HUD 5): véu de fumaça na tela do jogador LOCAL.
F 0,35 (bordas), C 0,35, dentro do PRÓPRIO V 0,15 (o dono segue vendo os alvos amarelos), dentro do V de OUTRO jogador
**0,85 — a nuvem cega quem está nela** (mecânica única da Moku). A força é lógica pura (`alvo_da_forca`), testada sem
tela: `test_moku_nova_jogo` 54/54. Captura: HUD legível, véu suave; FPS 52,8 médio / 43 mínimo (igual ao ciclo 18).
Correções no caminho: véu acima do HUD (layer 60 → 2); value noise com hash por célula deixava emendas retas → ruído de senos.
Armadilha: citar a classe nova pelo nome no topo de um teste `-s` compila `Player.gd` antes dos autoloads ("Identifier not
found: FruitNet") → carregar com `load()` em execução.
Limite: o caso "cego" foi validado só na lógica (sem dois jogadores com tela).

## Ciclo 20 — tremor de tela de impacto nas três logias + dispersão da Moku (02/12/2026, pedidos do dono)
`TremorDeImpacto` (src/combat/tremor_de_impacto.gd) + `CameraRig.pedir_impacto`: trauma², ruído contínuo, coice elástico,
queda com a distância (28 m). Só no CONTATO com alvo ou terreno.
- Moku: Z/X (alvo ou parede/relevo — agora não atravessam), C (alvo + rajada), V (a nuvem cai). Evento "tremor" do servidor.
- Pika (o código da técnica roda em todos os peers, sem evento): explosão do Laser 0,4 / Amano-Iwato 0,6, mergulho da
  Aceleração 0,75, chute do Yata 0,35, cada flecha do Yasakani 0,08 (a rajada soma com teto).
- Goro: `atacar` com alvo ferido (0,25–0,7 pelo tamanho do golpe, no máximo 1 a cada 0,18 s), pilar do El Thor 0,65,
  Raigo 1,0, cada raio do V 0,3; novo `Fx.TREMOR` no canal `_espelhar` (no fim do enum).
Medido na captura (trauma máx. por foto): Moku Z 0,28 / X 0,31 / C 0,49 / V 0,21; Goro V 0,13–0,14. FPS 54 médio / 46 mín.
Testes: Moku 59/59 (deslocamento 0,31 m, assenta em ~1 s, 4 golpes disparam, Z para na parede), Pika 37/0, Goro 64/0,
Goro V 11/11, mecânica 16/0. Pika medida com tela (`test_pika_mine_piece -- --capturar`, linha TREMOR por técnica):
Laser 0,22 / Amano 0,32 / Yata 0,34 / Aceleração 0,71 / Yasakani 0,18 — este era 0: as flechas só tremiam ao bater no
terreno; agora tremem ao atravessar o 1º corpo (0,2 cada, conferido em todos os peers em `luz_pika._corpo_em`).
Goro remedida depois do tremor (`atacar` mudou): Z 165,8 / X 239,6 / V 300 iguais; C 285 e V em grupo 1020 variam por
sorteio entre rodadas (C já tinha dado 196 e 212 antes do tremor; os raios do V caem em pontos sorteados). Ruído, não regressão.
Dispersão: toda forma da Moku some em 0,9 s e a zona se dispersa (`MokuFumaca.dispersar`, 2,2 s, como o fim do V).
Armadilha: `TremorDeImpacto` não pode citar o tipo `Player` (testes fazem preload de pika.gd → FruitNet).

## Ciclo 21 — Pika reavaliada depois do rastro de luz (02/12/2026)
Teste oficial (`test_pika_mine_piece`, 1 alvo), dano / custo:

| técnica | custo | dano | dano/energia |
|---|---:|---:|---:|
| Laser | 150 | 68 | 0,45 |
| Amano-Iwato | 600 | 357 | 0,60 |
| Yata no Kagami (antes) | 200 | 220 | **1,10** |
| Yata no Kagami (depois) | 200 | **152** | **0,76** |
| Aceleração | 300 | 230 | 0,77 |
| Yasakani | 400 | 230 | 0,58 (+32 por alvo no caminho da volta) |

Ajuste: `Balance.MINE_PIECE_PIKA.chute` 17 → **6** (10 deu 177 = 0,89). Pelos dois pontos, ~115 do dano do Yata não depende
do valor do chute (regras que valem para todo acerto, como o eco da marca Ofuscar); o teste agora lê o valor da tabela.
Clarão do Amano-Iwato: a distância agora é a da câmera de cada peer (antes, a de quem lançou: o convidado longe também ofuscava).
Nota: o mod chama a técnica 24 (Yata) de "Yasakani Sacred Jewel" igual à 29 (`textos_do_mod.json`); mantido por fidelidade.

## Ciclo 22 — Goro: a tempestade do V carrega a Sobrecarga (condução) (02/12/2026)
Os raios do V ferem por `MaguAcerto.ferir`, que não passa por `ataque_em_area` — o V nunca empilhava a Sobrecarga (a mecânica
única da Goro: 4º acerto descarrega 40 + arco de 50 % para quem está a 3,5 m). Agora `goro_tempestade._cair` chama
`MecanicaDaLogia.ao_ferir`. Medido: V 300 → **360** num alvo (0,38 → 0,45/energia; o X é 0,60) e grupo de 5 1020–1080 → **1120**.
`test_goro_v_area` 12/12 (caso novo: o alvo passa do teto do V pela descarga; o limite agora é teto + 3 descargas).
Nota: `MecanicaDaLogia.MOKU` ainda é o id da Moku ANTIGA; a Moku nova fere por `MaguAcerto` e tem mecânicas próprias (X prende,
V puxa e cega), então ficou de fora de propósito (gatilho para rever: se a Moku nova parecer sem identidade de acúmulo no playtest).

## Ciclo 23 — custo de desenho da Pika remedido (02/12/2026)
`medir_logias.gd`, `SOP_FRUTAS=pika`, display :98 (lavapipe; contagem de draw calls/triângulos não depende da GPU), janela 120.
24 e 27 rodados sozinhos (`SOP_TECNICAS=24`/`27`): na rodada completa a ferramenta não os disparou (gasto 0 — limite conhecido).

| técnica | draw extra (ciclo 14) | draw extra agora | triângulos agora | nós pico |
|---|---:|---:|---:|---:|
| Laser | 43 | **33** | 3992 | 20 |
| Amano-Iwato | 163 | **92** | 7066 | 48 |
| Yata no Kagami | 130 | **92** | 3530 | 56 |
| Aceleração | 147 | **99** | 3998 | 97 |
| Yasakani | 327 | **28** (ciclo 16) | 680 | 59 |

Emissores de CPU: 0 em todas (as partículas da Pika/Goro passam por `VfxGoroMinePiece.lancar_particulas` → GPUParticles3D).
Leitura: a queda vem da troca CPU→GPU das partículas e do Yasakani com menos flechas. Nenhuma técnica da Pika passa de ~100 draw calls.

## Ciclo 24 — Moku C em 3D para luta aérea + custo de desenho da Goro (02/12/2026, pedido do dono)
C (White Launcher) segue a mira em qualquer direção, exceto atravessar o chão (`MokuRegras.velocidade_do_jato`): no ar,
direção pura a 32 m/s; no chão mirando para baixo, desliza rente ao solo com a velocidade cheia; reto para o chão parado
no chão = não se move. Z/X/V seguem horizontais como antes. `test_moku_nova_jogo` 65/65 (sobe 6,4 m a 45°; mirando ao chão
desce 0,00 m e desliza 6,7 m); rede C com 2 processos OK (dano real 288 no servidor).
Goro draw extra (lavapipe, janela 120): Vari 92 / El Thor 94 (ciclo 14: 105 / 87). Sango, Mamaragan e Raigo a ferramenta não
dispara isolados (gasto 0) — limite de `medir_logias.gd`, não da técnica (o `test_goro_mine_piece` os cobre, 64/0).

## Ciclo 25 — Raigo de volta: o V abre a janela (02/12/2026, decisão do dono)
Achado: desde o V em área (ciclo 18) o buff `mamaragan` nunca era ligado, e o Raigo (29) só aparece com ele — inalcançável
no jogo (o teste o forçava). Decisão do dono: o V abre o Raigo na tecla B por `JANELA_RAIGO` = 20 s, com aura elétrica; os
raios aleatórios da tempestade canalizada antiga (`tecnicas.tempestade()` no tick) saíram. O convidado recebe a janela junto
com `_tempestade_remota` (HUD "Raigo liberado N s"); o servidor valida. Raigo: 925 de dano por 1500 = 0,62/energia.
Rede (2 processos, `SOP_RAIGO=1` nas sondas `net_goro_fx_*`): o V do convidado abre a janela no servidor (19,5 s), o B lança o Raigo,
e a HUD do convidado mostra "Raigo liberado 20 s". Sem a variável, as sondas seguem como antes (efeitos base).
Ferramenta: `medir_logias.gd` marcava `item_ativo = NENHUM_ITEM` → `can_use_fruit` falso no primeiro recálculo — era por isso
que Sango/Mamaragan/Raigo mediam "gasto 0"; agora `item_ativo = "fruta"`.
Desenho (lavapipe, janela 180): Sango 118 draw / 3422 tri (dano 304); Mamaragan (V em área) 9 draw / 40604 tri —
barato em chamadas, os triângulos são a cúpula/raios da tempestade (dano 0 na medição: a tempestade cai no ponto mirado, longe do alvo). Testes: Goro 65/0, V 12/12, controlador 31/31.

## Ciclo 26 — Moku nova entra na medição de desenho/FPS (02/12/2026)
`medir_logias.gd` media a Moku ANTIGA (`moku_moku_mine_piece`, fora do jogo); agora mede a nova (`moku_moku`, Z/X/C/V pelas
teclas, segura PREPARO + 0,1 s). Janela 180, display :98.

| golpe | draw extra | pico script (GPU real) | pico física |
|---|---:|---:|---:|
| Z | 10 | 23,7 ms | 10,8 ms |
| X | 71 | 22,8 ms | 19,5 ms |
| C | 73 | 24,4 ms | 9,4 ms |
| V | 15 | 24,0 ms | 3,7 ms |

No lavapipe o pico do 1º Z foi 646 ms (e 210–260 nos outros): compilação de shader na CPU, não custo do golpe.
Na GPU real, ~24 ms em todos — **mas o quadro PARADO já tem pico de 24,3 ms nesse ambiente** (`OCIOSO|moku`, agora com pico):
o Z fica em 26,5 ms, ou seja ~2 ms do golpe. Repetir o golpe no mesmo processo dá o mesmo pico (não é 1º uso, então
pré-aquecer shader não ajudaria). Sem tela o pico de script dos quatro é 1,7–2,0 ms. Conclusão: a Moku não engasga.
`gasto=0` na tabela da ferramenta: a Moku cobra ao SOLTAR, depois do quadro 2 que a ferramenta lê (os custos estão em `MokuRegras.CUSTO`).

## Próximos ciclos (gatilho: cada um só fecha com medição antes/depois e teste)
1. Ajuste por técnica de Launcher, White Out, Amano-Iwato, Aceleração (hoje 0,23–0,28) — ou dar-lhes efeito de controle que justifique o custo.
2. ~~Pika Yasakani (29): reduzir nós e dar dano real~~ (ciclo 16). Goro Raigo: janela de 20 s na medição e custo/benefício (1500 de energia).
3. Mecânica única por fruta (a definir com pesquisa do anime): Goro — carga de Volt/condução entre alvos molhados; ~~Pika — luz como posição~~ (ciclo 17); ~~Moku — fumaça como terreno~~ (ciclo 19: o V cega quem está dentro).
4. Medição de draw calls/triângulos com display invisível (lavapipe) e sobreposição de efeitos 2D/3D.
