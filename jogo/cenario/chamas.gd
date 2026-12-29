class_name Chamas
extends Node2D
## Desenha de uma vez as chamas e os clarões de todas as tochas da sala.

var tochas: Array[Tocha] = []

var _calor := Node2D.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 1
	material = Traco.sem_luz()
	_calor.material = Traco.soma()
	_calor.show_behind_parent = true
	_calor.draw.connect(func() -> void:
		for t in tochas:
			if t.visible and Plataforma.vale_desenhar(t.position):
				t.desenhar_calor(_calor, t.position))
	add_child(_calor)


func _process(_dt: float) -> void:
	# A chama não precisa de 60 desenhos por segundo no console.
	if not is_visible_in_tree() or (Plataforma.switch and Engine.get_process_frames() % 2 == 0):
		return
	queue_redraw()
	_calor.queue_redraw()


func _draw() -> void:
	for t in tochas:
		if t.visible and Plataforma.vale_desenhar(t.position):
			t.desenhar_chama(self, t.position)
