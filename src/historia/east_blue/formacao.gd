class_name Formacao
extends RefCounted
## FORMAÇÕES DE COMBATE (19/12/2026, pedido do dono). Grupo = mesma facção, mesmo alvo, perto um do outro.
##  • corpo a corpo vai NA FRENTE, aberto em arco (não em fila), e ataca como sempre quando chega;
##  • 2+ atiradores formam uma FILEIRA: quem está pronto/mirando fica à frente, quem recarrega dá um passo atrás;
##  • caiu o corpo a corpo que abria caminho, os atiradores SE ESPALHAM em volta do alvo (decisão do dono).
## Aqui só se decide PARA ONDE andar; golpe, mira e tiro continuam sendo os de antes. Chefes, aliados, invocados e os personagens "do mod"
## (soltos, sem bando) ficam fora. GATILHO: se prenderem em paredes, trocar a linha reta por navegação.

const RAIO_DO_GRUPO := 30.0
const PERIODO := 18               # quadros de física (0,3 s de JOGO) entre um plano e outro
const DISTANCIA_DA_LINHA := 16.0
const ENTRE_ATIRADORES := 1.8
const RECUO_DE_QUEM_RECARREGA := 2.5
const DISTANCIA_ESPALHADOS := 18.0
const PERTO_DEMAIS := 6.0            # alvo em cima do atirador: larga a fileira e recua por conta própria
const ARCO_DA_FRENTE := 1.9          # m do alvo onde o corpo a corpo se posta
const CHEGOU_A_FRENTE := 4.0         # daqui para dentro o ataque normal assume
const META := &"em_formacao"
const META_TEVE_FRENTE := &"teve_frente"
const META_PLANO := &"plano_de_formacao"
const META_TURNO := &"turno_de_tiro"
## Metade do ciclo de um mosquete: a fileira se divide em dois turnos e cada um só COMEÇA a mirar no seu (nunca voltam a atirar juntos).
const TURNO_S := (AtiradorDeMosquete.MIRAR_S + AtiradorDeMosquete.RECARGA_S) * 0.5


static func participa(p: PersonagemMinePiece) -> bool:
	var f := str(p.ficha.get("faccao", ""))
	return not bool(p.ficha.get("chefe", false)) and not bool(p.ficha.get("invocado", false)) and not p.has_meta("dono_no") \
		and (f.begins_with("pirata:") or f.begins_with("raid:") or f == "marinha")


static func eh_atirador(p: PersonagemMinePiece) -> bool:
	var agora := Engine.get_physics_frames()          # vasculha o corpo: a resposta vale 1 s
	var guardado: Array = p.get_meta(&"papel_de_formacao", [0, false])
	if agora < int(guardado[0]):
		return guardado[1]
	var resposta := _ler_papel(p)
	p.set_meta(&"papel_de_formacao", [agora + 60, resposta])
	return resposta


static func _ler_papel(p: PersonagemMinePiece) -> bool:
	if p.get_node_or_null("AtiradorDeMosquete") != null:
		return true
	var maos := ArmaUnica.armas_nas_maos(p).values()          # o que está NA MÃO manda, como na `TaticaDeMissao`
	if maos.has("fogo") or maos.has("corte"):
		return maos.has("fogo")
	return TaticaDeMissao.papel_de(p.ficha, p.id_personagem) == TaticaDeMissao.Papel.ATIRADOR


static func grupo(eu: PersonagemMinePiece, alvo: Node3D) -> Array[PersonagemMinePiece]:
	var saida: Array[PersonagemMinePiece] = []
	var faccao := str(eu.ficha.get("faccao", ""))
	for n in eu.get_tree().get_nodes_in_group("personagens_east_blue"):
		var p := n as PersonagemMinePiece
		if p == null or not p.vivo() or p.cerebro == null or str(p.ficha.get("faccao", "")) != faccao or not participa(p):
			continue
		if p == eu or (is_instance_valid(p.cerebro.alvo) and p.cerebro.alvo == alvo and p.global_position.distance_to(eu.global_position) <= RAIO_DO_GRUPO):
			saida.append(p)
	return saida


## Direção (no plano) do alvo até o meio de um bando: é o eixo da formação.
static func eixo(alvo: Vector3, bando: Array) -> Vector3:
	var soma := Vector3.ZERO
	for p: Node3D in bando:
		soma += p.global_position - alvo
	soma.y = 0.0
	return soma.normalized() if soma.length_squared() > 0.01 else Vector3.BACK


static func lugar_na_fileira(alvo: Vector3, para_tras: Vector3, i: int, n: int, recarregando: bool) -> Vector3:
	var lado := Vector3.UP.cross(para_tras)         # MESMO sentido de `_em_ordem`: invertido, todos se cruzavam e travavam
	var fundo := DISTANCIA_DA_LINHA + (RECUO_DE_QUEM_RECARREGA if recarregando else 0.0)
	return alvo + para_tras * fundo + lado * ((float(i) - float(n - 1) * 0.5) * ENTRE_ATIRADORES)


static func lugar_espalhado(alvo: Vector3, para_tras: Vector3, i: int, n: int) -> Vector3:
	return alvo + para_tras.rotated(Vector3.UP, (float(i) + 0.5) * TAU / float(n) - PI) * DISTANCIA_ESPALHADOS


static func lugar_na_frente(alvo: Vector3, para_tras: Vector3, i: int, n: int) -> Vector3:
	return alvo + para_tras.rotated(Vector3.UP, clampf((float(i) - float(n - 1) * 0.5) * 0.7, -1.4, 1.4)) * ARCO_DA_FRENTE


## Ordena pelo ângulo atual em volta do alvo: os lugares saem sem um cruzar o caminho do outro.
static func _em_ordem(bando: Array, alvo: Vector3, para_tras: Vector3) -> Array:
	var copia := bando.duplicate()
	copia.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		var va := Vector3(a.global_position.x - alvo.x, 0.0, a.global_position.z - alvo.z)
		var vb := Vector3(b.global_position.x - alvo.x, 0.0, b.global_position.z - alvo.z)
		return para_tras.signed_angle_to(va, Vector3.UP) < para_tras.signed_angle_to(vb, Vector3.UP))
	return copia


## Para onde este corpo vai agora. `Vector3.INF` = sem lugar na formação (comportamento de sempre).
static func destino(eu: PersonagemMinePiece, alvo: Node3D) -> Vector3:
	var membros := grupo(eu, alvo)
	var atiradores: Array = membros.filter(func(p): return eh_atirador(p))
	var frente: Array = membros.filter(func(p): return not eh_atirador(p))
	var a := alvo.global_position
	if not eh_atirador(eu):
		if TaticaDeMissao.cercar_o_jogador or (atiradores.is_empty() and frente.size() < 3):     # o cerco antigo, se religado, manda
			return Vector3.INF
		if eu.global_position.distance_to(a) <= CHEGOU_A_FRENTE:
			return Vector3.INF
		var para_tras := eixo(a, atiradores if not atiradores.is_empty() else frente)
		return lugar_na_frente(a, para_tras, _em_ordem(frente, a, para_tras).find(eu), frente.size())
	if not frente.is_empty():
		eu.set_meta(META_TEVE_FRENTE, true)
	if atiradores.size() < 2 or eu.global_position.distance_to(a) < PERTO_DEMAIS:
		return Vector3.INF
	var para_tras := eixo(a, atiradores)
	var i := _em_ordem(atiradores, a, para_tras).find(eu)
	if frente.is_empty() and eu.has_meta(META_TEVE_FRENTE):
		return lugar_espalhado(a, para_tras, i, atiradores.size())
	var mosquete := eu.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
	eu.set_meta(META_TURNO, i % 2)
	return lugar_na_fileira(a, para_tras, i, atiradores.size(), mosquete != null and mosquete.estado == AtiradorDeMosquete.Estado.RECARREGANDO)


static func _soltar(eu: PersonagemMinePiece, mosquete: AtiradorDeMosquete) -> void:
	eu.remove_meta(META)
	eu.remove_meta(META_TURNO)
	if mosquete != null:
		mosquete.segurar = false


## Chamado pelo cérebro a cada decisão de andar: true = a formação andou por ele neste quadro.
static func dirige(eu: PersonagemMinePiece, alvo: Node3D) -> bool:
	var mosquete := eu.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
	if alvo == null or not is_instance_valid(alvo) or not participa(eu):
		_soltar(eu, mosquete)
		return false
	var plano: Array = eu.get_meta(META_PLANO) if eu.has_meta(META_PLANO) else [0, Vector3.INF, -1]
	var agora := Engine.get_physics_frames()
	var estado := mosquete.estado if mosquete != null else -1
	if agora >= int(plano[0]) or int(plano[2]) != estado:        # fim da recarga: o lugar muda já, não no próximo plano
		var ponto_novo := destino(eu, alvo)          # pode defasar o mosquete: o estado se lê depois
		plano = [agora + PERIODO, ponto_novo, mosquete.estado if mosquete != null else -1]
		eu.set_meta(META_PLANO, plano)
	var ponto: Vector3 = plano[1]
	if not ponto.is_finite():
		_soltar(eu, mosquete)
		return false
	eu.set_meta(META, true)
	var ate := ponto - eu.global_position
	ate.y = 0.0
	if mosquete != null:          # só mira quando chegou à frente; antes disso está voltando da recarga
		var minha_vez := not eu.has_meta(META_TURNO) or int(Engine.get_physics_frames() / (TURNO_S * Engine.physics_ticks_per_second)) % 2 == int(eu.get_meta(META_TURNO))
		mosquete.segurar = not minha_vez or mosquete.estado == AtiradorDeMosquete.Estado.RECARREGANDO or ate.length() > 0.5
	var parado := ate.length() < 0.25 or (mosquete != null and mosquete.estado == AtiradorDeMosquete.Estado.MIRANDO)
	eu.andar(Vector3.ZERO if parado else ate.normalized() * eu.velocidade_de_andar() * minf(1.0, ate.length()))
	eu.encarar(alvo.global_position)
	return true
