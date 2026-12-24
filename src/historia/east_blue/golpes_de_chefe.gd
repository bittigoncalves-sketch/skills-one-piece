extends RefCounted
## GOLPES PRÓPRIOS DOS CHEFES (22/12/2026, pedido do dono: "skills dos inimigos bosses mais fiéis ao anime"). Só DADOS e a chave de cada
## chefe; quem executa é `ExecutorDeGolpesDeChefe`. O combo básico (soco, soco, chute) do `CerebroMinePiece` continua valendo entre um golpe
## e outro. Cânone e adaptações: docs/CHEFES_GOLPES.md.
##
## Campos: nome (exibido) · forma "disco" | "cone" | "linha" | "anel" · onde "alvo" | "si" (centro do disco/anel) · raio · interno (anel) ·
## angulo (graus, abertura TOTAL do cone) · comprimento/largura (linha) · de/ate (m entre chefe e alvo para escolher) · aviso (s, mín. 0,6) ·
## contatos (s depois do aviso; ≥ 0,55 s entre eles: o jogador ignora golpes mais juntos) · dano (vida do jogador, base 100, SOMA dos
## contatos quando quem usa é chefe; sem a marca de chefe vira 8–12) · recarga · prep/clipe (animações do modelo) · fx/cor (efeito voxel) ·
## voo (s que o projétil leva, chega no contato) · investe (o corpo percorre a linha) · atras (surge nas costas do alvo) · vai (salta até o centro) · prende (s que o
## jogador atingido fica sem agir; depois `IMUNE_A_PRENDER` s sem prender de novo).

const EXECUTOR := "res://src/historia/east_blue/executor_de_golpes_de_chefe.gd"     # `load`: o executor lê esta tabela (sem ciclo)

const ACO := Color("#dfe8f0")
const FOGO := Color("#ff7a1a")
const PERIGO := Color("#ffd24a")
const AGUA := Color("#4fb4ff")
const FUMACA := Color("#e8ecef")
const AREIA := Color("#d9b56b")
const POEIRA := Color("#8a7355")
const GAS := Color("#9a4fd0")
const CERA := Color("#f2efe4")
const PEROLA := Color("#f7f2ff")
const NEGRO := Color("#2a2a30")
const ROSA := Color("#ff6fa8")
const GELO := Color("#bfeaff")
const RAIO := Color("#ffe45a")
const FOLHA := Color("#4f9a3c")

const TABELA := {
	# ------------------------------------------------------------ Vila Inicial e Alvida
	"higuma": [
		{"nome": "Sabre do Bandido", "forma": "cone", "raio": 3.4, "angulo": 110.0, "ate": 3.6, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Tiro de Pistola", "forma": "linha", "comprimento": 14.0, "largura": 1.0, "de": 4.0, "ate": 14.0, "aviso": 0.9, "dano": 25.0,
			"recarga": 6.0, "prep": "right_arm_front", "clipe": "right_arm_front", "fx": "bala", "cor": PERIGO, "voo": 0.15},
	],
	"alvida": [
		{"nome": "Maça de Ferro", "forma": "disco", "onde": "alvo", "raio": 2.2, "ate": 4.0, "aviso": 0.9, "dano": 32.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "impacto", "cor": POEIRA},
		{"nome": "Giro da Maça", "forma": "disco", "onde": "si", "raio": 3.4, "ate": 3.4, "aviso": 0.8, "dano": 27.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "sword_rotate", "fx": "giro", "cor": NEGRO},
	],
	"alvida_bela": [
		{"nome": "Sube Sube: Deslize", "forma": "linha", "comprimento": 9.0, "largura": 2.2, "de": 2.5, "ate": 9.0, "aviso": 0.8, "dano": 27.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "backstep", "clipe": "kick_flying", "fx": "rastro", "cor": ROSA, "investe": true},
		{"nome": "Sube Sube: Maça", "forma": "disco", "onde": "alvo", "raio": 2.3, "ate": 4.0, "aviso": 0.9, "dano": 31.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "impacto", "cor": ROSA},
	],
	# ------------------------------------------------------------ Shells Town
	"helmeppo": [
		{"nome": "Pistola do Filhinho", "forma": "linha", "comprimento": 13.0, "largura": 1.0, "de": 3.0, "ate": 13.0, "aviso": 1.0, "dano": 25.0,
			"recarga": 4.0, "prep": "right_arm_front", "clipe": "right_arm_front", "fx": "bala", "cor": PERIGO, "voo": 0.15},
		{"nome": "Coronhada de Pânico", "forma": "cone", "raio": 2.6, "angulo": 90.0, "ate": 2.8, "aviso": 0.7, "dano": 25.0, "recarga": 3.0,
			"prep": "right_arm_up", "clipe": "punch_overhead", "fx": "impacto", "cor": POEIRA},
	],
	"morgan": [
		{"nome": "Mão de Machado: Ceifa", "forma": "cone", "raio": 4.4, "angulo": 150.0, "ate": 4.4, "aviso": 1.0, "dano": 32.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Machado Rachador", "forma": "linha", "comprimento": 8.0, "largura": 1.8, "ate": 8.0, "aviso": 1.1, "dano": 35.0, "recarga": 8.0,
			"prep": "both_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": POEIRA},
		{"nome": "Execução do Capitão", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 3.0, "ate": 9.0, "aviso": 1.0, "dano": 33.0,
			"recarga": 10.0, "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": ACO, "vai": true},
	],
	# ------------------------------------------------------------ Orange Town
	"mohji": [
		{"nome": "Ordem: Bote do Leão", "forma": "disco", "onde": "alvo", "raio": 2.4, "de": 2.0, "ate": 10.0, "aviso": 1.0, "dano": 27.0,
			"recarga": 7.0, "prep": "right_arm_front", "clipe": "right_arm_front", "fx": "patada", "cor": Color("#c98a2e")},
		{"nome": "Chicote do Domador", "forma": "cone", "raio": 3.6, "angulo": 60.0, "ate": 3.6, "aviso": 0.7, "dano": 25.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": POEIRA},
	],
	"richie": [
		{"nome": "Patada", "forma": "cone", "raio": 3.0, "angulo": 110.0, "ate": 3.2, "aviso": 0.7, "dano": 26.0, "recarga": 3.0,
			"prep": "guard", "clipe": "punch_right", "fx": "patada", "cor": Color("#c98a2e")},
		{"nome": "Mordida", "forma": "disco", "onde": "alvo", "raio": 1.6, "ate": 3.0, "aviso": 0.7, "dano": 30.0, "recarga": 5.0,
			"prep": "guard", "clipe": "headbutt_1", "fx": "mordida", "cor": CERA},
		{"nome": "Bote", "forma": "linha", "comprimento": 8.0, "largura": 2.2, "de": 3.0, "ate": 8.0, "aviso": 0.8, "dano": 30.0, "recarga": 6.0,
			"contatos": [0.3], "prep": "backstep", "clipe": "kick_flying", "fx": "rastro", "cor": Color("#c98a2e"), "investe": true},
	],
	"cabaji": [
		{"nome": "Monociclo: Investida", "forma": "linha", "comprimento": 10.0, "largura": 1.6, "de": 3.0, "ate": 10.0, "aviso": 0.8, "dano": 28.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Sōtennenshoku Carnival", "forma": "disco", "onde": "si", "raio": 3.0, "ate": 3.0, "aviso": 0.7, "dano": 30.0, "recarga": 6.0,
			"contatos": [0.0, 0.6], "prep": "right_arm_up", "clipe": "sword_rotate", "fx": "giro", "cor": ACO},
		{"nome": "Kaji Oyaji", "forma": "cone", "raio": 5.0, "angulo": 50.0, "de": 1.5, "ate": 5.0, "aviso": 0.9, "dano": 29.0, "recarga": 8.0,
			"prep": "breath1", "clipe": "breath2", "fx": "fogo", "cor": FOGO},
		{"nome": "Kamikaze Hyakkoma Gekijō", "forma": "disco", "onde": "alvo", "raio": 2.2, "de": 3.0, "ate": 12.0, "aviso": 0.9, "dano": 26.0,
			"recarga": 9.0, "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "laminas", "cor": ACO, "voo": 0.35},
	],
	"buggy": [
		{"nome": "Bara Bara Hō", "forma": "linha", "comprimento": 12.0, "largura": 1.3, "de": 2.5, "ate": 12.0, "aviso": 0.8, "dano": 28.0,
			"recarga": 4.0, "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "mao", "cor": Color("#f0c8a0"), "voo": 0.35},
		{"nome": "Bara Bara Festival", "forma": "disco", "onde": "si", "raio": 4.2, "ate": 4.2, "aviso": 1.0, "dano": 32.0, "recarga": 11.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "sword_rotate", "fx": "pecas", "cor": Color("#d8332a")},
		{"nome": "Buggy Ball", "forma": "disco", "onde": "alvo", "raio": 4.5, "de": 4.0, "ate": 18.0, "aviso": 1.3, "dano": 35.0, "recarga": 12.0,
			"prep": "energy_charge", "clipe": "both_arm_front", "fx": "bomba", "cor": Color("#d8332a"), "voo": 0.6},
		{"nome": "Bara Bara Kick", "forma": "linha", "comprimento": 5.5, "largura": 1.4, "ate": 5.5, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "backstep", "clipe": "right_leg_front", "fx": "rastro", "cor": Color("#d8332a")},
	],
	# ------------------------------------------------------------ Vila Syrup
	"sham": [
		{"nome": "Neko-Yanagi Daikōshin", "forma": "cone", "raio": 3.0, "angulo": 100.0, "ate": 3.0, "aviso": 0.6, "dano": 27.0, "recarga": 3.5,
			"contatos": [0.0, 0.55], "prep": "right_arm_up", "clipe": "sword_to_left", "fx": "garras", "cor": ACO},
		{"nome": "Salto do Gato Ladrão", "forma": "disco", "onde": "alvo", "raio": 1.9, "de": 2.5, "ate": 9.0, "aviso": 0.8, "dano": 29.0,
			"recarga": 7.0, "prep": "backstep", "clipe": "kick_flying", "fx": "garras", "cor": NEGRO, "vai": true},
	],
	"buchi": [
		{"nome": "Cat the Funjatta", "forma": "disco", "onde": "alvo", "raio": 3.0, "de": 2.0, "ate": 9.0, "aviso": 1.1, "dano": 34.0,
			"recarga": 7.0, "prep": "both_arm_up", "clipe": "kick_flying", "fx": "racha", "cor": POEIRA, "vai": true},
		{"nome": "Garras Nyaban", "forma": "cone", "raio": 3.0, "angulo": 100.0, "ate": 3.0, "aviso": 0.7, "dano": 26.0, "recarga": 3.5,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "garras", "cor": ACO},
	],
	"jango": [
		{"nome": "Chakram", "forma": "linha", "comprimento": 12.0, "largura": 1.2, "de": 2.5, "ate": 12.0, "aviso": 0.8, "dano": 27.0, "recarga": 3.5,
			"prep": "right_arm_up", "clipe": "right_arm_front", "fx": "chakram", "cor": ACO, "voo": 0.35},
		{"nome": "Um, Dois, Jango!", "forma": "cone", "raio": 6.0, "angulo": 70.0, "ate": 6.0, "prende": 1.2, "aviso": 1.5, "dano": 25.0, "recarga": 12.0,
			"prep": "right_arm_front", "clipe": "right_arm_front", "fx": "hipnose", "cor": GAS},
	],
	"kuro": [
		{"nome": "Neko no Te: Garras Cruzadas", "forma": "cone", "raio": 3.8, "angulo": 120.0, "ate": 3.8, "aviso": 0.7, "dano": 29.0, "recarga": 3.5,
			"contatos": [0.0, 0.55], "prep": "both_arm_up", "clipe": "sword_to_right", "fx": "garras", "cor": ACO},
		{"nome": "Nukiashi", "forma": "disco", "onde": "alvo", "raio": 1.9, "de": 3.0, "ate": 16.0, "aviso": 0.8, "dano": 31.0,
			"recarga": 7.0, "prep": "right_arm_up", "clipe": "sword_to_left", "fx": "garras", "cor": NEGRO, "atras": true},
		{"nome": "Shakushi", "forma": "disco", "onde": "si", "raio": 7.0, "ate": 8.0, "aviso": 1.4, "dano": 35.0, "recarga": 15.0,
			"contatos": [0.0, 0.6, 1.2], "prep": "backstep", "clipe": "sword_rotate", "fx": "shakushi", "cor": ACO, "zigzag": true},
	],
	# ------------------------------------------------------------ Baratie
	"gin": [
		{"nome": "Tonfas de Ferro", "forma": "cone", "raio": 3.2, "angulo": 110.0, "ate": 3.2, "aviso": 0.7, "dano": 30.0, "recarga": 4.0,
			"contatos": [0.0, 0.55], "prep": "both_arm_up", "clipe": "sword_to_left", "fx": "giro", "cor": NEGRO},
		{"nome": "Golpe do Homem-Demônio", "forma": "linha", "comprimento": 7.0, "largura": 1.8, "de": 2.0, "ate": 7.0, "aviso": 0.9, "dano": 33.0,
			"recarga": 7.0, "contatos": [0.3], "prep": "backstep", "clipe": "speed_attack_punch", "fx": "rastro", "cor": NEGRO, "investe": true},
	],
	"krieg": [
		{"nome": "Balas da Armadura", "forma": "cone", "raio": 10.0, "angulo": 40.0, "de": 3.0, "ate": 10.0, "aviso": 1.0, "dano": 29.0,
			"recarga": 6.0, "prep": "both_arm_front", "clipe": "both_arm_front", "fx": "balas", "cor": PERIGO, "voo": 0.25},
		{"nome": "Manto de Espinhos", "forma": "disco", "onde": "si", "raio": 3.2, "ate": 3.2, "aviso": 0.8, "dano": 28.0, "recarga": 7.0,
			"prep": "both_arm_up", "clipe": "kick_rotate2", "fx": "espinhos", "cor": ACO},
		{"nome": "Gás Venenoso MH5", "forma": "disco", "onde": "alvo", "raio": 4.0, "de": 3.0, "ate": 16.0, "aviso": 1.4, "dano": 33.0,
			"recarga": 16.0, "contatos": [0.0, 0.7, 1.4], "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "gas", "cor": GAS, "voo": 0.6},
		{"nome": "Daisensō", "forma": "disco", "onde": "alvo", "raio": 3.0, "ate": 6.5, "aviso": 1.2, "dano": 35.0, "recarga": 10.0,
			"prep": "both_arm_up", "clipe": "sword_overhead", "fx": "explosao", "cor": FOGO},
	],
	"pearl": [
		{"nome": "Pearl Present", "forma": "linha", "comprimento": 6.0, "largura": 2.4, "de": 1.5, "ate": 6.0, "aviso": 0.9, "dano": 29.0,
			"recarga": 5.0, "contatos": [0.3], "prep": "backstep", "clipe": "punch_right", "fx": "rastro", "cor": PEROLA, "investe": true},
		{"nome": "Fire Pearl Daitokuten", "forma": "anel", "onde": "si", "interno": 1.8, "raio": 6.0, "ate": 6.0, "aviso": 1.2, "dano": 32.0,
			"recarga": 10.0, "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "fogo", "cor": FOGO},
	],
	# ------------------------------------------------------------ Arlong Park
	"hatchan": [
		{"nome": "Takoashi Kiken", "forma": "linha", "comprimento": 7.0, "largura": 2.6, "de": 1.5, "ate": 7.0, "aviso": 0.9, "dano": 33.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "both_arm_up", "clipe": "sword_rotate", "fx": "corte", "cor": ACO, "investe": true},
		{"nome": "Rokuto no Waltz", "forma": "disco", "onde": "si", "raio": 3.6, "ate": 3.6, "aviso": 0.8, "dano": 29.0, "recarga": 8.0,
			"prep": "both_arm_up", "clipe": "sword_rotate", "fx": "giro", "cor": ACO},
	],
	"chu": [
		{"nome": "Mizudeppō", "forma": "linha", "comprimento": 14.0, "largura": 1.1, "de": 3.0, "ate": 14.0, "aviso": 0.8, "dano": 27.0,
			"recarga": 3.5, "prep": "breath1", "clipe": "breath2", "fx": "agua", "cor": AGUA, "voo": 0.2},
		{"nome": "Hyappatsu Mizudeppō", "forma": "cone", "raio": 9.0, "angulo": 45.0, "de": 2.0, "ate": 9.0, "aviso": 1.1, "dano": 33.0, "recarga": 9.0,
			"contatos": [0.0, 0.55], "prep": "breath1", "clipe": "breath2", "fx": "agua", "cor": AGUA, "voo": 0.25},
	],
	"kuroobi": [
		{"nome": "Hyakumaigawara Seiken", "forma": "linha", "comprimento": 5.0, "largura": 1.8, "ate": 5.0, "aviso": 1.0, "dano": 35.0, "recarga": 7.0,
			"prep": "backstep", "clipe": "speed_attack_punch", "fx": "onda", "cor": AGUA},
		{"nome": "Jōdan Bakushō", "forma": "cone", "raio": 3.2, "angulo": 70.0, "ate": 3.2, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "backstep", "clipe": "right_arm_front", "fx": "onda", "cor": AGUA},
	],
	"arlong": [
		{"nome": "Shark on Darts", "forma": "linha", "comprimento": 12.0, "largura": 2.0, "de": 3.5, "ate": 12.0, "aviso": 1.1, "dano": 34.0,
			"recarga": 8.0, "contatos": [0.35], "prep": "backstep", "clipe": "headbutt_1", "fx": "torpedo", "cor": AGUA, "investe": true},
		{"nome": "Kiribachi", "forma": "cone", "raio": 4.6, "angulo": 140.0, "ate": 4.6, "aviso": 1.0, "dano": 35.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": PERIGO},
		{"nome": "Tooth Gum", "forma": "disco", "onde": "alvo", "raio": 1.7, "ate": 3.0, "aviso": 0.7, "dano": 30.0, "recarga": 4.0,
			"prep": "both_arm_front", "clipe": "clap", "fx": "mordida", "cor": CERA},
		{"nome": "Shark on Tooth", "forma": "linha", "comprimento": 7.0, "largura": 1.6, "de": 2.0, "ate": 7.0, "aviso": 0.9, "dano": 29.0,
			"recarga": 7.0, "contatos": [0.3], "prep": "backstep", "clipe": "headbutt_1", "fx": "mordida", "cor": CERA, "investe": true},
	],
	# ------------------------------------------------------------ Loguetown
	"smoker": [
		{"nome": "White Blow", "forma": "linha", "comprimento": 10.0, "largura": 1.6, "de": 2.5, "ate": 10.0, "aviso": 0.8, "dano": 29.0,
			"recarga": 4.0, "prep": "backstep", "clipe": "right_arm_front", "fx": "fumaca", "cor": FUMACA, "voo": 0.3},
		{"nome": "White Out", "forma": "disco", "onde": "alvo", "raio": 3.5, "de": 2.0, "ate": 14.0, "aviso": 1.1, "dano": 30.0, "recarga": 10.0,
			"prep": "both_arm_front", "clipe": "both_arm_front", "fx": "fumaca", "cor": FUMACA},
		{"nome": "Jutte de Kairōseki", "forma": "cone", "raio": 3.4, "angulo": 90.0, "ate": 3.4, "aviso": 0.7, "dano": 32.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "corte", "cor": NEGRO},
	],
	# ------------------------------------------------------------ Grand Line
	"mr_9": [
		{"nome": "Tacos de Metal", "forma": "cone", "raio": 3.0, "angulo": 100.0, "ate": 3.0, "aviso": 0.7, "dano": 27.0, "recarga": 4.0,
			"contatos": [0.0, 0.55], "prep": "both_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Nekketsu Nine Konjō Bat", "forma": "disco", "onde": "alvo", "raio": 2.4, "de": 2.5, "ate": 9.0, "aviso": 0.9, "dano": 30.0, "recarga": 7.0,
			"prep": "backstep", "clipe": "sword_overhead", "fx": "impacto", "cor": ACO, "vai": true},
	],
	"mr_5": [
		{"nome": "Nose Fancy Cannon", "forma": "disco", "onde": "alvo", "raio": 3.0, "de": 3.0, "ate": 14.0, "aviso": 1.0, "dano": 31.0,
			"recarga": 5.0, "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "bomba", "cor": Color("#8fbf4a"), "voo": 0.45},
		{"nome": "Kick Bomb", "forma": "cone", "raio": 3.4, "angulo": 100.0, "ate": 3.4, "aviso": 0.8, "dano": 33.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "right_leg_front", "fx": "explosao", "cor": FOGO},
		{"nome": "Breeze Breath Bomb", "forma": "linha", "comprimento": 12.0, "largura": 1.4, "de": 3.0, "ate": 12.0, "aviso": 0.9, "dano": 27.0,
			"recarga": 7.0, "prep": "right_arm_front", "clipe": "right_arm_front", "fx": "explosao", "cor": PERIGO, "voo": 0.2},
	],
	"dorry": [
		{"nome": "Espada do Gigante", "forma": "cone", "raio": 11.0, "angulo": 110.0, "ate": 11.0, "aviso": 1.4, "dano": 34.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Hakoku", "forma": "linha", "comprimento": 26.0, "largura": 4.0, "de": 6.0, "ate": 26.0, "aviso": 1.5, "dano": 35.0, "recarga": 14.0,
			"prep": "energy_charge", "clipe": "hakoku_right1", "fx": "onda", "cor": AGUA, "voo": 0.4},
	],
	"brogy": [
		{"nome": "Machado do Gigante", "forma": "disco", "onde": "alvo", "raio": 5.0, "ate": 12.0, "aviso": 1.4, "dano": 34.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": POEIRA},
		{"nome": "Hakoku", "forma": "linha", "comprimento": 26.0, "largura": 4.0, "de": 6.0, "ate": 26.0, "aviso": 1.5, "dano": 35.0, "recarga": 14.0,
			"prep": "energy_charge", "clipe": "hakoku_left1", "fx": "onda", "cor": Color("#e0503a"), "voo": 0.4},
	],
	"mr_3": [
		{"nome": "Candle Lock", "forma": "disco", "onde": "alvo", "raio": 2.0, "de": 2.0, "ate": 14.0, "prende": 1.0, "aviso": 1.0, "dano": 26.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "both_arm_ground", "fx": "cera", "cor": CERA},
		{"nome": "Tokudai Service Candle Wall", "forma": "linha", "comprimento": 9.0, "largura": 2.6, "ate": 9.0, "aviso": 1.0, "dano": 29.0, "recarga": 8.0,
			"prep": "both_arm_up", "clipe": "both_arm_ground", "fx": "cera", "cor": CERA},
		{"nome": "Candle Champion", "forma": "disco", "onde": "si", "raio": 4.0, "ate": 4.0, "aviso": 1.1, "dano": 34.0, "recarga": 12.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "punch_overhead", "fx": "cera", "cor": CERA},
	],
	"wapol": [
		{"nome": "Baku Baku: Dentada", "forma": "disco", "onde": "alvo", "raio": 2.0, "ate": 4.0, "aviso": 0.8, "dano": 32.0, "recarga": 5.0,
			"prep": "backstep", "clipe": "headbutt_1", "fx": "mordida", "cor": CERA},
		{"nome": "Bero Cannon", "forma": "linha", "comprimento": 14.0, "largura": 2.0, "de": 3.0, "ate": 14.0, "aviso": 1.2, "dano": 33.0,
			"recarga": 8.0, "prep": "breath1", "clipe": "breath2", "fx": "bomba", "cor": NEGRO, "voo": 0.35},
	],
	"mr_1": [
		{"nome": "Spiral Hollow", "forma": "cone", "raio": 3.6, "angulo": 120.0, "ate": 3.6, "aviso": 0.7, "dano": 30.0, "recarga": 4.0,
			"contatos": [0.0, 0.55], "prep": "both_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Sparkling Daisy", "forma": "cone", "raio": 4.6, "angulo": 36.0, "de": 1.5, "ate": 4.6, "aviso": 0.9, "dano": 32.0, "recarga": 8.0,
			"prep": "backstep", "clipe": "both_arm_front", "fx": "corte", "cor": ACO},
		{"nome": "Atomic Spurt", "forma": "linha", "comprimento": 10.0, "largura": 1.8, "de": 3.0, "ate": 10.0, "aviso": 1.0, "dano": 34.0,
			"recarga": 9.0, "contatos": [0.3], "prep": "backstep", "clipe": "kick_right", "fx": "rastro", "cor": ACO, "investe": true},
	],
	"bon_clay": [
		{"nome": "Ano Natsu no Hi no Memoir", "forma": "disco", "onde": "si", "raio": 3.4, "ate": 3.4, "aviso": 0.8, "dano": 28.0, "recarga": 5.0,
			"contatos": [0.0, 0.55], "prep": "both_arm_up", "clipe": "kick_rotate2", "fx": "giro", "cor": ROSA},
		{"nome": "Bombardier", "forma": "linha", "comprimento": 6.5, "largura": 1.2, "de": 2.0, "ate": 6.5, "aviso": 0.9, "dano": 34.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "backstep", "clipe": "kick_flying", "fx": "rastro", "cor": ROSA, "investe": true},
	],
	"crocodile": [
		{"nome": "Desert Spada", "forma": "linha", "comprimento": 16.0, "largura": 2.0, "de": 3.0, "ate": 16.0, "aviso": 1.0, "dano": 32.0,
			"recarga": 5.0, "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "areia", "cor": AREIA, "voo": 0.35},
		{"nome": "Sables", "forma": "disco", "onde": "alvo", "raio": 3.8, "de": 2.0, "ate": 16.0, "aviso": 1.3, "dano": 33.0, "recarga": 11.0,
			"contatos": [0.0, 0.6, 1.2], "prep": "right_arm_front", "clipe": "right_arm_front", "fx": "areia", "cor": AREIA},
		{"nome": "Gancho Envenenado", "forma": "cone", "raio": 3.6, "angulo": 80.0, "ate": 3.6, "aviso": 0.7, "dano": 35.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "punch_left", "fx": "corte", "cor": GAS},
	],
	"bellamy": [
		{"nome": "Spring Snipe", "forma": "linha", "comprimento": 12.0, "largura": 1.6, "de": 3.0, "ate": 12.0, "aviso": 0.9, "dano": 33.0,
			"recarga": 5.0, "contatos": [0.3], "prep": "backstep", "clipe": "speed_attack_punch", "fx": "mola", "cor": ACO, "investe": true},
		{"nome": "Spring Hopper", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 2.0, "ate": 12.0, "aviso": 1.0, "dano": 30.0, "recarga": 8.0,
			"contatos": [0.0, 0.6], "prep": "backstep", "clipe": "kick_flying", "fx": "mola", "cor": ACO, "vai": true},
	],
	# ------------------------------------------------------------ Skypiea a Marineford (23/12/2026)
	# Nos arcos destas ilhas o chefe é um capitão genérico (nome próprio do jogo). Cada um luta como quem ocupa aquele posto na obra (docs/CHEFES_GOLPES.md).
	"guarda_do_ceu": [                      # Yama, que comanda os soldados divinos
		{"nome": "Drop Mountain", "forma": "disco", "onde": "alvo", "raio": 3.0, "de": 2.5, "ate": 10.0, "aviso": 1.1, "dano": 34.0,
			"recarga": 8.0, "prep": "both_arm_up", "clipe": "kick_flying", "fx": "racha", "cor": POEIRA, "vai": true},
		{"nome": "Jūbai Axe: Axe Mountain", "forma": "linha", "comprimento": 7.0, "largura": 2.4, "de": 1.5, "ate": 7.0, "aviso": 0.9, "dano": 32.0,
			"recarga": 7.0, "contatos": [0.3], "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "corte", "cor": ACO, "investe": true},
		{"nome": "Punch Mountain", "forma": "cone", "raio": 3.2, "angulo": 80.0, "ate": 3.2, "aviso": 0.8, "dano": 28.0, "recarga": 4.0,
			"prep": "backstep", "clipe": "punch_right", "fx": "impacto", "cor": POEIRA},
	],
	"bando_de_water7": [                    # Franky, chefe da Franky Family
		{"nome": "Strong Right", "forma": "linha", "comprimento": 12.0, "largura": 1.3, "de": 3.0, "ate": 12.0, "aviso": 0.8, "dano": 28.0,
			"recarga": 4.5, "prep": "right_arm_up", "clipe": "punch_right", "fx": "punho", "cor": Color("#f0c8a0"), "voo": 0.3},
		{"nome": "Fresh Fire", "forma": "cone", "raio": 6.0, "angulo": 55.0, "de": 1.0, "ate": 6.0, "aviso": 1.0, "dano": 30.0, "recarga": 8.0,
			"prep": "breath1", "clipe": "breath2", "fx": "fogo", "cor": FOGO},
		{"nome": "Coup de Vent", "forma": "linha", "comprimento": 13.0, "largura": 4.0, "de": 4.0, "ate": 13.0, "aviso": 1.4, "dano": 35.0,
			"recarga": 14.0, "prep": "both_arm_front", "clipe": "both_arm_front", "fx": "onda", "cor": FUMACA, "voo": 0.25},
		{"nome": "Strong Hammer", "forma": "disco", "onde": "alvo", "raio": 1.9, "ate": 3.2, "aviso": 0.8, "dano": 29.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "punch_overhead", "fx": "impacto", "cor": ACO},
	],
	"ponte_de_enies_lobby": [               # Rob Lucci
		{"nome": "Rankyaku", "forma": "linha", "comprimento": 14.0, "largura": 2.4, "de": 4.0, "ate": 14.0, "aviso": 0.9, "dano": 30.0,
			"recarga": 5.0, "prep": "backstep", "clipe": "kick_right", "fx": "onda", "cor": ACO, "voo": 0.3},
		{"nome": "Soru: Shigan", "forma": "disco", "onde": "alvo", "raio": 1.6, "de": 2.5, "ate": 14.0, "aviso": 0.8, "dano": 29.0,
			"recarga": 7.0, "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "impacto", "cor": NEGRO, "atras": true},
		{"nome": "Rokuōgan", "forma": "cone", "raio": 4.0, "angulo": 70.0, "ate": 4.0, "aviso": 1.3, "dano": 35.0, "recarga": 12.0,
			"prep": "both_arm_front", "clipe": "rokuogan", "fx": "onda", "cor": FUMACA},
	],
	"cemiterio_de_thriller_bark": [         # Ryuma, o samurai zumbi
		{"nome": "Gavotte Bond Avant", "forma": "linha", "comprimento": 9.0, "largura": 1.5, "de": 3.0, "ate": 9.0, "aviso": 0.8, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "backstep", "clipe": "sword_to_right", "fx": "rastro", "cor": NEGRO, "investe": true},
		{"nome": "Hanauta Sanchō: Yahazu Giri", "forma": "disco", "onde": "si", "raio": 4.0, "ate": 4.0, "aviso": 1.3, "dano": 35.0, "recarga": 12.0,
			"prep": "iai1", "clipe": "sword_to_left", "fx": "corte", "cor": ACO},
		{"nome": "Polka Remise", "forma": "cone", "raio": 3.8, "angulo": 45.0, "ate": 3.8, "aviso": 0.8, "dano": 28.0, "recarga": 4.5,
			"contatos": [0.0, 0.55], "prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": NEGRO},
		{"nome": "Aubade Coup Droit", "forma": "cone", "raio": 9.0, "angulo": 50.0, "de": 4.0, "ate": 9.0, "aviso": 1.1, "dano": 32.0, "recarga": 8.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "onda", "cor": ACO, "voo": 0.3},
	],
	"cacadores_de_sabaody": [               # Duval, chefe dos raptores (sem golpe nomeado na obra: os nomes são do jogo)
		{"nome": "Arpões do Escorpião", "forma": "linha", "comprimento": 16.0, "largura": 1.2, "de": 4.0, "ate": 16.0, "aviso": 0.9, "dano": 28.0,
			"recarga": 4.0, "prep": "both_arm_front", "clipe": "right_arm_front", "fx": "balas", "cor": GAS, "voo": 0.2},
		{"nome": "Rajada de Arpões", "forma": "cone", "raio": 10.0, "angulo": 45.0, "de": 3.0, "ate": 10.0, "aviso": 1.2, "dano": 33.0, "recarga": 10.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "balas", "cor": ACO, "voo": 0.25},
		{"nome": "Chute de Duval", "forma": "disco", "onde": "si", "raio": 3.0, "ate": 3.0, "aviso": 0.7, "dano": 27.0, "recarga": 5.0,
			"prep": "backstep", "clipe": "kick_rotate2", "fx": "giro", "cor": POEIRA},
	],
	"guardas_de_amazon_lily": [             # Kikyo, que comanda as arqueiras kuja (sem golpe nomeado na obra: os nomes são do jogo)
		{"nome": "Flecha de Haki", "forma": "linha", "comprimento": 16.0, "largura": 1.1, "de": 3.5, "ate": 16.0, "aviso": 0.8, "dano": 29.0,
			"recarga": 4.0, "prep": "both_arm_front", "clipe": "right_arm_front", "fx": "bala", "cor": NEGRO, "voo": 0.2},
		{"nome": "Saraivada das Kuja", "forma": "disco", "onde": "alvo", "raio": 3.6, "de": 4.0, "ate": 16.0, "aviso": 1.2, "dano": 32.0, "recarga": 10.0,
			"contatos": [0.0, 0.6], "prep": "right_arm_up", "clipe": "right_arm_front", "fx": "balas", "cor": NEGRO, "voo": 0.5},
		{"nome": "Bote do Arco-Serpente", "forma": "cone", "raio": 3.4, "angulo": 90.0, "ate": 3.5, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "mordida", "cor": GAS},
	],
	"base_de_marineford": [                 # Garp
		{"nome": "Genkotsu Meteo", "forma": "linha", "comprimento": 16.0, "largura": 1.8, "de": 4.0, "ate": 16.0, "aviso": 0.9, "dano": 31.0,
			"recarga": 4.5, "prep": "right_arm_up", "clipe": "punch_overhead", "fx": "bomba", "cor": NEGRO, "voo": 0.2},
		{"nome": "Genkotsu Ryūseigun", "forma": "disco", "onde": "alvo", "raio": 4.4, "de": 4.0, "ate": 18.0, "aviso": 1.3, "dano": 33.0, "recarga": 14.0,
			"contatos": [0.0, 0.6, 1.2], "prep": "both_arm_up", "clipe": "punch_overhead", "fx": "balas", "cor": NEGRO, "voo": 0.4},
		{"nome": "Galaxy Impact", "forma": "disco", "onde": "si", "raio": 5.0, "ate": 5.0, "aviso": 1.4, "dano": 35.0, "recarga": 13.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "explosao", "cor": Color("#5a4fd0")},
	],
	# ------------------------------------------------------------ Bando do Ruivo, raid 20 (23/12/2026)
	# Shanks NÃO tem o braço esquerdo (decisão do dono): só clipes em que o DIREITO faz o gesto. Lâmina, bastão e fuzil guardados só vão à mão em clipes
	# `sword*` e `right_arm_up` (`ArmaGuardada`); `sword_overhead` termina com a arma apontada para a frente e fica ali: serve de mira para o fuzil.
	"shanks": [
		{"nome": "Kamusari", "forma": "cone", "raio": 10.0, "angulo": 70.0, "de": 2.5, "ate": 10.0, "aviso": 1.4, "dano": 35.0, "recarga": 13.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": Color("#c4202c")},
		{"nome": "Corte do Gryphon", "forma": "disco", "onde": "alvo", "raio": 2.0, "ate": 3.6, "aviso": 0.7, "dano": 27.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "corte", "cor": ACO},
		{"nome": "Investida do Ruivo", "forma": "linha", "comprimento": 10.0, "largura": 1.6, "de": 4.0, "ate": 10.0, "aviso": 0.8, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": Color("#c4202c"), "investe": true},
		{"nome": "Haki do Rei", "forma": "disco", "onde": "si", "raio": 5.5, "ate": 5.5, "aviso": 1.4, "dano": 25.0, "recarga": 16.0,
			"prep": "right_arm_front", "clipe": "right_arm_front", "fx": "onda", "cor": Color("#8a1020"), "prende": 0.8},
	],
	"benn_beckman": [
		{"nome": "Bala de Haki", "forma": "linha", "comprimento": 18.0, "largura": 1.1, "de": 4.0, "ate": 18.0, "aviso": 0.9, "dano": 30.0,
			"recarga": 4.5, "prep": "sword_overhead", "clipe": "sword_overhead", "fx": "bala", "cor": NEGRO, "voo": 0.15},
		{"nome": "Coronhada", "forma": "cone", "raio": 3.6, "angulo": 120.0, "ate": 3.8, "aviso": 0.7, "dano": 28.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "impacto", "cor": POEIRA},
	],
	"yasopp": [
		{"nome": "Tiro Infalível", "forma": "linha", "comprimento": 24.0, "largura": 0.9, "de": 4.0, "ate": 24.0, "aviso": 1.0, "dano": 32.0,
			"recarga": 4.5, "prep": "sword_overhead", "clipe": "sword_overhead", "fx": "bala", "cor": PERIGO, "voo": 0.12},
		{"nome": "Bala Explosiva", "forma": "disco", "onde": "alvo", "raio": 3.0, "de": 2.0, "ate": 20.0, "aviso": 1.2, "dano": 33.0, "recarga": 9.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "explosao", "cor": FOGO, "voo": 0.4},
	],
	"lucky_roux": [
		{"nome": "Jibun Boringu", "forma": "linha", "comprimento": 11.0, "largura": 2.6, "de": 3.0, "ate": 11.0, "aviso": 0.9, "dano": 32.0,
			"recarga": 6.0, "contatos": [0.4], "prep": "guard", "clipe": "kick_rotate4", "fx": "rastro", "cor": Color("#4f9a3c"), "investe": true},
		{"nome": "Barrigada", "forma": "disco", "onde": "si", "raio": 3.0, "ate": 3.0, "aviso": 0.8, "dano": 27.0, "recarga": 5.0,
			"prep": "backstep", "clipe": "headbutt_1", "fx": "impacto", "cor": POEIRA},
	],
	"lime_juice": [
		{"nome": "Bastão Elétrico", "forma": "cone", "raio": 3.8, "angulo": 120.0, "ate": 3.8, "aviso": 0.7, "dano": 28.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "impacto", "cor": Color("#8fe6ff")},
		{"nome": "Raio do Alto", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 3.0, "ate": 11.0, "aviso": 1.0, "dano": 32.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "explosao", "cor": Color("#8fe6ff"), "vai": true},
	],
	"hongo": [
		{"nome": "Sabre do Médico", "forma": "cone", "raio": 3.4, "angulo": 110.0, "ate": 3.5, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": ACO},
		{"nome": "Incisão", "forma": "linha", "comprimento": 7.0, "largura": 1.3, "de": 2.5, "ate": 7.0, "aviso": 0.8, "dano": 29.0, "recarga": 6.0,
			"contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": ACO, "investe": true},
	],
	"gab": [
		{"nome": "Uivo Cortante", "forma": "linha", "comprimento": 13.0, "largura": 2.2, "de": 3.0, "ate": 13.0, "aviso": 0.9, "dano": 30.0,
			"recarga": 5.0, "prep": "breath1", "clipe": "breath2", "fx": "onda", "cor": FUMACA, "voo": 0.3},
		{"nome": "Uivo Paralisante", "forma": "disco", "onde": "si", "raio": 4.5, "ate": 4.5, "aviso": 1.3, "dano": 25.0, "recarga": 13.0,
			"prep": "breath1", "clipe": "breath2", "fx": "onda", "cor": PERIGO, "prende": 0.8},
	],
	"bonk_punch": [
		{"nome": "Soco Carregado", "forma": "cone", "raio": 4.0, "angulo": 70.0, "ate": 4.0, "aviso": 1.4, "dano": 35.0, "recarga": 8.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "impacto", "cor": POEIRA},
		{"nome": "Contragolpe", "forma": "linha", "comprimento": 7.0, "largura": 1.5, "de": 2.5, "ate": 7.0, "aviso": 0.8, "dano": 27.0, "recarga": 5.0,
			"contatos": [0.3], "prep": "guard", "clipe": "speed_attack_punch", "fx": "rastro", "cor": POEIRA, "investe": true},
	],
	"monster_1": [
		{"nome": "Arranhão do Macaco", "forma": "cone", "raio": 2.8, "angulo": 110.0, "ate": 3.0, "aviso": 0.6, "dano": 25.0, "recarga": 3.5,
			"prep": "right_arm_up", "clipe": "punch_right", "fx": "garras", "cor": CERA},
		{"nome": "Salto do Macaco", "forma": "disco", "onde": "alvo", "raio": 2.0, "de": 3.0, "ate": 9.0, "aviso": 0.9, "dano": 27.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "kick_flying", "fx": "patada", "cor": Color("#8a5a3c"), "vai": true},
	],
	"building_snake": [
		{"nome": "Malabarismo de Duas Espadas", "forma": "linha", "comprimento": 12.0, "largura": 1.8, "de": 3.0, "ate": 12.0, "aviso": 0.9,
			"dano": 29.0, "recarga": 5.0, "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "laminas", "cor": ACO, "voo": 0.3},
		{"nome": "Pisão Acrobático", "forma": "disco", "onde": "alvo", "raio": 2.0, "ate": 6.0, "aviso": 0.8, "dano": 28.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "kick_flying", "fx": "racha", "cor": POEIRA, "vai": true},
	],
	# ------------------------------------------------------------ Soltos na Grand Line e no Novo Mundo; Fullbody no East Blue (23/12/2026)
	"mihawk": [
		{"nome": "Kokutō Issen", "forma": "linha", "comprimento": 20.0, "largura": 2.4, "de": 5.0, "ate": 20.0, "aviso": 1.1, "dano": 34.0,
			"recarga": 7.0, "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "onda", "cor": Color("#8fd6a8"), "voo": 0.35},
		{"nome": "Kogatana Hitotsuki", "forma": "linha", "comprimento": 4.5, "largura": 1.0, "ate": 4.5, "aviso": 0.7, "dano": 26.0, "recarga": 4.5,
			"contatos": [0.2], "prep": "backstep", "clipe": "right_arm_front", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Kokutō Arahoshi", "forma": "disco", "onde": "alvo", "raio": 2.8, "de": 3.0, "ate": 11.0, "aviso": 1.1, "dano": 33.0, "recarga": 10.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": NEGRO, "vai": true},
		{"nome": "Kokutō Kogetsu", "forma": "cone", "raio": 6.5, "angulo": 110.0, "ate": 6.5, "aviso": 1.0, "dano": 32.0, "recarga": 9.0,
			"contatos": [0.0, 0.55], "prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": Color("#8fd6a8")},
	],
	"trafalgar_d_water_law_grand_line": [
		{"nome": "Room: Amputate", "forma": "cone", "raio": 9.0, "angulo": 60.0, "de": 3.0, "ate": 9.0, "aviso": 1.2, "dano": 32.0, "recarga": 8.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": Color("#8fd0ff")},
		{"nome": "Shambles", "forma": "disco", "onde": "alvo", "raio": 1.8, "de": 3.0, "ate": 14.0, "aviso": 0.9, "dano": 28.0, "recarga": 10.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": Color("#8fd0ff"), "atras": true},
		{"nome": "Injection Shot", "forma": "linha", "comprimento": 9.0, "largura": 1.2, "de": 3.0, "ate": 9.0, "aviso": 0.8, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Counter Shock", "forma": "cone", "raio": 2.6, "angulo": 70.0, "ate": 2.8, "aviso": 0.8, "dano": 33.0, "recarga": 7.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "explosao", "cor": PERIGO},
	],
	"ace_1": [
		{"nome": "Hiken", "forma": "linha", "comprimento": 15.0, "largura": 2.8, "de": 4.0, "ate": 15.0, "aviso": 1.0, "dano": 34.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "punch_right", "fx": "onda", "cor": FOGO, "voo": 0.35},
		{"nome": "Hotarubi: Hidaruma", "forma": "disco", "onde": "alvo", "raio": 3.2, "de": 3.0, "ate": 14.0, "aviso": 1.2, "dano": 31.0, "recarga": 9.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "right_arm_front", "fx": "explosao", "cor": Color("#c8ff5a")},
		{"nome": "Enjōmō", "forma": "disco", "onde": "si", "raio": 3.8, "ate": 3.8, "aviso": 0.9, "dano": 29.0, "recarga": 7.0,
			"prep": "both_arm_ground", "clipe": "both_arm_up", "fx": "fogo", "cor": FOGO},
		{"nome": "Kyō Kaen", "forma": "cone", "raio": 6.0, "angulo": 90.0, "ate": 6.0, "aviso": 0.9, "dano": 28.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "punch_left", "fx": "fogo", "cor": FOGO},
	],
	"brook": [
		{"nome": "Gavotte Bond Avant", "forma": "linha", "comprimento": 9.0, "largura": 1.5, "de": 3.0, "ate": 9.0, "aviso": 0.8, "dano": 29.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Hanauta Sanchō: Yahazu Giri", "forma": "disco", "onde": "si", "raio": 3.8, "ate": 3.8, "aviso": 1.2, "dano": 34.0, "recarga": 11.0,
			"prep": "iai1", "clipe": "sword_to_left", "fx": "corte", "cor": Color("#bfeaff")},
		{"nome": "Aubade Coup Droit", "forma": "cone", "raio": 8.0, "angulo": 45.0, "de": 2.5, "ate": 8.0, "aviso": 1.0, "dano": 30.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "onda", "cor": Color("#bfeaff"), "voo": 0.3},
	],
	"fullbody": [
		{"nome": "Punho de Ferro", "forma": "cone", "raio": 3.0, "angulo": 80.0, "ate": 3.2, "aviso": 0.7, "dano": 27.0, "recarga": 4.0,
			"prep": "guard", "clipe": "punch_right", "fx": "impacto", "cor": ACO},
		{"nome": "Direto do Tenente", "forma": "linha", "comprimento": 6.5, "largura": 1.4, "de": 2.5, "ate": 6.5, "aviso": 0.9, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "backstep", "clipe": "speed_attack_punch", "fx": "rastro", "cor": ACO, "investe": true},
	],
	# ------------------------------------------------------------ Raros soltos no mapa (23/12/2026). Fonte de cada um no comentário; "nome nosso" = a obra
	# não nomeia o golpe. pk = pirate-king.es/eng_ataques_l<Nome>.html · dj = daddyjim.com/one-piece/character/<Nome>. Forma, alcance, tempos e dano são do jogo.
	"foxy": [                               # pk Foxy: os três nomes; o raio deixa a vítima lenta (aqui: presa 0,8 s)
		{"nome": "Noro Noro Beam", "forma": "linha", "comprimento": 12.0, "largura": 1.4, "de": 3.0, "ate": 12.0, "aviso": 1.1, "dano": 25.0,
			"recarga": 13.0, "prep": "guard", "clipe": "both_arm_front", "fx": "onda", "cor": Color("#d9a8ff"), "voo": 0.2, "prende": 0.8},
		{"nome": "Kyūbi Rush", "forma": "cone", "raio": 3.4, "angulo": 100.0, "ate": 3.5, "aviso": 0.8, "dano": 29.0, "recarga": 4.0,
			"contatos": [0.0, 0.6], "prep": "guard", "clipe": "speed_attack_punch", "fx": "impacto", "cor": POEIRA},
		{"nome": "Megaton Kyūbi Rush", "forma": "linha", "comprimento": 7.5, "largura": 1.6, "de": 2.5, "ate": 7.5, "aviso": 1.0, "dano": 33.0,
			"recarga": 9.0, "contatos": [0.3], "prep": "energy_charge", "clipe": "punch_right", "fx": "rastro", "cor": FOGO, "investe": true},
	],
	"perona": [                             # pk Perona: os nomes; o fantasma negativo tira a vontade de lutar (aqui: presa 0,8 s)
		{"nome": "Negative Hollow", "forma": "cone", "raio": 8.0, "angulo": 50.0, "ate": 8.0, "aviso": 1.3, "dano": 25.0, "recarga": 13.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "hipnose", "cor": PEROLA, "voo": 0.35, "prende": 0.8},
		{"nome": "Mini Hollow: Ghost Rap", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 3.0, "ate": 14.0, "aviso": 1.0, "dano": 28.0, "recarga": 5.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_front", "clipe": "right_arm_up", "fx": "explosao", "cor": PEROLA, "voo": 0.45},
		{"nome": "Toku Hollow: Kamikaze Rap", "forma": "anel", "interno": 2.2, "raio": 6.5, "ate": 6.5, "aviso": 1.4, "dano": 34.0, "recarga": 12.0,
			"prep": "both_arm_up", "clipe": "right_arm_front", "fx": "explosao", "cor": ROSA},
	],
	"jinbe": [                              # pk Jinbe: os quatro nomes e o que cada um faz
		{"nome": "Uchimizu", "forma": "linha", "comprimento": 14.0, "largura": 1.2, "de": 4.0, "ate": 14.0, "aviso": 0.8, "dano": 27.0, "recarga": 4.0,
			"prep": "guard", "clipe": "right_arm_front", "fx": "bala", "cor": AGUA, "voo": 0.15},
		{"nome": "Karakusa-gawara Seiken", "forma": "cone", "raio": 7.0, "angulo": 80.0, "ate": 7.0, "aviso": 1.2, "dano": 33.0, "recarga": 9.0,
			"prep": "guard", "clipe": "punch_right_jinbe", "fx": "onda", "cor": AGUA},
		{"nome": "Nanasenmaigawara Mawashigeri", "forma": "disco", "onde": "si", "raio": 3.6, "ate": 3.6, "aviso": 0.8, "dano": 30.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "kick_rotate2", "fx": "giro", "cor": AGUA},
		{"nome": "Samegawara Seiken", "forma": "disco", "onde": "alvo", "raio": 2.2, "de": 3.5, "ate": 10.0, "aviso": 1.0, "dano": 31.0, "recarga": 8.0,
			"prep": "backstep", "clipe": "punch_overhead", "fx": "impacto", "cor": AGUA, "vai": true},
	],
	"ms_goldenweek": [                      # pk Miss_Golden_Week: pinta o símbolo e quem é pego fica calmo demais para lutar. Ela não luta: um golpe só
		{"nome": "Colors Trap: Nagomi no Midori", "forma": "disco", "onde": "alvo", "raio": 2.0, "ate": 9.0, "aviso": 1.4, "dano": 25.0, "recarga": 13.0,
			"prep": "right_arm_front", "clipe": "right_arm_up", "fx": "hipnose", "cor": Color("#7fd06a"), "prende": 1.0},
	],
	"ms_valentine": [                       # pk Miss_Valentine: flutua na sombrinha e cai com dez toneladas; na Guillotine cai com a perna esticada
		{"nome": "Ichiman Kilo Press", "forma": "disco", "onde": "alvo", "raio": 2.5, "de": 2.0, "ate": 10.0, "aviso": 1.2, "dano": 34.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "kick_flying", "fx": "racha", "cor": PERIGO, "vai": true},
		{"nome": "Ichiman Kilo Guillotine", "forma": "linha", "comprimento": 5.0, "largura": 1.3, "ate": 5.0, "aviso": 0.8, "dano": 28.0, "recarga": 4.0,
			"contatos": [0.25], "prep": "backstep", "clipe": "right_leg_front", "fx": "rastro", "cor": PERIGO, "investe": true},
	],
	"mr_13": [                              # dj Mr-13: conchas com garras nas patas e bombas largadas do alto. Nomes nossos
		{"nome": "Garras de Concha", "forma": "cone", "raio": 2.6, "angulo": 100.0, "ate": 2.8, "aviso": 0.7, "dano": 25.0, "recarga": 3.5,
			"prep": "right_arm_up", "clipe": "punch_right", "fx": "garras", "cor": ACO},
		{"nome": "Bomba dos Unluckies", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 3.0, "ate": 12.0, "aviso": 1.2, "dano": 31.0, "recarga": 7.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "bomba", "cor": NEGRO, "voo": 0.5},
	],
	"killer": [                             # pk Killer: os três nomes, sem descrição; dj Killer: lâminas nos punhos que geram onda de som
		{"nome": "Kamaa Sonic", "forma": "linha", "comprimento": 10.0, "largura": 1.6, "de": 3.0, "ate": 10.0, "aviso": 0.8, "dano": 31.0, "recarga": 6.0,
			"contatos": [0.3], "prep": "both_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Jin Sonic", "forma": "cone", "raio": 8.0, "angulo": 45.0, "de": 2.5, "ate": 8.0, "aviso": 1.0, "dano": 30.0, "recarga": 7.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "onda", "cor": FUMACA, "voo": 0.3},
		{"nome": "Zanshu Claw", "forma": "disco", "onde": "alvo", "raio": 1.9, "ate": 3.6, "aviso": 0.8, "dano": 32.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "punch_overhead", "fx": "garras", "cor": ACO},
	],
	"urouge_san": [                         # pk Urouge e dj Urouge: Inga Zarashi, o soco do corpo inchado; o pilar é a arma dele, golpes de nome nosso
		{"nome": "Inga Zarashi", "forma": "cone", "raio": 6.5, "angulo": 80.0, "ate": 6.5, "aviso": 1.4, "dano": 35.0, "recarga": 11.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "impacto", "cor": Color("#c4483a")},
		{"nome": "Queda do Pilar", "forma": "linha", "comprimento": 9.0, "largura": 2.0, "de": 2.5, "ate": 9.0, "aviso": 1.1, "dano": 32.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": POEIRA},
		{"nome": "Giro do Monge", "forma": "disco", "onde": "si", "raio": 4.6, "ate": 4.6, "aviso": 0.9, "dano": 28.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_rotate", "fx": "giro", "cor": ACO},
	],
	"kalgara": [                            # dj Kalgara: lança e bola de ferro com corrente. Nomes nossos
		{"nome": "Lança de Shandora", "forma": "linha", "comprimento": 7.0, "largura": 1.2, "de": 2.5, "ate": 7.0, "aviso": 0.8, "dano": 29.0, "recarga": 5.0,
			"contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "rastro", "cor": ACO, "investe": true},
		{"nome": "Bola de Ferro", "forma": "disco", "onde": "alvo", "raio": 2.8, "de": 3.0, "ate": 11.0, "aviso": 1.1, "dano": 33.0, "recarga": 8.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "bomba", "cor": NEGRO, "voo": 0.4},
		{"nome": "Varrida do Guerreiro", "forma": "cone", "raio": 3.8, "angulo": 130.0, "ate": 3.8, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
	],
	"mont_blanc_noland": [                  # dj Mont-Blanc-Noland: katana; decepou a serpente gigante com um corte. Nomes nossos
		{"nome": "Corte da Serpente", "forma": "cone", "raio": 4.2, "angulo": 110.0, "ate": 4.2, "aviso": 0.8, "dano": 30.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": ACO},
		{"nome": "Avanço do Explorador", "forma": "linha", "comprimento": 8.0, "largura": 1.4, "de": 3.0, "ate": 8.0, "aviso": 0.8, "dano": 28.0, "recarga": 6.0,
			"contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": ACO, "investe": true},
	],
	"sentomaru": [                          # pk Sentoumaru: Ashigara Dokkoi, palma de sumô que empurra sem tocar; os do machado têm nome nosso
		{"nome": "Ashigara Dokkoi", "forma": "linha", "comprimento": 9.0, "largura": 2.2, "de": 1.5, "ate": 9.0, "aviso": 1.0, "dano": 32.0, "recarga": 6.0,
			"prep": "guard", "clipe": "both_arm_front", "fx": "onda", "cor": FUMACA, "voo": 0.15},
		{"nome": "Queda do Machado", "forma": "disco", "onde": "alvo", "raio": 2.4, "ate": 4.4, "aviso": 1.0, "dano": 33.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": ACO},
		{"nome": "Ceifa do Machado", "forma": "cone", "raio": 4.2, "angulo": 140.0, "ate": 4.2, "aviso": 0.8, "dano": 28.0, "recarga": 4.5,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
	],
	"vergo": [                              # pk Vergo: Oni Take (bambu com haki), Shigan e Soru; a pancada ao chegar do Soru é do jogo
		{"nome": "Oni Take", "forma": "cone", "raio": 4.2, "angulo": 130.0, "ate": 4.2, "aviso": 1.0, "dano": 33.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "impacto", "cor": NEGRO},
		{"nome": "Shigan", "forma": "linha", "comprimento": 4.0, "largura": 1.0, "ate": 4.0, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "guard", "clipe": "right_arm_front", "fx": "bala", "cor": NEGRO},
		{"nome": "Soru", "forma": "disco", "onde": "alvo", "raio": 1.9, "de": 3.0, "ate": 14.0, "aviso": 0.9, "dano": 29.0, "recarga": 8.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "impacto", "cor": NEGRO, "atras": true},
	],
	"pacifista": [                          # dj Pacifista: raios de luz pela boca e pelas palmas; avariado, atira para todo lado. Nomes nossos. 6,9 m de altura
		{"nome": "Laser da Boca", "forma": "linha", "comprimento": 22.0, "largura": 2.0, "de": 5.0, "ate": 22.0, "aviso": 1.2, "dano": 33.0, "recarga": 5.0,
			"prep": "breath1", "clipe": "breath2", "fx": "bala", "cor": Color("#fff08a"), "voo": 0.15},
		{"nome": "Laser das Palmas", "forma": "cone", "raio": 14.0, "angulo": 50.0, "de": 4.0, "ate": 14.0, "aviso": 1.3, "dano": 32.0, "recarga": 10.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "explosao", "cor": Color("#fff08a"), "voo": 0.2},
		{"nome": "Pisão de Aço", "forma": "disco", "onde": "si", "raio": 5.5, "ate": 5.5, "aviso": 1.1, "dano": 30.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "right_leg_front", "fx": "racha", "cor": POEIRA},
	],
	"kumacy": [                             # dj Kumashi: racha pedra e abre cratera com um golpe só, e é rápido. Nomes nossos
		{"nome": "Patada de Cratera", "forma": "disco", "onde": "alvo", "raio": 2.7, "ate": 4.6, "aviso": 1.0, "dano": 33.0, "recarga": 5.0,
			"prep": "both_arm_up", "clipe": "punch_overhead", "fx": "racha", "cor": POEIRA},
		{"nome": "Investida do Urso", "forma": "linha", "comprimento": 9.0, "largura": 2.4, "de": 3.0, "ate": 9.0, "aviso": 0.9, "dano": 29.0, "recarga": 6.0,
			"contatos": [0.35], "prep": "backstep", "clipe": "speed_attack_punch", "fx": "rastro", "cor": CERA, "investe": true},
	],
	"charlos": [                            # daddyjim.ai/one-piece/manga-chapter/Chapter-502: atira no Hatchan. Não luta: só o tiro, nome nosso
		{"nome": "Tiro do Nobre Mundial", "forma": "linha", "comprimento": 14.0, "largura": 1.0, "ate": 14.0, "aviso": 1.2, "dano": 25.0, "recarga": 5.0,
			"prep": "right_arm_front", "clipe": "right_arm_front", "fx": "bala", "cor": PERIGO, "voo": 0.15},
	],
	"aokiji": [                             # pk Kuzan: os quatro nomes; Ice Time congela por contato (aqui: preso 1 s)
		{"nome": "Ice Block: Partisan", "forma": "linha", "comprimento": 16.0, "largura": 1.8, "de": 4.0, "ate": 16.0, "aviso": 0.9, "dano": 30.0,
			"recarga": 5.0, "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "laminas", "cor": GELO, "voo": 0.25},
		{"nome": "Ice Ball", "forma": "disco", "onde": "alvo", "raio": 2.7, "de": 3.0, "ate": 13.0, "aviso": 1.1, "dano": 32.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "right_arm_front", "fx": "espinhos", "cor": GELO, "voo": 0.4},
		{"nome": "Ice Saber", "forma": "cone", "raio": 4.2, "angulo": 120.0, "ate": 4.2, "aviso": 0.8, "dano": 28.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": GELO},
		{"nome": "Ice Time", "forma": "linha", "comprimento": 5.0, "largura": 1.5, "ate": 5.0, "aviso": 1.4, "dano": 25.0, "recarga": 15.0,
			"contatos": [0.25], "prep": "guard", "clipe": "right_arm_front", "fx": "espinhos", "cor": GELO, "investe": true, "prende": 1.0},
	],
	"kuzan": [                              # pk Kuzan: os quatro nomes; a Time Capsule prende a vítima ao chão (aqui: presa 0,8 s)
		{"nome": "Ice Block: Pheasant Beak", "forma": "linha", "comprimento": 18.0, "largura": 3.0, "de": 5.0, "ate": 18.0, "aviso": 1.2, "dano": 34.0,
			"recarga": 8.0, "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "onda", "cor": GELO, "voo": 0.4},
		{"nome": "Ice Glove", "forma": "cone", "raio": 3.6, "angulo": 90.0, "ate": 3.7, "aviso": 0.8, "dano": 30.0, "recarga": 4.0,
			"prep": "guard", "clipe": "punch_right", "fx": "impacto", "cor": GELO},
		{"nome": "Ice Age", "forma": "disco", "onde": "si", "raio": 7.0, "ate": 7.0, "aviso": 1.5, "dano": 35.0, "recarga": 15.0,
			"prep": "both_arm_up", "clipe": "both_arm_ground", "fx": "espinhos", "cor": GELO},
		{"nome": "Ice Time Capsule", "forma": "disco", "onde": "alvo", "raio": 2.0, "de": 3.0, "ate": 11.0, "aviso": 1.2, "dano": 25.0, "recarga": 14.0,
			"prep": "guard", "clipe": "right_arm_front", "fx": "espinhos", "cor": GELO, "voo": 0.3, "prende": 0.8},
	],
	"boa_hancock": [                        # pk Boa_Hancock: os quatro nomes; Mellow vira pedra (aqui: preso 1 s)
		{"nome": "Mero Mero Mellow", "forma": "cone", "raio": 7.0, "angulo": 60.0, "ate": 7.0, "aviso": 1.4, "dano": 25.0, "recarga": 15.0,
			"prep": "both_arm_front", "clipe": "both_arm_front", "fx": "hipnose", "cor": ROSA, "prende": 1.0},
		{"nome": "Slave Arrow", "forma": "disco", "onde": "alvo", "raio": 3.2, "de": 4.0, "ate": 15.0, "aviso": 1.2, "dano": 32.0, "recarga": 9.0,
			"contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "right_arm_front", "fx": "balas", "cor": ROSA, "voo": 0.4},
		{"nome": "Pistol Kiss", "forma": "linha", "comprimento": 15.0, "largura": 1.1, "de": 3.0, "ate": 15.0, "aviso": 0.8, "dano": 27.0, "recarga": 4.0,
			"prep": "right_arm_front", "clipe": "right_arm_front", "fx": "bala", "cor": ROSA, "voo": 0.15},
		{"nome": "Perfume Femur", "forma": "disco", "onde": "si", "raio": 3.2, "ate": 3.2, "aviso": 0.8, "dano": 30.0, "recarga": 5.0,
			"prep": "backstep", "clipe": "kick_rotate2", "fx": "giro", "cor": ROSA},
	],
	"coby_2": [                             # pk Koby: Honesty Impact e Soru; dj Koby: o golpe despedaçou uma mão do tamanho de uma montanha
		{"nome": "Honesty Impact", "forma": "cone", "raio": 6.0, "angulo": 70.0, "ate": 6.0, "aviso": 1.4, "dano": 35.0, "recarga": 10.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "explosao", "cor": NEGRO},
		{"nome": "Soru", "forma": "disco", "onde": "alvo", "raio": 1.8, "de": 3.0, "ate": 14.0, "aviso": 0.9, "dano": 28.0, "recarga": 6.0,
			"prep": "backstep", "clipe": "punch_left", "fx": "impacto", "cor": FUMACA, "atras": true},
	],
	"sabo": [                               # pk Sabo: garra do dragão e Ryū no Ibuki (aperta a superfície até ela ceder); o cano tem nome nosso
		{"nome": "Ryū no Kagizume", "forma": "linha", "comprimento": 6.5, "largura": 1.5, "de": 2.0, "ate": 6.5, "aviso": 0.8, "dano": 30.0, "recarga": 5.0,
			"contatos": [0.3], "prep": "guard", "clipe": "right_arm_front", "fx": "garras", "cor": NEGRO, "investe": true},
		{"nome": "Ryūsōken: Ryū no Ibuki", "forma": "disco", "onde": "si", "raio": 5.0, "ate": 5.0, "aviso": 1.4, "dano": 34.0, "recarga": 12.0,
			"prep": "both_arm_up", "clipe": "both_arm_ground", "fx": "racha", "cor": POEIRA},
		{"nome": "Cano de Ferro", "forma": "cone", "raio": 3.8, "angulo": 120.0, "ate": 3.8, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "impacto", "cor": ACO},
	],
	"sabo_flame_emperor": [                 # pk Sabo, já com a Mera Mera: os quatro nomes
		{"nome": "Hiken", "forma": "linha", "comprimento": 15.0, "largura": 2.8, "de": 4.0, "ate": 15.0, "aviso": 1.0, "dano": 33.0, "recarga": 7.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "onda", "cor": FOGO, "voo": 0.35},
		{"nome": "Moeru Ryūsōken: Kaen Ryūō", "forma": "cone", "raio": 6.5, "angulo": 90.0, "ate": 6.5, "aviso": 1.2, "dano": 35.0, "recarga": 10.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "fogo", "cor": FOGO},
		{"nome": "Ryū no Kagizume", "forma": "disco", "onde": "alvo", "raio": 1.9, "ate": 3.6, "aviso": 0.7, "dano": 27.0, "recarga": 4.0,
			"prep": "guard", "clipe": "right_arm_front", "fx": "garras", "cor": NEGRO},
		{"nome": "Ryūsōken: Ryū no Ibuki", "forma": "disco", "onde": "si", "raio": 5.0, "ate": 5.0, "aviso": 1.4, "dano": 34.0, "recarga": 13.0,
			"prep": "both_arm_up", "clipe": "both_arm_ground", "fx": "racha", "cor": FOGO},
	],
	"yamato": [                             # pk Yamato: os quatro nomes, sem descrição; dj Yamato: kanabo e sopro de gelo
		{"nome": "Raimei Hakke", "forma": "linha", "comprimento": 10.0, "largura": 2.0, "de": 3.0, "ate": 10.0, "aviso": 1.1, "dano": 35.0, "recarga": 9.0,
			"contatos": [0.25], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": Color("#8a6cff"), "investe": true},
		{"nome": "Namuji Hyōga", "forma": "cone", "raio": 9.0, "angulo": 50.0, "de": 2.5, "ate": 9.0, "aviso": 1.1, "dano": 31.0, "recarga": 8.0,
			"prep": "breath1", "clipe": "breath2", "fx": "onda", "cor": GELO, "voo": 0.3},
		{"nome": "Himorogiri", "forma": "disco", "onde": "si", "raio": 4.0, "ate": 4.0, "aviso": 0.8, "dano": 29.0, "recarga": 5.0,
			"contatos": [0.0, 0.6], "prep": "right_arm_up", "clipe": "sword_rotate", "fx": "corte", "cor": GELO},
		{"nome": "Narikabura", "forma": "linha", "comprimento": 17.0, "largura": 1.4, "de": 7.0, "ate": 17.0, "aviso": 0.9, "dano": 28.0, "recarga": 5.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "bala", "cor": NEGRO, "voo": 0.2},
	],
	"tashigi_2_years": [                    # pk Tashigi: Kirishigure (saque que corta de passagem) e Soru; o terceiro tem nome nosso
		{"nome": "Kirishigure", "forma": "linha", "comprimento": 8.0, "largura": 1.4, "de": 2.5, "ate": 8.0, "aviso": 0.9, "dano": 32.0, "recarga": 6.0,
			"contatos": [0.3], "prep": "iai1", "clipe": "sword_to_left", "fx": "rastro", "cor": GELO, "investe": true},
		{"nome": "Soru", "forma": "disco", "onde": "alvo", "raio": 1.8, "de": 3.0, "ate": 13.0, "aviso": 0.9, "dano": 28.0, "recarga": 9.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "corte", "cor": ACO, "atras": true},
		{"nome": "Corte da Shigure", "forma": "cone", "raio": 3.6, "angulo": 110.0, "ate": 3.6, "aviso": 0.7, "dano": 26.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
	],
	"charlotte_linlin_wano_country": [      # pk Charlotte_Linlin: os quatro nomes; fictionhorizon.com (Zeus e Hera): Mama Raid salta girando, Tenjin é a tempestade em volta
		{"nome": "Elbaph no Yari: Ikoku", "forma": "linha", "comprimento": 24.0, "largura": 4.0, "de": 6.0, "ate": 24.0, "aviso": 1.5, "dano": 35.0,
			"recarga": 13.0, "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "onda", "cor": ROSA, "voo": 0.4},
		{"nome": "Heavenly Fire", "forma": "cone", "raio": 11.0, "angulo": 65.0, "ate": 11.0, "aviso": 1.3, "dano": 32.0, "recarga": 6.0,
			"prep": "right_arm_up", "clipe": "right_arm_front", "fx": "fogo", "cor": FOGO},
		{"nome": "Mama Raid", "forma": "disco", "onde": "alvo", "raio": 4.5, "de": 5.0, "ate": 15.0, "aviso": 1.4, "dano": 34.0, "recarga": 9.0,
			"prep": "both_arm_up", "clipe": "sword_overhead", "fx": "explosao", "cor": RAIO, "vai": true},
		{"nome": "Tenman Daijizai Tenjin", "forma": "anel", "interno": 4.0, "raio": 11.0, "ate": 11.0, "aviso": 1.5, "dano": 34.0, "recarga": 15.0,
			"contatos": [0.0, 0.6], "prep": "energy_charge", "clipe": "both_arm_up", "fx": "explosao", "cor": RAIO},
	],
	"chinjao": [                            # pk Don_Chinjao: os quatro nomes (o último é o de depois de o Garp achatar a cabeça, como no corpo); o Kaiten só existe no anime
		{"nome": "Butō", "forma": "disco", "onde": "alvo", "raio": 3.0, "de": 3.0, "ate": 10.0, "aviso": 1.1, "dano": 32.0, "recarga": 7.0,
			"prep": "both_arm_up", "clipe": "headbutt_1", "fx": "racha", "cor": POEIRA, "vai": true},
		{"nome": "Butō Kaiten", "forma": "disco", "onde": "si", "raio": 4.6, "ate": 4.6, "aviso": 0.9, "dano": 30.0, "recarga": 8.0,
			"contatos": [0.0, 0.6], "prep": "backstep", "clipe": "sword_rotate", "fx": "giro", "cor": POEIRA},
		{"nome": "Hasshōken", "forma": "cone", "raio": 5.5, "angulo": 80.0, "ate": 5.5, "aviso": 0.8, "dano": 29.0, "recarga": 4.5,
			"prep": "guard", "clipe": "punch_right", "fx": "onda", "cor": FUMACA},
		{"nome": "Hasshōken Ōgi: Mukiryū Mukirikugi", "forma": "linha", "comprimento": 16.0, "largura": 2.6, "de": 4.0, "ate": 16.0, "aviso": 1.5,
			"dano": 35.0, "recarga": 14.0, "prep": "both_arm_up", "clipe": "head_overhead", "fx": "racha", "cor": NEGRO},
	],
	"elizabello_ii": [                      # pk Elizabello_II: o soco completo pede uma hora de aquecimento (aqui: 1,5 s e recarga longa); a versão leve não
		{"nome": "King Punch", "forma": "linha", "comprimento": 14.0, "largura": 3.0, "de": 3.0, "ate": 14.0, "aviso": 1.5, "dano": 35.0, "recarga": 18.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "onda", "cor": PERIGO, "voo": 0.2},
		{"nome": "Light Ban: King Punch", "forma": "cone", "raio": 4.5, "angulo": 80.0, "ate": 4.5, "aviso": 0.9, "dano": 28.0, "recarga": 4.0,
			"prep": "guard", "clipe": "punch_right", "fx": "impacto", "cor": PERIGO},
	],
	"gunko": [                              # pk Manmayer_Gunko: Gavotte Bond Avant; dj Manmayer-Gunko: lança, amarra e enrola flechas em manoplas (nomes nossos)
		{"nome": "Gavotte Bond Avant", "forma": "linha", "comprimento": 10.0, "largura": 1.5, "de": 3.0, "ate": 10.0, "aviso": 0.8, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "backstep", "clipe": "right_arm_front", "fx": "rastro", "cor": ROSA, "investe": true},
		{"nome": "Aro Aro: Chuva de Flechas", "forma": "linha", "comprimento": 15.0, "largura": 2.0, "de": 4.0, "ate": 15.0, "aviso": 1.1, "dano": 32.0,
			"recarga": 8.0, "contatos": [0.0, 0.6], "prep": "both_arm_up", "clipe": "both_arm_front", "fx": "balas", "cor": CERA, "voo": 0.25},
		{"nome": "Aro Aro: Amarras", "forma": "disco", "onde": "alvo", "raio": 2.2, "de": 2.0, "ate": 11.0, "aviso": 1.3, "dano": 25.0, "recarga": 14.0,
			"prep": "right_arm_front", "clipe": "right_arm_up", "fx": "cera", "cor": CERA, "prende": 0.8},
		{"nome": "Aro Aro: Manopla", "forma": "cone", "raio": 4.0, "angulo": 90.0, "ate": 4.0, "aviso": 0.8, "dano": 29.0, "recarga": 4.0,
			"prep": "guard", "clipe": "punch_right", "fx": "impacto", "cor": CERA},
	],
	"kyros": [                              # pk Kyros: Trueno Bastard; dj Kyros: espada do maior gladiador do coliseu (nomes nossos). Jet Walk é do soldado de brinquedo: fora
		{"nome": "Trueno Bastard", "forma": "linha", "comprimento": 10.0, "largura": 2.0, "de": 3.0, "ate": 10.0, "aviso": 1.1, "dano": 35.0, "recarga": 9.0,
			"contatos": [0.25], "prep": "right_arm_up", "clipe": "sword_to_right", "fx": "rastro", "cor": RAIO, "investe": true},
		{"nome": "Corte do Gladiador", "forma": "cone", "raio": 4.2, "angulo": 130.0, "ate": 4.2, "aviso": 0.7, "dano": 28.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_left", "fx": "corte", "cor": ACO},
		{"nome": "Salto do Coliseu", "forma": "disco", "onde": "alvo", "raio": 2.6, "de": 3.0, "ate": 10.0, "aviso": 1.0, "dano": 31.0, "recarga": 7.0,
			"prep": "right_arm_up", "clipe": "sword_overhead", "fx": "racha", "cor": POEIRA, "vai": true},
	],
	"queen": [                              # pk Queen: os quatro nomes, sem descrição; dj Queen: laser, garras e pescoço disparado como foguete
		{"nome": "Black Coffee", "forma": "linha", "comprimento": 20.0, "largura": 2.0, "de": 6.0, "ate": 20.0, "aviso": 1.1, "dano": 32.0, "recarga": 5.0,
			"prep": "breath1", "clipe": "breath2", "fx": "bala", "cor": Color("#ff4a3a"), "voo": 0.15},
		{"nome": "Brachio Bomber", "forma": "disco", "onde": "alvo", "raio": 3.6, "de": 4.0, "ate": 13.0, "aviso": 1.3, "dano": 35.0, "recarga": 11.0,
			"prep": "backstep", "clipe": "headbutt_1", "fx": "racha", "cor": POEIRA, "vai": true},
		{"nome": "Bridal Grapper", "forma": "cone", "raio": 5.5, "angulo": 90.0, "ate": 5.5, "aviso": 0.9, "dano": 29.0, "recarga": 5.0,
			"prep": "both_arm_up", "clipe": "both_arm_front", "fx": "fogo", "cor": FOGO},
		{"nome": "Henry Queen", "forma": "disco", "onde": "si", "raio": 5.5, "ate": 5.5, "aviso": 1.2, "dano": 31.0, "recarga": 9.0,
			"prep": "energy_charge", "clipe": "both_arm_up", "fx": "explosao", "cor": RAIO},
	],
	"ryokugyu": [                           # pk Aramaki: Kinniku Mori Mori e Bōkarin, sem descrição; dj Aramaki: dedos viram galhos que empalam (nome nosso)
		{"nome": "Kinniku Mori Mori", "forma": "disco", "onde": "alvo", "raio": 4.0, "de": 4.0, "ate": 15.0, "aviso": 1.3, "dano": 34.0, "recarga": 10.0,
			"prep": "both_arm_up", "clipe": "both_arm_ground", "fx": "espinhos", "cor": FOLHA},
		{"nome": "Bōkarin", "forma": "anel", "interno": 2.2, "raio": 6.5, "ate": 6.5, "aviso": 1.2, "dano": 31.0, "recarga": 9.0,
			"prep": "guard", "clipe": "both_arm_up", "fx": "espinhos", "cor": FOLHA},
		{"nome": "Galhos Empaladores", "forma": "linha", "comprimento": 14.0, "largura": 1.8, "de": 2.0, "ate": 14.0, "aviso": 0.9, "dano": 30.0, "recarga": 4.5,
			"prep": "guard", "clipe": "right_arm_front", "fx": "laminas", "cor": Color("#8a6a3c"), "voo": 0.25},
	],
	"shamrock": [                           # comicbook.com e animeexplained.com (cap. 1138): o sabre Cerberus solta três cabeças que estocam; os outros dois têm nome nosso
		{"nome": "Cerberus", "forma": "cone", "raio": 9.0, "angulo": 70.0, "de": 3.0, "ate": 9.0, "aviso": 1.3, "dano": 35.0, "recarga": 11.0,
			"contatos": [0.0, 0.6, 1.2], "prep": "right_arm_up", "clipe": "sword_overhead", "fx": "mordida", "cor": NEGRO, "voo": 0.3},
		{"nome": "Sabre do Cavaleiro", "forma": "disco", "onde": "alvo", "raio": 2.0, "ate": 3.6, "aviso": 0.7, "dano": 27.0, "recarga": 4.0,
			"prep": "right_arm_up", "clipe": "sword_to_right", "fx": "corte", "cor": ACO},
		{"nome": "Estocada do Comandante", "forma": "linha", "comprimento": 10.0, "largura": 1.4, "de": 3.5, "ate": 10.0, "aviso": 0.9, "dano": 30.0,
			"recarga": 6.0, "contatos": [0.3], "prep": "right_arm_up", "clipe": "sword_to_left", "fx": "rastro", "cor": ACO, "investe": true},
	],
	"zephyr": [                             # daddyjim.ai/one-piece/item/Battle-Smasher: Buster à queima-roupa, Blaster de longe, Tornado de rajadas; a garra de kairōseki agarra (nome nosso)
		{"nome": "Smash Buster", "forma": "cone", "raio": 4.8, "angulo": 90.0, "ate": 4.8, "aviso": 1.1, "dano": 34.0, "recarga": 6.0,
			"prep": "energy_charge", "clipe": "punch_right", "fx": "explosao", "cor": FOGO},
		{"nome": "Smash Blaster", "forma": "linha", "comprimento": 18.0, "largura": 2.2, "de": 5.0, "ate": 18.0, "aviso": 1.1, "dano": 32.0, "recarga": 6.0,
			"prep": "right_arm_front", "clipe": "right_arm_front", "fx": "bomba", "cor": FOGO, "voo": 0.25},
		{"nome": "Smash Tornado", "forma": "disco", "onde": "alvo", "raio": 3.4, "de": 3.0, "ate": 13.0, "aviso": 1.3, "dano": 33.0, "recarga": 12.0,
			"contatos": [0.0, 0.6, 1.2], "prep": "both_arm_up", "clipe": "right_arm_front", "fx": "balas", "cor": POEIRA, "voo": 0.3},
		{"nome": "Garra de Kairōseki", "forma": "linha", "comprimento": 5.0, "largura": 1.8, "ate": 5.0, "aviso": 1.2, "dano": 25.0, "recarga": 15.0,
			"contatos": [0.25], "prep": "backstep", "clipe": "right_arm_front", "fx": "impacto", "cor": NEGRO, "investe": true, "prende": 0.8},
	],
}
## Fichas cujo id é outro que o da tabela.
const APELIDOS := {"alvida_2": "alvida_bela", "bellamy_grand_line": "bellamy", "bellamy_new_world": "bellamy", "waporu": "wapol",
	"jango_marine": "jango", "smoker_2_years": "smoker", "crocodile_cross_guild": "crocodile",
	"franky": "bando_de_water7", "mihawk_cross_guild": "mihawk", "trafalgar_d_water_law_seven_warlordsofthe_sea": "trafalgar_d_water_law_grand_line",
	"trafalgar_d_water_law_wano_country": "trafalgar_d_water_law_grand_line",
	"monkey_d_garp": "base_de_marineford", "shanks_knightsof_god": "shanks"}
## Chefes que nascem com a ficha de OUTRO (não existe a deles em `personagens.json`): o nome exibido decide. Vale antes do id.
const POR_NOME := {"Mr. 3": "mr_3", "Wapol": "wapol", "Mohji": "mohji", "Pearl": "pearl",
	"Capitão da Guarda": "guarda_do_ceu", "Chefe do Bando": "bando_de_water7", "Capitão da Ponte": "ponte_de_enies_lobby",
	"Capitão do Cemitério": "cemiterio_de_thriller_bark", "Capitão dos Caçadores": "cacadores_de_sabaody",
	"Capitã das Guardas": "guardas_de_amazon_lily", "Capitão da Base": "base_de_marineford"}


## GOLPE EM ÁREA para quem não tinha nenhum em volta de si (23/12/2026, pedido do dono: "ataque em área a todos os bosses"). chave → [nome, jeito, clipe?, preparo?] (os dois últimos quando o corpo não tem o clipe do jeito ou a arma sai da mão nele).
## Nomes descritivos, NÃO canônicos (o cânone deles já está na TABELA). Jeito: "lamina" gira a arma · "punho" bate no chão · "polvora" estoura ·
## os outros usam o efeito do poder. A cor vem do primeiro golpe do chefe. Quem não tem ficha nesta tabela ganha só `SEM_KIT`.
const SEM_KIT := "chefe_sem_kit"
const RAIO_DA_AREA := 5.0
const AREA := {
	SEM_KIT: ["Pancada no Chão", "punho"],
	"higuma": ["Sabre em Roda", "lamina"], "alvida_bela": ["Maça em Roda", "lamina"], "helmeppo": ["Tiros para Todo Lado", "polvora"],
	"morgan": ["Machado em Roda", "lamina"], "mohji": ["Chicote em Roda", "lamina"], "richie": ["Rugido e Patada", "punho", "punch_right", "guard"],
	"sham": ["Garras em Roda", "garras"], "jango": ["Chakrams em Roda", "lamina"], "gin": ["Tonfas em Roda", "lamina"],
	"chu": ["Chuva d'Água", "agua"], "kuroobi": ["Palma no Chão", "punho"], "arlong": ["Kiribachi em Roda", "lamina"],
	"mr_9": ["Tacos em Roda", "lamina"], "dorry": ["Pisão do Gigante", "punho"], "wapol": ["Descarga de Canhões", "polvora"],
	"mr_1": ["Lâminas em Roda", "lamina"], "bellamy": ["Queda de Mola", "punho"], "bando_de_water7": ["Pancada no Cais", "punho"],
	"ponte_de_enies_lobby": ["Chute em Roda", "lamina"], "benn_beckman": ["Rajada em Roda", "polvora", "sword_overhead"], "lime_juice": ["Descarga em Volta", "punho", "sword_overhead"],
	"hongo": ["Sabre em Roda", "lamina"], "bonk_punch": ["Soco no Chão", "punho"], "monster_1": ["Pancada do Macaco", "punho"],
	"building_snake": ["Espadas em Roda", "lamina"], "mihawk": ["Yoru em Roda", "lamina"],
	"trafalgar_d_water_law_grand_line": ["Kikoku em Roda", "lamina"], "fullbody": ["Punho no Chão", "punho"], "foxy": ["Bombas em Volta", "polvora"],
	"ms_goldenweek": ["Respingo de Tinta", "agua"], "ms_valentine": ["Queda de Peso", "punho", "kick_flying"], "mr_13": ["Bombas em Volta", "polvora"],
	"killer": ["Foices em Roda", "lamina"], "kalgara": ["Lança em Roda", "lamina"], "mont_blanc_noland": ["Espada em Roda", "lamina"],
	"sentomaru": ["Machado em Roda", "lamina"], "vergo": ["Bambu em Roda", "lamina"], "kumacy": ["Queda do Urso", "punho"],
	"charlos": ["Tiros para Todo Lado", "polvora"], "aokiji": ["Gelo em Volta", "espinhos"], "coby_2": ["Impacto em Volta", "punho"],
	"tashigi_2_years": ["Shigure em Roda", "lamina"], "elizabello_ii": ["Pisão do Rei", "punho"], "gunko": ["Flechas em Volta", "espinhos"],
	"kyros": ["Espada em Roda", "lamina"], "shamrock": ["Sabre em Roda", "lamina"],
}
## jeito → [efeito, clipe]
const JEITOS := {"lamina": ["giro", "sword_rotate"], "punho": ["racha", "punch_overhead"], "polvora": ["explosao", "right_arm_front"],
	"garras": ["garras", "sword_rotate"], "agua": ["agua", "punch_overhead"], "espinhos": ["espinhos", "punch_overhead"]}
static var _com_area := {}


## Todos os golpes da chave: os da TABELA e, no FIM (o convidado do co-op recebe o índice), o de área de quem não tinha.
static func golpes(k: String) -> Array:
	if not AREA.has(k):
		return TABELA.get(k, [])
	if not _com_area.has(k):
		var lista: Array = (TABELA.get(k, []) as Array).duplicate()
		var jeito: Array = JEITOS[AREA[k][1]]
		var gigante := k == "dorry"
		var raio := 7.0 if gigante else RAIO_DA_AREA
		lista.append({"nome": AREA[k][0], "forma": "disco", "onde": "si", "raio": raio, "ate": raio - 0.5, "aviso": 1.0, "dano": 27.0, "recarga": 10.0,
			"prep": AREA[k][3] if (AREA[k] as Array).size() > 3 else "right_arm_up", "clipe": AREA[k][2] if (AREA[k] as Array).size() > 2 else jeito[1], "fx": jeito[0], "cor": lista[0].cor if not lista.is_empty() else POEIRA})
		_com_area[k] = lista
	return _com_area[k]


## A ficha `sabo` é a do adulto; o menino da cena da Dawn usa a mesma ficha com outro corpo e não luta.
const CORPOS_SEM_GOLPES: Array[String] = ["pi_sabo_crianca_ref"]


## A chave da tabela para esta ficha; "" = só o combo básico.
static func chave(ficha: Dictionary) -> String:
	if str(ficha.get("faccao", "")) == "aliado" or bool(ficha.get("invocado", false)):
		return ""
	var nome := str(ficha.get("nome", ""))
	for comeco: String in POR_NOME:
		if nome == comeco or nome.begins_with(comeco + ","):
			return POR_NOME[comeco]
	var id := str(ficha.get("id", ""))
	id = str(APELIDOS.get(id, id))
	if TABELA.has(id):
		return id
	return SEM_KIT if bool(ficha.get("chefe", false)) else ""


static func instalar(corpo: PersonagemMinePiece) -> Node:
	var k := chave(corpo.ficha)
	if k.is_empty() or corpo.modelo_visual_id in CORPOS_SEM_GOLPES:
		return null
	var no: Node = (load(EXECUTOR) as GDScript).new()
	no.name = "GolpesDeChefe"
	no.set("chave", k)
	corpo.add_child(no)
	return no
