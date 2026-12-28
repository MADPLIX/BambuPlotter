# Local Windows x64 build helper for BambuPlotter.
# Requires VS 2022/2026 Build Tools, CMake, and Strawberry Perl.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# Perl is required; do not put Strawberry's MinGW lib dir on PATH or CMake
# will pick libgmp.a / libmpfr.a instead of the MSVC import libraries.
$env:PATH = "C:\Strawberry\perl\bin;$env:PATH"
$env:PKG_CONFIG_EXECUTABLE = "C:\Strawberry\perl\bin\pkg-config.bat"
$env:CMAKE_BUILD_PARALLEL_LEVEL = if ($env:CMAKE_BUILD_PARALLEL_LEVEL) { $env:CMAKE_BUILD_PARALLEL_LEVEL } else { '2' }

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -property installationPath
$ver = & $vswhere -latest -products * -property catalog_productLineVersion
$gen = if ($ver -eq '2026' -or $ver -eq '18') { 'Visual Studio 18 2026' } else { 'Visual Studio 17 2022' }
Write-Host "Using $gen at $vs"

$deps = Join-Path $root 'deps\build\BambuStudio_dep'
New-Item -ItemType Directory -Force -Path (Join-Path $root 'deps\build') | Out-Null
Push-Location (Join-Path $root 'deps\build')
cmake ../ -G $gen -A x64 -DDESTDIR="$deps" -DCMAKE_BUILD_TYPE=Release -DDEP_DEBUG=OFF
if ($LASTEXITCODE -ne 0) { throw "deps cmake failed" }
cmake --build . --config Release -- /m:2
if ($LASTEXITCODE -ne 0) { throw "deps build failed" }
Pop-Location

New-Item -ItemType Directory -Force -Path (Join-Path $root 'build') | Out-Null
Push-Location (Join-Path $root 'build')
cmake .. -G $gen -A x64 `
  -DBBL_RELEASE_TO_PUBLIC=1 -DBBL_INTERNAL_TESTING=0 -DSLIC3R_BUILD_TESTS=ON `
  -DCMAKE_PREFIX_PATH="$deps\usr\local" `
  -DCMAKE_INSTALL_PREFIX="$(Join-Path $root 'install-dir')" `
  -DCMAKE_BUILD_TYPE=Release
if ($LASTEXITCODE -ne 0) { throw "app cmake failed" }
cmake --build . --config Release --target plotter_tests -- /m:2
if ($LASTEXITCODE -ne 0) { throw "plotter_tests build failed" }
cmake --build . --config Release --target install -- /m:2
if ($LASTEXITCODE -ne 0) { throw "app build/install failed" }
Pop-Location

$tests = Join-Path $root 'build\tests\libslic3r\Release\plotter_tests.exe'
$env:PATH = "$deps\usr\local\bin;$(Join-Path $root 'install-dir');$env:PATH"
& $tests
if ($LASTEXITCODE -ne 0) { throw "plotter_tests failed" }

powershell -File (Join-Path $root 'scripts\package_windows.ps1') `
  -InstallDir (Join-Path $root 'install-dir') `
  -OutZip (Join-Path $root 'BambuPlotter-windows-x64.zip')
