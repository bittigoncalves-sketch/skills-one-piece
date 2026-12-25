# Pedido do dono — 23/12/2026, 20:25 (lista 4)

Fazer DEPOIS da lista 3 (The World e Hierophant Green). Texto do dono, na íntegra:

> estabelecer trails para as akumas no mi, desempacotar os arquivos compactados na pasta /home/gabriel-bitti/dev/skills-one-piece/assets godot(importados pelo usuário)/.
> pegar estes efeitos para fazer as frutas que estão em branco ou que acabaram de serem atualizadas com skills novas e não estão mais em branco e melhora-las.
> estabelecer o ato de segurar um botão e permanescer no ar até o botão ser solto para as skills de z x c v de todas as frutas, estabelecer para akumas no mi que lançam multiplos projeteis para que os projeteis sejam lançados enquanto o jogador segurar o botão da skill, com projeteis quero dizer qualquer multiplo ataque como por exemplo a metralhadora da gomu gomu.
> atualizar os icones das skills das frutas com o pacote de icones baixado em /home/gabriel-bitti/dev/skills-one-piece/assets godot(importados pelo usuário)/.
> na pasta /home/gabriel-bitti/dev/skills-one-piece/assets godot(importados pelo usuário)/ existem efeitos especiais que devem ser adicionados ao jogo: easy impact frames, as trails, easy zoom blur, render particles usada para fazer skills

## Itens

- [~] 1. Trails (fitas) nas Akuma no Mi, com os pacotes da pasta.
- [~] 2. Usar os efeitos dos pacotes nas frutas em branco e nas que acabaram de ganhar kit novo, para melhorá-las.
- [~] 3. Segurar Z/X/C/V de TODAS as frutas mantém o jogador no ar até soltar.
- [~] 4. Golpe de ataques múltiplos (projéteis, metralhadora da Gomu Gomu etc.) continua enquanto a tecla estiver segurada.
- [ ] 5. (ADIADO pelo dono em 23/12, 22:26: "ignora os ícones por enquanto") Ícones das técnicas das frutas com o pacote de ícones baixado. ⚠ Nenhum dos 27 zips da pasta é um pacote de ícones de técnica (busca feita em 23/12 20:26): só a `rokojori_action_library` traz ícones, e são de editor e de botões de controle. Pedir ao dono o nome do arquivo.
- [~] 6. Efeitos especiais no jogo: Easy Impact Frames, trails, Easy Zoom Blur e Render Particles.

Cuidados: ler a licença de cada pacote antes de usar; arquivos de terceiros ficam em pasta no `.gitignore`; extrair em pasta vazia, fora do projeto, e copiar só o necessário (disco com pouco espaço).
Limites a definir na execução dos itens 3 e 4: energia gasta por segundo e tempo máximo segurado, para não permitir voo ou rajada sem fim.

## Execução (23/12, noite)

| Item | O que entrou | Onde |
|---|---|---|
| 1 | Fita texturizada do pacote Vefects Trails, com um desenho por elemento e as cores da fruta: mãos e pés no golpe, e atrás de todo projétil de `atirar_projetil` | `src/combat/apresentacao/apresentacao_de_golpe.gd` (`ELEMENTO`, `trilha`) |
| 2 | Efeitos comuns a todos os kits nativos: onda de choque do Easy Shockwaves dentro de `AkumaVisual.onda` e quadro de impacto em qualquer acerto de 100 ou mais de dano (antes do fator das frutas) | `akuma_visual.gd`, `golpe_base.gd` (`DANO_FORTE`) |
| 3 | Segurar Z/X/C/V mantém o corpo no ar até soltar, em todas as frutas com essas teclas. Exceções por desenho: Fênix Z (mergulho) e Mera Z (jato na direção da mira) | `Player.gd` (`segurar_no_ar`) |
| 4 | Golpe de vários acertos segue com a tecla presa: tabela `AkumaRegras.CANAL`; Pika X e Mori X (`rajada`); Magu C (a chuva começa com o braço pronto e não para nos 12) | `golpe_base.gd`, `akuma_nativa.gd`, `magu_magu.gd` |
| 6 | Quadro de impacto, borrão radial em investida a partir de 16 m/s e faísca de carga cheia, só na tela de quem usa | `src/combat/apresentacao/efeitos_de_tela.gd` |

**Limites escolhidos.** Cada segundo a mais custa 60% da técnica em energia, proporcional à volta; sem energia o golpe para sozinho; a recarga conta do fim. Quadro de impacto no máximo a cada 1,5 s. Opção "Efeitos de tela nos golpes" no menu de pausa; o modo PC batata nunca os usa.
**Sem canal (disparo único ou controle próprio):** Susu C, Imu V, Leopardo V, Uta V, Goro, Hie, Suna, Gura, Moku e Mera.
**Arquivos de terceiros:** `python3 -I tools/importar_pacotes_vfx.py` recria `assets/textures/terceiros/vefects_*` (fora do git). Sem eles o jogo usa os efeitos antigos.
**Fotos:** `art_src/validation/golpes_proprios/efeitos_de_tela.png` (`SOP_SCRIPT=captura_efeitos_de_tela.gd`).
**Falta:** ver em jogo, calibrar dano da tecla presa, medir FPS na placa do dono e o item 5 (nome do pacote de ícones).

## Asas da Batto Batto (dono, 22:11: "as asas aparentam estar incorretas ou com bug")

- A foto mostrada era de 13/12, do kit aposentado. No kit atual as asas só existem na transformação (F) e saem inteiras: `art_src/validation/golpes_proprios/batto_batto_perto.png`.
- O defeito ainda podia aparecer em jogo: a tecla J desenhava a forma do mod, com a membrana de fora solta e riscos do contorno nos planos vistos de quina.
- Correção: na Batto e na Shiro o J liga a mesma forma do F, e a do mod não é mais desenhada (`controlador.gd`, `_forma_propria_no_f`). Coberto em `test_frutas_codex`.
