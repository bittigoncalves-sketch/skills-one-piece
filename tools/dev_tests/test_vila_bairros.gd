extends SceneTree
## Vila da Ilha Inicial em bairros (26/11/2026): confere o MAPA REAL gravado por `reorganizar_vila.gd`. Roda com --headless.
const Layout := preload("res://tools/mapa_ilha/layout_vila.gd")
var _falhas := 0
var _total := 0


func _ok(c: bool, msg: String) -> void:
	_total += 1
	if not c:
		_falhas += 1
	print(("OK: " if c else "FALHOU: ") + msg)


func _initialize() -> void:
	var lido := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	_ok(lido["ok"], "o mapa carrega e valida")
	var mapa: Dictionary = lido["mapa"]
	var por_grupo := {}
	var ids := {}
	for p: Dictionary in mapa["pecas"]:
		ids[p["id"]] = p
		por_grupo[String(p.get("grupo", ""))] = int(por_grupo.get(String(p.get("grupo", "")), 0)) + 1
	var grupos := {}
	for g: Dictionary in mapa["grupos"]:
		grupos[g["id"]] = g["pai"]
	for g in ["vila_comercial", "vila_residencial", "vila_civico"]:
		_ok(grupos.get(g, "") == "vila" and int(por_grupo.get(g, 0)) >= 5, "bairro %s existe dentro de `vila` (%d peças)" % [g, int(por_grupo.get(g, 0))])
	var casas := 0
	for id: String in ids:
		if String(ids[id].get("modelo", "")) in ["vila_casa_pequena", "vila_casa_media", "vila_casa_sobrado"]:
			casas += 1
	_ok(casas >= 10, "há pelo menos 10 casas voxel com interior (%d)" % casas)
	for id in Layout.MANTER:
		_ok(ids.has(id), "peça preservada: " + id)
	_ok(ids.has("vila_estalagem_1") and ids.has("vila_ferraria_1"), "estalagem e ferraria novas no bairro comercial")
	for velho in ["fantasy_inn_1", "blacksmith_1", "house-k6tp5nfud2_1", "hut_1", "shack_1"]:
		_ok(not ids.has(velho), "casa solta antiga removida: " + velho)
	# o spawn e o centro da praça seguem livres de prédios novos
	var spawn: Vector3 = mapa["spawn"]["posicao"]
	var livre := true
	for id: String in ids:
		var p: Dictionary = ids[id]
		if not String(p.get("grupo", "")).begins_with("vila_"):
			continue
		var pos: Vector3 = p["posicao"]
		if Vector2(pos.x, pos.z).distance_to(Vector2(spawn.x, spawn.z)) < 6.0 and not String(p["modelo"]).begins_with("vila_poste") and not String(p["modelo"]).begins_with("vila_placa"):
			livre = false
	_ok(livre, "nada novo (fora placas e postes) a menos de 6 m do ponto de nascimento")
	# postes e placas não ficam no leito das estradas nem a menos de 5 m do ponto de nascimento
	var ruas := [Layout.RUA_PORTO, Layout.RUA_SUL, Layout.RUA_NORTE]
	var bem_colocados := true
	for id: String in ids:
		var q: Dictionary = ids[id]
		if not (String(q.get("modelo", "")) in ["vila_poste", "vila_placa"]):
			continue
		var pq := Vector2((q["posicao"] as Vector3).x, (q["posicao"] as Vector3).z)
		if pq.distance_to(Vector2(spawn.x, spawn.z)) < 5.0:
			bem_colocados = false
		for rua in ruas:
			for i in (rua as Array).size() - 1:
				var a: Vector2 = rua[i]
				var b: Vector2 = rua[i + 1]
				var perto := Geometry2D.get_closest_point_to_segment(pq, a, b)
				if pq.distance_to(perto) < 4.0:
					bem_colocados = false
					print("  no leito/spawn: ", id)
	_ok(bem_colocados, "postes e placas fora do leito das estradas e longe do nascimento")
	var bancos := 0
	var pequenos := 0
	for id: String in ids:
		if String(ids[id].get("modelo", "")) == "bench":
			bancos += 1
			if (ids[id]["tamanho"] as Vector3).x < 2.8:
				pequenos += 1
	_ok(bancos >= 4 and pequenos == 0, "bancos da praça aumentados (%d bancos, comprimento >= 2,8 m; %d pequenos)" % [bancos, pequenos])
	print("VILA_BAIRROS: %d verificações, %d falhas" % [_total, _falhas])
	quit(1 if _falhas > 0 else 0)
