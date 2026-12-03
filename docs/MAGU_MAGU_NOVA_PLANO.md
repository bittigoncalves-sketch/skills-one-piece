# Magu Magu nova no Skills One Piece — plano e checkpoint (29/11/2026)

**Pedido do dono (29/11/2026):** "colocar tudo no skills one piece substituindo a fruta do magma atual". "Tudo" = a Magu Magu recriada na Unreal
(`~/dev/unreal-magu-magu`, UE 5.9) passa a ser a Magu Magu do jogo, no lugar da atual (Punho/Onda/Cão/Erupção). Molde: a Hie Hie nova
(`docs/HIE_HIE_NOVA_PLANO.md`): um nó filho do `ControladorFrutaDoMod`, números numa classe de regras, testes headless, captura real.

## O kit (igual ao da Unreal; números em `MaguRegras`, a criar)
Todas as teclas SEGURAM: apertar carrega (corpo paralisado, só a mira gira, o efeito aparece parado); soltar dispara (energia/recarga ao soltar).
| Tecla | Técnica | Efeito |
|---|---|---|
| Z | Inugami Guren | a cabeça de cão (do tamanho do jogador) aparece à frente e cresce; ao soltar, o jogador avança 6 m em 0,25 s com ela, perfura (1 acerto por alvo) e detona no fim |
| X | Dai Funka | o braço direito some e um braço de lava GIGANTE (~6,3 m, punho ~2,6 m) cresce do ombro apontando para a mira; ao soltar, o MESMO braço voa como foguete e explode |
| C | Ryusei Kazan | o braço direito some e um braço de lava (~1,2 m) ergue-se do ombro; ao soltar, 12 meteoros (punhos) SAEM DA PONTA do braço em arco parabólico e caem ao redor da mira; jogador preso durante a chuva |
| V | Corpo de Magma | segurar: o corpo já vira o MONSTRO DE LAVA (parado); soltar: forma de 6 s, +35 % de velocidade, aura que queima, chão em brasa, animações (respirar/andar/arremessar) e CLIQUE: os dois braços arremessam rajadas de gotas (6 por rajada) |

## Ativos a levar da Unreal (Blender → GLB; texturas do Codex já existem)
- Modelos: `SM_CabecaCao`, `SM_BracoGigante`, `SM_BracoLava`, `SM_PunhoMeteoro`, `SM_PunhoMagma` (fallback), `SM_MonstroLava` (estático) e **`SK_MonstroLava`** (esqueleto de 10 ossos, UV2 = brilho por vértice).
- Texturas: obsidiana/fissuras, lava, brasa, rastro de chama, flipbook de explosão, anéis de choque, ícones Z/X/C/V, ícone de status (queimando), atlas do corpo.
- Sons: `magu_{carga,chuva,corpo,disparo,explosao,meteoro}.wav` (sintéticos, ainda sem aprovação auditiva).
- Shader do monstro (`M_Monstro`: brilho pelo UV2, laranja→amarelo, pulso) e shader de rocha com fissuras (aproveitar `src/effects/magu/lava.gdshader`).

## Respostas do dono (29/11/2026)
1. **Onde entra:** SÓ HISTÓRIA (como a Hie). A Magu antiga sai da arena (`SkillSystem`/`Balance`/`Player`/`tecnica_magu.gd`) e do fluxo do mod (`SessoesDoMod`); o id `magu_magu` não muda → saves antigos seguem válidos.
2. **Dano:** MANTER a escala atual da história (`MAGU_HISTORIA`: Z 400, X 560, C 720, V 120 por pulso / 960 de teto), distribuída pelos acertos novos.
3. **Rede:** REPLICAR (escolha contrária à recomendação de ficar offline como a Hie). Custo e risco maiores; ver desenho abaixo.

## Rede — desenho (padrão da Kira em `ControladorFrutaDoMod`)
- Entrada: cliente → `_pedido.rpc_id(1, "tecla_z", apertou)` (já existe em `frutas_mine_piece/controlador.gd`); o servidor roda `MaguMagu.iniciar/soltar` e dá TODO o dano (autoridade no servidor).
- Visual para os outros peers: métodos `mostrar_*` no controlador (servidor cria com dano + `@rpc("any_peer","call_remote","reliable")` que só aceita do servidor, id 1, e cria a cópia SEM dano): `braço (ligado, gigante, mira)`, `cabeça do Z`, `braço-projétil do X (origem, velocidade, malha)`, `meteoro (origem, velocidade)`, `gota (origem, velocidade)`, `monstro (ligado)`, `arremesso (início da animação)`. Voos balísticos determinísticos a partir de (origem, velocidade) → não precisa sincronizar por quadro.
- O corpo do jogador (posição/velocidade) já é sincronizado; o monstro e o braço de lava seguem o `Player` local de cada peer e se animam pela velocidade replicada.
- Teste: sonda de dois processos (`net_magu_host_probe.gd` / `net_magu_client_probe.gd`) como as demais `net_*_probe`.


## Etapas e estado (checkpoint 29/11/2026)
| # | Etapa | Estado |
|---|---|---|
| 1 | Exportar modelos/texturas/sons da Unreal para `assets/magu/` (GLB + PNG + WAV; `tools/magu/exportar_glb_magu.py`) | **feito** |
| 2 | `MaguRegras` + testes puros (`test_magu_nova.gd`, 29 verificações) | **feito** |
| 3 | `MaguMagu` (controlador, segurar/soltar/paralisa, mira) plugado no `ControladorFrutaDoMod` | **feito** |
| 4 | Z (cabeça de cão `MaguCabeca`: segura parada, avança, perfura, detona) | **feito** |
| 5 | Braço de lava `MaguBraco` (esconde o braço real, cresce no ombro) + X (o MESMO braço gigante voa e explode) | **feito** |
| 6 | C (braço erguido + meteoros `MaguMeteoro` SAINDO DA PONTA em arco parabólico, teto por alvo, jogador preso 2,9 s) | **feito** |
| 7 | V: monstro `MaguMonstro` com esqueleto (respirar/andar/arremessar por código) + aura + gotas `MaguGota` no CLIQUE (interceptado em `Player.gd`) | **feito** |
| 8 | Rede: `mostrar_magu` + `_magu_remoto` (reliable) e `_magu_mira_remota` (unreliable) no controlador; `aplicar_remoto` desenha cópias sem dano | **feito e testado localmente (cópias remotas sem dano); sonda de 2 processos NÃO feita** |
| 9 | Remover a Magu antiga (arena/mod) + docs | **feito**: `src/effects/magu/`, `test_magu_historia`, `capturar_magu*`, `net_magu_probe` apagados; ganchos do cão/surfe/`magu_acao`/`_net_magu_fim` saíram do `Player`/`cast_controller`; `SkillSystem`/`Balance`/`SessoesDoMod`/`assets_de_tecnica` sem a Magu |
| 10 | Testes headless (`test_magu_magu_jogo.gd`: 59 verificações, 0 falhas) + captura real (`captura_magu_nova.gd`, weston, sem janela) | **feito** (rever visual depois) |

## Evidência até aqui
`test_magu_nova.gd` 29 ok · `test_magu_magu_jogo.gd` 59 ok (Z segurar/soltar/avançar/dano, X braço gigante = MESMO nó que voa com a mesma escala, C meteoros saem da ponta e sobem em arco, V monstro/aura/animação/gotas/recarga) ·
capturas reais em `/tmp/magu_*.png` (cabeça, braço gigante segurado e voando, braço do C no ombro, meteoros em arco, monstro de frente/lado/costas).
Achado: o piso liso do mapa de teste (poucos vértices) acende em BLOCOS com qualquer luz omni; é artefato do mapa de teste, não da Magu.

## Limites declarados (desde já)
Sem playtest humano até o dono jogar; sons sintéticos nunca ouvidos; a decisão de rede está nas respostas abaixo.
