class_name ConteudoDoMod
extends RefCounted
# ============================================================================
#  CONTEÚDO DO MINE PIECE FORA DO JOGO (19/12/2026, decisão do dono): o que veio do mod e não foi modificado o bastante sai;
#  no lugar fica o NOME e uma representação EM BRANCO. Modelos `mp_`/`mpe_`/`mpi_` (personagens, construções, navios, itens)
#  viram caixa branca; as frutas abaixo ficam sem golpes e com ícone branco; os inimigos lutam com o combate básico.
#  Os arquivos do mod foram para `temporarios/referencias/` (APAGAR antes de publicar — ver o LEIA de lá).
#  Para trazer algo de volta com arte/golpes NOSSOS: troque o id do modelo no mapa, ou tire a fruta de `FRUTAS_EM_BRANCO`.
# ============================================================================

## Frutas cujos golpes no Modo História eram só os do mod (sem kit nosso). Desde 23/12/2026 todas têm kit próprio; a lista fica para a próxima.
const FRUTAS_EM_BRANCO: Array[String] = []
## Ids antigos do mod que usam o nosso kit de outra ficha (o save guarda o id comprado; só os golpes mudam de dono).
## Desenho de loja e de mochila delas: o ícone 2D do Codex (`assets/ui/frutas/akuma/`), nunca o do mod.
const KIT_DE_23_12: Array[String] = ["bisu_bisu", "bomu_bomu", "gomu_gomu", "goro_goro", "hito_hito_daibutsu", "horo_horo", "kage_kage",
	"nikyu_nikyu", "nikyu_nikyu_mine_piece", "ope_ope", "ope_ope_mine_piece", "soru_soru", "tori_tori_phoenix", "uta_uta"]
const MESMO_KIT := {"nikyu_nikyu_mine_piece": "nikyu_nikyu", "ope_ope_mine_piece": "ope_ope", "goro_goro": "goro_goro_mine_piece"}


static func fruta_em_branco(id: String) -> bool:
	return FRUTAS_EM_BRANCO.has(id)


static func modelo_removido(id: String) -> bool:
	return id.begins_with("mp_") or id.begins_with("mpe_") or id.begins_with("mpi_")


## Caixa branca do tamanho do que saiu: `tamanho` e `centro` no espaço do modelo (metros do catálogo).
static func caixa_branca(tamanho: Vector3, centro: Vector3) -> Node3D:
	var raiz := Node3D.new()
	var m := MeshInstance3D.new()
	m.name = "CaixaBranca"
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	m.mesh = caixa
	m.position = centro
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.roughness = 1.0
	m.material_override = mat
	raiz.add_child(m)
	m.owner = raiz
	return raiz


## Quadrado branco para os ícones 2D.
static var _icone: ImageTexture
static func icone_branco() -> Texture2D:
	if _icone == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_icone = ImageTexture.create_from_image(img)
	return _icone
