class_name Flambado
extends Chefe
## Chef Flambado: chefe da Cozinha. Domina o espaço: panelas que quicam, rolo
## de massa que varre faixas inteiras, sopa que fica no chão e facas em roda.

var _faltam := 0


func _golpes() -> Dictionary:
	var perto := global_position.distance_to(alvo.global_position) < 180.0
	return {
		&"panelas": 1.6,
		&"rolo": 1.7,
		&"facas": 1.4 if fase >= 1 else 0.9,
		&"sopa": 1.2,
		&"cutelo": 2.4 if perto else 0.1,
	}


func _andar(ate: Vector2, _dt: float) -> void:
	# Prefere distância média: é onde a cozinha dele funciona.
	if ate.length() > 330.0 or not vendo():
		andar_ate(alvo.global_position)
	elif ate.length() < 190.0:
		afastar_de(alvo.global_position)
	else:
		andar_ate(global_position + ate.orthogonal() * _lado, d.velocidade * 0.6)


func _nova_fase() -> void:
	if fase == 1:
		chamou.emit(&"turista", 4)
	else:
		chamou.emit(&"alquimista", 1)
		chamou.emit(&"guerreiro", 1)


func _comecar(g: StringName) -> void:
	match g:
		&"panelas": tempo = n("panela_preparo")
		&"rolo":
			_faltam = 1 + fase
			tempo = 0.35
		&"facas":
			_faltam = 1 + fase
			tempo = n("facas_preparo")
		&"sopa":
			tempo = 0.7
			for p in espalhar(4 + fase * 2, 2):
				var s := Perigo.circulo(p, n("sopa_raio"), n("sopa_aviso") + randf() * 0.35)
				s.dura = n("sopa_dura")
				s.cor = Color("e8641c")
			Som.tocar(&"ralo")
		&"cutelo":
			tempo = n("cutelo_aviso")
			leque(n("cutelo_raio"), tempo, 1.9)


func _seguir(g: StringName, _dt: float) -> void:
	var ate := alvo.global_position - global_position
	match g:
		&"panelas":
			frente = ate.angle()
			if tempo <= 0.0:
				var quantas := 3 + fase
				for i in quantas:
					var a := frente + (i - (quantas - 1) / 2.0) * 0.42
					Projetil.disparar(Projetil.Tipo.PANELA, global_position + Vector2.from_angle(a) * 36.0, Vector2.from_angle(a) * n("panela_rapidez"))
				Som.tocar(&"arremesso", 0.05, 0.8)
				Efeitos.texto(global_position + Vector2(0, -88), ["Sai quente!", "Olha a panela!", "Pedido!"].pick_random(), Traco.PLACA, 22)
				terminar(0.3)
		&"rolo":
			frente = ate.angle()
			if tempo <= 0.0:
				_passar_rolo(_faltam % 2 == 0)
				_faltam -= 1
				tempo = n("rolo_aviso") * (0.85 if fase < 2 else 0.62)
				if _faltam <= 0:
					terminar(0.45)
		&"facas":
			frente += _dt * 6.0
			if tempo <= 0.0:
				roda(Projetil.Tipo.FACA, int(n("facas_quantas")) + fase * 2, n("facas_rapidez"), randf() * TAU)
				Som.tocar(&"flecha")
				_faltam -= 1
				tempo = 0.52
				if _faltam <= 0:
					terminar()
		&"sopa":
			if tempo <= 0.0:
				terminar()
		&"cutelo":
			if tempo <= 0.0:
				etapa += 1
				if etapa <= fase:
					tempo = n("cutelo_aviso") * 0.8
					empurrao = ate.normalized() * 420.0
					leque(n("cutelo_raio"), tempo, 1.9)
				else:
					terminar()


## Faixas alternadas de uma parede à outra: o Zé precisa achar a fresta.
func _passar_rolo(em_pe: bool) -> void:
	var r := Sala.atual.mapa.piso
	var largura := n("rolo_largura")
	var quantas := 2 + mini(fase, 1)
	var centro := alvo.global_position.x if em_pe else alvo.global_position.y
	var vao := largura * 2.05
	for i in quantas:
		var c := centro + (i - (quantas - 1) / 2.0) * vao + (0.0 if quantas % 2 else vao * 0.5)
		if em_pe:
			c = clampf(c, r.position.x + 40.0, r.end.x - 40.0)
			_faixa(Vector2(c, r.position.y), Vector2(c, r.end.y), largura)
		else:
			c = clampf(c, r.position.y + 40.0, r.end.y - 40.0)
			_faixa(Vector2(r.position.x, c), Vector2(r.end.x, c), largura)


func _faixa(de: Vector2, ate: Vector2, largura: float) -> void:
	Perigo.faixa(de, ate, largura, n("rolo_aviso"), func() -> void:
		Som.tocar(&"carimbo")
		Efeitos.impacto(0.0, 9)
		for i in 9:
			Efeitos.fumaca(de.lerp(ate, i / 8.0), 2, Color("f3e6cc"), 36.0))
