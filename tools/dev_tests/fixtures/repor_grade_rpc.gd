extends Node
## Dois processos, duas grades independentes e o evento remoto real da Gura.

var grade: GradeVoxel
var anfitriao: Node3D
var convidado: Node3D
var falhas := 0
const CELULA := Vector3i(0, 0, 0)


func ok(condicao: bool, descricao: String) -> void:
	print(("PASS " if condicao else "FALHA ") + descricao)
	if not condicao:
		falhas += 1


func comecar_como_cliente() -> void:
	passo.rpc_id(1, "pronto", 0)


@rpc("any_peer", "call_remote", "reliable")
func passo(etapa: String, falhas_do_outro: int) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if multiplayer.is_server():
		match etapa:
			"pronto":
				ok(grade.destruir_por_fruta(CELULA), "servidor destrói o bloco")
				passo.rpc_id(sender, "quebrar", falhas)
			"quebrou":
				anfitriao.position = Vector3(150, 0, 150)
				ok(grade.repor_blocos_distantes() == 0, "servidor não repõe com convidado perto")
				passo.rpc_id(sender, "so_anfitriao_longe", falhas)
			"anfitriao_longe":
				convidado.position = Vector3(150, 0, 150)
				ok(grade.repor_blocos_distantes() == 1 and grade.obter(CELULA) == TiposDeBloco.PEDRA, "servidor repõe depois que ambos se afastam")
				passo.rpc_id(sender, "ambos_longe", falhas)
			"terminou":
				falhas += falhas_do_outro
				print("REPOR_REDE_HOST: %d falhas" % falhas)
				get_tree().quit(1 if falhas else 0)
	else:
		if sender != 1:
			return
		match etapa:
			"quebrar":
				# O mesmo método chamado pelo RPC visual da Gura no convidado.
				var gura = load("res://src/combat/gura/gura_gura.gd").new()
				get_tree().current_scene.add_child(gura)
				gura.set_physics_process(false)
				gura.aplicar_remoto("bloco", {"posicao": Vector3(0.44, 0.44, 0.44), "celula": CELULA})
				gura.queue_free()
				ok(grade.obter(CELULA) == GradeVoxel.AR and grade.blocos_de_fruta_pendentes() == 1, "cliente recebe a quebra real da Gura")
				passo.rpc_id(1, "quebrou", falhas)
			"so_anfitriao_longe":
				anfitriao.position = Vector3(150, 0, 150)
				ok(grade.repor_blocos_distantes() == 0, "cliente mantém o buraco com convidado perto")
				passo.rpc_id(1, "anfitriao_longe", falhas)
			"ambos_longe":
				convidado.position = Vector3(150, 0, 150)
				ok(grade.repor_blocos_distantes() == 1 and grade.obter(CELULA) == TiposDeBloco.PEDRA, "cliente repõe depois que ambos se afastam")
				print("REPOR_REDE_CLIENTE: %d falhas" % falhas)
				passo.rpc_id(1, "terminou", falhas)
				# Dá tempo ao pacote confiável de sair antes do desligamento.
				await get_tree().create_timer(0.3).timeout
				get_tree().quit(1 if falhas or falhas_do_outro else 0)
