extends SceneTree
# Ensaio isolado. Não abre a campanha nem lê o save.
var falhas := 0

func _init() -> void:
    testar.call_deferred()

func checar(ok: bool, descricao: String) -> void:
    if not ok:
        falhas += 1
        if falhas < 15:
            push_error(descricao)

func testar() -> void:
    var pasta := OS.get_cmdline_user_args()[0]
    var tmp := OS.get_environment("OM_TMP")
    if tmp.is_empty(): tmp="/tmp/om"
    var referencia: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(tmp+"/trajetorias.json"))
    for arquivo in ["capitao","stand"]:
        var modelo := GLTFDocument.new()
        var estado := GLTFState.new()
        var status := modelo.append_from_file(pasta+"/modelos/"+arquivo+".glb",estado)
        checar(status==OK,arquivo+" GLB")
        if status!=OK:continue
        var figura := modelo.generate_scene(estado)
        var pecas := figura.find_children("*","MeshInstance3D",true,false)
        checar(pecas.size()>40,arquivo+" peças")
        print(arquivo," • malhas ",pecas.size())
        figura.free()
    var doc := GLTFDocument.new()
    var st := GLTFState.new()
    var erro := doc.append_from_file(pasta + "/ocean_man.glb", st)
    if erro != OK:
        push_error("GLB ilegível")
        quit(1)
        return
    var cena := doc.generate_scene(st)
    root.add_child(cena)
    var lista: Array = JSON.parse_string(FileAccess.get_file_as_string(pasta + "/clipes.json"))
    var ap: AnimationPlayer = cena.find_children("*","AnimationPlayer",true,false)[0]
    var sk: Skeleton3D = cena.find_children("*","Skeleton3D",true,false)[0]
    var meshes := cena.find_children("*","MeshInstance3D",true,false)
    print("Malhas ",meshes.size()," | ossos do casaco ",sk.get_bone_count())
    checar(sk.get_bone_count()==9,"Articulação do casaco")
    checar(ap.get_animation_list().size()==lista.size(),"Contagem dos clipes")
    checar(not cena.find_child("Alvo*",true,false),"Objeto de ensaio exportado")
    var mao: Node3D = cena.find_child("*guardiao*mao_d",true,false)
    var leme: Node3D = cena.find_child("Stand*timao",true,false)
    var prancha: Node3D = cena.find_child("G*Prancha*",true,false)
    var transporte: Node3D = cena.find_child("G*Transporte*",true,false)
    checar(prancha!=null and transporte!=null,"Prancha e caminho do alvo")
    var fx: Array[Node3D] = []
    for m in meshes:
        if m.get_parent()==cena:
            fx.append(m)
    print("Efeitos independentes ",fx.size()," | controle ",mao," | leme ",leme)
    checar(fx.size()>100,"Efeitos ausentes")
    var controles: Array[Node3D]=[]
    for chave in referencia.chaves:
        var no: Node3D = cena.find_child(chave,true,false)
        checar(no!=null,chave)
        controles.append(no)
    var onda: MeshInstance3D = cena.find_child("G*Onda*Final*",true,false)
    checar(onda!=null and onda.get_blend_shape_count()==2,"Superfície de G")
    var desvio_onda := 0.0
    var total := 0
    var pior := 0.0
    if "--inverter" in OS.get_cmdline_user_args():lista.reverse()
    for c in lista:
        var nome := str(c.acao)
        checar(ap.has_animation(nome),nome)
        if not ap.has_animation(nome):continue
        var a := ap.get_animation(nome)
        checar(absf(a.length-float(c.quadros)/30.0)<.001,nome+" duração")
        ap.play(nome)
        ap.advance(0)
        var centro := mao.global_position
        var amplitude := 0.0
        var alcance_g := 0.0
        var pico := 0
        var giro := 0.0
        var anterior := leme.quaternion
        for f in range(int(c.quadros)+1):
            ap.seek(f/30.0,true)
            for j in controles.size():
                var pos: Array = referencia.rastros[nome][f][j]
                var delta := controles[j].global_position.distance_to(Vector3(pos[0],pos[1],pos[2]))
                pior=maxf(pior,delta)
                checar(delta<.002,nome+" "+str(f)+" "+str(controles[j].name)+" desvio "+str(delta))
            if nome=="G_Onda_Final":
                if onda and onda.get_blend_shape_count()==2:
                    for i in 2:
                        desvio_onda=maxf(desvio_onda,absf(onda.get_blend_shape_value(i)-float(referencia.ondas[f][i])))
                if f==54: alcance_g=transporte.global_position.z
                if f>=54 and f<=122:
                    var distancia := transporte.global_position.z-prancha.global_position.z
                    checar(absf(distancia-2.07)<.002,"Alvo perdeu a onda em "+str(f))
                if f==122:
                    alcance_g=transporte.global_position.z-alcance_g
                    print("G • alvo transportado ",snappedf(alcance_g,.001)," m")
                    checar(alcance_g>7.5,"Transporte no G")
            var ativos := 0
            for o in fx:
                if o.scale.length()>.004: ativos+=1
            pico=maxi(pico,ativos)
            if f==0 or f==int(c.quadros):
                checar(ativos==0,nome+" resíduo "+str(ativos)+" quadro "+str(f))
            checar(mao.global_transform.is_finite(),nome+" posição inválida")
            amplitude=maxf(amplitude,mao.global_position.distance_to(centro))
            giro+=anterior.angle_to(leme.quaternion)
            anterior=leme.quaternion
            total+=1
        if nome.begins_with("V_"):
            checar(giro>17,"Rotação do leme incompleta")
        checar(pico>0 and amplitude>.02,nome+" estático")
        print(nome," | ",snappedf(a.length,.001)," s | pico ",pico," | pulso ",snappedf(amplitude,.001)," m | leme ",snappedf(giro/TAU,.01)," voltas")
    print("Desvio dos pesos da crista ",desvio_onda)
    checar(desvio_onda<.001,"Deformação de G")
    print("Maior diferença entre os seis controles no Blender e no Godot em metros ",pior)
    print("Clipes ",lista.size()," | quadros ",total," | falhas ",falhas)
    cena.free()
    quit(1 if falhas else 0)
