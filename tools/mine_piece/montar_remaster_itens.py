"""Armas, ferramentas e espadas do REMASTER (peças do Codex) → modelos de mão + ícones do jogo (17/12/2026).

Uso: blender -b --factory-startup -P tools/mine_piece/montar_remaster_itens.py

Saída: `assets/models/remaster/<id>.glb` e `assets/ui/remaster/<id>.png`. A pasta `remaster/` só é lida.
Convenção dos modelos (metros, Blender Z-up = +Y do jogo): a ORIGEM é o ponto da empunhadura; cabo/lâmina sobem em +Y; o fio do machado fica em +X;
cano de arma de fogo aponta para −Z (frente, como as armas do rig Mine Piece); o canhão aponta para +Z (como `ot_canhao_buggy`) e apoia no chão.
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

RAIZ = Path(__file__).resolve().parents[2]
ORIGEM = RAIZ / "remaster"
MODELOS = RAIZ / "assets/models/remaster"
ICONES = RAIZ / "assets/ui/remaster"

FERRO = "armas e ferramentas de ferro atualização"
FOGO = "armas de fogo atualização"
ZORO = "espadas do zoro atualização"


def carregar(caminho, grupo=None):
    """Importa o GLB e devolve um único objeto com a geometria no mundo (só a do `grupo`, se dado)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(caminho))
    malhas = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if grupo:
        def do_grupo(o):
            while o is not None:
                if o.name.split(".")[0] == grupo:
                    return True
                o = o.parent
            return False
        malhas = [o for o in malhas if do_grupo(o)]
    for o in malhas:
        mundo = o.matrix_world.copy()
        o.data = o.data.copy()
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
        o.data.transform(mundo)
        if mundo.determinant() < 0:
            o.data.flip_normals()
    for o in list(bpy.context.scene.objects):
        if o not in malhas:
            bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in malhas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = malhas[0]
    if len(malhas) > 1:
        bpy.ops.object.join()
    return bpy.context.view_layer.objects.active


def caixa(o):
    cs = [v.co for v in o.data.vertices]
    return (Vector(min(c[i] for c in cs) for i in range(3)), Vector(max(c[i] for c in cs) for i in range(3)))


def exportar(o, nome):
    o.name = nome
    bpy.ops.export_scene.gltf(filepath=str(MODELOS / (nome + ".glb")), export_format="GLB", use_selection=False,
                              export_yup=True, export_animations=False)


def foto(o, nome, giro_y):
    """Ícone 128×128 com fundo transparente: visto de frente (−Y do Blender), inclinado `giro_y` graus como item de inventário."""
    o.data.transform(Matrix.Rotation(math.radians(giro_y), 4, "Y"))
    mn, mx = caixa(o)
    c = (mn + mx) / 2
    lado = max(mx.x - mn.x, mx.z - mn.z) * 1.08
    cena = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.type = "ORTHO"
    cam.ortho_scale = lado
    co = bpy.data.objects.new("c", cam)
    co.location = (c.x, mn.y - 5.0, c.z)
    co.rotation_euler = (math.pi / 2, 0, 0)
    cena.collection.objects.link(co)
    cena.camera = co
    sol = bpy.data.lights.new("s", "SUN")
    sol.energy = 3.0
    so = bpy.data.objects.new("s", sol)
    so.rotation_euler = (math.radians(45), math.radians(20), 0)
    cena.collection.objects.link(so)
    mundo = bpy.data.worlds.new("w")
    mundo.use_nodes = True
    fundo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fundo.inputs[0].default_value = (1, 1, 1, 1)
    fundo.inputs[1].default_value = 0.6
    cena.world = mundo
    cena.render.engine = "CYCLES"
    cena.cycles.samples = 24
    cena.render.film_transparent = True
    cena.view_settings.view_transform = "Standard"
    cena.render.resolution_x = cena.render.resolution_y = 128
    cena.render.filepath = str(ICONES / (nome + ".png"))
    bpy.ops.render.render(write_still=True)


def na_mao(nome, origem, altura, fracao_do_punho, icone_giro=45.0, grupo=None, fio_para_x=False):
    """Item de cabo vertical: escala para `altura` e põe a origem no punho (`fracao_do_punho` da altura, a partir de baixo, no eixo do cabo)."""
    o = carregar(origem, grupo)
    mn, mx = caixa(o)
    # o eixo do cabo é o centro dos vértices do quinto de baixo (a cabeça do machado puxa o centro da caixa para o lado)
    base = [v.co for v in o.data.vertices if v.co.z <= mn.z + (mx.z - mn.z) * 0.08]
    eixo_x = (min(c.x for c in base) + max(c.x for c in base)) / 2
    eixo_y = (min(c.y for c in base) + max(c.y for c in base)) / 2
    k = altura / (mx.z - mn.z)
    punho = mn.z + (mx.z - mn.z) * fracao_do_punho
    o.data.transform(Matrix.Scale(k, 4) @ Matrix.Translation((-eixo_x, -eixo_y, -punho)))
    mn, mx = caixa(o)
    if fio_para_x and -mn.x > mx.x:
        o.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
        mn, mx = caixa(o)
    exportar(o, nome)
    print("MEDIDA", nome, "min", [round(v, 3) for v in (mn.x, mn.z, -mx.y)], "max", [round(v, 3) for v in (mx.x, mx.z, -mn.y)])
    foto(o, nome, icone_giro)


def bainha(nome, origem, comprimento):
    """Bainha: origem na boca (topo), comprimento para baixo."""
    o = carregar(origem, "Bainha")
    mn, mx = caixa(o)
    k = comprimento / (mx.z - mn.z)
    o.data.transform(Matrix.Scale(k, 4) @ Matrix.Translation((-(mn.x + mx.x) / 2, -(mn.y + mx.y) / 2, -mx.z)))
    exportar(o, nome)


def arma(nome, origem, comprimento, fracao_do_gatilho):
    """Mosquete: a arte vem com o cano em +X; vira para +Y do Blender (−Z do jogo)."""
    o = carregar(origem)
    mn, mx = caixa(o)
    k = comprimento / (mx.x - mn.x)
    cano = [v.co for v in o.data.vertices if v.co.x >= mx.x - (mx.x - mn.x) * 0.15]
    altura_do_cano = (min(c.z for c in cano) + max(c.z for c in cano)) / 2
    o.data.transform(Matrix.Rotation(math.pi / 2, 4, "Z") @ Matrix.Scale(k, 4)
                     @ Matrix.Translation((-(mn.x + (mx.x - mn.x) * fracao_do_gatilho), -(mn.y + mx.y) / 2, -altura_do_cano)))
    exportar(o, nome)
    mn2, mx2 = caixa(o)
    print("MEDIDA", nome, "comprimento", round(mx2.y - mn2.y, 3))
    o.data.transform(Matrix.Rotation(-math.pi / 2, 4, "Z"))
    foto(o, nome, -45.0)


def redondo(nome, origem, diametro):
    o = carregar(origem)
    mn, mx = caixa(o)
    k = diametro / max(mx.x - mn.x, mx.z - mn.z)
    o.data.transform(Matrix.Scale(k, 4) @ Matrix.Translation(-(mn + mx) / 2))
    exportar(o, nome)
    foto(o, nome, 0.0)


def canhao(nome, origem, comprimento):
    """A arte aponta o cano para −X; vira para −Y do Blender (+Z do jogo). Apoiado em z=0."""
    o = carregar(origem)
    o.data.transform(Matrix.Rotation(math.pi / 2, 4, "Z"))
    mn, mx = caixa(o)
    k = comprimento / (mx.y - mn.y)
    o.data.transform(Matrix.Scale(k, 4) @ Matrix.Translation((-(mn.x + mx.x) / 2, -(mn.y + mx.y) / 2, -mn.z)))
    exportar(o, nome)
    mn2, mx2 = caixa(o)
    boca = [v.co for v in o.data.vertices if v.co.y <= mn2.y + 0.05]
    print("MEDIDA", nome, "tamanho_jogo", [round(mx2.x - mn2.x, 3), round(mx2.z, 3), round(mx2.y - mn2.y, 3)],
          "boca_jogo", [0, round((min(c.z for c in boca) + max(c.z for c in boca)) / 2, 3), round(-mn2.y, 3)])


def zoro_com_espadas():
    """O Zoro do remaster não traz as espadas: pendura as três (bainha + cabo) no quadril DIREITO dele (−X na arte) e grava um GLB
    intermediário, que `montar_remaster_humanoide.py` converte como qualquer outro (a geometria entra na parte `body`)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(ORIGEM / "east_blue/zoro.glb"))
    quadril = next(o for o in bpy.context.scene.objects if o.name.split(".")[0] == "Quadril")
    faixa = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.name.startswith("Haramaki")]
    pontos = [o.matrix_world @ Vector(c) for o in faixa for c in o.bound_box]
    lado = min(p.x for p in pontos)
    altura = sum(p.z for p in pontos) / len(pontos)
    for i, nome in enumerate(("wado_ichimonji", "sandai_kitetsu", "enma")):
        # boca da bainha à frente do quadril; a bainha desce para trás e o cabo sobe para a frente
        boca = Vector((lado - 0.035 - 0.038 * i, -0.13, altura + 0.045 * i))
        for arquivo, giro in (("bainha_" + nome, 68.0), (nome, 68.0)):     # +68° em X: a bainha desce para trás, o cabo sobe para a frente
            antes = set(bpy.context.scene.objects)
            bpy.ops.import_scene.gltf(filepath=str(MODELOS / (arquivo + ".glb")))
            for o in [o for o in bpy.context.scene.objects if o not in antes and o.type == "MESH"]:
                o.parent = None
                o.data.transform(o.matrix_world)
                if arquivo == nome:          # na cintura só aparece o que fica FORA da bainha: punho e guarda
                    bm = bmesh.new()
                    bm.from_mesh(o.data)
                    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.calc_center_median().z > 0.2], context="FACES")
                    bm.to_mesh(o.data)
                    bm.free()
                o.data.transform(Matrix.Translation(boca) @ Matrix.Rotation(math.radians(giro), 4, "X") @ Matrix.Scale(0.82, 4))
                o.matrix_world = Matrix.Identity(4)
                o.parent = quadril
                o.matrix_parent_inverse = quadril.matrix_world.inverted()
    bpy.ops.export_scene.gltf(filepath=str(MODELOS / "zoro_com_espadas.glb"), export_format="GLB", export_yup=True, export_animations=False,
                              export_apply=False)


def espada_de_esgrima(glb="personagem_base_de_esgrima/esgrima_basica/esgrima.glb", nomes=("espada_01", "Espada"), nome="espada_de_esgrima"):
    """A `espada_01` da esgrima básica (cabo alongado para duas mãos), no tamanho em que foi animada. Origem = empunhadura direita."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(ORIGEM / glb))
    rig = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
    rig.data.pose_position = "REST"
    bpy.context.view_layer.update()
    punho = rig.matrix_world @ rig.data.bones["Grip_R"].head_local

    def da_espada(o):
        if "Weapon_R" in nomes:            # a katana: várias peças presas ao osso da arma, sem um grupo comum pelo nome
            return o.parent_bone == "Weapon_R"
        while o is not None:
            if o.name.split(".")[0].startswith(nomes):
                return True
            o = o.parent
        return False
    malhas = [o for o in bpy.context.scene.objects if o.type == "MESH" and da_espada(o)]
    assert malhas, "%s não encontrada no GLB" % nomes[0]
    # No repouso do GLB a lâmina aponta −Y e o fio −Z; no jogo ela sobe em +Z (Blender) com o fio em −X.
    virar = Matrix.Rotation(-math.pi / 2, 4, "Z") @ Matrix.Rotation(-math.pi / 2, 4, "X") @ Matrix.Translation(-punho)
    for o in malhas:
        mundo = o.matrix_world.copy()
        o.data = o.data.copy()
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
        o.data.transform(virar @ mundo)
    for o in list(bpy.context.scene.objects):
        if o not in malhas:
            bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in malhas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = malhas[0]
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    exportar(o, nome)
    mn, mx = caixa(o)
    print("MEDIDA", nome, "min", [round(v, 3) for v in (mn.x, mn.z, -mx.y)], "max", [round(v, 3) for v in (mx.x, mx.z, -mn.y)])
    foto(o, nome, 45.0)


## A katana do treino (18/12/2026): a da Doll e, depois, a do jogador.
def katana():
    espada_de_esgrima("treino_katana/katana.glb", ("Weapon_R",), "katana")


## Espadas do lote `bandos_e_espadas` (18/12/2026). A 01 já é a `espada_de_esgrima`.
DOS_BANDOS = {2: "sabre_marfim", 3: "espada_de_oficial", 4: "facao_de_bordo", 5: "cimitarra_carmesim", 6: "lamina_da_caveira"}


def espadas_dos_bandos():
    for n, nome in DOS_BANDOS.items():
        arquivo = RAIZ / "remaster/bandos_e_espadas/espadas" / ("espada_%02d.glb" % n)
        carregada = carregar(arquivo)
        mn, mx = caixa(carregada)
        na_mao(nome, arquivo, 1.26 * (mx.z - mn.z) / 1.438, 0.15, 45.0)     # mesma escala das do Zoro (o facão é mais curto)


def main():
    MODELOS.mkdir(parents=True, exist_ok=True)
    ICONES.mkdir(parents=True, exist_ok=True)
    if "esgrima" in sys.argv:        # só a espada da esgrima, sem regerar os outros itens
        return espada_de_esgrima()
    if "katana" in sys.argv:
        return katana()
    if "bandos" in sys.argv:
        return espadas_dos_bandos()
    ferro = lambda n: ORIGEM / FERRO / ("ferro_%02d.glb" % n)
    na_mao("machado_de_ferro", ferro(1), 0.97, 0.06, 40.0, fio_para_x=True)
    na_mao("picareta_de_ferro", ferro(2), 0.97, 0.06, 45.0)
    na_mao("espada_de_ferro", ferro(3), 1.31, 0.18, 45.0)
    na_mao("pa_de_ferro", ferro(4), 0.97, 0.06, 45.0)
    for nome, n in (("wado_ichimonji", 1), ("sandai_kitetsu", 2), ("enma", 3)):
        arquivo = ORIGEM / ZORO / ("espada_%02d.glb" % n)
        na_mao(nome, arquivo, 1.26, 0.143, 45.0, grupo="Espada")
        bainha("bainha_" + nome, arquivo, 0.95)
    arma("mosquete", ORIGEM / FOGO / "fogo_01.glb", 1.6, 0.33)
    redondo("bala_de_canhao", ORIGEM / FOGO / "fogo_02.glb", 1.0)
    canhao("canhao", ORIGEM / FOGO / "fogo_03.glb", 4.73)
    zoro_com_espadas()
    espada_de_esgrima()
    espadas_dos_bandos()
    katana()


if __name__ == "__main__":
    main()
