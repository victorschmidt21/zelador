class_name Estante
extends Objeto
## Estante de arquivo morto: tomba para o lado da pancada e soterra quem estiver lá.

const DANO := 68.0
const COMPRIMENTO := 170.0
const LARGURA := 62.0

var tombada := false
var queda := 0.0


func _init() -> void:
	raio = 30.0


func golpe(direcao: Vector2) -> void:
	if tombada:
		return
	tombada = true
	# Cai reta: para cima, para baixo ou para os lados.
	var d := Vector2(signf(direcao.x), 0) if absf(direcao.x) > absf(direcao.y) else Vector2(0, signf(direcao.y))
	if d == Vector2.ZERO:
		d = Vector2.DOWN
	queda = d.angle()
	collision_layer = 0
	z_index = -1
	remove_from_group(&"objetos")
	Som.tocar(&"estatua")
	Efeitos.impacto(0.07, 13)
	for i in range(1, 5):
		Efeitos.fumaca(global_position + d * i * 40.0, 4, Color("e9dcc0"), 32.0)
		Efeitos.faiscas(global_position + d * i * 40.0, 5, Color("f3ead4"))
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := h.global_position - global_position
		if ate.dot(d) > -20.0 and ate.dot(d) < COMPRIMENTO and absf(ate.cross(d)) < LARGURA + h.raio * 0.4:
			h.machucar(DANO, d * 180.0, true)
			h.atordoar(1.2)
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		# Dominó: uma derruba a outra.
		var ate := o.global_position - global_position
		if ate.dot(d) > 10.0 and ate.dot(d) < COMPRIMENTO and absf(ate.cross(d)) < LARGURA:
			o.golpe(d)


func barra_tiro() -> bool:
	return not tombada
