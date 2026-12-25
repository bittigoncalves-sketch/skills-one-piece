# Golpes próprios — dez frutas do Mine Piece (13/12/2026)

Pedido do dono: o remake de 12/12 deixou todas com a mesma sequência (investida, projétil, área, ultimate). Cada golpe agora faz o que o nome dele diz. Mecânicas: `docs/PLANO_MECANICAS_FRUTAS_CODEX.md` (Codex). Yami não foi alterada.

| Fruta | Teclas | Arquivo (`src/combat/akumas/golpes/frutas/`) |
|---|---|---|
| Aro Aro | Z X | `aro_aro.gd` |
| Supa Supa | Z X C V | `supa_supa.gd` |
| Batto Batto | Z X C V B | `batto_batto.gd` |
| Imu | Z | `imu.gd` |
| Neko Leopard | Z X C V B | `neko_neko_leopard.gd` |
| Neko Sabertiger | Z X C V | `neko_neko_sabertiger.gd` |
| Uo Uo Seiryu | Z X C V B N | `uo_uo_seiryu.gd` |
| Ryu Ryu Brachiosaurus | Z X C V | `ryu_ryu_brachiosaurus.gd` |
| Ryu Ryu Pachycephalosaurus | Z X C | `ryu_ryu_pachycephalosaurus.gd` |
| Ryu Ryu Pteranodon | Z X | `ryu_ryu_pteranodon.gd` |

## Como funciona
- `golpes/golpe_base.gd` (`AkumaGolpe`): um nó por uso. O servidor cria com dano; os outros peers criam o mesmo sem dano (mesma semente). Primitivas: frente viajante, esfera e leque com cobertura, projétil, prender/empurrar/erguer, chão mirado, teto livre, peças do Blender, poses.
- `golpes/registro.gd` devolve a classe de cada (fruta, tecla). `AkumaRegras` guarda nome, custo, recarga e se a tecla se segura.
- Poses: `src/anim/AkumaPoses.gd`. Peças: `tools/blender/akuma_pecas.py` → `assets/akumas_vfx/*.glb` (`blender -b -P tools/blender/akuma_pecas.py`).
- `Player.gd`: três ganchos por meta (`esquiva_de_golpe`, `reducao_de_golpe`, `akg_fator_andar`).

## Transformação parcial das Zoans (13/12)
Regra, seguindo a girafa: **golpe zoan usa as peças da própria forma do J**, nunca um modelo à parte, e a parte humana substituída some.
- `FormaZoan.parcial(pai, ator, fruta, partes)` (nos golpes: `transformar(partes)`): vive como filha do golpe; a parte humana volta quando ele acaba. Contador por malha, para sobreposição. Já transformado, devolve a forma inteira.
- `FormaZoan.copia(fruta, parte)`: cópia solta (mordida do Sabertiger, cabeças da Matilha).
- `esticar_cabeca(alvo)`: pescoço do braquio; `giro_extra`: bater de asas.
- Sobre o corpo humano as peças apoiam na junta real e são ampliadas 1,25× (o rig do jogo é 19–37 % maior que o boneco do mod).
- Ptera (braços), Pachy (pernas), Batto (nada), Phoenix (pernas) e Supa (braços e pernas) são formas POR CIMA do humano: `HUMANO_SUBSTITUIDO`. Antes escondiam o corpo inteiro.
- Os golpes X/C/V da Phoenix (controlador antigo) são só penas e anéis: não há peça de corpo para substituir.
- Movimento conferido em sequência: `SOP_SEQ=1 tools/dev_tests/run_captura_golpes.sh <fruta>`.
- Inu Wolf e Okuchi (quatro tipos fixos): `AkumaEfeito.PARTES_ZOAN` diz o que cada tecla veste.
- Aceites: 372/0; rede Ptera Z, Uo X, Braquio X sem falhas. `test_forma_zoan` 186/186. `test_formas_gigantes_mine_piece` 15/16: o teste supõe o pé em −altura/2 (−1,09 m), mas o jogador tem os pés em −0,80 m; falha igual no código anterior.
- Kanabo, mísseis e lentes seguem como objetos/armas, não são partes do corpo.

## Aceites
`godot --headless --path . --script tools/dev_tests/test_golpes_proprios.gd` (`SOP_FRUTAS="imu"` roda só uma).

## Validação de 13/12
- Aceites: 202/0. Kits antigos (`test_akumas_nativas`): 198/0. `test_controlador_fruta_do_mod` e `test_frutas_no_inventario`: saída 0.
- Rede (host + convidado, `net_historia_yami_*_probe.gd` com `SOP_FRUTA`/`SOP_TECLA`): Uo X com dano no servidor, Ptera Z e Yami Z sem falhas. A sonda da Yami C falha também no código anterior (desatualizada desde a Yami de 09/12).
- Fotos fora da tela: `tools/dev_tests/run_captura_golpes.sh [fruta]` → `art_src/validation/golpes_proprios/`. Foi assim que apareceu o erro das poses em graus, invisível para os testes sem tela.

## Diferenças para o plano
- Imu Z nivela o ataque quando a câmera está só um pouco inclinada.
- Sem hit-stop. A Pós-imagem do Batto não distingue dano em área quando ele traz origem.
- Números são os propostos pelo Codex, sem playtest.

## Falta
Playtest e aprovação visual do dono (as fotos são de instantes, não provam fluidez, som nem sensação). Sem medida de desempenho. As frutas de 09/12 (Pika, Mero, Inu Wolf, Inu Okuchi) seguem o molde antigo de quatro tipos e não entraram neste pedido.

## Alcance mínimo dos golpes curtos (13/12/2026)

Pedido do dono: golpe que não lança projétil alcança ao menos o clique corpo a corpo (3,4 m) ou se aproxima até lá, com efeito que mostra a área. Plano: `docs/PLANO_ALCANCE_GOLPES_CODEX.md`.

- Regra em `golpe_base.gd`: `ALCANCE_MINIMO`, assistência de mira (`assistencia()`), `no_corredor`, `aproximar` e os desenhos (`volume_corredor` no chão, `garras`, `aneis_de_pressao`, `volume_cone`).
- Leopardo Z/V/B, Tigre Z/X, Morcego Z/B, Paquicéfalo Z/X/C. Dano, custo e recarga não mudaram.
- Sem alvo, Me Perdoe e Meteoro recusam agora a partir de 3,5 m (antes, só colado).
- Aceite: `test_alcance_golpes.gd` (colado, distância do clique, 7,5 m e parede). `SOP_TODOS=1` audita toda tecla nativa; `SOP_MEDIR=1` mede o alcance.
- Falta: playtest/aprovação visual do dono; balanceamento (mais alcance, mesmo dano); host e convidado em máquinas reais. Golpes fora de `src/combat/akumas/` não foram auditados.

## Segurar, animação em todo golpe e camada de cinema (13/12/2026)

**Segurar (Zoans).** Nas 9 Zoans nativas (`AkumaNativa.ZOANS`), tecla presa = golpe armado: o relógio para no preparo (`AkumaGolpe.retencao`), anéis de carga fecham no corpo,
a parte transformada fica, soltar dispara (sozinho no teto `carga_max`, 2 s). Toque curto sai como antes. **Segurar não muda dano.**
Lobos (molde antigo) passam por `golpes/espera.gd`. Girafa: preparo para a 75 % (teto 1,5 s). Flor do Buda: brota na soltura.
Demais técnicas do Buda e da Fênix usam o apertar-carrega/soltar-dispara do próprio mod.

**Diferença para o plano do Codex:** ele propunha três políticas (carregar, sustentar golpes repetidos, repetir a execução inteira). Ficou uma só, "armar e soltar",
que é a convenção que o projeto já usa em Hie/Magu/Suna. Sustentar/repetir fica em aberto para decisão do dono.

**Animação.** `gesto_de_golpe.gd`: se o sistema da fruta não mexeu o corpo 0,1 s depois da tecla, entra um gesto daquela tecla (todos os peers).
`tools/dev_tests/test_animacao_todas_frutas.gd` mede o giro das juntas tecla a tecla.

**Cinema** (`src/combat/apresentacao/apresentacao_de_golpe.gd`, sem dano, sem Yami): fitas nas mãos/pés, clarão na emissão, estrela + faíscas + parada curta de pose no acerto.
Teto: 2 luzes, 16 fitas, 4 impactos por 0,1 s. **Gatilho para revisitar:** medir o custo na GPU do dono; se passar de 2 ms com vários jogadores, cortar fitas dos pés.
**Energia com textura.** `AkumaGolpe.material_vivo`: tudo que brilha ou é translúcido ganha veios que correm (peça sólida não muda). O sopro do Dragão (V) virou jato que abre, com anéis e bola de fogo na boca; raio de dano igual.
**Revisão do resultado pelo Codex (13/12, sobre as 12 folhas de captura):** 10 golpes fracos ajustados (lâminas do Pteranodonte, pouso e parede do Dragão,
mísseis e laser do Braquiossauro, bala do Morcego, rajada do Tigre, uivo do Lobo, haste do Imu, guarda da esquiva) e fitas consertadas (duram o golpe inteiro).
**Custo medido** (RTX 3050, 1280×720, `medir_custo_cinema.gd`, carga de 8 jogadores): GPU p50 +0,13 ms, p95 +0,54 a +0,83 ms; CPU de render +0,05 ms
(não inclui o script que refaz as fitas).
**Buda e Fênix:** medido em `test_segurar_buda_fenix.gd`: nada dispara com a tecla presa e o golpe sai na soltura (técnicas do mod); agora o corpo fica armado.
**Co-op:** convidado não conseguia usar golpes que exigem chão (`is_on_floor` da cópia no servidor era sempre falso): `AkumaGolpe.no_chao()`.
**Falta:** aprovação visual do dono em jogo; a parede de vento (N do Dragão) segue uma moldura reta vista de lado; folhas do Lobo V mostram o mapa de fundo atravessando.

**Segunda rodada (13/12, noite).** Capturadas as outras 30 frutas (`captura_todas_as_skills.gd`, `art_src/validation/skills_todas/`; a Yami fica de fora a pedido do dono).
Segunda revisão do Codex: aplicadas as duas melhorias comuns (anel de ativação de 3–10 m para 0,8–1,6 m; acerto com base colorida e miolo branco) e a rajada do Tigre
em três lâminas; parede de vento do Dragão virou lâmina curva. Rede: Buda, Girafa e Fênix (Z) causam dano pelo convidado.
**Terceira rodada.** A captura mirava as técnicas pela câmera lateral e deixava sobras entre golpes: corrigido e as 30 recapturadas. Assinaturas novas: Bisu X (pretzel) e
B (biscoitos); lâmina de vento do Dragão N reforçada (`golpes_proprios/uo_parede_N.png`); pauta da Uta Z afinada. Soru X (Prometeu emaranhado) era defeito de carregamento:
textura em tira de 10 quadros mapeada como um só (`McVisual._animar_tira`), agora animada e sem sombra. Pauta da Uta recapturada.
**Quarta rodada (movimento).** Vídeo pela câmera do jogo: `art_src/validation/video/golpes_principais.mp4` (`filme_das_skills.gd`, `SOP_FILME`). Codex apontou e foi
corrigido: assinaturas só existiam no servidor (`mostrar_assinatura` + RPC, direção do atacante); lâmina do Dragão N saía opaca; pretzel de perfil; bola do Soru X cobria a cena.
Aberto: casca do sopro do Dragão V discreta. **Falta a aprovação visual do dono em jogo.**
**Fechamento de 13/12.** Vídeo de todas as teclas: `art_src/validation/video/todas_as_skills.mp4` (161 teclas, 42 frutas, `SOP_TUDO=1`). Sopro do Dragão V adensado; fogo do
Prometeu sem sombra projetada. Custo remedido (RTX 3050, carga de 8 jogadores): GPU p50 +0,14 ms, p95 até +0,68 ms. Pendente só a avaliação visual do dono.
