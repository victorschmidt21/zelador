class_name Galante
extends Chefe
## Sir Galante, o lendário: chefe final. Investe em linha reta, salta, corta em
## sequência e se multiplica nos espelhos. Investida que acaba numa peça ou
## num obstáculo desarruma o cabelo dele, e aí ele fica tonto.

var alvo_salto := Vector2.ZERO

var _faltam := 0
var _fantasmas: Array = []


func _golpes() -> Dictionary:
	var longe := global_position.distance_to(alvo.global_position)
	var lista := {&"investida": 1.8 if longe > 200.0 else 1.0, &"salto": 1.4, &"sequencia": 2.2 if longe < 230.0 else 0.6}
	if fase >= 1:
		lista[&"espelho"] = 1.7
		lista[&"rosas"] = 1.3
	return lista


func _nova_fase() -> void:
	if fase == 1:
		chamou.emit(&"ladino", 2)
		chamou.emit(&"turista", 2)
	else:
		chamou.emit(&"bardo", 1)
		chamou.emit(&"ladino", 2)


func _comecar(g: StringName) -> void:
	match g:
		&"investida":
			_faltam = 1 + fase
			tempo = n("investida_preparo")
		&"salto":
			_faltam = 1 + int(fase >= 2)
			_pular()
		&"sequencia":
			_faltam = 3 + int(fase >= 2)
			_cortar()
		&"espelho": _espelhar()
		&"rosas":
			tempo = 0.8
			Efeitos.texto(global_position + Vector2(0, -90), "Para os meus fãs!", Traco.PLACA, 24)
			for p in espalhar(int(n("rosas_quantas")) + fase * 3, 4):
				Perigo.circulo(p, n("rosas_raio"), n("rosas_aviso") + randf() * 0.5, func() -> void:
					Efeitos.faiscas(p, 10, Color("ff7a9a"), 220.0)
					Som.tocar(&"golpe"))


func _seguir(g: StringName, dt: float) -> void:
	var ate := alvo.global_position - global_position
	match g:
		&"investida":
			if etapa == 0:
				if tempo > 0.16:
					frente = ate.angle()
				if tempo <= 0.0:
					etapa = 1
					tempo = n("investida_tempo")
					Som.tocar(&"golpe")
			else:
				velocity = Vector2.from_angle(frente) * n("investida_rapidez")
				passo += dt * 30.0
				Efeitos.rastro(global_position, Color(1, 0.85, 0.4, 0.4), 22.0)
				if ate.length() < raio + 24.0:
					alvo.apanhar(global_position, 520.0)
				if tempo <= 0.0:
					_emendar()
		&"salto":
			altura = sin(clampf(tempo / n("salto_tempo"), 0.0, 1.0) * PI) * 130.0
			velocity = (alvo_salto - global_position) / maxf(tempo, dt)
			if tempo <= 0.0:
				velocity = Vector2.ZERO
				altura = 0.0
				_faltam -= 1
				if fase >= 1:
					roda(Projetil.Tipo.LUZ, int(n("salto_estrelas")), 250.0, randf())
				if _faltam > 0:
					_pular()
				else:
					terminar(0.3)
		&"sequencia":
			if tempo <= 0.0:
				_faltam -= 1
				if _faltam > 0:
					empurrao = ate.normalized() * 620.0
					_cortar()
				else:
					terminar(0.25)
		&"espelho":
			if etapa == 0 and tempo <= 0.0:
				etapa = 1
				tempo = 0.3
			elif etapa == 1:
				velocity = Vector2.from_angle(frente) * 1500.0 if tempo > 0.12 else Vector2.ZERO
				if tempo <= 0.0:
					_fantasmas.clear()
					terminar(0.35)
		&"rosas":
			if tempo <= 0.0:
				terminar()


## Nas fases altas ele emenda uma investida na outra.
func _emendar() -> void:
	_faltam -= 1
	if _faltam > 0:
		etapa = 0
		tempo = n("investida_preparo") * 0.62
	else:
		terminar(0.3)


func _pular() -> void:
	firme = true
	tempo = n("salto_tempo")
	alvo_salto = Sala.atual.mapa.prender(alvo.global_position + alvo.velocity * 0.2, 45.0)
	set_collision_mask_value(5, false)
	var p := alvo_salto
	Perigo.circulo(p, n("salto_raio"), tempo, func() -> void:
		Efeitos.anel(p, n("salto_raio"), Traco.VERMELHO, 0.35)
		Efeitos.fumaca(p, 14, Color("e0c8b0"), 40.0)
		Efeitos.impacto(0.05, 15)
		Som.tocar(&"estatua"))


func _cortar() -> void:
	tempo = n("corte_aviso") * (1.35 if _faltam == 1 else 1.0)
	leque(n("corte_raio") * (1.25 if _faltam == 1 else 1.0), tempo, 1.5 if _faltam > 1 else 2.4)


## Vários Galantes, uma investida só: as faixas se cruzam onde o Zé está.
func _espelhar() -> void:
	firme = true
	tempo = n("espelho_aviso")
	_fantasmas.clear()
	var mapa := Sala.atual.mapa
	var quantos := 2 + fase
	var base := randf() * TAU
	for i in quantos:
		var a := base + PI * i / quantos
		var centro := alvo.global_position + Vector2.from_angle(randf() * TAU) * (0.0 if i == 0 else 90.0)
		var de := mapa.ate_a_parede(centro, Vector2.from_angle(a + PI), 420.0) + Vector2.from_angle(a) * 40.0
		var ate := mapa.ate_a_parede(centro, Vector2.from_angle(a), 420.0)
		if i == 0:
			global_position = mapa.prender(de, 40.0)
			frente = a
		else:
			_fantasmas.append([de, a])
		Perigo.faixa(de, ate, n("investida_largura") * 1.2, tempo, func() -> void:
			Som.tocar(&"golpe")
			Efeitos.impacto(0.0, 8)
			for k in 7:
				Efeitos.rastro(de.lerp(ate, k / 6.0), Color(1, 0.85, 0.5, 0.8), 34.0))
	Efeitos.texto(global_position + Vector2(0, -90), "Espelho, espelho meu!", Traco.PLACA, 24)
	Som.tocar(&"magia")


func fantasmas() -> Array:
	return _fantasmas if golpe == &"espelho" else []


func _esbarrar(em: Peca) -> void:
	if golpe != &"investida" or etapa != 1:
		return
	var c := get_slide_collision(0)
	var objeto := c.get_collider() as Objeto if c else null
	if em:
		em.reagir(Vector2.from_angle(frente))
	if objeto:
		objeto.golpe(Vector2.from_angle(frente))
		if objeto is Quebravel or objeto is Barril:
			return
	Efeitos.impacto(0.06, 13)
	Som.tocar(&"estatua")
	if em or objeto:
		Efeitos.texto(global_position + Vector2(0, -80), "Ai, meu cabelo!", Traco.PLACA, 24)
		tontear(n("tonto"))
	else:
		_emendar()
