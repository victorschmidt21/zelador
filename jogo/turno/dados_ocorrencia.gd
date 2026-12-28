class_name DadosOcorrencia
extends Resource
## Uma situação entre invasões, com duas ou três saídas.
## O texto do que cada saída faz é montado a partir dos efeitos.

@export var titulo := ""
@export_multiline var texto := ""
@export var rotulos: PackedStringArray
## Um item por saída: "efeito:quantidade" separados por espaço. Efeitos: vida,
## gorjeta, melhoria, peca, reforma, perde_peca, perde_melhoria, o id de um
## risco ou o tipo de um herói que vem a mais na próxima invasão.
@export var efeitos: PackedStringArray
