# Plano — decisões estritas da Yami (X e C) e comparação de dano com o corpo a corpo — 09/12/2026

> **STATUS (09/12/2026, 10:25): IMPLEMENTADO e testado headless** — respostas do dono: D2 o preso NÃO leva dano durante a atração; D3 plantas somem 30 s; dano = multiplicar a técnica (opção A); D1 corrigida (X suspenso, C cai). Resultado: `test_akumas_nativas`, `test_fator_de_tecnica` (6/0). Ver `docs/CHECKPOINT_PEDIDO_09_12.md`.

Origem: pedido do dono (09/12/2026) — "planeja e deixa estrito as decisões que precisaram de correção: corpo fica parado, X atrai jogadores inimigos também, plantas e animais também afundam; depois compara o dano com o combate corpo a corpo". **Este documento nasceu como plano; o status acima mostra o que foi feito.**

## Decisões estritas

### D1 — Corpo parado durante X e C (já implementado; falta a asserção que o prova)
- **Regra (corrigida pelo dono em 09/12/2026):** enquanto a tecla está segurada o corpo não se desloca na horizontal e **não cai** (fica suspenso: `velocidade()` devolve `Vector3.ZERO`), **com exceção do C**, em que o jogador parado na horizontal CAI normalmente (`(0, min(y,0), 0)`). `controla_movimento()`/`paralisa()` verdadeiros nos dois. A mira (câmera) segue livre. Z e V não prendem o corpo (Z é investida; V é instantâneo).
- **Quebras:** atordoamento, morte, troca de fruta e perda de energia chamam `cancelar()` — solta a esfera/pântano, devolve a imunidade e a câmera.
- **Critério de aceite (novo, ainda NÃO existe no teste):** com o jogador no chão e uma entrada de movimento simulada durante o X e o C, deslocamento horizontal < 0,05 m e, no X, também vertical < 0,05 m no AR (no C o corpo cai); ao soltar, o movimento volta no quadro seguinte.
- Benefício imediato: estável e consistente com Suna/Magu/Hie. Impacto futuro: nenhum. Manutenção: um ponto só. Extensão: qualquer golpe "segurar" copia o molde. Custo: 0 (só o teste). Risco: segurar 7 s no C expõe o usuário a quem tem Kairoseki (futuro) ou golpes que ignorem a imunidade — aceito, é o preço do golpe.

### D2 — X também atrai JOGADORES inimigos
- **Regra:** o alvo da atração é o mais próximo, em 50 blocos (≈ 44 m), entre inimigos E jogadores que `MundoMinePiece.atacavel(dono, alvo)` aceite (PvP/fogo amigo respeitados — aliado nunca é puxado). Hoje `_escolher_alvo` ignora o grupo `player`.
- **Por que não é só tirar o `continue`:** o corpo de um jogador remoto é comandado pelo cliente dele; o servidor não o move (`CapturaVento` já recusa o que não é do servidor). Plano em 4 passos:
  1. Servidor escolhe o jogador e manda `mostrar_akuma("atracao", {alvo_id, ponto})` a ~20 Hz (não confiável) enquanto durar; a `YamiEsfera` visual de cada peer aplica o puxão **só se o jogador comandado localmente for o `alvo_id`** (a autoridade manda no movimento — mesmo princípio já usado no Pântano).
  2. Preso = nova meta `prisioneiro_yami` lida por `Player.corpo_livre_para_golpe()` (falso), pelo movimento (sem entrada) e pelo disparo de técnicas — "perde a capacidade de usar combate, se movimentar ou disparar ataques e danos".
  3. Dentro da esfera: corpo oculto nos peers (visual do jogador) e hurtbox desligada para golpes externos, para ele não ser ferido por terceiros durante a atração (garante "sem interferência de bugs" também para ele? — **decisão do dono pendente**: o pedido só fala em imunidade do USUÁRIO; recomendação: o preso NÃO fica imune, só o usuário).
  4. Liberação: `receber_arremesso(impulso)` (já usado pelo `CapturaVento`) tira o jogador do estado e o lança; a meta cai sempre em `_exit_tree` e se a esfera for cancelada (rede cai/usuário morre) — nunca pode ficar preso para sempre (teto: `carga_max` + voo = ~5 s; guarda extra: o próprio `Player` solta a meta se não receber `atracao` por 0,5 s).
- **Critério de aceite:** teste com 2 processos (host + convidado, `SOP_FRUTA`): o convidado é sugado até < 2 m da esfera, não consegue andar/golpear, é lançado no impacto e recupera o controle em ≤ 0,5 s; aliado (mesmo time) nunca entra na escolha.
- Benefício: PvP coerente com o pedido. Impacto futuro: abre a trilha "preso por golpe de outro jogador" (reaproveitável pela Hie, Mero, etc.). Manutenção: média — um estado novo no `Player`. Extensão: boa se a meta for genérica (`preso_por_fruta`) em vez de `prisioneiro_yami` — **recomendo o nome genérico**. Custo: ~1 dia (rede + teste de 2 processos). Riscos: grief/exploit se a meta não soltar; latência (puxão visível com atraso — aceitável por 2 s); anti-cheat: cliente que ignora o puxão — mitigação: o servidor, no impacto, só liberta o dano a quem estiver dentro do raio (quem escapou não leva).

### D3 — Plantas e animais também afundam no C (Pântano)
- **Fatos verificados:** animais (`animais`, `AnimalDaIlha`, `CharacterBody3D`) **não** estão em `AlvosDeGolpe.todos` (que só lê `player`, `enemy` e o grupo de alvos), então o Pântano e o X hoje nem os enxergam. Plantas são nós `vegetacao_coletavel` (Node3D com `StaticBody3D`), fora de qualquer lista de alvos.
- **Regra proposta:**
  - **Animais:** entram na lista do Pântano por grupo próprio (`animais`, sem mexer em `AlvosDeGolpe` para não afetar os outros golpes): gravidade ×3, atração para dentro se no ar, mergulham (afundam 0,6 m/s até −3 m, escala encolhendo) e, na liberação, sobem com o impulso como os demais. **Não morrem por causa do afundamento** (só o dano de pressão normal) e voltam inteiros; nada é apagado.
  - **Plantas:** afundam em tween (y −2,5 m + encolher) por posição dentro da massa; na liberação perdem a colisão e sobem; ficam **ocultas e sem colisão por 30 s** e então reaparecem no lugar original (mesma ideia dos blocos temporários; a coleta/regeneração da planta não pode ser perdida — o estado dela fica intocado).
  - Casas (blocos da grade) já afundam; estruturas que NÃO são da grade (se existirem nós de casa) ficam fora até haver um caso real — gatilho: se aparecer estrutura-nó no mapa, usar o mesmo tween das plantas.
- **Critério de aceite:** teste headless com 1 animal e 1 planta dentro do raio: durante a massa, y desce ≥ 1 m; após soltar, o animal sobe e continua vivo, a planta some e volta em 30 s no ponto original, sem colisão residual; com 2 processos, o visual bate nos dois peers.
- Benefício: o golpe afeta "tudo". Impacto futuro: define o contrato "afetável por golpes de área" (hoje cada golpe escolhe seus grupos). Manutenção: baixa se for UMA lista `afetaveis_do_pantano()`. Custo: ~0,5 dia. Riscos: animal capturado em quest (domesticação/montaria) — pular animal com `cavaleiro`/`montaria` (reaproveita o filtro do `CapturaVento._desocupar`); performance com muitas plantas — teto de 40 nós animados por vez.

### Decisões que já foram corrigidas/limitadas (registro)
- O dano do X na campanha sai ×0,5 (`DanoDaHistoria.FATOR_DA_CAMPANHA`); a asserção do teste ignorava isso e foi corrigida — o código estava certo.
- X só atraía não-jogadores → corrigir em D2. Plantas/animais fora do afundamento → corrigir em D3.

## Comparação de dano: Yami × corpo a corpo (Modo História)
**Método:** cálculo a partir das constantes do código (não é medição em jogo): `boxe.tres` (dano e tempos), `Balance.HISTORIA_SOCO = 0,5`, `RegrasDosAtributos.bonus_fisico = niveis_forca × 3`, `DanoDaHistoria.FATOR_DA_CAMPANHA = 0,5`, vida e dano de inimigo por nível (`NivelDosInimigos`: vida ×(1 + 0,15 por nível)). Conferido contra o teste: Z causa 30 (60 × 0,5) e X sem absorção ≈ 55 (110 × 0,5) — bate.

**Fórmulas:**
- Soco por golpe = `(dano_do_golpe × 0,5 + 3 × níveis_força(L)) × 0,5`. Combo do boxe: Jab 20 (0,68 s) · Gancho 30 (0,92 s) · Gancho 30 (0,92 s) · Overhand 45 (1,22 s) = 3,74 s, 4 golpes, todos acertando.
- Yami (final por alvo): Z 30 por 4 s de recarga · X 55 por 8 s (+ metade do absorvido) · C até 80 em ~14 s (tique 7 a cada 0,4 s, teto 160 → 80) · V ~70 de tiques + 70 do estouro por 24 s. **Fruta não recebe o bônus de Força** (`CombatResolver.aplicar`: "frutas não recebem esse bônus") e não tem escala por nível.

| Nível | Soco (DPS) | Rotação Yami completa (DPS) | Vida do inimigo do mesmo nível | Tempo p/ matar (soco) | Tempo p/ matar (Yami) |
|---|---|---|---|---|---|
| 1 | 10,0 | 25,9 | 250 | 25 s | 9,7 s |
| 10 | 24,4 | 25,9 | 587 | 24 s | 22,7 s |
| 20 | 40,4 | 25,9 | 962 | 24 s | 37,2 s |
| 35 | 64,5 | 25,9 | 1525 | 24 s | 58,9 s |

**Leitura:**
1. O soco **acompanha o nível** (a Força soma ao dano e o tempo para matar um inimigo do mesmo nível fica ~24 s); a Yami **não acompanha**: a rotação completa fica em ~26 DPS em qualquer nível, então abaixo do nível ~10 ela é muito melhor que o soco e acima disso fica pior (no 35, 2,5× mais lenta que bater).
2. É exatamente a reclamação do relatório ("dano não acompanha o nível", citada para Suna e Moku) — a causa é estrutural (frutas ficam de fora do bônus de Força), não um número ruim em um golpe.
3. A rotação completa gasta ~10 de energia/s (Z 12, X 18, C 30, V 60) contra regeneração de ~4/s (nível 1) a ~12/s (nível 10+ com vida cheia): sustentável só com vida cheia e em níveis médios. O DPS real da Yami é, portanto, **menor** que o da tabela (que supõe tudo acertando e energia infinita); o do soco supõe só que todos os golpes acertam.
4. Limites do cálculo: ignora esquiva do alvo, empurrão, tempo de mirar, o 0,5 s de invulnerabilidade do clique rápido (que não se aplica a fruta: `_usa_invulnerabilidade_minecraft` exige o autor corpo a corpo) e inimigos de nível diferente do jogador.

### Opções de correção do dano (decisão do dono — NADA foi alterado)
- **A. Escala de nível para todas as técnicas de fruta (recomendada):** multiplicar o dano de técnica por `1 + 0,15 × níveis` (o mesmo coeficiente da vida do inimigo), com o mesmo teto do inimigo; assim o tempo para matar fica ~constante, como no soco. Ponto único: `CombatResolver.aplicar`/`escala_de_dano_da_fruta`, sem tocar em cada fruta. Risco: dobra o dano nos níveis baixos? Não — fator 1 no nível 1; o risco é acima do 20 (fator ~4), cobrir com teto. Reverte em uma constante.
- **B. Somar a Força às frutas** (`+ 3 × níveis_força`): simples, mas favorece golpes de muitos tiques (Yami C/V, Suna C) — não recomendo.
- **C. Não mexer** e rebalancear fruta a fruta: caro e repete o problema a cada fruta nova.
- **Gatilho de revisão:** depois de A, rodar `test_nivel_dos_inimigos` e medir o tempo para matar um inimigo do mesmo nível nos níveis 1/10/20/35 para soco e para cada fruta; meta: soco e fruta dentro de ±30 %.

## Ordem de execução (quando o dono liberar)
1. Teste da D1 (barato, valida o que já existe).
2. D3 (animais e plantas) — independente de rede.
3. D2 (jogador inimigo) — depende do estado genérico `preso_por_fruta` no `Player` e do teste de 2 processos.
4. Dano (opção A) — só depois da decisão do dono; é global e afeta todas as frutas.
5. Reescrever/apagar os testes do Buraco Negro antigo (gatilho: Pântano aprovado em playtest).

## Perguntas em aberto para o dono
1. D2: o jogador **preso** pode levar dano de terceiros durante a atração? (recomendo sim; só o usuário é imune.)
2. D3: plantas somem por 30 s depois da liberação — ok, ou prefere que voltem na hora?
3. Dano: aprova a opção A (escala de nível para todas as técnicas de fruta)?
