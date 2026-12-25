extends SceneTree
## Planta da Dawn Island vista de cima, desenhada dos DADOS do mapa (sem renderizar, sem janela) — 03/12/2026.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/planta_ilha_dawn.gd
## Saída: art_src/validation/dawn_island/planta.png (1 px = 1 m; norte = Goa em cima). Cores: solo do terreno
## sombreado pela altura; peças como retângulos (vermelho = construção, cinza = muro, marrom = lixo, verde-escuro = árvore,
## amarelo = NPC). Imprime a altura máxima e a de cada zona.

const MAPA := "res://mapas/historia/baseplate.json"
const SAIDA := "res://art_src/validation/dawn_island/planta.png"
const CENTRO := Vector2(2250, 0)
const MEIA := 280.0
const COR_SOLO := [Color("#7fb35a"), Color("#6aa84f"), Color("#a07a4f"), Color("#e8d8a0"), Color("#8a8a8a"), Color("#3f7a3a"), Color("#5c4a3a")]


func _init() -> void:
	var lido := MapaArquivo.carregar(MAPA)
	if not lido["ok"]:
		push_error("mapa inválido")
		quit(1)
		return
	var terrenos: Array = []
	var modelos: Array = []
	for p: Dictionary in lido["mapa"]["pecas"]:
		var pos: Vector3 = p["posicao"]
		if absf(pos.x - CENTRO.x) > MEIA + 40.0 or absf(pos.z - CENTRO.y) > MEIA + 40.0:
			continue
		if p["tipo"] == "terreno":
			terrenos.append(p)
		elif p["tipo"] == "modelo":
			modelos.append(p)
	var lado := int(MEIA * 2.0)
	var img := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	img.fill(Color("#2f6f9f"))
	var alturas := PackedFloat32Array()
	alturas.resize(lado * lado)
	alturas.fill(-99.0)
	var maxima := -INF
	for py in lado:
		for px in lado:
			var w := CENTRO + Vector2(px - MEIA + 0.5, py - MEIA + 0.5)
			for t: Dictionary in terrenos:
				var pos: Vector3 = t["posicao"]
				var tam: Vector3 = t["tamanho"]
				var lx := w.x - pos.x
				var lz := w.y - pos.z
				if absf(lx) <= tam.x * 0.5 and absf(lz) <= tam.z * 0.5:
					var y: float = pos.y + TerrenoDoMapa.altura_local(t["relevo"], tam, lx, lz)
					alturas[py * lado + px] = y
					maxima = maxf(maxima, y)
					var s: int = TerrenoDoMapa.solo_local(t["relevo"], tam, lx, lz)
					var cor: Color = COR_SOLO[clampi(s, 0, COR_SOLO.size() - 1)]
					if y < 0.0:
						cor = cor.lerp(Color("#2f6f9f"), clampf(-y / 1.3, 0.0, 1.0))
					img.set_pixel(px, py, cor)
					break
	# Sombreado: luz vindo do noroeste.
	for py in range(1, lado):
		for px in range(1, lado):
			var h := alturas[py * lado + px]
			if h < -50.0:
				continue
			var d := h - alturas[(py - 1) * lado + px - 1]
			var c := img.get_pixel(px, py)
			img.set_pixel(px, py, c.lightened(clampf(d * 0.25, 0.0, 0.4)) if d > 0.0 else c.darkened(clampf(-d * 0.25, 0.0, 0.4)))
			if int(h) % 4 == 0 and int(alturas[(py - 1) * lado + px]) % 4 != 0:
				img.set_pixel(px, py, c.darkened(0.25))       # curva de nível a cada 4 m
	for m: Dictionary in modelos:
		var id := String(m["id"])
		var cor := Color("#d23b3b")
		if id.begins_with("dw_muro"):
			cor = Color("#cfcfcf")
		elif id.begins_with("dw_lixo"):
			cor = Color("#7a4a20")
		elif id.begins_with("deco_"):
			cor = Color("#1f4f1c") if String(m["modelo"]).contains("tree") else Color("#4f8f3c")
		elif id.begins_with("dw_personagem"):
			cor = Color("#ffe14a")
		var pos: Vector3 = m["posicao"]
		var tam: Vector3 = m["tamanho"]
		var giro := deg_to_rad(float(m["rotacao_graus"].y))
		var meia := Vector2(tam.x, tam.z) * 0.5
		if id.begins_with("deco_"):
			meia = Vector2.ONE * maxf(1.0, minf(meia.x, meia.y) * 0.5)
		if id.begins_with("dw_personagem"):
			meia = Vector2(1.5, 1.5)
		var passo := 0.5
		var ax := -meia.x
		while ax <= meia.x:
			var az := -meia.y
			while az <= meia.y:
				var r := Vector2(ax, az).rotated(-giro)
				var px := int(pos.x + r.x - CENTRO.x + MEIA)
				var py := int(pos.z + r.y - CENTRO.y + MEIA)
				if px >= 0 and py >= 0 and px < lado and py < lado:
					img.set_pixel(px, py, cor)
				az += passo
			ax += passo
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA.get_base_dir()))
	img.save_png(SAIDA)
	print("PLANTA %s  altura máx. %.1f m  terrenos %d  modelos %d" % [SAIDA, maxima, terrenos.size(), modelos.size()])
	quit(0)
