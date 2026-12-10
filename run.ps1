# быстрый запуск проекта
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
$pythonPath = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'
$ready = $false
if (Test-Path -LiteralPath $pythonPath) {
    try {
        & $pythonPath -c "import sys, django, pymongo, reportlab; assert (3, 12) <= sys.version_info[:2] <= (3, 14); assert django.get_version() == '5.2.19'; assert pymongo.version == '4.20.2'; assert reportlab.Version == '4.5.1'" 2>$null
        $ready = ($LASTEXITCODE -eq 0)
    } catch { $ready = $false }
}
if (-not $ready) {
    & (Join-Path $PSScriptRoot 'setup.ps1')
}
& $pythonPath manage.py start
if ($LASTEXITCODE -ne 0) { throw 'Приложение завершилось с ошибкой.' }
