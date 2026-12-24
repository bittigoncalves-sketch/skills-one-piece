# Modelos próprios dos chefes: Smoker, Crocodile, Mr. 1 e Bon Clay (23/12/2026)

Saíram da caixa branca. Método: `docs/MODELOS_DE_CHEFES.md`. Pranchas: `docs/agentes/provas/{smoker,crocodile,mr_1,bon_clay}_prancha.png`.

| Chefe | Corpo | Triângulos | Altura no jogo | Como entra |
|---|---|---|---|---|
| Smoker | `pi_smoker_ref` | 9564 | 2,46 m | `SUBSTITUTOS` |
| Crocodile | `pi_crocodile_ref` | 6344 | 2,45 m | `SUBSTITUTOS` |
| Mr. 1 | `pi_mr_1_ref` | 6200 | 2,26 m | corpo pedido em `arco_de_alabasta.gd` (Mr. 3 e Wapol nascem do mesmo `mp_mr_1`) |
| Bon Clay | `pi_bon_clay_ref` | 12504 | 2,30 m | `SUBSTITUTOS` |

Arquivos: `tools/blender/{chefe_voxel,crocodile_visual,mr_1_visual,bon_clay_visual}.py`, `variantes_de_humanoide.gd`, `arco_de_alabasta.gd`,
`golpes_de_chefe.gd` (só o clipe do Atomic Spurt) e os testes `test_modelos_de_chefes`, `test_articulacoes`, `test_alabasta_arco`.

## Pose do Mr. 1: era o clipe, não a malha
No `speed_attack_sword` (quadros 1 e 4, dois ângulos), o Arlong mostra o mesmo defeito: tronco caído para a frente e quadril na altura do ombro.
O casaco comprido do Mr. 1 só o deixava mais visível. O Atomic Spurt passou a usar `kick_right` (a lâmina do pé corta à frente); dano, aviso e área iguais.
O clipe continua em uso por Cabaji, Kuro (2 golpes), Hatchan e o chefe do cemitério de Thriller Bark (2); não mexi neles.

## Testes (`tools/dev_tests/testar.sh <nome>`)
| Teste | Resultado |
|---|---|
| `test_modelos_de_chefes` | 101/101, os quatro chefes |
| `test_golpes_de_chefes` | saída 0 |
| `test_articulacoes` | 3945 verificações, 0 falhas |
| `test_alabasta_arco` | saída 0; Mr. 2, Mr. 1 e Crocodile nascem com o corpo próprio |
| `test_loguetown_arco` (Smoker) | saída 0, antes do último retoque da malha dele; não repetido |

`test_modelos_de_chefes` agora mede a mão esquerda nos golpes de clipe `*left*` (o gancho do Crocodile percorre 1,77 m).

## Fontes
Texto de daddyjim.com (páginas Crocodile, Daz-Bonez e Bentham), uma fonte só por chefe. Sem fonte lida, interpretação nossa: casaco de pele, lenço e charuto
do Crocodile; cabelo, sapatilha e cauda de penas do Bon Clay; o formato das lâminas do Mr. 1.

## Não verificado
- Aparência no jogo com luz real e em movimento: falta playtest e a aprovação do dono.
- `test_repouso_de_todos` e `test_reacao_de_golpe` com Crocodile, Mr. 1 e Bon Clay; co-op com esses corpos; custo por quadro.
- Mr. 1 recrutado ou carregado de um save (o corpo dele vem do arco, não de `SUBSTITUTOS`).

# Segunda leva: Bellamy, Mr. 5 e Mr. 9 (23/12/2026)

| Chefe | Corpo | Triângulos | Altura visível | Arco |
|---|---|---|---|---|
| Bellamy | `pi_bellamy_ref` | 9760 | 2,30 m | `test_jaya_arco` saída 0 |
| Mr. 5 | `pi_mr_5_ref` | 8592 | 2,02 m | `test_whiskey_peak_arco` saída 0 |
| Mr. 9 | `pi_mr_9_ref` | 11340 | 2,05 m | `test_cabo_gemeo_arco` saída 0 |

Os três entram por `SUBSTITUTOS`. `test_modelos_de_chefes` 171/171 (sete chefes); `test_articulacoes` 4811 verificações, 0 falhas; `test_golpes_de_chefes` saída 0.

- Golpe de perna agora é medido pelo pé (mesmo limite, 0,25 m): o Kick Bomb do Mr. 5 reprovava com 0,23 m de mão e tem 1,15 m de pé.
- O Mr. 9 foi importado enquanto eu movia o arquivo e ficou sem abrir; reimportado, e os testes que tinham rodado sem ele foram refeitos.
- Fonte: daddyjim.com (Bellamy, Gem, Mr-9), uma por chefe. Interpretação nossa: canelas em mola sempre à vista e cor do casaco do Bellamy; calça e
  bombinhas do Mr. 5; calça e camisa do Mr. 9.
- Não verificado: playtest, co-op, custo por quadro, `test_repouso_de_todos` e `test_reacao_de_golpe` com os três. `mp_bellamy_new_world` segue sem corpo.

# Terceira leva: Mr. 3, Wapol, Dorry e Brogy (23/12/2026)

| Chefe | Corpo | Triângulos | Altura visível | Como entra | Arco |
|---|---|---|---|---|---|
| Mr. 3 | `pi_mr_3_ref` | 6604 | 2,30 m (com o coque) | corpo pedido em `arco_de_little_garden.gd` | `test_little_garden_arco` saída 0 |
| Wapol | `pi_wapol_ref` | 8288 | 2,26 m | corpo pedido em `arco_de_drum.gd` | `test_drum_arco` saída 0 |
| Dorry | `pi_dorry_ref` | 8440 | 11,02 m | `SUBSTITUTOS` + `ESCALA_PELA_FICHA` | `test_little_garden_arco` saída 0 |
| Brogy | `pi_brogy_ref` | 8272 | 11,02 m | `SUBSTITUTOS` + `ESCALA_PELA_FICHA` | `test_little_garden_arco` saída 0 |

`test_modelos_de_chefes` 297/297 (onze chefes); `test_golpes_de_chefes` saída 0; `test_articulacoes` 6068 verificações, 0 falhas.

Gigantes, medido no jogo (`test_modelos_de_chefes`, headless):
- Parado, o pé fica a 2 cm do chão; andando, a sola entra até 15 cm (1,4 % da altura, a mesma proporção dos outros corpos).
- Depois de todos os golpes e do dano: Dorry 10,88 m e Brogy 11,11 m, contra 11,02 m antes. O corpo não encolhe.
- Passo: o pé de apoio recua a 4,0 m/s e o corpo anda a 4,5 m/s (ritmo 0,33). Sobra um escorregão de 11 %.
- Cápsula 11 × 3,6 m e plaqueta a 11,45 m, os valores da ficha. Tabela de golpes (área, alcance, dano) não alterada.
- Mudança de comportamento: o gigante anda em vez de tocar o clipe de corrida; a velocidade dele é a mesma.

Fonte: daddyjim.com (Galdino, Wapol, Dorry, Brogy), uma por chefe. Interpretação nossa: cores, casaca, calça, bigode e cera do Mr. 3; coroa, dentes e
cores do Wapol. Não verificado: playtest, co-op, custo por quadro, `test_repouso_de_todos` e `test_reacao_de_golpe` com os quatro.

# Richie, o último (23/12/2026)

`pi_richie_ref`: quadrúpede próprio, 6308 triângulos, 0,51 MB, 2,00 m, 12 clipes; pelo dourado e juba rosa (mangá, daddyjim.com). Entra por `SUBSTITUTOS`.
- `test_modelo_do_richie` 16/16: patas no chão, quatro joelhos dobram, corrida casada com 4,5 m/s (pata a 4,8), Patada, Mordida e Bote movem pata,
  mandíbula e corpo, piscada nas 18 malhas, morto deitado.
- `test_golpes_de_chefes`, `test_orange_town_arco` e `test_desafio_buggy_no_mapa`: saída 0.
- O clipe de andar serve a duas velocidades do jogo (1,8 e 3,6 m/s) e foi feito para o meio (2,6): em cada uma a pata escorrega um pouco.
- `test_expressoes_do_buggy` falha no atlas do Buggy, antes de chegar ao Richie.
- O Richie também aparece no acampamento do Buggy e na raid por `mp_richie`. Não verificado: a pose deitada no acampamento, playtest, co-op, custo.

# Bando do Ruivo e Sabo criança: os cinco primeiros (23/12/2026)

| Personagem | Corpo | Triângulos | Altura no jogo | Como entra |
|---|---|---|---|---|
| Shanks | `pi_shanks_ref` | 6720 | 2,17 m (com o chapéu) | `SUBSTITUTOS` (cena da Dawn e raid) |
| Benn Beckman | `pi_benn_beckman_ref` | 6576 | 2,26 m | `SUBSTITUTOS` |
| Lucky Roux | `pi_lucky_roux_ref` | 8640 | 2,40 m (ficha) | `SUBSTITUTOS` |
| Yasopp | `pi_yasopp_ref` | 10496 | 2,05 m | `SUBSTITUTOS` |
| Sabo, 10 anos | `pi_sabo_crianca_ref` | 6692 | 1,46 m (com a cartola) | pedido pela cena do barco |

Geração: `blender -b -P tools/blender/<id>_visual.py`; pranchas `docs/agentes/provas/<id>_prancha.png`.

- As fichas do bando são "12 Years Before": o mesmo Shanks (sem o braço esquerdo, chapéu de palha) serve à cena e à raid.
- Arma guardada que vai para a mão nos clipes de arma: sabre do Shanks (a bainha fica) e fuzis do Beckman e do Yasopp. Os golpes próprios
  do bando entraram depois em `golpes_de_chefe.gd` (outro agente) e usam esses clipes.
- `mp_sabo` é a ficha do Sabo ADULTO (Novo Mundo) e continua sem corpo; saiu do censo só porque a cena deixou de citá-la.
- `lugares_de_historia.gd` não passava pela troca de corpo: ganhou `_personagem(id, corpo)`. Também corrigido ali, porque a caixa branca escondia:
  o bando ficava de costas para a roda; o Sabo flutuava 0,74 m acima do piso do barco. O barco da cena foi a 0,6 do tamanho (tinha 9 m e a borda
  tapava o menino) e a câmera da fala chegou mais perto.

Testes (`tools/dev_tests/testar.sh`): `test_modelos_de_chefes` 571/571 (inclui os macacos e a menina do sorvete, de outro agente); `test_cena_do_ruivo`
(novo), `test_barco_sabo` (ampliado), `test_dawn_blocos_2_3` e `test_golpes_de_chefes` saída 0. O pé do Lucky Roux entrou 6 cm no chão numa rodada e
reprovou; sapato encurtado, agora 3 cm. `test_sem_caixa_branca` ainda falha com 7: Lime Juice, Hongo, Gab, Bonk Punch, Monster, Building Snake e
`mp_macaco_rei` (fora desta tarefa).

Fonte: daddyjim.com (Shanks, Benn_Beckman, Lucky_Roux, Yasopp, Sabo), uma por personagem. Interpretação nossa:
- Shanks: a página confirma o chapéu naquela época, não a roupa; camisa, capa e calça são as descritas para hoje. Cores da faixa, da calça e do sabre.
  Braço: decisão do dono, seção seguinte.
- Beckman: roupa atual usada 12 anos antes, sem cicatriz nem capa; cor da faixa. Lucky Roux: sem o casaco amarelo, cor do cabelo, pistola na faixa.
- Yasopp: cabelo loiro em ondas (a página não data a mudança), cores da capa e da faixa. Sabo: camisa, botas, cor do lenço, qual dente falta.

Não verificado: aparência no Godot (só Blender e medidas headless), a cena do bar vista de fato, playtest, raid completa, co-op, custo por quadro.
## Shanks sem o braço esquerdo e o resto do bando (23/12/2026)

Decisão do dono: Shanks sem um braço. É o ESQUERDO: "he lost his left arm below the shoulder. A Sea King bit it off while he shielded Luffy from it"
(daddyjim.com/one-piece/character/Shanks). Manga curta vazia com nó, nós do rig mantidos, sabre no quadril esquerdo sacado com a direita. O `punch_left` do arquivo
dele é uma cópia do soco direito, para o combo básico não bater com a manga. A capa subiu até o meio da coxa e abre para trás: não há mais coxa atravessada nas
poses da prancha (os outros clipes não foram medidos).

| Personagem | Corpo | Triângulos | Porte | Arma guardada |
|---|---|---|---|---|
| Lime Juice | `pi_lime_juice_ref` | 6220 | 1,06 | bastão |
| Hongo | `pi_hongo_ref` | 5896 | 1,02 | sabre |
| Gab | `pi_gab_ref` | 8556 | 1,2 | não |
| Bonk Punch | `pi_bonk_punch_ref` | 6128 | 1,22 | não (pistola fixa na faixa) |
| Monster | `pi_monster_ref` | 5752 | 1,6 m, a altura da ficha | não |
| Building Snake | `pi_building_snake_ref` | 7508 | 1,09 | uma das duas lâminas; a outra fica na cintura |

Porte = tamanho sobre a altura comum de 2,05 m. Pranchas `docs/agentes/provas/<id>_prancha.png`. Fonte: daddyjim.com, uma página por personagem; o que é
interpretação nossa está no começo de cada `tools/blender/<id>_visual.py`. Principais: a página do Gab não diz nada de 12 anos antes; o casaco branco e a faixa
azul do Building Snake são descritos para hoje; o colete do Monster é nosso. O Monster nasce como personagem à parte, não nos ombros do Bonk Punch.

No teste, as linhas do bando passaram a cobrar os golpes próprios, e `sword_to_left` passou a ser medido na mão direita, a da arma (antes media a esquerda).

| Teste | Resultado |
|---|---|
| `test_modelos_de_chefes` | 1036/1045: o bando inteiro passa. As 9 falhas são as linhas de Mihawk (2), Law (3), Ace, Franky, Brook e Fullbody, que ainda têm chave `""` e já ganharam golpes em `golpes_de_chefe.gd`; cabe a quem fez esses corpos pôr a chave e os golpes de arma |
| `test_sem_caixa_branca` | TUDO OK, nenhuma caixa branca no censo |
| `test_golpes_de_chefes`, `test_cena_do_ruivo` | saída 0 |

Não verificado: aparência no Godot, playtest, raid completa, co-op, custo por quadro, a queda (morte) do Shanks vista.

# Macaco saqueador e a menina do sorvete (23/12/2026)

| Personagem | Corpo | Triângulos no jogo | Superfícies no jogo | Altura | Prancha |
|---|---|---|---|---|---|
| Macaco saqueador (16 na ilha) | `pi_macaco_saqueador{,_b,_c}_ref` | 2752 a 2868 | 17 | 1,50 m (ficha) | `provas/macaco_saqueador_prancha.png` |
| Menina do sorvete (Yu) | `pi_girl_icecream_ref` | 3064 no arquivo | 11 no arquivo | 1,20 m (ficha) | `provas/girl_icecream_prancha.png` |

- **Macaco:** três desenhos com as cores da ilha: chifres de osso e pano vermelho, lenço azul, cocar verde. Saco de bananas nas costas, cauda em duas partes que
  balança 29° andando. A semente vem da peça do mapa: 6, 5 e 5 de cada. Entra por `SUBSTITUTOS` + `VARIACOES` (`variantes_de_humanoide.gd`).
- **`uniformes_faccoes.gd` não toca no corpo novo:** recebe o id do corpo (`pi_macaco_*`), que não está em `PELES`. Sem pelagem nem segunda cauda, e a piscada
  vermelha cobre todas as malhas. As entradas `mp_macaco_*` de lá ficaram sem uso.
- **Macaco-rei: pulado, não nasce.** Zero peças no `baseplate.json`, nenhum código o cria. O censo ainda o acusa só porque `uniformes_faccoes.gd` cita o nome;
  tirar as entradas dos macacos de lá resolve (não mexi).
- **Yu:** loira, rabo de cavalo, prendedores azuis, camisa bege listrada com faixas laranja (texto de daddyjim.com, uma fonte só). Interpretação nossa:
  jardineira, meias, sapatos, sabores. O sorvete fica na mão direita e bate junto. Nasce na raid e na peça `eb_personagem_loguetown_3`. Continua sem golpes próprios.
- **Comum novo:** `tools/blender/multidao_voxel.py` (cor no vértice, cauda, altura própria); explicado em `docs/MODELOS_DE_CHEFES.md`.
- **Corrigido antes de fechar:** com a perna numa malha só, o joelho dobrava na ponta do pé (a sola da Yu entrava 6 cm no chão). O teste agora confere o lugar do joelho.

| Teste | Resultado |
|---|---|
| `test_modelos_de_chefes` | 571/571 |
| `test_floresta_macacos` | saída 0. Antes falhava em "a pele de macaco está aplicada no corpo (textura própria)". Essa linha pedia a textura do modelo retirado; troquei por corpo próprio, cauda e sem caixa branca nos 16, e os três desenhos presentes |
| `test_macaco_salta`, `test_ilha_macacos_v2`, `test_marcadores_de_objetivo`, `test_raid_mine_piece` | saída 0 |
| `test_loguetown_arco` | saída 0 |
| `test_sem_caixa_branca` | falha por 7: Macaco-rei (acima) e seis do bando do Ruivo |
| `test_uniformes_faccoes` | falha (saída 125) nas roupas de `mp_marine` e `mp_pirate*`; não cita macaco nem Yu. Não rodei sem a minha mudança |

Não verificado: aparência no jogo com luz real, leitura a 20 m, FPS com os 16, co-op.

# Quatro do mapa e primeiro lote de raros (23/12/2026)

Pranchas: `provas/quatro_do_mapa_prancha.png` e `provas/raros_lote_1_prancha.png` (nesta, a primeira linha está no tamanho do jogo).

| Personagem | Corpo | Triângulos | Altura no jogo | Arma guardada |
|---|---|---|---|---|
| Luffy (East Blue) | `pi_luffy_east_blue_ref` | 4548 | 2,05 m com o chapéu | não |
| Yosaku | `pi_yosaku_ref` | 4072 | 2,13 m | facão nakiri |
| Johnny (`mp_jonny`) | `pi_johnny_ref` | 3736 | 2,13 m | facão nakiri |
| Fullbody | `pi_fullbody_ref` | 3680 | 2,11 m | não (soqueira na mão) |
| Mihawk (2 versões) | `pi_mihawk_ref` | 4876 | 2,38 m com o chapéu | Yoru |
| Trafalgar Law (3 versões) | `pi_trafalgar_law_ref` | 5176 | 2,19 m com o gorro | Kikoku |
| Ace | `pi_ace_ref` | 6588 | 2,17 m com o chapéu | não |
| Franky | `pi_franky_ref` | 5552 | 2,50 m | não |
| Brook | `pi_brook_ref` | 4380 | 2,66 m (ficha) | espada da bengala |

- **Luffy:** não havia corpo dele no projeto (só texturas do mod retirado e roupa de customização), então o rosto é novo. O chapéu é o mesmo desenho do Shanks.
- **Yosaku e Johnny:** mesmo facão, mesma altura e tatuagens que juntas escrevem 海賊 (Johnny 海 na esquerda, Yosaku 賊 na direita).
- **Law:** as três versões usam a roupa de antes dos dois anos (moletom amarelo), inclusive a de Wano.
- **Fonte:** daddyjim.com, uma página por personagem. O que é interpretação nossa está no começo de cada `tools/blender/<nome>_visual.py`.
- **Armas:** saem das costas nos clipes de espada, mas nenhum destes tem golpe próprio; no combate básico eles lutam de mãos vazias.
- **Censo:** `test_sem_caixa_branca` agora lê também as 127 peças `mp_*` de `mapas/historia/baseplate.json` e falha se não achar nenhuma.

| Teste | Resultado |
|---|---|
| `test_modelos_de_chefes` | 947/947 |
| `test_floresta_macacos`, `test_ilha_macacos_v2`, `test_articulacoes` | saída 0 |
| `test_sem_caixa_branca` | falha por 4, todos do bando do Ruivo: Monster, Gab, Building Snake e Bonk Punch |
| `test_east_blue_personagens` | falha em "o aliado Luffy não sofre nem revida o golpe do jogador, como no mod (vida 220 → 218)". É regra de dano, não de corpo; não rodei sem a minha mudança e não mexi no teste |

Não verificado: aparência no jogo com luz real, co-op, custo por quadro, `test_repouso_de_todos`.

# Raros soltos no mapa: lotes A, B e C (23/12/2026)

Os 23 nasciam em caixa branca (censo do `spawn_natural.json` antes da mudança). Pranchas: `provas/raros_lote_a_prancha.png`, `raros_lote_b_prancha.png`, `raros_lote_c_prancha.png` (frente, costas, lado, andando, golpe; todos na altura da malha, não na do jogo).

| Lote | Personagem | Corpo | Altura no jogo | Arma guardada |
|---|---|---|---|---|
| A | Foxy | `pi_foxy_ref` | 2,05 m | não |
| A | Perona | `pi_perona_ref` | 2,13 m | não |
| A | Jinbe | `pi_jinbe_ref` | 2,20 m (ficha) | não |
| A | Miss Goldenweek | `pi_ms_goldenweek_ref` | 1,64 m | não |
| A | Miss Valentine | `pi_ms_valentine_ref` | 2,05 m | sombrinha |
| A | Mr. 13 | `pi_mr_13_ref` | 1,40 m (ficha) | não |
| A | Killer | `pi_killer_ref` | 2,30 m | não (foices nos punhos) |
| A | Urouge | `pi_urouge_san_ref` | 4,00 m (ficha) | lápis-maça |
| B | Kalgara | `pi_kalgara_ref` | 2,46 m | lança |
| B | Noland | `pi_mont_blanc_noland_ref` | 2,46 m | espada |
| B | Sentomaru | `pi_sentomaru_ref` | 2,30 m (ficha) | machado |
| B | Vergo | `pi_vergo_ref` | 2,46 m | bambu |
| B | Pacifista | `pi_pacifista_ref` | 6,90 m (ficha) | não |
| B | Kumacy | `pi_kumacy_ref` | 3,00 m (ficha) | não |
| B | Charlos | `pi_charlos_ref` | 2,05 m | não |
| C | Aokiji (almirante) | `pi_aokiji_ref` | 2,56 m | não |
| C | Kuzan (Barba Negra) | `pi_kuzan_ref` | 2,56 m | não |
| C | Boa Hancock | `pi_boa_hancock_ref` | 2,21 m | não |
| C | Garp | `pi_monkey_d_garp_ref` | 2,56 m | não |
| C | Coby capitão | `pi_coby_2_ref` | 2,11 m | não |
| C | Sabo adulto (2 fichas) | `pi_sabo_ref` | 2,26 m | cano de ferro |
| C | Yamato | `pi_yamato_ref` | 2,50 m | kanabo |
| C | Tashigi, 2 anos depois | `pi_tashigi_2_years_ref` | 2,05 m | Shigure |

- **Aokiji e Kuzan são dois corpos:** as fichas são de épocas diferentes (almirante; bando do Barba Negra) e a fonte descreve roupas diferentes.
- **Sabo criança da Dawn não mudou:** é pedido pelo nome do corpo; `mp_sabo` agora dá o adulto.
- **Fonte:** daddyjim.com, uma página por personagem, citada no começo de cada script junto com o que é interpretação nossa. **Charlos** é exceção: nenhuma fonte de texto aberta descrevia o visual, então é de memória da obra e precisa do olho do dono.
- **Roupa discreta por decisão:** Hancock, Yamato, Perona e Tashigi foram cobertas mais do que na obra.
- **Jinbe não aparece solto:** a regra dele no mapa é `red_line`, que nenhuma ilha tem. O corpo serve se ele for chamado por outro caminho.
- **Golpes:** nenhum dos 23 tem chave em `golpes_de_chefe.gd`; lutam no combate básico. (Superado no mesmo dia: ver a rodada 6 de `especialista-chefes.md`.)
- **Censo:** `test_sem_caixa_branca` lê o `spawn_natural.json`. Quem ainda falta está em `AINDA_FALTAM` (10 pessoas e 7 bichos); o teste falha se surgir outro branco e também se alguém da lista já tiver corpo.
- **Corrigido antes de fechar:** o 正義 flutuava atrás do casaco; o miolo da saia da Hancock aparecia como placa ao andar; costas dos casacos de Foxy e Jinbe atravessadas pelo tronco.

Testes com os 23 registrados e importados:

| Teste | Resultado |
|---|---|
| `test_modelos_de_chefes` | 1697/1697 (só com o lote A: 1281/1281). É ele que confere junta, altura, pés, clipes e arma de cada corpo novo |
| `test_sem_caixa_branca` | saída 0 |
| `test_articulacoes` | 6068 verificações, 0 falhas; mesmo número antes e depois dos lotes B e C, então não conta como prova dos corpos novos |
| `test_compila` | falha só nos 11 scripts antigos (`aposentados/`, `tools/anim_editor/`, `RenderSkyProcedure`) |

Não verificado: aparência no jogo com luz real, co-op, custo por quadro.

# Raros soltos no mapa: lotes D e E (23/12/2026)

Com estes 17, `AINDA_FALTAM` em `test_sem_caixa_branca.gd` ficou vazia. Pranchas: `provas/raros_lote_d_prancha.png` e `raros_lote_e_prancha.png` (na E, cada bicho está em escala própria).

| Lote D | Corpo | Altura no jogo | Arma guardada |
|---|---|---|---|
| Big Mom (Wano) | `pi_charlotte_linlin_wano_country_ref` | 6,90 m (ficha) | não |
| Chinjao | `pi_chinjao_ref` | 4,00 m (ficha) | não |
| Elizabello II | `pi_elizabello_ii_ref` | 3,50 m (ficha) | não |
| Gunko | `pi_gunko_ref` | 2,05 m | não |
| Kyros | `pi_kyros_ref` | 2,70 m (ficha) | espada |
| Queen | `pi_queen_ref` | 4,50 m (ficha) | não |
| Ryokugyu | `pi_ryokugyu_ref` | 3,00 m (ficha) | não |
| Shamrock | `pi_shamrock_ref` | 2,17 m | sabre |
| Shanks, Cavaleiros Sagrados | `pi_shanks_knightsof_god_ref` | 2,05 m | Gryphon |
| Z | `pi_zephyr_ref` | 2,85 m (ficha) | não (braço mecânico) |

- **Shanks com os dois braços:** esta versão é o flashback do cap. 1167, cerca de 15 anos atrás, antes de ele perder o braço salvando o Luffy. As fontes dão a data e a faixa no olho esquerdo; nenhuma descreve os braços, então é dedução pela data. A farda segue a do Shamrock por interpretação nossa. Está escrito no script.
- **Kyros e Elizabello II:** achamos em texto só porte e papel (anibase.net); rosto e roupa são de memória e precisam do olho do dono.

| Lote E | Corpo | Altura | Juntas que dobram | De memória |
|---|---|---|---|---|
| Bananawani | `pi_bananawani_ref` | 2,0 m | 4 patas | cores |
| Komachiyo | `pi_komachiyo_ref` | 3,0 m | 4 patas | cores |
| Urso alpinista | `pi_hiking_bear_ref` | 3,0 m | joelhos e cotovelos | chapéu, mochila, cajado |
| Super Penguin | `pi_super_penguin_ref` | 3,0 m | joelhos e asas | o desenho inteiro |
| Dugongo do kung-fu | `pi_kungfu_jugon_ref` | 0,6 m | cotovelos | casco, faixa, cinto |
| Peixe lutador | `pi_fighting_fish_ref` | 2,0 m | nadadeiras (e cauda por osso) | proporções |
| Baleia da ilha | `pi_island_whale_ref` | 6,0 m | nadadeiras (e cauda por osso) | proporções |

- **Caminho do corpo:** o `PersonagemMinePiece` não exige esqueleto humano; ele procura o clipe pelo nome. Cada bicho tem esqueleto próprio e os oito clipes que o combate pede (mordida, patada ou soco, rabada ou chute). Um script só, `tools/blender/bichos_raros.py`, sobre o molde de `animais_dawn.py`, sem alterá-lo.
- **Reaproveitar não deu:** `dawn_animal_urso`, `dawn_animal_crocodilo` e `bear.glb` têm esqueleto, mas não os clipes de golpe nem o visual da obra; `penguin.glb` e `cg_laboon.glb` não têm esqueleto.

Onde nascem sozinhos (lido das regras do spawn por `test_bichos_soltos`, sem simular o sorteio):

| Quem | Onde |
|---|---|
| Komachiyo | chance cheia nas ilhas sem elenco próprio: Dawn (`ilha_vila_comercio`), `ilha_east_blue`, Shells Town (`ilha_marinha_153`), acampamentos pirata e bandido, Shimotsuki, Water Seven, Wano, Shandora, Arlong. A regra dele é "superfície", qualquer bioma |
| Os 10 do lote D | nas mesmas ilhas, só pelo 1 % de "fora da região": a regra é `novo_mundo` e nenhuma ilha tem esse mar |
| Bananawani, urso alpinista, Super Penguin, dugongo, peixe lutador, baleia | **nunca**: pedem bioma (deserto, neve, oceano) ou são categoria de água, e o spawn ainda descarta os dois casos |

Se um dia peixe e baleia forem ligados ao spawn atual, vão nascer em terra, apoiados na barriga; nadar pede comportamento que não existe.

Testes com os 17 registrados e importados:

| Teste | Resultado |
|---|---|
| `test_bichos_soltos` (novo) | 91/91: altura, chão, frente, clipes, juntas dobrando, golpe que mexe o corpo, piscada e morte dos 7 bichos |
| `test_modelos_de_chefes` | 1949/1949, com as 10 pessoas |
| `test_sem_caixa_branca` | saída 0, com `AINDA_FALTAM` vazia |
| `test_articulacoes` | 6068 verificações, 0 falhas (não cobre os corpos novos) |
| `test_compila` | falha só nos mesmos 11 scripts antigos |

Corrigido por causa dos testes: a bota do Queen furava o chão ao andar; o osso da cabeça do Super Penguin estava alinhado ao do corpo, e é por ele que o jogo sabe o lado do joelho.

Não verificado: aparência no jogo com luz real, co-op, custo por quadro, comportamento de peixe e baleia perseguindo o jogador.
