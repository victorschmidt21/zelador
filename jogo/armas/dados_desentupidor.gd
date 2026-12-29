class_name DadosDesentupidor
extends DadosMartelo

@export_group("Ventosa")
@export var alcance := 520.0
@export var rapidez := 1250.0
## Quanto tempo a ventosa aguenta num herói.
@export var segura := 3.5

@export_group("Arremesso")
@export var arremesso := 1050.0
## Dano no herói arremessado e em quem ele atropela.
@export var dano_do_arremesso := 16.0
@export var dano_do_atropelo := 26.0
## Chefe não voa: a ventosa sai com um estalo.
@export var dano_do_estalo := 24.0

@export_group("Puxão")
@export var puxao_rapidez := 1150.0
@export var puxao_dano := 20.0
@export var recarga := 0.45
