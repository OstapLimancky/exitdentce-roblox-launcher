$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$project = Join-Path $root 'src\Exitdentce.App\Exitdentce.App.csproj'
$dist = Join-Path $root 'dist'

if (Test-Path $dist) {
    Remove-Item $dist -Recurse -Force
}

Write-Host 'Публикация exitdentce (single-file, win-x64)...' -ForegroundColor Cyan

dotnet publish $project `
    -c Release `
    -r win-x64 `
    --self-contained true `
    -p:PublishSingleFile=true `
    -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableCompressionInSingleFile=true `
    -p:DebugType=none `
    -o $dist

if ($LASTEXITCODE -ne 0) {
    throw "Сборка не удалась (код $LASTEXITCODE)."
}

$exe = Join-Path $dist 'exitdentce.exe'
if (-not (Test-Path $exe)) {
    throw "Не найден результат сборки: $exe"
}

$size = [math]::Round((Get-Item $exe).Length / 1MB, 1)
Write-Host "Готово: $exe ($size МБ)" -ForegroundColor Green
