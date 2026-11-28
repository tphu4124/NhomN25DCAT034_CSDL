param([string[]]$DemoArgs = @('menu'))
$ErrorActionPreference = 'Stop'
$binaryFile = Join-Path $PSScriptRoot 'bin/EmployeeDemo.exe'
$savedEnvironment = @{}
foreach ($name in @('DB_SERVER','DB_DATABASE','DB_DRIVER','DB_TRUST_CERT')) {
    $savedEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}
$status = 1
try {
    if (-not (Test-Path -LiteralPath $binaryFile)) { throw 'Chua co EmployeeDemo.exe moi. Hay chay build.ps1 de bien dich C++.' }
    if ($DemoArgs.Count -eq 1 -and $DemoArgs[0] -in @('--help','-h')) {
        & $binaryFile @DemoArgs
        exit $LASTEXITCODE
    }
    Write-Host 'NHOM N25DCAT034 - C++ / ODBC / SQL SERVER 2022 - WINDOWS AUTHENTICATION'
    $serverDefault = if ($env:DB_SERVER) { $env:DB_SERVER } else { '.' }
    $serverInput = Read-Host "Server name giong SSMS [$serverDefault]"
    $env:DB_SERVER = if ($serverInput) { $serverInput } else { $serverDefault }
    $env:DB_DATABASE = 'sql_programming_demo_nhomN25DCAT034'
    if (-not $env:DB_DRIVER) { $env:DB_DRIVER = 'ODBC Driver 18 for SQL Server' }
    if (-not $env:DB_TRUST_CERT) {
        $env:DB_TRUST_CERT = if ($env:DB_SERVER -in @('.','localhost','(local)')) { 'yes' } else { 'no' }
    }
    Write-Host "Database: $env:DB_DATABASE"
    Write-Host "Driver: $env:DB_DRIVER"
    & $binaryFile @DemoArgs
    $status = $LASTEXITCODE
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    foreach ($name in $savedEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $savedEnvironment[$name], 'Process')
    }
}
exit $status
