# Change this path if you move Mesen or use another computer.
$mesenPath = 'C:\Users\juanj\Documents\CursosUniversidad\CIIC3082\NES\mesen\Mesen.exe'

$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectPath 'src'
$romPath = Join-Path $sourcePath 'cart.nes'

if (-not (Test-Path -LiteralPath $mesenPath -PathType Leaf)) {
    throw "Mesen was not found at '$mesenPath'. Update .vscode/run-mesen.ps1 with the path to Mesen.exe."
}

if (-not (Test-Path -LiteralPath $romPath -PathType Leaf)) {
    throw "ROM was not found at '$romPath'. Run src\build.bat first."
}

# Start-Process joins arguments into a command line; quote the ROM path for spaces.
Start-Process -FilePath $mesenPath -ArgumentList ('"{0}"' -f $romPath) -WorkingDirectory $sourcePath
Write-Host "Opened $romPath in Mesen."
