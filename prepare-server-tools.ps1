param([string]$Srodowiska = 'D:\Users\Admin\Środowiska')
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$projectHash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($projectRoot))).Replace('-','').Substring(0,12).ToLowerInvariant()
$workRoot = Join-Path $Srodowiska "PaczkaHub\deployments\$projectHash"
$node = Join-Path $Srodowiska 'NodeJS\node.exe'
if (!(Test-Path -LiteralPath $node)) { & (Join-Path $projectRoot 'build-server.ps1') -Srodowiska $Srodowiska -WorkRoot $workRoot | Out-Host }
$nodeRoot = Split-Path $node
$toolRoot = Join-Path $Srodowiska 'NodeTools\Wrangler-4.141.0'
$wrangler = Join-Path $toolRoot 'node_modules\wrangler\bin\wrangler.js'
New-Item -ItemType Directory -Force -Path $workRoot,(Join-Path $workRoot 'tmp') | Out-Null
$env:TEMP = Join-Path $workRoot 'tmp'; $env:TMP = $env:TEMP
$env:npm_config_cache = Join-Path $Srodowiska 'npm-cache'
$env:XDG_CONFIG_HOME = Join-Path $Srodowiska 'ToolConfig'
$env:WRANGLER_SEND_METRICS = 'false'
$env:WRANGLER_LOG_PATH = Join-Path $workRoot 'wrangler-logs'
if (!(Test-Path -LiteralPath $wrangler)) {
    $savedPath = $env:PATH
    try {
        $env:PATH = "$nodeRoot;$savedPath"
        & $node (Join-Path $nodeRoot 'node_modules\npm\bin\npm-cli.js') install --prefix $toolRoot --save-exact --no-audit --no-fund 'wrangler@4.141.0' | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'Nie zainstalowano współdzielonego Wrangler' }
    } finally { $env:PATH = $savedPath }
}
[PSCustomObject]@{ Node=$node; Wrangler=$wrangler; WorkRoot=$workRoot }
