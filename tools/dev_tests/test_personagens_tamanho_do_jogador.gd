extends SceneTree
## PERSONAGENS MINE PIECE × TAMANHO DO JOGADOR (26/11/2026, pedido do dono: NPCs com o tamanho próximo ao do jogador).
## Os humanoides comuns (ficha.altura 1,7–1,9 m) têm que ficar a 0,9–1,3× o corpo do jogador (era 1,36×; alguns modelos são mais altos de nascença); gigantes e altura própria não mudam.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_personagens_tamanho_do_jogador.gd
func _altura(n: Node) -> float:
	var lo := 1e9
	var hi := -1e9
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or str(mi.name) in ["Nome", "BocaFalante", "Quadro"]:
			continue
		var a: AABB = mi.global_transform * mi.mesh.get_aabb()
		lo = minf(lo, a.position.y)
		hi = maxf(hi, a.end.y)
	return hi - lo


var _ok_n := 0
var _falhas := 0


func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
	else:
		_falhas += 1
		print("  FALHOU: " + msg)


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	var ref := NpcDaIlha.new()
	ref.tipo = "npc_comida"
	root.add_child(ref)
	await process_frame
	var h_ref := _altura(ref.get_node("Corpo"))
	print("JOGADOR(corpo de NPC) %.2f m" % h_ref)
	var x := 5.0
	var humanoides := 0
	var gigantes := 0
	for fid: String in DadosEastBlue.ids():
		var ficha := DadosEastBlue.ficha(fid)
		var modelo := str(ficha.get("modelo", ""))
		var p := PersonagemMinePiece.new()
		p.montar(ficha, modelo)
		p.position = Vector3(x, 0, 0)
		x += 4.0
		root.add_child(p)
		await process_frame
		await process_frame
		var h := _altura(p)
		var a := float(ficha.get("altura", 1.8))
		if a >= 1.7 and a <= 1.9:
			humanoides += 1
			_ok(h / h_ref >= 0.9 and h / h_ref <= 1.3, "%s (%s): %.2f m = %.2f× o jogador" % [fid, modelo, h, h / h_ref])
		elif a >= 10.0:
			gigantes += 1
			_ok(h / h_ref > 2.0, "%s: gigante segue gigante (%.2f×)" % [fid, h / h_ref])
		p.queue_free()
	_ok(humanoides >= 40, "mediu %d humanoides comuns" % humanoides)
	_ok(gigantes >= 2, "mediu %d gigantes" % gigantes)
	print("PERSONAGENS_TAMANHO %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)
