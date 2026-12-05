[CmdletBinding()]
param(
    [string]$Configuration = 'Release',
    [string]$Version = '1.4.2',
    [string]$OutputDir = (Join-Path $PSScriptRoot 'dist'),
    [switch]$SkipAppBuild
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$projectRoot = $PSScriptRoot
$payload = Join-Path $projectRoot 'installer\payload\Termpad.exe'

function Resolve-DotNet {
    $candidates = @()
    $command = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($command) { $candidates += $command.Source }
    $candidates += (Join-Path $env:USERPROFILE '.dotnet\dotnet.exe')

    foreach ($candidate in $candidates | Select-Object -Unique) {
        if (-not (Test-Path -LiteralPath $candidate)) { continue }
        $sdks = & $candidate --list-sdks 2>$null
        if ($LASTEXITCODE -eq 0 -and $sdks) { return $candidate }
    }

    throw 'Не найден .NET SDK 8. Установите: https://dotnet.microsoft.com/download'
}

if (-not $SkipAppBuild) {
    & (Join-Path $projectRoot 'build.ps1') -Configuration $Configuration -Version $Version
}

if (-not (Test-Path -LiteralPath $payload)) {
    throw "Не найден payload: $payload. Запустите без -SkipAppBuild."
}

$dotnet = Resolve-DotNet
$msiProject = Join-Path $PSScriptRoot 'installer-msi\TermpadMsi.wixproj'

Write-Host ''
Write-Host "==> Сборка MSI ($Version)" -ForegroundColor Cyan
& $dotnet build $msiProject -c $Configuration -p:Version=$Version --nologo
if ($LASTEXITCODE -ne 0) { throw "Сборка MSI завершилась с кодом $LASTEXITCODE" }

$msi = Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'installer-msi') -Filter 'TermpadSetup.msi' -Recurse -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($null -eq $msi) { throw 'MSI-файл не найден после сборки.' }

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$target = Join-Path $OutputDir 'TermpadSetup.msi'
Copy-Item -LiteralPath $msi.FullName -Destination $target -Force

$sizeMb = [math]::Round((Get-Item -LiteralPath $target).Length / 1MB, 1)
Write-Host ''
Write-Host "Готово: $target ($sizeMb МБ)" -ForegroundColor Green
