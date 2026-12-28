class_name Porta
extends Node2D
## As duas folhas da porta. Abrem quando um grupo entra e fecham sozinhas.

@onready var _esquerda: Sprite2D = $Esquerda
@onready var _direita: Sprite2D = $Direita

var _luz := Luz.criar(Color("ff9a4a"), 0.0, 520.0, 0.08)
var _t: Tween


func _ready() -> void:
	_luz.position = Vector2(600, 130)
	add_child(_luz)


func abrir(por := 1.4) -> void:
	if _t:
		_t.kill()
	_t = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_t.tween_method(_posicao, 0.0, 1.0, 0.18)
	_t.tween_interval(por)
	_t.set_trans(Tween.TRANS_BOUNCE)
	_t.tween_method(_posicao, 1.0, 0.0, 0.45)


## 0 = fechada, 1 = aberta.
func _posicao(k: float) -> void:
	_esquerda.scale.x = lerpf(0.5, 0.09, k)
	_direita.scale.x = lerpf(0.5, 0.09, k)
	_luz.forca = 0.8 * clampf(k, 0.0, 1.0)
