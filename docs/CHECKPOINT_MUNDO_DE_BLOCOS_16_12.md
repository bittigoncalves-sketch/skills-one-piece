# Checkpoint — árvores em blocos, ilhas fundas, bancada e crafts (16/12/2026)

Pedido do dono (16/12/2026): árvores viram blocos (cortar, destruir, coletar madeira; base cortada = cai; assentadas em cima do bloco onde estão);
ilhas mais fundas até uma camada de pedra (textura baixa e otimizada); **bancada de trabalho**; crafts (madeira: gravetos, fogueira, cabana, baú,
bote pequeno · pedra: fornalha · ferro aquecido na fornalha: armadura básica de ferro); NPC da vila que vende picareta, martelo, machado e espada de
ferro; excluir itens de pedra e madeira (ferramentas e espadas).

## Respostas do dono (16/12/2026)
- **Nenhuma ferramenta de pedra/madeira** — o machado de pedra saiu dos crafts (contradição do pedido resolvida). Ferramentas: só as de ferro do NPC.
- **Bancada:** uma MESA RETANGULAR que se coloca no chão quando selecionada no inventário; a prévia fica VERDE se pode ser colocada (sem colisão) e
  VERMELHA se não pode (não coloca). A interface ao usá-la (lista de receitas × grade) não foi dita: adotei **lista de receitas** (decisão minha, revisável).
- **Ferro:** minério na camada de pedra, minerado e fundido na fornalha com lenha.

## Feito e testado
| Item | Onde | Prova |
|---|---|---|
| Ilhas fundas | `RelevoEmBlocos.FUNDO_MINIMO` −1,76 → **−14 m** (= divisa de seção, 14,08 m); `VERSAO` 8 invalida o cache | `test_gerador_de_relevo` |
| Pedra de baixa resolução (8×8 → 16×16, 3 tons) e minério de ferro próprio | `TexturasDeBloco._pedra_propria` | imagem gerada conferida |
| Veios de minério de ferro | `GeradorDeRelevo._com_minerio` (≥ 7 blocos abaixo do topo, veios 2×2×2, 5,5 %, 70 % de preenchimento) | `test_gerador_de_relevo` (raro, fundo, `gerar` = `valor_em`) |
| Caminho rápido do mesher (seção maciça cercada = malha vazia) e trocas vazias fora do orçamento | `GradeVoxel._macica_e_cercada`, `processar` | `test_grade_voxel`, `test_gerador_de_relevo` |
| Árvores em blocos (3 formas: carvalho, pinheiro, palmeira) | `src/voxel/arvores_em_blocos.gd` (função por semente, sem guardar blocos) + `GeradorDeRelevo.definir_arvores` | `test_gerador_de_relevo` §7 |
| Sementes do mapa real | `RelevoDasIlhas._sementes_das_arvores` (3 281 árvores no mapa) | log `RELEVO_EM_BLOCOS … árvores viraram blocos` |
| Modelo antigo escondido (e sem colisão) dentro do anel de 96 m; volta fora dele como representação distante | `src/voxel/modelos_de_arvore_no_anel.gd`, meta lida pelo `LodDasIlhas` | — (falta ver no jogo) |
| Cortar tronco derruba o que está acima (toras + gravetos na mochila, imagem tombando) | `src/voxel/regras_de_arvore.gd`, gancho em `CliqueDeBlocos.quebrar` | `test_arvore_em_blocos` 11/0 |

## Medição (honesta)
`medir_voxel_ilha_real.gd` (carga de 17×17 seções, headless): antes 2,2 s; depois 7,7–8,2 s. Causa: a caixa de teste passa a incluir ~600 seções
profundas maciças (antes vazias). Caminho rápido + trocas vazias fora do orçamento ajudaram pouco (~20 %); o resto é CPU de gerar 7 seções por tarefa.
**Gatilho:** hitch ao andar pela ilha → gerar a seção maciça por atalho (sem as 6 vizinhas) ou não carregar seções profundas até alguém cavar.

## Feito depois (mesma sessão, 16/12/2026)
| Item | Onde | Prova |
|---|---|---|
| Itens de ofício (bancada, fogueira, fornalha, baú, cabana, bote, martelo de ferro), ícones desenhados em código | `src/inventario/itens_de_oficio.gd`, delegação em `RegrasDeItens` | `test_receitas_de_oficio` 66/0 |
| 11 receitas (madeira: gravetos, fogueira, baú, cabana, bote · pedra: fornalha · ferro: 4 peças de armadura · fornalha: lingote) | `src/inventario/receitas_de_oficio.gd` | idem |
| Minério de ferro dropa minério BRUTO; fornalha funde com lenha (tora); armadura exige lingote | `CliqueDeBlocos.quebrar`, `ReceitasDeOficio` | idem |
| Colocar bancada/fogueira/fornalha/baú com prévia VERDE/VERMELHA (sem bloco, com apoio, sem corpo); recolher com clique esquerdo | `src/voxel/colocador_de_objetos.gd`, `objeto_colocado.gd`, gancho em `CliqueDeBlocos` | `test_colocador_de_objetos` 18/0 |
| Cabana de blocos 5×5×4 (cantos de tronco, janelas, porta de frente para o jogador), prévia igual | `src/voxel/cabana_de_blocos.gd` | idem |
| Bote pequeno = barco pequeno do jogo (`mpe_ship_pirate_mini_1`): usar o item o atraca no cais | `CliqueDeBlocos._usar_bote` | sem porto: avisa e não gasta (testado); com porto: NÃO testado |
| Janelas de bancada, fornalha e baú (lista na `JanelaDeLoja`) | `loja_de_estacao.gd`, `loja_do_bau.gd`, `HistoriaHud.abrir_estacao` | `test_receitas_de_oficio` |
| Mestre ferreiro na vila (168,2; 34,4) vende picareta 60, machado 60, martelo 90, espada 100 | `loja_do_mestre_ferreiro.gd`, ficha em `npc_da_ilha.gd`, catálogo + `baseplate.json`, `npc_mestre_ferreiro.glb` (cópia do armeiro) | `medir_arvores_reais`: nasce NPC com a loja certa |
| Ferramentas de ferro aceleram ÷6 (picareta: pedra/minério; machado: madeira; martelo: laje/escada/porta/tijolo/vidro); sem ferramenta a pedra é 3,3× mais lenta (`aplicar_ferramenta` ligado); espada de ferro ×2 de dano | `ItensDeBloco.tempo_com_item` | idem |
| Itens de madeira/pedra (ferramentas e espadas) NÃO existem: `inserir` descarta, save antigo é limpo, receita 2×2 ignora | `RegrasDeItens.e_excluido`, `InventarioMinecraft`, `ReceitasMinecraft.achar` | idem |

## Medido no mapa real (`medir_arvores_reais.gd`)
29 grades, 3 281 árvores viraram blocos; 18 modelos antigos escondidos no anel de 96 m; a árvore mais próxima do jogador (67 m) tem tronco de 4 blocos com a base em cima do bloco do chão.

## Limites declarados (com gatilho)
- **Objetos e cabana não persistem** entre sessões (a grade ainda não salva edições). GATILHO: quando a grade gravar blocos, gravar `ObjetoColocado.para_dicionario()` junto.
- **Corte de árvore só vale no anel de 96 m** (a representação distante volta ao ficar longe). GATILHO: lista de sementes cortadas, se o dono notar a árvore voltando.
- **Fornalha instantânea** (sem tempo de fundição). GATILHO: se o dono pedir.
- **Mestre ferreiro usa a malha do armeiro** (cor da ficha diferente). GATILHO: arte própria pelo Codex.
- **Preços e quantidades de receita são iniciais** (ajustar no playtest).
- **Visual de tudo isto NÃO foi visto em tela** (só headless): prévia verde/vermelha, queda da árvore, janelas, cabana, pedra/minério.
- `test_central_de_janelas` segue com 2 falhas de largura da página PETS (já existiam, vêm do `MenuDeComportamento`).
- Carga da caixa de teste da ilha subiu de ~2,2 s para ~8 s com a ilha funda (gatilho acima).
