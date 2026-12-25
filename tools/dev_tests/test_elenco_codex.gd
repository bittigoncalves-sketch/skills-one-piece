extends SceneTree
## Elenco do Codex (17/12/2026): os corpos existem, animam e substituem os modelos certos.
var falhas := 0

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	for nome in ["arlong", "chew", "hatchan", "kuroobi", "kaneshiro", "pisaro", "shioyaki", "take", "mohji", "cabaji", "alvida",
			"buggy_secundario_01", "buggy_secundario_02", "buggy_secundario_03", "koby", "usopp", "sanji", "robin"]:
		var c := VariantesDeHumanoide.objeto_de_cena("pi_%s_ref" % nome)
		var a: AnimationPlayer = c.find_child("AnimationPlayer", true, false) if c != null else null
		ok(a != null and a.has_animation("idle") and a.has_animation("walk"), nome + ": corpo animado")
		if c != null: c.free()
	for par in [["mp_arlong", "arlong"], ["mp_chu", "chew"], ["mp_coby", "koby"], ["npc_usopp", "usopp"], ["npc_sanji_baratie", "sanji"], ["mp_alvida_2", "alvida"]]:
		ok(VariantesDeHumanoide.substituto(par[0]) == "pi_%s_ref" % par[1], "%s → %s" % par)
	ok(VariantesDeHumanoide.substituto("mp_alvida") == "", "a Alvida chefe do East Blue continua como estava")
	var peixe := PersonagemMinePiece.new()
	peixe.montar(DadosEastBlue.ficha("pirate_fishman"), "mp_pirate_fishman1")
	ok(peixe.modelo_visual_id in ["pi_kaneshiro_ref", "pi_pisaro_ref", "pi_shioyaki_ref", "pi_take_ref"], "homem-peixe: " + peixe.modelo_visual_id)
	var mohji := PersonagemMinePiece.new()
	mohji.set_meta("corpo", "pi_mohji_ref")
	mohji.montar(DadosEastBlue.ficha("pirate"), "mp_pirate_pirate4")
	ok(mohji.modelo_visual_id == "pi_mohji_ref", "Mohji usa o corpo dele")
	peixe.free(); mohji.free()
	var Selvagem = load("res://src/historia/captura/personagem_selvagem.gd")
	var robin = Selvagem.new()
	ok(robin.montar("robin"), "Robin selvagem monta")
	robin.free()
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
