extends "res://src/historia/east_blue/personagem_mine_piece.gd"
## No ANFITRIÃO: o corpo de um inimigo de missão do convidado. Vê-se e acerta-se, mas quem vive, ataca e morre é o original, na máquina dele:
## o golpe recebido aqui só é repassado (`inimigos_do_convidado.gd`), sem defesa, sem morte e sem prêmio para o anfitrião.

signal apanhou(dano: float, de: Vector3)


func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, _knockback: Vector3 = Vector3.ZERO, _hitstun: float = 0.0) -> void:
	if amount > 0.0 and is_finite(amount):
		apanhou.emit(amount, from_pos)
