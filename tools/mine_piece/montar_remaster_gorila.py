"""Rei Gorila do Codex (18/12/2026) com os 12 clipes que o `CombateGorila` usa.

Uso: blender -b --factory-startup -P tools/mine_piece/montar_remaster_gorila.py

Do Codex: repouso, terremoto (soco no chão), arremesso de rocha e pulo, no ritmo que põe o CONTATO no instante que o combate espera.
Retransferidos do gorila anterior: os outros 8 (andar, correr, investida, giro, fúria, rugido, golpe levado, morte), pela rotação de cada junta.
Sem as malhas de efeito (o jogo tem os próprios avisos e a própria rocha). Saída: `assets/models/remaster/fauna_gorila_rei.glb`.
"""
import math
from pathlib import Path

import bpy
from mathutils import Matrix, Quaternion, Vector

RAIZ = Path(__file__).resolve().parents[2]
NOVO = RAIZ / "remaster/rei_gorila/rei_gorila.glb"
VELHO = RAIZ / "mapas/modelos/gorila_rei.glb"
SAIDA = RAIZ / "assets/models/remaster/fauna_gorila_rei.glb"
FPS = 60
OSSOS = {"hips": "Quadril", "chest": "Torax", "head": "Cabeca", "jaw": "Mandibula",
         "upper_arm_L": "BracoE", "forearm_L": "AntebracoE", "fist_L": "PunhoE",
         "upper_arm_R": "BracoD", "forearm_R": "AntebracoD", "fist_R": "PunhoD",
         "thigh_L": "CoxaE", "shin_L": "CanelaE", "foot_L": "PeE", "thigh_R": "CoxaD", "shin_R": "CanelaD", "foot_R": "PeD"}
# nome no jogo: (clipe do Codex, contato no Codex em s, contato que o combate espera em s)
DO_CODEX = {"idle": ("A_Repouso", 1.0, 1.0), "soco_chao": ("T_Terremoto", 68 / 60, 21 / 24),
            "arremesso": ("R_Lancamento_de_Rocha", 57 / 60, 26 / 24), "pulo_esmagar": ("P_Pulo", 86 / 60, 30 / 24)}


def importar(caminho):
    antes_o, antes_a = set(bpy.context.scene.objects), set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=str(caminho))
    return ([o for o in bpy.context.scene.objects if o not in antes_o],
            {a.name: a for a in bpy.data.actions if a not in antes_a})


def usar(rig, acao):
    dados = rig.animation_data or rig.animation_data_create()
    dados.action = None
    for t in list(dados.nla_tracks):
        dados.nla_tracks.remove(t)
    for p in rig.pose.bones:
        p.matrix_basis = Matrix.Identity(4)
    dados.action = acao
    if acao is not None and getattr(acao, "slots", None):
        dados.action_slot = acao.slots[0]


def quadro(t):
    bpy.context.scene.frame_set(int(t * FPS), subframe=(t * FPS) % 1.0)


def altura(objs):
    bpy.context.view_layer.update()
    zs = [(o.matrix_world @ Vector(c)).z for o in objs if o.type == "MESH" for c in o.bound_box]
    return max(zs) - min(zs), min(zs)


def mover(rig, mundo_do_rig, osso, lugar):
    m = mundo_do_rig @ osso.matrix
    m.translation = lugar
    osso.matrix = mundo_do_rig.inverted() @ m
    bpy.context.view_layer.update()


def mais_baixo(objs):
    deps = bpy.context.evaluated_depsgraph_get()
    z = 1e9
    for o in objs:
        if o.type == "MESH":
            ev = o.evaluated_get(deps)
            z = min(z, min((ev.matrix_world @ v.co).z for v in ev.data.vertices))
    return z


def separar_olhos(rosto):
    """O `CombateGorila` acende na fúria as malhas "Olhos*": são as faces douradas do rosto ABAIXO da coroa."""
    dourado = next(i for i, m in enumerate(rosto.data.materials) if m.name.startswith("ouro"))
    bpy.ops.object.select_all(action="DESELECT")
    rosto.select_set(True)
    bpy.context.view_layer.objects.active = rosto
    for p in rosto.data.polygons:
        p.select = p.material_index == dourado and (rosto.matrix_world @ p.center).z < 4.0
    n = sum(p.select for p in rosto.data.polygons)
    assert n, "olhos não encontrados"
    for v in rosto.data.vertices:
        v.select = False
    for e in rosto.data.edges:
        e.select = False
    for p in rosto.data.polygons:
        if p.select:
            for v in p.vertices:
                rosto.data.vertices[v].select = True
            for k in p.edge_keys:
                rosto.data.edges[rosto.data.edge_keys.index(k)].select = True
    bpy.context.tool_settings.mesh_select_mode = (False, False, True)
    antes = set(bpy.context.scene.objects)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.separate(type="SELECTED")
    bpy.ops.object.mode_set(mode="OBJECT")
    olhos = (set(bpy.context.scene.objects) - antes).pop()
    olhos.name = "Olhos"
    print("OLHOS faces", n)
    return olhos


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS
    novos, acoes_novas = importar(NOVO)
    velhos, acoes_velhas = importar(VELHO)
    rn = next(o for o in novos if o.type == "ARMATURE")
    rv = next(o for o in velhos if o.type == "ARMATURE")
    for nome, a in list(acoes_velhas.items()):
        a.name = "velho_" + nome.split(".")[0]
    acoes_velhas = {a.name.removeprefix("velho_"): a for a in acoes_velhas.values()}
    por_nome = {n.split(".")[0]: a for n, a in acoes_novas.items()}

    # a "Icosphere" é o desenho dos ossos que o importador cria: fora das contas de piso e altura
    for o in [o for o in novos if o.type == "MESH" and o.name.startswith(("Efeito", "Icosphere"))]:
        novos.remove(o)
        bpy.data.objects.remove(o)
    usar(rn, None)
    usar(rv, None)
    novos.append(separar_olhos(next(o for o in novos if o.name == "Rosto")))
    topo = [o for o in novos if o.parent is None]
    giro = Matrix.Rotation(-math.pi / 2, 4, "Z")                # o arquivo do Codex olha +X; o jogo, −Y no Blender
    for o in topo:
        o.matrix_world = giro @ o.matrix_world
    h_n, chao_n = altura(novos)
    h_v, chao_v = altura(velhos)
    h_v, chao_v = 6.2, 0.0          # a altura da ficha (a caixa das malhas antigas inclui peças soltas)
    k = h_v / h_n
    for o in topo:
        o.matrix_world = Matrix.Translation((0, 0, chao_v - chao_n * k)) @ Matrix.Scale(k, 4) @ o.matrix_world
    bpy.context.view_layer.update()

    mn, mv = rn.matrix_world.copy(), rv.matrix_world.copy()
    resto_n = {b.name: (mn @ b.matrix_local) for b in rn.data.bones}
    resto_v = {b.name: (mv @ b.matrix_local) for b in rv.data.bones}
    par = {novo: velho for velho, novo in OSSOS.items() if velho in resto_v and novo in resto_n}
    assert len(par) == len(OSSOS), sorted(set(OSSOS.values()) - set(par))
    ordem = [p.name for p in rn.pose.bones if p.name in par]       # pais antes dos filhos (ordem da armadura)
    escala_passo = resto_n["Quadril"].translation.z / resto_v["hips"].translation.z

    usar(rn, por_nome["A_Repouso"])                              # o repouso do Codex pisa acima da pose de montagem
    quadro(0.0)
    apoio = mais_baixo(novos) - chao_v
    saida = {}
    for nome, acao_velha in acoes_velhas.items():
        acao = bpy.data.actions.new("novo_" + nome)
        fim = acao_velha.frame_range[1] / FPS
        if nome in DO_CODEX:
            origem, c_codex, c_jogo = DO_CODEX[nome]
            fonte = por_nome[origem]
            ritmo = c_jogo / c_codex
            dur = fonte.frame_range[1] / FPS * ritmo
        else:
            dur = fim
        amostras = []
        for i in range(int(round(dur * 30)) + 1):
            t = min(i / 30.0, dur)
            if nome in DO_CODEX:
                usar(rn, fonte)
                quadro(t / ritmo)
                pose = {p.name: p.matrix_basis.copy() for p in rn.pose.bones}
            else:
                usar(rv, acao_velha)
                quadro(t)
                bpy.context.view_layer.update()
                atual = {n: mv @ rv.pose.bones[n].matrix for n in resto_v}
                usar(rn, None)
                bpy.context.view_layer.update()
                for n in ordem:
                    v = par[n]
                    giro_d = atual[v].to_quaternion() @ resto_v[v].to_quaternion().inverted()
                    alvo_q = giro_d @ resto_n[n].to_quaternion()
                    p = rn.pose.bones[n]
                    cab = (mn @ p.matrix).translation
                    if n == "Quadril":
                        cab = resto_n[n].translation + (atual[v].translation - resto_v[v].translation) * escala_passo
                    mundo = Matrix.LocRotScale(cab, alvo_q, mn.to_scale())
                    p.matrix = mn.inverted() @ mundo
                    bpy.context.view_layer.update()
                pose = {p.name: p.matrix_basis.copy() for p in rn.pose.bones}
            usar(rn, None)
            for n, m in pose.items():
                rn.pose.bones[n].matrix_basis = m
            bpy.context.view_layer.update()
            quadril = rn.pose.bones["Quadril"]
            lugar = (mn @ quadril.matrix).translation
            novo_lugar = lugar.copy()
            if nome in DO_CODEX:
                novo_lugar.z -= apoio
                mover(rn, mn, quadril, novo_lugar)
            if nome == "pulo_esmagar":                              # o arco e o avanço são do jogo (`_voar`); fica só o agachamento
                novo_lugar.xy = resto_n["Quadril"].translation.xy
                novo_lugar.z = min(novo_lugar.z, resto_n["Quadril"].translation.z - apoio)
                mover(rn, mn, quadril, novo_lugar)
            fundo = mais_baixo(novos)
            if fundo < chao_v - 0.02 and nome != "pulo_esmagar":    # nenhum quadro atravessa o piso
                novo_lugar.z += chao_v - fundo
                mover(rn, mn, quadril, novo_lugar)
            pose = {p.name: p.matrix_basis.copy() for p in rn.pose.bones}
            amostras.append((t, pose))
        usar(rn, acao)
        for t, pose in amostras:
            for n, m in pose.items():
                p = rn.pose.bones[n]
                p.rotation_mode = "QUATERNION"
                p.matrix_basis = m
                f = 1 + t * FPS
                p.keyframe_insert("location", frame=f)
                p.keyframe_insert("rotation_quaternion", frame=f)
                p.keyframe_insert("scale", frame=f)
        saida[nome] = acao
        print("clipe", nome, round(dur, 2), "codex" if nome in DO_CODEX else "retransferido")

    usar(rn, None)
    for o in velhos:
        bpy.data.objects.remove(o)
    for a in list(bpy.data.actions):
        if a not in saida.values():
            bpy.data.actions.remove(a)
    for nome, a in saida.items():
        a.name = nome
    usar(rn, saida["idle"])
    bpy.context.scene.frame_set(1)
    bpy.ops.export_scene.gltf(filepath=str(SAIDA), export_format="GLB", export_yup=True, export_animations=True,
                              export_animation_mode="ACTIONS")
    print("OK gorila altura %.2f escala %.3f" % (h_v, k))


main()
