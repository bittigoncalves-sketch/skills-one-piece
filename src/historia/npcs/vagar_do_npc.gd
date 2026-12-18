class_name VagarDoNpc
extends RefCounted
# ============================================================================
#  VAGAR DO NPC (09/12/2026, pedido do dono: "o fato de os NPCs ficarem centralizados nas missões — permitir que os NPCs também se movimentem, incluindo os de missões").
#
#  O morador alterna PARADO (3–8 s) e ANDANDO até um ponto sorteado num raio de RAIO m do LAR, a passo de caminhada. O sorteio é determinístico por (nome, contador):
#  todos os peers do co-op escolhem os mesmos pontos (a posição do NPC é só visual; a conversa o enquadra de qualquer jeito).
#
#  QUANDO NÃO VAGA (o NPC fica exatamente onde a cena o pôs): chave `ligado` desligada · ficha com item/`vestir`/`fixo` (pescador na beira do cais, instrutor, guarda) · em corrida
#  de missão (`correndo`/`fora_de_casa`) · `em_cena` ou `em_conversa` · falando · jogador a ≤ PARA_PERTO (para, vira o rosto e espera a conversa) · jogador a > ALCANCE_ATIVO (economia:
#  ninguém anda onde ninguém vê) · píer sem colisão (`piso_minimo`).
#
#  Um ponto só vale se (a) tem chão firme a no máx. DESNIVEL_MAX do lar, ligeiramente inclinado, (b) o caminho de 0,9 m de altura até ele está livre e (c) não é água. Caminho com
#  obstáculo: o NPC fica parado naquele ciclo (não atravessa parede nem cai no mar).
#  GATILHO: NPC que precise de rota (ruas, portas) → navegação (`NavigationAgent3D`) no lugar do ponto sorteado; hoje o raio curto + raio livre bastam para praças e vilas.
# ============================================================================

const RAIO := 5.0                       # m a partir do lar
const VELOCIDADE := 1.45                # m/s: caminhada (o jogador anda ~5 e a corrida do NPC é 7)
const ESPERA_MIN := 3.0                 # s parado entre caminhadas
const ESPERA_MAX := 8.0
const PARA_PERTO := 4.0                 # m: com o jogador tão perto o NPC para e olha para ele
const ALCANCE_ATIVO := 60.0             # m: além disto ninguém vaga
const DESNIVEL_MAX := 1.0               # m de diferença de altura entre o ponto e o lar
const NORMAL_MIN := 0.85                # chão mais inclinado que isto não serve
const ALTURA_DO_RAIO := 0.9             # m: altura do raio de obstáculo (cintura)
const CHEGOU := 0.12                    # m

## Chave geral (painel F8 / testes).
static var ligado := true

var lar := Vector3.INF
var _destino := Vector3.INF
var _espera := 0.0
var _contador := 0
var _ativo_antes := false
var _precisa_rearmar := true


## Um passo do vagar. Devolve a VELOCIDADE (m/s) para o animador (ZERO = parado/idle). `npc` é o `NpcDaIlha`; só usa a API pública dele.
func passo(npc: Node3D, delta: float) -> Vector3:
	var jogador := _jogador_local(npc)
	var motivo := _motivo_de_nao_vagar(npc, jogador)
	if motivo != "":
		_ativo_antes = false
		if motivo == "perto" and jogador != null:
			_olhar(npc, jogador.global_position, delta)
		_destino = Vector3.INF               # a caminhada em curso é abandonada (outra cena pode ter movido o NPC)
		return Vector3.ZERO
	if not _ativo_antes:
		_ativo_antes = true
		_rearmar(npc)                        # voltou do controle de uma cena: o lar passa a ser onde ele está agora
	if _destino == Vector3.INF:
		_espera -= delta
		if _espera <= 0.0:
			_sortear(npc)
		return Vector3.ZERO
	return _andar(npc, delta)


func _rearmar(npc: Node3D) -> void:
	lar = npc.global_position
	_destino = Vector3.INF
	_espera = _tempo_de_espera(npc)


func _tempo_de_espera(npc: Node3D) -> float:
	var h := _hash(str(npc.name), _contador)
	return ESPERA_MIN + (ESPERA_MAX - ESPERA_MIN) * float((h >> 8) & 0xFF) / 255.0


static func _hash(nome: String, n: int) -> int:
	return absi(hash("%s|%d" % [nome, n]))


## Sorteia o próximo ponto (determinístico) e confere chão, inclinação e caminho. Inválido → fica parado mais um ciclo.
func _sortear(npc: Node3D) -> void:
	var h := _hash(str(npc.name), _contador)
	_contador += 1
	var angulo := TAU * float(h & 0xFFFF) / 65535.0
	var dist := RAIO * sqrt(float((h >> 16) & 0xFFFF) / 65535.0)
	var alvo := Vector3(lar.x + cos(angulo) * dist, lar.y, lar.z + sin(angulo) * dist)
	var chao := _chao(npc, alvo)
	if chao == Vector3.INF or absf(chao.y - lar.y) > DESNIVEL_MAX:
		_espera = _tempo_de_espera(npc)
		return
	if not _caminho_livre(npc, npc.global_position, chao):
		_espera = _tempo_de_espera(npc)
		return
	_destino = chao


func _andar(npc: Node3D, delta: float) -> Vector3:
	var daqui := npc.global_position
	var falta := Vector3(_destino.x - daqui.x, 0.0, _destino.z - daqui.z)
	var passo_m := VELOCIDADE * delta
	if falta.length() <= maxf(passo_m, CHEGOU):
		npc.global_position = Vector3(_destino.x, _destino.y, _destino.z)
		_destino = Vector3.INF
		_espera = _tempo_de_espera(npc)
		return Vector3.ZERO
	var dir := falta.normalized()
	var nova := daqui + dir * passo_m
	var chao := _chao(npc, nova)
	if chao == Vector3.INF or absf(chao.y - lar.y) > DESNIVEL_MAX + 0.5:
		_destino = Vector3.INF               # o chão acabou (água/penhasco): para aqui e espera o próximo ciclo
		_espera = _tempo_de_espera(npc)
		return Vector3.ZERO
	nova.y = chao.y
	npc.global_position = nova
	_olhar(npc, nova + dir, delta, true)
	return dir * VELOCIDADE


## Gira o corpo para `ponto` (a frente do NPC é −Z). `de_vez` = sem suavização (andando).
func _olhar(npc: Node3D, ponto: Vector3, delta: float, de_vez := false) -> void:
	var v := Vector3(ponto.x - npc.global_position.x, 0.0, ponto.z - npc.global_position.z)
	if v.length() < 0.01:
		return
	var alvo := atan2(-v.x, -v.z)
	npc.global_rotation.y = alvo if de_vez else lerp_angle(npc.global_rotation.y, alvo, clampf(delta * 6.0, 0.0, 1.0))


func _jogador_local(npc: Node3D) -> Node3D:
	var arv := npc.get_tree()
	return arv.get_first_node_in_group("player") as Node3D if arv != null else null


func _motivo_de_nao_vagar(npc: Node3D, jogador: Node3D) -> String:
	if not ligado:
		return "desligado"
	var f: Dictionary = npc.call("ficha_propria") if npc.has_method("ficha_propria") else {}
	if bool(f.get("fixo", false)) or not str(f.get("item", "")).is_empty() or f.has("vestir"):
		return "fixo"
	if bool(npc.call("correndo")) or bool(npc.call("fora_de_casa")):
		return "missao"
	if bool(npc.get_meta("em_cena", false)) or bool(npc.get_meta("em_conversa", false)) or bool(npc.call("falando")):
		return "cena"
	if float(npc.get("piso_minimo")) > -1.0e8:
		return "piso"
	if jogador == null:
		return "sem_jogador"
	var d2 := npc.global_position.distance_squared_to(jogador.global_position)
	if d2 <= PARA_PERTO * PARA_PERTO:
		return "perto"
	if d2 > ALCANCE_ATIVO * ALCANCE_ATIVO:
		return "longe"
	return ""


## Chão firme sob `p` (raio de cima para baixo na camada do mundo): INF se não há, se é água ou se é inclinado demais.
func _chao(npc: Node3D, p: Vector3) -> Vector3:
	var espaco := npc.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 4.0)
	q.exclude = [(npc as CollisionObject3D).get_rid()] if npc is CollisionObject3D else []
	var r := espaco.intersect_ray(q)
	if r.is_empty() or (r["normal"] as Vector3).y < NORMAL_MIN:
		return Vector3.INF
	var onde: Vector3 = r["position"]
	var nivel := AguaDoMundo.nivel_em(onde.x, onde.z)
	if not is_nan(nivel) and onde.y < nivel + 0.15:
		return Vector3.INF                  # água: NPC não entra no mar
	return onde


func _caminho_livre(npc: Node3D, de: Vector3, ate: Vector3) -> bool:
	var espaco := npc.get_world_3d().direct_space_state
	var a := Vector3(de.x, de.y + ALTURA_DO_RAIO, de.z)
	var b := Vector3(ate.x, ate.y + ALTURA_DO_RAIO, ate.z)
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = [(npc as CollisionObject3D).get_rid()] if npc is CollisionObject3D else []
	return espaco.intersect_ray(q).is_empty()
