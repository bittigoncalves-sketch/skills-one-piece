extends RefCounted
## GOLPES DAS FERAS GIGANTES (23/12/2026, pedido do dono: animais gigantes de One Piece como chefes das ilhas secundárias). Só DADOS: quem executa é
## `combate_de_fera.gd`. Espécie nova = modelo na loja (com ficha `boss`) + uma entrada aqui + a área no mapa; `PopulacaoDeAnimais` lê esta tabela.
## Plano e fontes: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md. Tamanho, dano e golpes são adaptação nossa.
##
## Golpe: nome · forma "disco" | "cone" | "linha" | "anel" | "xis" | "meia_lua" (patada, aberta para trás) | "hexagono" (no alvo) | "discos" (três quedas
## ao mesmo tempo, `espaco` m entre elas) | "refugio" (a área toda fere, menos um disco de `abrigo` m perto do alvo) · nivel e simbolo (senão, pelo dano) · clipe e impacto (s, quadro do contato no clipe) · raio · interno (anel) · angulo (graus, abertura
## TOTAL) · comprimento/largura (linha) · frente (m do centro do corpo até o centro do disco) · no_alvo (disco no jogador) · de/ate (m até o alvo para escolher) ·
## aviso (s, mín. `AVISO_MINIMO`) · contatos (s depois do aviso) · dano (dos 100 de vida, SOMA dos contatos) · recarga · recupera (s parado depois) ·
## avanca (m que o corpo salta no fim do aviso) · prende (s) · empurra (m/s) · so_furia ·
## corre (s: depois do aviso ele percorre a faixa e fere quem a cabeça alcança, `toque` m à frente do centro; parede encerra) · protege (fração do dano que ele
## recebe do aviso ao último contato) · salta (s: no fim do aviso ele voa até o centro do disco, parando `pousa` m antes) · sobe (m/s para cima; só ≥ 12 arremessa o jogador, `KnockbackMinecraft.ARREMESSO_MINIMO`) · contatos a mais de 0,5 s um do outro (invulnerabilidade do jogador) · clipe_do_contato / clipe_depois (tocados ao fim do aviso / na recuperação).
## varre (linha sem corrida: o chão estoura ao longo dela).
## elos (investidas a mais, emendadas) + aviso_elo (s do aviso de cada uma delas): cada uma mira de novo e fere uma vez; parede encerra.
const AVISO_MINIMO := 0.6
const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")

const TABELA := {
	# Mangá, caps. 22 e 47: híbrido sem nome da ilha do Gaimon. Agarrões, mordidas e modo furioso: pedido do dono.
	"fera_urso_tigre": {
		"hitbox": Vector3(3.2, 5.0, 7.6),        # o corpo sem a cauda (a medida do arquivo, com cauda, daria 12 m de área de acerto)
		"intervalo": 1.1, "som": "entity.polar_bear.warning", "tom": 0.6,
		"furia": {"abaixo": 0.45, "clipe": "rugido", "golpe": "rugido", "aviso": 0.8, "recarga": 0.65, "passo": 1.25},
		"golpes": {
			"mordida": {"nome": "Mordida", "forma": "disco", "frente": 4.6, "raio": 2.8, "de": 0.0, "ate": 7.0, "clipe": "attack", "impacto": 14.0 / 24.0,
				"aviso": 0.7, "dano": 28.0, "recarga": 3.2, "recupera": 0.7, "empurra": 7.0},
			"patada": {"nome": "Patada Dupla", "forma": "cone", "raio": 7.0, "angulo": 110.0, "de": 0.0, "ate": 7.0, "clipe": "patada", "impacto": 16.0 / 24.0,
				"aviso": 0.75, "contatos": [0.0, 0.6], "dano": 28.0, "recarga": 4.5, "recupera": 0.7, "empurra": 5.0},
			"agarrao": {"nome": "Abraço Esmagador", "forma": "linha", "comprimento": 11.0, "largura": 3.4, "de": 5.0, "ate": 11.0, "clipe": "agarrao",
				"impacto": 25.0 / 24.0, "aviso": 1.0, "dano": 32.0, "recarga": 8.0, "recupera": 1.1, "avanca": 4.0, "prende": 1.0, "empurra": 2.0},
			"rugido": {"nome": "Rugido Furioso", "forma": "anel", "interno": 3.0, "raio": 10.0, "de": 0.0, "ate": 10.0, "clipe": "rugido", "impacto": 20.0 / 24.0,
				"aviso": 1.4, "dano": 25.0, "recarga": 14.0, "recupera": 1.0, "empurra": 13.0, "so_furia": true}}},
	# Só no anime (ilha do Gaimon), sem nome na obra. Presas, tromba e pisão em área: pedido do dono.
	"fera_tigre_elefante": {
		"hitbox": Vector3(4.0, 7.0, 7.4), "intervalo": 1.3, "som": "entity.ravager.roar", "tom": 0.6,
		"golpes": {
			"presas": {"nome": "Investida de Presas", "forma": "linha", "comprimento": 20.0, "largura": 5.0, "de": 8.0, "ate": 20.0, "clipe": "presas", "impacto": 26.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.2, "corre": 1.1, "toque": 4.0, "dano": 34.0, "recarga": 8.0, "recupera": 1.4, "clipe_depois": "atordoado", "empurra": 14.0},
			"tromba": {"nome": "Varrida de Tromba", "forma": "cone", "raio": 9.0, "angulo": 130.0, "de": 0.0, "ate": 9.0, "clipe": "tromba", "impacto": 17.0 / 24.0,
				"aviso": 0.9, "dano": 28.0, "recarga": 3.6, "recupera": 0.8, "empurra": 12.0},
			"pisao": {"nome": "Pisão Sísmico", "forma": "disco", "raio": 10.0, "de": 0.0, "ate": 9.0, "clipe": "pisao", "impacto": 25.0 / 24.0,
				"aviso": 1.4, "dano": 32.0, "recarga": 7.0, "recupera": 1.2, "empurra": 9.0}}},
	# Só no anime ("híbrido gigante de gado e tartaruga"). Chefe tanque com casco e investida: pedido do dono.
	"fera_tartaruga_vaca": {
		"hitbox": Vector3(5.3, 6.0, 7.8), "intervalo": 1.6, "som": "entity.cow.hurt", "tom": 0.45,
		"golpes": {
			"chifres": {"nome": "Investida de Chifres", "forma": "linha", "comprimento": 18.0, "largura": 5.6, "de": 7.0, "ate": 18.0, "clipe": "chifres", "impacto": 28.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.3, "corre": 1.2, "toque": 4.5, "dano": 32.0, "recarga": 7.0, "recupera": 2.2, "clipe_depois": "atordoado", "empurra": 13.0},
			"casco": {"nome": "Casco Giratório", "forma": "disco", "raio": 7.5, "de": 0.0, "ate": 9.0, "clipe": "casco", "impacto": 40.0 / 24.0, "clipe_do_contato": "giro",
				"aviso": 1.7, "contatos": [0.55, 1.2], "protege": 0.2, "dano": 30.0, "recarga": 9.0, "recupera": 1.4, "empurra": 9.0},
			"queda": {"nome": "Queda do Casco", "forma": "disco", "raio": 8.5, "de": 0.0, "ate": 9.0, "clipe": "queda", "impacto": 27.0 / 24.0,
				"aviso": 1.3, "dano": 34.0, "recarga": 6.0, "recupera": 1.5, "empurra": 8.0}}},
	# Lote 3 (24/12/2026), nas três ilhas secundárias que já existiam. Wano (Komachiyo): cão-leão que ataca mordendo. Papel: caçador, cai em cima de quem foge.
	"fera_komainu": {
		"hitbox": Vector3(3.0, 5.0, 6.2), "intervalo": 1.0, "som": "entity.polar_bear.warning", "tom": 0.8,
		"golpes": {
			"mordida": {"nome": "Mordida do Guardião", "forma": "disco", "frente": 4.2, "raio": 2.8, "de": 0.0, "ate": 6.5, "clipe": "attack", "impacto": 14.0 / 24.0,
				"aviso": 0.7, "dano": 28.0, "recarga": 3.0, "recupera": 0.7, "empurra": 7.0},
			"bote": {"nome": "Bote do Cão-leão", "forma": "disco", "no_alvo": true, "raio": 4.5, "de": 6.0, "ate": 17.0, "clipe": "bote", "impacto": 26.0 / 24.0,
				"aviso": 1.1, "salta": 0.3, "pousa": 1.0, "dano": 32.0, "recarga": 6.0, "recupera": 1.1, "empurra": 9.0},
			"juba": {"nome": "Chicote de Juba", "forma": "anel", "interno": 2.2, "raio": 7.5, "de": 0.0, "ate": 7.5, "clipe": "juba", "impacto": 22.0 / 24.0,
				"aviso": 1.0, "contatos": [0.0, 0.6], "dano": 28.0, "recarga": 7.0, "recupera": 0.9, "empurra": 9.0}}},
	# Jaya: na obra é um inseto comum; gigante é adaptação. Papel: lança e carapaça, joga o jogador para o alto.
	"fera_besouro_hercules": {
		"hitbox": Vector3(3.6, 4.4, 5.8), "intervalo": 1.4, "som": "entity.ravager.roar", "tom": 1.5,
		"golpes": {
			"arremesso": {"nome": "Arremesso de Chifre", "forma": "disco", "frente": 5.0, "raio": 2.6, "de": 0.0, "ate": 7.5, "clipe": "arremesso", "impacto": 18.0 / 24.0,
				"aviso": 0.9, "dano": 28.0, "recarga": 3.8, "recupera": 1.0, "empurra": 3.0, "sobe": 14.0},
			"chifre": {"nome": "Lança de Hércules", "forma": "linha", "comprimento": 18.0, "largura": 3.6, "de": 7.0, "ate": 18.0, "clipe": "chifre", "impacto": 28.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.2, "corre": 1.0, "toque": 5.0, "dano": 32.0, "recarga": 7.0, "recupera": 1.8, "clipe_depois": "atordoado", "empurra": 13.0},
			"carapaca": {"nome": "Carapaça e Vendaval", "forma": "disco", "raio": 7.0, "de": 0.0, "ate": 8.0, "clipe": "carapaca", "impacto": 40.0 / 24.0, "clipe_do_contato": "asas",
				"aviso": 1.7, "contatos": [0.15, 0.8], "protege": 0.2, "dano": 26.0, "recarga": 10.0, "recupera": 1.6, "empurra": 12.0}}},
	# Filme Strong World: leão inchado, de pernas curtas. Papel: bola que rola e desaba; lento ao se levantar.
	"fera_leao_gordo": {
		"hitbox": Vector3(4.2, 5.0, 4.8), "intervalo": 1.4, "som": "entity.ravager.roar", "tom": 0.9,
		"golpes": {
			"rugido": {"nome": "Rugido de Barriga Cheia", "forma": "cone", "raio": 9.0, "angulo": 80.0, "de": 0.0, "ate": 9.0, "clipe": "rugido", "impacto": 20.0 / 24.0,
				"aviso": 0.9, "dano": 26.0, "recarga": 4.0, "recupera": 0.9, "empurra": 11.0},
			"rolar": {"nome": "Bola de Leão", "forma": "linha", "comprimento": 20.0, "largura": 4.8, "de": 7.0, "ate": 20.0, "clipe": "rolar", "impacto": 28.0 / 24.0,
				"clipe_do_contato": "giro", "aviso": 1.2, "corre": 1.45, "toque": 3.2, "dano": 32.0, "recarga": 7.5, "recupera": 2.0, "clipe_depois": "atordoado", "empurra": 14.0},
			"barrigada": {"nome": "Barrigada", "forma": "disco", "no_alvo": true, "raio": 5.0, "de": 3.0, "ate": 13.0, "clipe": "barrigada", "impacto": 28.0 / 24.0,
				"aviso": 1.3, "salta": 0.4, "dano": 34.0, "recarga": 8.0, "recupera": 1.8, "empurra": 8.0}}},
	# Lote 4. Mangá cap. 8: prende o Luffy no bico e o leva até Orange Town. Papel: cruza a arena em rasante e volta sem fôlego. Nunca sai do alcance:
	# no rasante só o desenho sobe (0,5 m), o corpo e a área de acerto ficam no chão.
	"fera_passaro_gigante": {
		"hitbox": Vector3(3.0, 5.0, 5.4), "intervalo": 1.1, "som": "entity.phantom.death", "tom": 0.55,
		"golpes": {
			"bicada": {"nome": "Bico que Captura", "forma": "disco", "frente": 4.4, "raio": 2.7, "de": 0.0, "ate": 6.6, "clipe": "bicada", "impacto": 18.0 / 24.0,
				"aviso": 0.8, "dano": 28.0, "recarga": 3.2, "recupera": 0.9, "prende": 0.8, "empurra": 3.0},
			"vendaval": {"nome": "Vendaval de Asas", "forma": "cone", "raio": 11.0, "angulo": 90.0, "de": 0.0, "ate": 11.0, "clipe": "vendaval", "impacto": 28.0 / 24.0,
				"clipe_do_contato": "batidas", "aviso": 1.1, "contatos": [0.0, 0.6], "dano": 28.0, "recarga": 6.0, "recupera": 1.0, "empurra": 14.0},
			"rasante": {"nome": "Rasante", "forma": "linha", "comprimento": 20.0, "largura": 5.4, "de": 7.0, "ate": 20.0, "clipe": "decola", "impacto": 32.0 / 24.0,
				"clipe_do_contato": "rasante", "aviso": 1.2, "corre": 1.0, "toque": 3.6, "dano": 32.0, "recarga": 7.0, "recupera": 2.2, "clipe_depois": "ofegante", "empurra": 13.0}}},
	# Lote 5, o frio: os dois são de Drum (Grand Line); aqui é adaptação. White Walkie: pernas que se esticam. Papel: pisa longe e corre alto; colado nele, a boca.
	"fera_white_walkie": {
		"hitbox": Vector3(3.8, 5.5, 7.0), "intervalo": 1.5, "som": "entity.polar_bear.warning", "tom": 0.45,
		"furia": {"abaixo": 0.4, "clipe": "inverno", "golpe": "inverno", "aviso": 0.85, "recarga": 0.75, "passo": 1.2},
		"golpes": {
			"pisada": {"nome": "Pisada Esticada", "forma": "disco", "simbolo": Aviso.Simbolo.GARRAS, "frente": 6.0, "raio": 3.8, "de": 3.5, "ate": 10.0, "clipe": "pisada", "impacto": 29.0 / 24.0,
				"aviso": 1.2, "dano": 31.0, "recarga": 4.5, "recupera": 1.0, "empurra": 9.0},
			"garrada": {"nome": "Garrada", "forma": "meia_lua", "raio": 9.0, "de": 0.0, "ate": 9.0, "clipe": "garrada", "impacto": 18.0 / 24.0,
				"aviso": 0.9, "dano": 26.0, "recarga": 4.0, "recupera": 0.8, "empurra": 8.0},
			"tremor": {"nome": "Tremor", "forma": "anel", "interno": 4.0, "raio": 11.0, "de": 0.0, "ate": 11.0, "clipe": "tremor", "impacto": 27.0 / 24.0,
				"aviso": 1.4, "dano": 29.0, "recarga": 9.0, "recupera": 1.2, "empurra": 9.0},
			"rugido": {"nome": "Rugido de Drum", "forma": "cone", "raio": 14.0, "angulo": 70.0, "de": 4.0, "ate": 14.0, "clipe": "rugido", "impacto": 22.0 / 24.0,
				"aviso": 1.3, "dano": 30.0, "recarga": 9.0, "recupera": 1.0, "empurra": 15.0},
			"inverno": {"nome": "Fúria do Inverno", "forma": "disco", "raio": 12.0, "simbolo": Aviso.Simbolo.GARRAS, "de": 0.0, "ate": 12.0, "clipe": "inverno", "impacto": 38.0 / 24.0,
				"aviso": 2.0, "dano": 35.0, "recarga": 16.0, "recupera": 1.8, "empurra": 13.0, "so_furia": true},
			"mordida": {"nome": "Bocarra Gelada", "forma": "cone", "raio": 8.0, "angulo": 80.0, "de": 0.0, "ate": 8.0, "clipe": "mordida", "impacto": 18.0 / 24.0,
				"aviso": 0.9, "dano": 28.0, "recarga": 3.4, "recupera": 0.9, "empurra": 8.0},
			"disparada": {"nome": "Disparada de Pernas Longas", "forma": "linha", "comprimento": 24.0, "largura": 4.8, "de": 8.0, "ate": 24.0, "clipe": "ergue", "impacto": 30.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.3, "corre": 1.4, "toque": 5.0, "dano": 32.0, "recarga": 8.0, "recupera": 1.7, "empurra": 13.0}}},
	# Coelho enorme e feroz; provoca avalanche. Papel: agressivo e saltador, piora ferido.
	"fera_lapahn": {
		"hitbox": Vector3(2.6, 4.6, 2.4), "intervalo": 1.0, "som": "entity.polar_bear.warning", "tom": 0.9,
		"furia": {"abaixo": 0.4, "clipe": "rugido", "golpe": "rugido", "aviso": 0.8, "recarga": 0.65, "passo": 1.25},
		"golpes": {
			"garras": {"nome": "Garras em Cruz", "forma": "cone", "raio": 6.0, "angulo": 110.0, "de": 0.0, "ate": 6.0, "clipe": "garras", "impacto": 14.0 / 24.0,
				"aviso": 0.75, "contatos": [0.0, 0.6], "dano": 28.0, "recarga": 3.2, "recupera": 0.7, "empurra": 5.0},
			"esmaga": {"nome": "Salto Esmagador", "forma": "disco", "simbolo": Aviso.Simbolo.FLOCO, "no_alvo": true, "raio": 4.6, "de": 5.0, "ate": 18.0, "clipe": "esmaga", "impacto": 34.0 / 24.0,
				"aviso": 1.2, "salta": 0.42, "dano": 32.0, "recarga": 5.5, "recupera": 1.1, "empurra": 9.0},
			"avalanche": {"nome": "Avalanche", "forma": "linha", "comprimento": 20.0, "largura": 8.0, "varre": true, "de": 4.0, "ate": 20.0, "clipe": "avalanche", "impacto": 39.0 / 24.0,
				"aviso": 1.6, "dano": 34.0, "recarga": 10.0, "recupera": 1.4, "empurra": 12.0},
			"bombardeio": {"nome": "Bombardeio de Gelo", "forma": "discos", "simbolo": Aviso.Simbolo.BLOCO, "no_alvo": true, "raio": 3.4, "espaco": 8.0, "de": 4.0, "ate": 20.0,
				"clipe": "chama", "impacto": 30.0 / 24.0, "aviso": 1.5, "dano": 32.0, "recarga": 9.0, "recupera": 1.0, "empurra": 6.0},
			"prisao": {"nome": "Prisão de Gelo", "forma": "hexagono", "no_alvo": true, "simbolo": Aviso.Simbolo.GRADE, "raio": 3.8, "de": 4.0, "ate": 18.0,
				"clipe": "crava", "impacto": 22.0 / 24.0, "aviso": 1.3, "prende": 1.2, "dano": 25.0, "recarga": 14.0, "recupera": 1.0, "empurra": 0.0},
			"nevasca": {"nome": "Nevasca", "forma": "refugio", "raio": 15.0, "abrigo": 3.2, "de": 0.0, "ate": 15.0, "clipe": "nevasca", "impacto": 48.0 / 24.0,
				"aviso": 2.8, "dano": 35.0, "recarga": 22.0, "recupera": 1.6, "empurra": 10.0, "so_furia": true},
			"rugido": {"nome": "Rugido de Drum", "forma": "anel", "interno": 2.5, "raio": 9.0, "de": 0.0, "ate": 9.0, "clipe": "rugido", "impacto": 19.0 / 24.0,
				"aviso": 1.4, "dano": 25.0, "recarga": 14.0, "recupera": 1.0, "empurra": 12.0, "so_furia": true}}},
	# Little Garden (anime, ep. 70). Papel: touro do cânion; investe até três vezes e fica tonto se bate na parede.
	"fera_triceratops": {
		"hitbox": Vector3(3.6, 6.0, 7.4), "intervalo": 1.4, "som": "entity.ravager.roar", "tom": 0.7,
		"golpes": {
			"investida": {"nome": "Investida Tripla", "forma": "linha", "comprimento": 22.0, "largura": 5.0, "de": 8.0, "ate": 22.0, "clipe": "investida", "impacto": 30.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.2, "corre": 1.15, "toque": 4.8, "elos": 2, "aviso_elo": 0.8, "dano": 30.0, "recarga": 9.0, "recupera": 2.4,
				"clipe_depois": "atordoado", "empurra": 13.0},
			"chifrada": {"nome": "Chifrada Cruzada", "forma": "cone", "raio": 8.5, "angulo": 110.0, "de": 0.0, "ate": 8.5, "clipe": "chifrada", "impacto": 18.0 / 24.0,
				"aviso": 0.9, "dano": 29.0, "recarga": 3.6, "recupera": 0.8, "empurra": 11.0},
			"pisao": {"nome": "Pisão do Cânion", "forma": "disco", "raio": 9.0, "de": 0.0, "ate": 9.0, "clipe": "pisao", "impacto": 29.0 / 24.0,
				"aviso": 1.4, "dano": 33.0, "recarga": 7.0, "recupera": 1.2, "empurra": 9.0}}},
	# Lote 7. Dragão milenar: East Blue só no ANIME; ancião que mal voa. Papel: longe, mergulha e sopra vento; depois do mergulho fica ofegante (a janela).
	"fera_dragao_milenar": {
		"hitbox": Vector3(3.6, 7.2, 7.0), "intervalo": 1.4, "som": "entity.ravager.roar", "tom": 0.5,
		"golpes": {
			"cauda": {"nome": "Varrida Milenar", "forma": "cone", "raio": 10.0, "angulo": 160.0, "de": 0.0, "ate": 9.0, "clipe": "cauda", "impacto": 26.0 / 24.0,
				"aviso": 1.0, "dano": 31.0, "recarga": 4.0, "recupera": 1.0, "empurra": 12.0},
			"mergulho": {"nome": "Mergulho do Ancião", "forma": "disco", "no_alvo": true, "raio": 6.0, "de": 7.0, "ate": 24.0, "clipe": "mergulho", "impacto": 39.0 / 24.0,
				"aviso": 1.6, "salta": 0.75, "dano": 35.0, "recarga": 9.0, "recupera": 2.6, "clipe_depois": "ofegante", "empurra": 10.0},
			"rajada": {"nome": "Rajada de Asas", "forma": "linha", "comprimento": 18.0, "largura": 8.0, "de": 4.0, "ate": 18.0, "clipe": "rajada", "impacto": 28.0 / 24.0,
				"aviso": 1.15, "dano": 28.0, "recarga": 6.5, "recupera": 1.1, "empurra": 17.0},
			"rugido": {"nome": "Rugido Ancestral", "forma": "anel", "interno": 4.5, "raio": 13.0, "de": 0.0, "ate": 13.0, "clipe": "rugido", "impacto": 31.0 / 24.0,
				"aviso": 1.4, "dano": 26.0, "recarga": 14.0, "recupera": 1.2, "prende": 0.8, "empurra": 3.0, "so_furia": true}}},
	# Little Garden (Grand Line), adaptação. Papel: caçador; de perto a boca segura, nas costas o rabo pega, de longe ele corre.
	"fera_tiranossauro": {
		"hitbox": Vector3(3.2, 7.2, 7.4), "intervalo": 1.1, "som": "entity.ravager.roar", "tom": 0.38,
		"golpes": {
			"mordida": {"nome": "Mandíbula Primitiva", "forma": "cone", "raio": 8.5, "angulo": 80.0, "de": 0.0, "ate": 8.5, "clipe": "mordida", "impacto": 20.0 / 24.0,
				"aviso": 0.85, "prende": 0.9, "dano": 31.0, "recarga": 3.4, "recupera": 0.9, "empurra": 4.0},
			"giro": {"nome": "Giro de Cauda", "forma": "disco", "raio": 9.0, "de": 0.0, "ate": 9.0, "clipe": "giro", "impacto": 27.0 / 24.0,
				"aviso": 1.15, "dano": 30.0, "recarga": 7.0, "recupera": 1.4, "empurra": 14.0},
			"investida": {"nome": "Caçada", "forma": "linha", "comprimento": 24.0, "largura": 5.6, "de": 8.0, "ate": 24.0, "clipe": "investida", "impacto": 30.0 / 24.0,
				"clipe_do_contato": "run", "aviso": 1.3, "corre": 1.15, "toque": 4.8, "dano": 34.0, "recarga": 8.0, "recupera": 2.2, "clipe_depois": "ofegante", "empurra": 14.0},
			"rugido": {"nome": "Rugido do Rei", "forma": "anel", "interno": 3.5, "raio": 12.0, "de": 0.0, "ate": 12.0, "clipe": "rugido", "impacto": 29.0 / 24.0,
				"aviso": 1.4, "dano": 26.0, "recarga": 13.0, "recupera": 1.1, "prende": 0.8, "empurra": 3.0, "so_furia": true}}},
	# Selva de Jaya. Papel: carrasco ágil; pune quem fica parado na frente e segura quem chega perto. O X tem quatro vãos seguros.
	"fera_louva_a_deus": {
		"hitbox": Vector3(2.2, 5.6, 5.0), "intervalo": 0.9, "som": "entity.spider.ambient", "tom": 0.55,
		"golpes": {
			"foices": {"nome": "Foice Dupla", "forma": "cone", "raio": 6.5, "angulo": 100.0, "de": 0.0, "ate": 6.5, "clipe": "foices", "impacto": 14.0 / 24.0,
				"aviso": 0.75, "contatos": [0.0, 0.6], "dano": 28.0, "recarga": 3.0, "recupera": 0.7, "empurra": 4.0},
			"bote": {"nome": "Bote da Folha", "forma": "linha", "comprimento": 9.0, "largura": 3.4, "de": 3.0, "ate": 9.0, "clipe": "bote", "impacto": 21.0 / 24.0,
				"aviso": 0.9, "avanca": 3.5, "prende": 1.1, "dano": 26.0, "recarga": 6.0, "recupera": 1.2, "empurra": 2.0},
			"corte_x": {"nome": "Corte em X", "forma": "xis", "comprimento": 17.0, "largura": 3.4, "frente": 6.5, "de": 0.0, "ate": 13.0, "clipe": "corte_x", "impacto": 32.0 / 24.0,
				"aviso": 1.3, "dano": 33.0, "recarga": 8.0, "recupera": 1.3, "empurra": 10.0}}},
	# Deserto de Alabasta. Papel: emboscada; cava, passa por baixo da areia e irrompe no jogador. Fora da areia é lento.
	"fera_escorpiao": {
		"hitbox": Vector3(3.8, 5.9, 6.6), "intervalo": 1.2, "som": "entity.spider.ambient", "tom": 0.4,
		"golpes": {
			"pincas": {"nome": "Pinças Cruzadas", "forma": "cone", "raio": 8.0, "angulo": 120.0, "de": 0.0, "ate": 8.0, "clipe": "pincas", "impacto": 14.0 / 24.0,
				"aviso": 0.8, "contatos": [0.0, 0.6], "dano": 29.0, "recarga": 3.4, "recupera": 0.8, "empurra": 5.0},
			"ferroada": {"nome": "Ferrão do Deserto", "forma": "disco", "no_alvo": true, "raio": 3.0, "de": 3.0, "ate": 11.0, "clipe": "ferroada", "impacto": 25.0 / 24.0,
				"aviso": 1.0, "salta": 0.25, "pousa": 4.4, "prende": 1.2, "dano": 30.0, "recarga": 6.0, "recupera": 1.2, "empurra": 2.0},
			"emerge": {"nome": "Emboscada da Areia", "forma": "disco", "no_alvo": true, "raio": 5.5, "de": 7.0, "ate": 24.0, "clipe": "emerge", "impacto": 40.0 / 24.0,
				"aviso": 1.7, "salta": 0.7, "cava": true, "protege": 0.2, "sobe": 13.0, "dano": 34.0, "recarga": 9.0, "recupera": 1.8, "empurra": 6.0}}},
}


static func tem(especie: String) -> bool:
	return TABELA.has(especie)


## Duração do aviso já com a fúria: nunca abaixo do mínimo.
## Cor e símbolo da área: pelo dano, roxo se prende; "nivel" e "simbolo" na tabela mandam mais.
static func estilo_de(especie: String, golpe: String) -> int:
	var g: Dictionary = TABELA[especie].golpes[golpe]
	return Aviso.estilo_de(int(g.get("nivel", Aviso.nivel_do_dano(float(g.dano), g.has("prende")))),
		int(g.get("simbolo", Aviso.Simbolo.ALVO if g.get("no_alvo", false) else Aviso.Simbolo.NENHUM)))


static func aviso_de(especie: String, golpe: String, furioso: bool) -> float:
	var t: Dictionary = TABELA[especie]
	var s := float(t.golpes[golpe].aviso)
	return maxf(s * (float(t.furia.aviso) if furioso and t.has("furia") else 1.0), AVISO_MINIMO)
