$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    dart tool/check_layers.dart
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
