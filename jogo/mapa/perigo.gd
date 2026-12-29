class_name Perigo
extends Node2D
## Aviso no chão que vira dano: círculo, faixa ou cone. Todo golpe grande de
## chefe passa por aqui, para o jogador aprender uma linguagem só:
## o vermelho enche, e quando enche, dói.

enum Forma { CIRCULO, FAIXA, CONE, ANEL }

var forma := Forma.CIRCULO
var raio := 70.0
## Na faixa: comprimento (a largura é raio * 2). No cone: abertura em radianos.
var medida := 0.0
var aviso := 1.0
## Segundos que continua machucando depois de cair. 0 = um instante.
var dura := 0.0
var cor := Traco.VERMELHO
## Dano nos heróis que estiverem dentro.
var dano_herois := 0.0
var ao_cair := Callable()
var segue: Node2D = null

var _t := 0.0
var _caiu := false


static func circulo(p: Vector2, r: float, quando: float, ao_cair_ := Callable()) -> Perigo:
	return _novo(Forma.CIRCULO, p, r, 0.0, quando, ao_cair_)


static func faixa(de: Vector2, ate: Vector2, largura: float, quando: float, ao_cair_ := Callable()) -> Perigo:
	var f := _novo(Forma.FAIXA, de, largura / 2.0, de.distance_to(ate), quando, ao_cair_)
	f.rotation = (ate - de).angle()
	return f


static func cone(p: Vector2, angulo: float, abertura: float, r: float, quando: float, ao_cair_ := Callable()) -> Perigo:
	var c := _novo(Forma.CONE, p, r, abertura, quando, ao_cair_)
	c.rotation = angulo
	return c


static func _novo(f: Forma, p: Vector2, r: float, m: float, quando: float, ao_cair_: Callable) -> Perigo:
	var n := Perigo.new()
	n.forma = f
	n.position = p
	n.raio = r
	n.medida = m
	n.aviso = quando
	n.ao_cair = ao_cair_
	n.add_to_group(&"perigos")
	n.z_index = -1
	Sala.atual.atores.add_child(n)
	return n


func _ready() -> void:
	material = Traco.sem_luz()


func falta() -> float:
	return aviso - _t


func dentro(p: Vector2, folga := 0.0) -> bool:
	var q := (p - global_position).rotated(-rotation)
	match forma:
		Forma.FAIXA: return q.x > -folga and q.x < medida + folga and absf(q.y) < raio + folga
		Forma.CONE: return q.length() < raio + folga and absf(q.angle()) < medida / 2.0
		_: return q.length() < raio + folga


func _physics_process(dt: float) -> void:
	_t += dt
	if segue and is_instance_valid(segue) and not _caiu:
		global_position = segue.global_position
	if not _caiu and _t >= aviso:
		_caiu = true
		if ao_cair.is_valid():
			ao_cair.call()
		_ferir()
		if dura <= 0.0:
			remove_from_group(&"perigos")
	elif _caiu and dura > 0.0 and _t < aviso + dura:
		_ferir()
	if _t >= aviso + maxf(dura, 0.16):
		queue_free()
	queue_redraw()


func _ferir() -> void:
	var z := Sala.atual.zelador
	if dentro(z.global_position):
		z.apanhar(global_position + Vector2(0.1, 0) if forma != Forma.FAIXA else z.global_position + Vector2.from_angle(rotation + PI / 2), 300.0)
	if dano_herois > 0.0 and _t < aviso + 0.05:
		for h: Heroi in Heroi.todos:
			if dentro(h.global_position):
				h.machucar(dano_herois, global_position.direction_to(h.global_position) * 300.0, true)


func _contorno() -> PackedVector2Array:
	match forma:
		Forma.FAIXA: return PackedVector2Array([Vector2(0, -raio), Vector2(medida, -raio), Vector2(medida, raio), Vector2(0, raio)])
		Forma.CONE:
			var pts := PackedVector2Array([Vector2.ZERO])
			for i in 19:
				pts.append(Vector2.from_angle((i / 18.0 - 0.5) * medida) * raio)
			return pts
	return Traco.elipse(Vector2.ZERO, raio, raio, 0.0, TAU - 0.01, 40)


func _draw() -> void:
	if forma in [Forma.CIRCULO, Forma.ANEL] and raio < 170.0:
		_circulo()
		return
	var pts := _contorno()
	if _caiu:
		var some := clampf((aviso + maxf(dura, 0.16) - _t) / 0.16, 0.0, 1.0)
		if dura > 0.0:
			draw_colored_polygon(pts, Color(cor, 0.5 * some))
			for i in 5:
				var k := fposmod(_t * 0.9 + i * 0.21, 1.0)
				Formas.disco(self, Vector2.from_angle(i * 2.4) * raio * 0.6, 7.0 * sin(k * PI), Color(cor.lightened(0.4), 0.8 * some))
			var borda := pts.duplicate()
			borda.append(pts[0])
			draw_polyline(borda, Color(cor.darkened(0.3), some), 4, true)
		elif Opcoes.claroes:
			draw_colored_polygon(pts, Color(1, 0.9, 0.8, 0.7 * some))
		return
	var k := clampf(_t / aviso, 0.0, 1.0)
	draw_colored_polygon(pts, Color(cor, 0.16 + 0.08 * k))
	match forma:
		Forma.FAIXA: draw_rect(Rect2(0, -raio * k, medida, raio * 2.0 * k), Color(cor, 0.24))
		Forma.CONE: draw_colored_polygon(Transform2D().scaled(Vector2(maxf(k, 0.02), maxf(k, 0.02))) * pts, Color(cor, 0.24))
		_: draw_circle(Vector2.ZERO, raio * k, Color(cor, 0.24))
	var fechado := pts.duplicate()
	fechado.append(pts[0])
	draw_polyline(fechado, Color(cor, 0.95), 4, true)


## O perigo redondo é o mais comum: sai inteiro das formas prontas.
func _circulo() -> void:
	if not _caiu:
		var k := clampf(_t / aviso, 0.0, 1.0)
		Formas.disco(self, Vector2.ZERO, raio, Color(cor, 0.16 + 0.08 * k))
		Formas.disco(self, Vector2.ZERO, raio * k, Color(cor, 0.24))
		Formas.anel(self, Vector2.ZERO, raio, 4, Color(cor, 0.95))
		return
	var some := clampf((aviso + maxf(dura, 0.16) - _t) / 0.16, 0.0, 1.0)
	if dura > 0.0:
		Formas.disco(self, Vector2.ZERO, raio, Color(cor, 0.5 * some))
		for i in 5:
			var k := fposmod(_t * 0.9 + i * 0.21, 1.0)
			Formas.disco(self, Vector2.from_angle(i * 2.4) * raio * 0.6, 7.0 * sin(k * PI), Color(cor.lightened(0.4), 0.8 * some))
		Formas.anel(self, Vector2.ZERO, raio, 4, Color(cor.darkened(0.3), some))
	elif Opcoes.claroes:
		Formas.disco(self, Vector2.ZERO, raio, Color(1, 0.9, 0.8, 0.7 * some))
