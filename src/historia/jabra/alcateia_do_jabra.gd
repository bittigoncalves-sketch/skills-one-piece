extends Node
## CHAMADO DA ALCATEIA (V do Jabra pronto): um lobo branco e um preto caçam por DURACAO s e somem; recarga RECARGA s.
## A recarga mora no controlador da fruta (`iniciar_recarga`), então o HUD e a recusa funcionam como nas outras técnicas.
signal chamou

const NUMERO := 90                   # fora da faixa de técnicas do mod (21..30)
const DURACAO := 20.0
const RECARGA := 45.0
const SOM := "res://assets/models/jabra/uivo.wav"
const MODELOS := ["res://assets/models/jabra/CH_Lobo_Branco.glb", "res://assets/models/jabra/CH_Lobo_Preto.glb"]
const Lobo := preload("res://src/historia/jabra/lobo_da_alcateia.gd")

var lobos: Array[Node3D] = []


func chamar(controlador: ControladorFrutaDoMod) -> bool:
	if controlador.recarga_da_tecnica(NUMERO) > 0.0:
		return false
	var dono := get_parent() as Player
	if dono == null or not dono.corpo_livre_para_golpe():
		return false
	controlador.iniciar_recarga(NUMERO, RECARGA)
	var raiz := dono.get("_char_model") as Node3D
	var frente := -raiz.global_basis.z.normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	dispensar()
	for i in 2:
		var lobo := Lobo.new()
		lobo.dono = dono
		lobo.modelo = MODELOS[i]
		lobo.lado = -1.0 if i == 0 else 1.0
		lobo.vida = DURACAO
		lobo.parceiros = lobos
		dono.get_parent().add_child(lobo)
		lobo.global_position = lobo.no_chao(raiz.global_position + lado * 1.7 * lobo.lado + frente * 0.6)
		lobo.olhar_para(frente)
		lobos.append(lobo)
	var som := AudioStreamPlayer3D.new()
	som.stream = load(SOM)
	som.unit_size = 14.0
	dono.add_child(som)
	som.finished.connect(som.queue_free)
	som.play()
	PoderVfx.tremor(dono, 0.3)
	chamou.emit()
	return true


func dispensar() -> void:
	for lobo in lobos:
		if is_instance_valid(lobo):
			lobo.queue_free()
	lobos.clear()


## Linha do HUD de técnicas (mesmo formato do `estado_das_tecnicas`).
func estado(controlador: ControladorFrutaDoMod) -> Dictionary:
	return {"nome": "Chamado da Alcateia", "selecionada": false, "custo": 0.0, "tecla": "V",
		"recarga": controlador.recarga_da_tecnica(NUMERO), "recarga_total": RECARGA, "sem_energia": false, "bloqueada": false}


func _exit_tree() -> void:
	dispensar()
