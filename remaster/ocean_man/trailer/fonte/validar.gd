extends SceneTree
var falhas:=0
func checar(ok:bool, msg:String) -> void:
    if not ok:
        falhas+=1
        if falhas<8:print("Falha ",msg)
func _init()->void:
    teste.call_deferred()
func teste()->void:
    var dir:=OS.get_cmdline_user_args()[0]
    var dados:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("OM_TMP")+"/rival.json"))
    var roteiro:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(dir+"/roteiro.json"))
    var doc:=GLTFDocument.new()
    var estado:=GLTFState.new()
    if doc.append_from_file(dir+"/trailer.glb",estado)!=OK:
        quit(1)
        return
    var cena:=doc.generate_scene(estado)
    root.add_child(cena)
    var player:AnimationPlayer=cena.find_children("*","AnimationPlayer",true,false)[0]
    var ossos:Skeleton3D
    for esqueleto in cena.find_children("*","Skeleton3D",true,false):
        if esqueleto.get_bone_count()==69:ossos=esqueleto
    print("Animações ",player.get_animation_list()," • ossos do rival ",ossos.get_bone_count())
    checar(player.get_animation_list().size()==7,"7 animações")
    var nos:Array[Node3D]=[]
    for nome in dados.lista:
        var obj:Node3D=cena.find_child(nome,true,false)
        if not obj:obj=cena.find_child(str(nome).replace("•","*"),true,false)
        checar(obj!=null,nome)
        nos.append(obj)
    var indices:Array[int]=[]
    for nome in dados.ossos:indices.append(ossos.find_bone(nome))
    var onda:MeshInstance3D=cena.find_child("G*Onda*Final*",true,false)
    checar(onda!=null and onda.get_blend_shape_count()==2,"Deformações da crista")
    var efeitos:Array[Node3D]=[]
    for obj in cena.find_children("*","MeshInstance3D",true,false):
        if obj.get_parent()==cena and obj!=nos[3]:efeitos.append(obj) # A expressão do rival é outra malha de raiz.
    print("Efeitos de raiz ",efeitos.size()," de ",dados.efeitos.size())
    checar(efeitos.size()==dados.efeitos.size(),"Contagem de efeitos")
    var acoes:Array=roteiro.ataques.duplicate()
    acoes.reverse()
    acoes.push_front({"tecla":"OCEAN_MAN","inicio":1,"quadros":roteiro.quadros})
    var total:=0
    for c in acoes:
        var nome:=str(c.tecla)
        checar(player.has_animation(nome),nome)
        if not player.has_animation(nome):continue
        player.play(nome)
        player.advance(0)
        var maior:=0.0
        var pior:=""
        for t in int(c.quadros):
            player.seek(t/30.0,true)
            var f:=int(c.inicio)+t-1
            var linha:Array=dados.amostras[f]
            var presentes:=0
            for j in range(4,nos.size()):
                if nos[j].scale.x>.01:presentes+=1
            checar(presentes==int(dados.presencas[f]),"Manoplas em "+str(f+1))
            var ativos:=0
            for vfx in efeitos:
                if vfx.scale.length()>.004:ativos+=1
            checar(ativos==int(dados.ativos[f]),"Quantidade de efeitos em "+str(f+1)+" obtido "+str(ativos)+" previsto "+str(dados.ativos[f]))
            for i in 2:
                checar(absf(onda.get_blend_shape_value(i)-float(dados.ondas[f][i]))<.001,"Deformação em "+str(f+1))
            for j in linha.size():
                var a:Array=linha[j]
                var p:Vector3
                if j<nos.size():p=nos[j].global_position
                else:p=(ossos.global_transform*ossos.get_bone_global_pose(indices[j-nos.size()])).origin
                var desvio:=p.distance_to(Vector3(a[0],a[1],a[2]))
                if desvio>maior:
                    maior=desvio
                    pior=str(t)+" ponto "+str(j)
                checar(desvio<.002,nome+" quadro "+str(t)+" ponto "+str(j)+" diferença "+str(desvio))
            total+=1
        print(nome," | quadros ",c.quadros," | desvio máximo em m ",maior," no quadro ",pior)
    print("Quadros comparados ",total," | falhas ",falhas)
    cena.free()
    quit(1 if falhas else 0)
