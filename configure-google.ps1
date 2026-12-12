param(
    [ValidateSet('Status','Login','Prepare')][string]$Tryb = 'Status',
    [string]$Srodowiska = 'D:\Users\Admin\Środowiska',
    [string]$ProjectId = ''
)
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$gcloud = Join-Path $Srodowiska 'GoogleCloud\google-cloud-sdk\bin\gcloud.cmd'
if (!(Test-Path -LiteralPath $gcloud)) { throw 'Brak wspólnego Google Cloud CLI w Środowiska\GoogleCloud. Instrukcja: GOOGLE-OAUTH.md.' }
$python = Get-ChildItem -LiteralPath (Join-Path $Srodowiska 'Python') -Directory -Filter 'cpython-3.12*' |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'python.exe') } | Select-Object -First 1
if (!$python) { throw 'Brak istniejącego Pythona 3.12 we wspólnym katalogu Python' }
$env:CLOUDSDK_PYTHON = Join-Path $python.FullName 'python.exe'
$env:CLOUDSDK_CONFIG = Join-Path $Srodowiska 'ToolConfig\gcloud'
$env:CLOUDSDK_CORE_DISABLE_USAGE_REPORTING = 'true'
$work = Join-Path $Srodowiska 'PaczkaHub\google-work'
New-Item -ItemType Directory -Path $work -Force | Out-Null
$env:TEMP = $work; $env:TMP = $work
Push-Location -LiteralPath $work
try {
    if ($Tryb -eq 'Login') {
        & $gcloud auth login
        if ($LASTEXITCODE -ne 0) { throw 'Logowanie Google nie zostało zakończone' }
        return
    }
    $accounts = & $gcloud auth list --filter=status:ACTIVE --format=json
    if ($LASTEXITCODE -ne 0) { throw 'Nie odczytano stanu konta Google' }
    $active = @((($accounts -join "`n") | ConvertFrom-Json))
    if ($Tryb -eq 'Status') { $active; return }
    if ($active.Count -ne 1) { throw 'Najpierw configure-google.ps1 -Tryb Login' }
    $projectsJson = & $gcloud projects list --format=json
    if ($LASTEXITCODE -ne 0) { throw 'Nie można sprawdzić istniejących projektów' }
    $projects = ($projectsJson -join "`n") | ConvertFrom-Json
    $existing = @($projects | Where-Object { $_.lifecycleState -eq 'ACTIVE' -and ($_.name -eq 'PaczkaHub' -or $_.projectId -like 'paczkahub*') })
    if (!$ProjectId -and $existing.Count -gt 1) { throw 'Znaleziono kilka projektów PaczkaHub. Wskaż -ProjectId; nie tworzono duplikatu.' }
    if (!$ProjectId -and $existing.Count -eq 1) { $ProjectId = $existing[0].projectId }
    $privateRoot = Join-Path $Srodowiska 'PaczkaHub\private'
    New-Item -ItemType Directory -Path $privateRoot -Force | Out-Null
    $selectionPath = Join-Path $privateRoot 'google-project-id.txt'
    if (!$ProjectId -and (Test-Path -LiteralPath $selectionPath)) { $ProjectId = (Get-Content -Raw -LiteralPath $selectionPath).Trim() }
    if (!$ProjectId) { $ProjectId = 'paczkahub-app-' + [guid]::NewGuid().ToString('N').Substring(0,8) }
    if ($ProjectId -notmatch '^paczkahub[a-z0-9-]{0,21}[a-z0-9]$') { throw 'Identyfikator musi dotyczyć osobnego projektu paczkahub*' }
    [IO.File]::WriteAllText($selectionPath,$ProjectId,[Text.UTF8Encoding]::new($false))
    if (!@($projects | Where-Object { $_.projectId -eq $ProjectId -and $_.lifecycleState -eq 'ACTIVE' }).Count) {
        # projects create does not attach a billing account. Never run billing projects link here.
        & $gcloud projects create $ProjectId --name=PaczkaHub --quiet
        if ($LASTEXITCODE -ne 0) { throw 'Nie utworzono projektu bez rozliczeń. Nie podłączono konta płatniczego.' }
    }
    & $gcloud services enable gmail.googleapis.com --project=$ProjectId --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Nie włączono Gmail API' }
    @{projectId=$ProjectId;androidPackage='pl.paczkahub.app';signingSha1='C1:84:CE:9F:E8:9B:83:AA:83:BF:DE:4C:89:D5:10:5C:6E:27:60:4F';scope='https://www.googleapis.com/auth/gmail.readonly';oauthConfigured=$false} |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $privateRoot 'google-setup.json') -Encoding utf8
    Write-Host "Projekt i Gmail API gotowe: $ProjectId. Ekran zgody i klient Android wymagają jeszcze konfiguracji w Google Auth Platform."
    Write-Host "https://console.cloud.google.com/auth/overview?project=$ProjectId"
} finally { Pop-Location }
