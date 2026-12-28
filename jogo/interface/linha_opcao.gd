class_name LinhaOpcao
extends Button
## Uma linha da tela de opções: barra de 0 a 10 ou liga/desliga.
## Setas ou direcional mudam o valor; clicar na barra escolhe o ponto.

signal mudou(valor: Variant)

const BARRA := Rect2(330, 8, 200, 20)

var rotulo := ""
var valor: Variant = 0


static func criar(texto: String, inicial: Variant, ao_mudar: Callable) -> LinhaOpcao:
	var l := LinhaOpcao.new()
	l.rotulo = texto
	l.valor = inicial
	l.theme_type_variation = &"Objeto"
	l.custom_minimum_size = Vector2(560, 36)
	l.mudou.connect(ao_mudar)
	return l


func _ready() -> void:
	pressed.connect(_ao_apertar)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _por(novo: Variant) -> void:
	if novo == valor:
		return
	valor = novo
	mudou.emit(valor)
	Som.tocar(&"foco", 0.0)
	queue_redraw()


func _ao_apertar() -> void:
	if valor is bool:
		_por(not valor)
		return
	var p := get_local_mouse_position()
	if not Entrada.no_controle and BARRA.grow(10).has_point(p):
		_por(clampi(roundi((p.x - BARRA.position.x) / BARRA.size.x * 10.0), 0, 10))
	else:
		_por((int(valor) + 1) % 11)


func _gui_input(e: InputEvent) -> void:
	var passo := int(e.is_action_pressed(&"ui_right", true)) - int(e.is_action_pressed(&"ui_left", true))
	if passo == 0:
		return
	accept_event()
	if valor is bool:
		_por(passo > 0)
	else:
		_por(clampi(int(valor) + passo, 0, 10))


func _draw() -> void:
	var fonte := get_theme_font(&"font", &"CartaNome")
	if has_focus():
		Traco.caixa(self, Rect2(-6, 0, size.x + 4, size.y), 8, Color("f7d58c"), 0)
	draw_string(fonte, Vector2(10, 25), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("3a2a45"))
	if valor is bool:
		Traco.caixa(self, Rect2(BARRA.position + Vector2(62, 0), Vector2(76, 22)), 9, Color("63a08e") if valor else Color("8a7f94"), 3)
		draw_string(fonte, BARRA.position + Vector2(62, 17), "sim" if valor else "não", HORIZONTAL_ALIGNMENT_CENTER, 76, 16, Traco.PLACA)
		return
	for i in 10:
		var r := Rect2(BARRA.position + Vector2(i * 20, 0), Vector2(15, BARRA.size.y))
		Traco.caixa(self, r, 3, Traco.LARANJA if i < int(valor) else Color("c9b99a"), 3)
