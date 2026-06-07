# Script de analise estatica (Windows)
# Uso: .\tool\analyze.ps1

Set-Location $PSScriptRoot\..

if (-not (Test-Path ".dart_tool\package_config.json")) {
    Write-Host "Executando flutter pub get..."
    flutter pub get
}

Write-Host "Analisando lib/..."
dart --packages=.dart_tool/package_config.json analyze lib
exit $LASTEXITCODE
