# O Zelador

- `pronto/O Zelador.exe`: o jogo pronto, sem precisar da Godot. Não vai para o GitHub, porque passa do limite de 100 MB; gere pela Godot em Projeto > Exportar.
- `gerar-switch.bat`: gera a versão de Nintendo Switch. Leia antes o `SWITCH.md`.
- `publicar-pronto.bat`: publica os arquivos que já estão em `pronto/switch/publicar`. Confere, mostra a versão e pede confirmação. Precisa do `gh` com login.
- `publicar-versao.bat`: publica uma versão no GitHub para o Switch baixar pelo próprio jogo. Testa, gera, mostra tudo e pede confirmação. O texto vem de `novidades.txt`.
- `switch-no-pc.bat`: abre no PC a versão do Switch, para testar com um controle.
- `jogar.bat`: abre o jogo a partir do projeto. Use este depois de mudar alguma coisa.
- `abrir-na-godot.bat`: abre o projeto no editor. F5 roda o jogo.
- `testar.bat`: roda os testes das regras.

Os atalhos procuram a Godot em `..\Godot`. Se mudar a pasta de lugar, ajuste o caminho neles.

## Controles
O jogo troca sozinho entre teclado e controle, conforme o que você usar.

| Ação | Teclado e mouse | Controle Xbox | PlayStation |
| --- | --- | --- | --- |
| Andar | WASD ou setas | Analógico esquerdo | Analógico esquerdo |
| Mirar | Mouse | Analógico direito | Analógico direito |
| Usar a arma (no martelo, segure para carregar) | Clique esquerdo | RT, RB ou X | R2, R1 ou Quadrado |
| Vassourada, sem o martelo | Clique esquerdo | RT, RB ou X | R2, R1 ou Quadrado |
| Segundo golpe da arma (no martelo, chamar de volta) | Clique direito ou E | LT ou LB | L2 ou L1 |
| Esquivar | Espaço | A ou B | Cruz ou Círculo |
| Pausar | Esc | Menu | Options |
| Pegar e soltar peça | Clique ou arraste | A; B cancela | Cruz; Círculo cancela |
| Arrumar as peças antes da luta, e terminar | Enter ou Tab | Y | Triângulo |
| Pegar prêmio, usar máquina, passar pela porta | Encoste | Encoste | Encoste |
| Guerreiros no treino | 1 a 4 | Direcional | Direcional |

## As armas
Escolha no painel do quartinho. Rodo, Pregadora e Desentupidor têm três modelos cada: vencer chefes com a arma libera os outros, e apertar de novo no gancho troca.

| Arma | Botão principal | Segundo botão |
| --- | --- | --- |
| Martelo (cinco) | Arremessa | Chama de volta, acertando no caminho |
| Rodo de Aço | Golpeia; clicar quando o anel fica laranja emenda o segundo e o terceiro, que são os fortes | Gasta o balde, que enche com golpes no tempo, e leva todo mundo |
| Pregadora | Segure para cravar pregos de longe | De perto, marretada que enterra os pregos, joga longe e recarrega |
| Desentupidor | Gruda no herói; de novo, arremessa para onde você mira | Puxa você até a ventosa |

Sem mexer no analógico direito, a mira segue o movimento. Volumes, tela cheia (F11), tremor, clarões e vibração ficam em Opções, na capa e na pausa.

## Melhorias
Três dos cinco setores ficam de plantão em cada turno. O crachá tem um lugar para golpe, segundo gesto, esquiva e peças, três bolsos, duas mudanças de oficina e uma combinação. Escolher outra melhoria para um lugar ocupado troca a antiga e mantém o nível. Veja o crachá na pausa.

## Ajustar o jogo sem programar
Abra os arquivos de `dados/` no editor e mude os valores no Inspetor.

| Quero mudar | Arquivo |
| --- | --- |
| A sensação do martelo | `dados/martelo.tres` |
| Vida, velocidade, esquiva e vassoura | `dados/zelador.tres` |
| Ajuda de mira no controle | `mira_assistida` em `dados/zelador.tres` (0 desliga) |
| As outras armas | `dados/martelos/` |
| Memorandos, móveis e feitos | `dados/memorandos/`, `dados/moveis/` e `dados/feitos/` |
| Um herói | `dados/herois/` |
| Uma peça | `dados/pecas/` |
| Ordem das salas, cura e preços | `dados/run.tres` |
| Quantidade de heróis, luz e chefe de cada andar | `dados/andares/` |
| O desenho de uma sala | `dados/plantas/`, em letras; a legenda está em `jogo/mapa/dados_planta.gd` |
| Turmas | `dados/temas/` |
| Riscos e prêmios das portas | `dados/condicoes/` e `dados/bonus/` |
| Ocorrências | `dados/ocorrencias/` |
| Um chefe: vida, pausas e golpes | `dados/herois/`, em `numeros` |
| A força ou o texto de uma melhoria | `dados/melhorias/` |

Esses arquivos só guardam o que for diferente do padrão, por isso alguns parecem vazios num editor de texto.

O jogo salva sozinho ao entrar em cada sala. O progresso do quartinho fica à parte; o `.exe` e o projeto usam o mesmo. O histórico está em https://github.com/victorschmidt21/zelador.

As regras e decisões do projeto estão em `CLAUDE.md`.
