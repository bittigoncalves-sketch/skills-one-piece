class_name Destravar
extends RefCounted
## "Destravar" (05/12/2026, anotação dos jogadores de teste: "botão respawn para caso o jogador bugue na terra"): leva o jogador ao ponto de
## renascimento da ilha em que está (o mesmo da morte: `Player.ponto_de_renascimento`, que o `ModoHistoria` atualiza ao trocar de ilha).
## Sem custo e sem morte, mas NÃO serve de fuga: recusado em cena/conversa, em luta de chefe e morrendo; recarga de 10 s.
## Quem chama: tecla F7 (`ModoHistoria`) e o botão no menu de pausa (ESC).

const RECARGA := 10.0              # s entre dois usos
const RAIO_DO_CHEFE := 60.0        # m: chefe vivo lutando contigo a essa distância = luta de chefe
const ACIMA_DO_PONTO := 0.5        # m acima do ponto de renascimento (já fica 1,2 m acima do chão)
const META_ULTIMO := "destravar_em"


## "" = pode; senão o motivo (texto para o aviso da HUD).
static func motivo_para_nao(j: Node3D, agora: float) -> String:
	if j == null or not is_instance_valid(j) or not j.is_inside_tree():
		return "Sem jogador"
	if j.get("morrendo") == true:
		return "Agora não"
	var barco: Variant = j.get("navegacao")
	if barco != null and is_instance_valid(barco) and barco.get("viagem_ativa") == true:
		return "Não dá para destravar navegando"
	if bool(j.get_meta("em_cena", false)) or bool(j.get_meta("is_frozen", false)) or CenaCinematografica.alguma_rodando(j.get_tree()):
		return "Não dá para destravar durante uma cena"
	var falta := float(j.get_meta(META_ULTIMO, -INF)) + RECARGA - agora
	if falta > 0.0:
		return "Destravar de novo em %d s" % ceili(falta)
	if em_luta_de_chefe(j):
		return "Não dá para destravar no meio de uma luta de chefe"
	return ""


## Algum chefe vivo, perto, lutando contra este jogador (Gorila-rei: `em_combate`; personagem do mod: o alvo do cérebro é ele).
static func em_luta_de_chefe(j: Node3D) -> bool:
	for c in j.get_tree().get_nodes_in_group(BarrasDeChefes.GRUPO):
		if not (c is Node3D) or not is_instance_valid(c) or (c as Node3D).global_position.distance_to(j.global_position) > RAIO_DO_CHEFE:
			continue
		if c.has_method("vivo") and not bool(c.call("vivo")):
			continue
		if c.has_method("em_combate"):
			if bool(c.call("em_combate")):
				return true
			continue
		var cerebro: Variant = c.get("cerebro")
		if cerebro != null and is_instance_valid(cerebro):
			if cerebro.get("alvo") == j:
				return true
			continue
		return true                                     # chefe sem como saber: perto e vivo conta como luta
	return false


## Tenta destravar. Devolve "" se levou o jogador; senão o motivo.
static func destravar(j: Node3D, agora: float) -> String:
	var motivo := motivo_para_nao(j, agora)
	if not motivo.is_empty():
		return motivo
	var ponto: Variant = j.get("ponto_de_renascimento")
	if not ponto is Vector3:
		return "Sem ponto de renascimento"
	j.global_position = (ponto as Vector3) + Vector3.UP * ACIMA_DO_PONTO
	if j is CharacterBody3D:
		(j as CharacterBody3D).velocity = Vector3.ZERO
	j.set_meta(META_ULTIMO, agora)
	return ""
