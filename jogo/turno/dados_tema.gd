class_name DadosTema
extends Resource
## Um tipo de turma que aparece no mural de avisos.

@export var nome := ""
@export var frase := ""
## Quem pode vir. Repetir um tipo aumenta a chance dele.
@export var tipos: PackedStringArray
## Quem vem com certeza no primeiro grupo.
@export var obrigatorios: PackedStringArray
## A partir de qual invasão aparece, contando do zero.
@export var desde := 1
