$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

Push-Location -LiteralPath $PSScriptRoot
try {
    $servidor = docker compose ps --status running -q servidor
    if ($LASTEXITCODE -ne 0 -or -not $servidor) {
        throw 'O servidor precisa estar em execução. Rode docker compose up --build --wait.'
    }

    $ip = docker inspect --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $servidor
    if ($LASTEXITCODE -ne 0 -or -not $ip) {
        throw 'Falha ao descobrir o IP interno do servidor.'
    }

    $alvo = "http://$ip/"
    $opcoes = @('--noproxy', '*', '--silent', '--fail', '--connect-timeout', '2',
                '--max-time', '4', '--output', '/dev/null', '--write-out', '%{http_code}', $alvo)

    Write-Host "Ambos os clientes consultam $alvo"
    $statusA = docker compose exec -T cliente-a curl @opcoes
    if ($LASTEXITCODE -ne 0 -or $statusA -ne '200') {
        throw "O cliente da rede A deveria receber HTTP 200. Resultado HTTP $statusA."
    }
    Write-Host 'Rede A -> servidor. HTTP 200.'

    $statusB = docker compose exec -T cliente-b curl @opcoes
    $codigoB = $LASTEXITCODE
    if ($codigoB -notin @(7, 28) -or $statusB -ne '000') {
        throw "Resultado inesperado na rede B. HTTP $statusB e saída $codigoB."
    }
    Write-Host "Rede B -> servidor. Conexão bloqueada (curl $codigoB)."
}
finally {
    Pop-Location
}
