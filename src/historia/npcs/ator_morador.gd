extends Node3D
## Morador como OBJETO DE CENA (23/12/2026): o MESMO corpo do `NpcDaIlha` (caixas do jogador, cabelo, barba, roupa e idle do `PlayerRig`).
## Antes as cenas de ilha usavam o .glb cru (`npc_merry`…) com duas cores pintadas: um boneco liso, sem rosto nem cabelo.
## Olha para +Z, como `ArcoDeIlha._encarar` espera. Não tem colisão, fala nem vida.

var _rig: PlayerRig


func _init(tipo: String) -> void:
	name = "Ator_" + tipo
	set_meta("tipo", tipo)


func _ready() -> void:
	var tipo := str(get_meta("tipo"))
	var k := EscalaDoJogador.escala()
	var corpo := Node3D.new()
	corpo.name = "Corpo"
	corpo.position = Vector3.UP * NpcDaIlha.CENTRO_DO_CORPO * k
	corpo.rotation.y = PI
	corpo.scale = Vector3.ONE * k
	add_child(corpo)
	corpo.set_meta("corpo_historia", VisualDeMorador.corpo(tipo))
	corpo.set_meta("tom_de_pele", VisualDeMorador.tom(tipo))
	corpo.set_meta("aparencia_historia", VisualDeMorador.aparencia(tipo))
	_rig = PlayerRig.new()
	_rig.name = "Rig"
	corpo.add_child(_rig)
	_rig.montar_em(corpo)
	_rig.montar("base")
	_rig.dessincronizar()
	VisualDeMorador.vestir(_rig.modelo(), NpcDaIlha.ficha(tipo), VisualDeMorador.aparencia(tipo))


func _process(delta: float) -> void:
	if _rig.procedural() != null:
		_rig.procedural().update(Vector3.ZERO, true, false, delta, 0.0)
