class_name Chapa
extends Objeto
## Chapa de cozinha: esquenta e esfria. O Zé é à prova de fogo; os heróis, não.

const FRIA := 2.6
const QUENTE := 3.2


func _init() -> void:
	rasteiro = true
	raio = 40.0


func _ready() -> void:
	super()
	Sala.atual.chapas.append(self)
	tempo = fposmod(position.x * 0.003, 1.0) * 4.0


func calor() -> float:
	var t := fposmod(tempo, FRIA + QUENTE)
	return clampf((t - FRIA + 0.5) / 0.5, 0.0, 1.0) if t < FRIA + QUENTE - 0.4 else clampf((FRIA + QUENTE - t) / 0.4, 0.0, 1.0)


func golpe(_direcao: Vector2) -> void:
	if calor() < 0.5:
		tempo = FRIA
		balanco = 0.3
		Som.tocar(&"fogo")


func barra_tiro() -> bool:
	return false


func queima(p: Vector2) -> bool:
	var d := (p - global_position).abs()
	return calor() > 0.6 and d.x < 42.0 and d.y < 42.0
