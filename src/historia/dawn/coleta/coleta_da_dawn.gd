class_name ColetaDaDawn
extends Node3D
## COLETÁVEIS DA DAWN na cena (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md, fase V1). As regras estão em `RegrasDaColeta` (puras).
##
## Um nó só, registrado UMA vez no HUD como interagível (tecla E): acha a planta mais perto do jogador em vez de registrar centenas de nós
## (mesmo molde do `EventosDaDawn`). As plantas são espalhadas na primeira vez que o jogador pisa na Dawn (o relevo já tem colisão), com
## sorteio estável. Colher → item nas Provisões, a planta some e rebrota no tempo da ficha; o cogumelo-lume só aparece à noite.
##
## Visual PROVISÓRIO de caixas coloridas até as folhas do Codex (lote G) virarem modelos voxel no Blender (fase V4): se a biblioteca tiver
## `dawn_planta_<id>`, usa o modelo. Roda onde a história roda (anfitrião); o convidado do co-op ainda não colhe (limitação declarada).
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
const ILHA := "ilha_vila_comercio"
const CENTRO := Vector2(2250, 0)
const NIVEL_MINIMO := 0.2                 # abaixo disto o raio bateu no fundo do mar (medido 04/12: 2 conchas a y < 0)

var hud: Node
var progressao: ProgressaoDoPersonagem
var biblioteca: BibliotecaDeModelos
var ciclo: CicloDiaNoite
var jogador_de: Callable
var ilha_de: Callable
var centro := CENTRO
var noite_forcada := -1                  # teste: -1 = segue o ciclo; 0/1 força dia/noite

## [{id, no: Node3D, pronta_em: float}] — `pronta_em` em segundos de jogo deste nó (0 = pronta).
var plantas: Array[Dictionary] = []
## As fogueiras de cozinhar (`FogueiraDaDawn`), postas junto com as plantas; o mesmo E as abre (receitas).
var fogueiras: Array[FogueiraDaDawn] = []
var espalhadas := false
var tempo := 0.0
var _rng := RandomNumberGenerator.new()
var _noite_antes := -1
static var _malhas := {}


func _process(delta: float) -> void:
	tempo += delta
	if not espalhadas:
		if _na_dawn():
			espalhar()
		return
	var noite := noite()
	var mudou_noite := int(noite) != _noite_antes
	_noite_antes = int(noite)
	for p in plantas:
		var no: Node3D = p["no"]
		if float(p["pronta_em"]) > 0.0 and tempo >= float(p["pronta_em"]):
			p["pronta_em"] = 0.0
			_parte_colhida(no).visible = true
			no.visible = RegrasDaColeta.visivel(p["id"], noite)
		elif mudou_noite and float(p["pronta_em"]) == 0.0:
			no.visible = RegrasDaColeta.visivel(p["id"], noite)


func noite() -> bool:
	if noite_forcada >= 0:
		return noite_forcada == 1
	return ciclo != null and ciclo.noite()


func jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null


func _na_dawn() -> bool:
	var j := jogador()
	return j != null and ilha_de.is_valid() and str(ilha_de.call(j.global_position)) == ILHA


## Espalha todas as plantas da ficha no relevo (raio de cima para baixo). Sem chão embaixo (mar, buraco): a planta não nasce.
func espalhar() -> void:
	espalhadas = true
	var espaco := get_world_3d().direct_space_state
	for ponto: Dictionary in RegrasDaColeta.pontos():
		var l: Vector2 = ponto["local"]
		var x := centro.x + l.x
		var z := centro.y + l.y
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 300.0, z), Vector3(x, -30.0, z))
		var r := espaco.intersect_ray(q)
		if r.is_empty() or float(r["position"].y) < NIVEL_MINIMO:
			continue                                  # mar/fundo do mar: não é chão de planta
		var no := _visual(ponto["id"])
		add_child(no)
		no.global_position = r["position"]
		no.rotation.y = float(hash(l)) * 0.001
		no.visible = RegrasDaColeta.visivel(ponto["id"], noite())
		plantas.append({"id": ponto["id"], "no": no, "pronta_em": 0.0})
	for l: Vector2 in FogueiraDaDawn.PONTOS:
		var q := PhysicsRayQueryParameters3D.create(Vector3(centro.x + l.x, 300.0, centro.y + l.y), Vector3(centro.x + l.x, -30.0, centro.y + l.y))
		var r := espaco.intersect_ray(q)
		if r.is_empty() or float(r["position"].y) < NIVEL_MINIMO:
			continue
		var f := FogueiraDaDawn.new()
		f.name = "Fogueira_%d" % fogueiras.size()
		if biblioteca != null and biblioteca.tem("dawn_planta_fogueira_cozinha"):
			var m := biblioteca.instanciar("dawn_planta_fogueira_cozinha")
			if m != null:
				f.add_child(m)
		add_child(f)
		f.global_position = r["position"]
		fogueiras.append(f)
	_noite_antes = int(noite())


## A planta mais perto do jogador, pronta e visível, a até `RegrasDaColeta.ALCANCE` (ou {}).
func mais_perto() -> Dictionary:
	var j := jogador()
	if j == null:
		return {}
	var melhor := {}
	var d_melhor := RegrasDaColeta.ALCANCE
	for p in plantas:
		var no: Node3D = p["no"]
		if float(p["pronta_em"]) > 0.0 or not no.visible or not _parte_colhida(no).visible:
			continue
		var d := no.global_position.distance_to(j.global_position)
		if d <= d_melhor:
			melhor = p
			d_melhor = d
	return melhor


## A fogueira ao alcance do jogador (ou null).
func fogueira_perto() -> FogueiraDaDawn:
	var j := jogador()
	if j == null:
		return null
	for f in fogueiras:
		if f.global_position.distance_to(j.global_position) <= FogueiraDaDawn.ALCANCE:
			return f
	return null


## Tecla E (HUD). Devolve true se colheu ou abriu a fogueira (o HUD para de procurar outro interagível).
func interagir() -> bool:
	var f := fogueira_perto()
	if f != null and hud != null and hud.has_method("abrir_loja"):
		hud.abrir_loja(f)
		return true
	var p := mais_perto()
	if p.is_empty():
		return false
	return colher(p)


func colher(p: Dictionary) -> bool:
	var r := RegrasDaColeta.colher(p["id"], noite(), _rng)
	if r.has("erro"):
		_avisar(str(r["erro"]))
		return false
	if progressao == null or not Provisoes.guardar(progressao, r["item"], int(r["qtd"])):
		return false
	var no: Node3D = p["no"]
	_parte_colhida(no).visible = false
	p["pronta_em"] = tempo + float(RegrasDaColeta.PLANTAS[p["id"]]["rebrota"])
	progressao.mudou.emit()
	_avisar("+%d %s" % [int(r["qtd"]), Provisoes.ITENS[r["item"]]["nome"]])
	return true


func dica() -> String:
	if fogueira_perto() != null:
		return "E: cozinhar na fogueira"
	var p := mais_perto()
	return "E: colher %s" % RegrasDaColeta.PLANTAS[p["id"]]["nome"] if not p.is_empty() else ""


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)


## O que some ao colher: o objeto "Coletavel" do modelo (as amoras, o trevo de 4 folhas — a planta fica) ou a planta inteira.
static func _parte_colhida(no: Node3D) -> Node3D:
	var parte := no.find_child("Coletavel", true, false) as Node3D
	return parte if parte != null else no


# ------------------------------------------------------------------ visual
## Modelo da loja (`dawn_planta_<id>`, fase V4) ou caixas coloridas provisórias: uma moita verde + o "destaque" na cor do coletável
## (o que se colhe salta à vista — plano §2). O cogumelo-lume brilha.
func _visual(id: String) -> Node3D:
	var modelo := RegrasDaColeta.modelo(id)
	if biblioteca != null and biblioteca.tem(modelo):
		var inst: Node3D = biblioteca.instanciar(modelo)
		if inst != null:
			inst.name = "Planta_" + id
			return inst
	var raiz := Node3D.new()
	raiz.name = "Planta_" + id
	var cor: Color = RegrasDaColeta.PLANTAS[id]["cor"]
	var lume := bool(RegrasDaColeta.PLANTAS[id].get("noite", false))
	match id:
		"concha":
			_caixa(raiz, Vector3(0.28, 0.08, 0.22), Vector3(0, 0.04, 0), cor)
		"cogumelo_marrom", "cogumelo_vermelho", "cogumelo_lume":
			_caixa(raiz, Vector3(0.12, 0.28, 0.12), Vector3(0, 0.14, 0), Color(0.92, 0.88, 0.78))
			_caixa(raiz, Vector3(0.42, 0.14, 0.42), Vector3(0, 0.33, 0), cor, lume)
			if id == "cogumelo_vermelho":
				_caixa(raiz, Vector3(0.08, 0.03, 0.08), Vector3(0.1, 0.41, 0.06), Color.WHITE)
				_caixa(raiz, Vector3(0.08, 0.03, 0.08), Vector3(-0.09, 0.41, -0.08), Color.WHITE)
		"junco", "samambaia":
			for i in 5:
				var a := TAU * i / 5.0
				_caixa(raiz, Vector3(0.08, 0.9 if id == "junco" else 0.5, 0.08), Vector3(cos(a) * 0.18, 0.45 if id == "junco" else 0.25, sin(a) * 0.18), cor)
		_:
			_caixa(raiz, Vector3(0.7, 0.5, 0.7), Vector3(0, 0.25, 0), Color(0.22, 0.48, 0.2))
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				_caixa(raiz, Vector3(0.14, 0.14, 0.14), Vector3(cos(a) * 0.3, 0.45 + 0.08 * (i % 2), sin(a) * 0.3), cor, lume)
	return raiz


func _caixa(pai: Node3D, tam: Vector3, pos: Vector3, cor: Color, brilha := false) -> void:
	var chave := "%s|%s|%s" % [str(tam), cor.to_html(), str(brilha)]
	if not _malhas.has(chave):
		var m := BoxMesh.new()
		m.size = tam
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cor
		if brilha:
			mat.emission_enabled = true
			mat.emission = cor
			mat.emission_energy_multiplier = 2.5
		m.material = mat
		_malhas[chave] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _malhas[chave]
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
