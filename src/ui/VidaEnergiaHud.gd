class_name VidaEnergiaHud
extends Control
## Editor de janelas (05/10/2026): o id desta janela no layout salvo.
const ID_DO_LAYOUT := "vida_energia"
# ============================================================================
#  VIDA E ENERGIA NA TELA DO MODO HISTÓRIA (pedido do dono, 21/09/2026).
#
#  As mesmas barras da arena (`BarraHud`, cores de `Estilo`), no mesmo canto
#  superior esquerdo — mas SÓ vida e energia: dash, dano total e mira são coisas
#  da arena que o personagem da história não tem (ver cabeçalho da `HistoriaHud`).
#
#  Lê o corpo a cada quadro, como o `StatsHud`: dano, cura, renascer e ponto de
#  Vitalidade mexem na vida por caminhos diferentes, e ler o valor é mais barato
#  do que escutar todos eles. A barra só redesenha quando o valor muda.
#
#  O número é o MESMO da janela de status (M) — os dois usam `vida_exibida`:
#  vida arredonda para o mais perto, mas nunca mostra 0 com o corpo vivo (0,3 é
#  vivo). Arredondar para cima, como a janela fazia, mostrava 18 com a vida em
#  17,002: a regeneração (0,5%/s) tira a vida do inteiro logo depois do dano.
#  Energia arredonda para BAIXO (não se gasta o que não se tem).
#
#  ⚠️ Não cita `Player` por nome: quem entrega o corpo é a `HistoriaHud`. Um
#  script que cita o Player puxa o Player para a compilação de quem só usa a HUD
#  (armadilha do test_modo_historia).
#
#  Duplica as ~5 linhas de rótulo do `StatsHud._set_bar` de propósito: mexer no
#  arquivo da arena para compartilhar não muda nada que se veja. GATILHO: um
#  terceiro HUD com barra e rótulo → extrair o par para um componente comum.
# ============================================================================

const LARGURA := 340.0   # largura de referência da lateral direita (fome/sede, reputação)
const ALTURA := 28.0
const MARGEM := 12.0
const ESPACO := 10.0
const FAIXA_DO_NIVEL := 26.0

## 19/12/2026, mockup do dono: retrato redondo com os arcos de vida e energia, selo de nível e uma faixa com os quatro valores.
const PAINEL := Vector2(456.0, 102.0)
const CENTRO := Vector2(52.0, 46.0)
const RAIO := 44.0
const FAIXA := Rect2(96.0, 30.0, 360.0, 44.0)
const PASSO := 87.0
const Retrato := preload("res://src/ui/retrato_do_hud.gd")

var _nivel := 1
var _r_vida := 1.0
var _r_energia := 1.0
var _so_coracoes := false
var _sobrevivencia := PackedInt32Array([-1, 0, -1, 0])        # fome, máx, sede, máx (a `SobrevivenciaHud` entrega)
var _ultimo := PackedInt32Array([-1, -1, -1, -1])
var _textos := ["", "", ""]                                    # vida, energia, nível
var _retrato: SubViewport
var _relogio := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(MARGEM, MARGEM)
	size = PAINEL
	_retrato = Retrato.new()
	add_child(_retrato)
	visible = false   # até existir um corpo para mostrar
	LayoutDeJanelas.aplicar(ID_DO_LAYOUT, self)


## Os corações do Minecraft (`HudMinecraft`) assumem a vida: somem o arco e o número dela.
func usar_coracoes() -> void:
	_so_coracoes = true
	queue_redraw()


func sobrevivencia(fome: int, fome_max: int, sede: int, sede_max: int) -> void:
	var novo := PackedInt32Array([fome, fome_max, sede, sede_max])
	if novo != _sobrevivencia:
		_sobrevivencia = novo
		queue_redraw()


func atualizar(jogador: Node) -> void:
	visible = jogador != null and is_instance_valid(jogador)
	if not visible:
		return
	var hp_max: float = jogador.max_health
	var en_max: float = jogador.max_energy
	var rv := snappedf(clampf(jogador.health / maxf(hp_max, 1.0), 0.0, 1.0), 0.005)
	var re := snappedf(clampf(jogador.energy / maxf(en_max, 1.0), 0.0, 1.0), 0.005)
	var nivel := maxi(1, int(jogador.get_meta("nivel", 1)))
	var agora := PackedInt32Array([vida_exibida(jogador.health), roundi(hp_max), floori(jogador.energy), roundi(en_max)])
	_relogio -= get_process_delta_time()
	if _relogio <= 0.0:
		_relogio = 2.0
		_retrato.conferir(jogador)
	if agora == _ultimo and nivel == _nivel and is_equal_approx(rv, _r_vida) and is_equal_approx(re, _r_energia):
		return
	_ultimo = agora
	_nivel = nivel
	_r_vida = rv
	_r_energia = re
	_textos = ["VIDA  %d / %d" % [agora[0], agora[1]], "ENERGIA  %d / %d" % [agora[2], agora[3]], "NIVEL:%d" % nivel]
	queue_redraw()


func _draw() -> void:
	ArteDoHud.moldura(self, FAIXA)
	var x := FAIXA.position.x + 16.0
	var y := FAIXA.position.y + FAIXA.size.y * 0.5
	var itens := [["coracao", ArteDoHud.VIDA, _ultimo[0], _ultimo[1]], ["raio", ArteDoHud.ENERGIA, _ultimo[2], _ultimo[3]],
		["carne", ArteDoHud.FOME, _sobrevivencia[0], _sobrevivencia[1]], ["gota", ArteDoHud.SEDE, _sobrevivencia[2], _sobrevivencia[3]]]
	for item in itens:
		if int(item[2]) >= 0 and not (_so_coracoes and item[0] == "coracao"):
			ArteDoHud.icone(self, item[0], Vector2(x, y - 2.0), 2.0, item[1])
			ArteDoHud.texto(self, Vector2(x + 11.0, y + 2.0), "%d/%d" % [item[2], item[3]], 13)
			var barra := Rect2(x + 11.0, y + 8.0, 58.0, 5.0)
			draw_rect(barra, Color(0, 0, 0, 0.7))
			draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(float(item[2]) / maxf(float(item[3]), 1.0), 0.0, 1.0), 5.0)), item[1])
		x += PASSO
	# retrato e arcos (vida à esquerda, energia à direita, enchendo de baixo para cima)
	draw_circle(CENTRO, RAIO + 3.0, ArteDoHud.OURO)
	draw_circle(CENTRO, RAIO, ArteDoHud.FUNDO)
	if not _so_coracoes:
		draw_arc(CENTRO, RAIO - 5.0, PI * 0.5, PI * 0.5 + PI * _r_vida, 32, ArteDoHud.VIDA, 7.0)
	draw_arc(CENTRO, RAIO - 5.0, PI * 0.5, PI * 0.5 - PI * _r_energia, 32, ArteDoHud.ENERGIA, 7.0)
	draw_circle(CENTRO, RAIO - 10.0, Color(0.22, 0.34, 0.46))
	if DisplayServer.get_name() != "headless":
		var pontos := PackedVector2Array()
		var uvs := PackedVector2Array()
		for i in 40:
			var d := Vector2.from_angle(TAU * i / 40.0)
			pontos.append(CENTRO + d * (RAIO - 10.0))
			uvs.append(Vector2(0.5, 0.5) + d * 0.5)
		draw_colored_polygon(pontos, Color.WHITE, uvs, _retrato.get_texture())
	draw_arc(CENTRO, RAIO - 10.0, 0.0, TAU, 40, ArteDoHud.OURO, 2.0, true)
	ArteDoHud.icone(self, "coracao", CENTRO + Vector2(-30.0, -36.0), 2.0, ArteDoHud.VIDA)
	ArteDoHud.icone(self, "raio", CENTRO + Vector2(30.0, -36.0), 2.0, ArteDoHud.ENERGIA)
	var selo := Rect2(CENTRO.x - 30.0, CENTRO.y + RAIO - 10.0, 60.0, 20.0)
	ArteDoHud.moldura(self, selo, true)
	ArteDoHud.texto(self, Vector2(selo.position.x, selo.position.y + 15.0), "Nv. %d" % _nivel, 13, ArteDoHud.OURO_CLARO, selo.size.x, HORIZONTAL_ALIGNMENT_CENTER)


## O número de vida que as telas mostram (esta HUD e a janela de status).
static func vida_exibida(vida: float) -> int:
	return maxi(roundi(vida), 1) if vida > 0.0 else 0


func texto_da_vida() -> String:
	return _textos[0]


func texto_do_nivel() -> String:
	return _textos[2]


func texto_da_energia() -> String:
	return _textos[1]
