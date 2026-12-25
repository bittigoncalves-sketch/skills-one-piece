# artista-vfx-stand — OCEAN MAN (Stand), 22/12/2026

## 1. Pedido
Stand `remaster/ocean_man` na loja de frutas ("OCEAN MAN (Stand)", topo, ícone, preço de teste), flutuando atrás do jogador, com Clique, Z, X,
C, V, F, G do README; paralisia nas janelas de `clipes.json` via `ReacaoDeGolpe`; indicação "ALVO PARALISADO"; troca de fruta limpa; co-op.

## 2. O que mudou
- Novos: `src/combat/akumas/golpes/frutas/ocean_man.gd`, `src/combat/akumas/ocean_man/{palco,guardiao,aviso_paralisado}.gd`,
  `tools/enxugar_ocean_man.py`, `tools/bake_ocean_man.gd`, `assets/animations/ocean_man/` (15 clipes), `assets/ui/frutas/ocean_man.png`,
  `tools/dev_tests/{test_ocean_man.gd,net_ocean_man_*_probe.gd,run_net_ocean_man.sh}`, `docs/frutas/OCEAN_MAN.md`.
- Ganchos: `perfil_de_frutas.gd:136,181,206,224`; `frutas_do_mod.gd:16`; `akuma_regras.gd:51,87,206`; `akuma_nativa.gd:32,49,129,226`;
  `golpe_base.gd:24,91`; `controlador.gd:648`.
- Fora do território (gancho mínimo): `src/ui/HistoriaHud.gd:926-930` (tecla G), `poder_da_fruta.gd:10` (cor), `.gitignore:87`.

## 3. Roteiro x jogo (arquivo `ocean_man.gd`; quadros a 30 q/s)
| Roteiro (README) | Jogo | Linha | Diferença / motivo |
|---|---|---|---|
| Clique: contatos 10,21,32,47; paralisia 10–55 | igual | 219, 238 | — |
| Clique: último marca e empurra; no ar derruba | 4º marca + empurra 2,5 m; no ar velocidade −14 | 238–243 | derrubada no ar NÃO VERIFICADA por teste |
| X: contatos 33,45,57; marca no 3º; paralisia 33–38, 45–50, 57–64 | igual (`TIROS`) | 248, 266 | tiro é linha instantânea no quadro do contato |
| Z: impacto 29, retém até 34, puxa; soco 56 só com marca; paralisia 29–62 / 29–54 | igual | 290–304 | — |
| Z: colisão no piso não paralisa | clipe `Z_Impacto_no_solo` sem alvo | 290 | — |
| C: aviso 2; marcado puxado até 19; punhos 24; elos 31; pulsos 42,56,70 | igual | 337–341 | — |
| C: paralisia 7–19 (só marcado) e 31–90 | igual; 31–90 também `PresoNoCombo` | 346, 359 | — |
| V: aviso 4, vórtice 25, punho 108, onda; paralisia 24–122 | arrasto e paralisia no 24; punho 108; onda 118 | 382–406 | arrasto 1 quadro antes para a janela começar no 24; raios no 47/76 são dano de apoio |
| F: avanço 7–34; impacto 19; paralisia 19–25 no marcado; 4,55 m | 5,0 m (4,55 x escala 1,1) | 469–474 | atravessa inimigos (exceção de colisão) |
| G: prancha 7, captura 54, transporte até 122, quebra 123; paralisia 54–122 | igual; ~8,8 m (7,99 x 1,1) | 504–515 | chefe não é carregado |
| Marca sozinha não paralisa | marca é só meta + insígnia | — | dura 10 s (o README deixa ao jogo) |
| "ALVO PARALISADO" + barra turquesa | texto pequeno + barra que encolhe, sobre o alvo | 161; `aviso_paralisado.gd` | só nas janelas das técnicas |
| Regra geral do dono (`ReacaoDeGolpe`) | todo dano também paralisa 0,45–0,8 s | `reacao_de_golpe.gd` | vale mesmo fora das janelas (ex.: C quadro 24) |
| Câmera de cinema | não | — | README: câmera só no Blender (som: seção 9) |
| Capitão (corpo, casaco, chapéu) | não; o jogador usa o próprio corpo com os gestos | `bake_ocean_man.gd` | pedido do dono |
| Efeitos em coordenadas fixas do ensaio | encurtam/esticam 0,45x–1,6x até o alvo travado | `ocean_man.gd:71,111` | mira dinâmica ficou a cargo do jogo (README) |

## 4. Provas
**`tools/dev_tests/testar.sh test_ocean_man` -> `=== ocean man: 85/85 ===`, saída 0, sem SCRIPT ERROR** (`.cache_testes/test_ocean_man.3a70d75ba105.log`):
- Loja: `1ª linha: OCEAN MAN (Stand) preço=1 imagem=res://assets/ui/frutas/ocean_man.png`; compra pelo `executar` da loja do vendedor.
- Comer, salvar, recarregar o Modo História do arquivo: fruta continua e o Stand volta (asserções em `test_ocean_man.gd`).
- Técnicas (dano / metros andados): M1 57, Z 105, X 102, C 94, V 160, F 35 / 5,0, G 220 / 13,7. Aviso aparece em M1, Z, X, C, V, G;
  F sem marca não paralisa nem avisa (esperado).
- Sem GLB (caminho falso): X dano 102; F dano 35, andou 5,4. Só X e F foram testados sem GLB.
- Custo (CPU headless): criar o palco 4,1 ms (439 nós, 417 malhas); passo 0,14 ms; pior passo de física por técnica 7,8–10,9 ms
  (é o quadro inteiro do jogo, não só o Stand; sem base de comparação).

**Co-op** (`sh tools/dev_tests/run_net_ocean_man.sh`, após as mudanças): host `0 falhas`, convidado `0 falhas` (vê o próprio Stand executar o X; X fere
102 no servidor). Só a tecla X.

**`testar.sh test_compila`**: saída 1, `13 scripts` não compilam (`.cache_testes/test_compila.5d3367fc4fd2.log:483-495`): `aposentados/`, `tools/anim_editor/`,
`RenderSkyProcedure.gd`, `test_animacao_npcs.gd`, `test_loja_frutas_precos.gd`. Nenhum é arquivo meu. Se já falhavam antes: NÃO VERIFICADO.

**Outros** (antes do aviso e do `_avanco`, não repetidos; regressão ampla é do `testador-qa`): `test_frutas_codex` 127/127 (uma rodada anterior deu 126/127,
`oto_oto Z` dano 0; causa NÃO VERIFICADA, intermitente), `test_akumas_nativas` 173/0, `test_teclas_do_mod` 8/0 (com um SCRIPT ERROR em
`ChangeTechniqueTestProcedure.gd:14`, que não toquei), `test_frutas_na_historia` saída 0.

**`test_loja_frutas_precos.gd` não compila** (linha 72 usa `SobrevivenciaHud.Y_DA_ARMADURA`, que não existe; nenhum dos dois é meu). Numa cópia temporária sem a linha 72: `LOJA E HUD: 383/397`.
As 14 falhas são todas `miniatura própria importada` (13 de outras frutas + `ocean_man`): nenhuma de preço (o teste usa `preco_de_teste=0`) nem de
compra. A de `ocean_man` é regra de nome do teste (linhas 44-49: fruta fora da arena tem de se chamar `_mine_piece.png`); o ícone existe, 128x128,
carregado por `test_ocean_man`. As outras 13: causa NÃO VERIFICADA.

## 5. Decisões
- G: só com esta fruta vai para a Onda Final; nas outras segue como "modo de batalha" (`teclas_do_mod.gd:12`).
- Alcances, dano, custo e recarga em `akuma_regras.gd:206` são PROVISÓRIOS (playtest).
- Stand parado a 20% de transparência para não tampar a câmera.

## 6. `assets/models/stands/ocean_man.glb` (fora do git)
20.554.040 bytes (`ls -la`); a pasta tem 23 MB com as texturas extraídas pelo import. Refazer: `python3 tools/enxugar_ocean_man.py` (precisa de
`numpy` e `Pillow`; o Python do sistema não tem `numpy`, usei um venv temporário) e importar com o Godot. Depende de `remaster/ocean_man/`,
que também não está no git. Sem o GLB: não há Stand nem efeitos; as técnicas ferem e o F/G avançam em reta (`ocean_man.gd` `_avanco`);
o G não carrega o alvo junto da crista (usa um ponto fixo a 6,2 m).

## 7. NÃO VERIFICADO / não feito
- Falta playtest: tamanho, transparência, oclusão da câmera, leitura do "ALVO PARALISADO" e painel da loja em tela (só os dados das linhas foram testados).
- Custo de GPU; co-op fora do X (inclusive G no convidado); chefes sob paralisia e puxão; clipes aéreos `_Ar` e a derrubada no ar.
- Prova "falha sem a mudança" via `copia_de_base.sh` não foi feita.
- Sem câmera de cinema (som feito em 23/12, seção 9). Números de dano/custo/recarga provisórios; revisar no primeiro playtest do dono.

## 8. Pedidos a outros agentes
- Dono de `test_loja_frutas_precos.gd` / `SobrevivenciaHud.gd`: resolver `Y_DA_ARMADURA` e aceitar `assets/ui/frutas/ocean_man.png` na checagem de miniatura.
- `testador-qa`: regressão ampla e `oto_oto Z` intermitente.
- Dono do repositório/integrador: decidir se `ocean_man.glb` entra no git (20,6 MB); `remaster/ocean_man/` está sem rastreio e o GLB de origem é
  ignorado por `remaster/ocean_man/.gitignore:2`, então sem guardar um dos dois a arte não se refaz em outra máquina.

## 9. Som (volta 1 do ciclo, 23/12/2026)
- **Pedido:** som em Clique, Z, X, C, V, F, G no quadro do contato. ✔ nas sete (tabela em `docs/frutas/OCEAN_MAN.md`, seção Som).
- **Novos:** `src/combat/akumas/ocean_man/sons.gd` (roteiro + tocadores), `tools/audio/gerar_sons_ocean_man.py`, 20 WAVs em `assets/audio/frutas_codex/ocean_man/` (1,8 MB).
  **Ganchos:** `ocean_man.gd` (cria os sons no `_montar`, `sons.passo()` após os eventos, `acertar` avisa o contato); casos em `test_ocean_man.gd`;
  fora do território, mínimo: `net_coop_base.gd` (`sons`, `vozes`) e `net_coop_host_probe.gd` (2 verificações).
- **Origem:** o Codex só tem `remaster/ocean_man/trailer/mare.wav` (trilha contínua, com percussão e baixo): não usada. Tudo é síntese própria, sem nada do mod.
- **Medida** (`gerar_sons_ocean_man.py --medir`): arquivos com pico −3,7 dBFS; técnica inteira com pico −3,5 a −5,5 e média −17,0 a −20,3 dB.
  Outras frutas do Codex: pico −1,1 a −4,2, média −14,7 a −21,9. Ataque dos contatos 0,3 a 4,3 ms; som e dano saem no mesmo passo de física.
- **Provas:** `test_ocean_man` 125/125; sem a mudança 98/124; com tocadores soltos na cena e sem teto, 122/125 (cancelar, trocar e teto falham).
  Co-op `ocean`: 0 falhas nos dois processos, mesmos sons na mesma ordem em 14 de 14. Guardado em `docs/agentes/provas/ocean_man_som.txt`.
- **Decisões:** contato no vazio soa 6 dB mais fraco; 8 vozes por jogador; o som termina com o golpe (nas outras frutas a cauda fica solta na cena).
- **NÃO VERIFICADO:** ninguém ouviu. Timbre, volume relativo ao resto do jogo, cansaço do clique e sensação de distância dependem do dono.
  Soma com sons de fora da fruta (dano, música) não foi medida: o projeto não tem limitador no barramento Master.
