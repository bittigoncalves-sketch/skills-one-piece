extends SceneTree
func _init():
    iniciar.call_deferred()
func iniciar():
    var args=OS.get_cmdline_user_args()
    var dados=JSON.parse_string(FileAccess.get_file_as_string(args[1]))
    var doc=GLTFDocument.new()
    var estado=GLTFState.new()
    if doc.append_from_file(args[0],estado)!=OK:
        quit(1)
        return
    var cena=doc.generate_scene(estado)
    root.add_child(cena)
    var player=cena.find_children("*","AnimationPlayer",true,false)[0]
    var esqueletos=cena.find_children("*","Skeleton3D",true,false)
    print("Animações ", player.get_animation_list()," | esqueletos ",len(esqueletos))
    var controles=[]
    for nome in dados.nomes:
        var obj=cena.find_child(nome,true,false)
        if obj==null:obj=cena.find_child(nome.replace("•","*"),true,false)
        if obj==null:
            print("Faltando ",nome)
            quit(1)
            return
        controles.append(obj)
    player.play(player.get_animation_list()[0])
    player.advance(0)
    var erros=0
    var pior=0.0
    for f in range(len(dados.quadros)):
        player.seek(f/30.0,true)
        for i in range(len(controles)):
            var n=controles[i]
            var p=dados.quadros[f][i]
            var dif=n.global_position.distance_to(Vector3(p[0],p[1],p[2]))
            var esc=abs(n.global_transform.basis.x.length()-p[3])
            pior=max(pior,dif)
            if dif>.002 or esc>.002:
                if erros<7:print(f+1," ",n.name," ",n.global_position," ref ",p," dif ",dif," escala ",esc)
                erros+=1
    print(len(dados.quadros)," quadros × ",len(controles)," controles | desvio máximo em m ",pior," | falhas ",erros)
    quit(0 if erros==0 and len(esqueletos)==5 else 1)
