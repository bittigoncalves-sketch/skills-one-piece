class_name YamiImunidade
extends RefCounted
## Imunidade a dano da Yami (Z, X e C), UMA primitiva reaproveitada (pedido do dono, 09/12/2026): o `Player.take_damage` já recusa dano com a meta `imune_akuma`.
## Várias fontes ("z", "x", "c") podem estar ligadas ao mesmo tempo; a meta só cai quando a última sai. Quem ABSORVE (o X) se registra como `absorvedor`:
## o dano e o empurrão recusados viram carga dele em vez de sumir.
## KAIROSEKI (metal que ainda não existe): quem ataca com a meta `kairoseki` ignora a imunidade — o gancho está em `bloqueia()`; falta só o metal marcar o autor.

const META := "imune_akuma"
const FONTES := "_imune_akuma_fontes"
const ABSORVEDOR := "_absorvedor_akuma"


static func ligar(quem: Node, fonte: String) -> void:
	if quem == null or not is_instance_valid(quem):
		return
	var fontes: Dictionary = quem.get_meta(FONTES, {})
	fontes[fonte] = true
	quem.set_meta(FONTES, fontes)
	quem.set_meta(META, true)


static func desligar(quem: Node, fonte: String) -> void:
	if quem == null or not is_instance_valid(quem):
		return
	var fontes: Dictionary = quem.get_meta(FONTES, {})
	fontes.erase(fonte)
	quem.set_meta(FONTES, fontes)
	if fontes.is_empty():
		quem.set_meta(META, false)
		if quem.has_meta(ABSORVEDOR):
			quem.remove_meta(ABSORVEDOR)


static func ativa(quem: Node) -> bool:
	return quem != null and is_instance_valid(quem) and bool(quem.get_meta(META, false))


static func registrar_absorvedor(quem: Node, absorvedor: Object) -> void:
	quem.set_meta(ABSORVEDOR, absorvedor)


## Chamada pelo `Player.take_damage` antes de aplicar o dano. true = o golpe foi recusado (e, se há absorvedor, somado à carga).
static func bloqueia(quem: Node, dano: float, autor: Node, origem: Vector3) -> bool:
	if not ativa(quem):
		return false
	if autor != null and is_instance_valid(autor) and bool(autor.get_meta("kairoseki", false)):
		return false
	var absorvedor: Variant = quem.get_meta(ABSORVEDOR) if quem.has_meta(ABSORVEDOR) else null
	if absorvedor != null and is_instance_valid(absorvedor) and absorvedor.has_method("absorver"):
		absorvedor.absorver(dano, origem)
	return true
