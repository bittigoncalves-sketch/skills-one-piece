# Stands da LISTA 5 (24/12/2026)

Oito Stands pedidos pelo dono em `docs/PEDIDO_24_12_LISTA_5.md`. Todos têm M1, Z, X, C, V e F. Os números são PROVISÓRIOS (`akuma_regras.gd`, `GOLPES`) até o playtest.

| Stand | M1 | Z | X | C | V | F |
|---|---|---|---|---|---|---|
| Magician's Red | Garra em Chamas | Crossfire Hurricane | Red Bind | Crossfire Hurricane Special | Inferno do Mago | Detector de Vida |
| Silver Chariot | Estocada | Investida do Cavaleiro | Disparo da Lâmina | Chuva de Estocadas | Sem Armadura | Passo de Esgrima |
| Star Platinum | Ora! | Star Finger | ORA ORA ORA | Inalação e Soco Meteoro | Star Platinum: O Mundo | Salto Estrelar |
| Emperor | Tiro que Curva | Bala Controlada | Descarga | Tiro Impossível | Tempestade de Balas | Recuo do Pistoleiro |
| Sex Pistols | Passe | Chute em Cadeia | Rajada dos Seis | Devolução | Fuzilaria | Empurrão dos Seis |
| Aerosmith | Metralha | Rasante | Vola Vola | Linha de Bombas | Bombardeio | Carona |
| Cream | Talho | Mergulho no Vazio | Rota do Vazio | Boca do Vazio | Espiral do Vazio | Passo pelo Vazio |
| White Album | Soco Congelante | Patinada | Zero Absoluto | Gently Weeps | Era do Gelo | Armadura Completa |

Paralisam: X do Magician's Red; C e V do Silver Chariot; Z, X e V do Star Platinum; C do Emperor; C do Cream; X, C e V do White Album.
Devolvem tiro de longe: C dos Sex Pistols e C do White Album. A câmera guia: Z do Emperor e X do Cream. Armadura Completa: 8 s, metade do dano.

## Como funciona
- **Cream:** dentro da esfera o dono some e nenhum golpe direto o atinge; dano de tique e de terreno passa. A espiral roda com o dono parado e escondido.
- **White Album:** a armadura não é um corpo à parte. São 15 peças presas às juntas do jogador (`stand_objeto.gd`, `vestir()`), então acompanham qualquer animação. O elmo só fecha no F.
- **Peças comuns** (`stands/tecnica_de_stand.gd`): `rasto()`, `explodir()`, `atravessar()`, `na_linha_de_todos()`.
- Modelos: `art_src/stands/gerar_stands_2.py` a `_4.py`; retratos em `retratos.py`; flechas em `flechas.py`.

## Verificado em 24/12
`test_golpes_proprios` sem falhas; co-op em dois processos sem falhas; fotos em `art_src/validation/golpes_proprios/`.

## Não verificado
Playtest, sons ouvidos, FPS na placa do dono (fogo, explosões e a distorção da esfera), duas máquinas reais.
Limite conhecido: a bala que Sex Pistols e White Album devolvem é desenhada só na tela do anfitrião.

Efeitos dos pacotes baixados em 24/12 (faíscas, balas, gelo, fogo, trevas, poeira): ver "Como ficou nos Stands" em `docs/PEDIDO_24_12_LISTA_7.md`.
