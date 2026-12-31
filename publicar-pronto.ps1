# Chamado pelo publicar-pronto.bat. Publica os arquivos que ja estao em
# pronto/switch/publicar, sem gerar nem testar de novo. Sem acentos: o PowerShell
# do Windows le este arquivo em outra codificacao.
$ErrorActionPreference = "Continue"
$repo = "victorschmidt21/zelador"
$pasta = "$PWD/pronto/switch/publicar"

function Parar($motivo) {
    Write-Host ""
    Write-Host "Parei: $motivo" -ForegroundColor Yellow
    exit 1
}

$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) { $gh = $gh.Source } else { $gh = "$env:ProgramFiles\GitHub CLI\gh.exe" }
if (-not (Test-Path $gh)) { Parar "falta o programa do GitHub. No Prompt de Comando, rode:  winget install GitHub.cli  Depois:  gh auth login" }
& $gh auth status | Out-Null
if ($LASTEXITCODE -ne 0) { Parar "o programa do GitHub esta sem login. No Prompt de Comando, rode:  gh auth login" }

$pck = "$pasta/o-zelador.pck"
$json = "$pasta/versao.json"
$commit = "$pasta/commit.txt"
foreach ($f in $pck, $json, $commit) { if (-not (Test-Path $f)) { Parar "falta o arquivo $f" } }
$ficha = [IO.File]::ReadAllText($json, [Text.Encoding]::UTF8) | ConvertFrom-Json
$alvo = [IO.File]::ReadAllText($commit).Trim()
$versao = $ficha.versao
if ($versao -notmatch '^\d{1,4}\.\d{1,4}\.\d{1,4}$') { Parar "versao.json esta sem um numero de versao valido." }
$etiqueta = "v$versao"

# O arquivo tem que ser exatamente o que a ficha descreve, senao o console recusa.
if ((Get-Item $pck).Length -ne $ficha.tamanho) { Parar "o o-zelador.pck nao tem o tamanho que o versao.json diz." }
if ((Get-FileHash $pck -Algorithm SHA256).Hash.ToLower() -ne $ficha.sha256) { Parar "o o-zelador.pck nao e o que o versao.json descreve." }
if ($ficha.pck -ne "https://github.com/$repo/releases/download/$etiqueta/o-zelador.pck") { Parar "o endereco dentro do versao.json nao combina com a versao." }

$publicadas = & $gh release list --repo $repo --limit 100 --json tagName --jq '.[].tagName'
if ($LASTEXITCODE -ne 0) { Parar "nao deu para falar com o GitHub." }
if ($publicadas -contains $etiqueta) { Parar "a versao $versao ja foi publicada." }

try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
Write-Host ""
Write-Host "Versao:    $versao"
Write-Host ("Tamanho:   {0:N1} MB" -f ($ficha.tamanho / 1MB))
Write-Host "Novidades: $($ficha.novidades)"
Write-Host ""
Write-Host "Depois de publicar, qualquer pessoa pode baixar, e o seu console vai oferecer esta versao."
$resposta = Read-Host "Publicar? Digite SIM para confirmar"
if ($resposta -ne "SIM") { Parar "nada foi publicado." }

& $gh release create $etiqueta $pck $json --repo $repo --target $alvo --title "O Zelador $versao" --notes "$($ficha.novidades)"
if ($LASTEXITCODE -ne 0) { Parar "o GitHub recusou. Confira em https://github.com/$repo/releases antes de tentar de novo." }
Write-Host ""
Write-Host "Publicado. No Switch: Opcoes, Procurar atualizacao." -ForegroundColor Green
exit 0
