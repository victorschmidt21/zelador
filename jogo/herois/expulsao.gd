class_name Expulsao
extends Node2D
## Herói que já perdeu e sai voando, girando, para fora da cena.

var boneco: Boneco
var tamanho := 1.0
var lado := 1.0
var impulso := Vector2.ZERO

var _t := 0.0


func _ready() -> void:
	add_to_group(&"ecos")
	z_index = 12
	Traco.destacar(self)


func _process(dt: float) -> void:
	_t += dt
	position += impulso * dt
	impulso.y += 900.0 * dt
	modulate.a = clampf((0.75 - _t) * 4.0, 0.0, 1.0)
	queue_redraw()
	if _t > 0.75:
		queue_free()


func _draw() -> void:
	var k := tamanho * (1.0 + _t * 0.35)
	var raiz := Transform2D(_t * 11.0 * lado, Vector2(k * lado, k), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 10))
	var tronco := boneco.corpo(self, raiz, _t * 30.0, 0.0, true)
	boneco.d.parte(self, &"braco", tronco * Transform2D(-0.9 + sin(_t * 30.0) * 0.5, boneco.d.ombro))
