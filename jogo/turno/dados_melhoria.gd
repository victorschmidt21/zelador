class_name DadosMelhoria
extends Resource
## Uma melhoria. O código pergunta Turno.valor(id, padrao) onde ela age.
## Riscos, prêmios das portas e itens da máquina usam a mesma ficha.

@export var id: StringName
@export var categoria := "Martelo"
@export var nome := ""
## {golpe}, {volta} e {v} viram o gesto da arma e o número do nível.
@export_multiline var descricao := ""
## O que muda quando o zelador tem a melhoria. O sentido depende de cada uma.
## Na máquina, é o preço.
@export var valor := 1.0
## Um valor por nível. Vazio = a melhoria não sobe de nível.
@export var valores: PackedFloat32Array
## Onde ela fica no crachá: "golpe", "volta", "esquiva", "pecas", "bolso",
## "oficina" ou "dupla". Turno.ESPACOS diz quantas cabem em cada um.
@export var espaco: StringName
## Setor de onde vem. Vazio = administração, que está sempre de plantão.
@export var setor: StringName
## Combinação de setores: pede uma melhoria principal de cada um.
@export var setores: PackedStringArray
## Combinação da arma: só aparece para quem já tem estas duas melhorias.
@export var requer: PackedStringArray
## Só aparece para estas famílias de arma. Vazio = todas.
@export var armas: PackedStringArray


func nivel_maximo() -> int:
	return maxi(1, valores.size())
