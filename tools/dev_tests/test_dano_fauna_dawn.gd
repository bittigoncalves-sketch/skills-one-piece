extends SceneTree
## Usa Player e JogadorDoMod reais: o fator da fauna não pode ser aplicado duas vezes.

const Atributos := preload("res://src/historia/atributos_mine_piece.gd")
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func conferir(condicao: bool, descricao: String) -> void:
	print(("OK: " if condicao else "FALHA: ") + descricao)
	if not condicao:
		falhas += 1

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://teste_dano_fauna_dawn.json")
	root.get_node("GameFlow").start_story()
	for i in 120:
		await physics_frame
	var j = current_scene.jogador_local()
	if j == null or j.get_node_or_null("JogadorDoMod") == null:
		conferir(false, "jogador real e pipeline do mod carregados")
		quit(1)
		return
	var animal := AnimalDaIlha.new()
	animal.especie = "dawn_animal_crocodilo"
	current_scene.add_child(animal)
	animal.set_physics_process(false) # corpo simplificado, usado apenas como atacante neste teste
	animal.global_position = j.global_position + Vector3.RIGHT * 2.0
	j.max_health = 1000.0
	for caso in [[1, 22.0, 1.0], [10, 12.0, 1.72]]:
		var nivel: int = caso[0]
		var dano_base: float = caso[1]
		var fator: float = caso[2]
		j.set_meta("nivel_historia", nivel)
		animal.set_meta("fator_dano_nivel", fator)
		animal.ficha = {"dano": dano_base / AnimalDaIlha.ESCALA_DE_DANO}
		j.knockback_minecraft.cancelar()
		j.health = 1000.0
		animal._acertar(j, false)
		var recebido: float = 1000.0 - j.health
		var esperado: float = Atributos.dano_recebido(dano_base * fator * StatusDoJogador.ESCALA_DA_VIDA, 1)      # o nível não reduz dano
		conferir(absf(recebido - esperado) < 0.02, "nível %d, golpe %.1f × %.2f: recebeu %.3f, esperado %.3f" % [nivel, dano_base, fator, recebido, esperado])
		if nivel == 1:
			var sons := current_scene.find_children("*", "AudioStreamPlayer", true, false)
			var variantes: Array = AudioFX._cache.get("dano_pah", [])
			conferir(sons.any(func(s: Node) -> bool: return (s as AudioStreamPlayer).stream in variantes), "som de dano local dispara no impacto")
			conferir(sons.any(func(s: Node) -> bool: return (s as AudioStreamPlayer).stream in variantes and (s as AudioStreamPlayer).volume_db >= 0.0), "o impacto usa o ganho local aumentado")
			conferir(j._camera != null and j._camera.trauma() > 0.0, "o mesmo hit solicita tremor na câmera do jogador")
			conferir(j._char_model.has_meta("_flash_dano_mat") and j.get_meta("custom_pose", "") == "dano", "flash vermelho e pose de dano começam no mesmo hit")
	# Chama também a implementação da investida, com seu dano e orçamento reais.
	var combate = load("res://src/historia/dawn/eventos/combate_javali_rei.gd").new()
	combate.corpo = animal
	combate._cast = CombatResolver.novo_cast()
	animal.especie = "dawn_animal_javali_rei"
	animal.set_meta("fator_dano_nivel", 1.0)
	j.set_meta("nivel_historia", 1)
	j.knockback_minecraft.cancelar()
	j.health = 1000.0
	combate._ferir(func(_p: Vector3) -> bool: return true, combate.investida_dano, 0.0, 0.0, animal.global_position, true)
	var impacto: float = 1000.0 - j.health
	var esperado_impacto: float = Atributos.dano_recebido(combate.investida_dano, 1)
	conferir(absf(impacto - esperado_impacto) < 0.02, "investida real do Javali-Rei: %.3f / %.3f" % [impacto, esperado_impacto])
	combate.free()
	# O Senhor dos Mares reutiliza a besta marinha, mas é um chefe novo da Dawn.
	var senhor := SenhorDosMares.new()
	senhor.biblioteca = BibliotecaDeModelos.padrao()
	senhor.ponta = j.global_position + Vector3(10, 0, 0)
	senhor.ponto_no_mar = j.global_position + Vector3(20, 0, 0)
	senhor.jogador_de = func() -> Node3D: return j
	current_scene.add_child(senhor)
	senhor.set_process(false)
	var besta: Node3D = senhor.surgir()
	besta.set_physics_process(false)
	var compressor: float = float(besta.get("ficha")["dano"]) * 2.0
	j.knockback_minecraft.cancelar()
	j.health = 1000.0
	CombatResolver.aplicar(j, compressor, 0, 0, besta.global_position, Vector3.ZERO, 0.4, 0.0, false, null, besta)
	var dano_compressor: float = 1000.0 - j.health
	var esperado_compressor: float = Atributos.dano_recebido(compressor * StatusDoJogador.ESCALA_DA_VIDA, 1)
	conferir(absf(dano_compressor - esperado_compressor) < 0.02 and dano_compressor < StatusDoJogador.valor("vida", 0),
		"compressor do Senhor dos Mares não mata em um golpe: %.3f / %.3f HP" % [dano_compressor, esperado_compressor])
	besta.set_meta("fator_dano_nivel", 1.4)
	j.knockback_minecraft.cancelar()
	j.health = 1000.0
	CombatResolver.aplicar(j, compressor, 0, 0, besta.global_position, Vector3.ZERO, 0.4, 0.0, false, null, besta)
	conferir(absf(1000.0 - j.health - esperado_compressor * 1.4) < 0.02, "Senhor dos Mares aplica o fator de nível uma vez")
	# 18/12/2026: mobs comuns do mod não têm mais multiplicador próprio.
	var outro := Node3D.new()
	current_scene.add_child(outro)
	j.set_meta("nivel_historia", 1)
	j.knockback_minecraft.cancelar()
	j.health = 1000.0
	CombatResolver.aplicar(j, 10.0, 0, 0, outro.global_position, Vector3.ZERO, 0.2, 0.0, false, null, outro)
	var recebido: float = 1000.0 - j.health
	var esperado: float = Atributos.dano_recebido(10.0 * StatusDoJogador.ESCALA_DA_VIDA, 1)
	conferir(absf(recebido - esperado) < 0.02, "outro mob sem multiplicador extra: %.3f / %.3f" % [recebido, esperado])
	print("DANO_FAUNA_DAWN: %d falhas" % falhas)
	quit(1 if falhas else 0)
