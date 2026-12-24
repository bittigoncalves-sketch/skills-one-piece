# -*- coding: utf-8 -*-
"""
Acabamento para corpos que aparecem em BANDO (23/12/2026), depois de `Chefe.gerar()` (chefe_voxel.py). Só reescreve o .glb recém-gerado.

`concluir(chefe, destino, altura, cauda, balanco)`:
 1. cauda (opcional): nós próprios `Cauda1`, `Cauda2`… em cadeia no tronco, com balanço nos clipes de `balanco`;
 2. junta as cores: uma superfície por parte do corpo, a cor vai no vértice (COLOR_0). De ~55 superfícies por corpo para ~13. Braço e perna ficam em
    duas malhas: o jogo (articulacoes.gd) tira a dobradiça da caixa da peça que cruza o meio, e com o pé junto o joelho iria para a ponta do pé;
 3. `altura` em metros: escala na raiz do arquivo, com os clipes juntos (quem tem altura própria na ficha não é escalado pelo jogo).
Sem metal nem brilho por peça: tudo sai com a mesma aspereza.
"""
import math
import os
import struct

from chefe_voxel import ALTURA_DO_RIG, H, bpy, bmesh, Vector
from mathutils import Matrix


def peca_da_cauda(pivo):
    """Mesmo formato de um grupo de `Chefe`, desenhado em coordenadas do corpo; `pivo` é onde a parte dobra."""
    return {"bm": bmesh.new(), "mats": [], "pivo": Vector(pivo)}


def concluir(chefe, destino, altura, cauda=(), balanco=None):
    doc, buf = H.ler(destino)
    k = ALTURA_DO_RIG / chefe._altura_do_corpo()

    def acessor(vals, n, comp, limites=False):
        fmt = {5126: "f", 5125: "I", 5123: "H"}[comp]
        buf.extend(b"\0" * (-len(buf) % 4))
        ini = len(buf)
        for v in vals:
            buf.extend(struct.pack("<%d%s" % (n, fmt), *(v if n > 1 else (v,))))
        doc["bufferViews"].append({"buffer": 0, "byteOffset": ini, "byteLength": len(buf) - ini})
        a = {"bufferView": len(doc["bufferViews"]) - 1, "componentType": comp, "count": len(vals), "type": {1: "SCALAR", 3: "VEC3", 4: "VEC4"}[n]}
        if comp == 5123:
            a["normalized"] = True
        if limites:
            col = list(zip(*vals)) if n > 1 else [vals]
            a["min"], a["max"] = [min(c) for c in col], [max(c) for c in col]
        doc["accessors"].append(a)
        return len(doc["accessors"]) - 1

    # ------------------------------------------------ 1. cauda: cada parte pelo mesmo caminho da arma guardada, em cadeia
    partes = []
    for i, g in enumerate(cauda):
        chefe.arma = {"bm": g["bm"], "mats": g["mats"], "pivo": Vector((0, 0, 0)), "onde": g["pivo"], "giro": Matrix.Identity(3)}
        chefe._prender_arma(doc, buf, k)
        no = len(doc["nodes"]) - 1
        doc["nodes"][no]["name"] = "Cauda%d" % (i + 1)
        if partes:
            tronco = next(n for n in doc["nodes"] if n.get("name") == "torso")
            tronco["children"].remove(no)
            antes, d = doc["nodes"][partes[-1]], (g["pivo"] - cauda[i - 1]["pivo"]) * 0.01 * k
            antes.setdefault("children", []).append(no)
            doc["nodes"][no]["translation"] = [-d.x, d.z, d.y]
        partes.append(no)
    chefe.arma = None
    for a in doc["animations"]:
        graus = (balanco or {}).get(a["name"].replace("_loop", ""))
        if not graus or not partes:
            continue
        dura = max(doc["accessors"][s["input"]]["max"][0] for s in a["samplers"])
        ts = [dura * j / 8 for j in range(9)]
        entrada = acessor(ts, 1, 5126, True)
        for i, no in enumerate(partes):
            qs = []
            for j in range(9):
                f = 2 * math.pi * j / 8 - i * 0.9                    # a ponta vem atrás da base
                y, x = math.radians(graus) * math.sin(f), math.radians(graus * 0.35) * math.cos(f)
                q = (Matrix.Rotation(y, 3, "Y") @ Matrix.Rotation(x, 3, "X")).to_quaternion()
                qs.append((q.x, q.y, q.z, q.w))
            a["samplers"].append({"input": entrada, "output": acessor(qs, 4, 5126), "interpolation": "LINEAR"})
            a["channels"].append({"sampler": len(a["samplers"]) - 1, "target": {"node": no, "path": "rotation"}})

    # ------------------------------------------------ 2. uma superfície por parte
    cor = [[min(65535, max(0, round(c * 65535))) for c in m.get("pbrMetallicRoughness", {}).get("baseColorFactor", (1, 1, 1, 1))] for m in doc["materials"]]
    doc["materials"].append({"name": "Pintura", "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0.0, "roughnessFactor": 0.85}})
    unico = len(doc["materials"]) - 1

    def juntar(prims, nome, serve=None):
        p, n, c, ix = [], [], [], []
        for prim in prims:
            base, pos = len(p), H.le_acessor(doc, buf, prim["attributes"]["POSITION"])
            p += pos
            n += H.le_acessor(doc, buf, prim["attributes"]["NORMAL"])
            c += [cor[prim["material"]]] * len(pos)
            novos = [base + t[0] for t in H.le_acessor(doc, buf, prim["indices"])]
            ix += [i for j in range(0, len(novos), 3) if serve is None or serve(max(p[i][1] for i in novos[j:j + 3])) for i in novos[j:j + 3]]
        usados = {a: b for b, a in enumerate(sorted(set(ix)))}
        p, n, c, ix = [p[i] for i in usados], [n[i] for i in usados], [c[i] for i in usados], [usados[i] for i in ix]
        doc["meshes"].append({"name": nome, "primitives": [{"attributes": {"POSITION": acessor(p, 3, 5126, True), "NORMAL": acessor(n, 3, 5126),
                              "COLOR_0": acessor(c, 4, 5123)}, "indices": acessor(ix, 1, 5125), "material": unico}]})
        return len(doc["meshes"]) - 1

    for pai in list(doc["nodes"]):
        pecas = [i for i in pai.get("children", []) if doc["nodes"][i].get("name", "").startswith("Remaster_")]
        if pecas:
            prims = [q for i in pecas for q in doc["meshes"][doc["nodes"][i]["mesh"]]["primitives"]]
            membro = pai["name"].endswith(("_arm", "_leg"))
            limites = [doc["accessors"][q["attributes"]["POSITION"]] for q in prims]
            meio = (min(a["min"][1] for a in limites) + max(a["max"][1] for a in limites)) / 2
            doc["nodes"][pecas[0]]["mesh"] = juntar(prims, "Corpo_" + pai["name"], (lambda y: y > meio) if membro else None)
            if membro:
                doc["nodes"][pecas[1]]["mesh"] = juntar(prims, "Corpo_%s_ponta" % pai["name"], lambda y: y <= meio)
            pai["children"] = [i for i in pai["children"] if i not in pecas[2 if membro else 1:]]
    for i in partes:
        doc["nodes"][i]["mesh"] = juntar(doc["meshes"][doc["nodes"][i]["mesh"]]["primitives"], doc["nodes"][i]["name"])

    # ------------------------------------------------ 3. altura própria
    raiz = doc["nodes"][doc["scenes"][0]["nodes"][0]]
    raiz["name"], raiz["scale"] = os.path.basename(destino)[:-4], [altura / ALTURA_DO_RIG] * 3
    chefe._largar_orfaos(doc)
    buf = H.podar(doc, buf)
    H.escrever(destino, doc, buf)
    usadas = [doc["meshes"][n["mesh"]] for n in doc["nodes"] if "mesh" in n]
    print("BANDO %s: %d triângulos, %d superfícies, %.2f m, %.2f MB" % (os.path.basename(destino),
          sum(doc["accessors"][p["indices"]]["count"] // 3 for m in usadas for p in m["primitives"]),
          sum(len(m["primitives"]) for m in usadas), altura, os.path.getsize(destino) / 1e6))
