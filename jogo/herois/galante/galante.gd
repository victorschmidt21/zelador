class_name Galante
extends Heroi
## Sir Galante, o lendário. Investe em linha reta e salta com alvo marcado.
## Quando a investida acaba numa peça ou parede, ele fica tonto.

enum Golpe { ANDA, MIRA, CORRE, SALTA }

var golpe := Golpe.ANDA
var tempo_golpe := 0.0
var alvo_salto := Vector2.ZERO
var fase := 0

var _recarga := 1.2

@onready var d: DadosGalante = dados


func fases() -> Array:
	return Array(d.chama_fas_em)


func _agir(dt: float) -> void:
	_recarga -= dt
	tempo_golpe -= dt
	if fase < d.chama_fas_em.size() and vida < vida_maxima * d.chama_fas_em[fase]:
		fase += 1
		Efeitos.texto(global_position + Vector2(0, -80), "Fãs, comigo!", Traco.PLACA, 24)
		chamou.emit(&"ladino", 2)
	var ate := alvo.global_position - global_position
	match golpe:
		Golpe.ANDA:
			virar_para(ate.angle(), dt)
			if ate.length() > d.golpe_distancia:
				andar_ate(alvo.global_position, d.velocidade + fase * 14.0)
			if _recarga <= 0.0:
				if ate.length() > 220.0 or randf() < 0.5:
					golpe = Golpe.MIRA
					tempo_golpe = d.investida_preparo - fase * 0.1
				else:
					golpe = Golpe.SALTA
					tempo_golpe = d.salto_duracao
					alvo_salto = alvo.global_position
					set_collision_mask_value(5, false)
		Golpe.MIRA:
			if tempo_golpe > 0.2:
				frente = ate.angle()
			if tempo_golpe <= 0.0:
				golpe = Golpe.CORRE
				tempo_golpe = d.investida_duracao
				Som.tocar(&"golpe")
		Golpe.CORRE:
			velocity = Vector2.from_angle(frente) * d.investida_velocidade
			passo += dt * 30.0
			if ate.length() < raio + 22.0:
				alvo.apanhar(global_position, 520.0)
			if tempo_golpe <= 0.0:
				_descansar(1.1)
		Golpe.SALTA:
			altura = sin(clampf(tempo_golpe / d.salto_duracao, 0.0, 1.0) * PI) * 120.0
			velocity = (alvo_salto - global_position) / maxf(tempo_golpe, dt)
			if tempo_golpe <= 0.0:
				velocity = Vector2.ZERO
				_pousar()


func _pousar() -> void:
	altura = 0.0
	set_collision_mask_value(5, true)
	_descansar(1.5 - fase * 0.3)
	Efeitos.anel(global_position, d.salto_raio, Traco.VERMELHO, 0.35)
	Efeitos.fumaca(global_position, 14, Color("e0c8b0"), 40.0)
	Efeitos.impacto(0.05, 15)
	Som.tocar(&"estatua")
	if global_position.distance_to(alvo.global_position) < d.salto_raio:
		alvo.apanhar(global_position, 480.0)


func _descansar(tempo: float) -> void:
	golpe = Golpe.ANDA
	_recarga = tempo


func _esbarrar(em: Peca) -> void:
	if golpe != Golpe.CORRE:
		return
	if em:
		em.reagir(Vector2.from_angle(frente))
	_descansar(1.0)
	atordoado = d.tonto_na_peca if em else d.tonto_na_parede
	Efeitos.impacto(0.08, 14)
	Efeitos.texto(global_position + Vector2(0, -74), "Ai, meu cabelo!", Traco.PLACA, 22)
	Som.tocar(&"estatua")


## Tontura no meio de um golpe o cancela, exceto no ar.
func atordoar(tempo: float) -> void:
	if golpe == Golpe.SALTA:
		return
	super(tempo)
	golpe = Golpe.ANDA
