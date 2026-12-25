extends Node3D
## Sons de UMA técnica do OCEAN MAN (23/12/2026). Filho do golpe, criado em todos os peers (o convidado ouve pelo mesmo caminho do efeito visual);
## os tocadores são filhos deste nó: golpe cancelado, trocado ou encerrado leva o som junto, nada fica solto na cena.
## WAVs: `python3 -I tools/audio/gerar_sons_ocean_man.py` (síntese própria). O gerador LÊ o `ROTEIRO` abaixo para medir a mistura: mantenha cada bloco em JSON.

const PASTA := "res://assets/audio/frutas_codex/ocean_man/%s.wav"
const ALCANCE := 14.0          # `unit_size` das outras frutas do Codex (`CodexKit.tocar`); mesmo barramento (Master)
const MAX_VOZES := 8           # por jogador: a mais velha cala
const SEM_ALVO_DB := -6.0      # o golpe que não acertou ninguém soa mais fraco
const GRUPO := "voz_ocean_man"

## `tp_*`: pacote grátis da Soundza que o dono importou (23/12/2026), convertido para o padrão da pasta; fora do git pela licença.
## [quadro (30 q/s), som, dB, tom, lugar]. Lugares: "alvo" (onde feriu, ou a ponta do golpe), "frente" (ponta do golpe), "stand" (atrás do dono), "corpo" (segue o dono).
const ROTEIRO := {
	"M1": [[7, "punho_ar", -12, 1.0, "stand"], [12, "punho", -8, 1.0, "alvo"], [15, "punho", -8, 1.08, "alvo"], [18, "punho", -8, 0.96, "alvo"], [21, "punho", -8, 1.12, "alvo"], [24, "punho", -8, 1.02, "alvo"], [27, "punho", -8, 1.1, "alvo"], [30, "punho", -8, 0.94, "alvo"], [33, "punho", -8, 1.06, "alvo"], [36, "punho", -8, 1.0, "alvo"], [39, "punho", -8, 1.14, "alvo"],
		[42, "punho_ar", -11, 0.8, "stand"], [48, "punho_pesado", 0, 1.0, "alvo"]],
	"X": [[14.7, "canhao", -5, 1.0, "stand"], [22, "jato", -4, 1.05, "alvo"], [22.7, "canhao", -9, 1.06, "stand"], [30, "jato", -4, 1.0, "alvo"],
		[30.7, "canhao", -8, 0.92, "stand"], [38, "jato", -2, 0.86, "alvo"]],
	"Z": [[8.5, "corrente", -8, 1.0, "corpo"], [14.5, "ancora", -1, 1.0, "alvo"], [17, "puxao", -8, 1.0, "corpo"]],
	"C": [[4, "succao", -9, 1.2, "frente"], [11, "tp_sopro", -8, 0.9, "stand"], [14, "tp_soco_1", -9, 1.0, "alvo"], [16, "tp_soco_3", -11, 1.07, "alvo"], [18, "tp_soco_2", -11, 0.95, "alvo"], [20, "tp_soco_1", -11, 1.12, "alvo"], [22, "tp_soco_3", -9, 0.98, "alvo"], [24, "tp_soco_2", -11, 1.0, "alvo"], [26, "tp_soco_1", -11, 1.07, "alvo"], [28, "tp_soco_3", -11, 0.95, "alvo"], [30, "tp_soco_2", -9, 1.12, "alvo"], [32, "tp_soco_1", -11, 0.98, "alvo"], [34, "tp_soco_3", -11, 1.0, "alvo"], [36, "tp_soco_2", -11, 1.07, "alvo"], [38, "tp_soco_1", -9, 0.95, "alvo"], [40, "tp_soco_3", -11, 1.12, "alvo"], [42, "tp_soco_2", -11, 0.98, "alvo"], [44, "tp_soco_1", -11, 1.0, "alvo"], [46, "tp_soco_3", -9, 1.07, "alvo"], [48, "tp_soco_2", -11, 0.95, "alvo"], [50, "tp_soco_1", -11, 1.12, "alvo"], [52, "tp_soco_3", -11, 0.98, "alvo"], [54, "tp_soco_2", -9, 1.0, "alvo"], [56, "tp_soco_1", -11, 1.07, "alvo"], [58, "tp_soco_3", -11, 0.95, "alvo"], [60, "tp_soco_2", -11, 1.12, "alvo"],
		[67, "tp_sopro", -6, 0.7, "stand"], [72, "tp_soco_final", -1, 1.0, "alvo"], [73, "punho_gigante", -9, 1.15, "alvo"]],
	"V": [[4, "redemoinho", -9, 1.0, "frente"], [24, "succao", -8, 0.85, "frente"], [47, "pulso", -8, 1.12, "frente"], [76, "pulso", -8, 1.2, "frente"],
		[108, "punho_gigante", -1, 1.0, "frente"], [118, "expulsao", -8, 1.0, "frente"]],
	"F": [[7, "travessia", -6, 1.0, "corpo"], [14, "corte_dagua", -9, 0.9, "corpo"]],
	"G": [[7, "onda", -8, 1.0, "corpo"], [123, "quebra", -1, 1.0, "corpo"]]
}

var golpe: Node                  # a técnica (`ocean_man.gd`)
var ponta := Vector3.ZERO        # onde o golpe chega
var _fila: Array = []
var _seguem: Array[AudioStreamPlayer3D] = []
var _feriu_em := -1.0
var _ferido := Vector3.ZERO


static func criar(de: Node, clipe: String, na_ponta: Vector3) -> Node3D:
	var s: Node3D = load("res://src/combat/akumas/ocean_man/sons.gd").new()
	s.name = "SonsOceanMan"
	s.golpe = de
	s.ponta = na_ponta
	s._fila = (ROTEIRO[str(de.tecla)] as Array).duplicate()
	de.add_child(s)
	return s


## Põe na fila o roteiro de outra técnica, a partir do quadro `do_quadro` dele, tocando em `no_quadro` (a surra do Z usa os socos do clique).
func emendar(tecla: String, do_quadro: float, no_quadro: float) -> void:
	if golpe.voltas_do_canal > 0:          # rajada segurada: o que sobrou da volta anterior sai da fila
		_fila.clear()
	for e: Array in ROTEIRO[tecla]:
		if float(e[0]) >= do_quadro:
			_fila.append([float(e[0]) - do_quadro + no_quadro] + e.slice(1))


## O golpe feriu alguém neste quadro (chamado em todos os peers): o som do contato sai dali.
func contato(onde: Vector3) -> void:
	_feriu_em = golpe.t
	_ferido = onde


## Depois dos eventos do golpe, no mesmo passo de física: som e contato saem juntos.
func passo() -> void:
	for p in _seguem:
		if is_instance_valid(p):
			p.global_position = golpe.peito()
	while not _fila.is_empty() and golpe.quadro() >= float(_fila[0][0]):
		var e: Array = _fila.pop_front()
		tocar(str(e[1]), float(e[2]), float(e[3]), str(e[4]))


func tocar(som: String, db: float, tom: float, lugar: String) -> AudioStreamPlayer3D:
	var caminho := PASTA % som
	if not ResourceLoader.exists(caminho):          # arte fora do git: sem o WAV a técnica é muda, não quebra
		return null
	_abrir_vaga()
	var p := AudioStreamPlayer3D.new()
	p.stream = load(caminho)
	p.unit_size = ALCANCE
	p.pitch_scale = tom
	p.volume_db = db
	p.add_to_group(GRUPO)
	p.set_meta("dono", golpe.dono.get_instance_id())
	add_child(p)
	match lugar:
		"alvo":
			var feriu := is_equal_approx(_feriu_em, golpe.t)
			p.global_position = _ferido if feriu else ponta
			p.volume_db += 0.0 if feriu else SEM_ALVO_DB
		"frente": p.global_position = ponta
		"stand": p.global_position = golpe.peito() - golpe.dir * 0.8 + Vector3.UP * 0.6
		_:
			p.global_position = golpe.peito()
			_seguem.append(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p


func _abrir_vaga() -> void:
	var minhas: Array = get_tree().get_nodes_in_group(GRUPO).filter(func(v: Node) -> bool:
		return not v.is_queued_for_deletion() and v.get_meta("dono", 0) == golpe.dono.get_instance_id())
	while minhas.size() >= MAX_VOZES:
		(minhas.pop_front() as Node).queue_free()          # o grupo vem na ordem da árvore: golpe mais velho primeiro
