class_name ObjetoDesenho
extends Node2D
## Desenho dos objetos da sala, com as partes de arte/personagens/objetos.tres.

static var _d: DadosBoneco

var _alto := Node2D.new()
## Falta redesenhar: mudou, ou estava se mexendo no quadro passado.
var _deve := true
var _antes := 0

@onready var o: Objeto = get_parent()


static func atlas() -> DadosBoneco:
	if _d == null:
		_d = Acervo.pegar("res://arte/personagens/objetos.tres")
	return _d


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Traco.destacar(self)
	if o is Lustre:
		# O lustre pende acima de todo mundo.
		_alto.z_index = 8
		_alto.draw.connect(_lustre)
		Traco.destacar(_alto)
		add_child(_alto)
		var l := Luz.criar(Color("ffd98a"), 0.8, 420.0, 0.06)
		l.position = (o as Lustre).alvo
		_alto.add_child(l)
	elif o is Chapa:
		material = null


## Caixote, coluna e estante parados não se redesenham: só quando balançam ou
## mudam de estado, e mais uma vez no fim, para pousar no lugar certo.
func _process(_dt: float) -> void:
	var mexe := se_mexe()
	var agora := _estado()
	_deve = _deve or mexe or agora != _antes
	_antes = agora
	if _deve and Plataforma.vale_desenhar(global_position):
		_deve = mexe
		queue_redraw()
		if o is Lustre:
			_alto.queue_redraw()


func se_mexe() -> bool:
	if o.balanco > 0.0 or o is Lustre:
		return true
	if o is Espinho:
		return (o as Espinho).fase() == 1
	if o is Chapa:
		return (o as Chapa).calor() > 0.0
	return o is Barril and (o as Barril).aceso >= 0.0


func _estado() -> int:
	if o is Espinho:
		return (o as Espinho).fase()
	if o is Estante:
		return int((o as Estante).tombada)
	return 0


func _draw() -> void:
	var b := sin(o.balanco * 50.0) * 6.0 * maxf(o.balanco, 0.0)
	var base := Transform2D(0.0, Vector2(b, 0))
	var a := ObjetoDesenho.atlas()
	if o is Espinho:
		var e := o as Espinho
		a.parte(self, &"espinho_base", base)
		var f := e.fase()
		if f > 0:
			var k := 1.0 if f == 2 else 0.3 + 0.08 * sin(e.tempo * 60.0)
			a.parte(self, &"espinho", Transform2D(0.0, Vector2(1, k), 0.0, Vector2(b, 14.0 * (1.0 - k))))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if f == 1:
			draw_rect(Rect2(-37, -37, 74, 74), Color(Traco.VERMELHO, 0.35 + 0.2 * sin(e.tempo * 30.0)), false, 4)
	elif o is Chapa:
		var q := (o as Chapa).calor()
		a.parte(self, &"chapa", base)
		if q > 0.0:
			a.parte(self, &"chapa_quente", base, Color(1.3, 1.1, 1.0, q))
			draw_set_transform_matrix(Transform2D.IDENTITY)
			for i in 3:
				var k := fposmod(o.tempo * 0.7 + i * 0.33, 1.0)
				Formas.risco(self, Vector2(-22 + i * 22, 10 - k * 40), Vector2(-20 + i * 22 + sin(k * 9.0) * 5.0, -2 - k * 40), 5, Color(1, 0.8, 0.6, 0.45 * q * (1.0 - k)))
	elif o is Estante and (o as Estante).tombada:
		var e := o as Estante
		var t := Transform2D(e.queda, Vector2.ZERO)
		a.parte(self, &"estante_caida", t)
	elif o is Lustre:
		Traco.sombra(self, Vector2(0, 14), 18)
		a.parte(self, &"gancho", base)
	elif o is Barril:
		var br := o as Barril
		Traco.sombra(self, Vector2(0, 18), 24)
		var susto := 1.0 + (0.12 * absf(sin(o.tempo * 40.0)) if br.aceso >= 0.0 else 0.0)
		a.parte(self, &"barril", base.scaled_local(Vector2(susto, susto)), Color(1.9, 1.3, 1.1) if br.aceso >= 0.0 and int(o.tempo * 16.0) % 2 else Color.WHITE)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if br.aceso >= 0.0:
			Formas.anel(self, Vector2.ZERO, Barril.RAIO, 4, Color(Traco.VERMELHO, 0.8))
			Formas.chama(self, Vector2(6, -34), o.tempo, 0.54)
	else:
		Traco.sombra(self, Vector2(0, 20), o.raio + 8.0)
		if a.tem(o.tipo):
			a.parte(self, o.tipo, base)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _lustre() -> void:
	var l := o as Lustre
	var p := l.alvo
	var pronto := l.espera <= 0.0
	# Sombra e círculo no chão mostram onde ele cai.
	Formas.brilho(_alto, Rect2(p - Vector2(100, 50), Vector2(200, 100)), Color(0.05, 0.02, 0.09, 0.55))
	Formas.anel(_alto, p, Lustre.RAIO, 3, Color(Traco.AMARELO, 0.4 if pronto else 0.12))
	var alto := (1.0 - l.descida) * 250.0
	var transparencia := 0.5 if l.descida < 0.2 else 1.0
	var c := p + Vector2(sin(o.tempo * 1.3) * 5.0 * (1.0 - l.descida), -alto)
	_alto.draw_line(c + Vector2(0, -40), c + Vector2(0, -700), Color(Traco.TINTA, transparencia), 5)
	ObjetoDesenho.atlas().parte(_alto, &"lustre", Transform2D(0.0, c), Color(1, 1, 1, transparencia))
	_alto.draw_set_transform_matrix(Transform2D.IDENTITY)
