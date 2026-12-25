# As 11 frutas que estavam em branco (23/12/2026)

Pedido do dono: usar os efeitos e sons baixados (`assets godot(importados pelo usuário)/`) nas frutas que tinham ficado sem golpes desde a retirada do mod.
Números em `src/combat/akumas/akuma_regras.gd` (`GOLPES`); código em `src/combat/akumas/golpes/frutas/<fruta>.gd`; peças comuns (mira, tiras, círculos, sons)
em `src/combat/akumas/golpes/golpe_de_pacote.gd`.

| Fruta | Z | X | C | V | F |
|---|---|---|---|---|---|
| Bomu Bomu | Canhão do Nariz | Chute-Bomba (avança) | Revólver de Bafo, 6 tiros | Bomba de Corpo Inteiro, 8 m | |
| Bisu Bisu | Rosca de Pretzel, 10 m | 3 Soldados Biscoito | Armadura: 1,6 s imune, depois estilhaça | Chuva de 16 espadas | |
| Gomu Gomu | Pistola, 18 m | Metralhadora (segurar) | Bazuca, empurra 9 m | Elephant Gun, 24 m | Foguete até o ponto mirado |
| Hito Hito (Daibutsu) | Palma do Buda | Pisada do Buda (prende) | Iluminação: cura 18% | Onda de Choque, 15 m | |
| Horo Horo | Negative Hollow (desanima) | 8 Mini Hollow | Toku-Hollow | Procissão Negativa | |
| Kage Kage | Brick Bat, 9 morcegos | Tsuno-Tokage | Kagemusha (troca com a sombra) | Caixa Negra | |
| Nikyu Nikyu | Pad Hō | Tsuppari (segurar) | Repelir (teletransporte 26 m) | Ursus Shock, 9 m | |
| Ope Ope | Injection Shot | Takt, 5 pedras | Shambles (troca com o alvo) | Gamma Knife | Radio Knife |
| Soru Soru | Prometheus | Zeus, 4 raios | Vida ou Prazer (dreno cura) | Ikoku, 34 m | |
| Tori Tori (Fênix) | Garra (voa 14 m) | 8 Penas Azuis | Restauração: cura 24% e aliados 12% | Ascensão, 3 ondas | |
| Uta Uta | 4 Colcheias | Pauta (amarra) | 6 Lanças do Refrão | Tot Musica, 11 m | |

- **Clique:** o da luta corpo a corpo (`CliqueDaLuta`), como em toda fruta sem clique próprio.
- **Ids antigos:** `nikyu_nikyu_mine_piece`, `ope_ope_mine_piece` e `goro_goro` usam o kit nosso de outra ficha (`ConteudoDoMod.MESMO_KIT`); o save não muda.
- **Ícones:** os do Codex (`assets/ui/frutas/akuma/`), nunca os do mod (`ConteudoDoMod.KIT_DE_23_12`).
- **Flor de Buda** (X antigo da Daibutsu, exigia a forma do mod) está desligada; o código continua em `src/combat/buda/`.
- **Chefe:** prisão não segura chefe; Shambles leva o usuário às costas dele em vez de trocar.

## Arquivos dos pacotes
| Pasta | Licença | Git |
|---|---|---|
| `assets/vfx/pixel_cc0/` (tiras de explosão, fogo, faísca) | CC0 | pode ir |
| `assets/textures/terceiros/circulos/` | uso livre no jogo, sem redistribuir como pacote | fora |
| `assets/audio/terceiros/soundza/` (32 sons) | uso livre no jogo, sem redistribuir como pacote | fora |

Sem os arquivos de fora do git o golpe continua valendo: perde o círculo e toca o som sintetizado.

## Conferir
- `SOP_FRUTAS=<ids separados por vírgula> FORCAR=1 tools/dev_tests/testar.sh test_golpes_proprios`
- `bash tools/dev_tests/run_captura_golpes.sh <ids separados por ESPAÇO>` → `art_src/validation/golpes_proprios/<fruta>.png`

**Falta:** playtest, ouvir os sons no jogo (só foi conferido que carregam), convidado no co-op, custo na GPU do dono, equilíbrio de dano entre as onze.
