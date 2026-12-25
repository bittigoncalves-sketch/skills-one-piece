class_name FaunaRemovida
extends RefCounted
## FAUNA RETIRADA DO MAPA (27/11/2026, pedido do dono): gatos, pássaros, cachorros, galinhas, pintinhos, cavalos, vacas, patos/marrecos e ovelhas/cordeiros
## deixam de nascer nas áreas de animais da ilha. FICAM (exceções do dono): Chouchou e Suzume (elenco do Mine Piece da ilha inicial, `Ilhas.INICIAL`) e o pelicano
## (`pelican_-_animated_low_poly`). Não é "pássaro" aqui: a águia (`eagle_*`), que o dono não listou.
## Cavalos incluem o cavalo da vila (peça do mapa que virava pet inicial do jogador, `companhia.gd`): decisão do dono em 27/11/2026, o pet inicial também sai.
## É lista de DADOS: para devolver uma espécie, tirar o id daqui. Não apaga do save pet que o jogador JÁ tenha (domado/inventário).
const ESPECIES: Array[String] = [
	"cat", "beagle", "corgi", "dog", "dog-9bqpcxoyrk", "dog_final_",
	"bird_2", "bird-h5izaudltz",
	"chicken", "chick", "duck",
	"horse", "cavalo_da_vila_leve", "animals__farm__horse_1__base", "cow", "sheep", "sheep_-_animated_low_poly",
]


static func removida(especie: String) -> bool:
	return ESPECIES.has(especie)
