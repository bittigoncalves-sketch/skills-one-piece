---
name: criar-chefe-one-piece
description: Criar ou melhorar golpes, luta e fidelidade de chefes, minichefes e capitães humanoides do SKILLS ONE PIECE (golpes_de_chefe.gd, executor, aviso vermelho). Use para "chefe novo", "boss", "golpes do Arlong", "deixar o chefe mais fiel ao anime", "o chefe só dá soco", "aviso vermelho errado", "chefe fácil ou difícil demais". Animal gigante usa criar-fera-gigante-one-piece; corpo e modelo usam criar-criatura-voxel-one-piece; fruta do jogador usa construir-skill-one-piece.
---

# Chefe humanoide

Um golpe de chefe é **dado**, não código: uma entrada em `TABELA` de `src/historia/east_blue/golpes_de_chefe.gd`. O `executor_de_golpes_de_chefe.gd` cuida de aviso, dano, recarga, pausa e rede. Mexer no executor afeta todos os chefes; só faça isso se nenhuma forma existente servir.

## Passo a passo
1. **Achar a chave.** `chave(ficha)` procura primeiro o nome exibido (`POR_NOME`), depois o id (`APELIDOS`, `TABELA`). Dois chefes que usam a ficha de outro só se distinguem pelo nome. Aliado e invocado não recebem golpes.
2. **Conferir a obra.** Pesquise nome e efeito dos golpes e guarde o endereço da página. Memória não é fonte. Sem fonte, escreva "nome nosso". Se a página só dá o nome, diga que o efeito é criação do jogo.
3. **Escolher de 2 a 4 golpes com papéis diferentes**, por exemplo: um de perto, um que alcança quem foge e um de área. Cada um deve pedir uma resposta diferente do jogador (sair de lado, afastar, entrar, pular fora). Dois cones iguais com nomes diferentes contam como um.
4. **Escrever a entrada.** Os campos estão no topo do arquivo; copie um chefe parecido.
5. **Conferir o corpo.** Os clipes existem no modelo dele? A arma aparece na mão nesses clipes?
6. **Registrar** origem e adaptação em `docs/CHEFES_GOLPES.md`.
7. **Provar** (abaixo).

```gdscript
"morgan": [
	{"nome": "Machado Rachador", "forma": "linha", "comprimento": 8.0, "largura": 1.8, "ate": 8.0, "aviso": 1.1,
		"dano": 35.0, "recarga": 8.0, "prep": "both_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": POEIRA},
],
```

## Números
| Campo | Regra | Motivo |
|---|---|---|
| `aviso` | 0,6 s no mínimo; mais longo se o golpe for forte ou largo | tempo de ler e sair |
| `dano` | 25 a 35 da vida base 100, **somando** os contatos | faixa aprovada para chefe |
| sem marca de chefe | o executor reduz para 8 a 12 | o mesmo personagem solto não pode bater como chefe |
| `contatos` | 0,55 s ou mais entre eles | o jogador ignora golpes mais juntos |
| `prende` | raro e curto | depois há 8 s de imunidade, que vale entre chefes |
| `de` / `ate` | cubra perto e longe sem buraco | na distância sem golpe ele só dá soco |

Não multiplique o dano por nível na tabela: o nível entra depois, uma vez só. Dano dobrado aqui já deu golpe oito vezes mais forte.

## Regras
- A área de aviso é a mesma conta do dano. Quem saiu dela não se fere; quem ficou, sim. A cor diz o perigo (amarelo, laranja, vermelho, roxo prende, preto devastador, azul protege): `nivel_do_dano` em `aviso_vermelho.gd`.
- Chefe ferido **pausa** o golpe anunciado e retoma. Preso, congelado, caído ou morto cancela e apaga o vermelho.
- Não use o clipe `speed_attack_sword`. Nem `fly_front` ou `fly_back`: neles as pernas somem. Clipe que nenhum outro chefe usa pede conferência no modelo.
- A aparência dos inimigos alterados desde 01/12/2026 é protegida. Golpe, IA, dano, efeito e movimento são livres.
- Chefe especial demais para a tabela ganha script próprio, como `oficial_da_marinha.gd`. Aí pausa, cancelamento, rede e recolhimento passam a ser responsabilidade dele.

## Provar
```bash
tools/dev_tests/testar.sh test_golpes_de_chefes test_modelos_de_chefes test_faixa_de_dano test_compila
SOP_LOG=<scratchpad>/chefe bash tools/dev_tests/run_net_coop_reacao.sh chefe
```
Rode também o teste do arco da ilha (`test_<ilha>_arco`). Acrescente o chefe às listas dos testes: um chefe fora da lista passa sem ter sido olhado. Falta sempre o playtest: gesto, leitura e dificuldade só o dono aprova.
