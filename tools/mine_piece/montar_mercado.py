#!/usr/bin/env python3
"""Lojistas do lote "mercado, fauna e bandos" do Codex (17/12/2026), em pose T e sem esqueleto, em corpos animados `pi_<nome>_ref.glb`.
Uso: python3 -I tools/mine_piece/montar_mercado.py
"""
from pathlib import Path
import math
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from montar_tripulacoes import converter, RAIZ

B = RAIZ / 'remaster/mercado_fauna_e_bandos'
LOJISTAS = {
    'vendedores/01_pescador': ('m', 'loja_pescador'),
    'vendedores/02_vendedor_de_navios': ('m', 'loja_navios'),
    'vendedores/03_vendedora_de_alimentos': ('f', 'loja_alimentos'),
    'vendedores/04_comerciante': ('m', 'loja_comerciante'),
    'oficios/01_padeiro': ('m', 'loja_padeiro'),
    'oficios/02_ferreiro': ('m', 'loja_ferreiro'),
    'oficios/03_vendedora_de_armas': ('f', 'loja_armas'),
}

for origem, (sexo, nome) in LOJISTAS.items():
    converter(B / f'{origem}.glb', sexo, f'pi_{nome}_ref', math.pi / 2)    # já vêm de braços abaixados: sem o giro da pose T
    print(nome)
