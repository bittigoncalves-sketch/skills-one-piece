# Vila da Ilha Inicial em bairros + casas voxel com interior (26/11/2026)

Meta do dono: pré-selecionar **masculino** na criação do personagem; criar **casas voxel com interior**; reestruturar a vila em **bairros**. Divisão: Codex = imagens/texturas de referência
(`art_src/references/vila_inicial_codex/`, `assets/textures/vila_inicial/`); Claude = Blender (via MCP) e código. Respostas do dono: vila = Ilha Inicial; interiores = **entrar a pé pela porta** (sem cena separada).

## O que existe
| Peça | Onde |
|---|---|
| Masculino pré-selecionado | `src/ui/escolha_corpo_historia.gd` (`_selecionado` abre em `TIPOS[0]`); teste `test_escolha_de_corpo` 27/27 |
| 10 modelos voxel (5 prédios com interior, poço, poste, cerca, placa, barraca) | `tools/blender/casas_vila.py` → `mapas/modelos/vila_*.glb` (fontes `.blend` em `art_src/blender/vila_inicial/`) |
| Colisão | objeto `Colisao` dentro do GLB (caixas): vãos de porta/janela, piso, laje, degraus, móveis grandes |
| Registro no catálogo | `tools/mapa_ilha/registrar_casas_vila.gd` |
| Layout e aplicação | `tools/mapa_ilha/layout_vila.gd` + `reorganizar_vila.gd` (`--seco` simula; faz backup em `art_src/backups/mapa_historia/`) |
| Testes | `test_casas_voxel_interior` 17/17, `test_vila_bairros` 16/16 |

Reproduzir: Blender (`exec` de `casas_vila.py` no Blender vivo ou `blender -b --python`), depois `registrar_casas_vila.gd`, depois `reorganizar_vila.gd`.

## Bairros (ruas = estradas que já existem no relevo)
- **Praça** (140, 20): `town_center` preservado, poço, 5 postes, 4 bancos.
- **Comercial** (Rua do Porto, leste + praça): estalagem, ferraria (`vila_ferraria_1`, âncora do NPC ferreiro), feira (barraca da cozinheira preservada + 2 barracas novas).
- **Residencial** (Rua do Sul, sudoeste): 6 casas (média/pequena/sobrado) em duas fileiras voltadas para a rua.
- **Cívico** (Rua Norte, rumo às fazendas): templo preservado + 5 casas.
- Preservados e não tocados: NPCs soltos, guarda dos bandidos, fazendas, porto, relevo.

## Decisões (benefício / custo / risco / gatilho)
1. **Colisão = malha `Colisao` de caixas** (não V-HACD): V-HACD fecharia o interior. Custo: caixas à mão; risco: móvel mal colocado bloqueia (já pegou uma cômoda sobre a escada). Gatilho: mais de ~15 modelos com interior → gerar caixas por regra.
2. **Escada 0,225 × 0,40** (térreo do sobrado 2,4 m): a escada de 0,27 × 0,40 travava a cápsula do jogador (medido). Mantém `SubirDegrau` intacto.
3. **Mapa editado por ferramenta cirúrgica**, não pelo gerador da ilha (que apagaria edições do dono).
4. **Ferreiro**: o NPC passou a se ancorar em `vila_ferraria` (também aceita `blacksmith`); o teste `test_centro_treino_mapa` agora espera `vila_ferraria_1`.
5. `vila_cerca` está no catálogo mas não foi usada no layout (YAGNI); usar quando o dono pedir divisórias físicas.

## Não validado / limitações
- **Validação visual no jogo (26/11/2026):** `art_src/validation/vila_inicial/jogo/` tem fotos REAIS do jogo (`capturar_ilha.gd`) renderizadas num display invisível, sem janela na tela do usuário: `weston --backend=headless --socket=wl-captura`, `WAYLAND_DISPLAY=wl-captura Xwayland :98`, e `DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 --script tools/mapa_ilha/capturar_ilha.gd` (Vulkan por software, ~9 min; o script grava em `art_src/validation/mapa_ilha/`, que é versionada: copiar as fotos e `git checkout` a pasta). **Interiores no jogo:** `art_src/validation/vila_inicial/jogo_interior/` (7 fotos de `tools/mapa_ilha/capturar_interiores_vila.gd`, mesmo método): móveis, escadas, divisórias, texturas do Codex e lampiões acesos aparecem; o interior é mais escuro que o exterior (o sol não entra, só os emissivos e a luz ambiente) mas legível. A mancha verde translúcida das primeiras fotos eram os volumes `area_animais` (só existem no editor; o jogo os esconde em `populacao_de_animais.gd`): os dois scripts de captura agora os escondem e as fotos de interior foram refeitas, limpas. As fotos de EXTERIOR em `jogo/` são anteriores a essa correção e ainda mostram a mancha (refazer com `capturar_ilha.gd`, ~9 min). Falta só o playtest humano.
- Estalagem agora tem 2 andares (salão, cozinha, escada pela parede direita e 3 quartos em cima); `test_casas_voxel_interior` sobe a escada dela e a do sobrado andando (19/19). Móveis das referências do Codex foram simplificados.
- Prévias do Blender em `art_src/validation/vila_inicial/casas/` (parte gerada antes de a cor de material entrar na prévia; as texturas do Codex entram no GLB).
- Bateria relacionada (`./validar.sh mapa corpo npc entrada vila casas ilha jornada customiz`, 35 testes): 26 passaram, 9 falharam. Corrigi os que eram meus (testes que codificavam "nada pré-selecionado", "vila >= 30 peças só no grupo `vila`" e "5 construções com colisão em partes"; plano B do ferreiro em `inicio_da_jornada.gd`). Hoje `test_corpo_historia` 168/168, `test_centro_treino_mapa` 24/24.
- **Comparação com HEAD limpo (26/11/2026, mudanças rastreadas guardadas com `git stash`):** 7 das 8 falhas restantes aparecem IGUAIS sem as minhas mudanças, portanto são anteriores: `test_barcos_guardados_mapa`, `test_editor_mapa`, `test_frutas_acertam_npcs`, `test_ilha_east_blue`, `test_ilhas_mine_piece`, `test_teste_de_ilha`, `test_treino_npc_no_mapa`.
- A 8ª, `test_ilha_inicial`, passava no HEAD e FALHOU com a vila nova: era regressão minha (o jogador subia no balcão de uma barraca a 38° da praça, perto do nascimento; havia também poste a ~2 m do nascimento e outro no leito da estrada Norte). Corrigido no layout e coberto por teste novo em `test_vila_bairros` (17/17); `test_ilha_inicial` 0 falhas em 5 execuções isoladas. Uma execução dentro do `validar.sh` falhou numa ponte distante (`ponte_rio_norte_morros`); depois passou em 3 execuções seguidas dentro do `validar.sh` (incluindo a final, 13/13 da bateria relacionada).

## Os 7 testes que já falhavam antes (corrigidos em 26/11/2026, a pedido do dono) — `validar.sh`: 21/21
- `test_barcos_guardados_mapa`: não compilava (`preload` → `camera_rig.gd` → autoload `ScreenFX`); agora `load` em tempo de execução. Regra real: só o barco ativo atraca (o teste esperava 3); progresso passado aos NPCs.
- `test_treino_npc_no_mapa`: missões ATUAIS (Barba Negra, 4 de macacos) entram na lista de permitidas.
- `test_ilhas_mine_piece`: 30 vendedores (a Ilha dos Macacos não tem lojas desde 22/11).
- `test_teste_de_ilha`: a 1ª morte abre a reanimação do coração; o teste a desliga (`ReanimacaoDoCoracao.habilitada = false`).
- `test_ilha_east_blue`: BUG REAL de jogo — os 11 piratas genéricos (`mp_pirate_pirate1..8`) sumiam do mapa desde a troca por arte própria (`pi_*`, 25/11): a ficha perdeu o índice das variantes. `dados_east_blue.gd` guarda `modelos_do_mod` e `personagens_east_blue.gd` usa o visual da ficha. 63/63 vivos.
- `test_frutas_acertam_npcs`: boneco e animal esquivam de disparos da Buki desde 22/11; o teste coloca a esquiva em recarga durante o golpe.
- `test_editor_mapa`: o clique de teste em y=20 caía num botão novo da barra (inseria uma esfera); agora y=9.
- Extra: `CharacterAnimator.gd` só toca o fallback `idle` se o clipe existir (era ruído de erro nos logs).

## Interação nas casas (27/11/2026) — portas, janelas, cadeiras e camas
Divisão: Codex = imagens/texturas (folhas e venezianas hoje usam `madeira`/`madeira_escura`; trocar a textura no `materiais()` do script); Claude = código.
- **Blender** (`tools/blender/casas_vila.py`): `parede()` registra todo vão de porta (2,4 m) e de janela (0,9 m); `pecas_moveis()` exporta no GLB `Porta_<i>_<p|n>`, `Janela_<i>_<a|b>_<p|n>` (origem = dobradiça; p/n = sentido do giro) e empties `Cama_<i>` / `Cadeira_<i>` (frente = cabeceira / rumo do olhar). A folha estática "aberta" saiu. Caixa e centro dos modelos não mudaram (só sha e triângulos no catálogo).
- **Godot**: `src/historia/casas/casas_interativas.gd` (portas 100° e venezianas 105° abrem a ≤3,3 m / 3,2 m e fecham a >4,3 m / 4,0 m, com faixa de altura para não abrir o andar errado; folhas sem colisão) e `assentos_das_casas.gd` (E senta/deita, E ou WASD/Espaço levanta; sem colisão enquanto sentado; levanta em lugar livre). Ganchos: `Player.assento` (4 pontos, como a montaria), meta `assento_pose` lida pelo `ProceduralAnimator`, pose em `src/anim/assento_poses.gd`. Ligado em `ModoHistoria` (`casas`, `_ligar_ilha`).
- **Testes**: `test_casas_interativas` 41/41 (casa média com Player real: abre/fecha, sentar, deitar, levantar, derrubar), `test_casas_no_mapa_real` (vila real: 13 portas, 83 janelas, 21 camas, 49 cadeiras). `test_casas_voxel_interior` 17+/ok, `test_vila_bairros`, `test_corpo_historia`, `test_ilha_inicial`, `test_npcs_e_lojas` seguem ok.
- **Não validado**: aparência no jogo (pose sentada/deitada, venezianas) — só medido por posições em teste headless; falta playtest humano/foto. Outros clientes não veem a pose (meta não replicada; gatilho: publicar `assento_pose` em `_etapa_publicar_rede`). NPCs/inimigos não abrem porta (o vão é livre). Deitar não cura.
- Fora do escopo/anterior: `test_agachar` falha como antes; `test_nado_montaria` falha em "invocar caranguejo" (companhia/pets, não tocados aqui; não comparado com HEAD limpo). Corrigi `ninho_de_inimigo.gd:86` (`p["modelo"]` → `p.get("modelo", "")`: erro de script em peça sem modelo, ex. caixa).

### Extensão (27/11/2026): mobília interativa
`objetos_das_casas.gd`: baú abre/fecha a tampa (`BauTampa_<i>`, 105°, vazio), lampião e lareira acendem/apagam uma OmniLight3D (some por distância, sem sombra), estante/barril/mesa examinam (mensagem). Marcadores `Bau_/Lampiao_/Lareira_/Estante_/Barril_/Mesa_<i>` no GLB. `test_casas_interativas` 63/63. Não interativos: forja, bigorna, balcão e demais peças fixas do mesmo mesh (parte da estrutura). Imagens (porta, veneziana, tampa) pedidas ao Codex em 27/11 (mensagem #288); aguardando entrega.

### Validação visual das casas interativas (27/11/2026)
Fotos reais em `art_src/validation/vila_inicial/jogo_interativo/` (script `tools/dev_tests/captura_casas_interativas.gd`; fica em `tools/dev_tests/` porque o jogo só pula a escolha de corpo para scripts desse caminho; roda com o display invisível descrito acima). Vistas: porta fechada, porta e veneziana abertas com o jogador na soleira, sentado numa cadeira junto à mesa, deitado na cama (de costas, cabeça na cabeceira), baú com a tampa aberta. Texturas do Codex (`porta_madeira`, `veneziana`, `bau_tampa`) com UV 0..1 por peça. Pendente: playtest humano em movimento, pose nos outros clientes.

### Escada com E e rede (27/11/2026)
- Decisão do dono (27/11): escada com E sobe/desce. Marcadores `Escada_b_<i>` (pé) e `Escada_t_<i>` (patamar) no chão livre ao lado da escada (sobrado e estalagem); `ObjetosDasCasas` teleporta ao outro mantendo a altura sobre o piso. Primeira versão pôs o pé dentro da parede da frente (falhou no teste de descer); corrigido.
- Pose nos outros clientes: `net_assento` / `net_assento_yaw` (Player.gd + Main.gd), `Player._apresentar_assento_remoto`.
- `test_casas_interativas` 78/78 (inclui andar com W real pela porta, escada, cópia remota). Estrutura (paredes, telhado, piso) segue sem interação própria, por escolha do dono.

### Passagem, fôlego e levantar (27/11/2026, pedidos do dono)
- **Passagem nos cômodos**: `test_passagem_casas` (grade 0,2 m, cápsula real r 0,5 / h 1,6, flood fill a partir da porta e do patamar da escada) lista bolsões fechados por móveis e móveis sem acesso. A casa pequena (mesa na linha da porta), a média (camas coladas na divisória, estante no corredor, mesa grande) e a estalagem (mesa da cozinha tapando a passagem da divisória) tinham bloqueios; layout ajustado no `casas_vila.py` sem mudar o tamanho dos modelos (as peças do mapa continuam com o mesmo `tamanho`). Resultado: 0 bolsões e 0 móveis inacessíveis nas 5 casas. Armadilha medida: cápsula centrada dentro de parede fina (trimesh) passa na consulta, então tiras de ≤3 células são ignoradas.
- **Levantar**: na cadeira volta ao MESMO lugar em que sentou; só se aí houver colisão (cadeira colada na mesa, ou a cama) vai ao primeiro ponto livre em volta, testado com a cápsula real do jogador.
- **Fôlego**: o vapor da boca (`BreathVFX`) fica desligado em primeira pessoa e volta em terceira.
- `test_casas_interativas` 82/82.
