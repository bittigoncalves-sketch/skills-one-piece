# Rodar a partir de um projeto de teste, informando a pasta da cidade após --.
extends SceneTree

func _initialize() -> void:
    var pasta := OS.get_cmdline_user_args()[0]
    # O relatório de verificar.py dá os totais da cidade exportada antes do mar.
    var medidas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pasta + "/fonte/medidas.json"))
    var total := 0
    for nome in medidas:
        var caminho: String = pasta + ("/" if nome == "shells_town" else "/pecas/") + nome + ".glb"
        var doc := GLTFDocument.new()
        var estado := GLTFState.new()
        if doc.append_from_file(caminho, estado) != OK:
            push_error(caminho)
            quit(1)
            return
        var cena := doc.generate_scene(estado)
        var itens := cena.find_children("*", "MeshInstance3D", true, false)
        # Subtraio os pais vazios para contar só as ocorrências de malha.
        # O mesmo modelo pode aparecer em vários locais e contribuir várias vezes.
        var esperado := int(medidas[nome].objetos - medidas[nome].raizes)
        if itens.size() != esperado or esperado < 1:
            push_error([nome, itens.size(), esperado])
            quit(1)
            return
        # A cor das fachadas viaja em COLOR_0. A primeira superfície deve trazer
        # o atributo e usar a cor no material. Esta conferência independe de uma câmera.
        for item in itens:
            var malha: Mesh = item.mesh
            var mat := malha.surface_get_material(0) as BaseMaterial3D
            if not mat or not mat.vertex_color_use_as_albedo or not (malha.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR) or not item.transform.is_finite():
                push_error([nome, item.name])
                quit(1)
                return
        total += 1
        print(nome, " OK ", itens.size())
        cena.free()
    print("IMPORTADOS ", total)
    quit(0)
