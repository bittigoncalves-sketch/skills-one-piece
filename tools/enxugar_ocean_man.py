#!/usr/bin/env python3
"""GLB de jogo do Stand OCEAN MAN a partir de `art_src/ocean_man/ocean_man.glb` (só leitura): tira o capitão (fica a raiz dele, que dá o avanço
do F e do G), funde as peças paradas do Stand por junta (menos draw calls), remove pistas que não mexem em nada e reduz as texturas a 512 px.
Uso (da raiz): python3 tools/enxugar_ocean_man.py"""
import io, json, struct
from pathlib import Path
import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
ORIGEM = RAIZ / "art_src/ocean_man/ocean_man.glb"
SAIDA = RAIZ / "assets/models/stands/ocean_man.glb"
TIPOS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
LARGURA = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}

dados = ORIGEM.read_bytes()
tam = struct.unpack("<I", dados[12:16])[0]
j = json.loads(dados[20:20 + tam])
bin_ = dados[28 + tam:]
nos = j["nodes"]


def ler(i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    k, tipo = LARGURA[a["type"]], TIPOS[a["componentType"]]
    passo = v.get("byteStride", k * tipo().itemsize)
    ini = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    if passo == k * tipo().itemsize:
        return np.frombuffer(bin_, tipo, a["count"] * k, ini).reshape(a["count"], k).copy()
    return np.stack([np.frombuffer(bin_, tipo, k, ini + passo * q) for q in range(a["count"])])


saida_bin = bytearray()
acessores, vistas = [], []


def vista(b, alvo=None):
    while len(saida_bin) % 4:
        saida_bin.append(0)
    v = {"buffer": 0, "byteOffset": len(saida_bin), "byteLength": len(b)}
    if alvo:
        v["target"] = alvo
    saida_bin.extend(b)
    vistas.append(v)
    return len(vistas) - 1


def acessor(arr, tipo, comp, alvo=None, limites=False, normalizado=False):
    arr = np.ascontiguousarray(arr, TIPOS[comp])
    a = {"bufferView": vista(arr.tobytes(), alvo), "componentType": comp, "type": tipo, "count": arr.size // LARGURA[tipo]}
    if normalizado:
        a["normalized"] = True
    if limites:
        m = arr.reshape(-1, LARGURA[tipo])
        a["min"], a["max"] = m.min(0).tolist(), m.max(0).tolist()
    acessores.append(a)
    return len(acessores) - 1


nome_no = {n["name"]: i for i, n in enumerate(nos)}
capitao, stand = nome_no["Leme capitao"], nome_no["Leme guardiao"]


def descendentes(i):
    for c in nos[i].get("children", []):
        yield c
        yield from descendentes(c)


fora = set(descendentes(capitao))
nos[capitao].pop("children", None)
pai = {c: i for i, n in enumerate(nos) for c in n.get("children", [])}

# pistas que repetem o repouso em TODOS os clipes não dizem nada
REPOUSO = {"translation": [0, 0, 0], "rotation": [0, 0, 0, 1], "scale": [1, 1, 1]}
mexe = set()
for an in j["animations"]:
    for c in an["channels"]:
        no, caminho = c["target"]["node"], c["target"]["path"]
        s = an["samplers"][c["sampler"]]
        if caminho == "weights" or s.get("interpolation") == "CUBICSPLINE":
            mexe.add((no, caminho))
        elif not np.allclose(ler(s["output"]), nos[no].get(caminho, REPOUSO[caminho]), atol=1e-4):
            mexe.add((no, caminho))
animados = {no for no, _ in mexe}


def matriz(n):
    t, r, s = n.get("translation", [0, 0, 0]), n.get("rotation", [0, 0, 0, 1]), n.get("scale", [1, 1, 1])
    x, y, z, w = r
    rot = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                    [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                    [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
    return rot @ np.diag(s), np.array(t)


# funde as folhas paradas do Stand na junta de cima: {junta: [folhas]}
fundir = {}
for i in [stand, *descendentes(stand)]:
    n = nos[i]
    if "mesh" in n and "children" not in n and i not in animados and "skin" not in n \
            and all("targets" not in p and p.get("mode", 4) == 4 for p in j["meshes"][n["mesh"]]["primitives"]):
        fundir.setdefault(pai[i], []).append(i)

malhas = []
feitas = {}


def copiar_primitiva(p):
    q = dict(p)
    q["attributes"] = {}
    for nome, ai in p["attributes"].items():
        a = j["accessors"][ai]
        q["attributes"][nome] = acessor(ler(ai), a["type"], a["componentType"], 34962, nome == "POSITION", a.get("normalized", False))
    if "indices" in p:
        q["indices"] = acessor(ler(p["indices"]), "SCALAR", j["accessors"][p["indices"]]["componentType"], 34963)
    if "targets" in p:
        q["targets"] = [{nome: acessor(ler(ai), j["accessors"][ai]["type"], 5126, None, nome == "POSITION") for nome, ai in t.items()} for t in p["targets"]]
    return q


def malha(mi):
    if mi not in feitas:
        m = dict(j["meshes"][mi])
        m["primitives"] = [copiar_primitiva(p) for p in m["primitives"]]
        feitas[mi] = len(malhas)
        malhas.append(m)
    return feitas[mi]


fundidas = set()
for junta, folhas in fundir.items():
    grupos = {}
    for f in folhas:
        m, t = matriz(nos[f])
        for p in j["meshes"][nos[f]["mesh"]]["primitives"]:
            attrs = tuple(sorted(a for a in p["attributes"] if a in ("POSITION", "NORMAL", "TEXCOORD_0", "COLOR_0")))
            g = grupos.setdefault((p.get("material"), attrs), {"n": 0, "i": [], **{a: [] for a in attrs}})
            qtd = None
            for a in attrs:
                v = ler(p["attributes"][a])
                ac = j["accessors"][p["attributes"][a]]
                if v.dtype != np.float32:
                    v = v.astype(np.float32) / (np.iinfo(v.dtype).max if ac.get("normalized") else 1)
                if a == "POSITION":
                    v = v @ m.T + t
                elif a == "NORMAL":
                    v = v @ np.linalg.inv(m)
                    v /= np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-8)
                g[a].append(v.astype(np.float32))
                qtd = len(v)
            ind = ler(p["indices"]).ravel().astype(np.uint32) if "indices" in p else np.arange(qtd, dtype=np.uint32)
            if np.linalg.det(m) < 0:
                ind = ind.reshape(-1, 3)[:, ::-1].ravel()
            g["i"].append(ind + g["n"])
            g["n"] += qtd
        fundidas.add(f)
    prims = []
    for (mat, attrs), g in grupos.items():
        p = {"attributes": {}, "indices": acessor(np.concatenate(g["i"]), "SCALAR", 5125, 34963)}
        if mat is not None:
            p["material"] = mat
        for a in attrs:
            v = np.concatenate(g[a])
            tipo = {2: "VEC2", 3: "VEC3", 4: "VEC4"}[v.shape[1]]
            p["attributes"][a] = acessor(v, tipo, 5126, 34962, a == "POSITION")
        prims.append(p)
    malhas.append({"name": "Fundido " + nos[junta]["name"], "primitives": prims})
    nos.append({"name": "Fundido " + nos[junta]["name"], "mesh_novo": len(malhas) - 1})
    nos[junta].setdefault("children", []).append(len(nos) - 1)

fora |= fundidas
vivos = [i for i in range(len(nos)) if i not in fora]
novo = {v: k for k, v in enumerate(vivos)}
novos_nos = []
for i in vivos:
    n = dict(nos[i])
    n.pop("skin", None)
    if "mesh_novo" in n:
        n["mesh"] = n.pop("mesh_novo")
    elif "mesh" in n:
        n["mesh"] = malha(n["mesh"])
    if "children" in n:
        n["children"] = [novo[c] for c in n["children"] if c in novo]
        if not n["children"]:
            del n["children"]
    novos_nos.append(n)

anims = []
for an in j["animations"]:
    fim = max(j["accessors"][s["input"]]["max"][0] for s in an["samplers"])
    canais, samplers, tempos = [], [], {}
    for c in an["channels"]:
        no, caminho = c["target"]["node"], c["target"]["path"]
        if no not in novo or (no, caminho) not in mexe:
            continue
        s = an["samplers"][c["sampler"]]
        t, v = ler(s["input"]).ravel(), ler(s["output"])
        a = j["accessors"][s["output"]]
        interp = s.get("interpolation", "LINEAR")
        if caminho != "weights" and interp != "CUBICSPLINE" and np.allclose(v, v[0], atol=1e-5):
            t, v = np.array([0.0, fim], np.float32), np.stack([v[0], v[0]])
        chave = t.tobytes()
        if chave not in tempos:
            tempos[chave] = acessor(t, "SCALAR", 5126, limites=True)
        samplers.append({"input": tempos[chave], "output": acessor(v, a["type"], a["componentType"], normalizado=a.get("normalized", False)), "interpolation": interp})
        canais.append({"sampler": len(samplers) - 1, "target": {"node": novo[no], "path": caminho}})
    anims.append({"name": an["name"], "channels": canais, "samplers": samplers})

# materiais / texturas / imagens usados
usados = sorted({p["material"] for m in malhas for p in m["primitives"] if "material" in p})
mapa_mat = {v: k for k, v in enumerate(usados)}
for m in malhas:
    for p in m["primitives"]:
        if "material" in p:
            p["material"] = mapa_mat[p["material"]]
materiais = [j["materials"][i] for i in usados]
texturas, imagens, mapa_tex, mapa_img = [], [], {}, {}


def trocar(obj):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k.endswith("Texture") and isinstance(v, dict) and "index" in v:
                t = v["index"]
                if t not in mapa_tex:
                    tex = dict(j["textures"][t])
                    fonte = tex["source"]
                    if fonte not in mapa_img:
                        img = j["images"][fonte]
                        bv = j["bufferViews"][img["bufferView"]]
                        bruto = bin_[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]
                        im = Image.open(io.BytesIO(bruto))
                        if max(im.size) > 512:
                            im.thumbnail((512, 512), Image.LANCZOS)
                            b = io.BytesIO()
                            im.save(b, "PNG", optimize=True)
                            bruto = b.getvalue()
                        mapa_img[fonte] = len(imagens)
                        imagens.append({"name": img.get("name", "t%d" % fonte), "mimeType": img["mimeType"], "bufferView": vista(bruto)})
                    tex["source"] = mapa_img[fonte]
                    mapa_tex[t] = len(texturas)
                    texturas.append(tex)
                v["index"] = mapa_tex[t]
            else:
                trocar(v)
    elif isinstance(obj, list):
        for v in obj:
            trocar(v)


trocar(materiais)

g = {k: v for k, v in j.items() if k in ("asset", "extensionsUsed", "extensionsRequired", "samplers", "scene")}
g.update(nodes=novos_nos, meshes=malhas, materials=materiais, textures=texturas, images=imagens, animations=anims,
         accessors=acessores, bufferViews=vistas, buffers=[{"byteLength": len(saida_bin)}],
         scenes=[{"nodes": [novo[i] for i in j["scenes"][0]["nodes"] if i in novo]}])
texto = json.dumps(g, separators=(",", ":"), ensure_ascii=False).encode()
texto += b" " * (-len(texto) % 4)
saida_bin += b"\0" * (-len(saida_bin) % 4)
SAIDA.parent.mkdir(parents=True, exist_ok=True)
SAIDA.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(texto) + len(saida_bin)) + struct.pack("<I4s", len(texto), b"JSON") + texto
                  + struct.pack("<I4s", len(saida_bin), b"BIN\0") + bytes(saida_bin))
print(SAIDA, "%.1f MB" % (SAIDA.stat().st_size / 1e6), "nós", len(novos_nos), "malhas", len(malhas), "peças do Stand fundidas", len(fundidas))
