# Variantes de pirata/marinheiro/bandido, tamanho e mosquete — 26/11/2026

> **CORREÇÃO 22:00 (bug do dono: "os inimigos ainda estão menores que o jogador").** Minha 1ª medição usou como "jogador" o corpo de NPC de 1,512 m. No Modo História o jogador é escalado para **2,05 m** (`EscalaDoJogador`, ×1,367; `ModoHistoria.colocar_civil`). Por isso inimigos (1,56 m) e NPCs (1,5 m) ficavam ~25 % menores. Agora: inimigos humanoides = 2,05 m (mulheres ×0,96), NPCs de vila e tripulantes/cozinheiros na mesma escala (exceção: rig próprio, Barba Negra). Fonte única: `src/historia/escala_do_jogador.gd` (sem autoload, lida por testes `--script`). Onde abaixo estiver "1,56 m / 1,512 m", leia 2,05 m / 2,067 m. Fotos refeitas com as texturas finais.

Pedido do dono: acertar o tamanho de NPCs e inimigos base (marinha e piratas) em relação ao jogador; 5 variações (3 M + 2 F) para pirata, marinheiro e bandido (o bandido ELIMINA a variante antiga); espada e mosquete próprios para o bandido, com recarga e animação de recarga. Codex faz as imagens, Claude o código. Respostas do dono: trocar o bandido do mapa E o da raid; 1 atirador por sexo.

| Item | Onde |
|---|---|
| Tamanho | `PersonagemMinePiece.ALTURA_DO_HUMANOIDE` 1,56 m (1,03× o jogador de 1,512 m; mulheres ×0,96). A escala sai da altura REAL do .glb (`altura_natural_do_modelo`); cápsula, hurtbox, plaqueta e XP flutuante usam `altura_base`. Antes: escala fixa 0,75 deixava o modelo em 1,6 m e a cápsula em 1,35 m (cabeça fora da caixa de acerto). |
| 15 corpos | `tools/mine_piece/variantes_humanoides.py` → `mapas/modelos/pi_<ficha>_<m1..m3|f1|f2>.glb`; textura do Codex em `art_src/reconstrucao/texturas/<id>.png` (128×128, 15/15 aplicadas). Escolha: `VariantesDeHumanoide` (semente fixa = mesmo corpo; peça do mapa usa o hash do id). |
| Bandido | O boneco "Base com roupa" (`NinhoDeInimigo`/`RoupaDeBandido`) está DESLIGADO (`NinhoDeInimigo.bandido_antigo_ativo = false`); a peça "bandido" do mapa vira `PersonagemMinePiece` ficha `bandit` (`PersonagensEastBlue`); a raid de Higuma já usa a ficha. XP/missão em `ModoHistoria._ao_derrotar_personagem_east_blue`. |
| Armas | Terçado curvo enferrujado (m1, m2, f1) e mosquete (m3, f2) como cubos próprios no osso `itemMainHand`. |
| Mosquete | `src/historia/bandidos/atirador_de_mosquete.gd`: mira 0,6 s → tiro (12 de dano, 85 m/s, alcance 42 m) → recarga 2,4 s (clipe `mosquete/recarregar`, `animacao_do_mosquete.gd`); intervalo mínimo 3,0 s; mantém 10–26 m; bala não acerta o bando. |
| Teste | `tools/dev_tests/test_variantes_humanoides.gd` 943/943; foto: `art_src/validation/variantes_humanoides/` (`tools/mine_piece/capturar_variantes.gd`). |

## Decisões
- Escala por medida do modelo (não por constante): novas variantes entram sem recalibrar. Risco: modelo sem .glb cai em 0,75.
- Valores do mosquete (dano, recarga) são escolha minha: GATILHO = ajustar no playtest.
- Bandido do mapa passa de 30 de vida para os 20 da ficha (e XP pela recompensa do mod). Código antigo mantido até aprovação visual (gatilho: apagar `RoupaDeBandido`).

## Validação visual (fotos reais do jogo, Vulkan por software; `tools/mine_piece/capturar_variantes_perto.gd`)
`art_src/validation/variantes_humanoides/perto_{pirate,marine,bandit}.png` (os 5 corpos de cada ficha) e `recarga_mosquete.png` (5 instantes da recarga). Ao fotografar apareceram e foram corrigidos DOIS bugs que o teste headless não via: (1) o clipe de recarga só tinha rotação e ZERAVA a posição do tronco/braços (o corpo afundava 0,5 m); (2) o item sorteado pelo mod no nascimento ficava duplicado por cima da arma própria (sabre vertical atravessando o chão) — `equipar_na_mao` ignora a mão principal nas variantes. Tamanho: o corpo fica da altura do jogador de referência nas fotos.

## Falhas fora do escopo
`test_ilhas_mine_piece` é instável (46/47 e 47/47 em duas rodadas seguidas: "jogador apoiado no convés", física); `test_formas_gigantes_mine_piece` (fundo da cápsula do JOGADOR) já falhava no HEAD (ver `ALIADOS_E_ARMEIRO_26_11.md`).

## Não validado
Playtest humano (sensação do tiro/recarga em combate, valores de dano e recarga) e aprovação do dono sobre as texturas do Codex.
