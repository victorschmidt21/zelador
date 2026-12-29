class_name DadosDesentupidor
extends DadosMartelo

@export var arte_ventosa := &"ventosa"

@export_group("Ventosa")
@export var alcance := 520.0
@export var rapidez := 1250.0
## Quanto tempo a ventosa aguenta num herói.
@export var segura := 3.5

@export_group("Arremesso")
@export var arremesso := 920.0
## Dano no herói arremessado e em quem ele atropela.
@export var dano_do_arremesso := 10.5
@export var dano_do_atropelo := 9.5
## Chefe não voa: a ventosa sai com um estalo.
@export var dano_do_estalo := 15.0

@export_group("Puxão")
@export var puxao_rapidez := 1150.0
@export var puxao_dano := 13.0
@export var recarga := 0.6

@export_group("Modelo industrial")
@export var roda_tempo := 0.8
@export var roda_raio := 125.0

@export_group("Modelo de pressão")
@export var estouro_dano := 20.0
@export var estouro_raio := 130.0
