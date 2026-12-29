extends Node
## Autoload "Opcoes": volumes, tela, tremor e clarões. Guarda em opcoes.cfg.

const ARQUIVO := "user://opcoes.cfg"

## Volumes de 0 a 10.
var geral := 8
var musica := 7
var efeitos := 8
## Tremor da câmera de 0 a 10. 0 desliga.
var tremor := 10
## Sem clarões, as pancadas não piscam em branco nem em vermelho.
var claroes := true
var tela_cheia := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nome: String in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	# Segura os picos quando tudo explode junto.
	var limite := AudioEffectHardLimiter.new()
	limite.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, limite)
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		for nome: String in ["geral", "musica", "efeitos", "tremor"]:
			set(nome, clampi(int(cfg.get_value("jogo", nome, get(nome))), 0, 10))
		claroes = cfg.get_value("jogo", "claroes", claroes)
		tela_cheia = cfg.get_value("jogo", "tela_cheia", tela_cheia)
	aplicar()


func aplicar() -> void:
	for par: Array in [[&"Master", geral], [&"Musica", musica], [&"Efeitos", efeitos]]:
		var i := AudioServer.get_bus_index(par[0])
		var v: int = par[1]
		AudioServer.set_bus_mute(i, v == 0)
		# Curva de potência: cada passo soa como o mesmo tanto.
		AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxf(v, 0.5) / 10.0, 1.6)))
	if DisplayServer.get_name() != "headless" and not Plataforma.switch:
		var modo := DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED
		var agora := DisplayServer.window_get_mode()
		if tela_cheia != (agora == DisplayServer.WINDOW_MODE_FULLSCREEN or agora == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN):
			DisplayServer.window_set_mode(modo)


func mudar(nome: StringName, valor: Variant) -> void:
	set(nome, valor)
	aplicar()
	var cfg := ConfigFile.new()
	# Carrega antes para não perder o que Entrada guarda no mesmo arquivo.
	cfg.load(ARQUIVO)
	for n: String in ["geral", "musica", "efeitos", "tremor", "claroes", "tela_cheia"]:
		cfg.set_value("jogo", n, get(n))
	cfg.save(ARQUIVO)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F11:
		mudar(&"tela_cheia", not tela_cheia)
