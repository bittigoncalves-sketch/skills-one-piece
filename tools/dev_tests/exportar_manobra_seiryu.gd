extends SceneTree
## Despeja a tabela `seiryu_manobra.gd` quadro a quadro (30 fps) para o Blender gerar as mesmas animações do jogo.
## Uso: SAIDA=remaster/0.1/uo_uo_seiryu/manobra_seiryu.json godot --headless --path . --script tools/dev_tests/exportar_manobra_seiryu.gd
const Manobra = preload("res://src/combat/akumas/seiryu_manobra.gd")
const Poses = preload("res://src/anim/AkumaPoses.gd")
const Kanabo = preload("res://src/combat/akumas/seiryu_kanabo.gd")
const FPS := 30.0

## [id do clipe, quadro inicial no Blender, quadros do clipe]
const CLIPES := {"Z": [1, 28], "X": [121, 28], "C": [241, 41], "V": [361, 76], "B": [481, 51], "N": [601, 97]}
const ID := {"Z": "akg_seiryu_z", "X": "akg_seiryu_x", "C": "akg_seiryu_c", "V": "akg_seiryu_v", "B": "akg_seiryu_b"}
## N: carga até o ápice (0,96 s), segura, solta a partir de 1,66 s.
const N_APICE := 0.96
const N_SOLTA_EM := 1.66


func _init() -> void:
	var saida := {"fps": FPS, "costas_pomo": _v(Kanabo.COSTAS_POMO), "costas_eixo": _v(Kanabo.COSTAS_EIXO.normalized()), "sacar_s": Kanabo.SACAR_S,
		"guardar_s": Kanabo.GUARDAR_S, "segura_atras": Kanabo.SEGURA_ATRAS, "mao_l_ao_longo": Kanabo.MAO_L_AO_LONGO, "clipes": {}}
	for k in CLIPES:
		var ini: int = CLIPES[k][0]
		var n: int = CLIPES[k][1]
		var quadros := []
		for i in n:
			var t := i / FPS
			var corpo: Array
			var maca: Dictionary
			var com_maca := false
			if k == "N":
				if t < N_SOLTA_EM:
					var tc := minf(t, N_APICE)
					corpo = Manobra.corpo("akg_seiryu_n_carga", tc / 3.2, Poses.NEUTRO)
					maca = Manobra.maca("akg_seiryu_n_carga", tc)
					com_maca = true
				else:
					var ts := t - N_SOLTA_EM
					corpo = Manobra.corpo("akg_seiryu_n_solta", ts / 1.2, Poses.NEUTRO)
					maca = Manobra.maca("akg_seiryu_n_solta", ts)
					com_maca = ts < 1.2
			else:
				var id: String = ID[k]
				var dur: float = Manobra.TEMPOS[id][0]
				corpo = Manobra.corpo(id, minf(t / dur, 1.0), Poses.NEUTRO)
				maca = Manobra.maca(id, t)
				com_maca = Manobra.com_maca(id) and t <= dur + 0.0001
			quadros.append({"f": ini + i, "corpo": corpo.map(_v), "yaw": maca.yaw, "pitch": maca.pitch, "mao": _v(maca.mao), "maca": com_maca})
		saida.clipes[k] = quadros
	var f := FileAccess.open(OS.get_environment("SAIDA"), FileAccess.WRITE)
	f.store_string(JSON.stringify(saida))
	f.close()
	print("MANOBRA exportada: ", OS.get_environment("SAIDA"))
	quit(0)


func _v(v: Vector3) -> Array:
	return [snappedf(v.x, 0.00001), snappedf(v.y, 0.00001), snappedf(v.z, 0.00001)]
