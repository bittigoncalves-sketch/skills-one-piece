# Modelos próprios dos chefes (saindo da caixa branca)

Piloto: **Smoker** (23/12/2026). Prancha: `docs/agentes/provas/smoker_prancha.png`.
Prontos depois dele (23/12/2026): **Crocodile, Mr. 1, Bon Clay, Bellamy, Mr. 5, Mr. 9, Mr. 3, Wapol, Dorry e Brogy**; pranchas
`<id>_prancha.png` na mesma pasta. O **Richie** (leão) fechou a lista por outro caminho.
Bando do Ruivo (12 anos antes), completo: **Shanks, Benn Beckman, Lucky Roux, Yasopp, Lime Juice, Hongo, Gab, Bonk Punch, Monster e Building Snake**;
e o **Sabo criança** da cena da Dawn.

| Arquivo | Papel |
|---|---|
| `tools/blender/chefe_voxel.py` | COMUM: grupos do corpo, caixa, bastão, pelo, desenho em relevo, arma guardada, conversão e limpeza |
| `tools/blender/smoker_visual.py` | ESPECÍFICO: paleta e peças do Smoker. Copiar daqui a arma guardada |
| `tools/blender/{crocodile,mr_1,bon_clay}_visual.py` | ESPECÍFICOS mais curtos (usam `rosto`, `mao` e `curva` do comum): copiar um destes para o próximo |
| `tools/blender/elenco_comum.py` | Peças repetidas: perna com sapato, pé de sandália, cabelo curto, chapéu de palha (o mesmo do Shanks), facão nakiri, desenho na lateral do braço; saia dividida nas duas coxas com o miolo parado, olhos grandes, casaco da Marinha com 正義, cacho em espiral |
| `tools/blender/prancha_de_chefe.py` | Frente, costas, lado e poses numa imagem de até 768 px, ao lado de quem já está pronto |
| `tools/mine_piece/montar_remaster_humanoide.py` | O conversor do Arlong e do Krieg: põe a malha nos nós e nos 87 clipes do rig |
| `src/historia/east_blue/arma_guardada.gd` | Arma das costas para a mão nos clipes de arma |
| `tools/dev_tests/test_modelos_de_chefes.gd` | Prova no jogo; chefe novo = uma linha em `CHEFES` |

## Passo a passo
1. **Conferir** o visual em fonte pública (texto) e os golpes na chave do chefe em `golpes_de_chefe.gd`: `prep`/`clipe` dizem o que fica na mão.
2. **Copiar** `mr_1_visual.py` para `<chefe>_visual.py`; trocar o id em `Chefe("<id>", PALETA)`, a paleta e as peças. Cerca de 200 cm de altura.
   Grupos obrigatórios: `Quadril`, `Tronco`, `Cabeça`, 2 `Braço`, 2 `Mão` (dentro do braço), 2 `Coxa`. O script para se faltar um.
3. **Gerar:** `blender -b -P tools/blender/<chefe>_visual.py` → `mapas/modelos/pi_<id>_ref.glb`.
4. **Olhar:** `blender -b -P tools/blender/prancha_de_chefe.py -- <saida.png> 4 pi_<id>_ref@15 pi_<id>_ref@180 pi_arlong_ref@15 pi_<id>_ref@50@right_arm_front:8`.
   `FOCO=2.1,1.0` aproxima o rosto. Corrigir até ficar no nível do Arlong e do Krieg.
5. **Ligar** em `variantes_de_humanoide.gd`: `SUBSTITUTOS["mp_<id>"] = "pi_<id>_ref"` e, se for grande, `PORTES_PROPRIOS`.
6. **Importar:** `tools/dev_tests/godot_seguro.sh --import`.
7. **Provar:** linha em `CHEFES` e `testar.sh test_modelos_de_chefes test_golpes_de_chefes test_repouso_de_todos <teste do arco>`.

## Estilo e orçamento
- Sem imagem: cor por material, como no Arlong e no Krieg. O detalhe é geometria (letra, fivela, costura).
- Smoker: 9,6 mil triângulos, 72 superfícies, 1,17 MB. Malha: 0,61 MB; o resto é quase todo os clipes. Teto do teste: 1,5 MB.
- Peça grande com chanfro (44 triângulos); peça miúda com `chanfro=0` (12).

## Armadilhas
- **Frente = −Y no Blender; a mão direita é −X.** O conversor gira o corpo; a arma guardada usa a mesma conta (`PARA_O_JOGO`).
- **O tamanho no jogo não vem do arquivo.** Ficha de 1,7 a 1,9 m é escalada para 2,05 m × porte. O que passa da cabeça (chapéu, lança, cabo) entra na
  altura e encolhe o corpo: por isso o cabo do jitte fica abaixo do cabelo.
- **Ficha fora dessa faixa não é escalada** (Crocodile, 2,45: `gerar()` já sai nessa altura). **Gigante** (Dorry e Brogy, 11 m): malha na altura comum e
  o id em `ESCALA_PELA_FICHA` (`variantes_de_humanoide.gd`). O jogo escala corpo e clipes juntos, o gigante anda em vez de correr e o ritmo do passo
  acompanha a velocidade (`_ritmo_do_passo`). Cápsula, plaqueta e golpes continuam os da ficha.
- **Mr. 3 e Wapol nascem de `mp_mr_1`** (`arco_de_little_garden.gd:124`, `arco_de_drum.gd:132`): `SUBSTITUTOS` daria a eles o corpo do Mr. 1.
  Passar o corpo no último argumento de `nascer`, como o Mohji (`arco_do_buggy.gd:178`).
  Feito assim no Mr. 1 (`arco_de_alabasta.gd`); no teste, a linha dele em `CHEFES` tem um 7º valor `true`, que também confere que o Wapol não o herda.
- **Sem golpes próprios** (Yosaku, Johnny): no teste a chave é `""` e a sexta coluna são os CLIPES que tiram a arma das costas.
- **Sem um braço** (Shanks, esquerdo): manter os grupos `Braço` e `Mão` com só a manga, sem pele nem mão, e trocar o `punch_left` do arquivo por uma cópia do
  `punch_right` (`shanks_visual.py`), senão o combo básico bate com a manga. No teste, o corpo entra em `SEM_BRACO_ESQUERDO`.
- **Capa e perna:** barra até o meio da coxa e abrindo para trás; capa comprida e reta é atravessada pela coxa no passo largo.
- **Criança:** desenhar a cabeça no lugar do comum, começar o corpo em z = `PISO` e descer a raiz antes de `gerar()` (`sabo_crianca_visual.py`); tamanho em `PORTES_PROPRIOS`.
- **Bainha:** a arma guardada sai, a bainha fica: desenhá-la no tronco com a conta de `shanks_visual.py` (`ONDE + v * n`).
- **Cena que põe personagem sem `PersonagemMinePiece`** (`lugares_de_historia.gd`): usar `_personagem(id, corpo)`; o rosto é −Z.
- **Bellamy:** o modelo é `mp_bellamy_grand_line`; `mp_bellamy_new_world` segue sem corpo próprio.
- **`desenho` nas costas:** o centro em y é a FACE da roupa (17,2 no Mr. 5); em 0 a letra fica enterrada.
- **Gancho, tacos ou arma fixa na mão:** desenhar dentro do grupo `Mão` daquele lado; não é arma guardada. Golpe de clipe `*left*` é medido na mão esquerda.
- **O `testar.sh` não percebe reimportação:** se o GLB só abriu depois, o resultado guardado é o antigo; apagar a entrada do teste em `.cache_testes/`.
- **Só gerar o GLB do próximo depois de testar o atual:** o `--import` leva junto tudo o que estiver em `mapas/modelos/`.
- **`run_net_coop_*.sh` já entra na fila sozinho:** chamá-lo dentro de outro `flock` trava a fila para todos.
- **Quadrúpede (Richie):** `tools/blender/richie_visual.py` usa só as caixas do comum. Nós próprios (coxa, canela e pata nas quatro pernas, mandíbula,
  cauda) e clipes calculados no script, com os nomes que os golpes pedem; `quadro()` põe a sola mais baixa no chão. Prova: `test_modelo_do_richie`.
  A importação tira o `_loop` do nome do clipe: no jogo, achar por `_achar_clipe`.
- **Personagem que aparece em bando** (macaco saqueador) ou com altura própria na ficha: terminar com `multidao_voxel.concluir()`. Junta as cores no vértice
  (de ~55 para 13 superfícies), põe a altura da ficha na raiz do arquivo e aceita cauda animada. Na prancha, a 4ª parte do item substitui essa escala (1,5 m = `0.612`).
  Mais de um desenho por personagem: `VARIACOES` em `variantes_de_humanoide.gd`; a semente escolhe.
- **Não juntar o pé com a perna numa malha só:** a dobradiça sai da caixa da peça que cruza o meio do membro e o joelho iria para a ponta do pé.
- **Não animar a arma por trilha do GLB:** as juntas mudam o `itemMainHand` de pai em jogo e o caminho da trilha se perde.
- **Arma guardada:** desenhar com a empunhadura na origem e a ponta para a frente. Clipes que a põem na mão: `NA_MAO` em `arma_guardada.gd`.
- **Faces no mesmo plano** (pé e cano da bota) viram mancha: cobrir com uma peça ou recuar 1 cm.
- **O joelho e o cotovelo são cortados no meio do membro** pelo jogo: não pôr fivela ou punho exatamente nessa altura.
- **Aparência dos `pi_*` prontos é protegida:** o script só grava o arquivo do próprio id.
