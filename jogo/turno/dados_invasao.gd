class_name DadosInvasao
extends Resource
## Uma invasão: os grupos que entram, em ordem, e o que ela rende.
## As de dados/invasoes/ têm lugar fixo na run. As outras o mural sorteia.

## Lugar na run, contando do zero.
@export var posicao := 0
@export var nome := ""
## Cada item é um grupo: tipos de herói separados por espaço.
@export var grupos: PackedStringArray
## Risco, de dados/condicoes/. Vazio = nenhum.
@export var condicao: StringName
## Prêmios além da melhoria, de dados/bonus/.
@export var bonus: PackedStringArray
## O próximo grupo entra quando sobrarem tantos heróis ou menos...
@export var restantes_para_proximo := 1
## ...ou depois de tantos segundos.
@export var espera_maxima := 17.0
