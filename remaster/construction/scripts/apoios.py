"""Mede folga vertical de cada peça em todos os quadros de um intervalo de apoio.

Use Blender em segundo plano. A referência deve ser uma superfície sem
sobreposição vertical. A distância mínima é uma amostra, não uma simulação.
"""
import argparse
import csv
import json
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector


def opcoes(cena):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("saida", type=Path, help="Diretório novo")
    p.add_argument("--piso", required=True, help="Nome exato da malha de apoio")
    p.add_argument("--pecas", nargs="+", required=True, help="Objetos individuais em contato")
    p.add_argument("--quadros", type=int, nargs=2, required=True, metavar=("INICIO", "FIM"))
    p.add_argument("--tolerancia-cm", type=float, required=True)
    p.add_argument("--base-rigida", action="store_true", help="Ignora modificadores das peças")
    p.add_argument("--exigir", action="store_true", help="Falha após salvar se qualquer quadro divergir")
    args = p.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    a, b = args.quadros
    if not cena.frame_start <= a <= b <= cena.frame_end:
        p.error("Intervalo fora da cena ou invertido.")
    if not math.isfinite(args.tolerancia_cm) or args.tolerancia_cm < 0:
        p.error("Tolerância inválida.")
    if len(set(args.pecas + [args.piso])) != len(args.pecas) + 1:
        p.error("O piso e cada peça precisam ter nomes distintos.")
    for nome in [args.piso] + args.pecas:
        ob = cena.objects.get(nome)
        if not ob or ob.type != "MESH" or nome not in bpy.context.view_layer.objects:
            p.error(f"Malha ausente da camada ativa: {nome}")
        if args.base_rigida and nome != args.piso and (ob.data.shape_keys or
                any(m.type in {"ARMATURE", "CLOTH", "MESH_DEFORM", "LATTICE"} for m in ob.modifiers)):
            p.error(f"Use a malha avaliada para {nome}, que pode se deformar.")
    return args


def intervalos(dados, estado):
    saida = []
    for quadro, _, status, *_ in dados:
        if status != estado:
            continue
        if saida and quadro == saida[-1][1] + 1:
            saida[-1][1] = quadro
        else:
            saida.append([quadro, quadro])
    return saida


def medir(objeto, piso, topo, inversa, vertical, fator, op):
    # Compara cada vértice ao piso na mesma coordenada XY, inclusive em rampas.
    # O mínimo entre todos é a penetração máxima ou o ponto de maior aproximação.
    malha = objeto.original.data if op.base_rigida else objeto.data
    matriz = objeto.matrix_world
    menor, fora, indice = math.inf, 0, None
    if not malha.vertices or abs(matriz.to_3x3().determinant()) == 0:
        raise ValueError(f"Malha vazia ou escala nula em {objeto.name}")
    for vertice in malha.vertices:
        v = matriz @ vertice.co
        origem = inversa @ Vector((v.x, v.y, topo))
        acertou, local, *_ = piso.ray_cast(origem, vertical)
        if not acertou:
            fora += 1
            continue
        cm = (v.z - (piso.matrix_world @ local).z) * fator
        if not math.isfinite(cm):
            raise ValueError("Coordenada inválida em " + objeto.name)
        if cm < menor:
            menor, indice = cm, vertice.index
    if indice is None:
        return None, "sem_piso", fora, None
    if menor < -op.tolerancia_cm:
        estado = "penetracao"
    elif menor > op.tolerancia_cm:
        estado = "folga"
    else:
        estado = "contato"
    return menor, estado, fora, indice


def main():
    if not bpy.app.background or not bpy.data.filepath:
        raise RuntimeError("Abra o .blend em segundo plano antes do script.")
    cena = bpy.context.scene
    op = opcoes(cena)
    op.saida.mkdir(parents=True, exist_ok=False)
    cena.render.use_simplify = False
    escala = cena.unit_settings.scale_length if cena.unit_settings.system != "NONE" else 1.0
    resumo = dict(arquivo=bpy.data.filepath, blender=bpy.app.version_string, cena=cena.name,
                  piso=op.piso, quadros=op.quadros, tolerancia_cm=op.tolerancia_cm,
                  base_rigida=op.base_rigida, metros_por_unidade=escala,
                  sistema=cena.unit_settings.system, pecas={})
    series = {nome: [] for nome in op.pecas}
    inicio, fim = op.quadros
    with (op.saida / "apoios.csv").open("x", newline="", encoding="utf-8") as f:
        tabela = csv.writer(f, lineterminator="\n")
        tabela.writerow(["quadro", "peca", "minimo_cm", "estado", "vertices_fora", "vertice_minimo"])
        for q in range(inicio, fim + 1):
            cena.frame_set(q)
            grafo = bpy.context.evaluated_depsgraph_get()
            piso = cena.objects[op.piso].evaluated_get(grafo)
            inversa = piso.matrix_world.inverted()
            vertical = (inversa.to_3x3() @ Vector((0, 0, -1))).normalized()
            topo = max((piso.matrix_world @ Vector(c)).z for c in piso.bound_box) + 1 / escala
            for nome in op.pecas:
                objeto = cena.objects[nome].evaluated_get(grafo)
                cm, estado, fora, indice = medir(objeto, piso, topo, inversa, vertical, 100 * escala, op)
                series[nome].append((q, cm, estado, fora))
                tabela.writerow([q, nome, None if cm is None else round(cm, 5), estado, fora, indice])
    divergencias = False
    for nome, dados in series.items():
        rel = {estado: intervalos(dados, estado) for estado in ("penetracao", "folga", "sem_piso")}
        divergencias |= any(rel.values())
        validos = [(cm, q) for q, cm, *_ in dados if cm is not None]
        for chave, funcao in (("minimo", min), ("maximo", max)):
            if validos:
                valor, quadro = funcao(validos)
                rel[chave] = {"cm": round(valor, 5), "quadro": quadro}
        rel["final_cm"] = dados[-1][1]
        rel["quadros_com_vertices_fora"] = sum(d[3] > 0 for d in dados)
        resumo["pecas"][nome] = rel
        print(nome, rel, flush=True)
    resumo["ha_divergencias"] = divergencias
    (op.saida / "apoios.json").write_text(json.dumps(resumo, indent=2, ensure_ascii=False,
                                                        allow_nan=False) + "\n", encoding="utf-8")
    if op.exigir and divergencias:
        raise RuntimeError("Apoio fora da tolerância. Consulte apoios.json e apoios.csv.")


if __name__ == "__main__":
    main()
