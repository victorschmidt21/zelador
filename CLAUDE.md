# O Zelador: regras do projeto

Leia antes de mudar qualquer coisa. Atualize quando uma decisão mudar.

## O jogo
Roguelite de ação para PC, visto de cima. O Senhor das Trevas saiu de férias e o zelador defende a masmorra contra heróis invasores. Tom: humor de repartição, sem piada forçada. Projeto pessoal, sem publicação.

**A Ronda** (desde 28/12/2026): os heróis ocuparam a masmorra inteira. O Zé sobe quatro andares, de sala em sala. Em cada sala de luta: **entrar** (as peças já vêm posicionadas; Enter, Tab ou Y arrumam), **limpar**, **pegar o prêmio** no meio e **escolher a porta**, que mostra o que vem depois.

Um andar tem 7 salas (`roteiro` em `run.tres`): luta, escolha, escolha, luta, escolha, copa ou enfermaria, chefe. Andares: Masmorra (Brunilda), Cozinha (Chef Flambado), Arquivo Morto (Dona Norma) e Salão do Trono (Sir Galante).

Entre os turnos fica o **quartinho do Zé**: vales compram móveis, feitos liberam armas, melhorias e memorandos, e a placa liga a periculosidade. Do segundo turno em diante, bater o ponto oferece 3 memorandos.

## Pilares (na dúvida, eles decidem)
1. **O martelo é a estrela.** Arremessar e chamar de volta tem que ser gostoso sem nada em volta.
2. **A volta é a habilidade central.** O martelo atravessa e acerta tudo no caminho até a mão.
3. **Toda peça reage ao martelo.** Peça que não reage não entra.
4. **Preparar é opcional e rápido.** As peças entram arrumadas; mexer nelas é para quem quer.
5. **Cada arma é outro jogo**, mas todas têm uma "volta": o segundo gesto, que rende mais.

## Decisões tomadas
- Godot 4.7.2, GDScript, renderizador Compatibility, para rodar em PC simples.
- Física a 120 quadros por segundo. A tela mostra 1200 × 700; as salas são maiores e a câmera segue o Zé.
- Números ficam em `dados/*.tres`, nunca soltos no código.
- Sala, capa e interface são imagens em `arte/`. Personagens são pintados em partes (`arte/personagens/`) e animados por `Boneco`. Sons e música são arquivos em `sons/` e `musica/`.
- Nomes em português sem acento no código; textos do jogo com acento.
- O guerreiro apara o martelo de frente só na ida. Na volta, nada apara.
- O zelador é à prova de fogo.
- **Portas às claras:** prêmio, turma, quantidade e risco aparecem antes da escolha, e cada saída de uma ocorrência diz o que faz. Nada de surpresa ruim escondida.
- **Porta com "!" tem risco e paga melhor.** Nem toda sala de escolha tem melhoria: escolher outra coisa também é jogo.
- **Salas são desenhadas à mão** em `arte/como_foi_feita/plantas.py`, que confere se tudo é alcançável; o jogo espelha e sorteia. Corredor tem pelo menos dois quadrados, senão uma peça entope.
- **Todo golpe grande de chefe usa `Perigo`** (círculo, faixa ou cone vermelho que enche). O jogador aprende uma linguagem só.
- **Chefe tem três fases e cada uma traz golpe novo.** A vida para na marca: nenhuma fase é pulada. Entre elas ele grita, limpa os tiros e fica intocável. Depois de uma tontura, resiste a outra por 5,5 s.
- **Herói que bate dá um passo no golpe** (`avanco`): recuar em linha reta não basta.
- **Objeto da sala também reage às armas** (barril, espinho, chapa, estante, lustre).
- **Combinações** (`requer` na ficha da melhoria) só aparecem para quem tem as duas metades. A etiqueta avisa quando uma melhoria completa o par.
- **Todo apoio tem resposta:** pancada cala o bardo e cancela a troca do mago; a vassoura estoura a bolha do paladino.
- **O que se libera abre jeitos de jogar, não poder.** Martelos, memorandos e melhorias mudam a regra. Só cama, cafeteira e gato dão força, e pouca.
- **Memorando é troca:** um lado ruim e um bom, os dois no papel. Recusar é sempre uma opção.
- **Nada de obrigação:** sem prêmio diário, contagem de dias ou perda por não jogar.
- O perfil (`user://perfil.json`) tem cópia de reserva. Campo novo sempre com valor padrão, para não invalidar o progresso.
- **Som em três camadas** (estalo, corpo, peso) e várias gravações por nome. O combo sobe o tom da pancada.
- **Música em camadas sincronizadas:** calma, luta e tensão têm o mesmo tamanho; o jogo só muda o volume.
- **Nunca mude `volume_db` de um tocador que está tocando.** Na Godot 4.7.2 isso derruba o jogo de vez em quando (reproduzido em 28/12/2026). Use o volume da camada ou pare antes.
- Tremor e clarões têm opção para desligar. Efeito novo que pisca precisa respeitar `Opcoes.claroes`.
- No máximo 9 peças (`limite_de_pecas`).
- Martelada em peça desarmada ou estátua caída conserta. Um toque do martelo vale uma vez.
- O jogo inteiro funciona no controle, menus e preparação incluídos. Toda ação nova precisa de botão no controle e texto para os dois (`Entrada.no_controle`, `Entrada.botao()`).
- A mira assistida ignora herói que apararia o golpe.
- Botões de menu esperam 0,45 s antes de aceitar aperto.
- Um herói ferido pode fugir por luta, e volta mais forte na seguinte.
- Textura usada em `_draw()` fica guardada numa variável: carregada ali dentro, some antes de aparecer (sai branca).

## Direção visual
Desenho animado de contorno grosso numa masmorra escura, iluminada por tochas.
- **Cor forte é informação.** Laranja: martelo e escolha. Vermelho: perigo. Amarelo: recompensa. O cenário fica em verde-azulado e roxo, sem disputar atenção.
- **Luz conta a história:** ambiente frio (`Penumbra`), tochas e fogo quentes, portais azul e âmbar. Use `Luz.criar()`. São no máximo 16 luzes por objeto: não ponha luz em cada herói.
- **Leitura primeiro.** Personagens usam `Traco.destacar()`. Avisos de golpe, textos e fogo usam `Traco.sem_luz()`.
- **Forma:** contorno `TINTA`, sombra embaixo à direita, brilho em cima à esquerda. `Traco` já faz isso.
- **Personagem se reconhece pela silhueta.** Cada um tem forma, proporção e adereço próprios, olhos expressivos e nada de corpo repetido. Contorno grosso por fora, linha da própria cor por dentro.
- **Movimento:** `Boneco` cuida de andar, respirar, piscar, inclinar e da capa. O tipo só define a pose do golpe em `_posar()`; arma erguida usa `erguida = true` para não cobrir o rosto.
- **Interface é objeto da masmorra:** tábua, papel, etiqueta, placa. Nada de caixa lisa.
- Material de terceiros só CC0, registrado em `arte/CREDITOS.md`.

## Onde fica cada coisa
| Pasta | Conteúdo |
| --- | --- |
| `dados/` | Números e textos. `run.tres`: roteiro do andar e preços; `andares/`; `plantas/` (geradas); `temas/`: turmas; `condicoes/`: riscos; `bonus/`: prêmios; `martelos/`: todas as armas; `ocorrencias/`; `maquina/` |
| `jogo/nucleo/` | `Efeitos` (faíscas, tremor, congelamento), `Som`, `Musica`, `Opcoes`, `Traco` (desenho), `Boneco` (animação), `Entrada` (teclado ou controle, vibração) |
| `jogo/turno/` | `Turno`: estado da run, melhorias, sorteio das portas, gorjetas e jogo salvo. `Perfil`: o que fica entre os turnos |
| `jogo/zelador/` | Jogador |
| `jogo/armas/` | `arma.gd` é a base; `Martelo`, `Rodo`, `Pregadora` (e `Prego`), `Desentupidor` |
| `jogo/mapa/` | `Mapa` lê a planta, ergue paredes e responde por onde se anda (`rumo`, `visao`, `prender`); `MapaDesenho` pinta; `Saida`, `Premio`, `Chegada`, `Movel`, `Perigo` |
| `jogo/objetos/` | Coisas da sala que não são peças |
| `jogo/herois/` | `heroi.gd`, `chefe.gd` e `heroi_desenho.gd` são a base; cada tipo tem sua pasta |
| `jogo/pecas/` | `peca.gd` é a base; `fogo.gd` cuida de todo o fogo |
| `arte/` | Imagens, créditos e os programas que as pintaram |
| `jogo/cenario/` | Tochas, luzes, a capa e o quartinho |
| `jogo/sala/` | `sala.gd` conduz a ronda: monta a sala, a luta, o prêmio e as portas; `preparador.gd` move peças |
| `jogo/interface/` | `hud.tscn` (telas) e `tema.tres` (tábuas, papel, letras) |
| `sons/`, `musica/` | Efeitos (`nome_0.ogg`, `nome_1.ogg`...) e trilha em camadas |
| `pronto/` | O `.exe` exportado |
| `testes/` | Testes das regras e um robô que mede a dificuldade |

## Como trabalhar
- Uma tarefa pequena por vez, sempre terminando com o jogo rodando.
- Regra nova ou corrigida ganha um teste em `testes/testes.gd`.
- Rode `testar.bat` antes de dar uma tarefa por concluída.
- Mudou a dificuldade? Rode o robô (instruções em `testes/robo.gd`) antes e depois.
- Não adicione sistemas fora da etapa atual sem combinar antes.

### Receitas
- **Herói novo:** estenda `Heroi` e escreva `_agir()`; pinte-o em `arte/como_foi_feita/personagens.py` (gera `arte/personagens/<tipo>.tres` e o retrato do mural); estenda `HeroiDesenho`; crie a cena em `jogo/herois/<tipo>/<tipo>.tscn`, o arquivo `dados/herois/<tipo>.tres` e os nomes em `Turno.NOMES`. Dê `custo` e `desde`, ponha o tipo em `dados/temas/`. Chefe: estenda `Chefe` (`_golpes`, `_comecar`, `_seguir`, `terminar()`), com os números em `DadosChefe.numeros`.
- **Sala nova:** desenhe em `plantas.py` com as letras de `DadosPlanta` e rode o programa.
- **Andar novo:** arte em `andares.py`, `dados/andares/N_nome.tres`, chefe e uma arena em `plantas.py`.
- **Arma nova:** estenda `Arma`, crie `dados/martelos/<id>.tres` com `familia`, trate em `Zelador.empunhar()`, ponha o id em `Perfil.MARTELOS` e dê a ela melhorias com `armas = ["<familia>"]`.
- **Peça nova:** estenda `Peca` e escreva `_efeito()`; crie `jogo/pecas/<tipo>.tscn` e `dados/pecas/<tipo>.tres`; desenhe em `peca_desenho.gd`; inclua em `Sala.TIPOS_DE_PECA`; ícone `icone_peca_<tipo>.png`. `golpeada()` diz como reage às armas que não são o martelo. Use `alcance()`, `dano()` e `multiplicador()`, que já contam a reforma.
- **Melhoria nova:** se só vale para uma arma, preencha `armas`. Crie `dados/melhorias/<id>.tres` e use `Turno.valor(&"id", padrao)` onde ela age. Ícone `arte/ui/icone_<id>.png`.
- **Martelo novo:** `dados/martelos/<id>.tres`, a parte `martelo_<id>` em `personagens.py`, o id em `Perfil.MARTELOS` e um feito que o libere.
- **Memorando novo:** `dados/memorandos/<id>.tres` com a descrição "ruim|bom"; use `Turno.memo(&"id", padrao)` ou `Turno.memorando == &"id"`; ícone `icone_memo_<id>.png`.
- **Feito novo:** `dados/feitos/<id>.tres`, a conta em `Perfil.progresso()` e o postal em `quarto.py`.
- **Som novo:** receita em `arte/como_foi_feita/sons.py`, arquivos em `sons/`.
- **Gerar o `.exe`:** Projeto > Exportar > Windows, na Godot. Na primeira vez ela pede para baixar os modelos de exportação.
- **Turma, risco ou ocorrência:** crie o arquivo na pasta de `dados/`. Risco novo age com `Turno.regra(&"id", padrao)`.

## Dificuldade medida
Robô novo (mira, desvia de avisos e se distrai como gente), em 28/12/2026, sem móveis, 5 rondas por arma, habilidade 0.6: martelo venceu 3 de 5, rodo 3 de 5, desentupidor 4 de 5, pregadora 5 de 5 (depois disso ela perdeu um pouco de força). Habilidade 0.3 com o martelo: 0 de 4. Uma ronda tem de 6 a 15 minutos só de luta. Quase toda queda é para chefe, que é o pretendido: eles acertam o robô de 2 a 5 vezes por luta.

São amostras pequenas: servem para comparar antes e depois, não como verdade. Os números da etapa 5 para trás vêm de outro robô e não se comparam.

## Etapas
- [x] **1. Base:** zelador, martelo e guerreiro. Aprovada em 28/12/2026.
- [x] **2. Paridade:** cinco peças, ladino, clériga, arqueira, Sir Galante, cinco invasões, 13 melhorias. Aprovada em 28/12/2026, com suporte a controle.
- [x] **3. Run completa:** 8 invasões, mural, máquina, ocorrências, bardo, mago, paladino, Dona Norma, ralo, mola e 29 melhorias. Montada em 28/12/2026; aprovada em 28/12/2026.
- [x] **Personagens pintados:** os dez refeitos em 28/12/2026; aprovados em 28/12/2026.
- [x] **4. Entre runs:** quartinho, 5 martelos, 9 memorandos, 12 feitos com postais, 6 móveis, periculosidade. Montada em 28/12/2026; aprovada em 28/12/2026.
- [x] **5. Acabamento:** música própria, sons gravados, opções, peças pintadas e `.exe`. Montado em 28/12/2026; aprovada em 28/12/2026.
- [ ] **6. A Ronda:** quatro andares, 21 salas desenhadas, portas, salas de compra e cura, quatro chefes com três fases, turista e alquimista, e três armas novas com 14 melhorias. Montada em 28/12/2026; falta jogar e aprovar.

Versões: https://github.com/victorschmidt21/zelador, direto na `main`.

Protótipo de referência: https://claude.ai/artifact/UtUBbMVv8fqVuumxWj2AVW
