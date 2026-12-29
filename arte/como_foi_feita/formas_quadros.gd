extends Node
## Tira fotos das chamas e dos tiros desenhados em código, para o formas.py
## juntar tudo em arte/formas.png. Rode como cena, com tela, e passe a pasta:
##   godot --path . res://arte/como_foi_feita/formas_quadros.tscn -- /tmp/formas

const QUADROS := 16
## Uma volta inteira da chama, em segundos. As ondas são múltiplas de 6.
const VOLTA := TAU / 6.0
const AMPLIA := 6.0


func _ready() -> void:
	var pasta := OS.get_cmdline_user_args()[0]
	for i in QUADROS:
		var t := VOLTA * i / QUADROS
		await _foto(pasta, "fogo_%02d" % i, Rect2(-50, -68, 100, 90), func(c: CanvasItem) -> void:
			for k in 5:
				var r := 48.0
				_chama(c, Vector2((k - 2) * r * 0.36, sin(k * 2.3 + 1.0) * r * 0.24 + 4.0), r * (0.85 + 0.2 * sin(k * 2.0)), r * 0.2, t + k * 1.3, false))
		await _foto(pasta, "tocha_%02d" % i, Rect2(-17, -52, 34, 50), func(c: CanvasItem) -> void: _chama(c, Vector2(0, -8), 30.0, 11.0, t, true))
	for rebatido: int in 2:
		var cor := Traco.LARANJA if rebatido else Color("e6ecf2")
		await _foto(pasta, "flecha_%d" % rebatido, Rect2(-26, -14, 56, 28), func(c: CanvasItem) -> void:
			Traco.caixa(c, Rect2(-20, -2.5, 32, 5), 1, Color("c99a5b"), 2)
			Traco.poligono(c, [Vector2(10, -7), Vector2(23, 0), Vector2(10, 7)], cor, 3))
		await _foto(pasta, "faca_%d" % rebatido, Rect2(-22, -12, 52, 24), func(c: CanvasItem) -> void:
			Traco.poligono(c, [Vector2(-3, -5), Vector2(22, -2), Vector2(18, 4), Vector2(-3, 5)], cor, 3)
			Traco.caixa(c, Rect2(-15, -4, 13, 8), 2, Color("8a3b4a"), 3))
		await _foto(pasta, "multa_%d" % rebatido, Rect2(-18, -14, 36, 28), func(c: CanvasItem) -> void:
			Traco.caixa(c, Rect2(-11, -8, 22, 16), 2, Traco.LARANJA if rebatido else Traco.PLACA, 3)
			c.draw_line(Vector2(-6, -3), Vector2(6, -3), Traco.VERMELHO, 2.5)
			c.draw_line(Vector2(-6, 2), Vector2(3, 2), Color(Traco.TINTA, 0.6), 2))
	get_tree().quit()


func _foto(pasta: String, nome: String, area: Rect2, pintar: Callable) -> void:
	var v := SubViewport.new()
	v.size = Vector2i(area.size * AMPLIA)
	v.transparent_bg = true
	v.world_2d = World2D.new()
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var n := Node2D.new()
	n.position = -area.position * AMPLIA
	n.scale = Vector2(AMPLIA, AMPLIA)
	n.draw.connect(func() -> void: pintar.call(n))
	v.add_child(n)
	add_child(v)
	for i in 2:
		await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	v.queue_free()


## A chama de Tocha.chama(), com ondas que fecham a volta.
func _chama(c: CanvasItem, base: Vector2, alto: float, largo: float, t: float, contorno: bool) -> void:
	var camadas: Array = [[1.0, Color("ff6a1a")], [0.68, Color("ffb02e")], [0.36, Color("fff0a8")]]
	if contorno:
		camadas.push_front([1.2, Color(Traco.TINTA, 0.85)])
	for camada: Array in camadas:
		var k: float = camada[0]
		var a := alto * k * (1.0 + 0.12 * sin(t * 12.0 + k * 3.0))
		var w := largo * k
		var ponta := sin(t * 6.0 + k) * w * 0.45
		c.draw_colored_polygon(Tocha.contorno_da_chama(base + Vector2(0, (k - 1.0) * -2.0), a, w, ponta), camada[1])
