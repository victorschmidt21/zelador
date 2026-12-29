class_name Alquimista
extends Heroi
## Joga frascos por cima das paredes. Onde quebra, fica uma poça que arde.
## Obriga o Zé a sair do lugar, mesmo atrás de uma coluna.

## Frasco no ar: [de, até, tempo que falta, total].
var frascos: Array = []
var jogando := 0.0

var _recarga := randf_range(0.8, 2.0)

@onready var d: DadosAlquimista = dados


func _physics_process(dt: float) -> void:
	for f: Array in frascos:
		f[2] -= dt
	frascos = frascos.filter(func(f: Array) -> bool: return f[2] > 0.0)
	super(dt)


func _agir(dt: float) -> void:
	_recarga -= dt
	jogando -= dt
	var ate := alvo.global_position - global_position
	frente = ate.angle()
	if _recarga <= 0.0 and ate.length() < 560.0:
		_recarga = d.golpe_recarga + randf() * 0.6
		jogando = 0.35
		var p := Sala.atual.mapa.prender(alvo.global_position + alvo.velocity * 0.35, 20.0)
		frascos.append([global_position, p, d.frasco_aviso, d.frasco_aviso])
		var poca := Perigo.circulo(p, d.frasco_raio, d.frasco_aviso, func() -> void:
			Som.tocar(&"quebra")
			Efeitos.faiscas(p, 10, Color("9be35a"), 200.0))
		poca.dura = d.poca_dura
		poca.cor = Color("7cc53a")
		Som.tocar(&"arremesso", 0.05, 1.4)
	if ate.length() < d.distancia_minima:
		afastar_de(alvo.global_position)
	elif ate.length() > d.distancia_maxima:
		andar_ate(alvo.global_position)
	else:
		andar_ate(global_position + ate.orthogonal() * _lado, d.velocidade * 0.5)


func _interromper() -> void:
	_recarga = maxf(_recarga, 0.9)
