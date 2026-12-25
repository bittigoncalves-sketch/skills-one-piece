extends Node
## FERRAMENTA NA MÃO (17/12/2026): mostra o modelo do remaster do item selecionado na barra (picareta, machado, pá, espada de ferro, mosquete).
## Só visual: o efeito continua em `ItensDeBloco` (velocidade de quebra, dano da espada). Sai de cena quando a espada/o machado da história estão na mão.
## GATILHO: replicar quando o convidado do co-op ganhar mochila (hoje só o anfitrião tem).

var progressao: ProgressaoDoPersonagem
var _visual: Node3D
var _nome := ""


## Nome do modelo que deveria estar na mão agora ("" = nenhum).
func desejado() -> String:
	if progressao == null or progressao.inventario == null:
		return ""
	for outro in ["EspadaDaHistoria", "MachadoDaHistoria"]:
		var arma := get_parent().get_node_or_null(outro)
		if arma != null and arma.ativa:
			return ""
	return ItensDoRemaster.NA_MAO.get(InventarioMinecraft.id_de(progressao.inventario.na_mao()), "")


func _process(_delta: float) -> void:
	var rig = get_parent().get("_rig")
	var mao: Node3D = rig.item_handle if rig != null else null
	var nome := desejado() if is_instance_valid(mao) else ""
	if nome == _nome and (nome == "" or (is_instance_valid(_visual) and _visual.get_parent() == mao)):
		return
	_tirar()
	_nome = nome
	var cena := ItensDoRemaster.cena(nome) if nome != "" else null
	if cena == null:
		return
	_visual = cena.instantiate() as Node3D
	_visual.name = "FerramentaDoRemaster"
	if nome == "mosquete":
		_visual.rotation.x = PI * 0.5          # o cano (−Z) acompanha a direção em que uma lâmina apontaria
	elif nome == "machado_de_ferro":
		_visual.rotation.y = PI * 0.5          # fio no plano do corte, como o machado da história
	mao.add_child(_visual)
	var escala := mao.global_basis.get_scale()
	_visual.scale = Vector3(1.0 / escala.x, 1.0 / escala.y, 1.0 / escala.z)


func _tirar() -> void:
	if is_instance_valid(_visual):
		_visual.get_parent().remove_child(_visual)
		_visual.queue_free()
	_visual = null


func _exit_tree() -> void:
	_tirar()
