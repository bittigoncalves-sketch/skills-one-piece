# Níveis até 1500, XP, ouro e frutas — desenho (17/12/2026)

Só o Modo História. A arena PvP não muda.

## Pedido e decisões do dono
- Níveis até **1500**, com curva estável de vida e dano.
- Ritmo: cerca de **25 inimigos do seu nível** por nível.
- Poder: crescimento **suave, ~30×** (vida 20 → 600).
- Frutas: **caras e raras** (loja 20 mil a 2 milhões; baú de chefe quase nunca dá fruta).
- Saves atuais: **começar do zero** (nível, moedas, frutas).

## Abordagens
| | Como | Troca |
|---|---|---|
| **A (escolhida por mim)** | Um fator de poder por nível, aplicado onde o dano sai e onde entra | Um arquivo de regras; golpes e fichas não mudam |
| B | Reescrever vida/dano de cada ficha e golpe por nível | Centenas de números para manter |
| C | Só a razão entre níveis, sem mudar os números na tela | Menos código, mas o jogador não sente a vida crescer |

## Curva de poder (status com pontos, implementado em 17/12/2026)

Substitui a curva automática P(n). Números em `src/historia/status_do_jogador.gd`.

| Status | Base | Por ponto | No teto (1500 pontos) |
|---|---|---|---|
| Combate (soco, chute, armas, espadas) | 10 | +0,2 | 310 (dano ×31) |
| Fruta do Diabo | 10 | +0,2 | 310 (dano ×31) |
| Vida | 100 | +2 | 3100 |
| Energia | 100 | +1 | 1600 |

3 pontos por nível, nível máximo 1500 (4497 pontos), reset grátis. O dano do golpe é multiplicado por `status / base`.

## Nível dos inimigos

Vida e dano do inimigo comum: `1 + 0,015 × (nível − 1)`, sem teto (jogador com os pontos divididos igualmente).
Pendente: faixas de nível por ilha e níveis fixos dos chefes (hoje os chefes têm números fixos e ficam fracos no fim).

## XP (implementado em 17/12/2026: `src/historia/curva_de_xp.gd`; faixas em `Ilhas.TABELA`)
- XP para o próximo nível: `25 × xp_base(n)`, com `xp_base(n) = 20 + 5n`.
- Abate: `xp_base(nível do inimigo) × tipo`. Tipo: comum 1, forte 3, chefe 25 (um nível inteiro).
- Inimigo mais de 10 níveis abaixo: 10% do XP. Mais de 10 acima: não dá bônus extra (teto em nível + 10).
- **Sai o limite anti-farm antigo** (recompensa × 3 da vítima).
- Missão principal vale 3 níveis do nível recomendado dela; secundária, 1.
- Recompensa em berries (cartazes) passa a ser calculada a partir do nível.

## Ouro
- Abate: `1 + nível do inimigo / 20` moedas (chefe × 25). Do 1 ao 1500 lutando: ~1,4 milhão.
- Missões, corrida, eventos, naufrágio, piratas do mar, venda de peixe e de provisões: revisados para que juntos somem no máximo ~30% do total.

## Frutas e itens (implementado em 17/12/2026, preços pelo mangá: 1 moeda = 5.000 berries)

| Raridade | Berries | Moedas |
|---|---|---|
| Comum | 100 mi (cap. 19) | 20.000 |
| Incomum | 300 mi* | 60.000 |
| Rara | 600 mi* | 120.000 |
| Épica | 1,5 bi* | 300.000 |
| Lendária | 5 bi (Ope Ope) | 1.000.000 |

\* interpolação. Baú de chefe: 3% de fruta (o baú fixo das plataformas continua garantido).

| Item | Moedas | Origem |
|---|---|---|
| Navio pirata pequeno / base / demais | 3.000 / 20.000 / 60.000 | navio usado 100 mi, novo 300 mi (wiki de fãs) |
| Sandai Kitetsu / Wado Ichimonji / Enma | 200 / 2.000 / 3.000 | ~1 mi, ~10 mi (wiki de fãs); Enma estimada |
| Bola de captura / maço | 10 / 45 | sem base no mangá |
| Dash / pulo duplo | 50 / 50 | sem base no mangá |
| Comida e água | sem mudança | já batem (refeição no Baratie ~13 mil = 3 moedas) |

A Ushi Ushi grátis da missão do baú foi mantida (decisão pendente).

## Saves
Versão do save sobe de 3 para 4. Save antigo: o arquivo é **copiado** para `.v3.bak` e o personagem recomeça, mantendo só aparência, raça e corpo. Zeram nível, XP, moedas, frutas, itens, missões, barcos, pets e tripulantes.

## Ordem de execução
1. Regras de poder e XP (arquivo novo, com teste das tabelas).
2. Dano, vida e nível dos inimigos.
3. XP de abates e missões.
4. Ouro, preços e baús.
5. Reinício dos saves.
6. Testes e documentação dos testes antigos que mudarem.

Co-op: o XP e o ouro do convidado seguem as mesmas regras; conferir na etapa 3.

## Riscos
- Os números são uma primeira calibragem, sem playtest. Ficam todos num arquivo só.
- Golpes com dano fixo fora dos dois pontos de passagem precisam ser caçados um a um na etapa 2.
- Cerca de 37 mil abates até o 1500 é muito; se ficar cansativo, mexe-se no `25`.

## Fora do escopo
Ilhas, inimigos ou golpes novos; balancear fruta contra fruta; PvP.
