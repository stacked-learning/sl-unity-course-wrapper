$ErrorActionPreference = 'Stop'

$templateDir = Join-Path $PSScriptRoot '..\build\templates'
$templateDir = [System.IO.Path]::GetFullPath($templateDir)
New-Item -ItemType Directory -Force -Path $templateDir | Out-Null

$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$source = Join-Path $PSScriptRoot '..\build\launcher\SLWrapperLauncher.cs'
$icon = Join-Path $PSScriptRoot '..\build\icon.ico'
$output = Join-Path $templateDir 'windows-launcher.exe'

& $compiler /nologo /target:winexe "/win32icon:$icon" "/out:$output" /reference:System.IO.Compression.dll /reference:System.IO.Compression.FileSystem.dll /reference:System.Windows.Forms.dll $source
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
