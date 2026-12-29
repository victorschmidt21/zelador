class_name DadosPregadora
extends DadosMartelo

@export_group("Tiro")
@export var pente := 8
@export var cadencia := 0.15
@export var rapidez := 1150.0
## Desvio máximo de cada tiro, em graus.
@export var espalha := 3.5

@export_group("Ímã")
## Dano a mais ao arrancar o prego de um herói.
@export var arrancar := 2.5
@export var recarga_do_ima := 0.35
