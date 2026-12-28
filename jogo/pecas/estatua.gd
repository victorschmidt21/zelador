class_name Estatua
extends Peca
## Tomba na direção do golpe e esmaga. Uma martelada a põe de pé de novo.

const LARGURA := 52.0

var tombada := false
var queda := 0.0

@onready var _colisao: CollisionShape2D = $Colisao


func _efeito(direcao: Vector2) -> void:
	tombada = true
	desarmada = true
	queda = direcao.angle()
	z_index = -1
	_colisao.set_deferred(&"disabled", true)
	for h in herois_perto(alcance() + 60.0):
		var ate := h.global_position - global_position
		var ao_longo := ate.dot(direcao)
		var de_lado := absf(ate.cross(direcao))
		if ao_longo > -20.0 and ao_longo < alcance() and de_lado < LARGURA + h.raio * 0.4:
			h.machucar(dano(), direcao * 160.0, true)
			h.atordoar(dados.duracao)
	for i in range(1, 5):
		Efeitos.faiscas(global_position + direcao * i * 40, 7, Color("cfc6b4"))
		Efeitos.fumaca(global_position + direcao * i * 42, 4, Color("cfc6b4"), 32.0)
	Som.tocar(&"estatua")
	Efeitos.impacto(0.09, 14)


func consertar() -> void:
	_levantar()
	super()


func restaurar() -> void:
	_levantar()
	super()


func _levantar() -> void:
	tombada = false
	z_index = 0
	_colisao.set_deferred(&"disabled", false)
