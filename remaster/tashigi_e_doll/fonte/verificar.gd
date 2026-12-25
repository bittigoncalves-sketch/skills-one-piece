extends SceneTree
# Teste de leitura em projeto vazio. Amostra o percurso sem aplicar movimento externo.
var falhas := 0
var total := 0
var trocas := 0
func _init() -> void:
    testar.call_deferred()

func verificar(ok: bool, texto: String) -> void:
    if not ok:
        push_error(texto)
        falhas += 1

func testar() -> void:
    for pasta in OS.get_cmdline_user_args():
        var id := pasta.get_file()
        var dados: Array = JSON.parse_string(FileAccess.get_file_as_string(pasta + "/clipes.json"))
        var arquivos := [id, "combate_"+id]
        if id=="tashigi": arquivos.append_array(["shigure","bainha"])
        for arquivo in arquivos:
            var doc := GLTFDocument.new()
            var st := GLTFState.new()
            var erro := doc.append_from_file(pasta+"/"+arquivo+".glb",st)
            verificar(erro==OK,arquivo+" leitura")
            if erro!=OK:continue
            var modelo := doc.generate_scene(st,float(dados[0].fps))
            root.add_child(modelo)
            var malhas := modelo.find_children("*","MeshInstance3D",true,false)
            verificar(malhas.size()>0,arquivo+" malhas")
            if arquivo in ["shigure","bainha"]:
                verificar(malhas.size()==1 and malhas[0].skin==null,arquivo+" peça solta")
                modelo.free()
                continue
            var sk: Skeleton3D = modelo.find_children("*","Skeleton3D",true,false)[0]
            verificar(sk.get_bone_count()==(69 if id=="tashigi" else 71),arquivo+" rig")
            if arquivo==id:
                modelo.free()
                continue
            var ap: AnimationPlayer = modelo.find_children("*","AnimationPlayer",true,false)[0]
            verificar(ap.get_animation_list().size()==dados.size(),arquivo+" ações")
            var raiz := sk.find_bone("Raiz")
            var tronco := sk.find_bone("Torso")
            var grip := sk.find_bone("Grip_R")
            var sword := sk.find_bone("Weapon_R")
            var apoio := sk.find_bone("Grip_L")
            # Eixo do cabo na pose de descanso da Shigure, convertido de Blender para glTF.
            var eixo := Basis(Vector3.BACK,deg_to_rad(13)) * Basis(Vector3.RIGHT,deg_to_rad(54)) * Vector3.UP
            var bisel := Basis(Vector3.BACK,deg_to_rad(13)) * Vector3.RIGHT
            var ordem := range(dados.size())
            var volta := ordem.duplicate()
            volta.reverse()
            var primeiras := {}
            for indice in ordem+volta:
                var c: Dictionary = dados[indice]
                var nome: String = c.acao
                verificar(ap.has_animation(nome),nome)
                if not ap.has_animation(nome):continue
                var a := ap.get_animation(nome)
                verificar(absf(a.length-float(c.quadros)/float(c.fps))<.001,nome+" duração")
                ap.play(nome)
                ap.advance(0)
                # Um clipe deve abrir na mesma pose após qualquer um dos vizinhos.
                var posicoes: Array[Transform3D] = []
                var erro_pose := 0.0
                for b in sk.get_bone_count():
                    var osso := sk.get_bone_pose(b)
                    posicoes.append(osso)
                    if primeiras.has(nome):
                        var antes: Transform3D = primeiras[nome][b]
                        erro_pose=maxf(erro_pose,osso.origin.distance_to(antes.origin))
                        for eixo_local in 3:
                            erro_pose=maxf(erro_pose,osso.basis[eixo_local].distance_to(antes.basis[eixo_local]))
                primeiras[nome]=posicoes
                verificar(erro_pose<.0002,nome+" pose de entrada "+str(erro_pose))
                var vivos := 0
                var delta := 0.0
                var distancia := 0.0
                var residuo := 0
                for f in range(int(c.quadros)+1):
                    ap.seek(f/float(c.fps),true)
                    var esconder := nome=="soru" and f>=9 and f<=12
                    var escala := sk.get_bone_pose_scale(tronco).x
                    verificar(escala<.001 if esconder else absf(escala-1)<.001,nome+" escala do tronco "+str(f))
                    var alvo: Array = c.raiz[f]
                    var p := sk.get_bone_global_pose(raiz).origin
                    delta=maxf(delta,p.distance_to(Vector3(alvo[0],alvo[2],-alvo[1])))
                    if id=="tashigi":
                        distancia=maxf(distancia,sk.get_bone_global_pose(grip).origin.distance_to(sk.get_bone_global_pose(sword).origin))
                    for b in sk.get_bone_count():
                        verificar(sk.get_bone_global_pose(b).is_finite(),nome+" pose inválida")
                    var visiveis := 0
                    for m in malhas:
                        if m.skin==null and m.scale.length()>.01:
                            visiveis+=1
                            if f==0 or f==int(c.quadros) or not str(m.name).begins_with(c.tecla):residuo+=1
                    vivos=maxi(vivos,visiveis)
                if id=="tashigi":
                    var pontas: Array[Vector3] = []
                    var planos: Array[Basis] = []
                    for sub in range(4*int(c.quadros)+1):
                        ap.seek(sub/(4.0*float(c.fps)),true)
                        var w := sk.get_bone_global_pose(sword)
                        var q := w.basis * sk.get_bone_global_rest(sword).basis.inverse()
                        if indice>=2 and sub%4==0 and sub>=44 and sub<=76:
                            pontas.append(w.origin+q*(-eixo*(.072+.818*.83)-bisel*.027*.83*.83))
                            planos.append(q)
                        var esq := sk.get_bone_global_pose(apoio).origin
                        distancia=maxf(distancia,esq.distance_to(w.origin+q*eixo*.126))
                        distancia=maxf(distancia,sk.get_bone_global_pose(grip).origin.distance_to(w.origin))
                    for j in range(1,pontas.size()-1):
                        var dir := (pontas[j+1]-pontas[j-1]).slide((planos[j]*eixo).normalized())
                        verificar(dir.normalized().dot(planos[j]*bisel)>.9,nome+" orientação do fio "+str(j+11))
                verificar((vivos>0 or indice>=6 and id=="doll") and residuo==0,nome+" efeitos "+str(residuo))
                verificar(delta<.001,nome+" desvio "+str(delta))
                verificar(distancia<.0001,nome+" espada "+str(distancia))
                total+=1
                print(id," ",nome," | raiz ",snappedf(delta,.000001)," m | espada ",snappedf(distancia,.000001)," m | ",vivos," efeitos")
            # Testa todos os pares a partir de uma pose ativa do clipe anterior.
            for anterior in dados:
                for proxima in dados:
                    if anterior.acao==proxima.acao:continue
                    ap.play(anterior.acao)
                    ap.seek(float(10 if anterior.acao=='soru' else anterior.previas[0])/anterior.fps,true)
                    ap.play(proxima.acao)
                    ap.advance(0)
                    for b in sk.get_bone_count():
                        var atual := sk.get_bone_pose(b)
                        var esperada: Transform3D = primeiras[proxima.acao][b]
                        var erro_troca := atual.origin.distance_to(esperada.origin)
                        for eixo_local in 3:
                            erro_troca=maxf(erro_troca,atual.basis[eixo_local].distance_to(esperada.basis[eixo_local]))
                        if erro_troca>.0002:
                            verificar(false,anterior.acao+" -> "+proxima.acao+" "+sk.get_bone_name(b)+" "+str(erro_troca))
                            break
                    trocas+=1
            modelo.free()
    print("Transições ",trocas)
    print("Reproduções ",total," · falhas ",falhas)
    quit(1 if falhas>0 else 0)
