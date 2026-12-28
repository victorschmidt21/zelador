class_name DadosPeca
extends Resource
## Números de uma peça da masmorra.

@export var nome := "Peça"
## Completa a frase "Chegou um(a) ...: ela faz isto".
@export var descricao := ""
@export var raio := 26.0
## Segundos até poder reagir de novo. 0 = sempre pronta.
@export var recarga := 0.0

## Fica rente ao chão: heróis e flechas passam por cima.
@export var rasteira := false

@export_group("Efeito")
## Raio, comprimento ou alcance do efeito, conforme a peça.
@export var alcance := 0.0
@export var dano := 0.0
@export var duracao := 0.0
## Multiplica a força do martelo que passa por ela. No ralo, é a fração de
## vida abaixo da qual o herói é engolido.
@export var multiplicador := 1.0
