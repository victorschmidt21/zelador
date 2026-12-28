# O Zelador: regras do projeto

Leia antes de mudar qualquer coisa. Atualize quando uma decisão mudar.

## O jogo
Roguelite de ação para PC, visto de cima. O Senhor das Trevas saiu de férias e o zelador defende a masmorra contra heróis invasores. Tom: humor de repartição, sem piada forçada. Projeto pessoal, sem publicação.

Ciclo de uma invasão: **preparar** a sala com peças (e gastar gorjetas na máquina), **defender** com o martelo, **escolher** 1 de 3 melhorias e, no **mural**, qual turma vem depois.

A run tem 8 invasões. A 1ª é fixa, a 4ª é Dona Norma e a 8ª é Sir Galante. As outras saem do mural. Depois da 2ª e da 5ª acontece uma ocorrência.

Entre os turnos fica o **quartinho do Zé**: vales compram móveis, feitos liberam martelos, melhorias e memorandos, e a placa liga a periculosidade. Do segundo turno em diante, bater o ponto oferece 3 memorandos.

## Pilares (na dúvida, eles decidem)
1. **O martelo é a estrela.** Arremessar e chamar de volta tem que ser gostoso sem nada em volta.
2. **A volta é a habilidade central.** O martelo atravessa e acerta tudo no caminho até a mão.
3. **Toda peça reage ao martelo.** Peça que não reage não entra.
4. **Preparar é rápido.** Poucas peças, no máximo 30 segundos.

## Decisões tomadas
- Godot 4.7.2, GDScript, renderizador Compatibility, para rodar em PC simples.
- Física a 120 quadros por segundo. Mundo de 1200 × 700.
- Números ficam em `dados/*.tres`, nunca soltos no código.
- Sala, capa e interface são imagens em `arte/`. Personagens são pintados em partes (`arte/personagens/`) e animados por `Boneco`. Peças são desenhadas por código (`peca_desenho.gd`). Sons e música são arquivos em `sons/` e `musica/`.
- Nomes em português sem acento no código; textos do jogo com acento.
- O guerreiro apara o martelo de frente só na ida. Na volta, nada apara.
- O zelador é à prova de fogo.
- **Entre invasões, tudo às claras:** quem vem, o risco e o prêmio aparecem antes da escolha, e cada saída de uma ocorrência diz o que faz. Nada de surpresa ruim escondida.
- **Mais risco, melhor prêmio:** o 1º aviso nunca tem risco; o 3º sempre tem e paga melhor.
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
- Peça trocada pelo mago volta ao lugar no fim da invasão.
- Pilar 4 vale: no máximo 9 peças (`limite_de_pecas`).
- Martelada em peça desarmada ou estátua caída conserta. Um toque do martelo vale uma vez.
- O jogo inteiro funciona no controle, menus e preparação incluídos. Toda ação nova precisa de botão no controle e texto para os dois (`Entrada.no_controle`, `Entrada.botao()`).
- A mira assistida ignora herói que apararia o golpe.
- Botões de menu esperam 0,45 s antes de aceitar aperto.
- Um herói ferido pode fugir por invasão, e volta mais forte na seguinte. Ninguém foge na última.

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
| `dados/` | Números e textos. `run.tres`: tamanho da run e preços; `temas/`: turmas do mural; `condicoes/`: riscos; `bonus/`: prêmios; `ocorrencias/`; `maquina/`; `invasoes/`: só as de lugar fixo |
| `jogo/nucleo/` | `Efeitos` (faíscas, tremor, congelamento), `Som`, `Musica`, `Opcoes`, `Traco` (desenho), `Boneco` (animação), `Entrada` (teclado ou controle, vibração) |
| `jogo/turno/` | `Turno`: estado da run, melhorias, sorteio do mural, gorjetas e jogo salvo. `Perfil`: o que fica entre os turnos |
| `jogo/zelador/`, `jogo/martelo/` | Jogador e arma |
| `jogo/herois/` | `heroi.gd` e `heroi_desenho.gd` são a base; cada tipo tem sua pasta |
| `jogo/pecas/` | `peca.gd` é a base; `fogo.gd` cuida de todo o fogo |
| `arte/` | Imagens, créditos e os programas que as pintaram |
| `jogo/cenario/` | Tochas, luzes, porta, a capa e o quartinho |
| `jogo/sala/` | `sala.gd` conduz a run por uma fila de telas (`_proxima_tela()`); `preparador.gd` move peças |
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
- **Herói novo:** estenda `Heroi` e escreva `_agir()`; pinte-o em `arte/como_foi_feita/personagens.py` (gera `arte/personagens/<tipo>.tres` e o retrato do mural); estenda `HeroiDesenho`; crie a cena em `jogo/herois/<tipo>/<tipo>.tscn`, o arquivo `dados/herois/<tipo>.tres` e os nomes em `Turno.NOMES`. Dê `custo` e `desde`, ponha o tipo em `dados/temas/`. Chefe: `chefe = true` e `fases()`.
- **Peça nova:** estenda `Peca` e escreva `_efeito()`; crie `jogo/pecas/<tipo>.tscn` e `dados/pecas/<tipo>.tres`; desenhe em `peca_desenho.gd`; inclua em `Sala.TIPOS_DE_PECA`; ícone `icone_peca_<tipo>.png`. Use `alcance()`, `dano()` e `multiplicador()`, que já contam a reforma.
- **Melhoria nova:** crie `dados/melhorias/<id>.tres` e use `Turno.valor(&"id", padrao)` onde ela age. Ícone `arte/ui/icone_<id>.png`.
- **Martelo novo:** `dados/martelos/<id>.tres`, a parte `martelo_<id>` em `personagens.py`, o id em `Perfil.MARTELOS` e um feito que o libere.
- **Memorando novo:** `dados/memorandos/<id>.tres` com a descrição "ruim|bom"; use `Turno.memo(&"id", padrao)` ou `Turno.memorando == &"id"`; ícone `icone_memo_<id>.png`.
- **Feito novo:** `dados/feitos/<id>.tres`, a conta em `Perfil.progresso()` e o postal em `quarto.py`.
- **Som novo:** receita em `arte/como_foi_feita/sons.py`, arquivos em `sons/`.
- **Gerar o `.exe`:** Projeto > Exportar > Windows, na Godot. Na primeira vez ela pede para baixar os modelos de exportação.
- **Turma, risco ou ocorrência:** crie o arquivo na pasta de `dados/`. Risco novo age com `Turno.regra(&"id", padrao)`.

## Dificuldade medida
Robô, na etapa 3 (8 invasões, 20 runs cada): habilidade 0.3 venceu 15%; 0.6 venceu 60%. Robô, na etapa 2: habilidade 0.3 venceu 36% de 28 runs; 0.6 venceu 58% de 24. No protótipo aprovado: 18% e 55%, com 40 runs cada.

## Etapas
- [x] **1. Base:** zelador, martelo e guerreiro. Aprovada em 28/12/2026.
- [x] **2. Paridade:** cinco peças, ladino, clériga, arqueira, Sir Galante, cinco invasões, 13 melhorias. Aprovada em 28/12/2026, com suporte a controle.
- [ ] **3. Run completa:** 8 invasões, mural, máquina, ocorrências, bardo, mago, paladino, Dona Norma, ralo, mola e 29 melhorias. Montada em 28/12/2026; falta jogar e aprovar.
- [x] **Personagens pintados:** os dez refeitos em 28/12/2026; falta aprovar.
- [ ] **4. Entre runs:** quartinho, 5 martelos, 9 memorandos, 12 feitos com postais, 6 móveis, periculosidade. Montada em 28/12/2026; falta jogar e aprovar.
- [ ] **5. Acabamento:** música própria, sons gravados, opções, peças pintadas e `.exe`. Montado em 28/12/2026; falta jogar e aprovar.

Protótipo de referência: https://claude.ai/artifact/UtUBbMVv8fqVuumxWj2AVW
