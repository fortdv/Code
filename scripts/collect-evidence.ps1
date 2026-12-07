[CmdletBinding()]
param([switch]$StartServices)
$ErrorActionPreference = 'Continue'
$projectRoot = Split-Path -Parent $PSScriptRoot
$runName = 'ejecucion-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
$outDir = Join-Path $projectRoot (Join-Path 'evidencias' $runName)
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Set-Location -LiteralPath $projectRoot
$summary = Join-Path $outDir 'resumen.txt'
"Evidencias del catálogo documental" | Set-Content -LiteralPath $summary -Encoding utf8
"Fecha local: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')" | Add-Content -LiteralPath $summary -Encoding utf8
"Proyecto: $projectRoot" | Add-Content -LiteralPath $summary -Encoding utf8
"Puerto configurado: 8081" | Add-Content -LiteralPath $summary -Encoding utf8
function Invoke-Capture([string]$Name, [string]$File, [string[]]$Arguments) {
    $path = Join-Path $outDir ($Name + '.txt')
    "Comando: $File $($Arguments -join ' ')" | Set-Content -LiteralPath $path -Encoding utf8
    try {
        & $File @Arguments 2>&1 | Out-String | Add-Content -LiteralPath $path -Encoding utf8
        $code = $LASTEXITCODE
    } catch {
        $_ | Out-String | Add-Content -LiteralPath $path -Encoding utf8
        $code = 1
    }
    "Código de salida: $code" | Add-Content -LiteralPath $path -Encoding utf8
    "$Name : código $code" | Add-Content -LiteralPath $summary -Encoding utf8
    return $code
}
Invoke-Capture 'docker-info' 'docker' @('info','--format','{{.ServerVersion}} {{.Name}} {{.OSType}}') | Out-Null
Invoke-Capture 'compose-config' 'docker' @('compose','--env-file','.env.example','-f','compose.yaml','config','-q') | Out-Null
Invoke-Capture 'pruebas-unitarias' 'python' @('-m','unittest','discover','-s','api','-p','test_*.py','-v') | Out-Null
Invoke-Capture 'sintaxis-python' 'python' @('-m','py_compile','api/app.py','api/test_app.py') | Out-Null
Invoke-Capture 'sintaxis-javascript' 'node' @('--check','frontend/app.js') | Out-Null
if ($StartServices) {
    Invoke-Capture 'compose-up-build' 'docker' @('compose','--env-file','.env.example','-f','compose.yaml','up','-d','--build') | Out-Null
}
Invoke-Capture 'compose-ps' 'docker' @('compose','--env-file','.env.example','-f','compose.yaml','ps','--all') | Out-Null
Invoke-Capture 'compose-logs' 'docker' @('compose','--env-file','.env.example','-f','compose.yaml','logs','--no-color','--tail','200') | Out-Null
foreach ($endpoint in @('health','documentos','filtro-formularios')) {
    $uri = switch ($endpoint) {
        'health' { 'http://127.0.0.1:8081/health' }
        'documentos' { 'http://127.0.0.1:8081/api/documentos' }
        'filtro-formularios' { 'http://127.0.0.1:8081/api/documentos?categoria=Formularios' }
    }
    try {
        $response = Invoke-RestMethod -Uri $uri -TimeoutSec 5
        $response | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $outDir ($endpoint + '.json')) -Encoding utf8
        "$endpoint : HTTP 200 ($uri)" | Add-Content -LiteralPath $summary -Encoding utf8
    } catch {
        $_ | Out-String | Set-Content -LiteralPath (Join-Path $outDir ($endpoint + '-error.txt')) -Encoding utf8
        "$endpoint : ERROR ($uri)" | Add-Content -LiteralPath $summary -Encoding utf8
    }
}
"Evidencias guardadas en: $outDir" | Add-Content -LiteralPath $summary -Encoding utf8
Write-Host "Evidencias guardadas en $outDir"