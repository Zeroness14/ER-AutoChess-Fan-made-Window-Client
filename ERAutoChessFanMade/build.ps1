$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$project = Join-Path $root 'ERAutoChessFanMade.csproj'
$output = Join-Path $root 'publish\win-x64'

# Download the actual website favicon and prepare the Windows ICO before compiling.
& (Join-Path $root 'fetch-site-icon.ps1') -OutputPath (Join-Path $root 'erautochess.ico')
if ($LASTEXITCODE -ne 0) { throw "Website icon preparation failed: $LASTEXITCODE" }
if (-not (Test-Path (Join-Path $root 'erautochess.ico'))) { throw 'The website favicon was not created.' }

if (Test-Path $output) { Remove-Item $output -Recurse -Force }
dotnet restore $project
if ($LASTEXITCODE -ne 0) { throw "dotnet restore failed: $LASTEXITCODE" }
dotnet publish $project -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -o $output
if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed: $LASTEXITCODE" }
$exe = Join-Path $output 'ER AutoChess Fan made.exe'
if (-not (Test-Path $exe)) { throw "Expected executable not found: $exe" }
Copy-Item -LiteralPath (Join-Path $root 'erautochess.ico') -Destination (Join-Path $output 'ERAutoChess-Icon.ico') -Force
Write-Host "Build completed: $exe" -ForegroundColor Green
