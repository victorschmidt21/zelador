class_name Paladino
extends Guerreiro
## Grande e lento. Envolve um aliado numa bolha que anula uma pancada
## qualquer: a vassoura estoura e o martelo faz o serviço.

var _recarga_bolha := 1.0


func _agir(dt: float) -> void:
	_recarga_bolha -= dt
	var d: DadosPaladino = dados
	if _recarga_bolha <= 0.0:
		_recarga_bolha = 0.5
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			if h != self and not h.bolha and not h.dados.chefe and global_position.distance_to(h.global_position) < d.bolha_alcance:
				h.bolha = true
				_recarga_bolha = d.bolha_recarga
				Efeitos.raio(global_position + Vector2(0, -20), h.global_position)
				Som.tocar(&"bolha")
				break
	super(dt)


## Ele não usa escudo: o martelo acerta de qualquer lado.
func apararia(_direcao: Vector2) -> bool:
	return false
