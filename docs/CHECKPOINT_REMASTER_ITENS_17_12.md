# Checkpoint — 17/12/2026: itens e assets do remaster no jogo

Pedido: levar os itens/assets do Codex (`remaster/`) para o jogo; armas e ferramentas substituem as existentes ou entram como novas; **não tocar no braquiossauro**.
Decisões do dono: galeão naval substitui o navio grande da Marinha; galeão pirata e navio creme à venda; espadas do Zoro = itens novos vendidos pelo mestre ferreiro + no modelo do Zoro.

| Origem | No jogo |
|---|---|
| ferro_01–04 | machado (também o da história), picareta, espada de ferro (também a espada da história), **pá (item novo, 60)** — agora aparecem na mão |
| fogo_01–03 | mosquete (bandidos e jogador), bola de ferro no canhão do Buggy, canhão no lugar do `ot_canhao_buggy` |
| espada_01–03 | Wado Ichimonji, Sandai Kitetsu, Enma (400 cada, mesmos golpes da espada da história) + cintura do Zoro |
| east_blue personagens | Buggy, Nami, Zoro (`pi_{buggy,nami,zoro}_ref.glb`) substituem os do mod |
| east_blue navios | `galeao_naval` (Shells Town), `galeao_pirata` e `navio_creme` (vendedor, 100 mil) |

Já estavam (16/12): piratas, marinheiros, navio básico, Dadan, Rika, Helmeppo.
Regerar: `blender -b --factory-startup -P tools/mine_piece/montar_remaster_itens.py`; personagens `montar_remaster_humanoide.py` (k=1,219, `sem-sabre`); navios `montar_remaster_navio.py`.

## Testado (headless)
`test_itens_remaster` 41/0 (novo), navios (base, colisão), vendedor de barcos, Shells/Orange Town, Buggy, trio, variantes 945/0, descarte, item no chão, clique de blocos, giro da espada, conversa com NPC.

## Falhas que ficaram (em áreas não alteradas; não confirmei no HEAD)
`test_compila` (86 erros: autoloads como ScreenFX/FruitNet/AudioManager em modo `-s`, `KitDoBuilder.ID_ESTILO_BASE`, `MainMenu` duplicado; nenhum aponta para arquivo desta entrega) e `test_machado_habilidades` (entra em laço pelo mesmo motivo de autoload), `test_espada_historia` (1: lâminas do Epic Fight em save antigo), `test_sem_espada_nem_machado` (1: missão de treino).

## NÃO visto no jogo
- Pose das ferramentas/mosquete na mão, mira do mosquete dos bandidos, personagens animados.
- Navios: navegação, convés/leme dos três (posições medidas pelo corte), tripulação do galeão naval.
- **Desempenho dos galeões** (~320 mil triângulos visíveis, 115–126 mil de colisão). GATILHO: se cair FPS, simplificar a colisão (só casco e conveses).
- O Buggy novo não tem as expressões de rosto do modelo antigo (eram textura do atlas do mod).
- Co-op: ferramenta na mão não replica.
- Preços (400, 60) e fichas dos navios são iniciais.
- Fora: `soru_soru` (VFX não exportam no GLB), `corpo_original`, braquiossauro.

## Braquiossauro e Buggy (17/12, segundo pedido)
- **Braquiossauro:** `assets/models/brachiosaurus/{hibrida,completa}.glb` + `src/minecraft/forma_braquiossauro.gd`. J: humano → híbrida → completa → humano (Shift+J inverso). Z/X/C/V tocam o clipe do Codex junto do golpe; dano e recarga inalterados; efeitos embutidos no GLB escondidos. Tamanhos: `ESCALA_HIBRIDA`/`ESCALA_COMPLETA`. Teste `test_braquiossauro_formas` 24/0.
  - Falta ver em tela. O C do Codex lança 3 mísseis; o jogo segue com 2. A forma não replica no co-op (limite do `FormaZoan`); a cápsula de colisão não cresce com o modelo.
- **Buggy de costas:** `objeto_de_cena` dava meia-volta também no cais/ringue. Lá usa `frente_em_menos_z`.
- **Suspeita anterior, não alterada:** nas cenas de ilha, `ArcoDeIlha._encarar` põe o +Z no alvo, mas os `mp_*.glb` olham para −Z (render no Blender): modelos do mod podem aparecer de costas nessas cenas.
- `test_golpes_proprios`: 3 falhas no Imu Z (arquivo não alterado).
