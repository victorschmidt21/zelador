# Chamado pelo publicar-versao.bat. Sem acentos: o PowerShell do Windows le este arquivo em outra codificacao.
# Funciona no PowerShell 5, que ja vem no Windows.
$ErrorActionPreference = "Continue"
$repo = "victorschmidt21/zelador"
$pasta = "pronto/switch/o-zelador"

function Parar($motivo) {
    Write-Host ""
    Write-Host "Parei: $motivo" -ForegroundColor Yellow
    exit 1
}

function Tem($comando) { return [bool](Get-Command $comando -ErrorAction SilentlyContinue) }

# --- o que precisa estar pronto

if (-not (Tem "git")) { Parar "falta o Git. Baixe em https://git-scm.com/download/win, instale e abra este arquivo de novo." }
if (-not (Tem "gh")) { Parar "falta o programa do GitHub. No Prompt de Comando, rode:  winget install GitHub.cli  Depois rode:  gh auth login" }
gh auth status | Out-Null
if ($LASTEXITCODE -ne 0) { Parar "o programa do GitHub esta sem login. No Prompt de Comando, rode:  gh auth login" }
if (-not (Test-Path ".git")) { Parar "esta pasta nao esta ligada ao GitHub. Baixe o projeto com:  git clone https://github.com/$repo.git  e publique de la." }

# --- 1. a mesma versao nos dois lugares

$projeto = [regex]::Match([IO.File]::ReadAllText("$PWD/project.godot"), '(?m)^config/version="([^"]+)"').Groups[1].Value
$preset = [regex]::Match([IO.File]::ReadAllText("$PWD/export_presets.cfg"), '(?m)^application/version="([^"]+)"').Groups[1].Value
if ($projeto -notmatch '^\d{1,4}\.\d{1,4}\.\d{1,4}$') { Parar "a versao de project.godot precisa ser como 0.8.1. Esta: $projeto" }
if ($projeto -ne $preset) { Parar "project.godot diz $projeto e export_presets.cfg diz $preset. Deixe os dois iguais." }
$etiqueta = "v$projeto"

$linhas = [IO.File]::ReadAllLines("$PWD/novidades.txt", [Text.Encoding]::UTF8)
if ($linhas.Count -lt 2 -or $linhas[0].Trim() -ne $projeto) { Parar "a primeira linha de novidades.txt precisa ser $projeto, e o texto vem embaixo." }
$novidades = (($linhas | Select-Object -Skip 1) -join " ").Trim()
if ($novidades.Length -eq 0 -or $novidades.Length -gt 280) { Parar "o texto de novidades.txt precisa ter de 1 a 280 letras. Tem $($novidades.Length)." }

if ($novidades.Contains('"')) { Parar "tire as aspas duplas de novidades.txt: elas atrapalham o envio." }

# --- 2. nada sem commit, tudo enviado, etiqueta nova

function Sujo { return ((git status --porcelain) -join "`n") }
$mudou = Sujo
if ($mudou) { Parar "ha mudanca sem commit:`n$mudou" }
git fetch --quiet --tags origin
if ($LASTEXITCODE -ne 0) { Parar "nao deu para falar com o GitHub." }
$commit = (git rev-parse HEAD)
if ($commit -ne (git rev-parse origin/main)) { Parar "este projeto nao esta igual ao do GitHub. Rode git pull ou git push antes." }
if (git ls-remote --tags origin "refs/tags/$etiqueta") { Parar "a versao $projeto ja foi publicada. Aumente o numero." }

# --- 3. testes nos dois modos

Write-Host "Preparando o projeto..."
& $env:CONSOLE --headless --path . --import *> $null
Write-Host "Testando o modo PC (uns 3 minutos)..."
Remove-Item Env:ZELADOR_SWITCH -ErrorAction SilentlyContinue
& $env:CONSOLE --headless --fixed-fps 120 --path . res://testes/testes.tscn | Out-Host
if ($LASTEXITCODE -ne 0) { Parar "algum teste falhou no modo PC." }
Write-Host "Testando o modo Switch..."
$env:ZELADOR_SWITCH = "1"
& $env:CONSOLE --headless --fixed-fps 60 --path . res://testes/testes.tscn | Out-Host
$saida = $LASTEXITCODE
Remove-Item Env:ZELADOR_SWITCH
if ($saida -ne 0) { Parar "algum teste falhou no modo Switch." }

# --- 4. gerar o jogo e a ficha

if ($env:GERAR) { & $env:GERAR } else { cmd /c "gerar-switch.bat quieto" }
if ($LASTEXITCODE -ne 0) { Parar "o jogo do Switch nao saiu." }
$mudou = Sujo
if ($mudou) { Parar "gerar o jogo mudou arquivos do projeto. Confira e faca commit:`n$mudou" }
$pck = Get-Item "$pasta/o-zelador.pck"
$sha = (Get-FileHash $pck.FullName -Algorithm SHA256).Hash.ToLower()
$motor = [IO.File]::ReadAllText((Get-Item "$pasta/motor.txt").FullName).Trim()
if ($motor -notmatch '^[0-9a-f]{64}$') { Parar "motor.txt nao saiu direito." }
$ficha = [ordered]@{
    versao = $projeto
    motor = $motor
    tamanho = $pck.Length
    sha256 = $sha
    pck = "https://github.com/$repo/releases/download/$etiqueta/o-zelador.pck"
    novidades = $novidades
}
$json = "$PWD/pronto/switch/versao.json"
# Sem BOM: o jogo nao leria.
[IO.File]::WriteAllText($json, ($ficha | ConvertTo-Json), (New-Object Text.UTF8Encoding $false))

# --- 5. confirmar

Write-Host ""
Write-Host "Versao:    $projeto"
Write-Host ("Tamanho:   {0:N1} MB" -f ($pck.Length / 1MB))
Write-Host "Novidades: $novidades"
Write-Host ""
Write-Host "Depois de publicar, qualquer pessoa pode baixar, e o seu console vai oferecer esta versao."
$resposta = Read-Host "Publicar? Digite SIM para confirmar"
if ($resposta -cne "SIM") { Parar "nada foi publicado." }

# --- 6. publicar. O gh envia os dois arquivos antes de deixar a versao visivel.

gh release create $etiqueta $pck.FullName $json --repo $repo --target $commit --title "O Zelador $projeto" --notes $novidades
if ($LASTEXITCODE -ne 0) { Parar "o GitHub recusou. Confira em https://github.com/$repo/releases antes de tentar de novo." }
Write-Host "Publicado. No Switch: Opcoes, Procurar atualizacao."
exit 0
