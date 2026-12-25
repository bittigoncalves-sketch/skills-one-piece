class_name HieRestricao
extends RefCounted
## RESTRIÇÃO DA HIE HIE (28/11/2026, pedido do dono): usar QUALQUER skill (Z/X/C/V da Hie, outra fruta) solta o gelo que prendia
## inimigos e encerra a Ice Age em curso. O gelo que prende também quebra com ataques (`IceFX.quebrar`, gancho no `CombatResolver`).
## Quem chama: `HieHie.soltar` (técnicas da Hie, antes de criar a nova) e `PoderDaFruta.ativacao` (as outras frutas).


## `autor` = o jogador. Devolve quantos inimigos foram soltos (teste).
static func liberar(arvore: SceneTree, autor: Node) -> int:
	if arvore == null or autor == null or not is_instance_valid(autor):
		return 0
	var soltos := 0
	var meu := autor.get_instance_id()
	for a: Node in AlvosDeGolpe.todos(arvore):
		if a.has_meta("hie_gelo_de") and int(a.get_meta("hie_gelo_de")) == meu:
			IceFX.quebrar(a)
			soltos += 1
	for e: Node in arvore.get_nodes_in_group("hie_era"):       # por nome/duck typing: citar `HieEra` (que cita `Player`) fecha um ciclo com `PoderDaFruta`
		if e.get("autor") == autor and e.has_method("cancelar"):
			e.call("cancelar")
	return soltos
