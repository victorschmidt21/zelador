class_name Guerreiro
extends Heroi
## Anda devagar e apara o martelo pela frente. Vira devagar: é preciso
## acertá-lo por trás, e a volta do martelo faz isso.

## Quanto maior, mais de frente o martelo precisa vir para ser aparado.
const ABERTURA_ESCUDO := 0.25

var preparando := 0.0
var sem_escudo := false
var golpeando := 0.0
var _recarga := 1.0


func _agir(dt: float) -> void:
	golpeando -= dt
	_recarga -= dt
	var ate := alvo.global_position - global_position
	virar_para(ate.angle(), dt)
	if preparando > 0.0:
		preparando -= dt
		if preparando <= 0.0:
			_golpear(ate)
	elif ate.length() > dados.golpe_distancia:
		andar_ate(alvo.global_position)
	elif _recarga <= 0.0:
		preparando = dados.golpe_preparo
		frente = ate.angle()


func _golpear(ate: Vector2) -> void:
	_recarga = dados.golpe_recarga
	golpeando = 0.15
	Som.tocar(&"golpe")
	if ate.length() < dados.golpe_alcance and absf(Vector2.from_angle(frente).angle_to(ate)) < 1.0:
		alvo.apanhar(global_position)


func _interromper() -> void:
	preparando = 0.0


## O desentupidor arranca. Diz se havia escudo para arrancar.
func perder_escudo() -> bool:
	if sem_escudo or not apararia(-Vector2.from_angle(frente)):
		return false
	sem_escudo = true
	return true


func apararia(direcao: Vector2) -> bool:
	return not sem_escudo and atordoado <= 0.0 and direcao.dot(Vector2.from_angle(frente)) <= -ABERTURA_ESCUDO


func bloqueia(direcao: Vector2) -> bool:
	if not apararia(direcao):
		return false
	empurrao += direcao * 150.0
	Som.tocar(&"bloqueio")
	Efeitos.texto(global_position + Vector2(0, -52), "Bloqueou!", Color("bcd6ff"), 18)
	Efeitos.faiscas(global_position - direcao * 20, 8, Color("bcd6ff"))
	Efeitos.impacto(0.03, 3)
	return true
