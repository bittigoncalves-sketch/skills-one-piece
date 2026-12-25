# Mochi Mochi no Mi — kit de 19/12/2026 (substitui o de 18/12)

Código: `src/combat/akumas/golpes/frutas/mochi_mochi.gd` (golpes), `src/combat/akumas/mochi_pecas.gd` (malhas). Números: `AkumaRegras`.
Arte: `remaster/0.1/mochi_mochi/novo_kit/mochi_mochi.glb` copiado para `assets/models/frutas_codex/` (fora do git);
corpo reassado com `SOFRUTA=mochi_mochi godot --headless --path . -s tools/bake_frutas_codex.gd`.

| Tecla | Golpe | Custo | Recarga | Números |
|---|---|---|---|---|
| Clique | Combo de Punhos | 0 | 0,6 s após o 4º | 3 m (4 m no 4º), 14 (28 no 4º), reinicia em 1 s |
| Z | Soco Mochi | 14 | 5 s | 16 m, 75, lança 5 m |
| X | Chão Pegajoso | 22 | 10 s | onda 18 × 5 m, 30, prende 2 s; chefe fica lento |
| C | Mochi Espinhoso | 30 | 12 s (ao encerrar) | roda que sai andando sozinha (câmera e A/D dirigem), até 6 s; encostou num inimigo: pancada em 4 m, 110, prende 2,5 s e o usuário volta por teleporte à partida |
| V | Metralhadora | 50 | 22 s | 16 socos de 9 + final 60; 4 acertos prendem 2,5 s |
| F | Roda | 15 | 8 s | até 6 s, 10 m/s, 12 por passagem |

Custo e dano não vinham na especificação: são propostas. Sangue desligado (o jogo não tem a opção).

**Recuo do clique (19/12):** `recuo` 0,6 m nos três primeiros socos e `recuo_final` 4 m no quarto (`akuma_regras.gd`); empurra também
mini-chefes.

**Mini-chefes (19/12):** Doll e capitães são presos como inimigo comum (`AkumaGolpe.imune_a_prisao`); presos não teleportam.

**Imobilização em todas as frutas (19/12):** `PresoNoCombo.prender` também interrompe o inimigo; cérebro e atirador param quando preso
ou congelado. Teste: `tools/dev_tests/test_imobilizacao.gd`.

**4º playtest (19/12):** X e V (e o C) imobilizam o inimigo real: `PresoNoCombo` + `interromper` (antes ele recalculava a
velocidade e seguia atacando; o teste usava um boneco sem IA). Chefe não.

**3º playtest (19/12):** V sem transparência (anéis, braços e punhos sólidos).

**2º playtest (19/12):** impacto em cada soco do V (trecho do M.wav); anéis de frente para a câmera; V mira o inimigo mais próximo à
frente; C prende e teleporta de volta (`teleporte.wav` é sintetizado por mim, imitando o "shun" do anime, não é o som original).

**Ajustes após o 1º playtest (19/12):** sons do kit ligados (`assets/audio/frutas_codex/mochi/`, fatiados: o impacto só toca no acerto;
`V_rajada.wav` = V.wav a partir de 0,494 s com `atempo=0.778`); o corpo volta ao normal no fim da ação; no V o alvo fica preso onde foi
atingido (chefe não), inimigos ao alcance em amarelo só para quem usa; o X não usa mais raio que batia no dono.

Teste: `tools/dev_tests/test_mochi_fruta.gd` (53/53); rede com 2 processos pela sonda da Susu
(`SOP_FRUTA=mochi_mochi`): Z, X, C e F do convidado nascem no servidor (o passo de voo da sonda é da Susu e falha). Falta playtest.
