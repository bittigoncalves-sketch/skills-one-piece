class_name VariantesDeHumanoide
extends RefCounted
# ============================================================================
#  VARIANTES DE PIRATA, MARINHEIRO E BANDIDO (26/11/2026, pedido do dono).
#  5 corpos por ficha: 3 masculinos (`_m1.._m3`) e 2 femininos (`_f1`, `_f2`), todos arte PRÓPRIA (`mapas/modelos/pi_<ficha>_<v>.glb`,
#  gerados por `tools/mine_piece/variantes_humanoides.py`; textura do Codex). Quem monta o personagem pede o modelo por aqui: a ficha segue
#  uma só (vida, IA, golpes do mod); só o corpo muda. O bandido NÃO tem mais corpo "de mod" nem "Base com roupa": só estes cinco.
#  Atiradores de mosquete: UMA variante por sexo (`bandit_m3`, `bandit_f2`); as outras três usam o terçado curvo.
# ============================================================================
const FICHAS: Array[String] = ["pirate", "marine", "bandit"]
const SUFIXOS: Array[String] = ["m1", "m2", "m3", "f1", "f2"]
const ATIRADORES: Array[String] = ["pi_bandit_m3", "pi_bandit_f2"]


static func tem(ficha_id: String) -> bool:
	return ficha_id in FICHAS


static func ids(ficha_id: String) -> Array[String]:
	var saida: Array[String] = []
	for s in SUFIXOS:
		saida.append("pi_%s_%s" % [ficha_id, s])
	return saida


static func e_variante(modelo_id: String) -> bool:
	for f in FICHAS:
		if modelo_id.begins_with("pi_%s_" % f):
			return true
	return false


static func e_feminina(modelo_id: String) -> bool:
	return e_variante(modelo_id) and modelo_id.get_slice("_", 2).begins_with("f")


static func e_atirador(modelo_id: String) -> bool:
	return modelo_id in ATIRADORES


## O corpo de `ficha_id` para a semente dada (a mesma semente dá sempre o mesmo corpo). Sem os .glb (outra máquina) devolve `modelo_id`.
static func escolher(ficha_id: String, modelo_id: String, semente: int) -> String:
	if not tem(ficha_id) or e_variante(modelo_id):
		return modelo_id
	var lista := ids(ficha_id)
	var escolhido := lista[posmod(semente, lista.size())]
	return escolhido if ResourceLoader.exists("res://mapas/modelos/%s.glb" % escolhido) else modelo_id
