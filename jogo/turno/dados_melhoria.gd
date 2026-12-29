class_name DadosMelhoria
extends Resource
## Uma melhoria. O código pergunta Turno.valor(id, padrao) onde ela age.
## Riscos, prêmios do mural e itens da máquina usam a mesma ficha.

@export var id: StringName
@export var categoria := "Martelo"
@export var nome := ""
@export_multiline var descricao := ""
## O que muda quando o zelador tem a melhoria. O sentido depende de cada uma.
## Na máquina, é o preço.
@export var valor := 1.0
## Combinação: só aparece para quem já tem estas duas melhorias.
@export var requer: PackedStringArray
## Só aparece para estas famílias de arma. Vazio = todas.
@export var armas: PackedStringArray
