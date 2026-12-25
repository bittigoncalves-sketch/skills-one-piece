extends SceneTree
## Exporta a textura procedural usada por AkumaGolpe.material_vivo.

func _init() -> void:
	_exportar.call_deferred()

func _exportar() -> void:
	var golpe = load("res://src/combat/akumas/golpes/golpe_base.gd")
	var textura: ImageTexture = golpe._veios()
	var erro := textura.get_image().save_png("res://remaster/0.1/uo_uo_seiryu/veios_godot.png")
	print("SEIRYU_VEIOS status=", erro)
	quit(0 if erro == OK else 1)
