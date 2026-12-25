extends "res://src/historia/prontos/visual_do_pronto.gd"
## Forma lobo do Jabra pronto: a locomoção vem da base; aqui entram os golpes Z/X/C do kit e o uivo do V.
const MODELO := "res://assets/models/jabra/CH_Jabra.glb"
const FRUTA := "inu_inu_wolf"
const CLIPE_DA_TECLA := {"Z": "Fang", "X": "Claws", "C": "Howl"}

var _akuma: Node                     # o kit é criado pelo controlador; liga quando aparecer


func _init() -> void:
	caminho_do_modelo = MODELO
	fruta_do_pronto = FRUTA


func _ready() -> void:
	super()
	var alcateia := ator.get_node_or_null("AlcateiaDoJabra")
	if alcateia != null:
		alcateia.chamou.connect(func() -> void:
			if transformado():
				tocar_golpe("uivo", "Howl"))


func _golpes(fruta: ControladorFrutaDoMod) -> void:
	if fruta != null and fruta.fruta_id == FRUTA and fruta.akuma != null and fruta.akuma != _akuma:
		_akuma = fruta.akuma
		_akuma.golpe_usado.connect(_ao_usar_golpe)
	super(fruta)


func _ao_usar_golpe(tecla: String) -> void:
	if transformado() and CLIPE_DA_TECLA.has(tecla):
		tocar_golpe(tecla, CLIPE_DA_TECLA[tecla])
