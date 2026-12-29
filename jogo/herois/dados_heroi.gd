class_name DadosHeroi
extends Resource
## Números de um tipo de herói. Um arquivo .tres por tipo, em dados/herois/.

@export var nome: String = "Herói"
@export var plural: String = "Heróis"
@export var vida: float = 60.0
@export var velocidade: float = 80.0
@export var raio: float = 20.0
## Quanto do empurrão ele sente. 1 = tudo, 0 = nada.
@export var leveza: float = 1.0
## Vida extra por invasão já vencida (0.12 = 12%).
@export var vida_por_invasao: float = 0.082

## Quanto pesa no orçamento da invasão e a partir de qual ela aparece.
@export var custo: int = 3
@export var desde: int = 0
## Chefe: tem barra de vida, não foge e, ao sair, leva os outros junto.
@export var chefe: bool = false

@export_group("Golpe")
@export var golpe_distancia: float = 58.0
@export var golpe_alcance: float = 84.0
## Tempo de aviso antes de o golpe sair.
@export var golpe_preparo: float = 0.55
@export var golpe_recarga: float = 1.2
## Impulso para a frente na hora do golpe. 0 = bate parado.
@export var avanco: float = 0.0
## Rapidez para virar, em radianos por segundo. Menor = mais fácil flanquear.
@export var giro: float = 2.4
