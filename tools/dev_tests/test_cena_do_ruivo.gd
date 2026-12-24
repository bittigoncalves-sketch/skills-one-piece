extends SceneTree
## A mesa do bando do Ruivo no Partys Bar (Dawn): os quatro com o corpo próprio, no chão, na altura do jogo, de frente para a roda e à vista da câmera.
##   tools/dev_tests/testar.sh test_cena_do_ruivo

const BANDO := ["pi_shanks_ref", "pi_benn_beckman_ref", "pi_lucky_roux_ref", "pi_yasopp_ref"]
var falhas := 0


func _init() -> void:
	_rodar.call_deferred()


func ok(cond: bool, o_que: String) -> void:
	print(("  ok " if cond else "  FALHA ") + o_que)
	if not cond:
		falhas += 1


func _rodar() -> void:
	await process_frame
	var lugares := LugaresDeHistoria.new()
	lugares.biblioteca = BibliotecaDeModelos.padrao()
	root.add_child(lugares)
	var p := Vector3(10, 2, 5)
	var planos := lugares._planos_ruivo(p)
	ok(CenaCinematografica.validos(planos) and lugares._objetos.size() == BANDO.size(), "roteiro válido, %d personagens" % lugares._objetos.size())
	var meio := p + Vector3(0, 0, -1.0)
	for i in mini(BANDO.size(), lugares._objetos.size()):
		var o := lugares._objetos[i]
		ok(str(o.name).begins_with(BANDO[i]) and o.find_child("CaixaBranca", true, false) == null, "%s na cena, não a caixa branca (%s)" % [BANDO[i], o.name])
		ok((-o.global_basis.z).dot((meio - o.global_position).normalized()) > 0.99, "%s de frente para a roda" % BANDO[i])
		var anim := o.find_child("AnimationPlayer", true, false) as AnimationPlayer
		ok(anim != null and anim.current_animation == "idle", "%s parado no idle" % BANDO[i])
		var y := Vector2(INF, -INF)
		for m: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
			var c := m.global_transform * m.get_aabb()
			y = Vector2(minf(y.x, c.position.y), maxf(y.y, c.end.y))
		ok(absf(y.x - p.y) < 0.05 and y.y - y.x > 2.0 and y.y - y.x < 2.6, "%s: pés a %.3f m do piso, %.2f m de altura" % [BANDO[i], y.x - p.y, y.y - y.x])
	lugares.cena.set_process(false)
	ok(lugares.cena.tocar(planos, func(_pulou: bool) -> void: lugares._limpar_objetos()), "a cena começa")
	lugares.cena._process(3.4)
	lugares.cena._process(3.9)
	var cam: Camera3D = lugares.cena._camera
	var shanks := lugares._objetos[0]
	ok(cam.is_position_in_frustum(shanks.global_position + Vector3.UP * 1.75), "o rosto do Shanks está no quadro da fala dele")
	ok((-shanks.global_basis.z).dot((cam.global_position - shanks.global_position).normalized()) > 0.0, "e virado para o lado da câmera")
	lugares.cena.pular()
	await process_frame
	ok(lugares._objetos.is_empty(), "pular limpa a mesa")
	print("CENA_DO_RUIVO: %d falhas" % falhas)
	quit(1 if falhas else 0)
