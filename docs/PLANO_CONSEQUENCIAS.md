# Plano: consequências de missões importantes (22/12/2026)

**Pedido do dono:** consequências como destruição de ilha ou perda de recurso importante quando uma missão importante não é cumprida (ex.: não deter o Kuro, a Kaya morre).
**Estado (23/12/2026, 23:48):** fase 0 feita, menos o aviso ao zarpar sem vencer o Buggy. **Fase 1 (Kaya) FEITA e testada** (regras, save, mapa real, co-op antes e durante; falta playtest): `src/historia/consequencias/`
(`tabela_de_crises.gd`, `regras.gd`, `vigia_de_crises.gd`, `tumulo.gd`), missão `a_vinganca_de_merry`, campo `exige` (ordem entre NPCs diferentes) em `missoes.gd`.
Padrões adotados sem confirmação do dono (ele pediu para não perguntar): 3 quedas, 20 min, 60 s fora a mais de 200 m, morte permanente, Merry a 5000 depois da vingança, quedas do convidado não contam.
Diferenças do plano: a missão já aceita num save antigo fica sem risco (não há confirmação na próxima visita); não há cópia `.bak`; a mansão não apaga as luzes; o Kuro da vingança fica em 700 de vida (teto dos chefes), não 749.
Testes: `test_consequencias_regras`, `test_consequencias_kaya_no_mapa`, `run_net_coop_reacao.sh kaya antes|durante`. Falta o dono ver em jogo; as fases 2 a 4 seguem como plano.
**Nota:** este plano foi escrito antes de `docs/agentes/CONHECIMENTO.md` ficar pronto e não o incorpora.

Caminhos sem prefixo são relativos a `src/historia/`.

## 1. Resumo das decisões

| # | Decisão | Motivo | Dono confirma? |
|---|---|---|---|
| D1 | Poucas "crises" marcadas, no máximo uma por ilha; o resto das missões continua sem falha | Punir as ~100 missões cansa e exige conteúdo pós-falha para todas | Sim |
| D2 | A crise só arma quando o jogador ACEITA, numa tela que diz o que se perde | Aviso claro e justo | Sim |
| D3 | Três gatilhos: abandonar a ilha, 3 quedas, relógio de jogo ativo (20 a 25 min) | "Não cumprir" precisa de definição observável | Sim (números) |
| D4 | Morte de personagem é permanente; recurso (navio, loja, vila) tem redenção | A perda pesa sem travar o save | Sim |
| D5 | A rota para a próxima ilha, um barco, comida e o XP da cadeia nunca se perdem | Nenhum save travado nem abaixo do nível | Não (invariante) |
| D6 | Save antigo nunca falha retroativamente | O jogador não aceitou o risco | Não |
| D7 | Em co-op manda o anfitrião; o save do convidado não perde nada | O progresso do convidado é dele (decisão de 30/11) | Sim |
| D8 | Vila inicial e Alvida ficam como estão; a vila ganha só um aviso ao zarpar | Foram escolhas do dono | Sim (o "sem aviso" da vila foi pedido em 17/12) |

## 2. Levantamento do que existe

### 2.1 Arcos

Todos herdam `arco_de_ilha.gd` (`ArcoDeIlha`): inimigos de missão (`nascer`), morte do chefe (`_ao_derrotar`, `_chefe_caiu`), `_aceita`/`_passou`. São instanciados em `ModoHistoria.gd:500-651`.

| Arco (arquivo) | Missões (quem dá) | `realizar` / luta / chefe cai |
|---|---|---|
| `shells_town/arco_do_morgan.gd` | caçador preso, bolinhos, espadas, Morgan, despedida | 270 / 301 / 330 |
| `orange_town/arco_do_buggy.gd` | ladra (Nami), loja do Chouchou e canhão (Boodle), palhaço (Nami), partida | 132 / 156 / 195 |
| `syrup_village/arco_do_kuro.gd` | M1-M3 Usopp, M4 e M6 Merry, M5 Kaya | 115 / 141 / 192 |
| `baratie/arco_do_krieg.gd` | prato, defesa, Gin, Krieg, partida (Sanji/Zeff) | 87 / 122 / 170 |
| `arlong_park/arco_do_arlong.gd` | vila, pedido, oficiais, Kuroobi, Arlong, navegadora | 87 / 125 / 155 |
| `loguetown/arco_de_loguetown.gd` | espadas, cadafalso, Buggy+Alvida, Tashigi, tempestade | 82 / 109 / 139 |
| `cabo_gemeo/arco_do_cabo_gemeo.gd` | Crocus, caçadores, Laboon, Log Pose | 77 / 117 / 142 |
| `whiskey_peak/arco_de_whiskey_peak.gd` | festa e partida (Igaram), caçadores, Mr. 5, Vivi | 78 / 97 / 137 |
| `little_garden/arco_de_little_garden.gd` | banquete, duelo, Mr. 3, paz, partida (Vivi) | 85 / 104 / 131 |
| `drum/arco_de_drum.gd` | soldados, subida, Wapol, cerejeira (Vivi) | 87 / 106 / 146 |
| `alabasta/arco_de_alabasta.gd` | terra seca, Bon Clay, Mr. 1, cassino, Crocodile (Vivi) | 89 / 108 / 136 |
| `jaya/arco_de_jaya.gd` | Mock Town, Bellamy, Noland, sino (Cricket) | 74 / 96 / 116 |
| `skypiea`, `water7`, `enies_lobby`, `thriller_bark`, `sabaody`, `amazon_lily`, `marineford` | quase tudo dado por `npc_comida` (o Chef) | ~70-75 / ~92-97 / ~112-117 |

Missões fora de arco: ilha inicial e Macacos (`missoes/missoes.gd:37-239`), Dawn (`missoes.gd:242` em diante; `dawn/missao_do_higuma.gd`, `dawn/gray_terminal.gd`, `dawn/treino_do_garp.gd`), Alvida (`alvida/`).

**Skypiea em diante** usa o Chef como dador provisório. Essas ilhas não têm personagem para perder: ficam fora até ganharem NPCs próprios (gatilho).

### 2.2 Como se falha hoje

| Onde | O que acontece | Evidência |
|---|---|---|
| Arcos, morrer na luta | Nada. Ao passar de `DESISTE` (130-220 m) os inimigos somem e voltam depois | linha "luta" da tabela, `sumir_inimigos` em `arco_de_ilha.gd` |
| Arcos, ir embora | Nada. A missão fica `aceita` para sempre | idem |
| Higuma | Derrota apaga a missão, que volta a `disponivel` | `dawn/missao_do_higuma.gd:473-485` |
| Gray Terminal | Fogo de 150 s; estourou, zera e recomeça | `dawn/gray_terminal.gd:35,129-175` |
| Treino do Garp | Corrida de 90 s, repetível | `dawn/treino_do_garp.gd:17` |
| Alvida | **Falha de verdade**: `FALHOU` para sempre, perde o que carrega | `alvida/regras_da_alvida.gd:90-106` |
| Vila inicial | **Consequência de verdade**: sair sem vencer o Buggy, ou perder para a Alvida, destrói a vila | `vila_destruida.gd:32-80`, `alvida/missao_da_alvida.gd:515-519` |

Já existem, portanto, o estado `FALHOU` (`missoes.gd:2006`, `progressao.gd:968-976`, salvo em `serializacao_do_progresso.gd` no bloco de missões) e um precedente de mundo destruído persistente.

### 2.3 Save e progressão

- `progressao.gd:31-33` (formato, `VERSAO` 4), `para_dict` l. 1328, `salvar` l. 1362 (temporário + troca).
- `sistemas: Dictionary` (l. 288) é salvo por cópia profunda; `vila`, `alvida`, `desafio_buggy` e `reputacao` já moram ali.
- `serializacao_do_progresso.gd:6,15-32`: save com versão **menor que 4 é reiniciado**. `VERSAO_DO_REINICIO` não pode mudar.
- A hora do dia não vai para o save (`world/ciclo_dia_noite.gd:22`): o relógio da crise não pode usar dia/noite.

### 2.4 Problemas que o sistema precisa resolver (vistos no código)

1. **`FALHOU` no meio de uma cadeia trava o NPC.** (Risco do sistema novo, não defeito de hoje: a única missão que falha, `alvida_no_navio`, é `por_evento` e a cadeia a pula.) `atual_do_npc` (`missoes.gd:2054`) devolve a primeira não `ENTREGUE` e `falta_a_anterior` (l. 2044) exige `ENTREGUE`. Precisa de `resolvida = ENTREGUE ou FALHOU`.
2. **A cadeia só prende missões do mesmo NPC** (l. 2044-2049). Dá para aceitar o Kuro (Kaya) sem ter feito a ladeira (Usopp). A crise não pode depender da ordem.
3. **A migração devolve o que a falha tirou.** `serializacao_do_progresso.gd` dá `navio_merry` e o Going Merry a todo save com `o_going_merry` entregue e sem a marca. A perda precisa gravar a marca.
4. **O convidado não via a destruição da Vila Inicial: CORRIGIDO em 23/12/2026** (`ModoHistoriaConvidado.destruir_vila`, RPC `vila_destruida` do espelho; sonda `run_net_coop_reacao.sh vila`, 0 falhas nos dois processos). Falta generalizar para as outras ilhas (fase 2).
5. **Nami e Sanji também saem na roleta** (`catalogo_de_tripulantes.gd:38-53`). "Perder a Nami" precisa bloquear o sorteio, senão é reversível por 100 moedas.
6. **Preços de teste** (`equipamentos/itens_do_remaster.gd:28`, `frutas/perfil_de_frutas.gd:177`, `preco_de_teste = 1`). Desconto ou multa em preço não tem efeito perceptível enquanto isso valer.
7. `VilaDestruida.aplicar` (l. 66-72) altera a partição de forma destrutiva: não serve para reconstruir.

8. **A ordem da `TABELA` decide a missão da vez.** `atual_do_npc` (`missoes.gd:2054`) devolve a primeira não entregue na ordem do dicionário, sem olhar `depois_de`. Regra para toda missão substituta: a entrada fica **logo depois da missão que falhou e antes da próxima do mesmo NPC**. Em Syrup: `o_capitao_kuro` → `a_vinganca_de_merry` → `o_going_merry`, e `o_going_merry` passa a depender de `resolvida("o_capitao_kuro")` e, se a Kaya morreu, de `a_vinganca_de_merry` entregue. Sem isso o Merry oferece a partida antes da vingança. Substituta com `so_apos_perder` é pulada por `atual_do_npc` enquanto a crise não foi perdida.

## 3. Regras de jogo

### 3.1 Ciclo de uma crise

`latente -> armada -> salva` ou `armada -> perdida -> redimida` (quando houver redenção).

- **Armar:** ao aceitar qualquer missão listada como gatilho da crise, numa tela de confirmação: o que está em risco, o tempo, as tentativas, o nível recomendado. "Ainda não" é sempre uma opção e não custa nada. Quem nunca aceita nunca perde.
- **Abandono:** ficar a mais de 200 m da ilha. Aviso na hora e 60 s para voltar. Também há confirmação ao zarpar.
- **Quedas:** a 3ª morte durante a crise. Contador visível.
- **Relógio:** segundos de jogo ativo na ilha. Não conta com o jogo fechado, pausa, cena ou carregamento. Aviso em 50%, 25% e nos últimos 2 min.
- **Co-op (24/12/2026):** só as quedas do anfitrião contam; basta um jogador na ilha para ela não estar abandonada; o convidado lê os mesmos avisos.
- **Avisos:** faixa própria (`src/ui/aviso_de_crise.gd`); a amarela segue desligada. A cena da perda só toca perto do túmulo e depois da tela de morte.
- **Salvar:** derrotar o chefe da crise. Vale imediatamente, sem depender de entregar a missão.
- **Sem crise:** lançador de teste (F8, `TesteDeIlha`).
- Fechar o jogo no meio mantém quedas e segundos já gastos (recarregar não é escapatória).

### 3.2 Invariantes (cobertas por teste)

1. A rota (`premio: ilha_*`) continua obtenível.
2. Barba Negra, vendedor de barcos, recrutador e armeiro do cais (`npcs/npcs_do_cais.gd:20`) continuam, salvo na vila inicial, que já deixa o bote.
3. Existe comida comprável na ilha ou no caminho: onde a vila cai, um chef fica junto ao cais (a criar; `colocar_chefs` lê o mapa sem filtro e precisa passar pelo mesmo filtro).
4. Toda missão perdida tem uma substituta com o **mesmo XP** e ouro menor (50%). A perda é de mundo e recurso, não de nível.
5. Nenhum NPC morto é dador da única missão que abre o resto da ilha.
6. Nível, moedas guardadas, fruta, habilidades e inventário não são tocados.

## 4. Tabela arco a arco

Janela = 3 quedas e o tempo indicado, além do abandono.

| Crise (arco) | Arma ao aceitar | Aviso ao jogador | Janela | O que se perde | Efeito visível | Como continua | Redenção |
|---|---|---|---|---|---|---|---|
| **Kaya** (Kuro) | `a_ladeira`, `os_gatos_de_guarda` ou `o_capitao_kuro` | Kuro na praia: "a herdeira morre ao amanhecer" (cena que já existe, l. 243) | 20 min | Kaya morre; **Going Merry** não é entregue | Sem a Kaya, túmulo no jardim, mansão apagada, Merry de luto, falas novas na partida | `o_capitao_kuro` vira `falhou`; Merry dá "A vingança" (Kuro +30%); `o_going_merry` dá só a rota | Kaya não volta. O Merry pode ser comprado depois da vingança (5000, a calibrar) |
| **Orange Town** (Buggy) | `o_canhao_do_buggy` ou `o_palhaco` | Boodle: "a Buggy Ball aponta para a cidade" | 20 min | Bairro da loja destruído; loja de ração e vendedores dele; desconto local | Casas somem, entulho, fumaça, Boodle no cais | Buggy continua no circo; Nami entra ao vencê-lo, como hoje | Reconstrução: 3000 em moedas e 1 missão de Boodle |
| **Zoro** (Morgan) | `os_bolinhos_da_rika` | Helmeppo: "o caçador será executado" | 25 min | Zoro morre: não entra na tripulação; roubo das espadas perde sentido | Cruz vazia e três espadas fincadas; estátua de pé até o Morgan cair | `as_espadas_do_zoro` vira `falhou`; Morgan continua derrotável (hoje ele só nasce com `zoro_solto`, `arco_do_morgan.gd`: a variante precisa dispensar isso, senão trava); despedida do Coby dá a rota | Não há. **Dono confirma:** matar o Zoro é pesado; alternativa é ele ser transferido e reaparecer em Loguetown |
| **Baratie** (Krieg) | `a_defesa_do_baratie` | Zeff: "se o convés cair, o Krieg leva o navio" | 20 min | Restaurante tomado: sem chef nem comida a bordo; **Sanji** não entra (e sai da roleta) | Restaurante fechado, bandeira do Krieg, Zeff ferido na plataforma | Missão "Retomar o navio" (Zeff) dá o XP; rota por `rumo_ao_all_blue` | Retomada devolve restaurante e Sanji |
| **Cocoyasi** (Arlong) | `o_pedido_da_nami`, `os_oficiais_de_arlong` ou `a_queda_de_arlong` | Nami: "se o Arlong sobreviver, ele arrasa a vila" | 25 min | Vila destruída (lojas e moradores); **Nami** deixa a tripulação e sai da roleta | Ruínas, mikans queimadas, Genzo e Nojiko no cais | Arlong continua derrotável ("A dívida de Cocoyasi", Genzo); rota preservada | Vencer depois devolve a Nami; a vila fica em ruínas até 8000 em moedas |
| **Laboon** (Cabo Gêmeo) | `os_cacadores_de_baleia` | Crocus: "se os arpões ficarem, ela morre" | 15 min | Laboon morre | Carcaça na costa, Crocus calado | `o_log_pose` igual (Crocus vive) | Não há |
| **Nanohana** (Alabasta) | `o_palhaco_do_deserto` | Vivi: "a guerra começa em Nanohana" | 25 min | Nanohana destruída na guerra civil; comércio do porto | Cidade em ruínas, feridos, falas da Vivi | Vivi vive sempre (dá toda a cadeia); Crocodile continua | Reconstrução após derrotar o Crocodile: 20000 |
| **Gray Terminal** (Dawn) | fora da primeira versão | Dadan (já existe) | 150 s (já existe) | Nada: fica repetível como hoje | já implementado | recomeça na próxima chegada | **Dono confirma** se os moradores não resgatados devem morrer de vez |
| **Vila inicial** (Buggy) | sempre | **novo:** confirmação ao zarpar sem ter vencido | ao chegar a outra ilha | Já implementado | Já implementado | Bote | Opcional na fase 4 |
| **Alvida** | (existente) | duelo | 1 tentativa | Itens carregados | já implementado | já implementado | nenhuma |

Sem crise na primeira versão:
- **Higuma, Garp, Macacos, treino:** continuam repetíveis.
- **Loguetown:** candidato à fase 4 (perder = preso pelo Smoker, multa de 30% das moedas, espada equipada confiscada até resgate). Depende dos preços reais.
- **Whiskey Peak:** Igaram dá a partida; matá-lo exigiria trocar o dador. Adiado.
- **Little Garden, Drum, Jaya:** candidatos (gigante preso em cera, vila de Drum tomada, ouro do Cricket roubado). Gatilho: fases 1 a 3 aprovadas em playtest.
- **Skypiea a Marineford:** sem NPCs próprios. Gatilho: quando ganharem.

## 5. Sistema técnico

### 5.1 Peças

| Arquivo novo (`src/historia/consequencias/`) | Papel |
|---|---|
| `tabela_de_crises.gd` | Dados puros: id, ilha, missões que armam, alvo que salva, janela, textos, efeitos, missão substituta, rota preservada |
| `regras_de_consequencias.gd` | Estado e transições (`RefCounted`, sem nó), no molde de `RegrasDaAlvida` |
| `vigia_de_crises.gd` | Nó: relógio, abandono, quedas, HUD |
| `mundo_apos_crise.gd` | Traduz estado em filtro de peças, NPCs ausentes e objetos (túmulo, fumaça) |

Exemplo de entrada:

```gdscript
"syrup_kaya": {
	"ilha": Ilhas.SEXTA, "arma": ["a_ladeira", "os_gatos_de_guarda", "o_capitao_kuro"],
	"salva": "kuro", "segundos": 1200, "quedas": 3,
	"falha": ["o_capitao_kuro"], "substituta": "a_vinganca_de_merry",
	"efeitos": {"npcs_mortos": ["npc_kaya"], "sem_barco": "navio_going_merry", "pecas_fora": [], "objetos": ["tumulo_kaya"]},
}
```

### 5.2 Ganchos no código existente

| Onde | Mudança |
|---|---|
| `missoes/missoes.gd:2044-2084` | `resolvida()` (entregue ou falhou) na cadeia; campo `so_apos_perder` para a missão substituta |
| `progressao.gd:983` | `aceitar_missao` avisa as regras; a confirmação fica na UI (`missoes/loja_de_missao.gd`) |
| `arco_de_ilha.gd` (`_ao_derrotar`, `_chefe_caiu`) | Chamar `RegrasDeConsequencias.alvo_abatido` |
| `ModoHistoria.gd:2103` | Sinal de queda em torno de `MorteDoJogador.iniciar` (Alvida e Higuma trocam `ao_morrer`: preservar) |
| `ModoHistoria.gd:744` | Vigia ligado a `DetectorDeIlha.ilha_atual`; a distância usa `Ilhas.distancia` |
| `ilhas/streaming_de_ilhas.gd:79-124` | `filtro_de_pecas: Callable(id, pecas)`, não destrutivo (permite reconstruir) |
| `npcs/npcs_da_ilha.gd:25`, `npcs/npcs_do_cais.gd`, `missoes/inicio_da_jornada.gd` | Pular NPC ausente |
| Arcos das crises | Variantes: Zoro fora da cruz, Sanji/Nami não recrutados, falas e cenas que citam quem morreu (`arco_do_kuro.gd:250-262`) |
| `tripulantes/recrutamento.gd` / catálogo | Excluir do sorteio quem se perdeu |
| `serializacao_do_progresso.gd` | Sanear o bloco novo; respeitar a marca do Going Merry |
| `ModoHistoriaConvidado.gd` | Aplicar o mesmo filtro |

### 5.3 Estado no save

`progressao.sistemas["consequencias"]`:

```json
{"v": 1, "crises": {"syrup_kaya": {"estado": "armada", "segundos": 412.0, "quedas": 1, "perdida_por": ""}}}
```

Saneamento na carga: id só da tabela, estado só da lista, números finitos, presos aos limites (o JSON devolve float). Transições idempotentes; perda e `missoes[id] = falhou` entram no mesmo salvamento, como em `registrar_derrota`. Segundos gravados a cada 15 s e nos eventos.

### 5.4 Migração

- `VERSAO` continua 4; `VERSAO_DO_REINICIO` não muda. O bloco tem versão própria (`v`).
- Sem o bloco: nenhuma crise. Alvo já cumprido (missão `pronta` ou `entregue`): `salva`.
- Missão de gatilho já `aceita` antes da atualização: fica `latente`; na próxima visita à ilha a confirmação aparece. Recusar mantém o comportamento antigo.
- `vila` e `alvida` não migram: continuam nos blocos atuais.
- Cópia do save (`.antes_consequencias.bak`) na primeira vez que uma crise arma.

### 5.5 Co-op

- O anfitrião é a única autoridade: estado, relógio e perda no save dele.
- O convidado recebe `{id: estado}` por RPC confiável ao entrar e a cada mudança; monta o mundo com o filtro e vê o HUD da crise.
- Abandono só conta quando **ninguém** está na ilha. Quedas contam só as do anfitrião.
- A confirmação é do anfitrião; o convidado é avisado na tela.
- Perda nunca é escrita no `coop_convidado.json`.
- Limite conhecido: os arcos só olham o jogador local; o vigia precisa ler a lista de jogadores, os arcos não mudam.

## 6. Fases

Custo relativo: P (até ~150 linhas), M (~150-500), G (mais de 500 ou depende de arte).

| Fase | Conteúdo | Pronto quando | Custo | Riscos |
|---|---|---|---|---|
| 0 | `resolvida()` na cadeia; `atual_do_npc` pula `so_apos_perder` e respeita a ordem da §2.4 item 8; (convidado e vila destruída: feito em 23/12); confirmação ao zarpar sem vencer o Buggy | Teste prova que `falhou` não trava o NPC e que, com a Kaya morta, o Merry oferece a vingança ANTES da partida; sem a perda, nunca oferece a vingança | P/M | Mexe na regra de cadeia de todas as missões |
| 1 | Núcleo (tabela, regras, vigia, save, HUD) e **só a Kaya**, fim a fim, sem arte nova | Salvar, perder pelos 3 gatilhos, recarregar, seguir até a 7ª ilha e recuperar o Merry | G | Migração do navio; falas que citam a Kaya |
| 2 | Filtro de peças, mundo destruído reversível, co-op; Orange Town e Cocoyasi | Destruir e reconstruir sem duplicar peça nem NPC; convidado vê igual | G | Peças selecionadas por id mudam se a ilha for regerada |
| 3 | Zoro, Baratie, Laboon, Nanohana | Cada uma passa o teste de invariantes e um playtest | M cada | Volume de textos e cenas alternativas |
| 4 | Loguetown, Little Garden, Drum, Jaya; ruínas com arte própria (Codex) | Preços reais de volta | G | Arte; economia |

Parar após a fase 1 para o playtest do dono antes de escalar.

## 7. Testes

Rodar só com `tools/dev_tests/godot_seguro.sh`, um por vez.

- `test_consequencias_regras.gd` (sem cena): cada transição; idempotência; perder depois de salvar não faz nada; 3 quedas; relógio parado em pausa e cena.
- `test_consequencias_save.gd`: save sem o bloco, bloco corrompido, ida e volta, o Merry não é devolvido pela migração, `test_reinicio_do_save` continua passando.
- `test_consequencias_invariantes.gd`: percorre a tabela, força cada perda e confere rota, XP somado igual, ilha com cais e nenhum NPC com cadeia travada. Toda crise nova entra sozinha.
- `test_consequencias_kaya_no_mapa.gd`: mapa real, os 3 gatilhos, aparência do mundo após recarregar.
- Regressão: `test_syrup_arco`, `test_orange_town_arco`, `test_shells_town_arco`, `test_baratie_arco`, `test_arlong_arco`, `test_vila_destruida`, `test_alvida_fuzz_e_save`, `test_vendedor_de_barcos`.
- Co-op: ampliar as sondas `net_historia_host_probe` / `net_historia_client_probe`.
- Playtest do dono: o aviso se entende, a janela é justa, a perda pesa.

## 8. Avaliação da arquitetura

1. **Benefício imediato:** escolhas passam a ter peso, começando pela Kaya.
2. **Impacto futuro:** crise nova vira entrada na tabela mais variantes de cena.
3. **Manutenção:** regras puras e testáveis; o custo maior é conteúdo (falas e cenas com duas versões).
4. **Extensão:** vila e Alvida podem migrar para a tabela depois. Gatilho: a segunda vez que uma delas precisar mudar.
5. **Custo:** alto nas fases 1 e 2, médio por crise depois.
6. **Riscos:** jogador sentir-se punido por sair para evoluir (mitigado por aceite explícito e nível recomendado); `ModoHistoria.gd` (2146 linhas) e `progressao.gd` (1370, acima do limite de 900 citado em `serializacao_do_progresso.gd`) receberem mais código: toda lógica nova fica em `consequencias/`.

## 9. Para o dono confirmar

1. Poucas crises, só ao aceitar (D1, D2).
2. Números: 3 quedas, 20 a 25 min, 60 s de tolerância no abandono.
3. Morte permanente da Kaya e da Laboon.
4. Zoro pode morrer, ou é transferido e reaparece.
5. Perder a Nami e o Sanji inclusive da roleta.
6. Aviso ao zarpar sem vencer o Buggy (hoje, por pedido dele, não há aviso).
7. Gray Terminal continua repetível.
8. Quedas do convidado não contam.
9. Deve existir um modo "sem consequências permanentes"? Recomendo não na primeira versão.
