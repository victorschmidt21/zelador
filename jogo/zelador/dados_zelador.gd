class_name DadosZelador
extends Resource
## Números do zelador. Ajuste em dados/zelador.tres, sem mexer no código.

@export_group("Vida")
@export var vida: int = 5
@export var invencivel_apos_dano: float = 1.0

@export_group("Movimento")
@export var velocidade: float = 245.0
@export var velocidade_sem_martelo: float = 272.0
## Multiplica a velocidade enquanto carrega o arremesso.
@export var freio_ao_carregar: float = 0.72

@export_group("Esquiva")
@export var esquiva_velocidade: float = 760.0
@export var esquiva_duracao: float = 0.17
@export var esquiva_invencivel: float = 0.3
@export var esquiva_recarga: float = 0.85

@export_group("Controle")
## No controle, a mira gruda num herói dentro deste ângulo, em graus. 0 desliga.
@export var mira_assistida: float = 10.0

@export_group("Vassourada")
@export var vassoura_dano: float = 6.0
@export var vassoura_empurrao: float = 560.0
@export var vassoura_alcance: float = 88.0
## Metade da abertura do golpe, em graus.
@export var vassoura_abertura: float = 66.0
@export var vassoura_recarga: float = 0.4
