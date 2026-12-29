class_name DadosPlanta
extends Resource
## Uma sala desenhada em letras. Cada letra é um quadrado de 80 pixels:
##   #  parede            .  piso              espaço  vazio (vira parede)
##   E  entrada do Zé     D  porta de saída (numa parede com piso embaixo)
##   h  heróis chegam     p  lugar de peça     R  onde o prêmio aparece
##   b  objeto quebrável  B  barril explosivo  x  perigo próprio do andar
##   o  obstáculo grande  C  chefe             M  máquina   F  bebedouro
##   Q  papel da ocorrência
## A sala pode aparecer espelhada; desenhe só uma versão.

@export var tipo := "luta"
## Em quais andares pode aparecer. Vazio = em todos.
@export var andares: PackedInt32Array
## De 1 (pequena) a 3 (grande). As maiores ficam para o fim do andar.
@export var tamanho := 1
@export_multiline var desenho := ""


func linhas() -> PackedStringArray:
	var l := desenho.strip_edges(false, true).trim_prefix("\n").split("\n")
	var largura := 0
	for s in l:
		largura = maxi(largura, s.length())
	for i in l.size():
		l[i] = l[i].rpad(largura, "#").replace(" ", "#")
	return l
