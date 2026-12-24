#!/usr/bin/env python3
"""Inventário medido das juntas: para cada modelo de criatura (GLB), que nós/ossos GIRAM em cada tipo de clipe (graus).
Lê só o GLB (não precisa do Godot). Uso: python3 -I tools/medir_articulacoes.py [id ...]"""
import json, math, struct, sys, glob, os

TIPOS = {"idle": ["idle", "descanso"], "andar": ["walk", "caminhada", "swim", "fly", "flapping", "trot"],
         "correr": ["sprint", "run", "gallop"], "atacar": ["punch_right", "punch", "attack", "ataque", "bite"],
         "morrer": ["death", "morte", "die"]}


def ler(p):
    with open(p, "rb") as f:
        f.read(12)
        n, _ = struct.unpack("<II", f.read(8))
        j = json.loads(f.read(n))
        resto = f.read()
    return j, resto[8:]


def quats(j, bin_, acc):
    a = j["accessors"][acc]
    v = j["bufferViews"][a["bufferView"]]
    ini = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    fmt, tam, div = {5126: ("f", 4, 1), 5122: ("h", 2, 32767), 5120: ("b", 1, 127)}[a["componentType"]]
    passo = v.get("byteStride", 4 * tam)
    return [[x / div for x in struct.unpack_from("<4" + fmt, bin_, ini + i * passo)] for i in range(a["count"])]


def amplitude(qs):
    m = 0.0
    for q in qs:
        d = abs(sum(x * y for x, y in zip(q, qs[0])))
        m = max(m, 2 * math.degrees(math.acos(min(1.0, d))))
    return m


def clipe(nomes, chaves):
    for c in chaves:
        for nota in (lambda n: n == c or n.endswith("_" + c) or n == c + "_loop", lambda n: n.startswith(c), lambda n: c in n):
            for i, n in enumerate(nomes):
                if nota(n.split("|")[-1].lower()):
                    return i
    return None


def medir(p):
    j, b = ler(p)
    nos = [n.get("name", "") for n in j.get("nodes", [])]
    anims = j.get("animations", [])
    nomes = [a.get("name", "") for a in anims]
    saida = {"esqueleto": bool(j.get("skins")), "nos": nos, "clipes": len(anims), "tipos": {}}
    for tipo, chaves in TIPOS.items():
        i = clipe(nomes, chaves)
        if i is None:
            continue
        graus = {}
        for ch in anims[i]["channels"]:
            if ch["target"]["path"] != "rotation":
                continue
            amp = amplitude(quats(j, b, anims[i]["samplers"][ch["sampler"]]["output"]))
            if amp > 1.0:
                graus[nos[ch["target"]["node"]]] = round(amp)
        saida["tipos"][tipo] = graus
    return saida


def modelos():
    cat = json.load(open("mapas/modelos/catalogo.json"))
    quer = {"animais", "inimigos", "pets", "boss", "bestas_do_mar", "npcs", "montarias"}
    ps = {"mapas/modelos/" + m["arquivo"] for m in cat["modelos"] if quer & set(m.get("categorias", []))}
    ps |= set(glob.glob("mapas/modelos/pi_*.glb"))
    for d in ("jabra", "lucci", "pets"):
        ps |= set(glob.glob("assets/models/%s/*.glb" % d))
    return sorted(x for x in ps if x.endswith(".glb") and os.path.exists(x))


if __name__ == "__main__":
    for p in modelos():
        i = os.path.basename(p)[:-4]
        if len(sys.argv) > 1 and i not in sys.argv[1:]:
            continue
        print(i, json.dumps(medir(p), ensure_ascii=False))
