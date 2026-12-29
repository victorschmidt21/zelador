extends Node
## Autoload "Musica": a trilha em camadas. Na masmorra tocam juntas três
## gravações do mesmo tamanho (calma, luta e tensao) e o jogo só muda o volume
## de cada uma. Assim a música cresce com a luta sem nunca recomeçar.

const PASTA := "res://musica/%s.ogg"
const MUDO := -60.0
const FAIXAS := {
	&"quartinho": ["quartinho"],
	&"masmorra": ["masmorra_calma", "masmorra_luta", "masmorra_tensao"],
	&"chefe": ["chefe_base", "chefe_furia"],
}

var faixa := &""
## Volume pretendido de cada camada, em decibéis.
var alvo: Array[float] = []

var _tocadores: Dictionary[StringName, AudioStreamPlayer] = {}
var _camadas: Dictionary[StringName, Array] = {}
## Volume de cada faixa inteira, somado ao das camadas dela.
## Não mexa em volume_db de um tocador que está tocando: na Godot 4.7.2 isso
## derruba o jogo de vez em quando. O volume da camada é seguro.
var _faixas: Dictionary[StringName, float] = {}
var _vinheta := AudioStreamPlayer.new()
var _abafado := AudioEffectLowPassFilter.new()
var _olhar := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nome: StringName in FAIXAS:
		var s := AudioStreamSynchronized.new()
		s.stream_count = FAIXAS[nome].size()
		var volumes: Array[float] = []
		for i in FAIXAS[nome].size():
			var ogg: AudioStreamOggVorbis = load(PASTA % FAIXAS[nome][i])
			ogg.loop = true
			s.set_sync_stream(i, ogg)
			s.set_sync_stream_volume(i, 0.0 if i == 0 else MUDO)
			volumes.append(0.0 if i == 0 else MUDO)
		var t := AudioStreamPlayer.new()
		t.stream = s
		t.bus = &"Musica"
		add_child(t)
		_faixas[nome] = MUDO
		_tocadores[nome] = t
		_camadas[nome] = volumes
	_vinheta.bus = &"Musica"
	add_child(_vinheta)
	# Na pausa a música fica abafada, como se viesse do corredor.
	_abafado.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Musica"), _abafado)


func _process(dt: float) -> void:
	_olhar -= dt
	if _olhar <= 0.0:
		_olhar = 0.15
		_decidir()
	for nome in _tocadores:
		var t := _tocadores[nome]
		var quer := 0.0 if nome == faixa else MUDO
		if _vinheta.playing:
			quer = minf(quer, -14.0)
		var v_faixa := _faixas[nome]
		if v_faixa <= MUDO and quer <= MUDO:
			if t.playing:
				t.stop()
			continue
		v_faixa = move_toward(v_faixa, quer, dt * (70.0 if quer > v_faixa else 45.0))
		_faixas[nome] = v_faixa
		var volumes := _camadas[nome]
		for i in volumes.size():
			var v: float = alvo[i] if nome == faixa and i < alvo.size() else volumes[i]
			volumes[i] = move_toward(volumes[i], v, dt * (60.0 if v > volumes[i] else 22.0))
			(t.stream as AudioStreamSynchronized).set_sync_stream_volume(i, volumes[i] + v_faixa)
	var corte := 700.0 if get_tree().paused else 20000.0
	_abafado.cutoff_hz = lerpf(_abafado.cutoff_hz, corte, minf(1.0, dt * 6.0))


## Escolhe a faixa e as camadas pelo que está acontecendo na sala.
func _decidir() -> void:
	var sala := Sala.atual
	if sala == null or not is_instance_valid(sala) or not sala.is_inside_tree():
		return
	match sala.estado:
		Sala.Estado.CAPA, Sala.Estado.QUARTINHO:
			tocar(&"quartinho", [0.0])
		Sala.Estado.FIM:
			tocar(&"quartinho", [-5.0])
		Sala.Estado.LUTA:
			var herois := get_tree().get_nodes_in_group(&"herois")
			for h: Heroi in herois:
				if h.dados.chefe:
					var furia := h.vida < h.vida_maxima * 0.55
					tocar(&"chefe", [0.0, 0.0 if furia else -9.0])
					return
			tocar(&"masmorra", [0.0, 0.0, 0.0 if tensa(herois.size()) else MUDO])
		_:
			# Sozinha, a camada calma sobe um pouco para não sumir.
			tocar(&"masmorra", [5.0, MUDO, MUDO])


func tensa(quantos: int) -> bool:
	return quantos >= 5 or Turno.vida == 1 or Turno.andar == 3


func tocar(nome: StringName, volumes: Array) -> void:
	alvo.assign(volumes)
	if nome == faixa:
		return
	faixa = nome
	var t := _tocadores[nome]
	if not t.playing:
		for i in _camadas[nome].size():
			_camadas[nome][i] = alvo[i]
			(t.stream as AudioStreamSynchronized).set_sync_stream_volume(i, MUDO)
		t.play()


## Toca por cima, com a música baixa: vitória, derrota ou feito.
func vinheta(nome: String) -> void:
	_vinheta.stream = Acervo.pegar(PASTA % nome)
	_vinheta.play()
