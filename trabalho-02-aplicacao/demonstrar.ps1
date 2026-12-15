$ErrorActionPreference = 'Stop'
$urlLeitores = 'http://127.0.0.1:8080/leitores'
$urlEmprestimos = 'http://127.0.0.1:8081/emprestimos'

function New-RegistroBiblioteca {
    param([string]$Url, [hashtable]$Dados)

    $resposta = Invoke-WebRequest -UseBasicParsing -Uri $Url -Method Post -TimeoutSec 15 `
        -ContentType 'application/json; charset=utf-8' -Body ($Dados | ConvertTo-Json)
    $registro = $resposta.Content | ConvertFrom-Json
    if ($resposta.StatusCode -ne 201 -or $registro.id -le 0) {
        throw "Falha ao cadastrar em $Url. Era esperado HTTP 201 com um ID gerado."
    }
    return $registro
}

$leitor = New-RegistroBiblioteca $urlLeitores @{
    nome = 'Ana Silva'
    email = 'ana.silva@example.org'
}
Write-Host "Leitora cadastrada com ID $($leitor.id) — HTTP 201"

$emprestimo = New-RegistroBiblioteca $urlEmprestimos @{
    leitorId = $leitor.id
    livroId = 42
    dataEmprestimo = Get-Date -Format 'yyyy-MM-dd'
}
Write-Host "Empréstimo cadastrado com ID $($emprestimo.id) — HTTP 201"

$consulta = Invoke-RestMethod -Uri "$urlLeitores/$($leitor.id)" -TimeoutSec 15
$lista = Invoke-RestMethod -Uri $urlEmprestimos -TimeoutSec 15
$registro = $lista | Where-Object { $_.id -eq $emprestimo.id }

if ($consulta.id -ne $leitor.id -or $consulta.email -ne $leitor.email -or
    $registro.leitorId -ne $leitor.id -or $registro.livroId -ne 42 -or
    $registro.dataEmprestimo -ne $emprestimo.dataEmprestimo) {
    throw 'Os dados consultados diferem dos cadastros realizados.'
}

Write-Host "Consulta confirmada. $($consulta.nome) retirou o livro $($registro.livroId) em $($registro.dataEmprestimo)."
