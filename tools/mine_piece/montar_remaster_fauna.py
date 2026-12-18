"""Animais do remaster (peças soltas do Codex) no ESQUELETO e nos CLIPES do animal que o jogo já usa (18/12/2026).

Uso: blender -b --factory-startup -P tools/mine_piece/montar_remaster_fauna.py [nome...]

Cada peça é presa rígida a um osso; o pivô do osso vai para a junta da peça nova (os clipes giram em torno dele). O modelo sai com a ALTURA
do antigo, porque o jogo mede o bicho pela ficha do catálogo. Saída: `assets/models/remaster/<nome>.glb`. `remaster/` só é lido.
"""
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

RAIZ = Path(__file__).resolve().parents[2]
B = RAIZ / "remaster/mercado_fauna_e_bandos"
VELHOS = RAIZ / "mapas/modelos"
SAIDA = RAIZ / "assets/models/remaster"

LOTE = {  # nome de saída: (animal antigo, peças novas)
    "fauna_javali": ("dawn_animal_javali", B / "javalis/02_javali_adulto.glb"),
    "fauna_javali_filhote": ("dawn_animal_javali", B / "javalis/03_javali_filhote.glb"),
    "fauna_javali_rei": ("dawn_animal_javali_rei", B / "javalis/01_javali_rei.glb"),
    "fauna_tigre": ("dawn_animal_tigre", B / "montanha_e_correio/01_tigre.glb"),
    "fauna_cervo": ("dawn_animal_cervo", B / "montanha_e_correio/02_cervo.glb"),
    "fauna_gaivota": ("dawn_animal_gaivota", B / "montanha_e_correio/04_gaivota_em_voo.glb"),
    "fauna_macaco_coletor": ("fauna_macaco", B / "macacos/01_coletor.glb"),
    "fauna_macaco_lutador": ("fauna_macaco", B / "macacos/02_lutador.glb"),
    "fauna_macaco_atirador": ("fauna_macaco", B / "macacos/03_atirador.glb"),
    "fauna_macaco_sentinela": ("fauna_macaco", B / "macacos/04_sentinela.glb"),
}
MEMBROS = {"Pata", "Dianteira", "Traseira", "Perna", "Pé", "Braço", "Asa"}


def caixa(objs):
    cs = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    return (Vector(min(c[i] for c in cs) for i in range(3)), Vector(max(c[i] for c in cs) for i in range(3)))


def importar(caminho):
    antes = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=str(caminho))
    return [o for o in bpy.context.scene.objects if o not in antes]


def categoria(o):
    """Nome da peça (ou do ancestral) que decide o osso: membro, cabeça, cauda ou corpo."""
    n = o
    while n is not None:
        base = n.name.split(".")[0].split(" ")[0]
        if base in MEMBROS or base in ("Cabeça", "Cauda", "Pescoço"):
            return base, n
        n = n.parent
    return "Tronco", None


def montar(nome, velho, novo):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    antigos = importar(VELHOS / (velho + ".glb"))
    rig = next(o for o in antigos if o.type == "ARMATURE")
    malhas_velhas = [o for o in antigos if o.type == "MESH" and o.find_armature() == rig]
    mn_v, mx_v = caixa(malhas_velhas)
    for o in antigos:
        if o.type == "MESH":
            bpy.data.objects.remove(o)
    rig.data.pose_position = "REST"

    pecas_objs = importar(novo)
    malhas = [o for o in pecas_objs if o.type == "MESH" and o.data.vertices]
    grupos = {o: categoria(o) for o in malhas}
    bpy.context.view_layer.update()
    mn_n, mx_n = caixa(malhas)
    k = (mx_v.z - mn_v.z) / (mx_n.z - mn_n.z)
    centro_n = (mn_n + mx_n) / 2
    centro_v = (mn_v + mx_v) / 2
    ajuste = Matrix.Translation(Vector((centro_v.x, centro_v.y, mn_v.z))) @ Matrix.Scale(k, 4) \
        @ Matrix.Translation(Vector((-centro_n.x, -centro_n.y, -mn_n.z)))
    mundo = {o: ajuste @ o.matrix_world for o in malhas}
    for o in malhas:
        o.data = o.data.copy()
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
        o.data.transform(mundo[o])
        if mundo[o].determinant() < 0:
            o.data.flip_normals()
    for o in pecas_objs:
        if o not in malhas:
            bpy.data.objects.remove(o)

    ossos = {b.name: rig.matrix_world @ b.head_local for b in rig.data.bones}
    membros = [n for n in ossos if n.startswith(("pata_", "perna_", "braco_", "asa_"))]
    osso_de = {}
    por_grupo = {}
    for o, (base, dono) in grupos.items():
        por_grupo.setdefault((base, dono.name if dono else ""), []).append(o)
    juntas = {}
    for (base, _dono), objs in por_grupo.items():
        a, b = caixa(objs)
        c = (a + b) / 2
        if base in ("Cabeça", "Pescoço"):
            alvo = "cabeca"
            junta = Vector((c.x, b.y, c.z))                     # frente é −Y: a nuca é o lado +Y
        elif base == "Cauda":
            alvo = "cauda" if "cauda" in ossos else "corpo"
            junta = Vector((c.x, a.y, c.z))
        elif base in MEMBROS:
            tipos = {"Asa": ("asa_",), "Braço": ("braco_", "pata_"), "Perna": ("perna_", "pata_"), "Pé": ("perna_", "pata_"),
                     "Pata": ("pata_", "perna_"), "Dianteira": ("pata_f",), "Traseira": ("pata_t",)}[base]
            candidatos = [n for n in membros if n.startswith(tipos)] or membros
            # o lado sai do NOME da peça ("-1" = x negativo): a caixa engana (o javali tem um detalhe solto numa pata; o coletor, pivôs no centro)
            perto = sorted(candidatos, key=lambda n: abs(ossos[n].y - c.y))[:2]
            alvo = (min if _dono.split(" ")[1].startswith("-") else max)(perto, key=lambda n: (ossos[n].x, n.endswith("e")))
            junta = Vector((c.x, c.y, b.z))
            if base == "Asa":
                junta = Vector((a.x if c.x > centro_v.x else b.x, c.y, c.z))
        else:
            alvo, junta = "corpo", None
        for o in objs:
            osso_de[o] = alvo
        # a junta do osso é a da maior peça que ele recebe (cabeça antes de pescoço, pata inteira antes de detalhe)
        if junta is not None:
            volume = (b - a).x * (b - a).y * (b - a).z
            if base == "Pescoço" or volume > juntas.get(alvo, (None, -1.0))[1]:
                juntas[alvo] = (junta, volume if base != "Pescoço" else 1e9)

    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    inv = rig.matrix_world.inverted()
    for n, (junta, _v) in juntas.items():
        e = rig.data.edit_bones[n]
        desloc = inv @ junta - e.head
        for filho in e.children:
            filho.use_connect = False
        e.use_connect = False
        e.head += desloc
        e.tail += desloc
    bpy.ops.object.mode_set(mode="OBJECT")

    for o in malhas:
        o.vertex_groups.clear()
        g = o.vertex_groups.new(name=osso_de[o])
        g.add(range(len(o.data.vertices)), 1.0, "REPLACE")
    bpy.ops.object.select_all(action="DESELECT")
    for o in malhas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = malhas[0]
    bpy.ops.object.join()
    corpo = bpy.context.view_layer.objects.active
    corpo.name = nome + "_corpo"
    corpo.parent = rig
    mod = corpo.modifiers.new("rig", "ARMATURE")
    mod.object = rig
    rig.data.pose_position = "POSE"
    bpy.ops.export_scene.gltf(filepath=str(SAIDA / (nome + ".glb")), export_format="GLB", export_yup=True,
                              export_animations=True, export_animation_mode="ACTIONS")
    mn, mx = caixa([corpo])
    print("OK", nome, "tam %.2f x %.2f x %.2f" % tuple(mx - mn), "juntas", sorted(juntas))


if __name__ == "__main__":
    pedidos = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(LOTE)
    for n in pedidos:
        montar(n, *LOTE[n])
