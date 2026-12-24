extends SceneTree
## Dio (23/12/2026): corpo com animações, loja só com a flecha do Stand, compra e lugar no cais.
var _ok := 0
var _f := 0
func ok(c: bool, n: String) -> void:
	if c: _ok += 1
	else: _f += 1
	print("  %s %s" % ["✅" if c else "FALHA", n])
func _init() -> void: rodar.call_deferred()
func rodar() -> void:
	await process_frame
	var cena := load("res://mapas/modelos/pi_dio_ref.glb") as PackedScene
	ok(cena != null, "o modelo carrega")
	if cena != null:
		var m := cena.instantiate()
		root.add_child(m)
		var ap := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
		ok(ap != null and ap.has_animation("idle") and ap.has_animation("walk"), "tem parado e andar")
		ok(m.find_children("Dio_*", "MeshInstance3D", true, false).size() == 7, "sete partes, uma por osso")
	ok(NpcDaIlha.FICHAS.has("npc_dio"), "é um tipo de NPC")
	ok(NpcsDoCais.TIPOS.has("npc_dio"), "fica na fileira do cais")
	var prog := ProgressaoDoPersonagem.new()
	prog.ouro = 1000000
	var loja = load("res://src/historia/npcs/loja_do_dio.gd").new()
	var l: Array = loja.linhas(prog, null)
	ok(l.size() == ItensDeFruta.STANDS.size() and l.all(func(x): return ItensDeFruta.STANDS.has(x.get("id", ""))), "vende as flechas de todos os Stands, e só elas %s" % [l.map(func(x): return x.get("id", ""))])
	var antes: int = prog.quantas_akuma("ocean_man")
	var aviso: String = loja.executar(prog, null, "comprar", "ocean_man")
	ok(prog.quantas_akuma("ocean_man") == antes + 1 and aviso.contains("Flecha"), "comprar entrega a flecha (%s)" % aviso)
	print("NPC_DIO %d ok, %d falhas" % [_ok, _f])
	quit(1 if _f > 0 else 0)
