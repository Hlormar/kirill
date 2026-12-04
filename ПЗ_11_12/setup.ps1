# установка и подготовка проекта
param([string]$PostgresBin = '')

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
$projectPython = Join-Path $PSScriptRoot '.venv/Scripts/python.exe'

function Test-ProjectPython([string]$Executable, [string[]]$Prefix = @()) {
    if (-not $Executable) { return $false }
    try {
        & $Executable @Prefix -c 'import sys; raise SystemExit(0 if (3, 12) <= sys.version_info[:2] <= (3, 14) else 1)' 2>$null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

if (-not (Test-ProjectPython $projectPython)) {
    $basePython = $null
    $baseArguments = @()
    $launcher = Get-Command py -ErrorAction SilentlyContinue
    if ($launcher) {
        foreach ($version in @('-3.14', '-3.13', '-3.12')) {
            if (Test-ProjectPython $launcher.Source @($version)) {
                $basePython = $launcher.Source
                $baseArguments = @($version)
                break
            }
        }
    }
    if (-not $basePython) {
        $candidate = Get-Command python -ErrorAction SilentlyContinue
        if ($candidate -and (Test-ProjectPython $candidate.Source)) { $basePython = $candidate.Source }
    }
    if (-not $basePython) { throw 'Install Python 3.12, 3.13 or 3.14 and run setup.ps1 again.' }
    $environmentPath = Join-Path $PSScriptRoot '.venv'
    if (Test-Path -LiteralPath $environmentPath) {
        $resolvedEnvironment = (Resolve-Path -LiteralPath $environmentPath).Path
        if ([IO.Path]::GetDirectoryName($resolvedEnvironment) -ne $PSScriptRoot.TrimEnd('\')) {
            throw 'The virtual environment must be inside the project directory.'
        }
        Rename-Item -LiteralPath $resolvedEnvironment -NewName ('.venv.backup-' + [guid]::NewGuid().ToString('N'))
    }
    Write-Host '[1/2] Creating Python environment...'
    & $basePython @baseArguments -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw 'Could not create the Python environment.' }
}

Write-Host '[1/2] Installing project dependencies...'
& $projectPython -m pip install --disable-pip-version-check -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed. Check the internet connection and retry.' }

Write-Host '[2/2] Preparing local PostgreSQL and Django...'
$setupArguments = @('setup_project.py')
if ($PostgresBin) { $setupArguments += @('--postgres-bin', $PostgresBin) }
& $projectPython @setupArguments
if ($LASTEXITCODE -ne 0) { throw 'Project setup failed. See the message above; existing data was not reset.' }

Write-Host ''
Write-Host 'Setup complete. Start the application with:'
Write-Host '.\.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000'
Write-Host 'Open http://127.0.0.1:8000/'
