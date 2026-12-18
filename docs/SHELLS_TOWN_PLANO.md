# Shells Town — a 4ª ilha da jornada do Luffy (plano de 04/12/2026)

## Origem
- **Meta do dono (04/12/2026):** "verificar no anime, novel e mangá se existem mais coisas a fazer na terceira ilha e partir para a quarta caso não tenha".
- **Dawn:** esgotada pela auditoria (`docs/DAWN_O_QUE_FALTA.md`, blocos 1–3).
- **Escolha do dono:** a 4ª é **Shells Town**, na ordem do mangá. A Arlong Island (a 4ª construída em 02/12) fica para mais adiante na jornada.

## 1. O que o arco tem
**Fontes:**
- mangá, cap. 2–7, arco do Capitão Morgan;
- anime de 1999, ep. 2–3;
- o romance não cobre este arco.

A busca automática trouxe resumos. Os detalhes marcados com [M] vêm da memória do mangá e devem ser conferidos antes de fixar cada cena.

| Lugar / acontecimento | O que é | No jogo |
|---|---|---|
| **Base da Marinha 153** | o quartel do Capitão Morgan, murado, com a **estátua do Morgan** no telhado | construção principal (o `mpe_branch_153rd` do mod serve de ponto de partida); estátua quebrável |
| **Pátio de execução** | o **Zoro** amarrado na cruz, há semanas, numa aposta com o Helmeppo de aguentar um mês | evento: soltar o Zoro |
| **Rika e os bolinhos de arroz** [M] | a menina que pula o muro para levar bolinhos de arroz (com açúcar) ao Zoro; o Helmeppo pisa neles | missão curta: levar bolinhos ao Zoro |
| **Restaurante da mãe da Rika** [M] | onde o Helmeppo humilha a vila | NPCs da vila, loja de comida |
| **Helmeppo** | o filho do Morgan; ameaça executar a Rika | chefe pequeno / perseguição na base |
| **As 3 espadas do Zoro** | confiscadas e guardadas na base; o Luffy sobe ao telhado para buscá-las | missão de infiltração no prédio |
| **Capitão Morgan "Mão de Machado"** | o chefe do arco; o Luffy o vence com a ajuda do Zoro | chefe (o mod tem `mp_morgan` e `mp_helmeppo`; a raid estágio 3 já os usa) |
| **Coby** | o garoto que veio com o Luffy da Alvida (missão 5 da Ilha Inicial) e entra para a Marinha | NPC: a despedida dele fecha a ilha |
| **Vila assustada** | os moradores temem a Marinha do Morgan | moradores como os da Dawn |

## 2. Proposta (a confirmar com o dono)
- **Lugar:** o da ilha da Marinha 153 do Mine Piece, em (3000, −800). O id `ilha_marinha_153` é mantido; o nome exibido passa a ser "Shells Town" (já trocado em `Ilhas.TABELA`). As peças `mpi_`/`deco_` dela são trocadas por um gerador próprio, `tools/mapa_ilha/gerar_ilha_shells_town.gd`, como fez a Dawn.
- **Tamanho:** decidido, 512 m (ver §3).
- **Layout:**
  - porto ao sul;
  - rua principal com o restaurante e as casas;
  - a base da Marinha ao norte, num platô, com muro, pátio de execução e torre com a estátua.
- **Cadeia de missões:** chegar e ver o Zoro → bolinhos da Rika → as espadas na base (Helmeppo) → Morgan → a despedida do Coby (libera a 5ª).
- **Arte:** Codex para as imagens (base, estátua, restaurante, Zoro, Rika, Coby), Claude para o resto, como na Dawn.

## 3. Decisões do dono (04/12/2026)
- **Placa de 512 × 512 m** em (3000, −800). A folga até a vizinha mais perto é de 238 m (a Dawn); as outras ficam a 350–400 m.
- **Arte como na Dawn:** o Codex gera as folhas de referência; enquanto não chegam, uso modelos provisórios.

## 4. Estado
- **04/12/2026, pesquisa e plano:** a bússola da partida da Dawn aponta para cá (`Ilhas.QUARTA = "ilha_marinha_153"`).
- **04/12/2026, FASE A feita:**
  - Gerador: `tools/mapa_ilha/gerar_ilha_shells_town.gd`, sobre a base nova `tools/mapa_ilha/gerador_de_ilha.gd` (a maquinaria da Dawn, generalizada).
  - Peças do gerador: 171 peças `st_`; saíram 193 da ilha antiga do Mine Piece. A ilha também saiu de `gerar_ilhas_mine_piece.gd`.
  - Os 3 vendedores da loja antiga (ferreiro, comida, frutas) estão no mercado.
  - Layout:
    - porto ao sul, com píer e o navio da Marinha ancorado (4 marinheiros);
    - praça com o restaurante (provisório: `vila_estalagem`), mercado, casas a leste, norte e oeste, e fazenda;
    - rua até o platô de 6 m, onde ficam o muro (31 segmentos, portão no sul), o quartel `mpe_branch_153rd` (provisório, do mod) e o pátio de execução vazio;
    - serra ao norte e morros de mata a leste e oeste;
    - 9 áreas de animais.
  - Vegetação: `decorar_ilhas.gd --so=marinha_153` = 466 peças (estilo novo por região).
  - **Teto do mapa:** `MapaArquivo.MAX_PECAS` foi de 5000 para 6000. O mapa tem 5368 peças e 6,1 MB, com teto de 8 MB. GATILHO no código: perto de 6000 → particionar o arquivo por ilha.
  - **Carga medida** (`tools/dev_tests/medir_entrada_historia.gd`, headless, cache quente, mapa de antes × depois):
    - abrir a história: 11,5 → 12,7 s; nas etapas afetadas (relevo e fundo do mar, cada uma +0,11 s), a ilha soma uns +0,25 s; o resto é variação entre execuções;
    - montar a ilha: 133 → 135 ms;
    - a 1ª abertura depois de mudar o mapa refaz o cache do fundo do mar (cerca de 8 s, uma vez).
    - ⚠️ O critério do `MapaMontador` (abrir em até 3 s) JÁ estava estourado antes: 11,5 s no headless, que é mais lento que o jogo com GPU. A medição com GPU fica para o playtest.
  - Fotos: `art_src/validation/shells_town/fase_a/` (8: chegada, porto e navio, praça, rua, portão e quartel, pátio, 2 do alto).
  - Testes: ilhas_mine_piece 41/41, streaming 19/19, LOD 0 falhas, decoração 0 falhas, NPCs no chão 87/87, localizador 25/25, Dawn 40/40 e 48/48. Três expectativas velhas foram corrigidas (ver docs/erros.md).
- **04/12/2026, FASE B feita** (escolha do dono: o arco inteiro). `src/historia/shells_town/arco_do_morgan.gd` + 5 missões em `missoes.gd`, em cadeia depois de `a_partida`:

  | Missão | Quem dá | O que é |
  |---|---|---|
  | `o_cacador_preso` | Coby (cais) | E na cruz do pátio → cena do Zoro amarrado |
  | `os_bolinhos_da_rika` | Rika (praça) | E na cruz → cena dos bolinhos (o Helmeppo pisa neles) |
  | `as_espadas_do_zoro` | mãe da Rika (praça) | na base nascem o Helmeppo (chefe, 3× a vida) e 5 marinheiros hostis; só o Helmeppo conta |
  | `o_capitao_morgan` | Coby | E na cruz solta o Zoro (cena) → nasce o Morgan (chefe, 3× a vida = 240) com 6 marinheiros |
  | `a_despedida_do_coby` | mãe da Rika | E na ponta do píer → cena da continência |

  - O Zoro é cenário: modelo do mod diante de uma cruz de madeira provisória. Fica amarrado até a missão 4 e depois aparece de pé ao lado.
  - Os inimigos usam a IA do mod e não renascem. Somem se o jogador se afasta mais de 140 m, e o chefe caído faz os outros largarem as armas.
  - NPCs novos: `npc_coby`, `npc_rika`, `npc_mae_da_rika` (catálogo com `comportamento` = id; ver erros.md).
  - Teste: `test_shells_town_arco` 44/44. Fotos em `art_src/validation/shells_town/fase_b/`.
- **04/12/2026, acabamento do arco** (escolha do dono):
  - **Calibração:** o jogador chega aqui no nível 8–10, porque as missões até a partida da Dawn dão 61 mil de XP.
    - Helmeppo ×4 da ficha = 80 de vida (~6 socos no nível 8, como o Porchemy). Morgan ×4,5 = 360.
    - Chefes não passam pelo `NivelDosInimigos`, então ganham +15 % de vida por nível acima do 8, com teto ×2. Os marinheiros sobem pela regra geral.
    - O dano dos chefes ficou o do mod. GATILHO: se no playtest o Morgan matar em menos de 4 golpes, baixar o dano dele.
  - **Rika e mãe distintas:** a Rika veste rosa com tranças castanhas; a mãe é alta, com cabelo longo preto e roupa verde-escura.
    - Isso revelou que a roupa de NENHUM morador aparecia, porque `material_override` vence o material por superfície (o "bug da roupa azul", em erros.md).
    - Corrigido em `VisualDeMorador.vestir`: todos os moradores do jogo passam a mostrar a `capa`/`calca` da própria ficha. É uma mudança visível em todas as vilas e precisa da aprovação do dono.
  - **Folhas do Codex chegaram** (#507, `art_src/references/shells_town_codex/`); S2 e S3 já viraram modelos (`tools/blender/construcoes_shells_town.py` + `tools/mapa_ilha/registrar_construcoes_shells_town.gd`):
    - **`st_estatua_morgan`:** pedestal com a gaivota da Marinha e figura de 7,7 m (10,4 m no total, menos que os 15 m da folha, para não tampar o quartel). Tem sobretudo aberto, dragonas, mão de machado e mandíbula de ferro. O `Corpo` é um objeto próprio e tomba de bruços diante do pedestal quando o Morgan cai.
    - A "alternativa" da folha (tricórnio) foi descartada, porque parecia um pirata genérico.
    - **`st_cruz_execucao`:** 3,4 m, com cordas, escoras e base de pedra; substitui a cruz de caixas. O Zoro continua na mesma posição.
    - Prévias em `art_src/validation/shells_town/construcoes/`.
  - **Falta das folhas:**
    - S1 quartel: a folha não mostra a estátua no telhado; o `mpe_branch_153rd` do mod continua.
    - S4 restaurante: exterior e interior foram gerados separadamente e precisam ser reconciliados.
    - S5 Rika, mãe e Coby como corpos próprios: hoje são moradores com cabelo e cores.
    - S6 Zoro: continua o modelo do mod.
  - **Falta:**
    - playtest;
    - o Zoro como tripulante, que depende do sistema de tripulação;
    - a rota para a 5ª ilha (Orange Town, ainda não construída);
    - S1, S4, S5 e S6 a modelar a partir das folhas (ver acima).
- **05/12/2026, modelagem das folhas S1/S4/S5/S6 e a entrada do Zoro** (/goal do dono: "passar para o modelamento em seguida a entrada do zoro na tripulação"):
  - **S5 (Rika, mãe, Coby) e S6 (Zoro):** corpos em caixas pela folha, no sistema de aparência dos moradores (sem modelo novo de corpo):
    - Coby: cabelo rosa volumoso, óculos redondos SEM lente (a lente opaca escondia os olhos), roupa `sailor`, calça azul-marinho, magro e alto;
    - Rika: vestido vermelho do catálogo, duas tranças castanhas, baixa; a mãe: vestido liso vermelho (a malha do vestido do catálogo cobria o avental) + avental branco + lenço;
    - Zoro (`src/historia/shells_town/visual_do_zoro.gd`): bandana preta própria, cabelo verde, camisa clara, haramaki verde (`barriga` em `VisualDeMorador.vestir`), 3 brincos, 3 espadas; na cruz, SEM as espadas, braços abertos na trave (`ZORO_NA_CRUZ` y 0,95).
    - Peças novas em `tools/blender/shells_town_visual.py` (bandana_zoro, oculos_coby), só para NPC (`EXCLUSIVAS_DE_NPC`).
    - `VisualDeMorador.vestir` ganhou o parâmetro `aparencia`: quem veste roupa do catálogo não recebe a cor lisa da `capa` por cima (o sobretudo do Higuma voltava liso).
    - Vitrine: `tools/dev_tests/capturar_personagens_shells_town.gd` → `art_src/validation/shells_town/personagens/`.
  - **S4 `st_restaurante`:** a planta do interior manda no térreo (8 × 6 m, 4 mesas de toalha xadrez, balcão, cozinha com cortina) e a folha de três vistas no volume (enxaimel, telhado vermelho, toldos azuis, varanda com corda, floreiras). Porta e janelas articuladas pelo prefixo `st_` em `CasasInterativas`. Substitui a `vila_estalagem` na praça.
  - **S1 `st_quartel_153`:** 57 × 32 m, 34,5 m até a bandeira. Torre central com o emblema da gaivota (o "MARINE" virou emblema: texto não se lê em voxel), corpo de 3 andares, alas com arcadas, telhados azuis, torre de vigia. Sem interior; o muro e o portão continuam do gerador. Substitui o `mpe_branch_153rd`.
  - Mapa regerado (gerar_ilha_shells_town + decorar_ilhas --so=marinha_153). Fotos no mapa real: `art_src/validation/shells_town/arco/2b_restaurante.png`, `2c_quartel.png`, `3_zoro_na_cruz.png`.
  - **O Zoro entra na tripulação** ao ENTREGAR `o_capitao_morgan` (no mangá ele se junta logo depois da queda do Morgan):
    - `VisualDoZoro.recrutar`: recruta fixo `recruta_zoro` (visual em caixas, `perfil` "zoro", vida 420) → membro e vaga, como a captura;
    - tripulação cheia → `pendente`, avisa uma vez e entra quando abrir vaga; depois que entrou, tirá-lo não o traz de volta;
    - ele sai da cruz e passa a andar com o jogador (`AliadoDaTripulacao`); perfil de espadachim em `combate_do_aliado.gd` (24 de dano, 0,9 s, alcance 2,8 — a calibrar no playtest);
    - de quebra: `Tripulacao.ficha_recrutada` passou a devolver `visual` e `perfil` — antes os descartava e o morador capturado voltava com o modelo genérico (erros.md).
  - Testes: shells_town_arco 55/55 (seção 4b, 11 checagens novas), moradores_quadrados TUDO OK, npcs_pes 87/87, ilhas_mine_piece 41/41, casas_interativas 82/82, recrutar_mine_piece 40/40.
  - `test_tripulacao` tem 5 falhas ANTIGAS (iguais com o `tripulacao.gd` anterior; erros.md).
  - **Falta:** playtest (tamanho e calibragem do Zoro em luta, quartel visto do pátio); aprovação visual do dono para as roupas dos moradores; o Zoro no CONVÉS usa o corpo em caixas mas não tem ajuda de bordo; rota da 5ª ilha.
- **Pendências do plano original (ainda valem):**
  - chegar e ver o Zoro na cruz → bolinhos da Rika → as 3 espadas na base (Helmeppo) → Capitão Morgan → a despedida do Coby (libera a 5ª);
  - NPCs: Rika, a mãe dela, Coby, marinheiros;
  - folhas do Codex para os modelos próprios.

## 5. Imagens pedidas ao Codex (`art_src/references/shells_town_codex/`)

Mesma regra da Dawn: estética própria do jogo (blocos/voxel legíveis, acabamento Ope, `design-padrao-ope`), **não** cópia de quadros do anime.
Cada folha: fundo neutro, vistas alinhadas, régua de escala em metros, sem texto além dos rótulos de vista.
Ao terminar cada lote: `LEIA-ME.md` na pasta + mensagem pela ponte.

| # | Arquivo | Conteúdo | Substitui hoje |
|---|---|---|---|
| S1 | `base_153_tres_vistas.png` | quartel da 153ª: torre com o letreiro "MARINE", muro, portão, pátio de execução | `mpe_branch_153rd` (do mod) → **feito 05/12: `st_quartel_153`** |
| S2 | `estatua_morgan_tres_vistas.png` | estátua do Morgan (mão de machado, mandíbula de ferro) sobre pedestal; também tombada | modelo do mod pintado de pedra |
| S3 | `cruz_de_execucao.png` | cruz de madeira com cordas, ~3 m | caixas de madeira |
| S4 | `restaurante_da_mae_da_rika_tres_vistas.png` + interior | restaurante da praça | `vila_estalagem` → **feito 05/12: `st_restaurante`** |
| S5 | `npcs_rika_mae_coby.png` | Rika (8 anos, vestido, tranças), a mãe (avental), Coby (óculos, cabelo rosa, uniforme de recruta) — frente, perfil, costas | moradores genéricos → **feito 05/12 (corpo em caixas)** |
| S6 | `zoro_amarrado_e_de_pe.png` | Zoro (bandana, 3 espadas na cintura) amarrado e de pé | `mp_zoro_east_blue` (do mod) → **feito 05/12: `VisualDoZoro`** |

Prioridade: S2 e S3 (aparecem nas cenas), depois S5, S1, S4, S6.
