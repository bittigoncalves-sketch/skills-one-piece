# Aviso vermelho dos golpes dos inimigos fortes (05/12/2026)

Pedido do dono: "adição aos inimigos mais fortes (por exemplo cabagi e zoro) a marcação de onde eles irão realizar os ataques como se estes
fossem bosses, básicamente uma area vermelha de onde o ataque que estes estão carregando será executado."

# MODO CHEFE PARA TODOS OS INIMIGOS (12/12/2026) — substitui as regras "só fortes", "aviso mínimo 0,6 s" e "jabs sem aviso" abaixo

Decisão do dono: o antigo combate (golpes sem leitura) sai; **todo golpe de todo inimigo do Mine Piece** que mira um jogador marca antes a área vermelha.
"O tempo do aviso varia de acordo com o tempo para carregar o ataque originalmente: se demorava 0,2 s o aviso é de 0,1 s, se demorava 2 s é de 1 s, até 1,5 s;
estabeleça uma tabela de acordo com o tempo e o dano do ataque."

## Tabela (`AvisosDeTecnica.segundos_de_aviso`)
`aviso = clamp(carga × 0,5 × fator_do_dano, 0,1 s, 1,5 s)` — `carga` = segundos até o 1º dano medidos no mod; `dano` = `Damage` do mod no 1º impacto (medido).

| Dano do mod (`Damage`) | Fator | Exemplos de aviso (carga → aviso) |
|---|---|---|
| < 8 (leve) | 0,8 | 0,2 s → 0,1 s · 1 s → 0,4 s · 2 s → 0,8 s |
| 8 – 24 (médio) | 1,0 | 0,2 s → 0,1 s · 1 s → 0,5 s · 2 s → 1,0 s · 3 s → 1,5 s |
| 24 – 40 (pesado) | 1,2 | 0,5 s → 0,3 s · 1 s → 0,6 s · 2 s → 1,2 s · 2,5 s → 1,5 s |
| ≥ 40 (brutal) | 1,4 | 0,5 s → 0,35 s · 1 s → 0,7 s · 2 s → 1,4 s · 3 s → 1,5 s |

Piso 0,1 s (jab de 0,05 s → 0,1 s, nunca zero); teto 1,5 s. Limiares 24 e 40 são os do próprio mod. Os números são do dono (exemplos) + minha escolha dos fatores
(**gatilho para rever:** playtest achar os golpes pesados ainda ilegíveis → subir fatores; fracos lentos demais → baixar).
- **Como corre:** a área aparece nos ÚLTIMOS `aviso` segundos da carga. A técnica NUNCA é pausada (a pausa antiga quebrava o ritmo do mod: o jab 101 levava 1,5 s ao retomar); quem espera é o **dano**:
  o invólucro de `RangeAttackProcedure` chama `AvisosDeTecnica.adia_golpe`, que SEGURA a chamada do dano até o horário anunciado em dois casos — (1) o 1º golpe chegaria antes do aviso completo
  (jab de 0,05 s; carga variável como a 651, de 0,4 a 1,6 s) e (2) golpe REPETIDO da mesma técnica (jabs 100/101 batem 2–3× com o `skill` parado): ganha o próprio disco
  vermelho (no cubo de dano, `Range`) e o dano sai depois do tempo da tabela. Rajada contínua (cubos a menos de `GAP_NOVO_GOLPE` = 0,12 s) é do mesmo golpe e passa direto.
- **Quem tem:** todo `PersonagemMinePiece` que não é jogador (`AvisosDeTecnica.com_aviso`), comum ou forte. Só aparece quando o alvo é um jogador.
- **Melee vanilla** (inimigo sem IA do mod, `CerebroMinePiece._melee_vanilla`): carga `MELEE_CARGA` = 0,5 s; disco vermelho do alcance de ataque em volta do corpo; o dano
  só vale para quem AINDA está dentro do disco quando o aviso acaba (teste: `test_melee_modo_chefe`, 10 rodadas estáveis).
- **Medição:** `tools/dev_tests/medir_avisos_de_tecnica.gd --refazer` mede TODOS os spawns (84) e agora grava o `dano` por técnica no JSON.
- **Validação (12/12/2026, 2ª medição):** 84 personagens, 320 técnicas, 317 com dano; 85 viraram FAIXA de projétil/alcance longo pela regra do grupo distante (`LONGE_Z` 3 m, ≥ 8 cubos e ≥ 3 % — baixado de 4 % na 3ª medição).
  `test_avisos_de_comum` (pirata e marinheiro, IA do mod real, 30 s cada, auditoria na fonte): 0 golpes sem aviso e 0 com aviso curto em 8 rodadas. `test_avisos_de_tecnica` (Cabaji): 7 de 7 TUDO OK
  na 2ª medição. `test_melee_modo_chefe` e `test_inimigos_sem_defesa`: 3/3. `test_compila` só acusa arquivos sem relação (aposentados, editor de animação).
  **Co-op:** `net_aviso_host_probe` + `net_aviso_client_probe` (2 processos): o convidado VÊ o disco do host no lugar e no tamanho certos, ele enche até o golpe e some (0 falhas).
  **Visual:** fotos em tela oculta (weston+Xwayland) em `art_src/validation/aviso_modo_chefe/` (marinheiro comum com disco vermelho sob o jogador). APROVAÇÃO DO DONO e playtest: pendentes.
- **Cabaji 1357 (Fresh Fire, bola de fogo) — tratado pela trava acima:** na 1ª medição o aviso era um disco de 1,4 m no Cabaji e o dano chegava a ~5,9 m (os cubos do voo, ~5–8 % do total, eram cortados pelos
  percentis). A regra do grupo distante não pegou a 1357 na 2ª medição (fração distante perto do limite de 4 %): o disco dela continua pequeno. A causa do acerto fora era o cubo do PROJÉTIL, que a trava
  não olhava; agora ele ganha disco próprio no ponto de impacto antes do dano. O aviso ANTES, na trajetória, NÃO saiu: com `LONGE_FRACAO` em 0,03 e uma 3ª medição completa, a 1357 continuou disco (a parte distante dos cubos varia entre medições e fica abaixo do limite);
  o dano dela está coberto pela trava, só falta a leitura antecipada. Para ter a faixa seria preciso medir o voo da bola de fogo separadamente (projétil como golpe próprio) — gatilho: playtest achar a bola de fogo ilegível.
- **Co-op (feito, limites):** `EspelhoDeEntidades.difundir_aviso` manda UM evento confiável por aviso (forma, geometria, duração, atraso); o convidado desenha e enche pelo relógio local. A geometria é a do INÍCIO
  do aviso (atacante que anda enquanto carrega aparece no ponto inicial); sem retrato para quem entra no meio (o aviso dura ≤ 1,5 s); cobre avisos de técnica, golpes repetidos e melee. O plano do Codex pede ID de aviso e snapshot — não feitos.
- **Achado aberto — frente do aviso:** quando o mod ainda não tem alvo, a frente do aviso cai na direção do corpo (visto uma vez, 1,5 m ATRÁS do Cabaji).
- **Risco do mesmo tick (Codex):** golpe que causa dano no mesmo tick em que o `skill` muda não entra na medição e não ganha aviso; nas 312 técnicas nenhuma carga ficou abaixo de 0,05 s.
  Gatilho para mover o gancho antes do despacho: a auditoria (`AvisosDeTecnica.auditar`) registrar um golpe com aviso −1 em playtest.
- **DANO SÓ DENTRO DO VERMELHO (12/12/2026, noite):** todo `RangeAttack` (o caminho de praticamente todo dano do mod; só 6 procedures chamam `hurt` direto) passa por `AvisosDeTecnica.adia_golpe`.
  Se o cubo de dano cai FORA da área anunciada (+ meia-aresta do cubo + `FOLGA_DA_AREA` 1 m) — inclusive cubo de PROJÉTIL (a bola de fogo do Cabaji), atribuído ao dono pelo `OWNER_UUID` — ele não sai:
  ganha o próprio disco vermelho e só executa depois do tempo da tabela. Outros cubos do mesmo golpe durante a retenção saem junto, no mesmo horário. Sem área registrada, passa (não há como julgar).
  Resultado: `test_avisos_de_tecnica` 0 acertos fora do vermelho em 6 de 6 rodadas (antes ~metade) e TUDO OK; `test_aro_aro_seta` 9/9 (projétil do mod intacto).
  **Rede de segurança no funil `McEntidade.hurt` (`AvisosDeTecnica.retem_dano`):** dano de inimigo (ou de projétil/explosão dele) a um JOGADOR que NÃO veio de um `RangeAttack` — raio do mod,
  impacto de flecha, explosão, as procedures com `hurt` direto — só acontece sobre uma área já mostrada: se o jogador não está na área da técnica (golpe dos últimos 8 s) nem num disco ativo, o dano espera o
  tempo da tabela com um disco de 1,5 m sobre ele (vários danos do mesmo inimigo saem juntos). `hurt` de dentro do `RangeAttack` não passa de novo (já julgado). Teste: `test_dano_direto_no_vermelho` (3/3).
  **Limites que sobram:** dano SEM atacante (fogo, queda, efeitos contínuos que não guardam o autor) passa direto; faixa ativa não conta como "área já mostrada" na rede de segurança (só disco e a área da técnica).
- **Co-op:** o convidado continua sem ver o aviso (gerente local do host) — pendente, etapa 4 do plano.


## Como funciona
- **Quem é forte:** `PersonagemMinePiece` que não é jogador, com `chefe` ou `vida >= 100` (`AvisosDeTecnica.forte`). Marinheiro/pirata comuns não.
- **Os golpes são os do mod** (IA do mod, fiéis). Nada é inventado: a área de cada golpe foi **medida** dos cubos de dano reais
  (`RangeAttackProcedure`, também os de projéteis, atribuídos ao dono) e gravada em `mapas/east_blue/avisos_de_tecnica.json`
  (chave `id:skill`, forma `disco` ou `faixa` no referencial do atacante, `primeiro` = segundos até o 1º dano).
- **Detecção do início:** `IaDoMod.um_tick` compara o `skill` persistente antes/depois do tick — pega todos os caminhos do mod
  (StartTechnique, CalculateAttack direto, `putDouble("skill")` direto).
- **Desenho:** reaproveita o `AvisoVermelho` do Gorila-rei (mesmo visual de boss). A área segue o atacante até ele andar 0,6 m e então trava;
  enche até o golpe; estoura no 1º dano e some.
- **Aviso mínimo 0,6 s** (o mais curto do Gorila-rei, na fúria). Golpe que acertaria antes fica **pausado** pela diferença, com a área já no
  chão; o golpe em si não muda. Golpes com carga < 0,3 s (jabs 100/101) ficam sem aviso — não são "o ataque que estão carregando".

## Arquivos
- `src/historia/east_blue/avisos_de_tecnica.gd` — tabela, detecção, gerente do desenho, gravação para medição.
- `src/minecraft/ajustadas/RangeAttackProcedure.gd` — invólucro sem mudança de mecânica (observa o cubo de dano).
- `src/minecraft/ia_do_mod.gd` — gancho do `skill` antes/depois e espera enquanto segura.
- `tools/dev_tests/medir_avisos_de_tecnica.gd` — remede (`--so=id,id`, `--refazer`, `--ticks=N`); grava por personagem e retoma.
- `tools/dev_tests/test_avisos_de_tecnica.gd` — teste em tempo real com o Cabaji; `captura_aviso_de_tecnica.gd` — foto em tela oculta.

## Validação (05/12/2026)
- `test_avisos_de_tecnica.gd` TUDO OK: o pirata comum não gera aviso; o Cabaji gera; o golpe acerta o jogador DENTRO da área; o 1º dano
  chega 0,65 s depois do aviso; o centro fica onde a medição diz (investida 655: 8,6 m à frente); o aviso some depois do golpe.
- Captura em tela oculta: `art_src/validation/aviso_de_tecnica/` (área vermelha no chão enchendo até o golpe).
- Zoro: o `zoro_1` (inimigo) tem aviso no 157 (Tatsu Maki, carga 0,6–0,75 s) e no 651. O `zoro_east_blue` está sem espadas na mão e
  o cérebro dele larga o jogador como alvo (é neutro): não luta, então não tem golpe a medir.

- Medição completa: 71 personagens fortes, 271 golpes; 138 golpes carregados (≥ 0,3 s) com aviso, em 62 personagens. Sem nenhum golpe
  carregado com dano em área: ace_1, chu, mihawk, mihawk_cross_guild, mr_1, mr_5, perona, smoker_2_years, zoro_east_blue.

## Limites conhecidos
- Golpe nunca medido (personagem fora da medição, técnica rara que não saiu) não tem aviso. Remedir depois de mudar a IA do mod.
- O convidado do co-op não vê o aviso (o gerente é local do host). Gatilho para revisitar: quando o co-op entrar em playtest com fortes.
- A área é a do 1º impacto (janela de 1 s); técnicas que andam muito (o Kuro) mostram uma área grande.


## Contrato do dano por vítima (12/12/2026, revisão do Codex #563–#569)
- Dentro do `RangeAttack` o mod decide a colisão; o vermelho recorta por vítima (`vitima_no_vermelho`): o CENTRO do jogador precisa estar na forma MOSTRADA (`_na_forma`: tolerância do corpo 0,4 m, sem folga invisível) — área da técnica
  (só depois de completa, janela de 1,5 s a partir da aplicação) ou o disco REAL que o cubo ganhou (pronto_em → +0,6 s).
- Cada aplicação retida leva um descritor imutável (`_descritor`) e uma foto de `Damage`/`Range` da entidade que o RangeAttack lê; nada é reconstruído do META na soltura.
- Dano direto (`retem_dano`): revalida no impacto contra o disco que o cobre (esquiva vale), por jogador, mesma `_na_forma`.
- **Lacunas explícitas:** golpe sem área registrada/skill divergente passa (não há como julgar); dano contínuo/status corporal e dano sem autor passam; altura (volume vertical) e regiões novas de ricochete/guiado NÃO foram tocadas (a colisão real do mod decide);
  tolerância 0,4 m, ruído dos segmentos e status aguardam decisão do dono.

### Roteiro de playtest focado (12/12/2026)
Casos dirigidos, sem afirmar cobertura global: (1) esquivar saindo do disco durante o aviso; (2) golpe repetido (jabs) e rajada longa — medir sobreposição/legibilidade/custo dos discos próprios;
(3) bola de fogo do Cabaji (faixa de voo); (4) **aviso → morte → renascimento antes da soltura** (LACUNA: respawn que reutiliza o nó; se o dano passar, gravar um id de vida no descritor com o responsável pelo ciclo de vida);
(5) troca de cena com aviso pendente; (6) co-op: convidado vê o aviso e a esquiva vale.

**Voo medido (12/12/2026):** 90 técnicas com `voo` (71 com largura ≤ 6 m viram faixa em jogo; as maiores, como o soco de gigante, ficam no disco medido). O voo da Fresh Fire do Cabaji (1357) só aparece quando o robô de medição
fica a distância de lançamento (uma rodada teve 52 cubos distantes, três tiveram 7): o `voo` dela foi gravado a partir da rodada boa (largura 2,58 m, 53 cubos) e a ferramenta pode regravá-lo vazio — conferir após remedir.


### Respawn e efeito contínuo (12/12/2026, decisões do dono)
- **Respawn:** `Player.die_and_respawn` e `reviver_do_coracao` gravam o meta `morreu_em` (ms). Aviso/dano retido de antes dessa marca não vale para a vida nova (descritor `nasc` e a soltura do dano direto conferem). Teste: aviso → morte → renascimento antes da soltura (sem dano).
- **Dano contínuo/status:** `McEntidade.setSecondsOnFire` e `addEffect` consultam `AvisosDeTecnica.nega_efeito`: dentro de um `RangeAttack` de inimigo o jogador só é incendiado/afetado se está no vermelho DESTE golpe;
  o efeito contínuo (fogo, veneno...) nasce de uma área mostrada e dura o que o mod manda. Fora de golpe de inimigo (ambiente, poção) nada muda. Limite: o tique do efeito depois de aplicado não é revalidado, e dano sem autor fora de golpe segue livre.
- A ferramenta de medição não apaga mais um `voo` já medido quando uma rodada sai sem ele.
