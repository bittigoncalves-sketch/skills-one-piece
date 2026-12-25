extends RefCounted
## Sons de PULO, ATERRISSAGEM e VENTO DE QUEDA do jogador (09/12/2026). Funciona nas duas cópias (a do dono e a remota): deduz tudo da posição (decolou = saiu do chão subindo;
## pousou = voltou ao chão, com a pior velocidade de queda do trecho), sem depender de eventos do estado do Player. Chamado a cada quadro de física.
const SUBIDA_MIN := 2.5                # m/s: saiu do chão subindo mais que isto = pulo (degrau/empurrão leve não conta)
const VENTO_DE_QUEDA := 17.0           # m/s: passou disto caindo → vento (uma vez por queda)
const SALTO_MAXIMO := 6.0              # m entre quadros: teleporte (respawn, conversa) não é queda

var _no_chao_antes := true
var _y_antes := INF
var _pior_queda := 0.0                 # maior velocidade de queda (positiva) desde que saiu do chão
var _vento_tocado := false
var tocados := {"pulo": 0, "aterrissagem": 0, "vento": 0}      # para teste


## `ativo` falso (água, escalada, montaria, cutscene) zera o rastreio sem tocar nada.
func atualizar(dono: Node3D, no_chao: bool, ativo: bool, delta: float, local: bool) -> void:
	if not is_instance_valid(dono) or not dono.is_inside_tree() or delta <= 0.0:
		return
	var y := dono.global_position.y
	if _y_antes == INF or absf(y - _y_antes) > SALTO_MAXIMO or not ativo:
		_y_antes = y
		_no_chao_antes = no_chao
		_pior_queda = 0.0
		_vento_tocado = false
		return
	var vy := (y - _y_antes) / delta
	_y_antes = y
	var mundo := dono.get_tree().current_scene
	var onde := dono.global_position
	if _no_chao_antes and not no_chao:
		_pior_queda = 0.0
		_vento_tocado = false
		if vy > SUBIDA_MIN:
			tocados["pulo"] += 1
			AudioFX.pulo(mundo, onde, local)
	elif not no_chao:
		_pior_queda = maxf(_pior_queda, -vy)
		if _pior_queda > VENTO_DE_QUEDA and not _vento_tocado:
			_vento_tocado = true
			tocados["vento"] += 1
			AudioFX.queda_vento(mundo, onde, local)
	elif not _no_chao_antes and no_chao:
		if AudioFX.aterrissagem(mundo, onde, _pior_queda, local):
			tocados["aterrissagem"] += 1
		_pior_queda = 0.0
		_vento_tocado = false
	_no_chao_antes = no_chao
