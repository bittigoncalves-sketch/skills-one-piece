extends RefCounted
## ARMA PRESA ÀS COSTAS que vai para a mão nos golpes de arma (23/12/2026: jitte do Smoker). O modelo traz UM nó `ArmaGuardada` no tronco, desenhado
## no espaço da mão (empunhadura na origem, ponta para −Z). Nos clipes de arma ele passa para o `itemMainHand`; nos outros volta às costas.
## Só visual e só na troca de clipe (nada por quadro); vale também para o corpo que o convidado do co-op vê, que toca os mesmos clipes.

const NO := "ArmaGuardada"
## Começo do nome dos clipes em que a arma está na mão. `right_arm_up` é a preparação dos golpes de arma na tabela dos chefes.
const NA_MAO: Array[String] = ["sword", "right_arm_up"]


static func instalar(modelo: Node3D, anim: AnimationPlayer) -> void:
	if modelo == null or anim == null:
		return
	var arma := modelo.find_child(NO, true, false) as Node3D
	var mao := modelo.find_child("itemMainHand", true, false) as Node3D
	if arma == null or mao == null:
		return
	var costas := arma.get_parent() as Node3D
	var guardada := arma.transform
	arma.owner = null                    # muda de pai em jogo: sem dono de cena
	anim.current_animation_changed.connect(func(clipe: String) -> void: _trocar(arma, mao, costas, guardada, clipe))


static func na_mao(clipe: String) -> bool:
	return NA_MAO.any(func(inicio: String) -> bool: return clipe.begins_with(inicio))


static func _trocar(arma: Node3D, mao: Node3D, costas: Node3D, guardada: Transform3D, clipe: String) -> void:
	if clipe == "" or not is_instance_valid(arma) or not is_instance_valid(mao) or not is_instance_valid(costas):
		return
	var destino := mao if na_mao(clipe) else costas
	if arma.get_parent() == destino:
		return
	arma.get_parent().remove_child(arma)
	destino.add_child(arma)
	arma.transform = Transform3D.IDENTITY if destino == mao else guardada
