class_name Quebravel
extends Objeto
## Caixote, saco, papelada, vaso. Quebra com qualquer coisa e às vezes tem gorjeta.

const CHANCE_DE_GORJETA := 0.4
const CHANCE_DE_CORACAO := 0.045
const CORES := {&"caixote": Color("c98f52"), &"saco": Color("efe4c8"), &"papelada": Color("f3ead4"), &"vaso": Color("e8b83a")}

var _quebrou := false


func golpe(direcao: Vector2) -> void:
	if _quebrou:
		return
	_quebrou = true
	remove_from_group(&"objetos")
	var cor: Color = CORES.get(tipo, Color("c98f52"))
	Efeitos.faiscas(global_position, 9, cor, 300.0)
	Efeitos.fumaca(global_position + direcao * 10.0, 6, cor.lerp(Color.WHITE, 0.3), 24.0)
	Efeitos.impacto(0.0, 3)
	Som.tocar(&"quebra")
	Sala.atual.quebraram(self)
	queue_free()
