# Create a separate, smaller copy for introductory C lessons.
# Run in Windows PowerShell 5.1 or later.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Source,
    [switch]$KeepGdb
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$sourceDir = Get-Item -LiteralPath $Source
if (-not $sourceDir.PSIsContainer) { throw 'Source must be a directory.' }
$sourcePath = $sourceDir.FullName
if (-not (Test-Path -LiteralPath (Join-Path $sourcePath 'bin\gcc.exe') -PathType Leaf)) {
    throw 'Cannot find bin\gcc.exe. Specify the extracted w64devkit directory.'
}
$destination = Join-Path $sourceDir.Parent.FullName 'w64devkit-lite'
if (Test-Path -LiteralPath $destination) {
    throw "Destination already exists: $destination. Move it aside before running again."
}

function Get-Bytes([string]$Directory) {
    [long]((Get-ChildItem -LiteralPath $Directory -Recurse -Force -File |
        Measure-Object -Property Length -Sum).Sum)
}

$before = Get-Bytes $sourcePath
Copy-Item -LiteralPath $sourcePath -Destination $destination -Recurse -Force

# Remove only named, optional executables. Never remove whole compiler
# directories, headers, libraries, or license/notice files.
$optional = @(
    'vim.exe', 'gvim.exe', 'vimdiff.exe',
    'ctags.exe', 'quicktags.exe',
    'cmake.exe', 'ctest.exe', 'cpack.exe', 'ninja.exe',
    'makensis.exe', 'aas-sign.exe'
)
if (-not $KeepGdb) { $optional += @('gdb.exe', 'gdbserver.exe') }

$removed = @()
foreach ($name in $optional) {
    $relative = "bin\$name"
    $target = Join-Path $destination $relative
    if (Test-Path -LiteralPath $target -PathType Leaf) {
        Remove-Item -LiteralPath $target -Force
        $removed += $relative
        Write-Host "Removed: $relative"
    }
}

# Basic smoke test: compile and run a C17 program using the copied GCC.
# Use a temporary directory so no test executable is included.
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("w64devkit-test-" + [guid]::NewGuid())
$oldPath = $env:Path
try {
    New-Item -ItemType Directory -Path $tempDir | Out-Null
    $src = Join-Path $tempDir 'test.c'
    $exe = Join-Path $tempDir 'test.exe'
    @'
#include <stdio.h>
int main(void) {
    puts("GCC OK");
    return 0;
}
'@ | Set-Content -LiteralPath $src -Encoding ASCII
    $bin = Join-Path $destination 'bin'
    $env:Path = "$bin;$oldPath"
    $gcc = Join-Path $bin 'gcc.exe'
    & $gcc -std=c17 -Wall -Wextra -g $src -o $exe
    if ($LASTEXITCODE -ne 0) { throw 'GCC compile test failed.' }
    & $exe
    if ($LASTEXITCODE -ne 0) { throw 'Compiled executable failed.' }
}
finally {
    $env:Path = $oldPath
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}
$after = Get-Bytes $destination
@(
    'Custom classroom copy; not an official w64devkit edition.'
    'Removed optional executables:'
    $removed
) | Set-Content -LiteralPath (Join-Path $destination 'CLASSROOM-CHANGES.txt') -Encoding UTF8

Write-Host ('Original: {0:N2} MiB' -f ($before / 1MB))
Write-Host ('Compact:  {0:N2} MiB' -f ($after / 1MB))
Write-Host "Ready: $destination"
