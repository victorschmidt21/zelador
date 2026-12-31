# O Zelador: regras do projeto

Leia antes de mudar qualquer coisa. Atualize quando uma decisão mudar.

## O jogo
Roguelite de ação para PC, visto de cima. O Senhor das Trevas saiu de férias e o zelador defende a masmorra contra heróis invasores. Tom: humor de repartição, sem piada forçada. Projeto pessoal, sem publicação em loja. O repositório é público desde 29/12/2026, para o Switch baixar versões novas: nada de senha, token, IP ou arquivo pessoal aqui.

**A Ronda** (desde 28/12/2026): os heróis ocuparam a masmorra inteira. O Zé sobe quatro andares, de sala em sala. Em cada sala de luta: **entrar** (as peças já vêm posicionadas; Enter, Tab ou Y arrumam), **limpar**, **pegar o prêmio** no meio e **escolher a porta**, que mostra o que vem depois.

Um andar tem 7 salas (`roteiro` em `run.tres`): luta, escolha, escolha, luta, escolha, copa ou enfermaria, chefe. Andares: Masmorra (Brunilda), Cozinha (Chef Flambado), Arquivo Morto (Dona Norma) e Salão do Trono (Sir Galante).

Entre os turnos fica o **quartinho do Zé**: vales compram móveis, feitos liberam armas, melhorias e memorandos, e a placa liga a periculosidade. Do segundo turno em diante, bater o ponto oferece 3 memorandos.

## Pilares (na dúvida, eles decidem)
1. **O martelo é a estrela.** Arremessar e chamar de volta tem que ser gostoso sem nada em volta.
2. **A volta é a habilidade central.** O martelo atravessa e acerta tudo no caminho até a mão.
3. **Toda peça reage ao martelo.** Peça que não reage não entra.
4. **Preparar é opcional e rápido.** As peças entram arrumadas; mexer nelas é para quem quer.
5. **Cada arma é outro jogo.** Todas têm um segundo gesto que rende mais, mas o gesto não pode ser o mesmo: se trocar o desenho não muda como se joga, a arma não entra. Nenhuma arma pode ser jogada só apertando um botão.
6. **Cada turno é uma build.** O jogador escolhe, e escolher é abrir mão.

## Decisões tomadas
- Godot 4.7.2, GDScript, renderizador Compatibility, para rodar em PC simples.
- Física a 120 quadros por segundo no PC e 60 no Switch: nunca conte quadros, use tempo (`Plataforma.a_cada(segundos)`). A tela mostra 1200 × 700; as salas são maiores e a câmera segue o Zé.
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
- **Setores:** Elétrica, Caldeiraria, Refrigeração, Faxina e Obras. Três ficam de plantão por turno (`Turno.setores`) e só eles oferecem melhorias. Antes disso o jogador pegava quase tudo (18 por turno) e as rondas ficavam iguais.
- **Crachá** (`Turno.ESPACOS`): 1 golpe, 1 segundo gesto, 1 esquiva, 1 peças, 3 bolsos, 2 oficina, 1 combinação. Principal nova troca a antiga e herda o nível. Nunca crie melhoria sem espaço.
- **Toda principal existe nos cinco setores e serve a qualquer arma.** Ela age em `Reacao`, chamada por `Arma.ferir(..., via)`. O `gatilho` da arma diz quanto cada acerto enche o medidor.
- **Oficina** é o único lugar das mudanças na própria arma. No 1º e no 3º andar há sempre uma porta para ela.
- **Combinações:** uma por par de setores (`setores`) ou de melhorias da arma (`requer`). Só aparecem para quem tem as metades, e somem se uma metade sair. A etiqueta avisa quando uma melhoria abre uma.
- **Rodo tem ritmo:** só o golpe no tempo do anel emenda, enche o balde e rebate tiro. Clicar sem parar precisa render bem menos (há teste).
- **Pregadora é longe e perto:** o prego quase não dói; a marretada curta enterra todos e recarrega. Os pregos não voltam voando: isso era o martelo de novo.
- **Modelos:** cada arma tem variações com poder próprio (`jeito`), liberadas por chefes vencidos com a família (`pede_chefes`).
- **Todo apoio tem resposta:** pancada cala o bardo e cancela a troca do mago; a vassoura estoura a bolha do paladino.
- **O que se libera abre jeitos de jogar, não poder.** Martelos, memorandos e melhorias mudam a regra. Só cama, cafeteira e gato dão força, e pouca.
- **Memorando é troca:** um lado ruim e um bom, os dois no papel. Recusar é sempre uma opção.
- **Nada de obrigação:** sem prêmio diário, contagem de dias ou perda por não jogar.
- O perfil (`user://perfil.json`) tem cópia de reserva. Campo novo sempre com valor padrão, para não invalidar o progresso.
- **Gravar trava a tela no cartão SD.** Trocar de arma ou de periculosidade usa `salvar_logo()` (junta tudo em meio segundo); compra e fim de turno usam `salvar()`. Sair do quartinho, HOME e fechar gravam o que estiver pendente.
- **Nada de `load()` durante a luta.** Todo arquivo com caminho montado passa pelo `Acervo` (`imagem`, `cena`, `ficha_heroi`, `ficha_peca`), que lê uma vez e segura. Arquivo novo entra também nas listas de carga dele, que rodam em segundo plano na capa. Quem quiser alterar uma ficha usa `duplicate()`.
- **Trocar de sala é `Sala.passar()`:** fecha a cortina, espera o que faltar carregar, monta e abre. Menus e portas chamam `bater_o_ponto()`, `ir_treinar()`, `ir_continuar()`; os testes chamam direto `novo_turno()`.
- **O que aparece muito na luta sai de `Formas`** (disco, anel, brilho, risco, chama, tiro), tudo em `arte/formas.png`: em sequência, vira uma chamada de desenho só. `draw_circle`, `draw_arc` e traço suavizado custam uma chamada cada.
- **Parado não se redesenha.** Peça, objeto e porta dizem em `se_mexe()` e `_estado()` quando precisam. Tochas são desenhadas juntas por `Chamas`.
- **Listas prontas:** `Heroi.todos` em vez de procurar no grupo; `Turno.valor()`, `tem()` e `regra()` leem valores guardados. Quem mexer em `Turno.melhorias` por fora chama `Turno.refazer_valores()`.
- **Capa e quartinho escondem a sala inteira.** Quem anima o cenário para quando não está visível. Os memorandos mostram a sala atrás.
- **O quartinho redesenha só o que muda:** `desenho` (parado), `_vivo` (arma em foco, Zé e gato), `_etiquetas` e `_moldura`.
- **Som em três camadas** (estalo, corpo, peso) e várias gravações por nome. O combo sobe o tom da pancada.
- **Música em camadas sincronizadas:** calma, luta e tensão têm o mesmo tamanho; o jogo só muda o volume.
- **Nunca mude `volume_db` de um tocador que está tocando.** Na Godot 4.7.2 isso derruba o jogo de vez em quando (reproduzido em 28/12/2026). Use o volume da camada ou pare antes.
- Tremor e clarões têm opção para desligar. Efeito novo que pisca precisa respeitar `Opcoes.claroes`.
- **Switch:** tudo o que muda lá passa por `Plataforma.switch`; no PC nada muda. Detalhes e motivos em `SWITCH.md`. O processador é o gargalo: cenário parado é pintado uma vez, nada se redesenha fora da tela, e plugin nativo ou C# não funcionam.
- **Atualização pelo jogo** (`Atualizador`, só no Switch, em Opções): baixa o `.pck` para `data/versoes/`, confere tamanho e SHA-256 e muda o `args.txt`. O `.pck` em uso nunca é tocado, e só o apontador muda. Não procura sozinho, não aceita outro motor nem outro endereço, e volta atrás se a versão nova não rodar 5 s em três aberturas. Nada em `data/` fora de `versoes/` e `atualizacao.json` pode ser apagado.
- **Download sem thread:** com `use_threads`, cancelar com o Wi-Fi caído congela o jogo.
- **No cartão, renomear por cima falha:** apague antes. Arquivo aberto também não se renomeia nem se apaga: chame `close()` à mão, porque depois de um `await` a variável ainda segura o arquivo.
- No máximo 9 peças (`limite_de_pecas`).
- Martelada em peça desarmada ou estátua caída conserta. Um toque do martelo vale uma vez.
- O jogo inteiro funciona no controle, menus e preparação incluídos. Toda ação nova precisa de botão no controle e texto para os dois (`Entrada.no_controle`, `Entrada.botao()`).
- **Direcional e analógico nos menus passam pelo repetidor de `Entrada`** (um passo na hora, espera, repete). Todo objeto do quartinho tem os quatro vizinhos definidos em `_ligar_vizinhos()`: objeto novo entra lá. O foco tem contorno laranja.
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
| `dados/` | Números e textos. `run.tres`: roteiro do andar e preços; `andares/`; `plantas/` (geradas); `temas/`: turmas; `condicoes/`: riscos; `setores/`; `bonus/`: prêmios; `martelos/`: todas as armas; `ocorrencias/`; `maquina/` |
| `jogo/nucleo/` | `Plataforma` (o que muda no Switch, medidor), `Acervo` (arquivos guardados e carga em segundo plano), `Formas` (desenhos prontos em lote), `Atualizador` (versão nova pelo Wi-Fi), `Reacao` (o que os setores fazem), `Efeitos` (faíscas, tremor, congelamento), `Som`, `Musica`, `Opcoes`, `Traco` (desenho), `Boneco` (animação), `Entrada` (teclado ou controle, vibração) |
| `jogo/turno/` | `Turno`: estado da run, melhorias, sorteio das portas, gorjetas e jogo salvo. `Perfil`: o que fica entre os turnos |
| `jogo/zelador/` | Jogador |
| `jogo/armas/` | `arma.gd` é a base; `Martelo`, `Rodo` (e `Vapor`), `Pregadora` (e `Prego`), `Desentupidor` |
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
- **Melhoria nova:** `dados/melhorias/<id>.tres` com `espaco` e `setor`; use `Turno.valor(&"id", padrao)` onde ela age. Principal leva `valores` (três níveis) e o texto usa `{golpe}`, `{volta}` e `{v}`. Mudança de arma é `espaco = "oficina"` com `armas`. Ícone em `setores.py`, `arte/ui/icone_<id>.png`.
- **Setor novo:** `dados/setores/`, quatro principais, dois bolsos, uma combinação com cada outro setor e o emblema.
- **Modelo novo:** `dados/martelos/<familia>_<nome>.tres` com `jeito` e `pede_chefes`, a parte em `personagens.py`, o id no fim de `Perfil.MARTELOS` e um caso em `_modelos` nos testes.
- **Martelo novo:** `dados/martelos/<id>.tres`, a parte `martelo_<id>` em `personagens.py`, o id em `Perfil.MARTELOS` e um feito que o libere.
- **Memorando novo:** `dados/memorandos/<id>.tres` com a descrição "ruim|bom"; use `Turno.memo(&"id", padrao)` ou `Turno.memorando == &"id"`; ícone `icone_memo_<id>.png`.
- **Feito novo:** `dados/feitos/<id>.tres`, a conta em `Perfil.progresso()` e o postal em `quarto.py`.
- **Forma ou tiro novo:** desenhe em `arte/como_foi_feita/formas_quadros.gd` ou `formas.py` e rode os dois: saem `arte/formas.png` e `jogo/nucleo/formas_mapa.gd`.
- **Som novo:** receita em `arte/como_foi_feita/sons.py`, arquivos em `sons/`.
- **Gerar o `.exe`:** Projeto > Exportar > Windows, na Godot. Na primeira vez ela pede para baixar os modelos de exportação.
- **Gerar para o Switch:** `gerar-switch.bat` (o guia é o `SWITCH.md`). `switch-no-pc.bat` abre a mesma versão no PC. Os testes rodam nos dois modos: com `ZELADOR_SWITCH=1` e `--fixed-fps 60` para o Switch.
- **Publicar versão para o Switch:** só quando o dono pedir. Aumente a versão em `project.godot` e no preset do Switch em `export_presets.cfg`, escreva `novidades.txt` (versão na primeira linha), faça commit e push, e rode `publicar-versao.bat`. O caminho do dia a dia é `publicar-pronto.bat`: publica o que o Claude deixou em `pronto/switch/publicar` (`o-zelador.pck`, `versao.json` e `commit.txt`), com a conta do dono; a sessão do Claude não pode criar Releases. Sem os dois, crie o Release `vX.Y.Z` na página do GitHub com `o-zelador.pck` e `versao.json` (sem marcar pre-release).
- **Turma, risco ou ocorrência:** crie o arquivo na pasta de `dados/`. Risco novo age com `Turno.regra(&"id", padrao)`.

## Dificuldade medida
Robô de habilidade 0.6 (mira, desvia de avisos, se distrai como gente e escolhe combinação quando aparece), sem móveis, em 29/12/2026, já com o crachá limitado:

| Arma | Venceu | Melhorias no fim |
| --- | --- | --- |
| Rodo | 3 de 6 | 7,7 |
| Pregadora | 2 de 6 | 7,3 |
| Desentupidor | 5 de 6 | 7,8 |
| Martelo | 0 de 4 | 7,0 |
| Esfregão a vapor | 1 de 4 | 7,8 |
| Espanador de teto | 2 de 4 | 7,5 |
| Desentupidor industrial | 4 de 4 | 7,8 |
| Desentupidor de pressão (depois perdeu força) | 4 de 4 | 7,8 |
| Grampeador | 3 de 4 | 7,2 |
| Rebitadeira | 1 de 4 | 7,5 |

Na versão anterior, o mesmo robô venceu 4 de 5 com o rodo, com 18,6 melhorias, e 0 de 5 com o martelo. O robô joga mal de martelo: serve para comparar versões, não armas. Com menos melhorias por turno, a vida dos heróis por andar caiu 32% e a dos chefes, 15% (Flambado, 22%).

São amostras pequenas: servem para comparar antes e depois, não como verdade.

## Etapas
- [x] **1. Base:** zelador, martelo e guerreiro. Aprovada em 28/12/2026.
- [x] **2. Paridade:** cinco peças, ladino, clériga, arqueira, Sir Galante, cinco invasões, 13 melhorias. Aprovada em 28/12/2026, com suporte a controle.
- [x] **3. Run completa:** 8 invasões, mural, máquina, ocorrências, bardo, mago, paladino, Dona Norma, ralo, mola e 29 melhorias. Montada em 28/12/2026; aprovada em 28/12/2026.
- [x] **Personagens pintados:** os dez refeitos em 28/12/2026; aprovados em 28/12/2026.
- [x] **4. Entre runs:** quartinho, 5 martelos, 9 memorandos, 12 feitos com postais, 6 móveis, periculosidade. Montada em 28/12/2026; aprovada em 28/12/2026.
- [x] **5. Acabamento:** música própria, sons gravados, opções, peças pintadas e `.exe`. Montado em 28/12/2026; aprovada em 28/12/2026.
- [ ] **6. A Ronda:** quatro andares, 21 salas desenhadas, portas, salas de compra e cura, quatro chefes com três fases, turista e alquimista, e três armas novas com 14 melhorias. Montada em 28/12/2026; jogada em 29/12/2026: gostou das armas, mas a pregadora parecia o martelo, o rodo se jogava sozinho e dava para pegar todas as melhorias.
- [ ] **7. Builds:** setores, crachá com limite, níveis, dez combinações de setores, rodo com ritmo, pregadora refeita e seis modelos de arma. Montada em 29/12/2026; falta jogar e aprovar.
- [ ] **Switch:** port caseiro com `bavvtm/godot-platform-switch`. Jogo adaptado em 29/12/2026; roda no console e o combate está bom. Capa e quartinho refeitos em 29/12/2026 para ficarem fluidos; no console, a capa ficou em 60 quadros por segundo; falta medir o quartinho. Começo do turno e luta refeitos na 0.9.0 para ficarem fluidos (a primeira sala estava em 43); falta medir no console com o roteiro do `SWITCH.md` e decidir a opção de teste **Tochas pintadas**. Atualização pelo jogo montada na versão 0.8.0: a troca de `.pck` foi provada no console em 29/12/2026; o botão baixou lá, mas falhou ao trocar o arquivo (0.8.0, em 31/12/2026). Corrigido na 0.9.1, que precisa ir por cabo; falta provar o botão no console a partir dela.

Versões: https://github.com/victorschmidt21/zelador, direto na `main`.

Protótipo de referência: https://claude.ai/artifact/UtUBbMVv8fqVuumxWj2AVW
