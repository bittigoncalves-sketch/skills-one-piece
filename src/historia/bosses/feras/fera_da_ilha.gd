extends "res://src/historia/bosses/gorila_rei/gorila_rei_da_ilha.gd"
## FERA GIGANTE de ilha secundária (23/12/2026): a casca de chefe do Gorila-rei (cura fora de combate, covil, renascimento, barra) com os golpes por tabela
## de `golpes_de_fera.gd`. O encontro (`chefe_avistado`) não abre missão: `ModoHistoria` só faz isso para o Gorila-rei.
const Golpes := preload("res://src/historia/bosses/feras/golpes_de_fera.gd")
const Combate := preload("res://src/historia/bosses/feras/combate_de_fera.gd")


func _ready() -> void:
	combate = Combate.new()
	combate.name = "CombateDeFera"
	combate.corpo = self
	add_child(combate)


func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, knockback: Vector3 = Vector3.ZERO, hitstun: float = 0.0) -> void:
	super.take_damage(amount * (combate.fator_recebido() if is_instance_valid(combate) else 1.0), from_pos, knockback, hitstun)


## Altura (barra, mira, cápsula) pela tabela: a conta por ossos dava 3 m à tartaruga-vaca de 6 m, porque o casco não tem osso no topo.
func _medidas_reais(k: float, padrao: Vector3) -> Vector3:
	return (Golpes.TABELA[especie] as Dictionary).get("hitbox", super._medidas_reais(k, padrao))


## `_instalar_hurtbox` multiplica a medida por `HITBOX_MAIOR`; a tabela já traz a medida final.
func _instalar_hurtbox(m: Vector3) -> void:
	var h: Variant = (Golpes.TABELA[especie] as Dictionary).get("hitbox")
	super._instalar_hurtbox(Vector3((h as Vector3).x / HITBOX_MAIOR, (h as Vector3).y / 1.1, (h as Vector3).z / HITBOX_MAIOR) if h != null else m)
