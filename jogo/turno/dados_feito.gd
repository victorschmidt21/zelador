class_name DadosFeito
extends Resource
## Um feito: o que fazer, o postal que chega e o que ele libera.
## A conta de cada um está em Perfil.progresso().

@export var id: StringName
@export var ordem := 0
@export var nome := ""
@export var condicao := ""
@export_multiline var postal := ""
@export var vales := 3
## "martelo:bigorna", "melhoria:vela", "memorando:goteira"...
@export var libera: PackedStringArray
