"""Modelos ESTÁTICOS do remaster (barracas, Going Merry, espadas…) → `assets/models/remaster/<nome>.glb`, cada um em UMA malha.
Uso: blender -b --factory-startup -P tools/mine_piece/montar_remaster_estaticos.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import montar_remaster_itens as I

R = I.ORIGEM
B = R / "mercado_fauna_e_bandos/barracas"
LOTE = {f"barraca_{n.split('_', 2)[2]}": B / f"{n}.glb" for n in [
    "01_barraca_comerciante", "02_barraca_padeiro", "03_barraca_ferreiro", "04_barraca_pescador",
    "05_barraca_alimentos", "06_barraca_armas", "07_barraca_navios"]}

for nome, caminho in LOTE.items():
    o = I.carregar(caminho)
    I.exportar(o, nome)
    mn, mx = I.caixa(o)
    print("OK", nome, "tam %.2f x %.2f x %.2f" % tuple(mx - mn), "min_z %.2f" % mn.z)
