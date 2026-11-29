[CmdletBinding()]
param(
    [ValidateSet('Comprobar','Iniciar','Entorno')][string]$Accion = 'Iniciar',
    [string]$Repositorio
)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Repositorio)) { $Repositorio = Split-Path -Path $MyInvocation.MyCommand.Path -Parent }
$pythonLocal = Join-Path $Repositorio '.venv\Scripts\python.exe'
$selectorLocal = Join-Path $Repositorio 'backend\docs\postman\cobertura_27rf\multirrequisito\selector_local.py'
$entornoLocal = Join-Path $env:LOCALAPPDATA 'NuclearStandLocal\Nuclear-MULTI.postman_environment.json'
if ($Accion -eq 'Entorno') {
    if (!(Test-Path -LiteralPath $entornoLocal)) { throw 'Inicie primero el selector para generar el entorno.' }
    $datosLocal = Get-Content -LiteralPath $entornoLocal -Raw | ConvertFrom-Json
    Write-Host ('Archivo: ' + $entornoLocal)
    Write-Host ('Seleccionar: ' + $datosLocal.name)
    Write-Host ('Variables presentes (valores ocultos): ' + (($datosLocal.values | ForEach-Object {$_.key}) -join ', '))
    return
}
if (!(Test-Path -LiteralPath $pythonLocal) -or !(Test-Path -LiteralPath $selectorLocal)) {
    throw 'Falta .venv o selector_local.py. Revise -Repositorio y la guia de instalacion.'
}
Push-Location -LiteralPath $Repositorio
try {
    & $pythonLocal -c 'import sys; assert sys.version_info >= (3,12); print(sys.version.split()[0])'
    if ($LASTEXITCODE -ne 0) { throw 'Se necesita Python 3.12 o superior.' }
    & $pythonLocal -m pip check
    if ($LASTEXITCODE -ne 0) { throw 'Dependencias incompatibles; revise pip check.' }
    @'
import sys
sys.path.insert(0, 'backend/docs/postman/entrega_20261109')
import desktop
desktop.comprobar_dependencias()
print('Dependencias y PostgreSQL 17: OK')
'@ | & $pythonLocal -B -
    if ($LASTEXITCODE -ne 0) { throw 'Revise Docker Desktop, su motor, postgres:17 y las dependencias del backend.' }
    $clienteLocal = [Net.Sockets.TcpClient]::new()
    try { $clienteLocal.Connect('127.0.0.1',18647); $ocupadoLocal = $true }
    catch { $ocupadoLocal = $false }
    finally { $clienteLocal.Dispose() }
    Write-Host ('Puerto 18647 ocupado: ' + $ocupadoLocal)
    Write-Host ('Entorno de Postman: ' + $entornoLocal)
    if ($Accion -eq 'Comprobar') { return }
    if ($ocupadoLocal) {
        Write-Host 'Ya hay un servicio en el puerto del selector. No se iniciara otra instancia. Use la consola existente.'
        return
    }
    Write-Host 'Mantenga esta consola abierta. Ctrl+C detiene el selector y ejecuta su limpieza de recursos propios.'
    & $pythonLocal -B $selectorLocal
    if ($LASTEXITCODE -ne 0) { Write-Warning 'El selector termino. Si no pulso Ctrl+C, revise el error anterior.' }
} finally { Pop-Location }
