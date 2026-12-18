extends SceneTree
## SONDA CO-OP DOS EVENTOS DA DAWN — LADO CONVIDADO (04/12/2026). Suba DEPOIS de net_eventos_dawn_host_probe.gd.
var falhas := 0
const CHEFE := "dawn_animal_javali_rei"

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func _chefe(esp: EspelhoDeEntidades) -> Node3D:
	for m in esp._marcadores.values():
		if is_instance_valid(m) and m.get("especie") == CHEFE:
			return m
	return null

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	# mapa REAL: a fixture não tem o terreno da Dawn (o chefe caía no vazio na 1ª rodada)
	modo.set("progresso_forcado", "user://coop_eventos_cliente.json")
	ok(root.get_node("GameFlow").join_room("127.0.0.1", 24565), "CONVIDADO: join_room")
	for i in 1800:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado"):
			break
	ok(current_scene != null and current_scene.is_in_group("modo_historia_convidado"), "CONVIDADO: cena do convidado aberta")
	ok(current_scene.get("eventos_da_dawn") == null, "CONVIDADO: não roda agenda de eventos própria (só o servidor decide)")
	var esp: EspelhoDeEntidades = current_scene.get_node_or_null("EspelhoDeEntidades")
	var chefe: Node3D = null
	for i in 36000:
		await physics_frame
		chefe = _chefe(esp) if esp != null else null
		if chefe != null:
			break
	ok(chefe != null, "CONVIDADO: vê o Javali-Rei do evento (mesmo modelo, pela espécie)")
	var chave: String = chefe.get_meta("chave_coop", "") if chefe != null else ""
	var vida_cheia := esp.vida_mostrada(chave) if chave != "" else ""
	var caiu := false
	for i in 1500:
		await physics_frame
		if chave != "" and esp.vida_mostrada(chave) != vida_cheia and esp.vida_mostrada(chave) != "":
			caiu = true
			break
	print("CONVIDADO: vida mostrada %s -> %s" % [vida_cheia, esp.vida_mostrada(chave) if chave != "" else "?"])
	ok(caiu, "CONVIDADO: a vida do chefe acompanha o servidor")
	var sumiu := false
	for i in 1500:
		await physics_frame
		if _chefe(esp) == null:
			sumiu = true
			break
	ok(sumiu, "CONVIDADO: o chefe some quando o evento termina no servidor")
	print("CONVIDADO FIM falhas=%d" % falhas)
	quit(falhas)
