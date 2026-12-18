# Dawn Island — vegetação interativa (plano de 04/12/2026)

Pedido do dono: "partir para a vegetação com interação com a mesma, coletáveis, possibilidade de subir nas árvores etc."
Respostas na pergunta de alinhamento (04/12/2026):
- **Arte:** refazer a vegetação em voxel a partir de folhas do Codex (mesmo fluxo dos animais) **e** dar interação.
- **Subir nas árvores:** com a **escalada do parkour** (`src/player/escalada.gd`): pular contra o tronco agarra, sobe como escada,
  puxa-se para a copa e anda por cima. Copas grandes viram plataforma (mirante, pular de árvore em árvore).
- **Coletáveis servem para:** comida e cura · venda · receitas · segredos/eventos (os quatro).

Continua com a fauna: [DAWN_FAUNA_E_EVENTOS_PLANO.md](DAWN_FAUNA_E_EVENTOS_PLANO.md) (zonas na §2).

## 1. O que já existe (reusar, não duplicar)

| Sistema | Arquivo | Usa assim |
|---|---|---|
| Derrubar árvore/arbusto com machado, madeira, rebrota 10 min | `src/historia/coleta/vegetacao_coletavel.gd`, `coleta_de_madeira.gd` | árvores novas entram na categoria `arvores` da loja → viram derrubáveis sem código novo |
| Frutas presas na copa (pontos `Fruta_*` do .glb), caem a cada 5 min | `src/historia/pomar/pomar_da_ilha.gd` | as frutíferas novas exportam `Fruta_*` e `frutas_da_arvore` |
| Escalada frontal (agarra, escada, borda, sobe sem teleporte) | `src/player/escalada.gd` + campo `escalavel` da loja | tronco e copa das árvores novas com `escalavel = true` |
| Provisões (comida/bebida, fome/sede, compra) | `src/historia/tripulantes/provisoes.gd` (`ITENS`) | coletáveis comestíveis entram em `ITENS` |
| Venda | `ProgressaoDoPersonagem.vender_item_de_pesca` | generalizar para "vender item da ilha" (mesmo molde) |
| Interagir com E | `HistoriaHud.ligar_interagivel(no)` (`interagir()`, `dica()`) | cada coletável é um interagível |

Hoje a Dawn tem **752 peças** do pacote genérico `floresta_*` (bétula 42, carvalho 40+35, toco 38, arbustos ~116, flores 33+19,
olmo 31, pinheiro 36, abeto 32, palmeira 35, cogumelo 18, pedras 32...). Nenhuma veio de folha do Codex.

## 2. Princípios

1. **Voxel como os animais**: cada planta é feita de caixas no Blender (`tools/blender/plantas_dawn.py`, molde de `animais_dawn.py`),
   azulejos 16×16 do Codex por material. Silhueta reconhecível a 30 m; detalhe só onde o jogador encosta (tronco, copa, coletável).
2. **A planta diz o que faz**: tudo que se coleta tem um sinal visível (cor saturada, brilho leve à noite nos raros); árvore escalável
   tem tronco com degraus/nós visíveis (o "aqui dá para subir" do parkour); o que não interage fica em tons mais calmos.
3. **Coletar é rápido** (E, 0,4 s) e **rebrota** (1–20 min conforme a raridade); o raro fica alto, escondido ou só à noite.
4. **Zona → flora → fauna**: cada coletável mora onde um bicho da §2 da fauna vive (mel perto do urso, ervas na margem do crocodilo):
   explorar = risco + recompensa.
5. **Desempenho**: as 752 peças viram MultiMesh por espécie onde não interagem; só os coletáveis próximos ao jogador são nós com
   colisão/interação (LOD como a `PopulacaoDeAnimais`). Medir antes/depois (`medir_cpu_fauna_dawn.gd` como molde).

## 3. Flora por zona

| Zona (centro local) | Árvores / porte | Coletáveis (raro em **negrito**) |
|---|---|---|
| Cais e praia (0, +225) | palmeira (coco), arbusto de praia | coco (no alto da palmeira — escalar ou derrubar), concha (areia) |
| Vila Foosha (0, +165) | laranjeira, macieira (pomar), canteiros | laranja, maçã (pomar existente), flores de jardim (venda) |
| Fazenda (+120, +110) | macieira, cerca viva | trigo silvestre, ovos no galinheiro (já é fauna: só coleta) |
| Campos e colinas (±120, +60) | carvalho solitário (mirante), amoreira | amora (comida), camomila (receita de chá), **trevo de 4 folhas** |
| Monte Colubo (0, 0) | carvalho grande, **Árvore Anciã** (gigante, escalável até o topo), cedro | cogumelo marrom (comida), cogumelo vermelho (venenoso: só venda/receita), **colmeia** (mel; atrai o urso), **ninho no alto** (ovo raro) |
| Floresta do Meio (0, −110) | pinheiro, abeto, árvore caída (ponte) | samambaia (venda), erva-cura (cura), **cogumelo-lume** (só à noite, brilha) |
| Rio / pântano (−25, −118) | salgueiro, junco | junco (receita: cesto/venda), lírio-d'água (venda), erva-cura na margem |
| Gray Terminal (0, −170) | árvore seca, mato | sucata útil (venda barata), **planta resistente** (rara, receita) |

## 4. Coletáveis (fichas — números a calibrar no playtest)

| id | nome | como | rebrota | uso |
|---|---|---|---|---|
| coco | Coco | escalar a palmeira ou derrubar | 10 min | bebida (sede 40, fome 10) · venda 2 |
| concha | Concha | E na areia | 5 min | venda 1 |
| amora | Amora | E no arbusto (3 por arbusto) | 5 min | comida (fome 8) · receita torta |
| camomila | Camomila | E | 5 min | receita chá · venda 1 |
| cogumelo_marrom | Cogumelo marrom | E | 6 min | comida (fome 12) · receita ensopado |
| cogumelo_vermelho | Cogumelo vermelho | E | 6 min | **não comer** (dano 5) · venda 3 · receita tônico |
| erva_cura | Erva-cura | E | 8 min | cura 15 % · receita chá/tônico |
| samambaia | Samambaia | E | 4 min | venda 1 |
| junco | Junco | E | 4 min | venda 1 · receita |
| mel | Mel | E na colmeia (escalar) | 15 min | comida (fome 20) + cura 10 % · venda 6 · **atrai urso** (evento) |
| ovo_raro | Ovo de ninho | escalar até o ninho | 20 min | venda 25 · receita |
| cogumelo_lume | Cogumelo-lume | E, só à noite | 12 min | venda 15 · receita tônico forte |
| trevo_4 | Trevo de 4 folhas | E (1 % das moitas de trevo) | 30 min | venda 40 · (futuro: sorte) |
| laranja / maca | — | pomar existente | 5 min | já existem |

## 5. Receitas (cozinhar na fogueira)

Cozinhar numa **fogueira** (acampamento da Dadan, fazenda, cais) ou no **fogão do Partys Bar**: E abre a lista do que dá para fazer
com o que se tem. Lógica pura em `ReceitasDaIlha` (teste sem cena).

| Receita | Ingredientes | Resultado |
|---|---|---|
| Ensopado de cogumelos | 2 cogumelo marrom + água potável | fome 60, cura 10 % |
| Chá de ervas | 1 camomila + 1 erva-cura + água | sede 40, cura 30 % |
| Torta de amora | 4 amora + pão | fome 50 · venda 8 |
| Tônico da mata | 1 cogumelo vermelho + 1 erva-cura + mel | cura 60 % |
| Tônico do lume | 1 cogumelo-lume + 1 erva-cura + mel | cura 100 % + energia cheia |
| Carne com ervas | carne assada + 1 erva-cura | fome 100, cura 20 % |

## 6. Subir nas árvores

- Tronco e copa com `escalavel = true` (loja). Tronco **voxel com nós salientes** a cada ~0,8 m: lê como escada e dá
  colisão de caixa (a escalada precisa de face reta: caixa > cilindro).
- **Copa caminhável**: colisão de caixa achatada no topo da copa (as copas voxel já são caixas). Andar por cima e pular de copa em copa
  nas matas do Colubo e da Floresta do Meio (copas a ≤ 3 m uma da outra em trilhas "aéreas" marcadas).
- **Árvore Anciã** do Colubo: ~35 m, galhos-plataforma em espiral, ninho e baú de segredo no topo, vista da ilha inteira.
- Teste: a escalada headless já existe (`test_parkour*`): subir no tronco, chegar à copa, andar, sem teleporte.

## 7. Segredos e eventos da vegetação

- **Colmeia furtada**: pegar o mel faz um enxame (dano leve por 6 s) e chama o urso mais próximo — "fuja ou lute".
- **Ninho no alto**: ovo raro; o corvo/gaivota dono do ninho ataca enquanto você está lá em cima.
- **Noite do lume**: à noite os cogumelos-lume acendem na Floresta do Meio (mesma noite da Matilha: risco).
- **Baú da Árvore Anciã**: tesouro único (moedas + item) para quem chega ao topo.
- **Trevo de 4 folhas**: raro de verdade (1 %), dica ao encontrar o primeiro.

## 8. Pedido ao Codex (lote G)

Folhas no mesmo formato do lote F (perfil, frente, 3/4, escala), estilo voxel/Minecraft, fundo neutro, + azulejos 16×16 por material:
palmeira com cocos · laranjeira · carvalho grande · Árvore Anciã · pinheiro · abeto · salgueiro · árvore seca · árvore caída ·
amoreira · arbusto de praia · moita de trevo · camomila · cogumelo marrom · cogumelo vermelho · cogumelo-lume (dia/noite) ·
erva-cura · samambaia · junco · lírio-d'água · colmeia · ninho com ovos · fogueira de cozinhar.

## 9. Implementação (fases)

| Fase | O quê | Depende de arte? | Teste |
|---|---|---|---|
| V1 | `ColetavelDaIlha` (E, rebrota, item, aviso) + `RegrasDaColeta` pura + itens novos em `Provisoes.ITENS` | não (provisório) | `test_coleta_dawn` |
| V2 | Escalada nas árvores: `escalavel` no tronco/copa, copa caminhável | não (árvores atuais) | `test_escalar_arvore` |
| V3 | `ReceitasDaIlha` + fogueira interagível + venda genérica | não | `test_receitas_dawn` |
| V4 | `tools/blender/plantas_dawn.py` (folhas do Codex) + registro na loja | **sim** | prévias + `test_plantas_dawn` |
| V5 | Trocar as 752 peças da Dawn pelas novas (MultiMesh onde não interage) | sim | captura + CPU antes/depois |
| V6 | Segredos (colmeia, ninho, lume, Anciã, trevo) | parcial | `test_segredos_vegetacao` |

## 10. Checkpoint

- 04/12: plano escrito; respostas do dono registradas acima. Pedido ao Codex (lote G, #471; contrato de materiais #473).
- **V1 feita:** `RegrasDaColeta` (pura) + `ColetaDaDawn` (cena; 1 interagível no HUD, planta mais perto, rebrota, lume só à noite,
  visual provisório de caixas, usa `dawn_planta_<id>` da loja quando existir). 13 itens novos em `Provisoes.ITENS` (comida, bebida,
  "material" que não se come), `Provisoes.vender` (campo "venda"), `cura_de` aplicada ao terminar de comer (HUD). Conchas na faixa
  de areia (a 1ª zona caía no mar) e planta nunca abaixo de y 0,2. `test_coleta_dawn` 0 falhas (91/91 plantas no relevo real);
  regressão das provisões ok (`test_alimentos_variados`: contrato "todo alimento numa barra" exclui "material").
- Limitação: o convidado do co-op não colhe (roda no anfitrião). Venda: falta QUEM compra (V3: mercado da vila).
- **V4 feita (04/12):** `tools/blender/plantas_dawn.py` gera as 23 plantas pelas folhas + azulejos do Codex (lote G) →
  `mapas/modelos/dawn_planta_<id>.glb`, prévias em `art_src/validation/dawn_island/plantas/` (Cycles CPU: a GPU está fora),
  `.blend` em `art_src/blender/dawn_island/plantas/`. `tools/mapa_ilha/registrar_plantas_dawn.gd` registra na loja: categoria
  `plantas_dawn` (+ `arvores` nas 7 derrubáveis; a Anciã não), `escalavel` (carvalho, palmeira, laranjeira, salgueiro, árvore seca,
  Anciã), `frutifera` = `fruta_laranja` na laranjeira, triângulos da colisão própria. Ajustes após a 1ª prévia: Anciã mais
  maciça (tronco 4,5 m, plataformas 5–6 m), palmeira em leque com 5 cocos, sem z-fighting nas folhas, lume com base do dia +
  brilho do azulejo da noite.
- `ColetaDaDawn` usa os modelos: ao colher some só o filho "Coletavel" (amoras, trevo, cocos, ovos); trevo_4 → `moita_trevo`
  (`RegrasDaColeta.modelo`). `test_coleta_dawn` 0 falhas com os modelos reais.
- **V2 feita (04/12):** colisão de árvore escalável = tronco até o topo + laje da copa (0,5 m) com **canal 1,6 × 1,4 m** diante
  da face dos nós (+Z no Godot); sobe-se só por ali, pelos fundos a laje fecha. `test_escalar_arvore` 25/0: carvalho, palmeira,
  laranjeira e Anciã — agarra, sobe, borda sem teleporte (passo máx. 0,06 m), fica em cima, anda na copa (≥ 4 m).
- **V3 feita (04/12):** `src/historia/dawn/receitas/` — `ReceitasDaIlha` (pura: 6 receitas da §5, tudo ou nada, diz o que falta),
  `LojaDaFogueira` (a janela de loja lista as receitas) e `FogueiraDaDawn` (3 pontos: Dadan, fazenda, cais; o E da `ColetaDaDawn` a abre).
  6 pratos novos nas Provisões (barras; tônicos no fim da barra de bebida). **Quem compra é a Makino** (Partys Bar, `loja_do_bar.gd`):
  "Vender 1/Vender tudo" de todo item com "venda" no estoque — em vez de um vendedor novo no mercado (sem mexer no mapa).
  `test_receitas_dawn` 0 falhas; `test_coleta_dawn` (fogueiras no relevo, E abre a janela) 0 falhas.
  Regressão (04/12): aliados_combate, alimentos_variados, barba_negra, cavalo_e_estrada_dawn, comer_devagar, missao_do_higuma ok.
  Falham `test_mochila_e_tamanho` (aba FRUTAS) e `test_roleta` (linhas da janela do Barba Negra) — arquivos que a V3 não toca
  (inventário, `JanelaDeLoja`, loja do Barba Negra): provável falha anterior, não conferida contra o HEAD.
  Limitações: "energia cheia" do tônico do lume não entrou (só cura 100 %); tônico só se toma com alguma sede faltando (`consumir`).
- **Próximo:** V5 (trocar as 752 `floresta_*` da Dawn — medir
  CPU antes/depois), V6 (segredos). Falta: aprovação visual no jogo e playtest da escalada com mouse/câmera de verdade.
