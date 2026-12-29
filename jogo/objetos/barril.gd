class_name Barril
extends Objeto
## Barril de óleo. Uma pancada acende o pavio; meio segundo depois, bum.
## Machuca todo mundo, inclusive o Zé.

const PAVIO := 0.55
const RAIO := 135.0
const DANO := 62.0

var aceso := -1.0


func golpe(direcao: Vector2) -> void:
	if aceso >= 0.0:
		return
	aceso = PAVIO
	balanco = 0.3
	Som.tocar(&"fogo")
	# A pancada empurra o barril: dá para mirar a explosão.
	create_tween().tween_property(self, "position", Sala.atual.mapa.prender(position + direcao * 70.0), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _physics_process(dt: float) -> void:
	super(dt)
	if aceso < 0.0:
		return
	aceso -= dt
	if aceso < 0.0:
		_explodir()


func _explodir() -> void:
	remove_from_group(&"objetos")
	Efeitos.anel(global_position, RAIO, Traco.LARANJA, 0.35)
	Efeitos.clarao(global_position, 120.0, Color("ffb35a"))
	Efeitos.faiscas(global_position, 26, Traco.LARANJA, 460.0)
	Efeitos.fumaca(global_position, 14, Color("6a5a70"), 46.0)
	Efeitos.impacto(0.05, 15)
	Som.tocar(&"explosao")
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if global_position.distance_to(h.global_position) < RAIO + h.raio * 0.5:
			h.machucar(DANO, global_position.direction_to(h.global_position) * 620.0, true)
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if global_position.distance_to(o.global_position) < RAIO:
			o.golpe(global_position.direction_to(o.global_position))
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if global_position.distance_to(p.global_position) < RAIO:
			p.reagir(global_position.direction_to(p.global_position))
	var z := Sala.atual.zelador
	if global_position.distance_to(z.global_position) < RAIO * 0.8:
		z.apanhar(global_position, 460.0)
	for i in 3:
		Sala.atual.fogo.acender(global_position + Vector2.from_angle(i * 2.1) * 40.0, 34.0, 1.6)
	queue_free()
