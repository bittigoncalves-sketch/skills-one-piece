# Fauna da 1ª e da 2ª ilha — voxel, zonas e eventos (plano de 04/12/2026)

Pedido do dono (04/12/2026): "aplicar modificações na biodiversidade da primeira e segunda ilha também" — o mesmo tratamento
da Dawn ([DAWN_FAUNA_E_EVENTOS_PLANO.md](DAWN_FAUNA_E_EVENTOS_PLANO.md)).

Respostas na pergunta de alinhamento (04/12/2026):
- **Fauna:** refazer em voxel (Blender, folhas do Codex) + distribuir por zona; reaproveitar espécies da Dawn que servem.
- **Eventos:** plano + 1–2 eventos por ilha.
- **Tabela aprovada da 1ª ilha** (30 animais, chefes gorila e harpia): pode mudar com o plano; **os chefes continuam chefes**.
- **Domésticos continuam FORA da 1ª ilha** (decisão de 27/11 mantida: `FaunaRemovida`). Fazenda de domésticos = Dawn.

## 1. Hoje

| Ilha | Fauna | Arte |
|---|---|---|
| 1ª — Ilha Inicial (`ilha_inicial`, fonte `tools/mapa_ilha/areas_de_animais.json` → `colocar_areas_de_animais.gd`) | 30 áreas; depois de 27/11 só nascem os selvagens: búfalo, bisão, coelho, cervo, alce, raposa, sapo, lagarto, macaco, urso, águia, pelicano, caranguejo; chefes gorila e harpia | pacote low poly genérico (nenhum voxel) |
| 2ª — Ilha dos Macacos (`ilha_dos_macacos`, `BANDOS` em `gerar_ilha_dos_macacos.gd`) | 4 bandos × 3 macacos + Gorila-rei | macaco low poly genérico; Gorila-rei voxel (Blender) |

## 2. 1ª ilha — selvagem por zona (centros locais de `areas_de_animais.json`)

| Zona | Hoje | Passa a ter | Modelo |
|---|---|---|---|
| Floresta oeste (−100…−205, −40…140) | coelho 4, cervo 3, alce 2, raposa 2, urso 1, macaco 3 | coelho 4, cervo 3, **alce** 2, **raposa** 2, urso 1, **javali** 3 (novo), **corvo** 3 (novo) | coelho/cervo/urso/javali/corvo da Dawn; alce, raposa **novos** |
| Mata dos macacos (−205, −40) | macaco 3 | **macaco** 3 (mesma espécie da 2ª ilha, menor bando) | **novo** |
| Morros (−140…−205, −118…−160) | gorila (chefe), harpia (chefe) | **gorila-das-montanhas** (chefe), **harpia** (chefe), **lobo** 3 só à noite (novo) | gorila e harpia **novos**; lobo da Dawn |
| Rio (4, 20) e (−34, −150) | sapo 3 (pato fora) | sapo 3 + sapo 3, **serpente** 2 (nova, na margem) | sapo, serpente da Dawn |
| Planície (100…180, 165…175) | búfalo 2, bisão 2 | **búfalo** 3, **bisão** 2 | **novos** |
| Coliseu (−100, 195) | lagarto 3 | **lagarto** 3, **rato** 3 (novo, nas ruínas) | lagarto **novo**; rato da Dawn |
| Fazenda abandonada (110, −150) | (só domésticos, todos fora) | **rato** 3, **corvo** 2 — a fazenda vazia ganha vida sem domésticos | rato, corvo da Dawn |
| Porto (238, 100) e praia (90, 247) | pelicano 3, caranguejo 3 | **pelicano** 3, caranguejo 4, **gaivota** 3 (nova) | pelicano **novo**; caranguejo, gaivota da Dawn |
| Céu da floresta (−80, 140) | águia 1 | **águia** 1 | **nova** |

Elenco do Mine Piece (pirata, Suzume, Chouchou) não muda. Níveis/vida: fichas da Dawn para as espécies reaproveitadas,
calibradas para a 1ª ilha (é a ilha inicial: nada de predador nível 40; o lobo noturno é o "perigo" da ilha).

## 3. 2ª ilha — Ilha dos Macacos (selva)

| Zona (local) | Passa a ter | Modelo |
|---|---|---|
| 4 bandos (noroeste, nordeste, sudeste, sudoeste) | **macaco** 3 cada (territorial) | **novo** (o mesmo da 1ª) |
| Morro grande (40, −38) | **macaco-alfa** 1 por bando nos eventos (mini-chefe) | macaco maior/cor própria |
| Copas e vila | **papagaio** 4 (voador, foge) | **novo** |
| Morros baixos (−60, −62) e (−52, 64) | **serpente** 2, **javali** 2 | Dawn |
| Praia (faixa de 24 m) | **caranguejo** 4, **gaivota** 2 | Dawn |
| Brejo da vila | **sapo** 3 | Dawn |
| Chefe | Gorila-rei (já existe, voxel) | mantém |

## 4. Eventos (molde de `src/historia/dawn/eventos/`: regras puras + cena só no anfitrião + aviso na HUD + som vanilla)

**1ª ilha**
- **Debandada da planície:** de tempos em tempos os búfalos e bisões disparam em linha reta pela planície; quem estiver no
  caminho é atropelado (aviso + tremor). Recompensa: um búfalo "líder" fica atordoado e dá couro/carne ao ser abatido.
  Reaproveita a fuga do Estouro da fazenda da Dawn.
- **Grito da harpia:** ao entardecer a harpia dá um rasante sobre os morros (sombra no chão = aviso, como o Javali-Rei);
  quem resistir ao rasante e acertá-la a faz pousar e lutar.

**2ª ilha**
- **Macacos ladrões:** um macaco rouba moedas do jogador e foge pelas árvores; alcançá-lo devolve o roubo + bônus.
- **Tambores da selva:** os 4 bandos se juntam ao redor do macaco-alfa do morro grande (mini-chefe); aviso por tambores.

## 5. Pedido ao Codex (lote H)

Mesmo formato do lote F/G (perfil, frente, 3/4, escala, estilo voxel/Minecraft, fundo neutro) + azulejos 16×16 por material:
**macaco**, **macaco-alfa** (variação), **papagaio**, **raposa**, **alce**, **búfalo**, **bisão**, **lagarto**, **águia**,
**pelicano**, **gorila-das-montanhas** (distinto do Gorila-rei), **harpia**.

## 6. Fases

| Fase | O quê | Depende de arte? | Teste |
|---|---|---|---|
| H1 | 1ª ilha: trocar o que a Dawn já tem (coelho, cervo, urso, sapo, caranguejo) e somar javali, corvo, lobo noturno, serpente, rato, gaivota | não | `test_fauna_ilha_inicial` (novo) + `test_animais` atualizado |
| H2 | 2ª ilha: serpente, javali, caranguejo, gaivota, sapo | não | `test_fauna_ilha_macacos` (novo) |
| H3 | Blender: as 12 espécies novas do lote H (`tools/blender/animais_dawn.py` ganha o molde "primata") + registro | **sim** | prévias + registro |
| H4 | Trocar macaco, raposa, alce, búfalo, bisão, lagarto, águia, pelicano, gorila, harpia low poly pelas voxel | sim | testes de H1/H2 |
| H5 | Eventos (Debandada, Grito da harpia, Macacos ladrões, Tambores) | parcial | `test_eventos_ilhas_1_e_2` + co-op |

## 7. Checkpoint

- 04/12: plano escrito; respostas do dono registradas acima.
- **H1 feita (04/12):** `areas_de_animais.json` (fonte da 1ª ilha) sem os domésticos; coelho, cervo, urso, sapo e caranguejo trocados
  pelos voxel da Dawn; novos: javali, corvo, lobo (2, sempre — área "só à noite" não existe; gatilho: playtest pedir), serpente,
  rato (coliseu e fazenda abandonada), gaivota. 24 áreas / 60 animais. Aplicado com `colocar_areas_de_animais.gd` (diff: só `animais_*`).
- **Campo novo `forca` na área de animais** (`MapaArquivo`, opcional 0,1–5, gravado só se ≠ 1; `PopulacaoDeAnimais.ficha_com_forca`):
  multiplica vida, dano e XP da ficha na área. 1ª ilha: urso 0,6, cervo 0,85, javali 0,5, lobo 0,5, serpente 0,45.
  Limitação: no co-op o convidado recebe a vida do servidor, mas o máximo da barra vem da ficha sem força (barra pode mostrar % errado).
- **H2 feita (04/12):** `BANDOS` de `gerar_ilha_dos_macacos.gd` aceitam espécie/tamanho/força; serpente 2 (0,7), javali 2 (0,8), sapo 3,
  caranguejo 4, gaivota 2. Só as 5 áreas novas inseridas no mapa vivo via `MapaArquivo.salvar` (regerar a ilha apagaria floresta e
  construções — a cadeia completa está em [ILHA_DOS_MACACOS_V2_PLANO.md](ILHA_DOS_MACACOS_V2_PLANO.md)).
- Testes: `test_fauna_ilha_inicial` 0, `test_fauna_ilha_macacos` 0, `test_animais` 0 (contagem segue a fonte), `test_animais_ilha_toda_e_dano`
  25/0, `test_rotulo_e_fauna` 36/36, `test_ilha_macacos_v2` 19/0, `test_gorila_rei` 0, `test_ilha_dos_macacos` 1 (a de antes: grupo).
  Falhas anteriores conferidas com o mapa de antes da H1: `test_barras_de_chefes`, `test_armeiro`.
- Lote H do Codex entregue (#505): `art_src/references/fauna_ilhas_1_2_codex/`, azulejos `assets/textures/fauna_ilhas_1_2/`.
- **H3 feita (04/12):** `tools/blender/animais_ilhas.py` (reusa `animais_dawn.py`; molde BÍPEDE novo para macaco/macaco-alfa; o gorila anda nos
  nós dos dedos) → `mapas/modelos/fauna_<id>.glb` (12), prévias em `art_src/validation/fauna_ilhas/` (Cycles CPU), registro
  `tools/mapa_ilha/registrar_fauna_ilhas.gd` (fichas = as do low poly que cada um substitui; chefes com `escala`: gorila 1,45, harpia 2,8).
- **H4 feita (04/12):** `areas_de_animais.json` sem nenhum low poly (10 trocas) e aplicado; 2ª ilha: `ESPECIE := "fauna_macaco"` + 4 papagaios
  (−30, −60); as áreas `macacos_animais_*` trocadas no mapa vivo via `MapaArquivo` (diff: só áreas de animais). Harpia-chefe aceita `fauna_harpia`.
- **H5 feita (04/12):** `src/historia/animais/eventos_ilhas/` — a agenda da Dawn ganhou `ilha`/`roteiros`/`regras.eventos` por instância
  (`EventosDasIlhas.nova_agenda`); ModoHistoria cria as 2 agendas (`eventos_das_ilhas`). Debandada (dia; atropelo 6 de dano, líder 320 de vida
  com bônus), Grito da Harpia (dia; a harpia voxel com o roteiro de chefe), Macaco Ladrão (dia; 10 % do ouro até 80, E devolve + 30),
  Tambores da Selva (qualquer hora; alfa + 4 guardas). Sons vanilla locais: ravager.roar, phantom.swoop, note_block.basedrum.
- Testes: `test_eventos_ilhas_1_e_2` 0 falhas, `test_eventos_dawn` 0. `test_animais` agora mostra 5 falhas antigas que estavam caladas
  (ver docs/erros.md 04/12).
- **Limitações:** co-op — só o anfitrião agenda; o ladrão rouba o ouro do anfitrião; o convidado vê os bichos pelo espelho, mas não o farol
  nem o aviso. "Entardecer" da harpia = dia. Sem prova visual no jogo (só prévias Blender) — falta playtest do dono.
- **Próximo:** playtest do dono; calibrar números; animar o tambor/bando; aprovar o visual das 12 espécies.
