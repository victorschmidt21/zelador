@abstract
class_name Objeto
extends StaticBody2D
## Coisas da sala que não são peças do Zé: caixotes, barris, estantes, espinhos.
## Também reagem ao martelo e às outras armas. Os números estão no alto de cada classe.

var tipo := &""
var raio := 24.0
var balanco := 0.0
## Rente ao chão: ninguém esbarra.
var rasteiro := false
var tempo := 0.0


static func criar(qual: StringName, p: Vector2) -> Objeto:
	var o: Objeto
	match qual:
		&"barril": o = Barril.new()
		&"espinho": o = Espinho.new()
		&"chapa": o = Chapa.new()
		&"estante": o = Estante.new()
		&"lustre": o = Lustre.new()
		&"coluna", &"fogao", &"armario", &"armadura", &"leito", &"prateleira": o = Obstaculo.new()
		_: o = Quebravel.new()
	o.tipo = qual
	o.position = p
	return o


func _ready() -> void:
	add_to_group(&"objetos")
	collision_layer = 0 if rasteiro else _camada()
	collision_mask = 0
	var f := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = raio * 0.86
	f.shape = s
	add_child(f)
	var d := ObjetoDesenho.new()
	add_child(d)
	if rasteiro:
		z_index = -2


## 16 = heróis e Zé esbarram, o martelo atravessa. 1 = parede também para o martelo.
func _camada() -> int:
	return 16


func _physics_process(dt: float) -> void:
	tempo += dt
	balanco -= dt


## Levou uma pancada de arma, de herói arremessado ou de chefe.
@abstract func golpe(direcao: Vector2) -> void


## Impede a passagem de flechas e tiros?
func barra_tiro() -> bool:
	return not rasteiro
