class_name Bardo
extends Heroi
## Toca para a turma: quem está perto anda e ataca mais depressa.
## Uma pancada cala a música por um tempo. Sozinho, atira notas.

var calado := 0.0

var _recarga := randf_range(1.0, 2.0)

@onready var d: DadosBardo = dados


func tocando() -> bool:
	return calado <= 0.0 and atordoado <= 0.0 and entrando <= 0.0 and fuga == Fuga.NAO


func _agir(dt: float) -> void:
	calado -= dt
	_recarga -= dt
	var ate := alvo.global_position - global_position
	frente = ate.angle()
	var plateia := 0
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h != self and not h.dados.chefe and global_position.distance_to(h.global_position) < d.alcance_musica:
			plateia += 1
			if calado <= 0.0:
				h.animar(d.ritmo)
	if plateia == 0 and _recarga <= 0.0 and ate.length() < 560.0 and vendo():
		_recarga = d.golpe_recarga
		Projetil.disparar(Projetil.Tipo.LUZ, global_position + Vector2(0, -8), (ate + alvo.velocity * 0.35).normalized() * d.nota_velocidade)
		Som.tocar(&"luz")
	var amigo := Heroi.mais_perto(get_tree(), global_position, 900.0, self)
	if ate.length() < 200.0:
		afastar_de(alvo.global_position)
	elif amigo and global_position.distance_to(amigo.global_position) > 120.0:
		andar_ate(amigo.global_position)
	elif amigo == null and ate.length() > 320.0:
		andar_ate(alvo.global_position)


func _interromper() -> void:
	calado = d.pausa
