[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $PgBin,
    [string] $Server = '127.0.0.1',
    [int] $Port = 55416,
    [string] $Database = 'trbd16_shop',
    [string] $User = 'postgres',
    [string] $OutputRoot
)

$ErrorActionPreference = 'Stop'
if (-not $OutputRoot) { $OutputRoot = Join-Path $PSScriptRoot '..ackups' }
$pgDump = Join-Path $PgBin 'pg_dump.exe'
$pgRestore = Join-Path $PgBin 'pg_restore.exe'
$connection = @('-w', '-h', $Server, '-p', $Port, '-U', $User, '-d', $Database)

New-Item -ItemType Directory -Force $OutputRoot | Out-Null
$runId = [guid]::NewGuid().ToString('N').Substring(0, 8)
$name = "$(Get-Date -Format 'yyyyMMdd-HHmmss')-$runId"
$pending = (New-Item -ItemType Directory (Join-Path $OutputRoot "$name.partial")).FullName

function Write-Dump {
    & $pgDump @connection --no-owner @args
    if ($LASTEXITCODE -ne 0) { throw "pg_dump failed ($LASTEXITCODE)" }
}

Push-Location -LiteralPath $pending
try {
    Write-Dump --schema-only --file=schema.sql
    Write-Dump --format=custom --file=database.dump
    Write-Dump --table=public.product --file=product.sql
    Write-Dump --format=directory --file=directory
    & $pgRestore --list database.dump > database-toc.txt
    if ($LASTEXITCODE -ne 0) { throw "Cannot read the custom archive ($LASTEXITCODE)" }
    & $pgRestore --list directory > directory-toc.txt
    if ($LASTEXITCODE -ne 0) { throw "Cannot read the directory archive ($LASTEXITCODE)" }
}
finally {
    Pop-Location
}

Rename-Item -LiteralPath $pending -NewName $name
Join-Path (Get-Item -LiteralPath $OutputRoot).FullName $name
