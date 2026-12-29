class_name DadosMartelo
extends Resource
## Números de uma arma. Os martelos usam estes; as outras armas estendem.

@export var nome := "Martelo da firma"
@export_multiline var descricao := "O de sempre. Vai, bate, cai e volta quando você chama."
## Nome da parte em arte/personagens/zelador.tres.
@export var arte := &"martelo"
## "martelo", "rodo", "pregadora" ou "desentupidor": decide as melhorias.
@export var familia := &"martelo"
## Modelo: chefes a vencer com esta família para liberar. 0 = já vem liberado.
@export var pede_chefes := 0
## O que o modelo faz de diferente. Cada arma conhece os seus.
@export var jeito: StringName

@export_group("Arremesso")
@export var dano: float = 30.0
@export var velocidade: float = 720.0
## Velocidade somada com a carga completa.
@export var velocidade_carga: float = 430.0
@export var tempo_carga: float = 0.55
## Multiplicador de dano sem carga e o que a carga completa soma.
@export var multiplicador_base: float = 0.8
@export var multiplicador_carga: float = 0.55
@export var atrito: float = 1.25
## Abaixo desta velocidade, o martelo cai no chão.
@export var velocidade_minima: float = 150.0
@export var quique_na_parede: float = 0.72

@export_group("Volta")
@export var dano_volta: float = 28.0
@export var volta_velocidade_inicial: float = 500.0
@export var volta_aceleracao: float = 2300.0
@export var volta_velocidade_maxima: float = 1500.0

@export_group("Impacto")
@export var empurrao: float = 430.0
@export var raio: float = 16.0
## Dano extra por acerto seguido no mesmo arremesso, até dobrar.
@export var bonus_combo: float = 0.12
## Quanto o jogo congela e treme a cada acerto.
@export var peso_do_impacto: float = 1.0
## Quanto cada acerto enche o medidor que dispara as melhorias de golpe e volta.
## 1 = todo acerto dispara. Arma rápida enche menos por acerto.
@export var gatilho: float = 1.0

@export_group("Jeito próprio")
## Cada batida na parede multiplica o dano por isto.
@export var forca_por_quique: float = 1.0
## Volta sozinho depois de tantos segundos no ar. 0 = só quando chamado.
@export var volta_sozinho: float = 0.0
## Dano da onda ao cair no chão. 0 = nenhuma.
@export var onda: float = 0.0
## Segundos que o herói acertado fica lento.
@export var lentidao: float = 0.0
