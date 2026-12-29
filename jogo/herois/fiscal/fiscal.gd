class_name Fiscal
extends Chefe
## Dona Norma: chefe do Arquivo Morto. Carimba onde o zelador pisa, solta
## multas em leque e em espiral, some e aparece, e interdita peças.
## Carimbo que cai numa peça a aciona, e multa devolvida dói nela.

var peca_alvo: Peca = null

var _faltam := 0
var _giro := 0.0
var _recarga_interdicao := 7.0
var _auditoria := 2.0


func _golpes() -> Dictionary:
	var lista := {&"carimbos": 1.7, &"multa": 1.6, &"marcha": 1.3}
	if fase >= 1:
		lista[&"espiral"] = 1.5
		lista[&"sumico"] = 1.3
	if _recarga_interdicao <= 0.0 and _peca_livre():
		lista[&"interdita"] = 1.6
	return lista


func _nova_fase() -> void:
	if fase == 1:
		chamou.emit(&"guerreiro", 2)
	else:
		chamou.emit(&"arqueira", 1)
		chamou.emit(&"paladino", 1)


func _andar(ate: Vector2, _dt: float) -> void:
	if ate.length() > 260.0 or not vendo():
		andar_ate(alvo.global_position)
	elif ate.length() < 150.0:
		afastar_de(alvo.global_position)


func _agir(dt: float) -> void:
	_recarga_interdicao -= dt
	# Na auditoria geral, carimbos caem o tempo todo.
	if fase >= 2 and gritando <= 0.0:
		_auditoria -= dt
		if _auditoria <= 0.0:
			_auditoria = n("auditoria_intervalo")
			_carimbar(espalhar(1, 1)[0])
	super(dt)


func _comecar(g: StringName) -> void:
	match g:
		&"carimbos":
			_faltam = 4 + fase * 2
			tempo = 0.25
		&"multa":
			_faltam = 1 + int(fase >= 1)
			tempo = n("multa_preparo")
		&"marcha":
			tempo = 0.55
			frente = global_position.angle_to_point(alvo.global_position)
		&"espiral":
			tempo = n("espiral_tempo")
			_giro = randf() * TAU
			_faltam = 0
			Efeitos.texto(global_position + Vector2(0, -84), "Em três vias!", Traco.PLACA, 24)
		&"sumico":
			tempo = n("sumico_aviso")
			_sumir()
		&"interdita":
			peca_alvo = _peca_livre()
			_faltam = 0
			_recarga_interdicao = n("interdicao_recarga")
			tempo = 6.0


func _seguir(g: StringName, dt: float) -> void:
	var ate := alvo.global_position - global_position
	match g:
		&"carimbos":
			frente = ate.angle()
			if tempo <= 0.0:
				# Alterna: em cima dele e um pouco à frente de para onde ele corre.
				_carimbar(alvo.global_position + (alvo.velocity * 0.4 if _faltam % 2 else Vector2.ZERO))
				_faltam -= 1
				tempo = n("carimbo_intervalo")
				if _faltam <= 0:
					terminar(0.35)
		&"multa":
			if tempo > 0.18:
				frente = ate.angle()
			if tempo <= 0.0:
				_multar()
				_faltam -= 1
				tempo = 0.5
				if _faltam <= 0:
					terminar()
		&"marcha":
			if tempo <= 0.0:
				_marchar()
				terminar(0.7)
		&"espiral":
			_giro += dt * 2.5
			frente = _giro
			if tempo < n("espiral_tempo") - _faltam * 0.105:
				_faltam += 1
				for i in 2 + int(fase >= 2):
					var a := _giro + TAU * i / (2 + int(fase >= 2))
					Projetil.disparar(Projetil.Tipo.MULTA, global_position + Vector2.from_angle(a) * 26.0, Vector2.from_angle(a) * n("espiral_rapidez"))
				if _faltam % 3 == 0:
					Som.tocar(&"flecha")
			if tempo <= 0.0:
				terminar(0.4)
		&"sumico":
			if tempo <= 0.0:
				terminar(0.2)
		&"interdita": _interditar(dt)


func _carimbar(p: Vector2) -> void:
	p = Sala.atual.mapa.prender(p, 20.0)
	var r := n("carimbo_raio")
	Perigo.circulo(p, r, n("carimbo_queda"), func() -> void:
		Efeitos.anel(p, r, Traco.VERMELHO, 0.3)
		Efeitos.fumaca(p, 6, Color("e0c8b0"), 30.0)
		Efeitos.texto(p, ["REPROVADO", "INDEFERIDO", "NEGADO"].pick_random(), Traco.VERMELHO, 20)
		Efeitos.impacto(0.02, 7)
		Som.tocar(&"carimbo")
		for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
			if p.distance_to(x.global_position) < r:
				x.reagir(p.direction_to(x.global_position) if p != x.global_position else Vector2.DOWN)
		for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
			if p.distance_to(o.global_position) < r:
				o.golpe(p.direction_to(o.global_position)))


## Fileiras de carimbos que avançam pela sala, uma batida atrás da outra.
func _marchar() -> void:
	var linhas := 1 + fase
	for l in linhas:
		var a := frente + (l - (linhas - 1) / 2.0) * 0.55
		var dir := Vector2.from_angle(a)
		for i in 9:
			var p := global_position + dir * (90.0 + i * 92.0)
			if Sala.atual.mapa.solido(p):
				break
			Perigo.circulo(p, 56.0, n("marcha_aviso") + i * n("marcha_passo"), func() -> void:
				Som.tocar(&"carimbo")
				Efeitos.fumaca(p, 3, Color("e0c8b0"), 26.0)
				Efeitos.impacto(0.0, 5))


func _multar() -> void:
	var quantas := int(n("multa_folhas")) + fase
	for i in quantas:
		var a := frente + (float(i) / (quantas - 1) - 0.5) * n("multa_abertura")
		Projetil.disparar(Projetil.Tipo.MULTA, global_position + Vector2.from_angle(a) * 24.0, Vector2.from_angle(a) * n("multa_velocidade"))
	Som.tocar(&"flecha")
	Efeitos.texto(global_position + Vector2(0, -84), ["Multa!", "Irregular!", "Sem alvará!"].pick_random(), Traco.PLACA, 22)


## "Volto em cinco minutos." Volta em um segundo, em cima de você.
func _sumir() -> void:
	firme = true
	Efeitos.fumaca(global_position, 14, Color("d9cfe6"), 38.0)
	Som.tocar(&"magia")
	var p := Sala.atual.mapa.prender(alvo.global_position + alvo.velocity * 0.3, 45.0)
	global_position = p
	altura = 420.0
	create_tween().tween_property(self, "altura", 0.0, 0.2).set_delay(n("sumico_aviso") - 0.2)
	Perigo.circulo(p, n("sumico_raio"), n("sumico_aviso"), func() -> void:
		Efeitos.anel(p, n("sumico_raio"), Traco.VERMELHO, 0.4)
		Efeitos.fumaca(p, 14, Color("e0c8b0"), 40.0)
		Efeitos.impacto(0.06, 16)
		Som.tocar(&"estatua"))


func _peca_livre() -> Peca:
	var melhor: Peca = null
	var menor := 420.0
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		var dist := global_position.distance_to(p.global_position)
		if not p.desarmada and dist < menor:
			menor = dist
			melhor = p
	return melhor


## Vai até a peça e cola a fita. Uma pancada forte ou o sino interrompe.
func _interditar(dt: float) -> void:
	if tempo <= 0.0 or not is_instance_valid(peca_alvo) or peca_alvo.desarmada:
		terminar()
		return
	if global_position.distance_to(peca_alvo.global_position) > peca_alvo.dados.raio + raio + 16.0:
		andar_ate(peca_alvo.global_position, d.velocidade * 1.5)
		frente = velocity.angle()
		return
	_faltam += 1
	if _faltam * dt > n("interdicao_tempo"):
		peca_alvo.desarmar()
		Efeitos.texto(global_position + Vector2(0, -84), "Interditado!", Traco.AMARELO, 24)
		terminar()
