class_name SonoDosNpcs
extends RefCounted
## SONO DOS NPCs (19/12/2026, pedido do dono: "quando o jogador sair das vilas desespawnar os npcs"). NPC longe de TODO jogador some e para de
## processar/colidir; volta quando alguém chega. Não destrói nem tira de grupos: missões, bússola dos vendedores e save continuam achando.
## Só acorda quem ele mesmo adormeceu — não briga com o `Povoamento` (ilha latente) nem com cenas que escondem um NPC.
const META := &"sono_npc"
const FOLGA := 10.0                  # m: acorda um pouco mais perto do que dorme, para não piscar na borda


## SOMBRA DOS PERSONAGENS (19/12/2026): cada um são dezenas de peças, redesenhadas em cada cascata da sombra. Longe, a sombra deles quase
## não se vê e é o que mais pesa nas vilas (medido: −26 % de chamadas de desenho a 30 m).
const META_SEM_SOMBRA := &"sem_sombra"


static func sombras(arvore: SceneTree, distancia: float) -> void:
	var jogadores := arvore.get_nodes_in_group("player")
	if jogadores.is_empty():
		return
	for grupo in ["npc", "enemy"]:
		for no in arvore.get_nodes_in_group(grupo):
			var c := no as Node3D
			if c == null:
				continue
			var perto := INF
			for j: Node3D in jogadores:
				perto = minf(perto, j.global_position.distance_to(c.global_position))
			var tirar := perto > distancia
			if tirar == c.has_meta(META_SEM_SOMBRA):
				continue
			if not tirar and perto > distancia - 3.0:
				continue                                  # folga para não piscar na borda
			if tirar:
				var mudadas: Array = []
				for g: GeometryInstance3D in c.find_children("*", "GeometryInstance3D", true, false):
					if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
						mudadas.append([g, g.cast_shadow])
						g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				c.set_meta(META_SEM_SOMBRA, mudadas)
			else:
				for par: Array in c.get_meta(META_SEM_SOMBRA):
					if is_instance_valid(par[0]):
						(par[0] as GeometryInstance3D).cast_shadow = par[1]
				c.remove_meta(META_SEM_SOMBRA)


static func atualizar(arvore: SceneTree, distancia: float) -> void:
	var jogadores := arvore.get_nodes_in_group("player")
	if jogadores.is_empty():
		return
	for no in arvore.get_nodes_in_group("npc"):
		var npc := no as Node3D
		if npc == null or Povoamento.esta_latente(npc):
			continue
		var perto := INF
		for j: Node3D in jogadores:
			perto = minf(perto, j.global_position.distance_to(npc.global_position))
		if npc.has_meta(META):
			if perto < distancia - FOLGA:
				npc.process_mode = npc.get_meta(META)
				npc.visible = true
				npc.remove_meta(META)
		elif perto > distancia and npc.visible:
			npc.set_meta(META, npc.process_mode)
			npc.visible = false
			npc.process_mode = Node.PROCESS_MODE_DISABLED
