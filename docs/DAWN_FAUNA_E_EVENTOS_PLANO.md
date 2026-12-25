# Dawn Island — fauna e eventos (plano de 04/12/2026)

Meta do dono (04/12/2026): "desenvolvimento da terceira ilha (animais): animais no estilo voxel/Minecraft feitos no Blender a partir de
imagens geradas com o Codex; planeje a biodiversidade da ilha e eventos na própria ilha para atrair a atenção e entusiasmo do jogador".

Respostas do dono (mesmo dia): **ampliar + refazer** (espécies novas E os 11 atuais refeitos a partir de folhas do Codex);
**plano + 2–3 eventos jogáveis** (o resto fica planejado).

Divisão: **Codex = imagens** (folhas de referência em `art_src/references/dawn_fauna_codex/` + azulejos 16×16 em
`assets/textures/dawn_island/animais/<id>/<material>.png`). **Claude = Blender (`tools/blender/animais_dawn.py`), fichas, mapa, eventos, testes.**
Base que já existe: [DAWN_ISLAND_PLANO.md](DAWN_ISLAND_PLANO.md) §7 (11 animais, `PopulacaoDeAnimais`, `AnimalDaIlha`, `FichaDeAnimal`).

---

## 1. Princípios da fauna

1. **Cada zona tem uma "assinatura" sonora e visual** — o jogador sabe onde está pelo que vê andando: galinhas e cachorros = vila; mugido e
   cercas = fazenda; uivo e olhos no escuro = Colubo à noite; corvos e ratos = Gray Terminal.
2. **Escada de perigo do sul para o norte**: o cais e a vila são mansos; os campos têm bichos que fogem; o Colubo tem feras; a Floresta do Meio
   tem matilha e serpente; o rio tem crocodilos. O jogador aprende o mapa pelo risco (cânone: o Luffy cresceu apanhando das feras do Colubo).
3. **Presa, ameaça e recompensa visíveis**: todo bicho hostil tem uma presa (o que ele "protege" ou caça) por perto — cervos perto dos lobos,
   coelhos perto das serpentes — para o mundo parecer vivo e não um campo de inimigos parados.
4. **Dia e noite mudam a fauna** (`CicloDiaNoite.noite()`): lobos e corujas aparecem à noite; galinhas recolhem.
5. **Estilo**: caixas de Minecraft (cada parte uma caixa, olhos de pixel), azulejo 16×16 repetido com densidade constante por espécie,
   acabamento Ope (silhueta legível a 30 m, contraste de material, animação com peso). Nada de cópia de quadros do anime.

## 2. Biodiversidade por zona

Legenda de comportamento (`FichaDeAnimal`): **presa** foge · **doméstico** passeia, não ataca · **territorial** ataca quem chega perto ·
**predador** caça de longe · **chefe** (evento).

| Zona (centro local) | Espécies | Papel |
|---|---|---|
| Cais e praia (0, +225) | gaivota (presa, voa) · **caranguejo** (territorial fraco) | primeira coisa viva ao desembarcar; caranguejo = 1º combate fácil |
| Vila Foosha (0, +165) | cachorro, gato (domáveis) · galinha solta | vida de vila |
| Fazenda (+120, +110) | vaca, ovelha, porco, galinha · **cabra** | gado; palco do evento **Estouro da Fazenda** |
| Campos e colinas (±120, +60) | **coelho** (presa, saltador) · **cervo** na borda da mata | caça leve, XP baixo |
| Monte Colubo (0, 0) | urso, tigre, javali · **Javali-Rei** (evento) | feras; o "teste" da ilha |
| Floresta do Meio (0, −110) | **lobo** (predador em matilha), **cervo**, **serpente** (territorial, rastejante) · **Lobo-Alfa** (evento noturno) | perigo médio-alto |
| Rio / pântano (−25, −118) | crocodilo · **sapo** (presa, saltador) | margem perigosa |
| Gray Terminal (0, −170) | **rato** (presa pequena) · **corvo** (presa, voa) | lixo vivo, sujeira |
| Reino de Goa (0, −225) | só pombos/gatos de rua (futuro) | cidade "limpa" contrastando com o lixão |
| Mar ao sul | **Senhor da Costa** (só plano, evento de saída) | cânone cap. 1 |

**Espécies novas (9 + 2 de evento):** caranguejo, cabra, coelho, cervo, lobo, serpente, sapo, rato, corvo · Javali-Rei, Lobo-Alfa.
**Refeitas (11):** urso, tigre, javali, crocodilo, vaca, ovelha, porco, galinha, cachorro, gato, gaivota.

Fichas iniciais (a calibrar no playtest; XP sai de `xp_por_dificuldade` quando não dito):

| id | comp. | corpo | vida | dano | notas |
|---|---|---|---|---|---|
| caranguejo | territorial | caranguejo | 30 | 3 | alerta 3 m, lento |
| cabra | doméstico | quadrúpede | 45 | — | |
| coelho | presa | saltador | 12 | — | alerta 8 m, corrida 7 |
| cervo | presa | quadrúpede | 60 | — | alerta 14 m, corrida 8 |
| lobo | predador | quadrúpede | 120 | 6 | 3–4 por área; alerta 16 m |
| serpente | territorial | rastejante | 110 | 8 | alerta 5 m, bote rápido (recarga 1,2 s) |
| sapo | presa | saltador | 8 | — | |
| rato | presa | quadrúpede | 6 | — | |
| corvo | presa | voador | 10 | — | altura de voo 5 m |
| javali_rei | chefe de evento | quadrúpede | 900 | 14 | investida com aviso vermelho |
| lobo_alfa | chefe de evento | quadrúpede | 600 | 12 | uivo chama a matilha |

## 3. Eventos

Regras comuns: anúncio na tela (faixa no topo, som), **marcador** no mapa/bússola enquanto dura, recompensa clara (XP + moedas + item),
**recarga** para não virar rotina, nunca na primeira visita antes de o jogador ver a vila (gatilho: ter falado com a Makino uma vez).
Estado do evento é **do anfitrião** (co-op): o convidado vê os bichos pela replicação que já existe; não salva no save (recomeça na sessão).

### 3.1 IMPLEMENTAR nesta meta

**E1 — Caçada ao Javali-Rei (Monte Colubo, de dia).** Um tremor e um rugido; faixa "O JAVALI-REI DESCEU DO COLUBO!". Um javali gigante
(~3× o comum) aparece numa clareira do Colubo com 2 javalis de escolta. Golpe próprio: **investida** em linha reta com **aviso vermelho no
chão** (1 s), derruba árvores pequenas? (não: só empurra o jogador) e fica atordoado 1,5 s se errar = janela de contra-ataque.
Recompensa: 2500 XP + 250 moedas + "carne do Javali-Rei" (comida forte). Recarga: 1 dia de jogo (24 min). Some se ninguém lutar em 6 min.

**E2 — Estouro da Fazenda (Foosha, de dia).** A cerca quebra: 6 bichos (vaca, porco, ovelha, galinha, cabra) fogem pela vila. Faixa
"OS BICHOS FUGIRAM DA FAZENDA!". O jogador **chega perto e aperta E** para tocar cada um de volta (ele volta correndo para o curral). Limite
de 3 min; prêmio pelo número devolvido (100 XP e 20 moedas por bicho, bônus 300 XP se todos). Recarga: meio dia de jogo.

**E3 — Matilha da Lua (Floresta do Meio, à noite).** Ao cair a noite (com recarga de 1 noite), uivo longe; faixa "UIVOS NA FLORESTA DO MEIO".
O Lobo-Alfa (maior, pelagem cinza-escura com cicatriz) + 4 lobos aparecem; o alfa **uiva** (chama 2 lobos de reforço uma vez, abaixo de
50 % de vida). Derrotar o alfa: 1800 XP + 200 moedas + "pele de lobo-alfa" (item). Ao amanhecer a matilha some.

### 3.2 Só planejados (próximas metas)

| Evento | Zona | Gancho |
|---|---|---|
| Revoada no cais | cais | gaivotas roubam o peixe da banca do Gyoru; acertar as que levam peixe |
| Corvos ladrões | Gray Terminal | um corvo rouba moedas do jogador; persegui-lo até o ninho com o tesouro |
| Senhor da Costa | mar ao sul | cânone cap. 1: o rei do mar aparece ao sair de barco; luta/fuga de barco (usa `EncontrosNoMar`) |
| Vaga-lumes | campos, noite | coleta de vaga-lumes num pote → item de luz |
| Chuva dos sapos | rio | depois da chuva os sapos cobrem a margem; o crocodilo sai para caçar |
| Domar o cervo branco | Floresta do Meio | cervo raro (1 % das áreas) que foge rápido; domar com fruta |

## 4. Pedido de imagens ao Codex (lote F)

Pasta `art_src/references/dawn_fauna_codex/`, uma folha por espécie `<id>_folha.png`: **vista lateral (perfil esquerdo), frente e 3/4**,
fundo neutro, régua em metros, **cada parte é uma caixa** (corpo, cabeça, pernas, cauda, orelhas, focinho), olhos de pixel, cores chapadas
com padrão de pixel na pelagem. Azulejos 16×16 tileáveis em `assets/textures/dawn_island/animais/<id>/<material>.png` (os mesmos nomes de
material da folha). Ordem: evento (javali_rei, lobo_alfa), novas, depois as 11 refeitas.

## 5. Implementação (como entra no código)

- **Modelos:** `tools/blender/animais_dawn.py` ganha as espécies novas (mesmos moldes `quadrupede`/`ave` + moldes novos `saltador`,
  `rastejante`, `caranguejo`) e as 11 refeitas pelas folhas. Saída `mapas/modelos/dawn_animal_<id>.glb` + manifesto de clipes.
- **Fichas:** `tools/mapa_ilha/registrar_animais_dawn.gd` (`FICHAS`). Chefes de evento com `boss: true` (não nascem pelas áreas;
  quem cria é o evento).
- **Mapa:** `AREAS_DE_ANIMAIS` em `tools/mapa_ilha/gerar_ilha_dawn.gd`; áreas noturnas ganham `"so_a_noite": true` (lobo).
- **Eventos:** `src/historia/dawn/eventos/` — `EventosDaDawn` (agenda: recarga, dia/noite, um evento por vez, só com o jogador na Dawn) +
  um nó por evento (`EventoJavaliRei`, `EventoEstouroDaFazenda`, `EventoMatilhaDaLua`) com início/fim idempotentes, e lógica pura testável
  (`RegrasDosEventosDaDawn`). Ligado no `ModoHistoria` como o `CavaloDaMakino`.
- **Testes:** `test_animais_dawn` (estendido às espécies novas), `test_eventos_dawn` (agenda, início/fim, recompensas, limpeza).

## 6. Checkpoint

**04/12/2026 — fauna ampliada e refeita + 3 eventos jogáveis.**
- **Codex (lote F):** 20 folhas em `art_src/references/dawn_fauna_codex/` (faltam gato e porco) + 92 azulejos 16×16 (todos os materiais).
  As réguas das folhas NÃO são calibradas (LEIA-ME): as medidas seguem as do jogo; das folhas vieram silhueta, cores e detalhes.
- **Blender** (`tools/blender/animais_dawn.py`): 22 espécies (11 novas incl. 2 chefes de evento + 11 refeitas), moldes novos `saltador`,
  `serpente` (7 gomos ondulando), `caranguejo` (3+3 patas, pinças) e clipe `howl` dos lobos. Pelas folhas: cicatriz em X, presas, cascos e
  tufo do Javali-Rei; corcunda e presas do Lobo-Alfa; meias claras dos lobos; galhada e cascos do cervo; peito claro do urso; bochechas,
  peito e anéis do tigre; crina e barriga do javali; cristas do crocodilo; coleira do cachorro; hastes do caranguejo; sapo sentado; bico do corvo.
  Prévias: `art_src/validation/dawn_island/animais/<id>_repouso.png` / `_walk.png`.
- **Fichas** (`registrar_animais_dawn.gd`): 22 animais; javali_rei (900, chefe) e lobo_alfa (600, chefe) sem área.
- **Mapa:** 29 áreas (eram 14), por zona conforme a §2.
- **Eventos** (`src/historia/dawn/eventos/`): `RegrasDosEventosDaDawn` (agenda pura), `EventosDaDawn` (relógio, farol, prêmio, interagível do E,
  ligado no `ModoHistoria`), `evento_javali_rei.gd` + `javali_rei_da_ilha.gd` + `combate_javali_rei.gd` (investida em faixa vermelha;
  errar = atordoado 2,2 s; pisada em disco), `evento_estouro_da_fazenda.gd`, `evento_matilha_da_lua.gd`. Gancho novo
  `PopulacaoDeAnimais.criar_de_evento/remover_de_evento` (abate normal com XP/baú, sem renascer).
- **Decisões tomadas sem o dono (reversíveis):** prêmios em `carne_assada` em vez de itens novos (pele de lobo etc. ficam para depois);
  dano do Javali-Rei 18/13 (26 matava o nível 1 de uma vez); eventos não vão ao save; o 1º evento só depois de 2 min na ilha.
- **Testes:** `test_eventos_dawn` 43 ✅ / 0 ❌ (agenda, chefe, farol, escolta, investida erra→atordoado / acerta→fere, prêmio, E do Estouro,
  reforço do alfa, amanhecer, limpeza); `test_animais_dawn` 0 ❌ (22 espécies); regressões da Dawn 0 ❌ (construções, Higuma, liberação,
  decoração, animais voxel, cavalo — este consertado: esperava a `CenaDeMissao` de 03/12 acabar; ver docs/erros.md).
- **Captura no jogo** (tela oculta; `tools/dev_tests/capturar_eventos_dawn.gd` → `art_src/validation/dawn_island/eventos/`): fauna da fazenda,
  faixa vermelha + farol + escolta + barra do Javali-Rei, noite da Matilha com anúncio e barra. A 1ª foto do Estouro mostrou os bichos já
  espalhados (ninguém via a fuga): agora eles saem juntos pela porteira e disparam para longe do curral.
- **Defeito antigo corrigido:** passeio/fuga dos animais limitados a ±236 m da ORIGEM do mundo → na Dawn todo destino era x = 236
  (bichos "querendo" atravessar o mar). Agora `AnimalDaIlha._na_ilha` usa a placa da ilha (docs/erros.md, 04/12). Vale para todas as ilhas
  fora da origem (Macacos, Arlong...).
- **Gato e porco** (últimas folhas) aplicados: as 22 folhas do Codex estão nos modelos.
- `test_animais` segue com 7 falhas de contagens fixas antigas (já falhava em 03/12; agora conta também as espécies novas) — não revisto.
- **Co-op (2 processos, mapa real):** `net_eventos_dawn_host_probe.gd` + `..._client_probe.gd` — evento só no servidor, convidado vê o
  Javali-Rei pelo espelho (mesmo modelo), a vida (❤ 900 → 450) e o sumiço no fim; 0 falhas, 0 erros. A sonda achou 2 defeitos antigos do
  convidado (descarga de ilha parava; espelho fazia cast de nó liberado), corrigidos (docs/erros.md). `net_historia_*_probe` segue 0 falhas.
- `test_animais`: **0 falhas** (escopo "só a Ilha Inicial" aplicado; "nasceram" 113/113; macaco desencalhado da quina de degrau).
- **CPU (headless, mapa real, `tools/dev_tests/medir_cpu_fauna_dawn.gd`):** sem evento, a Dawn custa o mesmo que a referência (~1,7–2,5 ms de
  física); com evento e jogador protegido, nenhum quadro acima do ritmo do tick. Iniciar um evento: 6–15 ms; 1º quadro do evento: um soluço único
  de 42 ms (Javali-Rei) a 72 ms (Estouro), da ordem do teleporte para a ilha (56 ms). Os picos de 67–150 ms das primeiras medições eram o
  JOGADOR MORRENDO (nível 1) e renascendo na outra ilha. **Gatilho:** se o playtest sentir o soluço do Estouro, espalhar a criação dos 6 bichos
  em quadros. FPS de GPU **não medido**: a NVIDIA está com driver × biblioteca descasados (precisa reiniciar) e a tela oculta não apresenta na Intel.
- **Capturas revistas:** fauna, Javali-Rei (faixa + farol) e Matilha leem bem; o Estouro ficou com a câmera longe (bichos pequenos).
  Crocodilos nível 41 aparecem junto da clareira da Matilha (área antiga do rio) — decisão de balanceamento do dono.
- **Sons:** uivo do Lobo-Alfa (`entity.wolf.howl`, tom 0,85) junto do clipe `howl`; rugido do Javali-Rei (`entity.hoglin.angry`, tom
  0,6–0,7) ao descer e a cada investida. Vanilla do Minecraft local, pelo extrator oficial (`extrair_sons_minecraft.py`, EXTRAS; .ogg fora do
  git) e `EventosDaDawn.som` → `McVisual.som`. Teste confere que o emissor toca; **ninguém ouviu ainda** (headless). Convidado do co-op não ouve.
- **Falta:** playtest (sensação da investida, ritmo da agenda 30 s/40 %, dificuldade dos lobos à noite), ouvir uivo/rugido (tom/volume), aprovação visual do dono, FPS de GPU (reiniciar para a NVIDIA voltar; medir na tela real com o dono).

- **04/12 — crocodilos afastados (decisão do dono):** a área antiga (−25,−118; 60×40) cobria a clareira da Matilha (0,−115).
  Agora (−80,−125; 40×30), a 60 m. Regerado só esse item do mapa (diff: 1 peça). `test_eventos_dawn` vigia a distância (≥ 40 m).
  Fechamento da meta: o dono vai jogar a Dawn e avisar (aprovação visual + playtest pendentes).
