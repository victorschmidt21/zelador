class_name DadosFiscal
extends DadosHeroi

@export_group("Carimbo")
@export var carimbo_quantos: int = 3
@export var carimbo_intervalo: float = 0.38
@export var carimbo_queda: float = 1.0
@export var carimbo_raio: float = 78.0

@export_group("Multa")
@export var multa_preparo: float = 0.65
@export var multa_folhas: int = 5
@export var multa_abertura: float = 1.1
@export var multa_velocidade: float = 290.0

@export_group("Interdição")
@export var interdicao_recarga: float = 9.0
@export var interdicao_tempo: float = 1.3

@export_group("Reforço")
## Fração de vida em que ela chama reforço e acelera.
@export var reforco_em: float = 0.5
