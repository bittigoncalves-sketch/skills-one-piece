extends AkumaGolpe
## Golpe das Zoans que ainda usam o molde dos 4 tipos (os Lobos): arma a pose e dispara o efeito quando a tecla é solta
## (ou na hora, num toque curto). A retenção em si é da base (`retencao`).
const POSE := {"Z": "akg_garras", "X": "akg_garras", "C": "akg_sopro", "V": "akg_cabeca"}
var ao_soltar := Callable()


func _montar() -> void:
	pose(POSE.get(tecla, "akg_garras"), 0.5, 0.2)


func _passo(_dt: float) -> void:
	if retencao and t < RETENCAO_EM + 0.02:          # tecla ainda presa: espera a base reter; já solta, sai na hora
		return
	if ao_soltar.is_valid():
		ao_soltar.call()
	encerrar(0.3)
