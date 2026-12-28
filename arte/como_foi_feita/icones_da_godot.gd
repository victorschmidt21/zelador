extends Node
## Fotografa heróis e peças para os ícones do mural. Rode com tela (não headless).
func _ready()->void:
	Turno.salvar_ligado=false
	var s:Sala=load("res://jogo/sala/sala.tscn").instantiate();add_child(s);s.entrada_automatica=false;s.treinar()
	await get_tree().create_timer(.5).timeout
	s.atores.process_mode=Node.PROCESS_MODE_DISABLED
	var lista:Array=[]
	for t in ["guerreiro","ladino","cleriga","arqueira","bardo","mago","paladino","fiscal","galante"]: lista.append([t,true])
	for t in ["pilar","caldeirao","sino","estatua","portal","ralo","mola"]: lista.append([t,false])
	for x in lista:
		var n:Node2D
		if x[1]: n=s.chamar_heroi(StringName(x[0]),Vector2(600,350)); n.frente=0.35; n.entrando=9
		else: n=s.criar_peca(StringName(x[0]),Vector2(600,350))
		await get_tree().create_timer(.4).timeout
		var v:=SubViewport.new();v.size=Vector2i(192,192);v.transparent_bg=true;v.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(v)
		var raio:float=n.raio if x[1] else 26.0
		var des:Node2D=n.get_node("Desenho")
		n.remove_child(des)
		var base:=Node2D.new();base.position=Vector2(92,118);var e:float=2.0*(20.0/raio if x[1] else .98)*(0.86 if x[0] in ["mago","bardo"] else 1.0);base.scale=Vector2(e,e);v.add_child(base);base.add_child(des)
		if x[0]=="sino" or x[0]=="estatua" or x[0]=="pilar": base.position.y=138
		if x[0]=="mago" or x[0]=="bardo": base.position.y=130
		if x[0]=="ralo": base.position.y=100
		des.self_modulate=Color.WHITE
		await get_tree().create_timer(.3).timeout
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png("/tmp/ic_%s%s.png"%["heroi_" if x[1] else "icone_peca_",x[0]])
		v.free();n.free()
	get_tree().quit()
