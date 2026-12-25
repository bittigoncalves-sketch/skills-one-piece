class_name RegioesDeFaccao
extends RefCounted
## REGIÕES DA MARINHA E DOS PIRATAS (19/12/2026, pedido do dono: "evita-se ter muitos npcs brigando"). Cada ilha é cortada em duas por uma
## linha que passa no meio dela, com uma faixa NEUTRA entre os lados: marinheiro solto só nasce no lado da Marinha, pirata solto só no
## dos piratas. O lado é fixo por ilha (sai do nome dela), então é o mesmo em toda partida e nas duas máquinas do co-op.
## Só vale para o spawn natural: missões, chefes e raids continuam onde o roteiro os põe.
const MARINHA := "marinha"
const PIRATA := "pirata"
const NEUTRA := "neutra"


static func meia_faixa(caixa: Rect2) -> float:
	return clampf(minf(caixa.size.x, caixa.size.y) * 0.08, 12.0, 40.0)


static func rumo_da_marinha(ilha: String) -> Vector2:
	return Vector2.from_angle(float(ilha.hash() % 360) * PI / 180.0)


static func regiao(ilha: String, caixa: Rect2, p: Vector3) -> String:
	var lado := (Vector2(p.x, p.z) - caixa.get_center()).dot(rumo_da_marinha(ilha))
	var faixa := meia_faixa(caixa)
	return MARINHA if lado > faixa else (PIRATA if lado < -faixa else NEUTRA)


static func pode_nascer(faccao: String, ilha: String, caixa: Rect2, p: Vector3) -> bool:
	if faccao == "marinha":
		return regiao(ilha, caixa, p) == MARINHA
	if faccao.begins_with("pirata:"):
		return regiao(ilha, caixa, p) == PIRATA
	return true
