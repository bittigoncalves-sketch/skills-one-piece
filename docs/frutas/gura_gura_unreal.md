# Gura Gura no Mi — remake no Unreal (30/11/2026)

> Projeto: `~/dev/unreal-akuma` (módulo `Akuma`). A Gura Gura do Godot (`gura_gura.md`) é a versão ANTIGA da arena; este é o remake do kit canônico, aprovado pelo dono em 30/11/2026. Histórico e armadilhas: `~/dev/unreal-akuma/Scripts/PLANO.md`.

## Kit (números em `Source/Akuma/GuraRules.h`)
| Tecla | Técnica | O que faz | Números |
|---|---|---|---|
| Z | **Hakua** | soco reto que racha o AR: leque à frente, quebra de vidro pendurada na ponta do punho | 15 m, dano 30, lança para o alto, preso 0,4 s |
| X | **Kaishin** | ESFERA de vidro disparada; explode no 1º alvo (ou no fim) | 32 m, dano 25, raio da explosão 3,2 m |
| C | **Shingen no Ichigeki** | gancho de contato; bolha de vibração | raio 5,2 m (dobrado), dano 55, lança alto |
| V | **Shima Yurashi** | terremoto de área: joga para o alto e destrói blocos do chão | raio 15 m, 5 s, 6 por tique (teto 40), até 24 blocos |
Passiva **Homem-Tremor**: quem apanha treme (câmera) e fica preso 0,4 s. Tudo SEGURA (apertar carrega, soltar dispara). Cooldowns 4/10/8/22 s, custos 20/40/35/50.

## Estilo
- **Tudo branco** (pedido do dono). Cada golpe tem animação própria do corpo (6 poses) e o impacto sai 0,09–0,25 s depois de soltar, casando com o punho.
- Ao lançar: som de **vidro quebrando** e **trinca na tela** (clarão, vidro rachado com tranco, separação cromática vermelho/azul, fade; só o dono vê).

## Como rodar e testar
- Jogar: atalho "Akuma (Unreal)" na área de trabalho (`Scripts/jogar_com_gdb.sh`); F troca de fruta (Magu → Suna → Hie → Gura).
- Testes: `bash Scripts/rodar_testes.sh` (33/33; **não rodar com o jogo aberto**, disputa a CPU), `bash Scripts/rodar_rede.sh` (17/17, inclui a Gura), `-GuraView [-NoScreenCrack] [-NoShots]` para capturas/medição.
- Arte/áudio ainda PROVISÓRIOS por código (`gerar_texturas_gura.py`, `gerar_audio_gura.py`, `configurar_gura.py`); as imagens HD do Codex (pedido #432) substituirão os PNG com os mesmos nomes.

## Pendências
imagens HD do Codex; aprovação do dono (visual, sons, ritmo); crash reportado em 30/11 sem causa confirmada (mitigação: pré-carga; `jogar_com_gdb.sh` grava a pilha se repetir); a Gura em rede foi testada sem medir o DANO e sem perda de pacotes.

## Sensação de impacto no Godot (01/12/2026)
O porte estava sem partes do Unreal; agora tem:
- **Trinca na tela** (`src/combat/gura/gura_trinca.gd`, textura `gura_tela_trinca_1024`): clarão branco 0,07 s, vidro com tranco 1,12→1,0, separação cromática vermelho/azul, fade; só quem lança vê (servidor e cliente). Substitui o `ScreenShatterFX` genérico.
- **Som de vidro** (`gura_vidro`) ao lançar QUALQUER golpe, também nos clientes (o evento remoto "soltar" não tocava som), além do som próprio de cada golpe e do estalo nos blocos quebrados.
- **Tremor** (`GuraTremor.perto`): câmera do jogador local treme no impacto do Z/X/C, na explosão do X e a cada tique do V (some com a distância); quem apanha treme mais forte (0,16).
- **Quebra de blocos:** blocos do V viram pedras da COR do bloco que saltam e caem + cacos + estalo, no servidor e nos clientes; X e C levantam pedras do chão sem remover o bloco.
- Teste: `test_gura_unreal_jogo` 41/41 (parte visual só por captura: `art_src/validation/gura_unreal_2026-11-30/Z_camera_trinca_01-12.png`). **Validado em jogo renderizado** (`tools/dev_tests/captura_gura_blocos.gd`, grade voxel real com terra/areia/pedra, weston+Vulkan): 24 blocos quebrados, pedras cúbicas da cor do bloco no ar (`V_blocos_reais_01-12.png`), até 9 `AudioStreamPlayer3D` ativos durante o V (1 `gura_vidro` ao lançar, 5–8 com os blocos). Não validado: som AUDÍVEL (a captura roda sem saída de áudio real; só confirma que os players tocam), playtest em dois processos.
- Armadilha: referenciar `GuraTremor` estaticamente num teste `-s` compila o `Player.gd` antes dos autoloads (erro `FruitNet`); usar `load()`.
- **Tremor medido no jogo renderizado** (`captura_gura_blocos.gd`, `h_offset`/`v_offset` da câmera do jogador): máximo 0,049 m no Z e 0,182 m no V (base 0).
- **Poses de carga próprias (01/12/2026):** `gura_z_prep`, `gura_x_prep`, `gura_c_prep` em `src/anim/GuraPoses.gd` (traduzidas de `GuraZPrep/XPrep/CPrep` do Unreal para as convenções do rig; entram em 0,25 s e seguram com tremor). Antes Z, X e C usavam todas `gura_x_charge` (a da Gura antiga). Capturas `carga_{Z,X,C}_pose_01-12.png`; conferidas a olho, sem medição numérica (os ângulos são tradução, não calibração). A pose do GOLPE segue sendo a da Gura antiga (`gura_z_soco`, `gura_x_arremesso`, `gura_c_kabutsuchi`, `gura_v_tpose`).
- **Sonda de rede com 2 processos (01/12/2026):** `tools/dev_tests/net_historia_gura_{host,client}_probe.gd` (`SOP_TECLA=Z|X|C|V` nos DOIS processos; host primeiro). O convidado pede a técnica; o host confere DANO real num anel de inimigos e, no V, os blocos quebrados; o cliente confere as cópias visuais (`GuraEfeito`) e, no V, os blocos que somem no mundo DELE. Resultados: Z 540, X 200, C 1155 de dano, 0 falhas; V 2880 de dano, 24 blocos quebrados no servidor e 24 no cliente, 0 falhas; V sob 150 ms ± 60 / 10 % de perda (proxy `tools/rede/proxy_udp_simulado.py`, ainda não versionado): 24/24, 0 falhas. Limites: headless (não valida trinca de tela, som nem partículas no cliente), loopback, mapa de teste.
- Armadilha da sonda: o convidado tem o terreno REAL (12 grades); o evento "bloco" quebra na grade que contém a célula, então a sonda mede o mundo todo dele, não uma placa de teste. E `SOP_TECLA` precisa estar nos dois lados (sem ele o host roda Z). Não usar `pkill -f` com o nome da sonda no mesmo comando (mata o shell).
- **Mixagem de áudio medida no jogo renderizado** (`tools/dev_tests/captura_gura_audio.gd`, `AudioEffectCapture` no bus Master, `--audio-driver Dummy`): silêncio de base pico 0,0; durante o golpe Z pico 0,93 / RMS 0,09 e V pico 0,94 / RMS 0,36. A 1ª medição deu pico 1,08 no Z (clipando, sons empilhados); baixei o som do golpe para -5 dB, o estalo de vidro para -8 dB e o dos blocos para -14 dB. Prova que há sinal real saindo do motor e que não clipa; NÃO prova que o som é bom: só o dono ouvindo.

## Mira em 3D, V colado ao solo e quadrados do chão (01/12/2026, pedido do dono)
- **Z/X/C em 3D:** `GuraGura.direcao()` não zera mais o Y (a mira real é `ControladorFrutaMinePiece.olhar()`, até o ponto mirado) e o servidor aceita a mira 3D do convidado. Z: leque em cone 3D (`GuraRegras.no_leque`, alvo medido peito→centro do corpo); X: a esfera voa na direção 3D e EXPLODE ao bater no chão/parede (raio na camada do mundo) além de em alvo; C: bolha no ponto 3D à frente. Testes: Z e X a 60° para cima acertam o alvo no ar e não o da horizontal; X para baixo explode no chão. O V segue horizontal.
- **V sempre em contato com o solo:** ancora no chão sob o conjurador por raio vertical (`GuraVisual.chao`), mesmo se ele estiver no ar (teste: efeito y=0,05 com jogador a 2,26 m); ao SEGURAR o V só a horizontal para (o corpo cai até o chão, sem flutuar; Z/X/C seguram no lugar); a onda é `GuraOndaSolo` (faixa em anel que reamostra a altura do chão sob cada ponto a cada quadro, no lugar do disco chato); as rachaduras assentam na altura do terreno.
- **Quadrados saindo do solo no V:** `GuraEfeito._brotar` (14 no impacto e 10 por tique de 0,5 s): cubos que sobem, giram e caem, na cor do terreno do ponto. Capturas em terreno com colinas: `art_src/validation/gura_unreal_2026-11-30/V_colinas_01-12.png`, `Z_para_cima_01-12.png`.
- Validação: `test_gura_unreal_jogo` 54/54; sondas de 2 processos Z e V 0 falhas (V 24/24 blocos nos dois lados); `test_compila` 11 (baseline). Limites: a onda foi conferida a olho (faixa discreta, opacidade aumentada depois), não medida; o X/Z para cima/baixo só foi exercitado com efeitos criados no teste (a mira real vem da câmera e não foi exercida em jogo); cada raio vertical da onda custa ~36 por quadro por onda (até 2 ondas ao mesmo tempo), sem medição de FPS.

## PRÓXIMO PASSO (anotado a pedido do dono em 01/12/2026, 20:33)
Ao fim das modificações em andamento (V colado ao solo, quadrados saindo do chão no V, Z/X/C mirados em 3D), **o próximo trabalho é a INTERAÇÃO DA GURA GURA COM O MAPA e a LIBERAÇÃO DE PARTÍCULAS** (o dono não detalhou ainda: perguntar o alcance — quais golpes quebram/afetam o quê no mapa real, e que partículas liberar — antes de implementar). Hoje só o V quebra blocos (teto de 24); Z/X/C só levantam pedras visuais do chão.

