class_name DadosPregadora
extends DadosMartelo

@export_group("Tiro")
@export var pente := 12
@export var cadencia := 0.15
@export var rapidez := 1150.0
## Desvio máximo de cada tiro, em graus.
@export var espalha := 3.5
## Tiros por disparo, abertos em leque.
@export var leque := 1
## Quantos pregos cada tiro conta quando crava.
@export var vale := 1
## Heróis que o tiro atravessa antes de cravar.
@export var atravessa := 0
## Segundos no ar antes de cair.
@export var vida_do_tiro := 0.62
@export var freio := 0.75
## Pente vazio: recarregar na mão demora isto.
@export var recarga := 1.25

@export_group("Marretada")
## dano_volta é a base; cada prego enterrado soma isto.
@export var dano_por_prego := 11.0
@export var maximo_de_pregos := 6
@export var alcance := 150.0
## Metade da abertura, em graus.
@export var abertura := 52.0
@export var arremesso := 330.0
@export var arremesso_por_prego := 85.0
@export var recuo := 300.0
@export var espera := 0.6
## Com tantos pregos, quem bate na parede fica preso nela.
@export var pregos_para_pregar := 3
## Dano em quem o herói arremessado derruba pelo caminho.
@export var dano_do_atropelo := 20.0
@export var tempo_pregado := 1.5
