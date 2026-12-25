# OCEAN MAN (Stand) — Capitão das Marés (22/12/2026)

Entrega do Codex: `remaster/ocean_man` (só leitura). No jogo: loja de frutas, topo, **"OCEAN MAN (Stand)"**, preço de teste vigente
(`preco_de_teste`; com os preços normais vale o de fruta lendária). O jogador mantém o próprio corpo; o Stand flutua atrás, à ESQUERDA, e executa as técnicas.

**Revisão de 23/12/2026 (pedido do dono):** a fonte de trabalho passou a ser `art_src/ocean_man/` (cópia do gerador do Codex; o original em `remaster/` não muda).
Refazer: `blender -b --factory-startup -P art_src/ocean_man/fonte/gerar.py`, depois `medir.py`, `conferir_movimento.py` e `exportar.py` sobre o `.blend` novo,
`tools/enxugar_ocean_man.py`, `tools/bake_ocean_man.gd` e o `--import`. `OM_SO=C_` gera só um golpe, para ensaio. Os quadros abaixo são os de `art_src/ocean_man/clipes.json`.

## Peças
| Peça | Arquivo |
|---|---|
| GLB de jogo (sem o capitão, texturas 512 px, peças paradas fundidas) | `python3 tools/enxugar_ocean_man.py` → `assets/models/stands/ocean_man.glb` (fora do git; pede `numpy` e `Pillow`) |
| Gestos do jogador (juntas do capitão) | `tools/bake_ocean_man.gd` → `assets/animations/ocean_man/` |
| Palco (Stand + efeitos, encurta/estica até o alvo) | `src/combat/akumas/ocean_man/palco.gd` |
| Stand parado atrás do dono | `src/combat/akumas/ocean_man/guardiao.gd` |
| Sons (roteiro quadro × som × volume × lugar) | `src/combat/akumas/ocean_man/sons.gd` |
| WAVs (20 arquivos, 1,8 MB, mono 48 kHz) | `python3 -I tools/audio/gerar_sons_ocean_man.py` → `assets/audio/frutas_codex/ocean_man/`; depois `tools/dev_tests/godot_seguro.sh --import` |
| Fitas do C (texturas do pacote Free Trail3D Presets, Pixel Dreamer) | `ocean_man/fitas.gd` + `fita_de_soco.gdshader`; `assets/textures/terceiros/pd_trail3d/` (fora do git) |
| Socos do C (pacote Soundza) | `assets/audio/frutas_codex/ocean_man/tp_*.wav` (fora do git) |
| Técnicas | `src/combat/akumas/golpes/frutas/ocean_man.gd` |
| Números | `AkumaRegras.GOLPES["ocean_man"]` (provisórios) |
| Ícone | `assets/ui/frutas/ocean_man.png` (recorte de `previas/dupla.png`) |

## Técnicas (quadros a 30 q/s de `clipes.json`)
| Tecla | O que faz | Paralisia |
|---|---|---|
| Clique | 10 socos alternados, um a cada 3 quadros (12–39), como a metralhadora da Doll, e um pesado (48) que marca e empurra; mesma soma de dano dos 4 socos antigos | até o 56 |
| Z | clipe em 2×: âncora lançada reta, captura (14,5) e puxa (17); marcado leva soco (28) e perde a marca; sem alvo vai até 8 m e volta. Só desvia para quem está a até 15° da mira | até 31 (marcado) / 27 |
| X | clipe em 1,5×: 3 tiros (22, 30, 38); os canhões apontam para o inimigo mais perto da MIRA, até 14 m, e o acompanham; o 3º marca | 22–25, 30–33, 38–43 |
| C | **Metralhadora das Profundezas**: marcado é puxado (4), 24 socos (14–60) com fitas, final (72); mesma soma de dano da Prisão | até o 80 |
| V | vórtice de 7 m (era 5,5); arrasta (24), punho (108), expulsão (118). Quem entra no meio também é pego | 24–122 em todos; 46–116 imóvel (`PresoNoCombo`), menos chefe |
| F | **Corrente do Stand** (era Passagem das Marés): voo livre numa corrente d'água. Mouse+WASD, Espaço/Ctrl, Shift (14 → 25 m/s); F, clique ou técnica pousa. Atravessar fere 35 (de novo só após 2,5 s) | marcado: ~8 quadros |
| G | onda PILOTADA: corpo em cima da prancha (~2,2 m), 15 m/s (W 19,5; S 9), segue a mira (2,4 rad/s, A/D fecham a curva), 9 s de surfe; captura (40) desde o 24, quebra (180) no 123. G de novo ou parede quebram antes | da captura à quebra |

- **Marca da Maré:** dura 10 s, insígnia sobre o inimigo, sozinha não paralisa.
- **Paralisia:** `ReacaoDeGolpe.paralisar` (o alvo não age, mas é puxado). Durante a janela aparece sobre ele "ALVO PARALISADO" com a barra turquesa que
  encolhe (`ocean_man/aviso_paralisado.gd`).
- **Tecla G:** com esta fruta equipada o G é a Onda Final; nas outras continua sendo o modo de batalha do mod (`TeclasDoMod`). O "combo breaker"
  do `Player` (G enquanto atordoado) não foi mexido.
- **Mira:** trava no inimigo à frente (o marcado primeiro) e o palco encurta/estica entre 0,45× e 1,6× da cena de ensaio. No Clique e no C o Stand anda até o alvo; no X as peças giram para ele. F e G não esticam.
- **Trail3D não existe no Godot 4.6** (é do 4.8): as cenas do pacote não abrem; usamos as texturas e a fórmula da fita num shader próprio.

## Som (23/12/2026)
- **Origem:** síntese própria (só biblioteca padrão do Python), sem amostra de terceiros nem do mod, **exceto os `tp_*` do C** (pacote grátis da Soundza que o dono importou: uso livre no jogo, sem redistribuir os arquivos soltos). Do Codex só existe `remaster/ocean_man/trailer/mare.wav`, trilha
  contínua do trailer com percussão e baixo: não serve como efeito por golpe e não foi usada. Água = bolhas + jorro; peso = baque grave; âncora, correntes e elos = ferro.
- **Padrão das frutas do Codex:** `AudioStreamPlayer3D`, `unit_size` 14, barramento Master, pico do arquivo −3,7 dBFS.

| Tecla | Sons (quadro) |
|---|---|
| Clique | sopro (7, 42), punho nos 10 socos, punho pesado (48) |
| Z | corrente (8,5), âncora (14,5), puxão (17), soco no marcado (28) |
| X | canhão (14,7; 22,7; 30,7), jato no alvo (22, 30, 38) |
| C | sucção (4), sopro (11, 67), um soco por contato (3 amostras alternadas), final (72) |
| V | redemoinho (4 até o punho), sucção (24), correntes (47, 76), punho gigante (108), expulsão (118) |
| F | travessia (7 e a cada volta do laço), corte d'água (14 e em cada acerto) |
| G | onda (7 e a cada 2 voltas), captura em cada alvo, quebra (123) |

- **Lugar:** o contato soa no corpo atingido; sem acertar ninguém, na ponta do golpe e 6 dB mais fraco. Âncora saindo, travessia e onda seguem o dono.
- **Convidado:** cada peer toca os sons do golpe que ele mesmo desenha (o RPC do efeito visual); não há mensagem nova na rede.
- **Limites:** os tocadores são filhos do golpe (cancelar, trocar de fruta ou terminar cala tudo); 8 vozes por jogador, a mais velha sai.
- **Ajustar:** volume, tom, quadro e lugar no `ROTEIRO` de `sons.gd` (não precisa regerar); timbre no gerador. `--medir` compara com as outras frutas;
  `--medir --mistura PASTA` grava cada técnica inteira em WAV para ouvir fora do jogo.

## Fora do que o roteiro pede / não feito
- Sem a câmera de cinema do Blender.
- O casaco, o rosto e o chapéu do capitão não vão para o jogo (o jogador mantém o próprio corpo).
- O Stand coreografado fica ancorado onde a técnica começou; se o dono anda depois de solto (C), o Stand termina o gesto ali.

## Validação
- `tools/dev_tests/testar.sh test_ocean_man` (loja, compra, salvar/recarregar, técnicas, sem o GLB, custo de CPU, som por quadro, cancelamento, vozes).
- Sem o GLB (fora do git): sem Stand e sem efeitos; as técnicas ferem e o F/G avançam em reta.
- `tools/dev_tests/run_net_ocean_man.sh` (host + convidado).
- `tools/dev_tests/run_net_coop_reacao.sh ocean`: mesmos sons, na mesma ordem, no anfitrião e no convidado.
- **Falta:** **ouvir** (timbre, volume relativo e cansaço do clique só foram medidos por número), playtest, avaliação visual no jogo (tamanho/transparência do Stand, câmera), custo de quadro na GPU do dono.

## Clipes com laço (F e G)
`Pilotada` (em `ocean_man.gd`) toca entrada, laço de 44 quadros (F 20–64, G 72–116) e saída. Tudo que se mexe dentro do laço no Blender tem período de 44, 22 ou 14,67 quadros
(`onda_final.py`, `voo.py`): mudar uma frequência ali volta a dar tranco na emenda. O computador do dono move o corpo; os outros peers seguem posição e facing; o fim é do servidor.

## Textura quebrada do companheiro (corrigido em 23/12/2026)
`transparency = 0.2` em cada peça desligava a profundidade: peças internas por cima das externas. O companheiro agora é opaco. Teste headless não vê isso; use
`OM_SAIDA=<pasta> OM_CENAS="clipe:quadro:distância:ângulo" bash tools/dev_tests/run_captura_ocean_man.sh` (renderizador real, tela invisível).
