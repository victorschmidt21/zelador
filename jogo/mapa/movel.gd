class_name Movel
extends Node2D
## Máquina da copa, bebedouro e papel da ocorrência: encoste para usar.
## Só chama de novo depois que o Zé se afasta.

var id := &"maquina"
var usado := false
var _armado := true
var _t := 0.0


func _ready() -> void:
	add_to_group(&"moveis_da_sala")
	Traco.destacar(self)
	var l := Luz.criar({&"maquina": Color("ff9a9a"), &"bebedouro": Color("9fe0ff")}.get(id, Color("ffe7a8")), 0.9, 330.0, 0.02)
	l.position = Vector2(0, -20)
	add_child(l)
	var corpo := StaticBody2D.new()
	corpo.collision_layer = 1
	var f := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = 26.0
	f.shape = s
	corpo.add_child(f)
	add_child(corpo)


func _physics_process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if Sala.atual.estado != Sala.Estado.EXPLORAR:
		return
	var d := Sala.atual.zelador.global_position.distance_to(global_position)
	if d > 95.0:
		_armado = true
	elif d < 62.0 and _armado and not usado:
		_armado = false
		Sala.atual.usar_movel(self)


func _draw() -> void:
	Traco.sombra(self, Vector2(0, 20), 34)
	ObjetoDesenho.atlas().parte(self, id, Transform2D.IDENTITY, Color(0.62, 0.6, 0.68) if usado else Color.WHITE)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if not usado:
		var y := -92.0 + sin(_t * 3.0) * 5.0
		Traco.poligono(self, [Vector2(-10, y), Vector2(10, y), Vector2(0, y + 13)], Traco.LARANJA, 3)
