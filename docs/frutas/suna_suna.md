# Suna Suna no Mi — no Modo História (29/11/2026)

**Estado:** no Modo História a Suna é a versão nova (`src/combat/suna/`), recriada a partir da feita na Unity (`~/dev/unity-suna-suna`, plano em `Docs/PLANO.md`).
A Suna ANTIGA da arena (`SandFX`, `SandTornado`, `Tumbleweed`, entradas em `Balance`/`SkillSystem`/`FruitPassiveSystem`) continua só na arena; gatilho para apagar: quando o dono decidir tirar a Suna da arena.

Todas as teclas SEGURAM: apertar carrega (corpo preso, só a mira gira, o efeito aparece parado); soltar dispara (energia e recarga ao soltar); 10 s segurando dispara sozinho.

| Tecla | Técnica | Efeito | Custo / recarga |
|---|---|---|---|
| Z | Desert Spada | chifre de areia enterrado corre 18 m e ERGUE quem está no caminho | 60 / 5 s |
| X | Sables | tornado no ponto mirado: suga, levanta, fere em tiques (teto) e atira no fim | 100 / 12 s |
| C | Desert Girasole | areia movediça 6 s: puxa, deixa lento, drena energia | 90 / 14 s |
| V | Ground Secco | jogador se ajoelha; onda a 20 m; chão rachado; "seco" = lento + dano contínuo | 140 / 20 s |

Passiva Drenagem Desértica: cura 12 % do dano e drena 10 % do dano em energia do alvo.
Números em `SunaRegras` (dano em escala da história, **provisório**: Z 55, X 10/tique teto 72, C 6/tique teto 66, V 4/tique teto 64; `DanoDaHistoria.fator` 0,5 vale por cima).
Rede: servidor roda tudo e dá todo o dano; `mostrar_suna` + `_suna_remota` (reliable) e `_suna_mira_remota` (unreliable) desenham cópias sem dano.
Artes (Codex): `assets/suna/texturas/` (6 texturas + flipbook de poeira 4x4) e `assets/suna/icones/` (4 técnicas + status ressecado; **ainda não ligados ao HUD do Godot**, gatilho: quando o dono aprovar o kit no jogo).

Testes: `test_suna_nova.gd` (24), `test_suna_suna_jogo.gd` (48), captura real `captura_suna_nova.gd` (weston). Sem playtest humano; sem sons; sem sonda de 2 processos.


## Atualização 30/11/2026 — Suna final (portada do projeto Unreal `~/dev/unreal-akuma`)
Pedidos do dono jogando o Unreal, agora também aqui no Godot (modelos do Blender em `assets/suna/modelos/*.glb`, sons sintéticos em `assets/suna/audio/` gerados por `~/dev/unreal-akuma/Scripts/gerar_audio_suna.py`):
- **Z no chão:** lâmina de areia FINA e curva que corre rente ao chão e CORTA os blocos à frente (até `Z_CORTE_MAX` = 12 por golpe; `SunaLamina._cortar`). **Z no ar:** bala de areia supercomprimida (`SunaBala`): explode por proximidade (1,8 m) ou ao bater em bloco, dano 30 em 3,2 m, 60 grãos.
- **X:** areia sobe em espiral pela base do tornado; tremor leve ao soltar.
- **C:** raio DOBRADO (11,2 m); quem entra fica preso no lugar (sem andar para os lados, `meta suna_afundado`), grãos sobem do poço. No Godot os inimigos não pulam, então o "3 pulos para sair" do Unreal só vale ao jogador; aqui o poço NÃO afunda visualmente o corpo nem puxa mais (gatilho: se o dono quiser o afundar visível dos inimigos, mover o nó visual do corpo).
- **V:** os blocos da superfície na área da onda viram AREIA conforme ela avança e voltam em `V_AREIA_VOLTA` = 40 s (0 = permanente; decisão minha); jatos de areia na frente da onda; TREMOR de câmera (`SunaSuna.tremer`, 0,14 m por 1,1 s).
- Sons por técnica; poeira animada do Codex nos estouros.
Testes: `test_suna_nova` (24), `test_suna_suna_jogo` (59, usa uma `GradeVoxel` de teste de 21×21 células; uma maior deixa o teste lento), regressão `test_magu_magu_jogo` (69) e `test_compila` (mesmos 11 de antes). Captura real: `captura_suna_nova.gd` (weston).
Falta: playtest do dono no Godot (não abri janela), a bala só foi vista de longe, sons nunca ouvidos, rede com 2 processos.

## Ajuste 06/12/2026
X sugar e carregar (tornado leva o alvo ~3,2 m do chão). C sem knockback e sugando ao centro (`SunaAcerto.ferir_sem_empurrao`, `sugar_ao_centro`). `test_suna_suna_jogo` 62/0.
