class_name DadosRun
extends Resource
## A forma da ronda. Quem mora em cada andar está em dados/andares/.

## As salas de um andar, em ordem: "luta", "escolha" (portas variadas),
## "copa" (compra ou cura) e "chefe".
@export var roteiro: PackedStringArray
## Chance de uma das portas da escolha levar a uma sala sem luta.
@export var chance_de_sala_calma := 0.85
## Chance de uma porta com melhoria nas salas de escolha.
@export var chance_de_melhoria := 0.72
## Chance de a porta de risco valer duas melhorias.
@export var chance_de_dupla := 0.3
@export var cura_do_bebedouro := 3
@export var cura_do_chefe := 3
@export var limite_de_pecas := 9
## O próximo grupo entra quando sobrarem tantos heróis ou menos...
@export var restantes_para_proximo := 1
## ...ou depois de tantos segundos.
@export var espera_maxima := 17.0
@export var maior_grupo := 7

## O que cada nível de periculosidade acrescenta. Eles se acumulam.
@export var periculosidade: PackedStringArray

@export_group("Vales")
@export var vales_por_sala := 1
@export var vales_por_chefe := 3
@export var vales_por_vitoria := 8

@export_group("Gorjetas")
## Cada compra repetida custa mais isto.
@export var aumento_por_compra := 4
@export var trocar_etiquetas := 4
@export var acertos_para_gorjeta := 3
@export var chance_de_gorjeta := 0.3
@export var gorjeta_vip := 3
@export var gorjeta_chefe := 12
