# Релизная сборка Web (Blazor WASM + KNI BlazorGL): dotnet publish -c Release.
# Результат - статический сайт build/out/web/wwwroot (можно хостить на
# любом статическом хостинге, включая GitHub Pages).
# Использование: powershell -File build/publish-web.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root "src\Lines.Web\Lines.Web.csproj"
$out = Join-Path $root "build\out\web"

# чистый выхлоп: иначе после смены SDK остаются файлы от прошлых
# публикаций (MSBuild не перезаписывает более новые по дате), и в
# wwwroot смешиваются рантаймы разных версий - была ошибка
# IJSUnmarshalledObjectReference из-за dotnet.js от SDK 10
if (Test-Path $out) { Remove-Item $out -Recurse -Force }

# global.json ищется от ТЕКУЩЕГО каталога: заходим в src/Lines.Web,
# где свой global.json пинит SDK 8 (KNI 4.2 работает только на
# wasm-рантайме .NET 8; на SDK 10 падает с ManagedError об
# IJSUnmarshalledObjectReference). Остальные проекты - SDK 10.
Push-Location (Join-Path $root "src\Lines.Web")
try {
    dotnet publish $project -c Release -o $out
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

$site = Join-Path $out "wwwroot"
"опубликовано: $site"
"локальная проверка: dotnet serve -d `"$site`" (или любой статический сервер)"
