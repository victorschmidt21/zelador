class_name Sino
extends Peca
## Atordoa todos os heróis em volta.


func _efeito(_direcao: Vector2) -> void:
	Efeitos.anel(global_position, alcance(), Traco.AMARELO, 0.45)
	for h in herois_perto(alcance()):
		h.atordoar(dados.duracao)
	Som.tocar(&"sino", 0.0)
	Efeitos.impacto(0.03, 6)
