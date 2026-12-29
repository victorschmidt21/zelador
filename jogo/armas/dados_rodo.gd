class_name DadosRodo
extends DadosMartelo

@export_group("Sequência")
@export var alcance := 104.0
## Metade da abertura do golpe, em graus. A estocada usa a largura.
@export var abertura := 60.0
@export var largura := 26.0
@export var tempo_do_golpe := 0.24
@export var tempo_do_giro := 0.36
## Quanto dura o tempo certo depois de cada golpe.
@export var janela := 0.2
## Clicar antes da hora: o próximo golpe demora isto a mais e sai fraco.
@export var tropeco := 0.2
## Quanto valem o primeiro, o segundo e o terceiro golpes.
@export var forcas: PackedFloat32Array = [1.0, 1.5, 2.7]
## Velocidade do Zé durante o golpe.
@export var freio := 0.5

@export_group("Passada")
@export var baldes := 3
@export var investida_dano := 9.0
## Dano e tempo a mais por balde gasto.
@export var dano_por_balde := 8.0
@export var tempo_por_balde := 0.07
@export var investida_tempo := 0.12
@export var investida_rapidez := 1050.0

@export_group("Vapor")
@export var vapor_dano := 6.0
@export var vapor_raio := 92.0
@export var vapor_tempo := 3.0
