class_name MaguChao
extends RefCounted
## CHÃO EM BRASA (Magu, 29/11/2026): marca queimada com fissuras de lava que o corpo de magma deixa por onde passa e as explosões deixam no impacto.
## É um `Decal` (projeta em qualquer piso: bloco, placa, terreno), some em `VIDA` s e há no máximo `MAXIMO` na tela (a mais antiga sai). Só visual.

const VIDA := 20.0
const MAXIMO := 48
static var _marcas: Array = []
static var _tex: ImageTexture


## Fissuras de lava (chao_queimado_fissuras_largas) recortadas pela máscara ORGÂNICA de queimadura do Codex (a máscara é a BORDA: alfa 255 fora, 0 no meio → o alfa da marca é o inverso).
static func _textura() -> Texture2D:
	if _tex == null:
		var base: Image = MaguVisual.textura("chao_queimado_fissuras_largas_512").get_image()
		var mask: Image = MaguVisual.textura("mascara_queimadura_organica_512").get_image()
		for im: Image in [base, mask]:
			if im.is_compressed():
				im.decompress()
			im.convert(Image.FORMAT_RGBA8)
		var d := base.get_data()
		var m := mask.get_data()
		for i in range(3, d.size(), 4):
			d[i] = 255 - m[i]
		var img := Image.create_from_data(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8, d)
		img.generate_mipmaps()
		_tex = ImageTexture.create_from_image(img)
	return _tex


static func queimar(arvore: SceneTree, onde: Vector3, raio: float, vida := VIDA) -> void:
	if arvore == null or arvore.current_scene == null or DisplayServer.get_name() == "headless":
		return
	_marcas = _marcas.filter(func(d: Variant) -> bool: return is_instance_valid(d))
	while _marcas.size() >= MAXIMO:
		var velha: Node = _marcas.pop_front()
		velha.queue_free()
	var d := Decal.new()
	d.texture_albedo = _textura()
	d.texture_emission = _textura()
	d.emission_energy = 2.2
	d.albedo_mix = 0.9
	d.size = Vector3(raio * 2.0, 1.6, raio * 2.0)
	d.cull_mask = 1                                        # só o cenário (layer 1), não os personagens
	arvore.current_scene.add_child(d)
	d.global_position = onde + Vector3.UP * 0.4
	d.rotation.y = randf() * TAU
	_marcas.append(d)
	var tw := d.create_tween()
	tw.tween_interval(maxf(vida - 3.0, 0.1))
	tw.tween_property(d, "modulate:a", 0.0, 3.0)
	tw.tween_callback(d.queue_free)
