extends SceneTree
## Verifica os recursos de referencia na montagem real, sem alterar o sorteio do jogo.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var falhas := 0
	for id in ["pi_pirate_m_ref", "pi_pirate_f_ref", "pi_marine_m_ref", "pi_marine_f_ref"]:
		var ficha := DadosEastBlue.ficha("pirate" if "pirate" in id else "marine").duplicate(true)
		var p := PersonagemMinePiece.new()
		p.montar(ficha, id)
		root.add_child(p)
		var modelo := p.get("_modelo") as Node3D
		var anim := p.player_de_animacao()
		var atende: bool = p.modelo_visual_id == id and modelo != null and anim != null
		atende = atende and modelo.find_child("Remaster_head__0", true, false) != null
		atende = atende and modelo.find_child("itemMainHand", true, false) != null
		atende = atende and anim.has_animation("walk") and anim.has_animation("punch_right")
		atende = atende and TripulanteHumano.modelo_desenhavel(id, null)
		var trilhas_invalidas: Array[String] = []
		if anim != null:
			var raiz_anim := anim.get_node_or_null(anim.root_node)
			for nome in anim.get_animation_list():
				var clip := anim.get_animation(nome)
				for i in clip.get_track_count():
					var caminho := clip.track_get_path(i)
					var caminho_no := NodePath(caminho.get_concatenated_names())
					if raiz_anim == null or raiz_anim.get_node_or_null(caminho_no) == null:
						trilhas_invalidas.append("%s:%s" % [nome, caminho])
		atende = atende and trilhas_invalidas.is_empty()
		if not trilhas_invalidas.is_empty(): printerr("TRILHAS_INVALIDAS ", id, " ", trilhas_invalidas.slice(0, 5))
		if atende:
			p.tocar_clipe("walk", 1.0)
			anim.advance(0.2)
			p.tocar_clipe("punch_right", 1.0)
			anim.advance(0.2)
			print("OK ", id, " altura=", p.altura_base, " escala=", p.escala_base, " clipes=", anim.get_animation_list().size())
		else:
			printerr("FALHA ", id)
			falhas += 1
		p.queue_free()
	await process_frame
	quit(1 if falhas else 0)
