class_name PerfilGrafico
extends Node
# ============================================================================
#  PERFIL GRÁFICO — modo ECONOMIA do Modo História (30/10/2026).
#
#  Pedido do dono: desenhar menos, para aparelhos fracos e PC em economia de bateria. A medição
#  (tools/dev_tests/medir_desempenho_historia.gd, meio-dia, mesma cena) mostrou que o motor já
#  corta o que está fora do cone da câmera, e que o custo está em outro lugar:
#    • a sombra do sol (4 cascatas) responde por 65–90 % das chamadas de desenho e ~65 % das primitivas;
#    • objetos que ocupam poucos pixels ainda geram uma chamada de desenho cada.
#  Perfil LEVE (escolhido pelo dono; nada disso vale no modo NORMAL, que fica como era):
#    1. sombra do sol e da lua com 2 cascatas (era 4);
#    2. objetos do mapa que ocupariam menos de `PIXELS_MINIMOS` pixels somem (alcance de visibilidade
#       pelo tamanho do objeto e pelo tamanho da janela; nunca mexe em quem já tem alcance próprio,
#       em malha com esqueleto, nem em MultiMesh que cobre uma ilha inteira — o tamanho dele é enorme).
#  Medido (RTX 3050, 960×540): chamadas de desenho −52 a −67 %, primitivas −30 %, CPU de render −32 a −44 %.
#
#  ATIVAÇÃO: AUTOMÁTICO (padrão) liga sozinho com o notebook na bateria e volta na tomada; NORMAL e
#  ECONOMIA forçam. A escolha é do APARELHO (user://perfil_grafico.cfg), não do personagem.
#  Bateria: o Godot 4 não tem API; no Linux lê /sys/class/power_supply. Em Windows/macOS o automático
#  fica em NORMAL (gatilho: se um dono jogar lá, ler a energia pelo sistema).
#  Em headless o automático nunca liga (testes não dependem de a máquina estar na bateria).
#
#  O que NÃO faz: descarregar da memória nem pausar simulação (decisão do dono: só deixar de desenhar).
#  Pop-in: objetos pequenos aparecem de repente ao chegar perto; o alcance usa folga de 5 m contra pisca.
# ============================================================================

## Os números gravados em user://perfil_grafico.cfg. NORMAL/ECONOMIA são os nomes antigos (30/10): valem MODERNO e CONSIDERAVEL.
enum Modo { AUTO = 0, MODERNO = 1, CONSIDERAVEL = 2, FRACO = 3, BATATA = 4, NORMAL = 1, ECONOMIA = 2 }

## MODOS DE DESEMPENHO (19/12/2026, pedido do dono). `sombra`: 0 = como é; 2 = duas cascatas; 1 = uma só. `sombra_dist`/`escala`: 0/1 = como é.
## `pixels`: objeto menor que isto some (0 = nada some). `grama`: alcance da grama 3D em m (0 = só os blocos). `arvore_2d`: além disto a
## árvore vira foto (0 = nunca). `npc`: NPC mais longe que isto de todo jogador dorme (some e não processa).
## `sombra` 3 = sem sombra do sol. `distancia`: até onde se desenha (m; `SEM_LIMITE` = tudo). `ssao`/`glow`/`contorno`/`contra`: efeitos de
## tela e luz de apoio. `ceu`: oitavas das nuvens. `lod`: erro em pixels aceito antes de trocar a malha por uma mais simples.
const SEM_LIMITE := 4000
const NIVEIS := {
	Modo.MODERNO: {"sombra": 0, "sombra_dist": 0.0, "msaa": true, "escala": 1.0, "pixels": 0.0, "grama": 40.0, "pisada": true, "arvore_2d": 0.0, "npc": 90.0, "sombra_de_personagem": 30.0, "mar": 256, "mar_pixel": true, "distancia": SEM_LIMITE, "ssao": true, "glow": true, "contorno": true, "contra": true, "ceu": 5, "lod": 1.0, "reflexo": true, "nuvens": true, "astros": true, "mar_agitado": true, "vento": true, "estrelas": true, "textura": 1},
	Modo.CONSIDERAVEL: {"sombra": 2, "sombra_dist": 0.0, "msaa": true, "escala": 1.0, "pixels": 2.5, "grama": 40.0, "pisada": true, "arvore_2d": 0.0, "npc": 70.0, "sombra_de_personagem": 24.0, "mar": 192, "mar_pixel": true, "distancia": SEM_LIMITE, "ssao": true, "glow": true, "contorno": true, "contra": true, "ceu": 5, "lod": 1.0, "reflexo": true, "nuvens": true, "astros": true, "mar_agitado": true, "vento": true, "estrelas": true, "textura": 1},
	Modo.FRACO: {"sombra": 2, "sombra_dist": 60.0, "msaa": false, "escala": 0.75, "pixels": 4.0, "grama": 24.0, "pisada": false, "arvore_2d": 70.0, "npc": 60.0, "sombra_de_personagem": 16.0, "mar": 128, "mar_pixel": true, "distancia": 400, "ssao": false, "glow": true, "contorno": true, "contra": true, "ceu": 4, "lod": 2.0, "reflexo": false, "nuvens": true, "astros": true, "mar_agitado": true, "vento": true, "estrelas": true, "textura": 2},
	Modo.BATATA: {"sombra": 3, "sombra_dist": 25.0, "msaa": false, "escala": 0.5, "pixels": 8.0, "grama": 0.0, "pisada": false, "arvore_2d": 30.0, "npc": 40.0, "sombra_de_personagem": 0.0, "mar": 64, "mar_pixel": false, "distancia": 200, "ssao": false, "glow": false, "contorno": false, "contra": false, "ceu": 2, "lod": 4.0, "reflexo": false, "nuvens": false, "astros": true, "mar_agitado": false, "vento": false, "estrelas": false, "textura": 3},
}
## Lista do menu ESC (24/12/2026): [nome, metros]. 0 = a do modo de desempenho.
const DISTANCIAS := [["Automática", 0], ["Muito curta (120 m)", 120], ["Curta (200 m)", 200], ["Média (350 m)", 350], ["Longa (600 m)", 600], ["Máxima", SEM_LIMITE]]
## "Configurações de otimização" (menu ESC): cada uma segue o modo de desempenho até o jogador mexer nela.
const OPCOES_SIM_NAO := [["nuvens", "Nuvens no céu"], ["sombras", "Sombras"], ["astros", "Sol e lua no céu"],
	["mar_agitado", "Agitação do mar e dos barcos"], ["vento", "Vento visível"], ["estrelas", "Estrelas no céu"]]
const TEXTURAS := [["Automático", 0], ["Máximo", 1], ["Médio", 2], ["Mínimo", 3]]
## Por nível de textura: [viés de mipmap, filtro anisotrópico]. Reduz nitidez e custo de amostragem; NÃO libera memória de vídeo.
const TEXTURA_NA_JANELA := {1: [0.0, Viewport.ANISOTROPY_4X], 2: [1.0, Viewport.ANISOTROPY_2X], 3: [2.5, Viewport.ANISOTROPY_DISABLED]}
## EMERGÊNCIA DE FPS: abaixo de `FPS_BAIXO` por `TEMPO_PARA_APERTAR` s sobe um degrau; acima de `FPS_BOM` por `TEMPO_PARA_SOLTAR` s desce um.
## A folga entre os dois números evita ficar ligando e desligando.
const FPS_BAIXO := 30.0
const FPS_BOM := 50.0
const TEMPO_PARA_APERTAR := 3.0
const TEMPO_PARA_SOLTAR := 10.0
const CARENCIA_DA_CARGA := 15.0      # s: a montagem do mapa derruba o FPS e não é emergência

const ARQUIVO := "user://perfil_grafico.cfg"
const GRUPO := &"perfil_grafico"
const PIXELS_MINIMOS := 2.5                # o do modo CONSIDERAVEL (antigo ECONOMIA)
const ALCANCE_MINIMO := 30.0
const FOLGA := 5.0
const INTERVALO := 2.0
const META_CORTADO := &"pg_cortado"
const FOV_PADRAO := 75.0

static var modo: int = Modo.AUTO
static var _lido := false
static var _efeitos_de_tela := true      # quadro de impacto e borrão dos golpes (23/12/2026); opção no menu de pausa
static var _nivel_em_uso: int = Modo.MODERNO
static var distancia := 0              # m escolhidos no menu (0 = a do modo)
static var sombras_ligadas := true     # o `CicloDiaNoite` reescreve a sombra a cada quadro e consulta isto
static var opcoes := {}                # só o que o jogador mexeu: nome → bool ("textura" → 1..3)
static var _ativos := {}               # o que está valendo agora (vazio fora do Modo História: tudo ligado)

## Quem diz se o aparelho está na bateria. Troca-se nos testes.
var na_bateria: Callable = PerfilGrafico.bateria_do_sistema
## Em headless o automático nunca liga; só um teste do automático desliga esta guarda.
var respeitar_headless := true
## Onde moram as peças do mapa (o corte só olha aqui).
var raiz_do_mapa: Node
## A carga por distância das ilhas: a distância de renderização também encolhe o raio dela (é o que poupa RAM).
var streaming: StreamingDeIlhas
var distancia_em_uso: int = SEM_LIMITE
var _camera_vista := 0
var _ar_original := {}
var economia := false               # algum corte do modo CONSIDERAVEL para baixo está valendo
var nivel_aplicado: int = Modo.MODERNO
var emergencia := 0                 # 0 (nada), 1 ou 2
var medir_fps: Callable = Engine.get_frames_per_second      # troca-se nos testes
var _valendo: Dictionary = {}
var _originais_janela := {}
var _fps_ruim := 0.0
var _fps_bom := 0.0
var _idade := 0.0
var _relogio_npc := 0.0
var _sombras_originais := {}      # DirectionalLight3D -> modo de sombra de antes
var _altura_usada := -1
var _tempo := 0.0


func _ready() -> void:
	add_to_group(GRUPO)
	carregar_uma_vez()
	reavaliar()


func _process(delta: float) -> void:
	if not (respeitar_headless and DisplayServer.get_name() == "headless"):
		vigiar_fps(delta)
		_relogio_npc -= delta
		if _relogio_npc <= 0.0:
			_relogio_npc = 0.5
			SonoDosNpcs.atualizar(get_tree(), float(_valendo.get("npc", 90.0)))
			SonoDosNpcs.sombras(get_tree(), float(_valendo.get("sombra_de_personagem", 30.0)))
	_camera()
	_tempo += delta
	if _tempo >= INTERVALO:
		_tempo = 0.0
		reavaliar()


# ------------------------------------------------------------- escolha do aparelho
static func carregar_uma_vez() -> void:
	if _lido:
		return
	_lido = true
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		modo = clampi(int(cfg.get_value("grafico", "modo", Modo.AUTO)), Modo.AUTO, Modo.BATATA)
		_efeitos_de_tela = bool(cfg.get_value("grafico", "efeitos_de_tela", true))
		distancia = clampi(int(cfg.get_value("grafico", "distancia", 0)), 0, SEM_LIMITE)
		opcoes = {}
		if cfg.has_section("otimizacao"):
			for k in cfg.get_section_keys("otimizacao"):
				opcoes[k] = cfg.get_value("otimizacao", k)


## O jogador escolheu: grava no aparelho e avisa quem está em jogo.
static func definir_modo(novo: int, arvore: SceneTree = null) -> void:
	modo = clampi(novo, Modo.AUTO, Modo.BATATA)
	_lido = true
	_gravar()
	if arvore != null:
		for no in arvore.get_nodes_in_group(GRUPO):
			(no as PerfilGrafico).reavaliar()


static func _gravar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("grafico", "modo", modo)
	cfg.set_value("grafico", "efeitos_de_tela", _efeitos_de_tela)
	cfg.set_value("grafico", "distancia", distancia)
	for k in opcoes:
		cfg.set_value("otimizacao", k, opcoes[k])
	cfg.save(ARQUIVO)


static func definir_distancia(metros: int, arvore: SceneTree = null) -> void:
	carregar_uma_vez()
	distancia = clampi(metros, 0, SEM_LIMITE)
	_gravar()
	if arvore != null:
		for no in arvore.get_nodes_in_group(GRUPO):
			(no as PerfilGrafico).reavaliar()


## Lido por quem anima o mundo (mar, barcos, vento).
static func ligada(nome: String) -> bool:
	return bool(_ativos.get(nome, true))


## O valor que o menu mostra: o em uso, ou o escolhido quando não há mundo aplicando.
static func valor_de(nome: String) -> Variant:
	if nome == "textura":
		return int(opcoes.get("textura", 0))
	return bool(opcoes.get(nome, _ativos.get(nome, true)))


static func definir_opcao(nome: String, valor: Variant, arvore: SceneTree = null) -> void:
	carregar_uma_vez()
	if nome == "textura" and int(valor) == 0:
		opcoes.erase(nome)
	else:
		opcoes[nome] = valor
	_gravar_e_reavaliar(arvore)


## Volta tudo a seguir o modo de desempenho.
static func restaurar_opcoes(arvore: SceneTree = null) -> void:
	carregar_uma_vez()
	opcoes = {}
	_gravar_e_reavaliar(arvore)


static func _gravar_e_reavaliar(arvore: SceneTree) -> void:
	_gravar()
	if arvore != null:
		for no in arvore.get_nodes_in_group(GRUPO):
			(no as PerfilGrafico).reavaliar()


static func definir_efeitos_de_tela(ligado: bool) -> void:
	carregar_uma_vez()
	_efeitos_de_tela = ligado
	_gravar()


## A escolha do jogador; o PC batata nunca os usa (releem a tela inteira).
static func efeitos_de_tela(contar_nivel := true) -> bool:
	carregar_uma_vez()
	return _efeitos_de_tela and not (contar_nivel and _nivel_em_uso == Modo.BATATA)


## Linux: alguma bateria descarregando. Outros sistemas: falso (ver o cabeçalho).
static func bateria_do_sistema() -> bool:
	if OS.get_name() != "Linux":
		return false
	var base := "/sys/class/power_supply"
	for nome in DirAccess.get_directories_at(base):
		var pasta := "%s/%s" % [base, nome]
		if FileAccess.get_file_as_string(pasta + "/type").strip_edges() == "Battery" \
				and FileAccess.get_file_as_string(pasta + "/status").strip_edges() == "Discharging":
			return true
	return false


## O nível que o modo escolhido pede agora (sem a emergência).
func nivel_escolhido() -> int:
	if modo != Modo.AUTO:
		return modo
	if respeitar_headless and DisplayServer.get_name() == "headless":
		return Modo.MODERNO
	var pelo_aparelho := nivel_do_aparelho()
	return maxi(pelo_aparelho, Modo.CONSIDERAVEL) if bool(na_bateria.call()) else pelo_aparelho


## Placa dedicada + 12 GB = moderno; placa com menos, ou sem placa com 12 GB = considerável; sem placa com 4–8 GB = fraco; menos = batata.
static func nivel_do_aparelho() -> int:
	if RenderingServer.get_video_adapter_name() == "":
		return Modo.MODERNO                       # sem vídeo (headless): não há o que detectar
	var gb := float(OS.get_memory_info().get("physical", 0)) / 1073741824.0
	if gb <= 0.0:
		return Modo.MODERNO
	var dedicada := RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
	if gb >= 11.0:
		return Modo.MODERNO if dedicada else Modo.CONSIDERAVEL
	if dedicada:
		return Modo.CONSIDERAVEL
	return Modo.FRACO if gb >= 3.5 else Modo.BATATA


func deve_economizar() -> bool:
	return nivel_escolhido() >= Modo.CONSIDERAVEL


## A linha da tabela com a emergência por cima.
func ajustes() -> Dictionary:
	var a: Dictionary = (NIVEIS[nivel_escolhido()] as Dictionary).duplicate()
	if emergencia >= 1:      # árvores distantes viram foto; a grama encurta e para de reagir
		a.arvore_2d = 60.0 if a.arvore_2d <= 0.0 else minf(a.arvore_2d, 60.0)
		a.grama = minf(a.grama, 22.0)
		a.pisada = false
		a.mar = mini(a.mar, 128)
	if emergencia >= 2:      # só os blocos
		a.arvore_2d = minf(a.arvore_2d, 40.0)
		a.grama = 0.0
		a.mar_pixel = false
	for k in opcoes:                       # a escolha do jogador vale sobre o modo e a emergência
		match k:
			"sombras":
				if not bool(opcoes[k]):
					a.sombra = 3
					a.sombra_de_personagem = 0.0
				elif int(a.sombra) == 3:
					a.sombra = 1
					a.sombra_de_personagem = 16.0
			"textura":
				a.textura = clampi(int(opcoes[k]), 1, 3)
			_:
				a[k] = bool(opcoes[k])
	if not a.mar_agitado:
		a.mar_pixel = false
	a.sombras = int(a.sombra) != 3
	return a


# ---------------------------------------------------------------------- aplicar
## Compara o que deveria valer agora com o que está valendo e só mexe se mudou (ou se a janela mudou de altura).
func reavaliar() -> void:
	var quer := ajustes()
	var metros: int = distancia if distancia > 0 else int(quer.distancia)
	if quer == _valendo and metros == distancia_em_uso and not (economia and _altura_usada != _altura_da_janela()):
		return
	distancia_em_uso = metros
	_camera_vista = 0
	_valendo = quer
	_ativos = quer
	nivel_aplicado = nivel_escolhido()
	_nivel_em_uso = nivel_aplicado
	economia = float(quer.pixels) > 0.0 or int(quer.sombra) != 0
	sombras_ligadas = int(quer.sombra) != 3
	_sombras(quer)
	_janela(quer)
	_ar(quer)
	_camera()
	if streaming != null:
		var carga := clampf(float(metros) + 100.0, 250.0, StreamingDeIlhas.RAIO_DE_CARGA)
		streaming.raio_de_carga = carga
		streaming.raio_de_descarga = carga + StreamingDeIlhas.RAIO_DE_DESCARGA - StreamingDeIlhas.RAIO_DE_CARGA
	_restaurar(raiz_do_mapa)
	_altura_usada = -1
	if float(quer.pixels) > 0.0:
		_altura_usada = _altura_da_janela()
		cobrir(raiz_do_mapa)
	GramaInterativa.configurar(float(quer.grama), bool(quer.pisada))
	ModelosDeArvoreNoAnel.definir_2d(get_tree(), float(quer.arvore_2d))
	get_tree().call_group(&"oceano_historia", "definir_detalhe", int(quer.mar), bool(quer.mar_pixel))


## Um quadro de FPS para a emergência. Separado do `_process` para o teste injetar o relógio.
func vigiar_fps(delta: float) -> void:
	_idade += delta
	if _idade < CARENCIA_DA_CARGA:
		return
	var fps := float(medir_fps.call())
	_fps_ruim = _fps_ruim + delta if fps < FPS_BAIXO else 0.0
	_fps_bom = _fps_bom + delta if fps > FPS_BOM else 0.0
	if _fps_ruim >= TEMPO_PARA_APERTAR and emergencia < 2:
		emergencia += 1
		_fps_ruim = 0.0
		print("[PerfilGrafico] emergência de FPS: degrau %d (%.0f FPS)" % [emergencia, fps])
		reavaliar()
	elif _fps_bom >= TEMPO_PARA_SOLTAR and emergencia > 0:
		emergencia -= 1
		_fps_bom = 0.0
		reavaliar()


func _janela(a: Dictionary) -> void:
	if not is_inside_tree():
		return
	var v := get_viewport()
	if _originais_janela.is_empty():
		_originais_janela = {"msaa": v.msaa_3d, "escala": v.scaling_3d_scale, "lod": v.mesh_lod_threshold, "vies": v.texture_mipmap_bias, "aniso": v.anisotropic_filtering_level}
	v.msaa_3d = _originais_janela.msaa if a.msaa else Viewport.MSAA_DISABLED
	v.scaling_3d_scale = minf(float(a.escala), float(_originais_janela.escala))
	v.mesh_lod_threshold = maxf(float(a.lod), float(_originais_janela.lod))
	v.texture_mipmap_bias = float(_originais_janela.vies) + float(TEXTURA_NA_JANELA[int(a.textura)][0])
	v.anisotropic_filtering_level = TEXTURA_NA_JANELA[int(a.textura)][1]


## Alcance da câmera. Só escreve quando a câmera ou a distância mudam; fora disso apenas impede de passar do limite, para não desfazer o
## encurtamento da `ZonaDeCombate`.
func _camera() -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return
	if not cam.has_meta(&"pg_far"):
		cam.set_meta(&"pg_far", cam.far)
	var alvo := float(cam.get_meta(&"pg_far"))
	if distancia_em_uso < SEM_LIMITE:
		alvo = minf(alvo, float(distancia_em_uso))
	if cam.get_instance_id() != _camera_vista or cam.far > alvo:
		cam.far = alvo
		_camera_vista = cam.get_instance_id()


## Efeitos de tela, luz de apoio, nuvens e a névoa que esconde o corte da distância.
func _ar(a: Dictionary) -> void:
	var cena := get_tree().current_scene if is_inside_tree() else null
	if cena == null:
		return
	var contra := cena.get_node_or_null("LuzDeContra") as DirectionalLight3D
	if contra != null:
		contra.visible = bool(a.contra)
	var contorno := cena.get_node_or_null("Contorno") as Node3D
	if contorno != null:
		contorno.visible = bool(a.contorno)
	var we := cena.get_node_or_null("Ambiente") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var env := we.environment
	if _ar_original.is_empty():
		_ar_original = {"ssao": env.ssao_enabled, "glow": env.glow_enabled, "modo": env.fog_mode, "densidade": env.fog_density,
			"ini": env.fog_depth_begin, "fim": env.fog_depth_end,
			"reflexo": env.reflected_light_source, "radiancia": env.sky.radiance_size if env.sky != null else Sky.RADIANCE_SIZE_256}
	env.ssao_enabled = bool(a.ssao) and bool(_ar_original.ssao)
	env.glow_enabled = bool(a.glow) and bool(_ar_original.glow)
	var limitada := distancia_em_uso < SEM_LIMITE
	env.fog_mode = Environment.FOG_MODE_DEPTH if limitada else _ar_original.modo
	env.fog_density = 1.0 if limitada else float(_ar_original.densidade)
	env.fog_depth_begin = distancia_em_uso * 0.6 if limitada else float(_ar_original.ini)
	env.fog_depth_end = float(distancia_em_uso) if limitada else float(_ar_original.fim)
	if env.sky != null and env.sky.sky_material is ShaderMaterial:
		var ceu := env.sky.sky_material as ShaderMaterial
		ceu.set_shader_parameter("oitavas", int(a.ceu))
		for par in [["com_nuvens", "nuvens"], ["com_astros", "astros"], ["com_estrelas", "estrelas"]]:
			ceu.set_shader_parameter(par[0], bool(a[par[1]]))
	# O céu animado redesenha o mapa de reflexo o tempo todo; a luz ambiente aqui é cor, então sem reflexo ele não faz falta.
	env.reflected_light_source = _ar_original.reflexo if a.reflexo else Environment.REFLECTION_SOURCE_DISABLED
	if env.sky != null:
		env.sky.radiance_size = _ar_original.radiancia if a.reflexo else Sky.RADIANCE_SIZE_32


## Sai do Modo História: a janela e os ajustes globais voltam ao que eram.
func _exit_tree() -> void:
	sombras_ligadas = true
	_ativos = {}
	if not _originais_janela.is_empty():
		get_viewport().msaa_3d = _originais_janela.msaa
		get_viewport().scaling_3d_scale = _originais_janela.escala
		get_viewport().mesh_lod_threshold = _originais_janela.lod
		get_viewport().texture_mipmap_bias = _originais_janela.vies
		get_viewport().anisotropic_filtering_level = _originais_janela.aniso
	GramaInterativa.configurar(40.0, true)


## Chamado também quando uma ilha acaba de ser montada (as peças dela são novas).
func cobrir(raiz: Node) -> int:
	if not economia or raiz == null:
		return 0
	var k := _pixels_por_metro_unitario() / float(_valendo.get("pixels", PIXELS_MINIMOS))
	var n := 0
	var pilha: Array[Node] = [raiz]
	while not pilha.is_empty():
		var no: Node = pilha.pop_back()
		pilha.append_array(no.get_children())
		if not (no is MeshInstance3D or no is MultiMeshInstance3D):
			continue
		var gi := no as GeometryInstance3D
		var ja_cortado := gi.has_meta(META_CORTADO)
		if gi.visibility_range_end > 0.0 and not ja_cortado:
			continue                                   # alcance próprio (fundo do mar, cardumes…): não é nosso
		if no is MeshInstance3D and ((no as MeshInstance3D).skin != null or no.get_parent() is Skeleton3D):
			continue                                   # malha com esqueleto: o AABB de repouso engana
		var diagonal := (gi.get_aabb().size * (gi.global_transform.basis.get_scale().abs())).length()
		gi.visibility_range_end = maxf(diagonal * k, ALCANCE_MINIMO)
		gi.visibility_range_end_margin = FOLGA
		gi.set_meta(META_CORTADO, true)
		n += 1
	return n


func _restaurar(raiz: Node) -> void:
	if raiz == null:
		return
	var pilha: Array[Node] = [raiz]
	while not pilha.is_empty():
		var no: Node = pilha.pop_back()
		pilha.append_array(no.get_children())
		if no is GeometryInstance3D and no.has_meta(META_CORTADO):
			(no as GeometryInstance3D).visibility_range_end = 0.0
			(no as GeometryInstance3D).visibility_range_end_margin = 0.0
			no.remove_meta(META_CORTADO)


## Sol e lua (a lua é criada pelo ciclo dia/noite ao lado do sol). Guarda o modo original na primeira vez.
func _sombras(a: Dictionary) -> void:
	var cena := get_tree().current_scene if is_inside_tree() else null
	if cena == null:
		return
	for nome in ["Sol", "Lua"]:
		var luz := cena.get_node_or_null(nome) as DirectionalLight3D
		if luz == null:
			continue
		if not _sombras_originais.has(luz):
			_sombras_originais[luz] = [luz.directional_shadow_mode, luz.directional_shadow_max_distance]
		var antes: Array = _sombras_originais[luz]
		luz.directional_shadow_mode = {0: antes[0], 1: DirectionalLight3D.SHADOW_ORTHOGONAL, 2: DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, 3: DirectionalLight3D.SHADOW_ORTHOGONAL}[int(a.sombra)]
		if nome == "Sol":
			luz.shadow_enabled = sombras_ligadas      # sem ciclo de dia e noite; com ele, o ciclo decide quem faz sombra
		luz.directional_shadow_max_distance = float(a.sombra_dist) if float(a.sombra_dist) > 0.0 else float(antes[1])


## Pixels que 1 metro ocupa a 1 metro de distância, na altura da janela e no campo de visão da câmera.
func _pixels_por_metro_unitario() -> float:
	var fov := FOV_PADRAO
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		fov = cam.fov
	return float(_altura_da_janela()) / (2.0 * tan(deg_to_rad(fov) * 0.5))


func _altura_da_janela() -> int:
	return get_window().size.y if is_inside_tree() else 720
