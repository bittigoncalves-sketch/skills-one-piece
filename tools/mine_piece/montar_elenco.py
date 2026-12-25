#!/usr/bin/env python3
"""Converte o elenco nomeado do Codex (bandos, Koby/Usopp/Sanji e Robin), em pose T e sem esqueleto, em corpos animados `pi_<nome>_ref.glb`.
Uso: python3 -I tools/mine_piece/montar_elenco.py
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from montar_tripulacoes import converter, RAIZ

B = RAIZ / 'remaster/bandos_e_espadas'
ELENCO = {
    'bando_do_arlong': {'arlong': 'm', 'chew': 'm', 'hatchan': 'm', 'kuroobi': 'm'},
    'arlong_secundarios': {'kaneshiro': 'm', 'pisaro': 'm', 'shioyaki': 'm', 'take': 'm'},
    'bando_do_buggy': {'mohji': 'm', 'cabaji': 'm', 'alvida': 'f'},
    'buggy_secundarios': {'buggy_secundario_01': 'm', 'buggy_secundario_02': 'm', 'buggy_secundario_03': 'm'},
    'koby_usopp_sanji': {'koby': 'm', 'usopp': 'm', 'sanji': 'm'},
}

for pasta, nomes in ELENCO.items():
    for nome, sexo in nomes.items():
        converter(B / pasta / f'{nome}.glb', sexo, f'pi_{nome}_ref')
        print(nome)
converter(RAIZ / 'remaster/tripulacoes/robin_morgan/nico_robin.glb', 'f', 'pi_robin_ref')
print('robin')
