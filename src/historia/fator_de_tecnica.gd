class_name FatorDeTecnica
extends RefCounted
## DANO DAS TÉCNICAS: desde 17/12/2026 vem dos PONTOS gastos (`StatusDoJogador`), não mais do nível. A meta `fator_tecnica` é escrita por
## `ModoHistoria.aplicar_progressao` (status "fruta"; no estilo de luta e na espada, "combate"). Sem a meta (arena, testes sem campanha, inimigos) vale 1.
## Onde se aplica (um ponto por caminho de dano de técnica, nunca dois no mesmo golpe): `Player.escala_de_dano_da_fruta`, os "acertos" próprios
## (`AkumaAcerto`, `SunaAcerto`, `MaguAcerto`, `HieAcerto`, `MeraEfeito`, `GuraEfeito`, `MokuEfeito`), `MundoMinePiece.ataque_em_area`,
## `MecanicaLogia`, Ushi na história e o dano do mod (`McEntidade.hurt`).


## O multiplicador de quem causa o dano (o jogador). 1 sem campanha.
static func de(autor: Object) -> float:
	if autor == null or not is_instance_valid(autor):
		return 1.0
	return float(autor.get_meta("fator_tecnica", 1.0))
