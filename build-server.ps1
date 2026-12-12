param([string]$Srodowiska = 'D:\Users\Admin\Środowiska', [string]$WorkRoot = '')
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
if (!$WorkRoot) { $WorkRoot = Join-Path $Srodowiska 'PaczkaHub\server-work' }
$nodeRoot = Join-Path $Srodowiska 'NodeJS'
$node = Join-Path $nodeRoot 'node.exe'
if (!(Test-Path -LiteralPath $node)) {
    $downloads = Join-Path $Srodowiska 'Pobrane_instalatory\NodeJS'
    New-Item -ItemType Directory -Force -Path $downloads | Out-Null
    $version = '22.23.2'
    $name = "node-v$version-win-x64.zip"
    $archive = Join-Path $downloads $name
    Invoke-WebRequest "https://nodejs.org/dist/v$version/$name" -OutFile $archive -UseBasicParsing
    $sums = (Invoke-WebRequest "https://nodejs.org/dist/v$version/SHASUMS256.txt" -UseBasicParsing).Content
    $expected = [regex]::Match($sums, '(?m)^([a-f0-9]{64})\s+' + [regex]::Escape($name) + '\r?$').Groups[1].Value
    if (!$expected -or (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected) { throw 'Niepoprawna suma Node.js' }
    Expand-Archive -LiteralPath $archive -DestinationPath $downloads -Force
    New-Item -ItemType Directory -Force -Path $nodeRoot | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $downloads "node-v$version-win-x64") | Copy-Item -Destination $nodeRoot -Recurse -Force
}
$nodeMajor = [int]((& $node --version).Trim().TrimStart('v').Split('.')[0])
if ($nodeMajor -lt 22) { throw 'Testy serwera wymagają Node.js 22 lub nowszego. Użyj zgodnej współdzielonej instalacji.' }
$stage = Join-Path $WorkRoot 'server'
$tempRoot = Join-Path $WorkRoot 'tmp'
$stageFull = [IO.Path]::GetFullPath($stage).TrimEnd('\')
$projectFull = [IO.Path]::GetFullPath($projectRoot).TrimEnd('\') + '\'
if (($stageFull + '\').StartsWith($projectFull,[StringComparison]::OrdinalIgnoreCase)) { throw 'Kopia budowania serwera musi znajdować się poza projektem' }
New-Item -ItemType Directory -Force -Path $stage,$tempRoot | Out-Null
$env:TEMP=$tempRoot; $env:TMP=$tempRoot
$env:npm_config_cache=Join-Path $Srodowiska 'npm-cache'
$savedPath=$env:PATH
$env:PATH="$nodeRoot;$savedPath"
# Copy only source/configuration. Secrets and dependency directories never enter the project.
$serverRoot = Join-Path $projectRoot 'server'
# Only these disposable directories inside the verified build copy are refreshed.
foreach($directory in @('src','test','tools','dist')) {
    $disposable = [IO.Path]::GetFullPath((Join-Path $stageFull $directory))
    if(!$disposable.StartsWith($stageFull+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Niepoprawny katalog roboczy' }
    if(Test-Path -LiteralPath $disposable) { Remove-Item -LiteralPath $disposable -Recurse -Force }
}
$relativeFiles = @('package.json','package-lock.json','tsconfig.json','schema.sql','wrangler.jsonc')
foreach($dir in @('src','test','tools')) {
    $relativeFiles += Get-ChildItem -LiteralPath (Join-Path $serverRoot $dir) -File -Recurse | ForEach-Object { $_.FullName.Substring($serverRoot.Length+1) }
}
foreach($relative in $relativeFiles) {
    $source=Join-Path $serverRoot $relative
    if(!(Test-Path -LiteralPath $source)){continue}
    $target=Join-Path $stage $relative
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath $source -Destination $target -Force
}
Push-Location -LiteralPath $stage
try {
    $typescriptVersion = (Get-Content -Raw -LiteralPath (Join-Path $stage 'package.json') | ConvertFrom-Json).devDependencies.typescript
    if ($typescriptVersion -notmatch '^\d+\.\d+\.\d+$') { throw 'Wymagana dokładna wersja TypeScript' }
    $toolsRoot = Join-Path $Srodowiska "NodeTools\TypeScript-$typescriptVersion"
    $tsc = Join-Path $toolsRoot 'node_modules\typescript\bin\tsc'
    if (!(Test-Path -LiteralPath $tsc)) {
        New-Item -ItemType Directory -Force -Path $toolsRoot | Out-Null
        & $node (Join-Path $nodeRoot 'node_modules\npm\bin\npm-cli.js') install --prefix $toolsRoot --no-save --package-lock=false --ignore-scripts --no-audit --no-fund "typescript@$typescriptVersion"
        if($LASTEXITCODE -ne 0){throw 'Nie zainstalowano współdzielonego TypeScript'}
    }
    & $node $tsc
    if($LASTEXITCODE -ne 0){throw 'Błąd kompilacji TypeScript'}
    $testFiles = @(Get-ChildItem -LiteralPath (Join-Path $stage 'test') -Filter '*.test.mjs' | Select-Object -ExpandProperty FullName)
    & $node --test @testFiles | Tee-Object -FilePath (Join-Path $WorkRoot 'server-tests.txt')
    if($LASTEXITCODE -ne 0){throw 'Testy serwera nie przeszły'}
    Write-Host "Serwer i próbnik: $stage"
} finally { Pop-Location; $env:PATH=$savedPath }
