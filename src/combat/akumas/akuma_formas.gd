class_name AkumaFormas
extends RefCounted
# ============================================================================
#  FORMAS PRÓPRIAS DOS KITS NOVOS (09/12/2026, relatório de teste: Pika "refeita", Mero "remake completo", Inu "por completo").
#  Antes, projéteis e campos dessas frutas reaproveitavam a pedra da Riki. Aqui cada fruta tem a SUA silhueta, em malhas emissivas
#  simples (caixas/esferas/cones: leem bem à distância, custo de GPU baixo, sem arte externa) + as partículas do `AkumaVisual`.
#    PIKA  — feixes finos, espelho octogonal (Yata no Kagami), sol com raios (Amaterasu).
#    MERO  — corações (Love Beam / Slave Arrow), cúpula rosa com corações subindo (Mellow).
#    INU   — garras em arco, lua + anéis (Uivo), cabeças de lobo em roda (Matilha); Okuchi: bagua de gelo/trovão, cristais, colunas de chama.
#  Contrato: `projetil` devolve os nós que giram; `campo` empilha discos/giratórios nas listas do efeito (quem chama já os anima).
#  GATILHO: se o dono aprovar um kit, trocar a forma procedural por modelo do Blender (`AkumaVisual.modelo`) só naquela fruta.
# ============================================================================


static func _mat(cor: Color, energia := 2.0, alfa := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(cor.r, cor.g, cor.b, alfa)
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = energia
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alfa < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _caixa(pai: Node3D, tam: Vector3, pos: Vector3, cor: Color, energia := 2.0, giro := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.material_override = _mat(cor, energia)
	mi.position = pos
	mi.rotation_degrees = giro
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


static func _esfera(pai: Node3D, raio: float, pos: Vector3, cor: Color, energia := 2.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	s.radial_segments = 10
	s.rings = 5
	mi.mesh = s
	mi.material_override = _mat(cor, energia)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


static func _cone(pai: Node3D, raio: float, altura: float, pos: Vector3, cor: Color, giro := Vector3.ZERO, energia := 2.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = raio
	c.height = altura
	c.radial_segments = 6
	mi.mesh = c
	mi.material_override = _mat(cor, energia)
	mi.position = pos
	mi.rotation_degrees = giro
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


## Coração: duas esferas e um cubo girado 45° (a ponta para baixo). Vira Node3D com `escala` em metros de largura.
static func coracao(pai: Node3D, largura: float, pos: Vector3, c1: Color, c2: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	pai.add_child(n)
	var r := largura * 0.27
	_esfera(n, r, Vector3(-r * 0.95, r * 0.55, 0), c1, 2.4)
	_esfera(n, r, Vector3(r * 0.95, r * 0.55, 0), c1, 2.4)
	_caixa(n, Vector3.ONE * r * 1.9, Vector3(0, -r * 0.1, 0), c1, 2.4, Vector3(0, 0, 45))
	_esfera(n, r * 0.45, Vector3(-r * 0.9, r * 0.8, r * 0.6), c2, 3.0)          # brilho
	return n


## Relâmpago em zigue-zague de caixas finas (do chão para cima). Usado pela Soru.
static func _raio_zigzag(pai: Node3D, base: Vector3, altura: float, cor: Color, energia := 4.0, espessura := 0.14) -> void:
	var seg := 5
	var passo := altura / float(seg)
	var x := 0.0
	for k in seg:
		var dx := (0.55 if k % 2 == 0 else -0.55) * (1.0 - float(k) / float(seg) * 0.4)
		_caixa(pai, Vector3(espessura, passo * 1.15, espessura), base + Vector3((x + dx * 0.5), passo * (k + 0.5), 0.0), cor, energia, Vector3(0, 0, -rad_to_deg(atan2(dx, passo))))
		x += dx


## Projétil da fruta/tecla: a silhueta própria. Devolve os nós que o efeito deve girar (pode ser vazio).
static func projetil(fruta: String, tecla: String, pai: Node3D, raio: float, c1: Color, c2: Color) -> Array[Node3D]:
	var giram: Array[Node3D] = []
	match fruta:
		"pika_pika":                                       # feixe: núcleo branco e halo dourado, longo no eixo da marcha (−Z)
			_caixa(pai, Vector3(raio * 0.7, raio * 0.7, raio * 9.0), Vector3.ZERO, c2, 4.0)
			_caixa(pai, Vector3(raio * 1.8, raio * 1.8, raio * 7.0), Vector3.ZERO, Color(c1.r, c1.g, c1.b, 1.0), 1.6)
			AkumaVisual.nuvem(pai, raio * 1.6, c1, 22, false, 0.35, 0.14)
		"mero_mero":
			var h := coracao(pai, raio * 2.6, Vector3.ZERO, c1, c2)
			giram.append(h)
			if tecla == "X":                                  # Love Beam (folha do Codex 09/12): coração na frente e um feixe longo, núcleo branco e halo rosa, atrás (+Z)
				_caixa(pai, Vector3(raio * 0.9, raio * 0.9, raio * 14.0), Vector3(0, 0, raio * 8.0), c2, 4.0)
				_caixa(pai, Vector3(raio * 2.0, raio * 2.0, raio * 12.0), Vector3(0, 0, raio * 7.0), c1, 1.4)
			if tecla == "C":
				_cone(pai, raio * 0.35, raio * 3.0, Vector3(0, 0, raio * 2.0), c2, Vector3(90, 0, 0))   # ponta da flecha para trás
			AkumaVisual.nuvem(pai, raio * 1.4, c2, 20, false, 0.5, 0.16)
		"inu_inu_wolf":                                    # três garras em arco, lado a lado, azul-lunar
			for k in 3:
				var a := (k - 1) * 22.0
				_caixa(pai, Vector3(raio * 0.35, raio * 2.6, raio * 0.35), Vector3((k - 1) * raio * 1.1, 0, 0), c1, 3.0, Vector3(0, 0, a))
			AkumaVisual.nuvem(pai, raio, c2, 16, false, 0.4, 0.18)
		"inu_inu_okuchi_no_makami":                        # bagua: oito pontas em roda (trovão laranja, gelo ciano), girando
			var roda := Node3D.new()
			pai.add_child(roda)
			for k in 8:
				var a := k * TAU / 8.0
				_cone(roda, raio * 0.28, raio * 1.2, Vector3(cos(a), sin(a), 0) * raio * 0.9, c1 if k % 2 == 0 else c2,
					Vector3(0, 0, rad_to_deg(a) - 90.0))
			_esfera(roda, raio * 0.45, Vector3.ZERO, c2, 3.5)
			giram.append(roda)
			AkumaVisual.nuvem(pai, raio, c1, 24, false, 0.5, 0.2)
		"neko_neko_leopard":                               # Rankyaku: meia-lua de corte, fina e larga, âmbar com fio claro
			for k in 5:
				var a := (k - 2) * 17.0
				_caixa(pai, Vector3(raio * 1.3, raio * 0.4, raio * 0.7), Vector3(sin(deg_to_rad(a)) * raio * 2.4, -absf(k - 2) * raio * 0.3, 0), c1, 3.2, Vector3(0, a, 0))
			_caixa(pai, Vector3(raio * 5.2, raio * 0.2, raio * 0.35), Vector3(0, raio * 0.1, 0), c1.lightened(0.6), 4.0)
			AkumaVisual.nuvem(pai, raio * 1.2, c2, 14, false, 0.3, 0.12)
		"neko_neko_sabertiger":
			if tecla == "C":                               # presa: cone longo de marfim com a base vermelha, apontando para trás (+Z)
				_cone(pai, raio * 0.8, raio * 6.0, Vector3(0, 0, raio * 3.0), c1, Vector3(90, 0, 0), 3.0)
				_esfera(pai, raio * 0.7, Vector3(0, 0, raio * 5.8), c2, 2.6)
			else:                                          # manchas do tigre: três pontos em triângulo, marfim com miolo vermelho
				for k in 3:
					var a := k * TAU / 3.0
					_esfera(pai, raio * 0.5, Vector3(cos(a), sin(a), 0) * raio * 0.9, c1, 3.0)
					_esfera(pai, raio * 0.22, Vector3(cos(a), sin(a), 0) * raio * 0.9, c2, 4.0)
			AkumaVisual.nuvem(pai, raio, c2, 14, false, 0.35, 0.14)
		"uo_uo_seiryu":                                    # vajra: haste dourada com duas coroas de pontas e relâmpago azul
			var vajra := Node3D.new()
			pai.add_child(vajra)
			_caixa(vajra, Vector3(raio * 0.35, raio * 0.35, raio * 3.4), Vector3.ZERO, c2, 3.0)
			for lado in [-1.0, 1.0]:
				for k in 4:
					var a := k * TAU / 4.0 + PI / 4.0
					_cone(vajra, raio * 0.16, raio * 1.3, Vector3(cos(a) * raio * 0.38, sin(a) * raio * 0.38, lado * raio * 1.9), c2, Vector3(90.0 + lado * 12.0 * -sin(a), lado * 12.0 * cos(a), 0), 3.2)
			_esfera(vajra, raio * 0.5, Vector3.ZERO, c1, 3.6)
			giram.append(vajra)
			AkumaVisual.nuvem(pai, raio * 1.3, c1, 26, false, 0.5, 0.2)
		"ryu_ryu_brachiosaurus":
			if tecla == "X":                               # Raio de Café Negro: feixe longo escuro com halo ocre (para trás, +Z)
				_caixa(pai, Vector3(raio * 0.9, raio * 0.9, raio * 9.0), Vector3(0, 0, raio * 4.5), Color(0.18, 0.1, 0.06), 1.0)
				_caixa(pai, Vector3(raio * 1.8, raio * 1.8, raio * 8.0), Vector3(0, 0, raio * 4.0), c2, 1.6)
			else:                                          # Lançador: rocha ocre com placas verde-água
				_esfera(pai, raio * 1.0, Vector3.ZERO, c2.darkened(0.2), 1.4)
				for k in 5:
					var a := k * TAU / 5.0
					_caixa(pai, Vector3(raio * 0.7, raio * 0.7, raio * 0.7), Vector3(cos(a), sin(a * 1.7), sin(a)) * raio * 0.8, c1, 2.2, Vector3(k * 20.0, k * 35.0, 0))
			AkumaVisual.nuvem(pai, raio * 1.2, c2, 18, false, 0.5, 0.2)
		"ryu_ryu_pachycephalosaurus":                      # morteiro: crânio-cúpula de osso com coroa de espinhos ferrugem
			_esfera(pai, raio * 0.9, Vector3.ZERO, c2, 1.6)
			for k in 7:
				var a := k * TAU / 7.0
				_cone(pai, raio * 0.14, raio * 0.6, Vector3(cos(a), sin(a), 0.2) * raio * 0.85, c1, Vector3(0, 0, rad_to_deg(a) - 90.0), 3.0)
			AkumaVisual.nuvem(pai, raio * 1.2, c1, 20, false, 0.5, 0.18)
		"ryu_ryu_pteranodon":                              # flecha-pena: haste fina e duas asas em V
			_caixa(pai, Vector3(raio * 0.25, raio * 0.25, raio * 4.0), Vector3(0, 0, raio * 1.6), c2, 3.0)
			for lado in [-1.0, 1.0]:
				_caixa(pai, Vector3(raio * 2.4, raio * 0.1, raio * 0.8), Vector3(lado * raio * 1.1, 0, raio * 2.6), c1, 3.0, Vector3(0, lado * -28.0, 0))
			_cone(pai, raio * 0.3, raio * 1.4, Vector3(0, 0, -raio * 0.6), c1, Vector3(-90, 0, 0), 3.4)
			AkumaVisual.nuvem(pai, raio * 1.0, c1, 14, false, 0.3, 0.12)
		"aro_aro":                                         # flecha: haste de madeira (atrás, +Z), ponta dourada na frente (−Z) e penas
			_caixa(pai, Vector3(raio * 0.3, raio * 0.3, raio * 5.0), Vector3(0, 0, raio * 2.2), c2, 2.0)
			_cone(pai, raio * 0.6, raio * 1.6, Vector3(0, 0, -raio * 0.9), c1, Vector3(-90, 0, 0), 3.2)
			for lado in [-1.0, 1.0]:
				_caixa(pai, Vector3(raio * 0.9, raio * 0.08, raio * 0.9), Vector3(lado * raio * 0.45, 0, raio * 4.4), c1.lightened(0.3), 2.4, Vector3(0, 0, lado * 25.0))
			AkumaVisual.nuvem(pai, raio * 0.9, c1, 12, false, 0.3, 0.1)
		"kiro_kiro":                                       # peso: bloco de aço com cinta escura e o selo "10t" (faixa clara)
			_caixa(pai, Vector3.ONE * raio * 1.6, Vector3.ZERO, c1, 1.4)
			_caixa(pai, Vector3(raio * 1.75, raio * 0.4, raio * 1.75), Vector3.ZERO, c2, 1.2)
			_caixa(pai, Vector3(raio * 0.9, raio * 0.18, raio * 1.7), Vector3(0, raio * 0.82, 0), c1.lightened(0.5), 2.4)
			AkumaVisual.nuvem(pai, raio * 1.2, c1, 16, false, 0.5, 0.18)
		"supa_supa":                                       # lâmina: dois traços cruzados de fio branco com brilho azul
			for k in 2:
				var a := 45.0 if k == 0 else -45.0
				_caixa(pai, Vector3(raio * 4.0, raio * 0.12, raio * 0.3), Vector3.ZERO, c1, 4.0, Vector3(0, 0, a))
				_caixa(pai, Vector3(raio * 4.4, raio * 0.4, raio * 0.6), Vector3.ZERO, c2, 1.4, Vector3(0, 0, a))
			AkumaVisual.nuvem(pai, raio, c2, 14, false, 0.3, 0.12)
		"batto_batto":                                     # asas de morcego: duas meias-luas roxas em V
			for lado in [-1.0, 1.0]:
				for k in 3:
					_caixa(pai, Vector3(raio * (1.8 - k * 0.45), raio * 0.18, raio * 0.4), Vector3(lado * raio * (0.9 + k * 0.5), -k * raio * 0.25, k * raio * 0.35), c1, 3.0, Vector3(0, lado * -20.0 * (k + 1), lado * -10.0))
			_esfera(pai, raio * 0.35, Vector3.ZERO, c2.lightened(0.3), 2.0)
			AkumaVisual.nuvem(pai, raio * 1.1, c1, 14, false, 0.3, 0.12)
		"horo_horo":                                       # fantasma: cabeça clara, olhos escuros e cauda de névoa para trás (+Z)
			var f := Node3D.new()
			pai.add_child(f)
			_esfera(f, raio * 0.9, Vector3.ZERO, c2, 2.0)
			_cone(f, raio * 0.8, raio * 2.4, Vector3(0, 0, raio * 1.6), c1, Vector3(90, 0, 0), 1.6)
			_esfera(f, raio * 0.14, Vector3(-raio * 0.3, raio * 0.15, -raio * 0.78), Color.BLACK, 0.2)
			_esfera(f, raio * 0.14, Vector3(raio * 0.3, raio * 0.15, -raio * 0.78), Color.BLACK, 0.2)
			giram.append(f)
			AkumaVisual.nuvem(pai, raio * 1.2, c1, 22, false, 0.6, 0.2)
		"imu":                                             # lança do vazio: esfera negra com halo sangue e ponta longa
			_esfera(pai, raio * 0.8, Vector3.ZERO, c2, 0.3)
			var aro := AkumaVisual.disco(pai, raio * 1.4, c1, c2, 2.6, 4.0, 0.5)
			giram.append(aro)
			_cone(pai, raio * 0.5, raio * 3.2, Vector3(0, 0, -raio * 1.8), c1, Vector3(-90, 0, 0), 3.2)
			AkumaVisual.nuvem(pai, raio * 1.2, c1, 18, false, 0.5, 0.16)
		"soru_soru":                                       # bola de raio: núcleo branco, arcos em zigue-zague e coroa lilás
			_esfera(pai, raio * 0.8, Vector3.ZERO, Color.WHITE, 4.5)
			_esfera(pai, raio * 1.3, Vector3.ZERO, c1, 1.6)
			for k in 4:
				var a := k * TAU / 4.0
				_raio_zigzag(pai, Vector3(cos(a) * raio * 0.9, -raio * 0.9, sin(a) * raio * 0.9), raio * 1.8, c2, 4.0, raio * 0.12)
			AkumaVisual.nuvem(pai, raio * 1.4, c1, 24, false, 0.4, 0.14)
	return giram


## Decoração do campo (chão já posto pelo efeito): giratórios para o efeito animar e partículas.
static func campo(fruta: String, tecla: String, raiz: Node3D, raio: float, c1: Color, c2: Color, giram: Array[Node3D]) -> void:
	var v := tecla == "V"
	match fruta:
		"pika_pika":
			if tecla == "C":                               # Yata no Kagami: espelho octogonal em pé diante do usuário
				var e := Node3D.new()
				e.position.y = raio * 0.55
				raiz.add_child(e)
				var disco := MeshInstance3D.new()
				var c := CylinderMesh.new()
				c.top_radius = raio * 0.55
				c.bottom_radius = raio * 0.55
				c.height = 0.12
				c.radial_segments = 8
				disco.mesh = c
				disco.material_override = _mat(c2, 3.2, 0.85)
				disco.rotation_degrees.x = 90.0
				e.add_child(disco)
				var aro := MeshInstance3D.new()
				var t := TorusMesh.new()
				t.inner_radius = raio * 0.52
				t.outer_radius = raio * 0.62
				t.rings = 8
				t.ring_segments = 8
				aro.mesh = t
				aro.material_override = _mat(c1, 3.0)
				aro.rotation_degrees.x = 90.0
				e.add_child(aro)
			elif v:                                        # Amaterasu: sol alto com raios que giram
				var sol := Node3D.new()
				sol.position.y = raio * 0.45
				raiz.add_child(sol)
				_esfera(sol, raio * 0.12, Vector3.ZERO, c2, 5.0)
				for k in 12:
					var a := k * TAU / 12.0
					_caixa(sol, Vector3(raio * 0.05, raio * 0.5, raio * 0.05), Vector3(cos(a), 0, sin(a)) * raio * 0.34, c1, 3.0, Vector3(90, 0, 0) + Vector3(0, -rad_to_deg(a), 0))
				giram.append(sol)
				AkumaVisual.nuvem(raiz, raio * 0.8, c1, 60, false, 1.6, 0.24)
		"mero_mero":
			if v:                                              # Mellow (folha do Codex): cúpula translúcida sobre o campo e anel brilhante no chão
				var cupula := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = raio
				sm.height = raio
				sm.is_hemisphere = true
				sm.radial_segments = 24
				sm.rings = 8
				cupula.mesh = sm
				cupula.material_override = _mat(c1, 0.8, 0.22)
				cupula.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				raiz.add_child(cupula)
				var anel_chao := MeshInstance3D.new()
				var tor := TorusMesh.new()
				tor.inner_radius = raio * 0.985
				tor.outer_radius = raio * 1.0
				tor.rings = 32
				tor.ring_segments = 6
				anel_chao.mesh = tor
				anel_chao.material_override = _mat(c2, 3.0)
				anel_chao.position.y = 0.08
				raiz.add_child(anel_chao)
			var n := 7 if v else 4
			for k in n:
				var a := k * TAU / n
				var r := raio * (0.6 if v else 0.55)
				var h := coracao(raiz, 0.9 + raio * 0.05, Vector3(cos(a) * r, 0.8 + 0.5 * (k % 3), sin(a) * r), c1, c2)
				h.scale = Vector3.ONE * (1.4 if v else 1.0)
			AkumaVisual.nuvem(raiz, raio * 0.8, c1, 52 if v else 32, false, 1.8, 0.3)
		"inu_inu_wolf":
			if tecla == "C":                               # Uivo: a lua cheia e dois anéis que sobem
				_esfera(raiz, raio * 0.16, Vector3(0, raio * 0.75, 0), c1.lightened(0.5), 3.2)
				var anel := AkumaVisual.disco(raiz, raio * 0.7, c1, c2, 2.0, 2.0, 0.55)
				anel.position.y = 0.5
				giram.append(anel)
			elif v:                                        # Matilha: cinco cabeças de lobo em roda
				var roda := Node3D.new()
				raiz.add_child(roda)
				for k in 5:
					var a := k * TAU / 5.0
					var cab := Node3D.new()
					cab.position = Vector3(cos(a), 1.0, sin(a)) * Vector3(raio * 0.62, 1.0, raio * 0.62)
					cab.rotation.y = -a
					roda.add_child(cab)
					var lobo := FormaZoan.copia("inu_inu_wolf", "Head", 1.8)     # a mesma cabeça da forma
					lobo.rotation.y = -PI * 0.5                                  # frente para +X, como a roda espera
					cab.add_child(lobo)
				giram.append(roda)
		"inu_inu_okuchi_no_makami":
			if tecla == "C":                               # Hakke de Gelo: cristais em círculo
				for k in 9:
					var a := k * TAU / 9.0
					var al := 1.4 + 0.9 * float(k % 3)
					_cone(raiz, 0.45, al, Vector3(cos(a), 0, sin(a)) * raio * 0.7 + Vector3(0, al * 0.5, 0), c1, Vector3(0, 0, 12.0 * ((k % 2) * 2 - 1)), 2.2)
			elif v:                                        # Nuvens de Chama: colunas de fogo e brasas
				for k in 8:
					var a := k * TAU / 8.0
					var p := Vector3(cos(a), 0, sin(a)) * raio * 0.6
					_cone(raiz, 0.8, 3.2, p + Vector3(0, 1.6, 0), c2, Vector3.ZERO, 2.6)
					_cone(raiz, 0.45, 2.2, p + Vector3(0, 1.4, 0), c2.lightened(0.5), Vector3.ZERO, 3.4)
				AkumaVisual.nuvem(raiz, raio * 0.8, c2, 64, false, 1.6, 0.34)
		"neko_neko_sabertiger":
			if v:                                          # Clarão das Presas: duas fileiras de presas de marfim que fecham como uma boca, com brilho vermelho no centro
				var dente := raio * 0.3                        # altura de cada presa
				for lado in [-1.0, 1.0]:
					for k in 6:
						var x := (k - 2.5) * raio * 0.26
						var y := dente * 0.5 if lado < 0.0 else dente * 1.5 + 0.6          # presa de baixo aponta para cima; a de cima, para baixo
						_cone(raiz, raio * 0.07, dente, Vector3(x, y, 0), c1, Vector3(0, 0, 180.0 if lado > 0.0 else 0.0), 2.8)
				_esfera(raiz, raio * 0.07, Vector3(0, dente + 0.3, 0), c2, 4.0)
				AkumaVisual.nuvem(raiz, raio * 0.5, c2, 36, false, 1.2, 0.2)
		"neko_neko_leopard":
			if tecla == "C" or v:                          # Pássaro da Vitória / Seis Reis: anéis de ar âmbar que se abrem no chão
				var anel := AkumaVisual.disco(raiz, raio * 0.55, c1, c2, 2.4, 6.0 if v else 4.0, 0.5)
				anel.position.y = 0.4
				giram.append(anel)
				AkumaVisual.nuvem(raiz, raio * 0.6, c1, 40 if v else 24, false, 0.9, 0.2)
		"uo_uo_seiryu":
			if tecla == "C":                               # Vendaval: três cones de vento azul empilhados, girando
				for k in 3:
					var cone := _cone(raiz, raio * (0.25 + 0.12 * k), 1.6, Vector3(0, 0.9 + k * 1.3, 0), c1, Vector3(180, 0, 0), 1.8)
					giram.append(cone)
				AkumaVisual.nuvem(raiz, raio * 0.6, c1, 40, false, 1.4, 0.24)
			elif v:                                        # Sopro Destruidor: coluna de chama dourada e raios azuis em roda
				for k in 7:
					var a := k * TAU / 7.0
					var p := Vector3(cos(a), 0, sin(a)) * raio * 0.55
					_cone(raiz, 0.7, 3.8, p + Vector3(0, 1.9, 0), c2, Vector3.ZERO, 2.8)
					_caixa(raiz, Vector3(0.12, 4.2, 0.12), p * 1.15 + Vector3(0, 2.1, 0), c1, 4.0, Vector3(0, 0, 8.0 * ((k % 2) * 2 - 1)))
				AkumaVisual.nuvem(raiz, raio * 0.8, c2, 64, false, 1.8, 0.36)
		"ryu_ryu_brachiosaurus":
			if v:                                          # Rainha Cintilante: seis pescoços verde-água com cabeça, subindo em roda; brilho ocre
				var roda := Node3D.new()
				raiz.add_child(roda)
				for k in 6:
					var a := k * TAU / 6.0
					var p := Vector3(cos(a), 0, sin(a)) * raio * 0.55
					_cone(roda, 0.8, 5.0, p + Vector3(0, 2.5, 0), c1, Vector3.ZERO, 2.0)
					_esfera(roda, 0.8, p + Vector3(0, 5.2, 0), c2, 2.6)
				giram.append(roda)
				AkumaVisual.nuvem(raiz, raio * 0.7, c2, 44, false, 1.6, 0.28)
		"ryu_ryu_pachycephalosaurus":
			if tecla == "C" or v:                          # meteoros de ferrugem caindo: esferas altas com cauda de cone
				var n := 9 if v else 4
				for k in n:
					var a := k * TAU / n
					var p := Vector3(cos(a), 0, sin(a)) * raio * (0.55 if v else 0.35) + Vector3(0, 3.0 + float(k % 3) * 1.4, 0)
					_esfera(raiz, 0.9, p, c1, 2.8)
					_cone(raiz, 0.7, 3.0, p + Vector3(0, 2.1, 0), c2, Vector3(180, 0, 0), 2.0)
				AkumaVisual.nuvem(raiz, raio * 0.7, c1, 50 if v else 28, false, 1.4, 0.3)
		"ryu_ryu_pteranodon":
			if tecla == "C":                               # Mergulho: três penas gigantes em leque sobre o chão
				for k in 3:
					var a := (k - 1) * 0.55
					_caixa(raiz, Vector3(0.7, 0.2, raio * 0.9), Vector3(sin(a) * raio * 0.35, 0.5, -cos(a) * raio * 0.1), c2, 2.4, Vector3(0, rad_to_deg(a), 0))
				AkumaVisual.nuvem(raiz, raio * 0.6, c1, 30, false, 1.0, 0.2)
			elif v:                                        # Tempestade: roda de asas (V de penas) em redemoinho
				var roda := Node3D.new()
				raiz.add_child(roda)
				for k in 8:
					var a := k * TAU / 8.0
					var asa := Node3D.new()
					asa.position = Vector3(cos(a), 2.2 + float(k % 3) * 0.8, sin(a)) * Vector3(raio * 0.6, 1.0, raio * 0.6)
					asa.rotation.y = -a
					roda.add_child(asa)
					for lado in [-1.0, 1.0]:
						_caixa(asa, Vector3(0.2, 0.12, 1.6), Vector3(0, 0, lado * 0.7), c1, 2.6, Vector3(0, lado * 24.0, 0))
				giram.append(roda)
				AkumaVisual.nuvem(raiz, raio * 0.8, c2, 56, false, 1.8, 0.26)
		"aro_aro":                                         # folha do Codex: setas deitadas no chão apontando PARA FORA, num anel (C) ou em duas coroas (V)
			var n_f := 12 if v else 6
			for coroa in (2 if v else 1):
				for k in n_f:
					var a := k * TAU / float(n_f) + coroa * 0.26
					var rr := raio * (0.38 if coroa == 0 else 0.7)
					var p := Vector3(cos(a), 0.35, sin(a)) * rr
					_cone(raiz, 0.55, 2.2, p + Vector3(cos(a), 0, sin(a)) * 1.1, c1, Vector3(0, -rad_to_deg(a) + 90.0, -90.0), 3.0)
					_caixa(raiz, Vector3(0.28, 0.2, 2.0), p - Vector3(cos(a), 0, sin(a)) * 0.6, c2, 2.0, Vector3(0, -rad_to_deg(a) + 90.0, 0))
			AkumaVisual.nuvem(raiz, raio * 0.5, c1, 30 if v else 16, false, 1.0, 0.16)
		"kiro_kiro":
			if tecla == "C":                               # Campo de Peso: três placas de aço empilhadas pairando, e um anel de pressão no chão
				for k in 3:
					_caixa(raiz, Vector3(raio * (0.9 - k * 0.2), 0.35, raio * (0.9 - k * 0.2)), Vector3(0, 3.0 + k * 0.5, 0), c1.darkened(k * 0.12), 1.5)
				var anel := AkumaVisual.disco(raiz, raio * 0.8, c1, c2, 1.8, 2.0, 0.6)
				anel.position.y = 0.4
				giram.append(anel)
		"supa_supa":
			var n_l := 8 if v else 4                       # lâminas em roda (estrela de corte), giram em volta do usuário
			var roda := Node3D.new()
			raiz.add_child(roda)
			for k in n_l:
				var a := k * TAU / float(n_l)
				var lam := Node3D.new()
				lam.position = Vector3(cos(a), 1.1, sin(a)) * raio * 0.55
				lam.rotation.y = -a
				roda.add_child(lam)
				_caixa(lam, Vector3(raio * 0.5, 0.16, 0.2), Vector3.ZERO, c1, 4.0)
				_caixa(lam, Vector3(raio * 0.56, 0.5, 0.4), Vector3.ZERO, c2, 1.2)
			giram.append(roda)
			AkumaVisual.nuvem(raiz, raio * 0.6, c2, 36 if v else 22, false, 1.0, 0.16)
		"batto_batto":
			var asas := Node3D.new()
			raiz.add_child(asas)
			var n_b := 9 if v else 5                       # morcegos em roda: V de duas asas e um corpo
			for k in n_b:
				var a := k * TAU / float(n_b)
				var b := Node3D.new()
				b.position = Vector3(cos(a), 2.0 + float(k % 3) * 0.7, sin(a)) * Vector3(raio * 0.6, 1.0, raio * 0.6)
				b.rotation.y = -a
				asas.add_child(b)
				_esfera(b, 0.25, Vector3.ZERO, c2.lightened(0.35), 1.6)
				for lado in [-1.0, 1.0]:                       # asa de morcego: braço para cima e três "dedos" abertos para baixo
					_caixa(b, Vector3(0.16, 0.16, 0.9), Vector3(0, 0.25, lado * 0.5), c1, 3.0, Vector3(lado * 30.0, 0, 0))
					for d in 3:
						_caixa(b, Vector3(0.1, 0.1, 1.0), Vector3(-0.35 + d * 0.35, -0.1, lado * 1.15), c1, 3.0, Vector3(lado * (25.0 + d * 12.0), 0, 0))
			giram.append(asas)
			AkumaVisual.nuvem(raiz, raio * 0.7, c1, 30 if v else 18, false, 1.4, 0.2)
		"horo_horo":
			if v:                                          # Ilha dos Fantasmas: sete fantasmas boiando em roda
				var roda := Node3D.new()
				raiz.add_child(roda)
				for k in 7:
					var a := k * TAU / 7.0
					var fan := Node3D.new()
					fan.position = Vector3(cos(a), 2.4 + float(k % 2) * 0.8, sin(a)) * Vector3(raio * 0.6, 1.0, raio * 0.6)
					fan.rotation.y = -a
					roda.add_child(fan)
					_esfera(fan, 0.7, Vector3.ZERO, c2, 2.0)
					_cone(fan, 0.65, 1.8, Vector3(0, -1.0, 0), c1, Vector3(180, 0, 0), 1.6)
					_esfera(fan, 0.1, Vector3(-0.25, 0.1, -0.6), Color.BLACK, 0.2)
					_esfera(fan, 0.1, Vector3(0.25, 0.1, -0.6), Color.BLACK, 0.2)
				giram.append(roda)
				AkumaVisual.nuvem(raiz, raio * 0.8, c1, 50, false, 1.8, 0.28)
		"imu":
			if tecla == "C":                               # Trono Sombrio: encosto alto, assento e quatro espinhos vermelhos
				_caixa(raiz, Vector3(3.0, 5.0, 0.6), Vector3(0, 2.5, 1.4), c2, 0.3)
				_caixa(raiz, Vector3(3.0, 0.5, 2.2), Vector3(0, 1.0, 0.4), c2, 0.3)
				for k in 4:
					_cone(raiz, 0.25, 1.6, Vector3((k - 1.5) * 0.9, 5.6, 1.4), c1, Vector3.ZERO, 3.0)
				AkumaVisual.nuvem(raiz, raio * 0.5, c1, 26, false, 1.4, 0.2)
			elif v:                                        # Decreto: círculo de vazio e seis espinhos de sangue em roda
				var roda := AkumaVisual.disco(raiz, raio * 0.6, c2, c1, 1.4, 3.0, 0.4)
				roda.position.y = 0.45
				giram.append(roda)
				for k in 6:
					var a := k * TAU / 6.0
					_cone(raiz, 0.7, 4.6, Vector3(cos(a), 0, sin(a)) * raio * 0.6 + Vector3(0, 2.3, 0), c1, Vector3.ZERO, 3.0)
				AkumaVisual.nuvem(raiz, raio * 0.8, c1, 50, false, 1.8, 0.3)
		"soru_soru":
			var n_r := 9 if v else 4                       # raios do céu até o chão, em coroa; o V cobre a área toda
			for k in n_r:
				var a := k * TAU / float(n_r) + 0.3
				var rr := raio * (0.65 if v else 0.45) * (0.7 + 0.3 * float(k % 2))
				_raio_zigzag(raiz, Vector3(cos(a) * rr, 0, sin(a) * rr), 7.0, c1, 4.5, 0.2)
			AkumaVisual.nuvem(raiz, raio * 0.7, c2, 44 if v else 24, false, 1.0, 0.2)


## PETRIFICAÇÃO da Mero (09/12/2026): o alvo atingido ganha uma película rosa-pedra (overlay, não troca o material dele) e um coração flutuando
## sobre a cabeça pelo tempo da lentidão; some sozinho. Reaplicar renova (não empilha). Só visual: o efeito de jogo é o `lento` do golpe.
static func petrificar(alvo: Node3D, segundos: float, c1: Color, c2: Color) -> void:
	if not is_instance_valid(alvo) or not alvo.is_inside_tree():
		return
	var fim_ms := Time.get_ticks_msec() + int(segundos * 1000.0)
	if alvo.has_meta("mero_petrificado"):
		alvo.set_meta("mero_petrificado", fim_ms)                # renova: o temporizador antigo confere o novo fim
		return
	alvo.set_meta("mero_petrificado", fim_ms)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(c2.r * 0.55 + 0.35, c2.g * 0.5 + 0.35, c2.b * 0.55 + 0.35, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	mat.emission_enabled = true
	mat.emission = c1
	mat.emission_energy_multiplier = 0.45
	# Pedra de BLOCO (folha do Codex: o corpo vira tijolos de pedra): textura vanilla em triplanar, modulada pela cor que vai de rosa a cinza
	var tex := load("res://assets/minecraft_local/block/stone_bricks.png") as Texture2D
	if tex != null:
		mat.albedo_texture = tex
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 1.6
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var tocados: Array[GeometryInstance3D] = []
	for m in alvo.find_children("*", "MeshInstance3D", true, false):
		var g := m as GeometryInstance3D
		if g != null and g.material_overlay == null:
			g.material_overlay = mat
			tocados.append(g)
	var altura := 2.1
	var coracao_no := coracao(alvo, 0.55, Vector3(0, altura, 0), c1, c2)
	# Blocos de pedra que brotam pelo corpo (folha do Codex: o corpo vira tijolos): cubos da textura vanilla em espiral, crescendo em 0,6 s; somem com o efeito
	var blocos: Array[Node3D] = []
	var pedra_mat := StandardMaterial3D.new()
	pedra_mat.albedo_color = Color(0.82, 0.82, 0.86)
	pedra_mat.roughness = 1.0
	if tex != null:
		pedra_mat.albedo_texture = tex
		pedra_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	for k in 14:
		var cubo := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var lado := 0.22 + 0.06 * float(k % 3)
		bm.size = Vector3.ONE * lado
		cubo.mesh = bm
		cubo.material_override = pedra_mat
		cubo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := float(k) * 2.4
		cubo.position = Vector3(cos(ang) * 0.42, 0.15 + float(k) * 0.12, sin(ang) * 0.42)
		cubo.rotation = Vector3(0.0, ang, 0.0)
		cubo.scale = Vector3.ONE * 0.01
		alvo.add_child(cubo)
		blocos.append(cubo)
		cubo.create_tween().tween_property(cubo, "scale", Vector3.ONE, 0.6).set_delay(float(k) * 0.035).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	var arv := alvo.get_tree()
	_esperar_petrificacao(arv, alvo, mat, tocados, coracao_no, blocos)


static func _esperar_petrificacao(arv: SceneTree, alvo: Node3D, mat: Material, tocados: Array[GeometryInstance3D], coracao_no: Node3D, blocos: Array[Node3D]) -> void:
	var inicio := Time.get_ticks_msec()
	var rosa: Color = (mat as StandardMaterial3D).albedo_color
	var pedra := Color(0.85, 0.85, 0.88, 0.97)
	while is_instance_valid(alvo) and Time.get_ticks_msec() < int(alvo.get_meta("mero_petrificado", 0)):
		if is_instance_valid(coracao_no):
			coracao_no.rotate_y(0.06)
		# progressiva (folha do Codex): rosa → pedra cinza nos primeiros 0,6 s, brilho de feitiço apagando
		var t := clampf(float(Time.get_ticks_msec() - inicio) / 600.0, 0.0, 1.0)
		(mat as StandardMaterial3D).albedo_color = rosa.lerp(pedra, t)
		(mat as StandardMaterial3D).emission_energy_multiplier = lerpf(0.45, 0.05, t)
		await arv.create_timer(0.1).timeout
	for g in tocados:
		if is_instance_valid(g) and g.material_overlay == mat:
			g.material_overlay = null
	var arvore_atual := arv.current_scene
	for k in blocos.size():                                   # QUEBRA (folha do Codex): os blocos se soltam, voam para fora e encolhem
		var b := blocos[k]
		if not is_instance_valid(b):
			continue
		if arvore_atual == null or not b.is_inside_tree():
			b.queue_free()
			continue
		var onde := b.global_position
		var fora := Vector3(onde.x - (alvo.global_position.x if is_instance_valid(alvo) else onde.x), 0.0, onde.z - (alvo.global_position.z if is_instance_valid(alvo) else onde.z))
		fora = fora.normalized() if fora.length_squared() > 0.0001 else Vector3(cos(float(k)), 0.0, sin(float(k)))
		b.reparent(arvore_atual, true)
		b.global_position = onde
		var tw := b.create_tween().set_parallel(true)
		tw.tween_property(b, "global_position", onde + fora * (1.2 + 0.1 * float(k % 4)) + Vector3(0, 0.5, 0), 0.45).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "scale", Vector3.ONE * 0.01, 0.5).set_delay(0.15)
		tw.chain().tween_callback(b.queue_free)
	if is_instance_valid(coracao_no):
		coracao_no.queue_free()
	if is_instance_valid(alvo):
		alvo.remove_meta("mero_petrificado")
