extends SceneTree
# Importação em memória. Não depende dos autoloads ou da pasta .godot do jogo.
var falhas := 0
var total := 0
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
        for arquivo in ["fruta",id]:
            var doc := GLTFDocument.new()
            var st := GLTFState.new()
            var erro := doc.append_from_file(pasta+"/"+arquivo+".glb",st)
            verificar(erro == OK, id+" leitura "+arquivo)
            if erro != OK: continue
            var modelo := doc.generate_scene(st)
            root.add_child(modelo)
            var malhas := modelo.find_children("*","MeshInstance3D",true,false)
            verificar(malhas.size()>0, id+" malha")
            if arquivo=="fruta":
                modelo.free()
                continue
            var ap: AnimationPlayer = modelo.find_children("*","AnimationPlayer",true,false)[0]
            var sk: Skeleton3D = modelo.find_children("*","Skeleton3D",true,false)[0]
            verificar(sk.get_bone_count()==69,id+" ossos "+str(sk.get_bone_count()))
            verificar(ap.get_animation_list().size()==dados.size(),id+" clipes")
            for c in dados:
                var nome: String = c.acao
                verificar(ap.has_animation(nome),nome)
                if not ap.has_animation(nome):continue
                var a := ap.get_animation(nome)
                verificar(absf(a.length-float(c.quadros)/30.0)<.001,nome+" duração")
                ap.play(nome)
                ap.advance(0)
                var braco := sk.find_bone("Wrist_R")
                var inicio := sk.get_bone_global_pose(braco).origin
                var pico := 0.0
                var vivos := 0
                for f in range(0,int(c.quadros)+1,3):
                    ap.seek(f/30.0,true)
                    var p := sk.get_bone_global_pose(braco).origin
                    verificar(p.is_finite(),nome+" posição")
                    pico=maxf(pico,p.distance_to(inicio))
                    var visiveis := 0
                    for m in malhas:
                        if m.skin==null and m.scale.length()>.01: visiveis+=1
                    vivos=maxi(vivos,visiveis)
                    if f==0 or f==int(c.quadros):
                        verificar(visiveis==0,nome+" resíduo "+str(visiveis))
                verificar(vivos>0 and pico>.035,nome+" movimento")
                total+=1
                print(nome, " | ", snappedf(a.length,.01)," s | ", vivos," efeitos | pulso ", snappedf(pico,.001)," m")
            modelo.free()
    print("Clipes ",total," · falhas ",falhas)
    quit(1 if falhas>0 else 0)
