# O Zelador

- `pronto/O Zelador.exe`: o jogo pronto, sem precisar da Godot.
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
| Arremessar (segure para carregar) | Clique esquerdo | RT, RB ou X | R2, R1 ou Quadrado |
| Vassourada, sem o martelo | Clique esquerdo | RT, RB ou X | R2, R1 ou Quadrado |
| Chamar o martelo | Clique direito ou E | LT ou LB | L2 ou L1 |
| Esquivar | Espaço | A ou B | Cruz ou Círculo |
| Pausar | Esc | Menu | Options |
| Pegar e soltar peça | Clique ou arraste | A; B cancela | Cruz; Círculo cancela |
| Abrir a porta | Enter ou o botão | Y | Triângulo |
| Abrir a máquina | M ou o botão | X | Quadrado |
| Guerreiros no treino | 1 a 4 | Direcional | Direcional |

Sem mexer no analógico direito, a mira segue o movimento. Volumes, tela cheia (F11), tremor, clarões e vibração ficam em Opções, na capa e na pausa.

## Ajustar o jogo sem programar
Abra os arquivos de `dados/` no editor e mude os valores no Inspetor.

| Quero mudar | Arquivo |
| --- | --- |
| A sensação do martelo | `dados/martelo.tres` |
| Vida, velocidade, esquiva e vassoura | `dados/zelador.tres` |
| Ajuda de mira no controle | `mira_assistida` em `dados/zelador.tres` (0 desliga) |
| Os outros martelos | `dados/martelos/` |
| Memorandos, móveis e feitos | `dados/memorandos/`, `dados/moveis/` e `dados/feitos/` |
| Um herói | `dados/herois/` |
| Uma peça | `dados/pecas/` |
| Tamanho das invasões, preços e cartões-postais | `dados/run.tres` |
| Turmas do mural | `dados/temas/` |
| Riscos e prêmios do mural | `dados/condicoes/` e `dados/bonus/` |
| Ocorrências | `dados/ocorrencias/` |
| A primeira invasão e os chefes | `dados/invasoes/` |
| A força ou o texto de uma melhoria | `dados/melhorias/` |

Esses arquivos só guardam o que for diferente do padrão, por isso alguns parecem vazios num editor de texto.

O jogo salva sozinho no começo de cada preparação. O progresso do quartinho fica à parte; o `.exe` e o projeto usam o mesmo. As versões anteriores do projeto ficam em `versoes/`.

As regras e decisões do projeto estão em `CLAUDE.md`.
