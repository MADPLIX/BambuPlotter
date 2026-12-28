# Pack a portable BambuPlotter Windows zip from a CMake install tree.
# Usage:
#   powershell -File scripts/package_windows.ps1 -InstallDir install-dir -OutZip BambuPlotter-windows-x64.zip
param(
    [Parameter(Mandatory = $true)][string]$InstallDir,
    [Parameter(Mandatory = $true)][string]$OutZip
)

$ErrorActionPreference = 'Stop'
$InstallDir = (Resolve-Path $InstallDir).Path
if (-not (Test-Path (Join-Path $InstallDir 'bambu-studio.exe'))) {
    throw "bambu-studio.exe not found in $InstallDir"
}

$stage = Join-Path $env:TEMP ("BambuPlotter-win-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    Copy-Item -Path (Join-Path $InstallDir '*') -Destination $stage -Recurse -Force
    $srcExe = Join-Path $stage 'bambu-studio.exe'
    $dstExe = Join-Path $stage 'BambuPlotter.exe'
    Copy-Item $srcExe $dstExe -Force
    # Boost.Locale on this Windows toolchain links libiconv. Copy it when the
    # build machine provides the DLL so the portable zip can start.
    foreach ($iconv in @('libiconv-2__.dll', 'libiconv-2.dll')) {
        $dest = Join-Path $stage $iconv
        if (Test-Path $dest) { continue }
        foreach ($root in @($InstallDir, 'C:\Strawberry\c\bin')) {
            $from = Join-Path $root $iconv
            if (Test-Path $from) {
                Copy-Item $from $dest -Force
                break
            }
        }
    }

    $readme = @"
BambuPlotter portable Windows x64 build

Start BambuPlotter.exe (or bambu-studio.exe). Settings live in
%APPDATA%\BambuPlotter and never touch an official Bambu Studio install.

Safety: never home the printer with the pen mounted.
"@
    Set-Content -Path (Join-Path $stage 'README-Windows.txt') -Value $readme -Encoding UTF8

    if (Test-Path $OutZip) { Remove-Item $OutZip -Force }
    $seven = 'C:\Program Files\7-Zip\7z.exe'
    if (Test-Path $seven) {
        & $seven a -tzip $OutZip (Join-Path $stage '*') | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "7z failed with $LASTEXITCODE" }
    } else {
        Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $OutZip
    }
    Write-Host "Wrote $OutZip"
}
finally {
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
}
