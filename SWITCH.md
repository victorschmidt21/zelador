# O Zelador no Nintendo Switch

Versão caseira (`.nro`), para um Switch desbloqueado com Atmosphère. Não serve para a eShop nem para console sem desbloqueio. Console desbloqueado corre risco de banimento online.

## Gerar
1. **Uma vez só:** na [página de versões](https://github.com/bavvtm/godot-platform-switch/releases/latest), em Assets, baixe o arquivo que começa com `switch_exporter` e termina em `.zip`. Deixe em Downloads: o `gerar-switch.bat` extrai sozinho para `addons/switch_exporter`. É o motor da Godot 4.7.2 já compilado para o Switch.
2. Rode `gerar-switch.bat`. Sai a pasta `pronto/switch/o-zelador`, com `o-zelador.nro` e `o-zelador.pck`.
3. Copie a pasta `o-zelador` para dentro de `switch`, no cartão SD. Os dois arquivos andam sempre juntos: de versões diferentes, não combinam.

## Abrir
Abra o Homebrew Menu **segurando R ao iniciar um jogo instalado**. Pelo Álbum falta memória e ele não abre. A primeira vez pode passar uns 20 segundos em tela preta: não feche.

O progresso fica em `switch/o-zelador/data`, no cartão, separado do PC. Apagar a pasta do jogo apaga o progresso.

## Medir a capa e o quartinho
Meta: 60 quadros por segundo no portátil e nenhum quadro acima de 33 ms ao mover o foco.

1. Apague `switch/o-zelador/data/medicao.txt`, se existir. Em Opções, ligue o **Medidor de quadros**.
2. No portátil, fique 20 segundos parado na capa.
3. Vá ao quartinho e fique 20 segundos parado.
4. Passe por todos os objetos: primeiro com toques, depois segurando o direcional e o analógico.
5. Troque de arma cinco vezes. Abra e feche os postais.
6. Vá e volte entre a capa e o quartinho três vezes.
7. Se der, repita na TV.
8. Volte à capa, feche o jogo pelo menu e traga o `medicao.txt`.

O arquivo diz, por tela, os quadros por segundo, o pior quadro, o tempo de script e as chamadas de desenho. Também marca o pior quadro logo depois de mover o foco e a demora de cada troca de tela. Ele fica na memória e só vai para o cartão ao trocar de tela, pausar ou fechar, para a gravação não atrapalhar a medida.

Se ainda faltar, é esse arquivo que decide o próximo passo. Nada de otimizar no palpite.

### O que já foi medido no PC (29/12/2026)
Modo Switch num computador sem placa de vídeo. Serve para comparar antes e depois, **não** diz a velocidade no console.

| Medida | Antes | Depois |
| --- | --- | --- |
| Quartinho: script por quadro | 2,77 ms | 0,04 ms |
| Capa: script por quadro | 0,12 ms | 0,06 ms |
| Mover o foco: média / pior | 4,30 / 5,98 ms | 0,47 / 0,71 ms |
| Primeira ida ao quartinho | 35,3 ms | 2,3 ms |
| Quartinho: chamadas de desenho | 75 | 48 |
| Capa: chamadas de desenho | 72 | 44 |

Se na TV ficar lento, ligue **Tela mais leve** em Opções.

Conferir também: A confirma e B cancela; ZR e ZL usam a arma; vibração; som sem estalos; HOME pausa a luta; dormir e acordar; sair pelo menu volta ao Homebrew Menu.

## Testar sem o console
`switch-no-pc.bat` abre a mesma versão no PC, com um controle ligado. Serve para telas, botões e regras, não para desempenho.

## O que muda no Switch
Tudo passa por `jogo/nucleo/plataforma.gd` (`Plataforma.switch`). No PC nada disso vale.

| Coisa | No Switch | Por quê |
| --- | --- | --- |
| Física | 60 passos por segundo, em vez de 120 | O processador é bem mais fraco |
| Cenário | Pintado uma vez numa imagem ao entrar na sala | Numa luta de teste, 385 chamadas de desenho viraram 152 |
| Relevo das pedras | Não reage às tochas | Preço da imagem pronta |
| Fora da tela | Heróis, peças e tochas não se redesenham | Economia |
| Quartinho | A parte viva se anima 30 vezes por segundo; o resto só quando muda | Relia arquivos e redesenhava tudo a cada quadro |
| Botões | A confirma, B cancela, nomes do Joy-Con | O port entrega os botões pela posição |
| HOME | Pausa a luta | O aviso de lá é outro |
| Toque | Desligado | Viraria golpe |

## Por que este port
Comparados em 29/12/2026:

| Projeto | Situação |
| --- | --- |
| **[bavvtm/godot-platform-switch](https://github.com/bavvtm/godot-platform-switch)** (escolhido) | Mesma Godot do jogo (4.7.2), motor já compilado, exporta pelo editor, OpenGL Compatibility, vibração e 1080p na TV. Já rodou um roguelite 2D visto de cima |
| [SnepOMatic/Godot-for-Nintendo-Switch](https://github.com/SnepOMatic/Godot-for-Nintendo-Switch) (plano B) | Motor pronto, mas da Godot 4.8. Abre o mesmo `.pck` por um menu próprio |
| [calosguilherme/godot-switch-nro](https://github.com/calosguilherme/godot-switch-nro) | 4.7.2, mas exige WSL, Docker, 25 GB e 1 hora de compilação |
| [DemoxDev/godot-switch-template](https://github.com/DemoxDev/godot-switch-template) | 4.7.2, exige compilar, sem vibração |
| [Homebrodot](https://github.com/Homebrodot/Godot) | Godot 3.5: o jogo teria que ser reescrito |
