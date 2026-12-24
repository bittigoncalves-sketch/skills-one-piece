# -*- coding: utf-8 -*-
"""
PARTE COMUM dos chefes voxel próprios (23/12/2026; passo a passo em docs/MODELOS_DE_CHEFES.md). Não roda sozinho: cada chefe tem o seu
`tools/blender/<chefe>_visual.py`, que desenha as peças e chama `Chefe.gerar()`. Só Blender em segundo plano.

Desenho: centímetros, +Z para cima, FRENTE = −Y, mão direita do personagem = −X, braços já abaixados, pés em z = 0.
Grupos OBRIGATÓRIOS (o conversor acha as partes do corpo por estes nomes): Quadril, Tronco, Cabeça, Braço (2), Mão (2, dentro do braço), Coxa (2).
Saída: `mapas/modelos/pi_<id>_ref.glb` com os mesmos nós e os mesmos 87 clipes do Arlong e do Krieg (`montar_remaster_humanoide.py` + rig humanoide).
Arma guardada (opcional): uma peça só, solta, no nó `ArmaGuardada`; `src/historia/east_blue/arma_guardada.gd` a põe na mão nos clipes de arma.
"""
import json
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

assert bpy.app.background, "rode com blender -b -P"
RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
sys.path.insert(0, os.path.join(RAIZ, "tools", "mine_piece"))
import montar_remaster_humanoide as H  # noqa: E402

CM = 0.01
ALTURA_DO_RIG = 2.45                    # a do elenco inteiro; o tamanho no jogo é o PORTE do personagem, não o do arquivo
GRUPOS_OBRIGATORIOS = {"Quadril": 1, "Tronco": 1, "Cabeça": 1, "Braço": 2, "Mão": 2, "Coxa": 2}
PARA_O_JOGO = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))      # Blender (frente −Y) → jogo (frente −Z)


class Chefe:
    """`paleta`: nome → "rrggbb" ou ("rrggbb", metalico, aspereza[, emissao])."""

    def __init__(self, ident, paleta, semente=711):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.id, self.paleta, self.rng = ident, paleta, random.Random(semente)
        self.materiais, self.grupos, self.arma = {}, [], None
        self.raiz = self._no(ident, None, (0, 0, 0))

    # ---------------------------------------------------------------- estrutura
    def _no(self, nome, pai, pivo):
        o = bpy.data.objects.new(nome, None)
        bpy.context.scene.collection.objects.link(o)
        g = {"nome": nome, "obj": o, "pivo": Vector(pivo), "bm": bmesh.new(), "mats": []}
        if pai:
            o.parent = pai["obj"]
            o.location = (g["pivo"] - pai["pivo"]) * CM
        self.grupos.append(g)
        return g

    def grupo(self, nome, pivo, pai=None):
        """Peça que gira em torno de `pivo`. Nomes: ver GRUPOS_OBRIGATORIOS; outros nomes seguem o pai."""
        return self._no(nome, pai or self.raiz, pivo)

    def guardada(self, pivo, giro, rolar=0):
        """A arma presa às costas. Desenhe-a em torno da origem: empunhadura em (0,0,0), ponta para a FRENTE (−Y), como fica na mão.
        `giro` a deita nas costas; `rolar` gira em torno do próprio cabo (gancho, lâmina ou gume para o lado visível)."""
        self.arma = {"bm": bmesh.new(), "mats": [], "pivo": Vector((0, 0, 0)), "onde": Vector(pivo), 
                     "giro": Euler([math.radians(a) for a in giro], "XYZ").to_matrix() @ Matrix.Rotation(math.radians(rolar), 3, "Y")}
        return self.arma

    def _material(self, nome):
        if nome not in self.materiais:
            v = self.paleta[nome]
            cor, metal, aspero, emite = (tuple(v) + (0.0, 0.75, 0.0)[len(v) - 1:]) if isinstance(v, tuple) else (v, 0.0, 0.75, 0.0)
            rgba = tuple(((c / 255 + 0.055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in bytes.fromhex(cor)) + (1.0,)
            m = bpy.data.materials.new(nome)
            m.use_nodes = True
            b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            b.inputs["Base Color"].default_value = rgba
            b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value = metal, aspero
            if emite:
                b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = rgba, emite
            self.materiais[nome] = m
        return self.materiais[nome]

    # ---------------------------------------------------------------- peças
    def caixa(self, g, cor, centro, tam, chanfro=0.7, giro=(0, 0, 0), topo=(1, 1), desl=(0, 0)):
        """Caixa em cm. `topo`: largura/profundidade da face de cima em relação à de baixo; `desl`: quanto ela anda; `giro` em graus.
        Peça miúda (pelo, letra, fivela): chanfro 0, que custa 12 triângulos em vez de 44."""
        w, d, h = (t / 2 for t in tam)
        r = Euler([math.radians(a) for a in giro], "XYZ").to_matrix()
        pts = [(x * w, y * d, -h) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        pts += [(x * w * topo[0] + desl[0], y * d * topo[1] + desl[1], h) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        bm = bmesh.new()
        v = [bm.verts.new((Vector(centro) + r @ Vector(p) - g["pivo"]) * CM) for p in pts]
        for f in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            bm.faces.new([v[i] for i in f])
        if chanfro > 0:
            bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(chanfro, min(tam) * 0.3) * CM, segments=1, affect="EDGES")
        if cor not in g["mats"]:
            g["mats"].append(cor)
        for f in bm.faces:
            f.material_index, f.smooth = g["mats"].index(cor), False
        m = bpy.data.meshes.new("t")
        bm.to_mesh(m)
        bm.free()
        g["bm"].from_mesh(m)
        bpy.data.meshes.remove(m)

    def bastao(self, g, cor, a, b, grossura, chanfro=0.4):
        """Barra quadrada do ponto `a` ao ponto `b`."""
        a, b = Vector(a), Vector(b)
        e = (b - a).to_track_quat("Z", "Y").to_euler("XYZ")
        self.caixa(g, cor, (a + b) / 2, (grossura, grossura, (b - a).length), chanfro, [math.degrees(x) for x in e])

    def pelo(self, g, cores, pontos, tam, passo, solto=0.18):
        """Tufos irregulares ao longo da linha `pontos` (gola, punho, barra). A semente fixa repete o mesmo desenho."""
        for a, b in zip(pontos, pontos[1:]):
            a, b = Vector(a), Vector(b)
            n = max(1, round((b - a).length / passo))
            for i in range(n):
                c = a.lerp(b, (i + 0.5) / n)
                s = [t * self.rng.uniform(1 - solto, 1 + solto) for t in tam]
                self.caixa(g, self.rng.choice(cores), c + Vector([self.rng.uniform(-1, 1) * tam[0] * solto * 0.6 for _ in range(3)]), s, 0,
                           [self.rng.uniform(-14, 14) for _ in range(3)])

    def desenho(self, g, cor, linhas, centro, pixel, prof=0.8, nas_costas=True):
        """Bitmap de texto ('#' = pixel) em relevo. Nas costas é lido por quem olha de trás."""
        larg, alt = max(map(len, linhas)), len(linhas)
        s = -1 if nas_costas else 1
        for j, linha in enumerate(linhas):
            i = 0
            while i < len(linha):
                fim = i
                while fim < len(linha) and linha[fim] == "#":
                    fim += 1
                if fim > i:                                  # uma caixa por trecho, não por pixel
                    self.caixa(g, cor, (centro[0] + s * ((i + fim) / 2 - larg / 2) * pixel, centro[1], centro[2] + (alt / 2 - j - 0.5) * pixel),
                               ((fim - i) * pixel, prof, pixel), 0)
                i = max(fim, i + 1)

    # ---------------------------------------------------------------- corpo humano pronto (o Smoker desenha o dele; os seguintes partem daqui)
    def curva(self, g, cor, pontos, grossuras, chanfro=0.5):
        """Barras seguidas que afinam (gancho, pescoço de cisne). Cada junta leva um cubo, para não abrir fresta na dobra."""
        for i, (a, b) in enumerate(zip(pontos, pontos[1:])):
            self.bastao(g, cor, a, b, (grossuras[i] + grossuras[i + 1]) / 2, chanfro)
            if i:
                self.caixa(g, cor, a, (grossuras[i] * 0.96,) * 3, chanfro)

    def rosto(self, h, pele, sombra, iris, sobrancelha, olho="Olho", pupila="Pupila", ruga=-8, sobe=0.0):
        """Crânio 30×29 cm, queixo, nariz, orelhas, olhos e pálpebras. Topo do crânio em z = 196; frente em y = −14,5."""
        cx = self.caixa
        cx(h, pele, (0, 0, 181), (30, 29, 30), 1.4)
        cx(h, pele, (0, -0.6, 168.5), (26, 28, 9), 1.4, topo=(1.1, 1.02))
        cx(h, pele, (0, -16.0, 178.5), (5, 4.4, 8.5), 0.9, topo=(0.7, 0.6), desl=(0, 1.0))
        for s in (-1, 1):
            cx(h, pele, (s * 16, 1.5, 180), (3.4, 6.5, 8.5), 0.8)
            cx(h, sombra, (s * 17.6, 1, 180), (0.8, 3, 4.5), 0)
            cx(h, olho, (s * 7.2, -14.7, 183), (8.4, 1.2, 4.6), 0)
            cx(h, iris, (s * 6.5, -15.2, 183), (4.0, 1.0, 4.6), 0)
            cx(h, pupila, (s * 6.4, -15.6, 183), (2.0, 0.8, 2.6), 0)
            cx(h, sombra, (s * 7.4, -15.3, 185.9), (9.6, 2.0, 1.8), 0, (0, s * ruga, 0))
            if sobrancelha:
                cx(h, sobrancelha, (s * 8.0, -15.6, 189.0 + sobe), (11.0, 2.4, 2.8), 0.5, (0, s * (ruga - 5), 0))

    def mao(self, b, s, pele, centro=(43, 92), nos=None):
        """Mão fechada de quatro dedos. `s`: −1 direita, 1 esquerda; `centro`: x do punho e z do pulso."""
        x, z = centro
        m = self.grupo("Mão", (s * x, 0, z), b)
        self.caixa(m, pele, (s * x, -0.5, z - 9), (13, 17, 14), 1.1)
        for k in range(4):
            self.caixa(m, pele, (s * x, -7.0 + k * 4.4, z - 18.5), (11.5, 4.1, 9), 0.7)
            if nos:
                self.caixa(m, nos, (s * (x + 6.4), -7.0 + k * 4.4, z - 14), (1.2, 3.2, 2.6), 0)
        self.caixa(m, pele, (s * (x - 7.4), -6.5, z - 12), (4.4, 5.2, 11), 0.8, (0, s * -10, 0))
        return m

    # ---------------------------------------------------------------- saída
    def gerar(self, sexo="m", altura=ALTURA_DO_RIG):
        """Monta as malhas, passa pelo conversor do elenco e grava `mapas/modelos/pi_<id>_ref.glb`. Devolve o caminho."""
        contagem = {}
        for g in self.grupos:
            contagem[g["nome"]] = contagem.get(g["nome"], 0) + 1
        for nome, n in GRUPOS_OBRIGATORIOS.items():
            assert contagem.get(nome) == n, "grupo %s: %s, esperado %d" % (nome, contagem.get(nome), n)
        for g in self.grupos:
            if g["bm"].verts:
                o = bpy.data.objects.new(g["nome"] + " malha", self._malha(g))
                bpy.context.scene.collection.objects.link(o)
                o.parent = g["obj"]
        bpy.context.view_layer.update()
        cru = os.path.join(bpy.app.tempdir, self.id + ".glb")
        bpy.ops.export_scene.gltf(filepath=cru, export_format="GLB", export_animations=False)
        destino = os.path.join(RAIZ, "mapas", "modelos", "pi_%s_ref.glb" % self.id)
        H.main(cru, os.path.join(RAIZ, "tools", "mine_piece", "rig_humanoide_%s.glb" % sexo), destino, altura, com_sabre=False, abertura=math.pi / 2)
        doc, buf = H.ler(destino)
        if self.arma:
            self._prender_arma(doc, buf, altura / self._altura_do_corpo())
        self._largar_orfaos(doc)
        buf = H.podar(doc, buf)
        H.escrever(destino, doc, buf)
        tri = sum(doc["accessors"][p["indices"]]["count"] // 3 for m in doc["meshes"] for p in m["primitives"])
        print("CHEFE %s: %d triângulos, %d superfícies, %d clipes, %.2f MB" % (os.path.basename(destino), tri,
              sum(len(m["primitives"]) for m in doc["meshes"]), len(doc["animations"]), os.path.getsize(destino) / 1e6))
        return destino

    def _malha(self, g):
        m = bpy.data.meshes.new(g.get("nome", "arma"))
        g["bm"].to_mesh(m)
        for cor in g["mats"]:
            m.materials.append(self._material(cor))
        return m

    def _altura_do_corpo(self):
        zs = [(o.matrix_world @ v.co).z for o in bpy.context.scene.objects if o.type == "MESH" for v in o.data.vertices]
        return max(zs) - min(zs)

    def _prender_arma(self, doc, buf, k):
        """A arma entra com malha própria no espaço da mão e o nó a põe nas costas."""
        nos = {n.get("name"): n for n in doc["nodes"]}
        malha = self._malha(self.arma)
        malha.calc_loop_triangles()
        indice = {m["name"]: i for i, m in enumerate(doc["materials"])}

        def acessor(vals, tipo, comp):
            import struct
            f = "<" + ("f" * 3 if tipo == "VEC3" else "I")
            dados = b"".join(struct.pack(f, *(v if tipo == "VEC3" else (v,))) for v in vals)
            buf.extend(b"\0" * (-len(buf) % 4))
            doc["bufferViews"].append({"buffer": 0, "byteOffset": len(buf), "byteLength": len(dados)})
            buf.extend(dados)
            a = {"bufferView": len(doc["bufferViews"]) - 1, "componentType": comp, "count": len(vals), "type": tipo}
            if tipo == "VEC3":
                a["min"], a["max"] = [min(v[e] for v in vals) for e in range(3)], [max(v[e] for v in vals) for e in range(3)]
            doc["accessors"].append(a)
            return len(doc["accessors"]) - 1

        prims = []
        for s, cor in enumerate(self.arma["mats"]):
            if cor not in indice:
                cor_mat = self._material(cor)
                b = next(n for n in cor_mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
                doc["materials"].append({"name": cor, "pbrMetallicRoughness": {"baseColorFactor": list(b.inputs["Base Color"].default_value),
                                         "metallicFactor": b.inputs["Metallic"].default_value, "roughnessFactor": b.inputs["Roughness"].default_value}})
                indice[cor] = len(doc["materials"]) - 1
            pos, nor = [], []
            for t in malha.loop_triangles:
                if t.material_index == s:
                    n = tuple(PARA_O_JOGO @ t.normal)
                    pos += [tuple(PARA_O_JOGO @ malha.vertices[v].co * k) for v in t.vertices]
                    nor += [n] * 3
            prims.append({"attributes": {"POSITION": acessor(pos, "VEC3", 5126), "NORMAL": acessor(nor, "VEC3", 5126)},
                          "indices": acessor(list(range(len(pos))), "SCALAR", 5125), "material": indice[cor]})
        doc["meshes"].append({"name": "ArmaGuardada", "primitives": prims})
        q = (PARA_O_JOGO @ self.arma["giro"] @ PARA_O_JOGO.transposed()).to_quaternion()
        t = PARA_O_JOGO @ (self.arma["onde"] * CM) * k
        base = [a + b for a, b in zip(nos["body"]["translation"], nos["torso"]["translation"])]
        doc["nodes"].append({"name": "ArmaGuardada", "mesh": len(doc["meshes"]) - 1, "rotation": [q.x, q.y, q.z, q.w],
                             "translation": [a - b for a, b in zip(t, base)]})
        nos["torso"].setdefault("children", []).append(len(doc["nodes"]) - 1)

    @staticmethod
    def _largar_orfaos(doc):
        """O rig traz as peças do pirata antigo soltas: fora da cena, mas ainda no arquivo."""
        usados, pilha = set(), list(doc["scenes"][doc.get("scene", 0)]["nodes"])
        while pilha:
            i = pilha.pop()
            usados.add(i)
            pilha += doc["nodes"][i].get("children", [])
        novo = {a: b for b, a in enumerate(sorted(usados))}
        doc["nodes"] = [doc["nodes"][a] for a in sorted(usados)]
        for n in doc["nodes"]:
            if "children" in n:
                n["children"] = [novo[c] for c in n["children"]]
        for s in doc["scenes"]:
            s["nodes"] = [novo[c] for c in s["nodes"]]
        for a in doc["animations"]:
            a["channels"] = [c for c in a["channels"] if c["target"]["node"] in novo]
            for c in a["channels"]:
                c["target"]["node"] = novo[c["target"]["node"]]
