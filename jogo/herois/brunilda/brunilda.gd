class_name Brunilda
extends Chefe
## Brunilda, a Bárbara: chefe da Masmorra. Ela também arremessa e chama de
## volta: o machado vai e volta, e dá para devolvê-lo com a vassoura.
## O rodopio termina em tontura: é a hora de bater.

var _rumo_giro := Vector2.RIGHT
var _raspou := 0.0


func _golpes() -> Dictionary:
	var perto := global_position.distance_to(alvo.global_position) < 190.0
	return {
		&"machado": 1.0 if perto else 2.2,
		&"salto": 1.6,
		&"rodopio": 1.4,
		&"corte": 2.4 if perto else 0.1,
	}


func _nova_fase() -> void:
	chamou.emit(&"turista", 3 if fase == 1 else 4)


func _comecar(g: StringName) -> void:
	match g:
		&"machado": tempo = n("machado_mira") * (0.8 if fase == 2 else 1.0)
		&"salto": _pular()
		&"rodopio":
			tempo = n("rodopio_preparo")
			Som.tocar(&"golpe")
		&"corte":
			tempo = n("corte_aviso")
			leque(n("corte_raio"), tempo)


func _seguir(g: StringName, dt: float) -> void:
	var ate := alvo.global_position - global_position
	match g:
		&"machado":
			if etapa == 0:
				if tempo > 0.2:
					frente = ate.angle()
				if tempo <= 0.0:
					# Mais fases, mais machados, abertos em leque.
					for i in fase + 1:
						var a := frente + (i - fase / 2.0) * 0.38
						var m := Projetil.disparar(Projetil.Tipo.MACHADO, global_position + Vector2.from_angle(a) * 30.0, Vector2.from_angle(a) * n("machado_rapidez"))
						m.volta_para = self
					Som.tocar(&"arremesso", 0.0, 0.7)
					etapa = 1
					tempo = 1.7
			elif tempo <= 0.0 or not get_tree().get_nodes_in_group(&"projeteis").any(func(p: Projetil) -> bool: return p.tipo == Projetil.Tipo.MACHADO and not p.rebatido):
				terminar()
			else:
				andar_ate(alvo.global_position, d.velocidade * 0.5)
		&"salto":
			altura = sin(clampf(tempo / n("salto_aviso"), 0.0, 1.0) * PI) * 150.0
			velocity = (_alvo_salto - global_position) / maxf(tempo, dt)
			if tempo <= 0.0:
				velocity = Vector2.ZERO
				altura = 0.0
				etapa += 1
				if etapa <= fase:
					_pular()
				else:
					terminar(0.25)
		&"rodopio": _rodopiar(ate, dt)
		&"corte":
			if tempo <= 0.0:
				etapa += 1
				if etapa <= fase:
					tempo = n("corte_aviso") * 0.75
					empurrao = ate.normalized() * 480.0
					leque(n("corte_raio"), tempo)
				else:
					terminar()


var _alvo_salto := Vector2.ZERO


func _pular() -> void:
	firme = true
	tempo = n("salto_aviso") * (1.0 if etapa == 0 else 0.8)
	_alvo_salto = Sala.atual.mapa.prender(alvo.global_position + alvo.velocity * 0.25, 45.0)
	frente = global_position.angle_to_point(_alvo_salto)
	set_collision_mask_value(5, false)
	Perigo.circulo(_alvo_salto, n("salto_raio"), tempo, func() -> void:
		Efeitos.anel(_alvo_salto, n("salto_raio"), Traco.VERMELHO, 0.35)
		Efeitos.fumaca(_alvo_salto, 14, Color("e0c8b0"), 40.0)
		Efeitos.impacto(0.05, 15)
		Som.tocar(&"estatua")
		for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
			if o.global_position.distance_to(_alvo_salto) < n("salto_raio"):
				o.golpe(_alvo_salto.direction_to(o.global_position)))


## Persegue girando. Na última fase vira bola de fliperama entre as paredes.
func _rodopiar(ate: Vector2, dt: float) -> void:
	if etapa == 0:
		frente += dt * 9.0
		if tempo <= 0.0:
			etapa = 1
			tempo = n("rodopio_tempo") + fase * 0.5
			_rumo_giro = Vector2(signf(ate.x), signf(ate.y)).normalized() if ate != Vector2.ZERO else Vector2.ONE.normalized()
			firme = true
		return
	frente += dt * 24.0
	passo += dt * 26.0
	_raspou -= dt
	if fase >= 2:
		velocity = _rumo_giro * n("rodopio_pinball")
	else:
		_rumo_giro = _rumo_giro.lerp(ate.normalized(), minf(1.0, dt * 2.6))
		velocity = _rumo_giro.normalized() * n("rodopio_rapidez") * (1.0 + fase * 0.18)
	if ate.length() < n("rodopio_raio"):
		alvo.apanhar(global_position, 460.0)
	if _raspou <= 0.0:
		_raspou = 0.24
		Som.tocar(&"vassoura", 0.1, 0.75)
		for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
			if o.global_position.distance_to(global_position) < n("rodopio_raio") + o.raio:
				o.golpe(global_position.direction_to(o.global_position))
	if tempo <= 0.0:
		Efeitos.texto(global_position + Vector2(0, -84), "Tudo... gira...", Traco.PLACA, 22)
		tontear(n("tontura"))


func _esbarrar(_em: Peca) -> void:
	if golpe == &"rodopio" and etapa == 1 and fase >= 2:
		var c := get_slide_collision(0)
		if c:
			_rumo_giro = _rumo_giro.bounce(c.get_normal()).normalized()
			Efeitos.impacto(0.0, 6)
			Som.tocar(&"parede")
