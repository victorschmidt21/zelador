class_name DadosRun
extends Resource
## A forma da run. Um item por invasão em cada lista.

## Quanto custa a turma toda. O custo de cada herói está na ficha dele.
@export var orcamentos: PackedInt32Array
@export var grupos: PackedInt32Array
@export var cartoes: PackedStringArray
## Depois de vencer estas invasões (contando do zero) acontece uma ocorrência.
@export var ocorrencias_depois_de: PackedInt32Array
@export var limite_de_pecas := 9
@export var maior_grupo := 6

## O que cada nível de periculosidade acrescenta. Eles se acumulam.
@export var periculosidade: PackedStringArray

@export_group("Vales")
@export var vales_por_invasao := 2
@export var vales_por_chefe := 3
@export var vales_por_vitoria := 8

@export_group("Gorjetas")
## Cada compra repetida custa mais isto.
@export var aumento_por_compra := 4
@export var trocar_etiquetas := 4
@export var acertos_para_gorjeta := 3
@export var gorjeta_vip := 3
@export var gorjeta_chefe := 12
