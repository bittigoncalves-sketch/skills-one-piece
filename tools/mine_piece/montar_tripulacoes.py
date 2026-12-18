#!/usr/bin/env python3
"""Converte o lote `remaster/tripulacoes` (Codex, 17/12/2026) em corpos animados: 24 piratas, 24 marinheiros e o Morgan.
01–03 da prancha são homens e 04–06 mulheres. Sem o sabre do rig: os básicos lutam de mãos vazias ou de mosquete; o Morgan já traz o machado.
Uso: python3 -I tools/mine_piece/montar_tripulacoes.py [porte]
"""
import subprocess, sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
ENTRADA = RAIZ / 'remaster/tripulacoes'
FERRAMENTA = RAIZ / 'tools/mine_piece/montar_remaster_humanoide.py'
GRUPOS = {'pirate': {'magro': 'piratas_magros', 'gordo': 'piratas_gordos', 'normal': 'piratas_normais', 'capitao': 'capitaes_piratas'},
          'marine': {'magro': 'marinheiros_magros', 'gordo': 'marinheiros_gordos', 'normal': 'marinheiros_normais', 'capitao': 'marinheiros_capitaes'}}


def converter(origem, sexo, nome, abertura=0.0, ombro=0.0):
    rig = RAIZ / f'tools/mine_piece/rig_humanoide_{sexo}.glb'
    subprocess.run([sys.executable, '-I', '-c', 'import sys; sys.path.insert(0, sys.argv[1]); import montar_remaster_humanoide as H; H.main(*sys.argv[2:5], com_sabre=False, abertura=float(sys.argv[5]), ombro=float(sys.argv[6]))',
                    str(FERRAMENTA.parent), str(origem), str(rig), str(RAIZ / f'mapas/modelos/{nome}.glb'), str(abertura), str(ombro)], check=True, stdout=subprocess.DEVNULL)


# Gordos (18/12/2026, pedido do dono: "os braços estão entrando para dentro"): braço mais erguido e ombro mais para fora, saindo da barriga.
BRACOS_DO_GORDO = {'abertura': 0.38, 'ombro': 0.08}


def lote(so=None):          # so: converte apenas esse porte (ex.: "gordo")
    for ficha, tipos in GRUPOS.items():
        for tipo, pasta in tipos.items():
            if so and tipo != so:
                continue
            for n in range(1, 7):
                sexo = 'm' if n <= 3 else 'f'
                converter(ENTRADA / pasta / f'{pasta}_{n:02d}.glb', sexo, f'pi_{ficha}_{sexo}_{tipo}{n}_ref', **(BRACOS_DO_GORDO if tipo == 'gordo' else {}))
    if not so:
        converter(ENTRADA / 'robin_morgan/morgan.glb', 'm', 'pi_morgan_ref', 0.32)      # casaco largo: sem abrir, os braços e o machado somem dentro dele
    print('corpos gerados em mapas/modelos')


if __name__ == '__main__':
    lote(sys.argv[1] if len(sys.argv) > 1 else None)
