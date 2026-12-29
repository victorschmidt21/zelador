class_name DadosRodo
extends DadosMartelo

@export_group("Sequência")
@export var alcance := 104.0
## Metade da abertura do golpe, em graus.
@export var abertura := 78.0
@export var tempo_do_golpe := 0.25
@export var tempo_do_giro := 0.4
## O terceiro golpe multiplica o dano e o empurrão.
@export var forca_do_giro := 1.8

@export_group("Investida")
@export var investida_dano := 12.0
@export var investida_rapidez := 1050.0
@export var investida_tempo := 0.3
@export var investida_recarga := 2.0
