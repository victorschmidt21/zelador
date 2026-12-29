class_name DadosChefe
extends DadosHeroi
## Números de um chefe. Cada golpe lê os seus em "numeros".

## Frações de vida em que muda de fase.
@export var fases_em: PackedFloat32Array = [0.66, 0.33]
## Descanso entre golpes, um por fase.
@export var pausa: PackedFloat32Array = [1.1, 0.85, 0.6]
## O que grita ao mudar de fase.
@export var falas: PackedStringArray
@export var numeros: Dictionary
