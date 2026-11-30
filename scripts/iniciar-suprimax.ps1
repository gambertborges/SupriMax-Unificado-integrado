$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot

function PortaEmUso([int]$porta) {
    return $null -ne (Get-NetTCPConnection -State Listen -LocalPort $porta -ErrorAction SilentlyContinue)
}

if (-not (PortaEmUso 3001)) {
    Start-Process npm.cmd -ArgumentList 'start' -WorkingDirectory (Join-Path $raiz 'backend')
}

if (-not (PortaEmUso 5173)) {
    Start-Process npm.cmd -ArgumentList 'run','dev','--','--host','127.0.0.1' -WorkingDirectory (Join-Path $raiz 'frontend')
}

$final = 30
while ($final -gt 0) {
    if ((PortaEmUso 3001) -and ((PortaEmUso 5173) -or (PortaEmUso 5174))) { break }
    Start-Sleep -Milliseconds 500
    $final--
}

$porta = if (PortaEmUso 5173) { 5173 } elseif (PortaEmUso 5174) { 5174 } else { 5173 }
Start-Process "http://127.0.0.1:$porta/SupriMax-Unificado-integrado/#/login"
