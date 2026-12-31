# O Zelador no Nintendo Switch

Versão caseira (`.nro`), para um Switch desbloqueado com Atmosphère. Não serve para a eShop nem para console sem desbloqueio. Console desbloqueado corre risco de banimento online.

## Gerar
1. **Uma vez só:** na [página de versões](https://github.com/bavvtm/godot-platform-switch/releases/latest), em Assets, baixe o arquivo que começa com `switch_exporter` e termina em `.zip`. Deixe em Downloads: o `gerar-switch.bat` extrai sozinho para `addons/switch_exporter`. É o motor da Godot 4.7.2 já compilado para o Switch.
2. Rode `gerar-switch.bat`. Sai a pasta `pronto/switch/o-zelador`, com `o-zelador.nro`, `o-zelador.pck`, `motor.txt` e `args.txt`.
3. Copie a pasta `o-zelador` para dentro de `switch`, no cartão SD. Copie sempre os quatro e não apague a pasta `data` do cartão. Um `.pck` novo abre com um `.nro` antigo se o motor for o mesmo (testado no console em 29/12/2026); é isso que o `motor.txt` guarda.

## Abrir
Abra o Homebrew Menu **segurando R ao iniciar um jogo instalado**. Pelo Álbum falta memória e ele não abre. A primeira vez pode passar uns 20 segundos em tela preta: não feche.

O progresso fica em `switch/o-zelador/data`, no cartão, separado do PC. Apagar a pasta do jogo apaga o progresso.

## Atualizar pelo próprio jogo
No Switch: **Opções > Procurar atualização**, a partir da capa. O jogo mostra versão, tamanho e novidades, baixa com o seu sim, confere e pede para fechar e abrir de novo. Não deixe o console dormir durante o download: o port não tem como impedir, e a conexão cai. Se cair, nada muda.

**A 0.9.1 precisa ir por cabo ou FTP.** Da 0.8.0 à 0.9.0, o botão baixa mas não consegue trocar o arquivo, e nenhuma delas se conserta sozinha.

**Como funciona.** O jogo não troca o arquivo em uso. A versão nova vai para `data/versoes/` e o `args.txt`, ao lado do `.nro`, passa a apontar para ela. O progresso fica em `data` e não é tocado.

**Se a versão nova não abrir.** O jogo conta as aberturas em que ela não rodou 5 segundos. Na terceira, volta para a anterior e avisa. Se ela travar antes de rodar qualquer coisa, essa conta não acontece: **apague `switch/o-zelador/args.txt`** por cabo ou FTP, e o jogo volta a abrir o `.pck` ao lado do `.nro`.

**Instalar por cabo ou FTP depois disso.** Envie também o `args.txt` e o `motor.txt`. Sem o `args.txt` novo, o console continua abrindo a versão que baixou antes.

**Publicar uma versão.**
1. Aumente o número em `project.godot` (`config/version`) e em `export_presets.cfg` (`application/version`, no preset do Switch).
2. Em `novidades.txt`, ponha o número na primeira linha e o texto embaixo, com até 280 letras.
3. Faça commit e push.
4. Rode `publicar-versao.bat`. Ele precisa do Git e do `gh` instalados, com `gh auth login` feito uma vez, e de uma pasta baixada com `git clone`.

**Conferir no console, uma vez:**
1. Atualizar com o Wi-Fi normal e conferir versão e progresso.
2. Desligar o Wi-Fi no meio do download. Em uns 20 segundos ele avisa, e o jogo atual abre normalmente.
3. Procurar de novo já atualizado: tem que dizer que está em dia.
4. Atualizar uma segunda vez, partindo de uma versão que já foi baixada.
5. Enviar uma versão por cabo ou FTP e conferir que é ela que abre.

**Medido no console em 29/12/2026:** 26 MB em 62 segundos, 1 segundo para conferir. Renomear por cima de um arquivo existente falha.

## Medir no console
Meta: 60 quadros por segundo no portátil, nenhum quadro acima de 33 ms na luta e menos de meio segundo entre bater o ponto e andar.

Apague o `medicao.txt` antigo. Em Opções, ligue o **Medidor de quadros**, feche o jogo e siga, no portátil:

1. Abra o jogo e comece um turno logo em seguida.
2. Feche, abra de novo, espere 20 segundos na capa e comece.
3. Jogue o primeiro andar inteiro, até a Brunilda.
4. Faça uma luta com fogo: caldeirão ou melhorias da Caldeiraria.
5. Numa sala qualquer, pause e ligue **Tochas pintadas (teste)** em Opções. Jogue uns 20 segundos, pause, desligue e jogue mais 20 na mesma sala.
6. Se der, repita na TV, com e sem **Tela mais leve**.
7. Feche pelo menu e traga `switch/o-zelador/data/medicao.txt`.

Todas as aberturas ficam no mesmo arquivo, separadas por uma linha com a versão e a hora.

Cada linha resume 2 segundos: quadros por segundo, física, script e desenho em separado (média/pior), preparo do desenho, tempo da placa (ou "não informa") e quantos heróis, faíscas, fogos, tiros e luzes havia. As linhas recuadas são quadros lentos ou etapas pesadas, com o que aconteceu neles: ler arquivo, montar o mapa, abrir as portas, chegar herói, gravar. Tudo fica na memória e só vai para o cartão fora da luta.

Se ainda faltar, é esse arquivo que decide o próximo passo. Nada de otimizar no palpite. Não ligue o modo turbo do sistema: ele põe a placa de vídeo no mínimo.

### Começo do turno e luta, medido no PC (29/12/2026)
Modo Switch num computador sem placa de vídeo, com 12 a 16 heróis, 6 focos de fogo, faíscas e anéis. Serve para comparar, **não** diz a velocidade no console.

| Medida | Antes | Depois |
| --- | --- | --- |
| Começar o turno: montagem mais o quadro seguinte | 155 ms | 6 ms |
| Sortear as portas ao vencer a sala | 10 a 39 ms | cerca de 1 ms ou menos |
| Primeira chegada de cada tipo de herói | 6 a 24 ms | 0,1 a 0,4 ms |
| Montar uma sala de outro andar | 150 a 160 ms | 5 a 7 ms |
| Luta cheia: chamadas de desenho por andar | 314 a 370 | 66 a 99 |
| Seis focos de fogo | 110 a mais | 2 a mais |
| 300 faíscas | 600 a mais | nenhuma a mais |
| Script por quadro na luta cheia | 2,0 a 2,2 ms | 0,8 a 1,3 ms |

A dificuldade não mudou: 16 lutas com a mesma semente (4 armas em 4 andares, 1.500 passos cada) deram posição e vida idênticas, passo a passo, na versão antiga e na nova.

### Capa e quartinho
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
| Tochas | Chama desenhada 30 vezes por segundo, todas juntas | Uma chamada de desenho em vez de uma dúzia |
| Tochas pintadas (teste) | A luz das tochas no chão é pintada junto com ele | Só fica se o console provar que ajuda |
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
