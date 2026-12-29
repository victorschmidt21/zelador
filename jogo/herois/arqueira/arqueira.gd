class_name Arqueira
extends Heroi
## Mantém distância e atira. A mira trava pouco antes do disparo: é a deixa
## para esquivar ou rebater com a vassoura.

const TRAVA_DA_MIRA := 0.25

var mirando := 0.0

var _recarga := randf_range(0.8, 1.8)

@onready var d: DadosArqueira = dados


func _agir(dt: float) -> void:
	_recarga -= dt
	var ate := alvo.global_position - global_position
	if mirando > 0.0:
		mirando -= dt
		if mirando > TRAVA_DA_MIRA:
			# Mira um pouco à frente de quem corre.
			frente = (ate + alvo.velocity * minf(0.5, ate.length() / d.flecha_velocidade) * 0.7).angle()
		if mirando <= 0.0:
			_recarga = d.golpe_recarga + randf() * 0.6
			var dir := Vector2.from_angle(frente)
			Projetil.disparar(Projetil.Tipo.FLECHA, global_position + dir * 20.0 + Vector2(0, -6), dir * d.flecha_velocidade)
			Som.tocar(&"flecha")
		return
	frente = ate.angle()
	if not vendo():
		andar_ate(alvo.global_position)
		return
	if ate.length() < d.distancia_minima:
		afastar_de(alvo.global_position)
	elif ate.length() > d.distancia_maxima:
		andar_ate(alvo.global_position)
	else:
		andar_ate(global_position + ate.orthogonal() * _lado, d.velocidade * 0.6)
	if _recarga <= 0.0:
		mirando = d.golpe_preparo


func _interromper() -> void:
	mirando = 0.0
