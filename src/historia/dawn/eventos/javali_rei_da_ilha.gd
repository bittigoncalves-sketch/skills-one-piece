extends AnimalDaIlha
## Javali-Rei (04/12/2026): `AnimalDaIlha` (perseguição, barra de chefe, abate com XP e baú) + os golpes de `combate_javali_rei.gd`.
## Molde do Gorila-rei (`gorila_rei_da_ilha.gd`). Quem o cria é o `EventoJavaliRei`, pela `PopulacaoDeAnimais.criar_de_evento`.
var combate: Node


func _ready() -> void:
	combate = load("res://src/historia/dawn/eventos/combate_javali_rei.gd").new()
	combate.name = "CombateDoJavaliRei"
	combate.corpo = self
	add_child(combate)


func _physics_process(delta: float) -> void:
	if estado == Estado.MORTO:
		super._physics_process(delta)
		return
	if PresoNoCombo.preso(self):          # preso por técnica (23/12/2026): o golpe anunciado se perde e ele não escolhe outro
		if is_instance_valid(combate) and combate.ativo():
			combate.cancelar()
		super._physics_process(delta)
		if is_instance_valid(combate):
			combate.locomocao()
		return
	if is_instance_valid(combate) and not ReacaoDeGolpe.paralisado(self) and combate.atualizar(delta):
		return
	super._physics_process(delta)
	if is_instance_valid(combate):
		combate.locomocao()


func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, knockback: Vector3 = Vector3.ZERO, hitstun: float = 0.0) -> void:
	# Pesado: golpe não o empurra durante aviso/investida (senão a faixa vermelha mentiria).
	if is_instance_valid(combate) and combate.ativo():
		knockback = Vector3.ZERO
	super.take_damage(amount, from_pos, knockback, hitstun)
	if vivo() and is_instance_valid(combate):
		combate.reagir_ao_golpe()


func ao_paralisar(_segundos: float) -> void:
	if is_instance_valid(combate):
		combate.pausar()


func _tentar_atacar(quem: Node3D, distancia: float) -> void:
	if is_instance_valid(combate):
		combate.escolher(quem, distancia)


func _morrer() -> void:
	if is_instance_valid(combate):
		combate.morreu()
	super._morrer()


func manter_ativo_para_lod() -> bool:
	return true          # chefe de evento: sempre animado (o farol e a barra o mostram de longe)
