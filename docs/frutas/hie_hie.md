# Hie Hie no Mi — gelo (a ÚNICA Hie do jogo, 27/11/2026)

**Id:** `hie_hie` · **Tipo:** Logia · **Passiva:** speed_mod 1,15 (`FruitPassiveSystem`).
Plano, decisões e checkpoint: [`../HIE_HIE_NOVA_PLANO.md`](../HIE_HIE_NOVA_PLANO.md).

**Decisão do dono (27/11/2026):** a Hie recriada na Unreal (`~/dev/unreal-hie-hie`) é a única Hie do jogo. A da arena
(`IceFX`: Disparo/Iceberg/Investida/Ice Age, kit `Z_ice` do Builder), a "Mine Piece" (`hie_hie_mine_piece`, `mp_hie_*`)
e o executor do mod (`frutas_mine_piece/hie.gd`) **saíram**. A fruta **sai da arena** (só existe na história).
A bicicleta (F) **continua**.

## Como se usa: SEGURAR e SOLTAR (27/11/2026, pedido do dono)
Apertar Z/X/C/V **começa a segurar**: o corpo fica **paralisado até soltar** (também **no ar**, sem cair); só a direção (câmera) muda. **Soltar dispara** (a energia é cobrada e a recarga começa ao soltar). Apertar sem energia suficiente ou em recarga não segura. Enquanto uma está segurada, as outras não começam. Na **Ice Ball** a bola continua crescendo enquanto se segura (soltar antes = bola pequena); se a tecla nunca soltar (perdeu o foco), a trava solta sozinha em 5 s (`HieRegras.SEGURAR_MAXIMO`). Mecanismo: `HieHie.iniciar/soltar` + `ControladorFrutaDoMod.controla_movimento/velocidade` (velocidade ZERO).
**Knockback** (`HieRegras`): tridente 9 cada (os 5 somam), águia 20, Ice Ball 26 em cheio e 16 na onda do despedaço, mais 30% para cima; atordoamento 0,4 s.

## As quatro técnicas (Z X C V) — `src/combat/hie/`
| Tecla | Técnica | Efeito | Custo / recarga |
|---|---|---|---|
| **Z** | Tridentes | 5 tridentes lado a lado em arco, TODOS mirando o MESMO ponto (o do retículo); cada acerto: dano 30 + gelo 3,5 s | 60 · 3 s |
| **X** | Águia de Gelo | águia rente ao chão por 28 m: congela o CHÃO (faixa de 4,4 m, uma zona a cada 2 m) e o que acertar (dano 45, gelo 4 s) | 100 · 6 s |
| **C** | Ice Ball | o jogador ESTICA UM BRAÇO PARA CIMA e a bola azul nasce EM CIMA da mão (cresce em 0,6 s, longe do chão); é DISPARADA como projétil (quase reto, 26 m/s) no ponto mirado; ao atingir qualquer coisa SE DESPEDAÇA em 14 fragmentos e congela o local (blocos em 3,2 m; quem está perto leva metade do dano e 3 s de gelo; o acertado em cheio, dano 55 e 5 s) | 90 · 8 s |
| **V** | Ice Age | a onda de gelo cobre **25 m** em **0,35 s** (na hora do disparo) e dura 12 s; os BLOCOS viram BRANCO (tom claro) ou AZUL (tom escuro) e as **casas, árvores e pedras** (modelos do cenário) ganham gelo também; o **personagem ganha a textura de gelo** enquanto dura; quem pisa no chão congelado congela (4 s); quem está NO AR: deslocamento ×0,5 e gasto de energia ×2; o dono é imune; o chão degela 30 s depois | 160 · 25 s |

Números em `HieRegras` (`hie_regras.gd`, unidades em metros; dano na escala da história: inimigo 250 de vida = Unreal ×2,5).

## Onde mora
| arquivo | papel |
|---|---|
| `src/combat/hie/hie_hie.gd` | o controlador (nó filho do `ControladorFrutaDoMod`, como Ushi/Kira): custo, recarga, mira, HUD |
| `hie_regras.gd` | números e regras puras (posições dos tridentes, tom claro/escuro, raio da Ice Age) |
| `hie_tridente.gd` · `hie_aguia.gd` · `hie_bola.gd` · `hie_era.gd` · `hie_fragmento.gd` | os projéteis, a zona e os cacos |
| `hie_gelo.gd` + `src/voxel/bloco_minecraft.gdshader` | o gelo nos BLOCOS: zonas (128) lidas pelo shader; branco/azul pela cor média da textura do bloco |
| `hie_gelo_cenario.gd` + `.gdshader` | o gelo nas casas, árvores e pedras (`material_overlay` na camada do cenário, mesma máscara de zonas) |
| `hie_acerto.gd` · `hie_visual.gd` | alvos/dano (`CombatResolver`, `IceFX.congelar`) e modelos/texturas |
| `src/anim/hie_poses.gd` | o braço esticado para cima (pose `hie_bola`, ligada ao `ProceduralAnimator`) |
| `assets/hie/` | GLB do Blender (tridente, águia v3, bola) e texturas/ícones do Codex |
| `Player.gd` | ganchos da Ice Age: `_no_ar_gelado`, `gastar_energia` (×2), `_etapa_mover` (×0,5) |

**Ficou de `IceFX`:** `congelar` (servidor, rede, bloco de gelo, imunidade — também usado pelo Skills Builder), `bullet` e `_crystal_mat`.

## Decisões e limites (declarados)
- **Gelo nos blocos por shader, não por tipo de bloco:** vale para laje/escada/octante e não renumera ids salvos. Só PINTA (a colisão não muda; não escorrega) e só nas ilhas com texturas de bloco (sem `assets/minecraft_local`, o plano B do `GradeVoxel` não usa shader). **Casas, árvores e pedras** congelam por overlay (só o que está na camada de cenário, bit 10; testado com caixas de teste, não com as casas reais do mapa).
- **Offline (história):** sem replicação em rede nesta etapa.
- **Energia ×2 no ar** vale para o que passa por `Player.gastar_energia` (técnicas, dash no ar, parkour); gastos contínuos que mexem em `energy` direto (invisibilidade) não dobram.
- **Sem playtest humano** até o dono jogar. Validação: `test_hie_nova.gd` (25) e `test_hie_hie_jogo.gd` (38), headless.

## F no modo história — bicicleta de gelo (13/10/2026)

Com a Hie ativa na barra, **F monta/desmonta**, **WASD conduz** e **Shift acelera**.
A bicicleta anda em terra e sobre a superfície do mar/rios, deixando gelo temporário
por 2,5 s. Não cobra energia nem recarga (não solicitadas). Não monta em queda,
submerso, durante ataque/voo/dash ou sem espaço para o veículo. Trocar de item,
suprimir a fruta, congelar, morrer ou ser arremessado encerra a montaria.

Rodas, pedais, selim e guidão são gerados por
`src/historia/equipamentos/bicicleta_de_gelo_visual.gd` (fonte editável). O controlador
`bicicleta_de_gelo.gd` usa a etapa de montaria do Player e IK para mãos/pés.
Escopo: história offline, como as montarias da campanha. A passiva de corrida da arena
continua distinta deste F. Evidências: `docs/MACHADO_BICICLETA_CHECKPOINT.md`.

Escopo da bicicleta: história offline, como as montarias da campanha. A passiva de corrida (`speed_mod`) é distinta do F. Evidências: `docs/MACHADO_BICICLETA_CHECKPOINT.md`.
