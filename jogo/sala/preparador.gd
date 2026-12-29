class_name Preparador
extends Node2D
## Pegar e soltar peças com o mouse antes de abrir a porta.

const DISTANCIA_ENTRE_PECAS := 74.0
const ALCANCE_DO_MOUSE := 42.0
const RAPIDEZ_DO_CURSOR := 620.0

var na_mao: Peca = null
## Posição do cursor quando se joga no controle.
var cursor := Vector2(600, 300)

var _origem := Vector2.ZERO
var _clique := Vector2.ZERO
var _acabou_de_pegar := false

## Desenhado à parte para ficar por cima das peças.
var _desenho_cursor := Node2D.new()

@onready var sala: Sala = owner


func _ready() -> void:
	_desenho_cursor.z_index = 40
	_desenho_cursor.draw.connect(func() -> void:
		if Entrada.no_controle:
			Traco.bola(_desenho_cursor, cursor, 10, Traco.LARANJA, 4))
	add_child(_desenho_cursor)


func _process(dt: float) -> void:
	visible = sala.estado == Sala.Estado.PREPARAR
	if not visible:
		return
	if Entrada.no_controle:
		cursor += Input.get_vector(&"esquerda", &"direita", &"cima", &"baixo") * RAPIDEZ_DO_CURSOR * dt
		cursor = cursor.clamp(sala.mapa.piso.position, sala.mapa.piso.end)
	else:
		cursor = get_global_mouse_position()
	if na_mao:
		na_mao.global_position = cursor
	queue_redraw()
	_desenho_cursor.queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if sala.estado != Sala.Estado.PREPARAR:
		return
	if e.is_action_pressed(&"pegar_peca"):
		if na_mao:
			_soltar(cursor)
		else:
			_pegar(cursor)
		return
	if e.is_action_pressed(&"cancelar_peca") and na_mao:
		soltar_no_lugar()
		Som.tocar(&"pousar")
		return
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT:
		return
	var p := get_global_mouse_position()
	if e.pressed:
		if na_mao:
			_soltar(p)
		else:
			_pegar(p)
			_clique = p
			_acabou_de_pegar = true
	elif na_mao and _acabou_de_pegar:
		_acabou_de_pegar = false
		# Arrastou: solta agora. Só clicou: a peça segue o mouse até o próximo clique.
		if p.distance_to(_clique) > 14.0:
			_soltar(p)


func _pegar(p: Vector2) -> void:
	na_mao = peca_em(p)
	if na_mao:
		_origem = na_mao.position
		na_mao.z_index = 20
		Som.tocar(&"pegar")


func peca_em(p: Vector2) -> Peca:
	for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if p.distance_to(x.global_position + Vector2(0, -14)) < ALCANCE_DO_MOUSE:
			return x
	return null


func cabe(peca: Peca, p: Vector2) -> bool:
	if not sala.mapa.livre(p, 30.0):
		return false
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if p.distance_to(o.global_position) < o.raio + 26.0:
			return false
	if p.distance_to(sala.mapa.entrada) < 62.0:
		return false
	for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if x != peca and p.distance_to(x.global_position) < DISTANCIA_ENTRE_PECAS:
			return false
	return true


func _soltar(p: Vector2) -> void:
	if not cabe(na_mao, p):
		Som.tocar(&"desarme")
		return
	na_mao.global_position = p
	na_mao.z_index = 0
	na_mao = null
	Som.tocar(&"pousar")
	sala.guardar_pecas()
	Turno.salvar()


## Abriram a porta com uma peça no ar: ela volta para onde estava.
func soltar_no_lugar() -> void:
	if na_mao:
		na_mao.position = _origem
		na_mao.z_index = 0
		na_mao = null


func _draw() -> void:
	draw_polyline(Traco.elipse(sala.mapa.entrada + Vector2(0, 22), 38, 17), Color(Traco.PLACA, 0.7), 3, true)
	if na_mao:
		draw_arc(na_mao.global_position, 46, 0, TAU, 36, Traco.PLACA if cabe(na_mao, na_mao.global_position) else Traco.VERMELHO, 4, true)
	else:
		var x := peca_em(cursor)
		if x:
			draw_arc(x.global_position + Vector2(0, -8), 48, 0, TAU, 36, Traco.PLACA, 4, true)
