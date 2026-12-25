# LISTA 5: Stands novos (pedido do dono, 24/12/2026, 05:10)

"ANOTAR NA LISTA DE AFAZERES". Os poderes abaixo são o texto do dono. Os oito estão no jogo desde 24/12; falta o playtest. Kits em `docs/frutas/STANDS_LISTA_5.md`.
Situação: `[ ]` a fazer · `[~]` feito, falta playtest · `[x]` aprovado.

| | Stand | Poder pedido |
|---|---|---|
| [~] | Magician's Red | Manipulação de fogo |
| [~] | Emperor | Revólver com projéteis controláveis |
| [~] | Silver Chariot | Esgrima veloz |
| [~] | Star Platinum | Força e velocidade |
| [~] | Cream | Esfera de destruição |
| [~] | Aerosmith | Avião com metralhadora e bombas |
| [~] | Sex Pistols | Manipulação de projéteis |
| [~] | White Album | Gelo e armadura |

Base que já existe: The World e Hierophant Green (`docs/PEDIDO_23_12_LISTA_3.md`, `art_src/stands/`, `assets/models/stands/`).

## Pacotes baixados pelo dono (24/12, 09:43: "para fogo tem vfx"; 09:45: "verifica os demais pacotes para usar nos outros stands")

Tudo em `terceiros/`, FORA do git: a licença de cada um deixa usar no jogo e proíbe repassar os arquivos.

| Pacote | Onde entrou | Pasta |
|---|---|---|
| Vefects Free Fire | Magician's Red: todas as chamas (`fogo_de_stand.gd`) | `assets/textures/terceiros/vefects_fogo` |
| PixelDreamer Explosion (Free Godot VFX Pack) | `explodir()` da base: Aerosmith, Emperor, Sex Pistols | `assets/textures/terceiros/pd_explosao` |
| PixelDreamer Trail3D | `rasto()` da base: Chariot, Star Platinum, balas | `assets/textures/terceiros/pd_trail3d` |
| Ovani Sound FX Vol. 1 | tiros, recarga, ricochete, motor, bomba, socos | `assets/audio/terceiros/ovani` |
| Soundza | espada do Chariot, fogo | `assets/audio/terceiros/soundza` |
| Free Pixel Effects (CC0) | White Album: névoa de gelo | `assets/textures/terceiros/gelo_pixel` |
| Vefects Distortion | Cream: ruído da esfera (o efeito é shader nosso, `vazio.gdshader`) | `assets/textures/terceiros/vefects_distorcao` |
| Vefects Trails | trilha Void no Cream, Ice no White Album | `assets/textures/terceiros/vefects_trails` |

Sem uso nos Stands: Censor, Money, Lens Flare, Wind, Zap, Slow Motion, VFX 2D (pede crédito), Rokojori (C#).
