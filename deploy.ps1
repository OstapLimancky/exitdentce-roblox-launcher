$ErrorActionPreference = 'Stop'

# Публикация сайта exitdentce на Cloudflare Pages.
# Требуется: npx сумеет скачать wrangler, а wrangler login выполнен один раз.

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$site = Join-Path $root 'site'
$project = 'exitdentce'

if (-not (Test-Path (Join-Path $site 'downloads\exitdentce.exe'))) {
    throw "Не найден site\downloads\exitdentce.exe — сначала выполните build.ps1 и скопируйте exe."
}

Write-Host 'Сборка отпечатка файлов...' -ForegroundColor Cyan
$exe = Get-Item (Join-Path $site 'downloads\exitdentce.exe')
$hash = (Get-FileHash $exe.FullName -Algorithm SHA256).Hash.ToLower()
Write-Host ("exitdentce.exe: {0:N1} МБ, SHA-256 {1}" -f ($exe.Length / 1MB), $hash) -ForegroundColor DarkGray

Write-Host "Публикация в Cloudflare Pages ($project)..." -ForegroundColor Cyan
npx -y wrangler pages deploy $site --project-name $project --commit-dirty=true

Write-Host 'Готово: https://exitdentce.pages.dev' -ForegroundColor Green
