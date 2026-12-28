class_name DadosBoneco
extends Resource
## Um personagem pintado em partes. Gerado por arte/como_foi_feita/personagens.py.

@export var textura: Texture2D
## Pixels da imagem por unidade do jogo.
@export var escala := 4.0
## nome: [recorte na imagem, canto superior esquerdo, ponto onde a parte gira].
@export var partes: Dictionary
## Onde o braço da frente se prende.
@export var ombro := Vector2.ZERO


func tem(nome: StringName) -> bool:
	return partes.has(nome)


func parte(c: CanvasItem, nome: StringName, t: Transform2D, cor := Color.WHITE) -> void:
	var p: Array = partes[nome]
	var r: Rect2 = p[0]
	c.draw_set_transform_matrix(t)
	c.draw_texture_rect_region(textura, Rect2(p[1], r.size / escala), r, cor)


## Transformação que gira e estica a parte em torno da junta dela.
func junta(nome: StringName, giro := 0.0, desloca := Vector2.ZERO, estica := Vector2.ONE) -> Transform2D:
	var pivo: Vector2 = partes[nome][2]
	return Transform2D(giro, estica, 0.0, pivo + desloca) * Transform2D(0.0, -pivo)


## Altura do topo da cabeça acima do centro do corpo.
func topo() -> float:
	return 3.0 - partes[&"cabeca"][1].y
