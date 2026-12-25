class_name ObjetosDasCasas
extends Node
# ============================================================================
#  OBJETOS DAS CASAS (27/11/2026) — o resto da mobília responde ao E:
#   - baú: abre/fecha a tampa (peça `BauTampa_<i>` do GLB, dobradiça atrás); vazio por ora;
#   - lampião e lareira: acendem/apagam uma OmniLight3D de verdade (nasce acesa, como as
#     casas já eram; some por distância, sem sombra, para dezenas de luzes não pesarem);
#   - estante, barril, mesa: "examinar" (mensagem). Não guardam itens: sem pedido de loot, sem YAGNI.
#  Marcadores `<Tipo>_<i>` (empties) vêm de `tools/blender/casas_vila.py`; quem os acha é
#  `CasasInterativas.registrar_modelo`. Mesmo contrato de E da HUD (`dica`/`interagir`).
#  Gatilho: se um baú precisar guardar item/ouro, trocar `_baú` por um inventário do save.
# ============================================================================
signal aviso(texto: String)

const ALCANCE := 2.0
const ABERTURA_TAMPA := deg_to_rad(105.0)
const SEGUNDOS_TAMPA := 0.35
const TIPOS := ["Bau", "Lampiao", "Lareira", "Estante", "Barril", "Mesa", "Forja", "Fole", "Bigorna", "Balcao", "Fogao", "Escada"]
const NOMES := {"Bau": "baú", "Lampiao": "lampião", "Lareira": "lareira", "Estante": "estante", "Barril": "barril", "Mesa": "mesa", "Forja": "forja", "Fole": "fole", "Bigorna": "bigorna", "Balcao": "balcão", "Fogao": "fogão", "Escada": "escada"}
## Escada: marcadores `Escada_b_<i>` (pé) e `Escada_t_<i>` (patamar de cima); E num deles leva ao outro.
const ALCANCE_ESCADA := 1.9

const LUZ := {"Lampiao": [Color(1.0, 0.82, 0.45), 1.3, 6.0], "Lareira": [Color(1.0, 0.48, 0.18), 2.0, 7.5],
	"Forja": [Color(1.0, 0.4, 0.1), 2.2, 7.0], "Fogao": [Color(1.0, 0.5, 0.2), 1.4, 5.0]}

var jogador_de: Callable
## {no, tipo, luz: OmniLight3D|null, tampa: Node3D|null, base: Basis, aberto: bool}
var objetos: Array[Dictionary] = []


func registrar(no: Node3D, tipo: String) -> void:
	for o in objetos:
		if o["no"] == no:
			return
	var reg := {"no": no, "tipo": tipo, "luz": null, "tampa": null, "base": Basis.IDENTITY, "aberto": false}
	if LUZ.has(tipo):
		var cfg: Array = LUZ[tipo]
		var luz := OmniLight3D.new()
		luz.name = "LuzDoObjeto"
		luz.light_color = cfg[0]
		luz.light_energy = cfg[1]
		luz.omni_range = cfg[2]
		luz.shadow_enabled = false
		luz.distance_fade_enabled = true
		luz.distance_fade_begin = 14.0
		luz.distance_fade_length = 4.0
		no.add_child(luz)
		reg["luz"] = luz
	elif tipo == "Escada":
		var p := String(no.name).split("_")      # [Escada, b|t, i]
		var outro := "Escada_%s_%s" % ["t" if p[1] == "b" else "b", p[2]]
		reg["destino"] = no.get_parent().find_child(outro, true, false)
		reg["sobe"] = p[1] == "b"
	elif tipo == "Bau":
		var indice := String(no.name).get_slice("_", 1)
		var tampa := no.get_parent().find_child("BauTampa_" + indice, true, false) as Node3D
		if tampa != null:
			reg["tampa"] = tampa
			reg["base"] = tampa.basis
	objetos.append(reg)


func podar() -> void:
	objetos.assign(objetos.filter(func(o: Dictionary) -> bool: return is_instance_valid(o["no"])))


func candidato() -> Dictionary:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if not is_instance_valid(j):
		return {}
	var melhor := {}
	var distancia := ALCANCE
	for o in objetos:
		var no := _no_vivo(o["no"])
		if not is_instance_valid(no) or not no.is_inside_tree():
			continue
		var d := Vector2(j.global_position.x - no.global_position.x, j.global_position.z - no.global_position.z).length()
		var alcance := ALCANCE_ESCADA if o["tipo"] == "Escada" else ALCANCE
		if d < minf(distancia, alcance) and absf(j.global_position.y - no.global_position.y) < (1.8 if o["tipo"] == "Escada" else 2.2):
			melhor = o
			distancia = d
	return melhor


func dica() -> String:
	var o := candidato()
	if o.is_empty():
		return ""
	match o["tipo"]:
		"Bau":
			return "E — fechar o baú" if o["aberto"] else "E — abrir o baú"
		"Lampiao":
			return "E — apagar o lampião" if (o["luz"] as OmniLight3D).visible else "E — acender o lampião"
		"Lareira", "Forja", "Fogao":
			var n: String = NOMES[o["tipo"]]
			var art := "o" if o["tipo"] == "Fogao" else "a"
			return "E — apagar %s %s" % [art, n] if (o["luz"] as OmniLight3D).visible else "E — acender %s %s" % [art, n]
		"Escada":
			return "E — subir a escada" if o["sobe"] else "E — descer a escada"
		"Barril", "Fole", "Bigorna", "Balcao", "Fogao":
			return "E — examinar o %s" % NOMES[o["tipo"]]
	return "E — examinar a %s" % NOMES[o["tipo"]]


func interagir() -> bool:
	var o := candidato()
	if o.is_empty():
		return false
	usar(o)
	return true


func usar(o: Dictionary) -> void:
	match o["tipo"]:
		"Bau":
			o["aberto"] = not o["aberto"]
			var tampa := _no_vivo(o["tampa"])
			if tampa != null:
				var alvo: Basis = (o["base"] as Basis) * Basis(Vector3.RIGHT, -ABERTURA_TAMPA if o["aberto"] else 0.0)
				var t := create_tween()
				t.tween_property(tampa, "basis", alvo, SEGUNDOS_TAMPA).set_trans(Tween.TRANS_SINE)
			aviso.emit("Baú aberto  ·  está vazio" if o["aberto"] else "Baú fechado")
		"Lampiao", "Lareira", "Forja", "Fogao":
			var luz := o["luz"] as OmniLight3D
			luz.visible = not luz.visible
			var feminino: bool = o["tipo"] in ["Lareira", "Forja"]
			var nome: String = NOMES[o["tipo"]].capitalize()
			aviso.emit("%s %s" % [nome, ("acesa" if feminino else "aceso") if luz.visible else ("apagada" if feminino else "apagado")])
		"Escada":
			var destino := _no_vivo(o["destino"])
			var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
			if destino != null and is_instance_valid(j):
				var altura := clampf(j.global_position.y - (_no_vivo(o["no"])).global_position.y, 0.0, 1.4)
				j.global_position = destino.global_position + Vector3(0, altura + 0.05, 0)
				j.velocity = Vector3.ZERO
				aviso.emit("Andar de cima" if o["sobe"] else "Andar de baixo")
		"Estante":
			aviso.emit("Estante com livros e panos dobrados")
		"Barril":
			aviso.emit("Barril lacrado")
		"Mesa":
			aviso.emit("Mesa de madeira")
		"Fole":
			aviso.emit("Fole de couro")
		"Bigorna":
			aviso.emit("Bigorna de ferro, marcada por marteladas")
		"Balcao":
			aviso.emit("Balcão da estalagem")

## Nó guardado numa lista que pode ter sido liberado (ilha descarregada): `as Node3D` num objeto liberado dá erro e ABORTA a função
## (antes de 03/12/2026 isso travava portas/assentos/objetos depois de sair da Ilha Inicial). Confere a validade ANTES do cast.
static func _no_vivo(v: Variant) -> Node3D:
	return v as Node3D if is_instance_valid(v) else null
