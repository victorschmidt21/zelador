class_name Lustre
extends Objeto
## Lustre do salão, preso por uma corda num gancho. Bata no gancho: ele cai no
## círculo marcado no chão. Depois sobe sozinho.

const RAIO := 118.0
const DANO := 90.0
const RECARGA := 13.0

## Onde cai, a partir do gancho.
var alvo := Vector2(0, 130)
## 0 = no alto, 1 = no chão.
var descida := 0.0
var espera := 0.0


func _init() -> void:
	raio = 20.0


func _ready() -> void:
	super()
	for d: Vector2 in [Vector2(0, 130), Vector2(0, -130), Vector2(130, 0), Vector2(-130, 0)]:
		if Sala.atual.mapa.livre(position + d, 50.0):
			alvo = d
			break


func golpe(_direcao: Vector2) -> void:
	if espera > 0.0:
		return
	espera = RECARGA
	balanco = 0.3
	Som.tocar(&"desarme")
	create_tween().tween_property(self, "descida", 1.0, 0.28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).finished.connect(_cair)


func _physics_process(dt: float) -> void:
	super(dt)
	if espera > 0.0:
		espera -= dt
		if espera < RECARGA - 3.0 and descida > 0.0:
			descida = maxf(0.0, descida - dt * 0.5)


func _cair() -> void:
	var p := global_position + alvo
	Som.tocar(&"estatua")
	Som.tocar(&"quebra")
	Efeitos.impacto(0.08, 16)
	Efeitos.anel(p, RAIO, Traco.AMARELO, 0.35)
	Efeitos.faiscas(p, 26, Traco.AMARELO, 420.0)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h.global_position.distance_to(p) < RAIO + h.raio * 0.4:
			h.machucar(DANO, p.direction_to(h.global_position) * 260.0, true)
			h.atordoar(1.4)
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if o != self and o.global_position.distance_to(p) < RAIO:
			o.golpe(p.direction_to(o.global_position))
	if Sala.atual.zelador.global_position.distance_to(p) < RAIO * 0.7:
		Sala.atual.zelador.apanhar(p + Vector2(0.1, 0), 300.0)
