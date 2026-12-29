class_name DadosAndar
extends Resource
## Um andar da ronda: aparência, moradores indesejados e chefe.

@export var nome := ""
@export var frase := ""
## Pasta da arte em arte/andares/.
@export var arte := &"masmorra"
## Objetos próprios: o que quebra, o obstáculo grande e o perigo do piso.
@export var quebravel := &"caixote"
@export var obstaculo := &"coluna"
@export var perigo := &"espinho"
@export var chefe := &"brunilda"
@export var frase_chefe := ""
## Cartão-postal do Senhor das Trevas, lido ao arrumar as peças.
@export var postal := ""
## Quanto custa a turma da primeira sala e quanto cresce por sala.
@export var verba := 12.0
@export var verba_por_sala := 2.5
@export var grupos := 2
## Luz ambiente e cor das tochas.
@export var ambiente := Color(0.6, 0.56, 0.72)
@export var tocha := Color("ff9d5c")
@export var poeira := Color(1, 0.86, 0.6, 0.35)
