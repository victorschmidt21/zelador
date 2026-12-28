class_name DadosGalante
extends DadosHeroi

@export_group("Investida")
@export var investida_preparo: float = 0.8
@export var investida_velocidade: float = 700.0
@export var investida_duracao: float = 1.1
## Tontura ao bater na parede e numa peça.
@export var tonto_na_parede: float = 1.6
@export var tonto_na_peca: float = 1.8

@export_group("Salto")
@export var salto_duracao: float = 0.95
@export var salto_raio: float = 125.0

@export_group("Fãs")
## Frações de vida em que ele chama dois ladinos.
@export var chama_fas_em: PackedFloat32Array = [0.7, 0.35]
