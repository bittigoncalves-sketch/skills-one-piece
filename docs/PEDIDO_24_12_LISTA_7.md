# LISTA 7: baixar pacotes de VFX (pedido do dono, 24/12/2026, 11:04)

"Adicionar à lista de afazeres o download dos packs de VFX nos links". Baixados e em uso nos 11 Stands desde 24/12; falta o dono ver e jogar.
Situação: `[ ]` a fazer · `[~]` baixado, licença conferida · `[x]` em uso no jogo · `[-]` descartado, com o motivo.

Baixados em 24/12, 11:20, como zip fechado em `assets godot(importados pelo usuário)/` (pasta fora do git desde hoje). Nada foi executado nem instalado.

| Situação | Link | Arquivo | Licença |
|---|---|---|---|
| [~] | github.com/kai777123/godot-4-free-vfx | `github_kai777123_…zip`, 44 MB | MIT |
| [~] | github.com/reeboolabs/reeboo-stylized-vfx-free | `github_reeboolabs_…zip` | MIT segundo o GitHub |
| [~] | github.com/seloc0des/godot-magic-cast-vfx-lite | `github_seloc0des_…magic…zip` | MIT |
| [~] | github.com/seloc0des/godot-elemental-impact-vfx-lite | `github_seloc0des_…elemental…zip` | MIT |
| [~] | github.com/eric-patton/godot-effects | `github_eric-patton_…zip`, 18 MB | MIT |
| [~] | github.com/iHoshiii/Godot-VFX | `github_iHoshiii_…zip` | MIT |
| [~] | github.com/gdquest-demos/godot-shaders | `github_gdquest-demos_godot-shaders.zip`, 17 MB | código MIT; imagens e modelos CC-BY (ler a versão antes de usar) |
| [~] | github.com/gdquest-demos/godot-visual-effects | `github_gdquest-demos_godot-visual-effects.zip` | igual ao anterior |
| [~] | github.com/GeorgeQLe/assets-vfx-particles | `github_GeorgeQLe_…zip`, 23 MB | CC0 (são três pacotes do Kenney) |
| [~] | godotengine.org/asset-library/asset/2745 | `godot_3d_particles_demo_2745.zip` | MIT (demonstração oficial de partículas) |
| [~] | Vefects Easy Shockwaves | o dono já tinha baixado | Vefects: só dentro do jogo |
| [~] | Vefects Trails | o dono já tinha baixado; em uso nos Stands | Vefects: só dentro do jogo |
| [~] | effekseer contribute.html | 10 zips `effekseer_efeitos_…` | a página diz CC0; pede crédito como cortesia |
| [~] | effekseer download.html | programa para Linux 1.80.8 (98 MB) e plugin para Godot 4 (34 MB) | não instalados |
| [~] | kenney.nl/assets/particle-pack | veio dentro do zip de GeorgeQLe | CC0 |

O Effekseer é um programa à parte: os efeitos dele só tocam no Godot com o plugin nativo instalado. Recomendação: usar só as imagens dos efeitos, sem pôr o plugin no jogo.
Efeitos do Effekseer marcados como "Old" na página (projeto Danmaku Girls, Touhou Strategy) têm licença antiga e ficaram de fora.

## Depois de baixar (pedido do dono, 24/12/2026, 11:05)
"Após o download das VFX, usá-las para alterar os Stands."
- [ ] Escolher, Stand por Stand, qual efeito baixado melhora qual golpe (os oito da LISTA 5 e também The World, OCEAN MAN e Hierophant Green).
- [ ] Trocar os efeitos, com foto antes e depois, e repetir `test_golpes_proprios` e o co-op dos que mudarem.
- [ ] Atualizar `docs/frutas/STANDS_LISTA_5.md` e a tabela de origem e licença.

## Fim da fila (pedido do dono, 24/12/2026, 11:07)
"Após a melhoria dos Stands, enviar tudo para o GitHub e parar o goal."
- [ ] Commit e push de tudo, só DEPOIS da melhoria dos Stands. Este pedido é a autorização; não vale antes disso.
- [ ] Parar o goal: não abrir tarefa nova nem o ciclo de melhorias; entregar o relato final.

Conferir antes do push:
- Fora do envio: `assets godot(importados pelo usuário)` (650 MB, ainda fora do `.gitignore`), `assets/*/terceiros/` e tudo cuja licença proíbe redistribuir (Vefects, Ovani, Soundza, PixelDreamer), assets de mods, senhas e chaves.
- Arquivo acima de 100 MB o GitHub recusa.
- Ver se o repositório é público ou privado, e os 24 arquivos `.claude/agents/yoru-*.md` apagados que aparecem no `git status`.

## Como fazer (observações nossas)
- Conferir o tamanho de cada um ANTES de baixar: o disco tinha cerca de 3,5 GB livres em 24/12.
- Cada pacote numa pasta própria e vazia, fora do projeto; não rodar nada que venha dentro. Extrair para `assets/*/terceiros/` só o que for usado.
- Ler a licença de cada um e guardar ao lado; anotar crédito obrigatório e proibição de redistribuir.
- As duas páginas do Effekseer são o site da ferramenta: ver o que oferecem (programa, plugin, efeitos de exemplo) antes de decidir o que baixar.
- Loja que exigir conta ou compra: não fazer; anotar aqui para o dono.

## Como ficou nos Stands (24/12/2026)
Um lugar só: `src/combat/akumas/stands/efeitos_prontos.gd`. No máximo 18 efeitos vivos ao mesmo tempo. É só desenho: dano, alcance e recarga não mudaram.

| Stand | Efeito novo |
|---|---|
| Todos os de punho | faísca do acerto na cor do Stand; no golpe pesado, clarão com anéis |
| The World | onda de poeira na queda do rolo e bola de fogo na explosão |
| Silver Chariot | faísca de lâmina em cada corte |
| Magician's Red | bola de fogo no ankh; onda de poeira no golpe de área |
| Emperor, Sex Pistols, Aerosmith | clarão no cano (Kenney) e impacto de bala |
| White Album | estilhaços de gelo em blocos |
| Cream | anel e faíscas de trevas |
| Hierophant Green | onda de poeira na área |
| OCEAN MAN | faísca azul em cada soco da rajada do clique |

**Usados:** seis pacotes de kai777123 (MIT, em `addons/`, com a licença em cada pasta) e três clarões do Kenney (CC0).
**Baixados e não usados:** Effekseer (precisa de plugin nativo), gdquest, eric-patton, iHoshiii, seloc0des, reeboolabs e a demonstração do Godot. Ficam na pasta de pacotes para golpes futuros.
**Armadilhas dos pacotes:** configurar o nó ANTES de pô-lo na cena; não desligar `autostart` no de trevas; no de gelo usar `trigger`, não `burst_at` com normal para cima.
**Conferir:** `SOP_SCRIPT=captura_efeitos_prontos.gd` em `run_captura_golpes.sh` faz a galeria `art_src/validation/golpes_proprios/efeitos_prontos.png`. Teste sem janela não desenha estes efeitos e não acusa se sumirem.
