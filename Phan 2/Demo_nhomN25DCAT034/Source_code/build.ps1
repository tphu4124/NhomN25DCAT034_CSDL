param([string]$CompilerPath = '')
$ErrorActionPreference = 'Stop'
$sourceFile = Join-Path $PSScriptRoot 'EmployeeDemo.cpp'
$binaryDir = Join-Path $PSScriptRoot 'bin'
$binaryFile = Join-Path $binaryDir 'EmployeeDemo.exe'
try {
    New-Item -ItemType Directory -Path $binaryDir -Force | Out-Null
    if ($CompilerPath) {
        $compiler = Get-Command $CompilerPath -CommandType Application -ErrorAction Stop
    } else {
        $compiler = Get-Command 'g++.exe' -CommandType Application -ErrorAction SilentlyContinue
        if (-not $compiler) {
            $compiler = Get-Command 'cl.exe' -CommandType Application -ErrorAction SilentlyContinue
        }
    }
    if (-not $compiler) {
        throw 'Khong tim thay g++/cl. Mo terminal MinGW-w64 hoac x64 Native Tools Command Prompt.'
    }
    Push-Location $PSScriptRoot
    try {
        if ($compiler.Name -eq 'cl.exe') {
            & $compiler.Source /nologo /std:c++17 /EHsc /W4 /O2 /MT /utf-8 $sourceFile "/Fo$binaryDir\EmployeeDemo.obj" "/Fe$binaryFile" /link odbc32.lib
        } else {
            & $compiler.Source -std=c++17 -O2 -Wall -Wextra -Wpedantic -static $sourceFile -o $binaryFile -lodbc32
        }
        if ($LASTEXITCODE -ne 0) { throw "Bien dich that bai (ma $LASTEXITCODE)." }
    } finally { Pop-Location }
    Write-Host "Da tao: $binaryFile"
    Write-Host 'Chay BAT_DAU.cmd de mo menu, hoac bin\EmployeeDemo.exe --help.'
} catch {
    Write-Error $_
    exit 1
}
