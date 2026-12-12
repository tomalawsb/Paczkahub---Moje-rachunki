param(
    [ValidateSet('Status','Login','Deploy')][string]$Tryb = 'Status',
    [string]$Srodowiska = 'D:\Users\Admin\Środowiska',
    [string]$AccountId = ''
)
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
# Newly deployed secrets can take a moment to reach the serving edge.
function Invoke-DeploymentProbe([hashtable]$Request) {
    for ($attempt = 1; $attempt -le 5; $attempt++) {
        try { return Invoke-RestMethod @Request }
        catch {
            $status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
            if ($attempt -eq 5 -or $status -notin @(0,500,502,503,504)) { throw }
            Write-Host 'Oczekiwanie na dostępność świeżo wdrożonego serwera...'
            Start-Sleep -Seconds (2 * $attempt)
        }
    }
}
$tools = & (Join-Path $projectRoot 'prepare-server-tools.ps1') -Srodowiska $Srodowiska
$node = $tools.Node; $wrangler = $tools.Wrangler
Push-Location -LiteralPath $tools.WorkRoot
try {
    if ($Tryb -eq 'Login') {
        & $node $wrangler login --scopes account:read user:read workers:write workers_scripts:write d1:write
        if ($LASTEXITCODE -ne 0) { throw 'Logowanie Cloudflare nie zostało zakończone' }
        return
    }
    $identityText = & $node $wrangler whoami --json
    $identityExit = $LASTEXITCODE
    try { $identity = ($identityText -join "`n") | ConvertFrom-Json }
    catch { throw 'Nie można odczytać stanu konta Cloudflare' }
    # Wrangler also returns exit code 1 for a valid loggedIn:false response.
    if (!$identity -or !$identity.PSObject.Properties['loggedIn'] -or ($identityExit -ne 0 -and $identity.loggedIn -ne $false)) { throw 'Nie można odczytać stanu konta Cloudflare' }
    if ($Tryb -eq 'Status') { $identity; return }
    if (!$identity.loggedIn) { throw 'Zaloguj się przez deploy-server.ps1 -Tryb Login. Tokenów aplikacji nie wpisuje się ręcznie.' }
    if (!$AccountId) {
        if (@($identity.accounts).Count -ne 1) { throw 'Konto ma kilka organizacji Cloudflare. Wybierz właściwy identyfikator przez -AccountId.' }
        $AccountId = $identity.accounts[0].id
    }
    if ($AccountId -notmatch '^[a-f0-9]{32}$') { throw 'Niepoprawny identyfikator konta Cloudflare' }
    $env:CLOUDFLARE_ACCOUNT_ID = $AccountId
    & (Join-Path $projectRoot 'build-server.ps1') -Srodowiska $Srodowiska -WorkRoot $tools.WorkRoot | Out-Host
    $stage = Join-Path $tools.WorkRoot 'server'
    $configPath = Join-Path $stage 'wrangler.jsonc'
    $config = Get-Content -Raw -LiteralPath $configPath | ConvertFrom-Json
    $databasesText = & $node $wrangler d1 list --json --config $configPath
    if ($LASTEXITCODE -ne 0) { throw 'Nie można sprawdzić istniejących baz D1' }
    $databases = ($databasesText -join "`n") | ConvertFrom-Json
    $matches = @($databases | Where-Object { $_.name -eq 'paczkahub-tracking' })
    if ($matches.Count -gt 1) { throw 'Niejednoznaczna baza PaczkaHub' }
    if ($matches.Count -eq 0) {
        & $node $wrangler d1 create paczkahub-tracking --jurisdiction eu --update-config=false --config $configPath | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'Nie utworzono bazy D1' }
        $databasesText = & $node $wrangler d1 list --json --config $configPath
        if ($LASTEXITCODE -ne 0) { throw 'Nie potwierdzono utworzenia bazy' }
        $databases = ($databasesText -join "`n") | ConvertFrom-Json
        $matches = @($databases | Where-Object { $_.name -eq 'paczkahub-tracking' })
    }
    if ($matches.Count -ne 1) { throw 'Nie znaleziono bazy PaczkaHub' }
    $config.d1_databases[0].database_id = $matches[0].uuid
    $privateRoot = Join-Path $Srodowiska 'PaczkaHub\private'
    New-Item -ItemType Directory -Force -Path $privateRoot | Out-Null
    $verifiedPath = Join-Path $privateRoot 'verified-carriers.json'
    if (Test-Path -LiteralPath $verifiedPath) {
        $verified = Get-Content -Raw -LiteralPath $verifiedPath | ConvertFrom-Json
        $config.vars.VERIFIED_ALLEGRO_CARRIERS = $verified | ConvertTo-Json -Compress
    }
    $config | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $configPath -Encoding utf8
    & $node $wrangler d1 execute paczkahub-tracking --remote --file (Join-Path $stage 'schema.sql') --config $configPath --yes | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Nie zastosowano schematu bazy' }
    $deployment = & $node $wrangler deploy --config $configPath
    $deployment | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Wdrożenie serwera nie powiodło się' }
    $saltPath = Join-Path $privateRoot 'registration-secret.json'
    if (!(Test-Path -LiteralPath $saltPath)) {
        $random = New-Object byte[] 32
        $generator = [Security.Cryptography.RandomNumberGenerator]::Create()
        try { $generator.GetBytes($random) } finally { $generator.Dispose() }
        @{REGISTRATION_IP_SALT=[Convert]::ToBase64String($random)} | ConvertTo-Json | Set-Content -LiteralPath $saltPath -Encoding utf8
    }
    & $node $wrangler secret bulk $saltPath --config $configPath | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Nie zapisano sekretu rejestracji; APK nie zostanie skonfigurowane' }
    $providerSecrets = Join-Path $privateRoot 'provider-secrets.json'
    if (Test-Path -LiteralPath $providerSecrets) {
        & $node $wrangler secret bulk $providerSecrets --config $configPath | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'Nie zapisano sekretów przewoźnika' }
    }
    $url = [regex]::Match(($deployment -join "`n"),'https://paczkahub-tracking\.[a-z0-9-]+\.workers\.dev').Value
    if (!$url) { throw 'Brak potwierdzonego adresu serwera w wyniku wdrożenia' }
    $registration = Invoke-DeploymentProbe @{Method='Post';Uri="$url/v1/installations";ContentType='application/json';Body='{"version":1}';TimeoutSec=20}
    $health = Invoke-DeploymentProbe @{Uri="$url/v1/health";Headers=@{Authorization="Bearer $($registration.token)"};TimeoutSec=20}
    if (!$health.ok -or $registration.version -ne 1) { throw 'Próba rejestracji lub połączenia nie powiodła się' }
    [IO.File]::WriteAllText((Join-Path $privateRoot 'release.properties'), "serverUrl=$url`n", [Text.UTF8Encoding]::new($false))
    @{accountId=$AccountId;databaseId=$matches[0].uuid;url=$url;deployedAt=(Get-Date).ToUniversalTime().ToString('o')} |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $privateRoot 'deployment.json') -Encoding utf8
    Write-Host "Serwer działa: $url. Można zbudować APK skryptem build.ps1."
} finally { Pop-Location }
