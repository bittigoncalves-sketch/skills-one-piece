# LISTA 6: áreas vermelhas dos chefes, "Attack Telegraph" (pedido do dono, 24/12/2026, 08:06)

"Anotações para próximas tarefas". Está no jogo desde 24/12; falta o dono ver e jogar. O texto abaixo é o que o dono colou.
Situação: `[ ]` a fazer · `[~]` feito, falta playtest · `[x]` aprovado.

**Imagens de referência** (`remaster/imagens a contruir asset/`, chegaram às 08:08 de 24/12; somente leitura):

`bosses aprimoramento.png` (tudo em vermelho):
- 01 PISÃO (White Walkie): disco com anel interno, borda dupla clara, três marcas de garra no centro, terra e quadradinhos voando.
- 02 INVESTIDA (White Walkie): faixa com quatro setas largas em V apontando o avanço.
- 03 RUGIDO (White Walkie): cone com dois arcos internos, a onda saindo da boca.
- 04 GELO (Lapahn): disco com um floco de neve grande em blocos e losangos de cristal perto da borda.

`bosses aprimoramento multicor.png` (cor por perigo):
- 01 GARRADA (White Walkie, amarelo): meia-lua com quatro rasgos.
- 02 TREMOR (White Walkie, laranja): anel com o centro livre, rachaduras luminosas, pedras voando.
- 03 BOMBARDEIO (Lapahn, vermelho): três discos ao mesmo tempo, com setas para o centro e blocos de gelo caindo sobre cada um.
- 04 PRISÃO DE GELO (Lapahn, roxo): hexágono em grade com cristais nos seis cantos; prende.
- 05 REFÚGIO (Lapahn, azul): nevasca na arena inteira e uma cúpula com escudo onde o jogador fica a salvo.

Os golpes que faltavam entraram: Garrada, Tremor, Rugido e Inverno no White Walkie; Bombardeio, Prisão de Gelo e Nevasca com refúgio no Lapahn.
Formas novas no motor: meia-lua, hexágono, três discos no mesmo golpe e zona segura.

## 1. Melhorias visuais (manter a estética voxel)
- [~] Bordas luminosas: contorno vermelho-neon com linha interna mais clara.
- [~] Interior semitransparente: 20% a 35% de opacidade, com o terreno visível.
- [~] Partículas voxel: pequenos quadrados vermelhos flutuando nas extremidades.
- [~] Textura interna: linhas diagonais ou padrões geométricos discretos em movimento.
- [~] Gradiente: extremidades mais intensas e centro mais transparente.

## 2. Animação de carregamento (quanto falta para o ataque)
| Progresso | Efeito |
|---|---|
| 0% | aparece o contorno da área |
| 25% | começa o preenchimento interno |
| 50% | partículas começam a subir |
| 75% | bordas começam a pulsar |
| 90% | intensificação do brilho |
| 100% | flash branco e execução do ataque |

## 3. Por formato
| Ataque | Efeito |
|---|---|
| [~] Circular | anel interno expandindo até a borda externa |
| [~] Investida | setas animadas na direção do avanço |
| [~] Cone | ondas semicirculares da origem até a extremidade |
| [~] Queda aérea | círculos concêntricos e partículas descendo |
| [~] Terremoto | rachaduras luminosas se espalhando pelo chão |
| [~] Explosão | anéis pulsantes e energia acumulando no centro |

## 4. Identidade de cada chefe
- [~] **White Walkie:** marcas de garras dentro da área; pequenas pedras voxel levitando; rachaduras no chão durante o carregamento; setas agressivas nas investidas.
- [~] **Lapahn:** bordas com pequenos cristais vermelhos; flocos de neve pixelados; rachaduras de gelo luminosas; partículas congeladas antes do impacto.

## 5. Cores por nível de perigo
| Cor | Significado |
|---|---|
| Amarelo | ataque leve |
| Laranja | ataque médio |
| Vermelho | ataque pesado |
| Roxo | ataque especial ou controle |
| Preto com bordas vermelhas | ataque devastador |
| Azul | área de benefício ou proteção |

## Recomendação do texto
Combinar bordas duplas luminosas, preenchimento progressivo, partículas quadradas e símbolos por chefe. Indicadores acompanhando o relevo dos blocos, sem flutuar nem sumir em terreno irregular.

## Como ficou (24/12/2026)
- **Um lugar só:** `aviso_vermelho.gd` + `area_de_perigo.gdshader` + `fagulhas_de_perigo.gdshader` (pasta `src/historia/bosses/gorila_rei/`). A área é projetada no chão real, então acompanha degraus. Vale para feras, chefes, Gorila-rei, Javali-Rei, Buggy e técnicas dos inimigos fortes.
- **Co-op:** forma, lugar, cor e símbolo de cada área vão ao convidado, inclusive nos golpes de várias áreas.
- **Cor pelo dano (padrão nosso, fácil de mudar em `nivel_do_dano`):** feras e chefes: até 26 amarelo, 27 a 29 laranja, 30 a 33 vermelho, 34 ou mais preto com vermelho; golpe que prende é roxo. Inimigo comum: golpe básico amarelo; técnica até 10 amarelo, até 20 laranja, acima vermelho.
- **Isto troca a regra antiga "todo aviso é vermelho".** Continua valendo: todo golpe avisa, com no mínimo 0,6 s, e quem sai da área não se fere.

| Chefe | Golpe novo | Forma | Dano | Observação |
|---|---|---|---|---|
| White Walkie | Garrada | meia-lua | 26 | |
| White Walkie | Tremor | anel, centro livre | 29 | |
| White Walkie | Rugido | cone | 30 | |
| White Walkie | Inverno | disco grande | 35 | só com menos de 40% da vida |
| Lapahn | Bombardeio | três discos | 32 | |
| Lapahn | Prisão de Gelo | hexágono | 25 | prende 1,2 s |
| Lapahn | Nevasca | arena com refúgio azul | 35 | só com menos de 40% da vida; o refúgio nasce a até 6 m do alvo |

**Falta:** playtest do dono; medir na placa de vídeo dele várias áreas ao mesmo tempo; ver a área sobre grama e água.
