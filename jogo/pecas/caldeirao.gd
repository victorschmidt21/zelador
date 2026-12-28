class_name Caldeirao
extends Peca
## Vira e espalha fogo na direção do golpe.

var inclinacao := 1.0


func _efeito(direcao: Vector2) -> void:
	inclinacao = -1.0 if direcao.x < 0.0 else 1.0
	for i in 4:
		Sala.atual.fogo.acender(global_position + direcao * (50 + i * 52), alcance() + i * 7, dados.duracao)
	Som.tocar(&"fogo")
	Efeitos.impacto(0.03, 6)
