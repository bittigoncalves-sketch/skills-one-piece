# desempenho-e-rede — 23/12/2026 (final)

## 1. Pedido
Co-op em 2 processos (reação, OCEAN MAN, prisão de chefe, vila), custo de CPU com 80 NPCs, pior quadro de V e G. GPU NÃO VERIFICADA (headless).

## 2. O que mudou
Nada no jogo. As propostas A a H estão em `docs/agentes/relatorios/desempenho-e-rede_propostas.patch` (`git apply --check` passou em 23/12, 02:40). Sondas em `tools/dev_tests/`: `run_net_coop_reacao.sh <reacao|ocean|chefe|vila>`, `net_coop_*.gd`, `medir_custo_npcs.*`, `medir_custo_convidado.*`, `medir_custo_ocean_man.gd`.

## 3. Propostas VALIDADAS na minha cópia (a sonda falha antes e passa depois)

**A. `src/combat/akumas/golpes/frutas/ocean_man.gd:94`** — convidado parado no chão soltava a versão aérea (M1 X Z C F: 5 de 5 com `_Ar`; depois 0). A cópia no servidor não faz física.
```gdscript
-		return dono.has_method("is_on_floor") and not dono.is_on_floor()
+		return not no_chao()
```
**B. `src/combat/akumas/ocean_man/aviso_paralisado.gd:22`** — "ALVO PARALISADO" preso para sempre na tela do convidado (14 de 14 técnicas; depois 0). Acrescentar após `no.name = NOME`:
```gdscript
+		no.process_mode = Node.PROCESS_MODE_PAUSABLE          # pendurado num fantoche do co-op (corpo desligado) também conta o prazo
```
**C. `src/combat/akumas/ocean_man/guardiao.gd:34`** — `slerp` com rumos quase iguais: cerca de 7.470 erros de motor por sessão em cada processo; depois 15 e 7 (todas as causas).
```gdscript
-	_rumo = frente if _rumo == Vector3.ZERO or _rumo.dot(frente) < -0.9 else ...
+	_rumo = frente if _rumo == Vector3.ZERO or _rumo.dot(frente) < -0.9 or _rumo.dot(frente) > 0.9999 else ...
```
**D. `src/historia/ModoHistoriaConvidado.gd:174`** — teclado do convidado: X Z C V F G soltavam 0 de 6 (quem roteia é a `HistoriaHud`, que ele não tem); depois 6 de 6. Vale para toda fruta que passa por `usar_tecla`; medido só com OCEAN MAN.
```gdscript
+func _tecla_de_fruta(k: InputEventKey) -> bool:
+	var ctl := ControladorFrutaMinePiece.de(jogador_local()) if jogador_local() != null else null
+	if ctl == null or not ctl.fruta_ativa() or not ctl.has_method("usar_tecla"):
+		return false
+	var t := OS.get_keycode_string(k.keycode if k.keycode != 0 else k.physical_keycode)
+	if not (t in ["Z", "X", "C", "V", "B", "N"] or (t in ["F", "G"] and k.pressed and not AkumaRegras.golpe(ctl.fruta_id, t).is_empty())):
+		return false
+	ctl.usar_tecla(t, k.pressed)
+	return true
+
 func _unhandled_input(event: InputEvent) -> void:
+	if event is InputEventKey and not event.echo and _tecla_de_fruta(event):
+		get_viewport().set_input_as_handled()
+		return
```
**E. Prisão de chefe contra o convidado** (Jango e Mr. 3) — `is_frozen` ficava preso na cópia do servidor, que passava a recusar as técnicas dele; limpar à mão liberava. Sonda `chefe`: 6 falhas antes, 0 depois (preso 0,00 m no prazo, volta a andar, técnica aceita; 2 rodadas).
`Player.gd:2633` (`_remote_process`; NÃO a linha 1821), após `_corpo_de_ferro.atualizar(delta)`:
```gdscript
+	RecepcaoDeDano.tick(self, delta)      # sem isto o tranco e a prisão da cópia nunca acabam
```
`Player.gd:3466`, antes de "# Aplica o empurrão. As REGRAS":
```gdscript
+@rpc("any_peer", "call_local", "reliable")
+func net_paralisar(segundos: float) -> void:
+	if multiplayer.has_multiplayer_peer() and multiplayer.get_remote_sender_id() not in [0, 1]:
+		return
+	RecepcaoDeDano.paralisar_com_animacao(self, clampf(segundos, 0.0, 3.0))
```
`src/historia/east_blue/executor_de_golpes_de_chefe.gd:291`:
```gdscript
-	RecepcaoDeDano.paralisar_com_animacao(alvo, segundos)
+	if alvo.has_method("net_paralisar") and alvo.multiplayer.has_multiplayer_peer():
+		alvo.rpc("net_paralisar", segundos)
+	else:
+		RecepcaoDeDano.paralisar_com_animacao(alvo, segundos)
```
**F. Bicho do convidado alternava walk/run** — `src/historia/espelho_de_entidades.gd`, `_animar_fantoche` (~:138): velocidade crua de pacotes de 10 Hz. Andando a 2,5 e 4,6 m/s: 63 trocas de clipe em 8 s; depois 4.
```gdscript
 	var visual := bicho.get_node_or_null("Visual") as Node3D
+	vel = (bicho.get_meta("vel_coop", Vector3.ZERO) as Vector3).lerp(vel, clampf(dt * 5.0, 0.0, 1.0))
+	bicho.set_meta("vel_coop", vel)
 ...
-	var estado := "correndo" if plano > passeio * 1.6 else (...)
+	var estado := "correndo" if plano > passeio * (1.25 if bicho.animador._atual == "correndo" else 1.6) else (...)
```
**G. Vila destruída no convidado: CONFIRMADO o defeito** — convidado via 103 construções (102 se já estava na sala), 57 de 60 paredes/telhados amostrados com colisão que o servidor não tem. Com a proposta: 0 (entrada depois da destruição).
`src/historia/espelho_de_entidades.gd:327`, antes de "## Só o casco":
```gdscript
+@rpc("authority", "call_remote", "reliable")
+func vila_destruida() -> void:
+	var cena := get_tree().current_scene
+	if not multiplayer.is_server() and cena != null and cena.has_method("destruir_vila"):
+		cena.destruir_vila()
```
`src/historia/ModoHistoriaConvidado.gd`, antes de `func jogador_local()`:
```gdscript
+func destruir_vila() -> void:
+	VilaDestruida.tirar_da_particao(_streaming)
```
`src/historia/vila_destruida.gd:69` (o corpo de `aplicar` daí em diante vira a função estática):
```gdscript
-	streaming.particao[Ilhas.INICIAL] = ...
+	tirar_da_particao(streaming)
+	var espelho := get_parent().get_node_or_null("EspelhoDeEntidades") if get_parent() != null else null
+	if espelho != null and multiplayer.has_multiplayer_peer() and multiplayer.is_server():
+		espelho.vila_destruida.rpc()
+
+
+static func tirar_da_particao(streaming: StreamingDeIlhas) -> void:
+	streaming.particao[Ilhas.INICIAL] = ...
```
`src/historia/ModoHistoria.gd:1321`, em `nascer_convidado`, antes de `return novo`:
```gdscript
+	if VilaDestruida.esta(progressao):
+		get_node("EspelhoDeEntidades").vila_destruida.rpc_id(id)
```
**H. Custo: `src/anim/vida_do_npc.gd` e `src/anim/articulacoes.gd`** (trechos no patch) — ver seção 4. A inversa do pai do pivô é calculada uma vez por passo (hoje `_local` a refaz 4 a 6 vezes), e quem está PERTO reveza: todo quadro até 24, um sim um não até 48, um em três além disso. Hoje `Articulacoes._ativas` conta o mapa inteiro, e `VidaDoNpc` não reveza perto. `test_articulacoes.gd` NÃO foi rodado com isto.

## 4. Provas
**Reação no convidado** (`reacao`, 5 golpes cada; antes = código de 22/12, depois = código atual do jogo): personagem piscada 0/5 para 5/5, tranco 0/5 para 5/5 (0,28 rad; anfitrião 0,42), vermelho preso ao fim 5/5 para 0/5. Bicho piscada 0/5 para 5/5, vermelho preso 5/5 para 0/5, tranco 5/5 (clipe de dano). Passeio: idle, walk, sprint, walk, idle; clipe de golpe toca; juntas 1,85 rad (anfitrião 1,86); corpo desligado e vida local parada.
**OCEAN MAN** (`ocean`, M1 X Z C V F G, convidado e anfitrião): Stand visível dos dois lados em 14 de 14; dano e paralisia do alvo em 13 de 14; troca de fruta no meio do V e queda no meio do G não deixam sobra. Falhas 27 no jogo atual, 2 com A a D. As 2: o clique do ANFITRIÃO não fere a 3,4 m (0 em 3 rodadas; o do convidado fere).

**Custo com 80 NPCs** (60 personagens + 20 bichos a até 16 m, `--fixed-fps 60`, ms de CPU):
| | rodadas | mediana | faixa |
|---|---|---|---|
| vida + juntas, liga/desliga no mesmo processo (12 pares por rodada) | 5 | **1,31** | 1,24 a 1,36 |
| só vida / só juntas | 4 | 0,66 / 0,54 | |
| golpe (piscada + tranco + paralisia), 80 golpes por segundo | 5 | 0,05 por quadro (conta: 38 us por golpe) | |
| **total** | | **1,36: ESTOURA 1 ms** | |
| vida + juntas com a proposta H | 4 | **0,89** (total 0,94) | 0,84 a 0,91 |
Quadro inteiro, 5 rodadas alternadas, mediana / pior (mediana das rodadas): apanhando espalhado 7,41 / 13,66 sem os ganchos e 8,06 / 9,81 com; os 80 no mesmo quadro 12,42 / 17,62 e 11,38 / 20,41. A mediana "com" é menor nesta última porque sem ganchos não há paralisia e os NPCs andam mais: por isso o número que vale é o pareado.
Quem mais pesa por quadro: `VidaDoNpc.avancar`. No golpe em área: `FxUtil.flash_dano`, 2,08 ms para 60 corpos no mesmo quadro (35 us cada).
**No convidado** (80 fantoches, `EspelhoDeEntidades._convidado` real, 3 rodadas, antes / agora): parado 0,69 / 2,77; andando 0,74 / 3,11; apanhando 2,83 / 5,85, pior quadro 14,2 / 17,3. `_convidado` em si só foi de 0,32 a 0,40: o resto é animação que antes estava parada. H não foi medida no convidado.
**V e G** (8 piratas, 1 rodada, 6 usos cada): cena parada 2,5; em cena 2,9; pior 10,5 a 14,3, quase sempre no quadro do disparo (6,8 a 8,9, dos quais `Palco.criar` 3,7). Abaixo de 16,7 nesta máquina.

## 5. Decisões, achados sem proposta e NÃO VERIFICADO
- **Convidado quase imortal**: vida máxima 2048 e dano 5 no golpe do Jango, contra 100 e 25 a 35 no anfitrião (todas as rodadas). A cópia dele no servidor não tem a meta `nivel_historia` (`Player.gd:3187`). É calibração: decisão do dono.
- Prisão hoje: sem E, o convidado ficou parado o prazo em 4 rodadas e andou 2,49 m em 1, conforme um golpe comum viesse antes ou não. Causa NÃO encontrada; com E o resultado foi igual nas 2 rodadas (ambas com o golpe comum antes).
- Teclado (D): só o OCEAN MAN foi medido; segurar e soltar em outras frutas NÃO VERIFICADO.
- Vila destruída com o convidado já na sala: 102 construções, 0 com G (1 rodada em cada caso).
- O convidado ignora `mapa_forcado` e carrega sempre o mapa real: sondas de rede antigas podem comparar mapas diferentes.
- NÃO VERIFICADO: GPU, PC fraco, duas máquinas, latência real, aparência (falta playtest), bicho sem clipe de dano no convidado.
- Descartadas: rodadas de 23/12 entre 00:08 e 00:15 (disco cheio) e as que falharam por erro da própria sonda.

## 6. Pedidos
Donos de `espelho_de_entidades.gd`, `Player.gd`, `ocean_man/` e `src/anim/`: aplicar o patch. Ao aplicar H, rodar `test_articulacoes.gd`. Depois: `run_net_coop_reacao.sh reacao|chefe|ocean|vila` deve dar 0 falhas, menos as 2 do clique do anfitrião.

## 7. Depois de aplicado no jogo (sessão principal, 23/12 04:35)
- **A a H aplicadas.** `ocean`, `chefe`, `vila` e `reacao`: 0 falhas nos dois processos (`.cache_testes/bateria_0245.txt` e `bateria_0430.txt`). O clique do anfitrião
  "não feria" porque a sonda punha o alvo a 3,4 m, o limite exato do alcance; a 3,2 m fere.
- **Custo com 80 NPCs, com H, no jogo** (`medir_custo_npcs.sh`, 3 rodadas de 12 pares): vida + juntas 0,87 / 0,79 / 0,82 ms; com os golpes (0,05), **0,84 a 0,92 ms**.
  Abaixo do teto de 1 ms. Prova: `docs/agentes/provas/custo_80_npcs_23-12.txt`. Antes de H: 1,36.
- Continua NÃO VERIFICADO: GPU, PC fraco, latência real.
- Fila de melhoria: `FxUtil.flash_dano` custa 35 us por corpo (2,1 ms se 60 apanham no mesmo quadro); guardar a lista de malhas por corpo.

## 8. Convidado: corpo dos inimigos nascidos em jogo e vermelho cancelado (sessão principal, 23/12)
- **Defeito:** arco, raid, tropa de capitão, spawn natural e Doll apareciam como CÁPSULA no convidado (só as peças do mapa tinham corpo).
- **Correção:** `espelho_de_entidades.gd` manda a descrição do corpo e monta o mesmo `PersonagemMinePiece` parado; clipes chegam também a ele; golpe cancelado apaga o vermelho lá.
  O pacote passou a ter teto por bytes (`BYTES_DO_LOTE`), porque a descrição é maior.
- **Prova:** `run_net_coop_reacao.sh corpos` (6 tipos: mesmo modelo, altura, escala, malhas, sabre e mosquete; anda, golpeia e some), `chefe` e `reacao`: 0 falhas nos dois processos. `provas/coop_corpos_23-12.txt`.
- **Não verificado:** custo no convidado com muitos nascidos ao mesmo tempo; rede com perda. A pausa do chefe não pausa o enchimento no convidado (até 0,25 s).

## 9. O convidado não via o aviso das feras, do canhão nem da Harpia (23/12, tarde)
**Lista conferida no código e, quando há "sonda", em 2 processos:**
| Quem | Antes | Agora |
|---|---|---|
| Gorila-rei: soco, giro, pulo, investida, arremesso, fúria | não via | ✔ sonda |
| Javali-Rei: investida, pisada | não via | ✔ sonda |
| Canhão do Buggy (`arco_do_buggy.gd`) | não via; a bala **nunca feria** o convidado; o vermelho flutuava 2,2 m acima do chão (o raio batia na cabeça do alvo) | ✔ sonda, os três |
| Harpia (avisa com vento, não com vermelho): preparo e tornado | não via | ✔ sonda |
| `oficial_da_marinha.gd` (Doll, Tashigi) e `cerebro_mine_piece.gd` (soco comum) | já difundiam, por `AvisosDeTecnica.aviso_de_disco` | sem mudança (leitura) |
| Besta do mar (`besta_do_mar.gd:209`, preparo de água) | não difunde | **não feito**; só leitura |

**Peça (`espelho_de_entidades.gd`):** `difundir_desenho(desenho, duração, fica)` ao mostrar e `acompanhar_aviso(desenho, travou)` enquanto a mira segue. Forma, lugar e tamanho são lidos do
próprio desenho. `fica` = segundos cheio até o contato (salto, corrida, pedra). Esconder ou soltar o desenho antes da hora apaga o do convidado. O `combate_de_fera.gd` do lote 0 só precisa destas duas chamadas e de `difundir_pausa`.
**Mira que segue o alvo:** o convidado recebe no máximo 1 correção a cada 0,1 s, só se a área mudou, e desliza até ela; ao travar (65 % no Gorila, 60 % no Javali) vai a posição exata, por canal confiável.
**Paralisia de chefe:** o vermelho para e retoma nos dois lados (`ao_paralisar` → `pausar`). Vale para Gorila, Javali e Harpia; na Harpia a pausa não foi rodada.

**Prova** (`provas/coop_aviso_das_feras_23-12.txt`; caso novo: `run_net_coop_reacao.sh feras`):
- Antes: 134 falhas. O convidado não viu nenhum aviso, e nas 8 provas "foge" das feras apanhou (só foge do que vê). Depois: 198 conferências, 0 falhas nos dois processos.
- Diferença de lugar e tamanho de até 0,05 m; enche com até 0,04 s de diferença; um só vermelho por tela; cancelado, morto ou removido some lá no mesmo instante (até 0,01 s).
- Quem fica dentro leva o dano (4,0 a 10,3); quem sai ao ver o aviso travado, 0.
- Custo no anfitrião: 0,13 µs por chamada no jogo solo, 0,24 µs com aviso no ar, 6,1 µs por correção enviada.
- Uma primeira rodada do "antes" foi descartada: a sonda usava uma chave repetida e respondia vazio.
- Tolerância escolhida depois da primeira rodada: no arremesso e no canhão o vermelho do convidado se apaga em 0,3 s depois do contato e o do anfitrião some seco. É só o apagar; o contato é igual.

- Regressão em 2 processos: `chefe` (54 conferências) e `reacao` (19), 0 falhas nos dois lados.
- Testes em 0: `test_orange_town_arco` (Buggy), `test_avisos_de_tecnica`, `test_paralisia_npcs`, `test_harpia_vendaval`, `test_buggy`, `test_gorila_rei`
  (este com a conferência da cura já corrigida por outro agente às 11:12; antes disso falhava igual ao registro das 04:30, 440 → 631).
- Falhas que **já existiam** (iguais sem a minha mudança): `test_eventos_dawn` 1 (uivo do lobo-alfa mudo; controle em cópia), `test_harpia_investida` 2 (controle em cópia),
  `test_harpia_voo` 1 (`provas/antes_test_harpia_voo.log`), `test_compila` 11 arquivos, nenhum dos que editei (6 em `tools/anim_editor/studio`, 4 em `aposentados/`, 1 gerado do mod).

**Limites / NÃO VERIFICADO**
- "Foge" é um salto de 30 m da sonda: prova a regra e a rede, não que um jogador consegue sair a pé. Falta playtest. Loopback: sem atraso nem perda reais. GPU não medida.
- O convidado ainda **não vê** o gesto de ataque das feras (o fantoche só anda e para), a pedra do Gorila no ar, a bala do canhão nem o rastro da investida da Harpia. Entra no lote 0.
- O canhão continua mirando só o anfitrião (`_cuidar_do_canhao`); o convidado é ferido se estiver na área.
- Proposta ao dono de `src/anim/vida_do_npc.gd:427`: `queda` lê um nó já liberado quando o pai saiu antes (SCRIPT ERROR no convidado, já no "antes"); basta `if not is_instance_valid(no): continue`.
