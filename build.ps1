param(
    [ValidateSet('Release', 'Test', 'Sprawdz')][string]$Tryb = 'Release',
    [string]$Srodowiska = 'D:\Users\Admin\Środowiska',
    [switch]$BezZip,
    [switch]$TestyTelefon,
    # 1.0 v25.11.26: APK i ZIP źródeł trafiają WYŁĄCZNIE tutaj (nie do katalogu źródeł).
    [string]$Wyjscie = 'E:\Programy\Dropbox\Wszystko\Prace\Tomek\Python\PaczkaHub\GROK'
)
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
# Some Windows Java launchers misread Unicode paths in Gradle worker argument files.
# A junction is only an ASCII address; the data still resides in the requested directory.
if ($Srodowiska -match '[^\x00-\x7F]') {
    $physicalEnvironment = [IO.Path]::GetFullPath($Srodowiska).TrimEnd('\')
    $asciiEnvironment = Join-Path (Split-Path $physicalEnvironment) 'BuildEnvironments'
    if (Test-Path -LiteralPath $asciiEnvironment) {
        $link = Get-Item -LiteralPath $asciiEnvironment
        if ($link.LinkType -ne 'Junction' -or [IO.Path]::GetFullPath([string]$link.Target).TrimEnd('\') -ne $physicalEnvironment) {
            throw "Ścieżka $asciiEnvironment jest zajęta przez inny katalog. Użyj parametru -Srodowiska ze ścieżką ASCII lub poprawnym łączem."
        }
    } else {
        New-Item -ItemType Directory -Path $physicalEnvironment -Force | Out-Null
        New-Item -ItemType Junction -Path $asciiEnvironment -Target $physicalEnvironment | Out-Null
    }
    $Srodowiska = $asciiEnvironment
}
$appEnvironment = Join-Path $Srodowiska 'PaczkaHub'
$projectHash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($projectRoot))).Replace('-','').Substring(0,12).ToLowerInvariant()
$workRoot = Join-Path $appEnvironment "projects\$projectHash"
$tmpRoot = Join-Path $workRoot 'tmp'
New-Item -ItemType Directory -Force -Path $tmpRoot | Out-Null
$env:PACZKAHUB_ENV_ROOT = $Srodowiska
$env:PACZKAHUB_BUILD_ROOT = $workRoot
if ($Tryb -eq 'Release') {
    $releaseConfig = Join-Path $Srodowiska 'PaczkaHub\private\release.properties'
    $releaseUrl = $env:PACZKAHUB_SERVER_URL
    if (!$releaseUrl -and (Test-Path -LiteralPath $releaseConfig)) {
        $urlLine = Get-Content -LiteralPath $releaseConfig | Where-Object { $_ -match '^serverUrl=' } | Select-Object -First 1
        if ($urlLine) { $releaseUrl = $urlLine.Substring(10).Trim() }
    }
    if (!$releaseUrl -or $releaseUrl -notmatch '^https://[a-zA-Z0-9.-]+$' -or $releaseUrl -match '(?i)example|\.invalid$|localhost') {
        throw 'Przed wydaniem APK wdroż serwer i zapisz serverUrl=https://... w Środowiska\PaczkaHub\private\release.properties. Do testów użyj -Tryb Sprawdz.'
    }
}
# Nazwa wersji: "1.0 vDD.MM.RR.GGMM" w czasie Warszawy; versionCode RRDDDGGMM (rośnie z każdym buildem).
$warsaw = [TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow, 'Central European Standard Time')
$stamp = $warsaw.ToString('dd.MM.yy.HHmm', [Globalization.CultureInfo]::InvariantCulture)
$versionCode = [int]($warsaw.ToString('yy') + $warsaw.DayOfYear.ToString('000') + $warsaw.ToString('HHmm'))
if ($versionCode -le 26) { throw 'versionCode musi być wyższy niż 26 (1.6.1).' }
$env:ORG_GRADLE_PROJECT_phVersionName = "1.0 v$stamp"
$env:ORG_GRADLE_PROJECT_phVersionCode = "$versionCode"
Write-Host "Wersja: 1.0 v$stamp (versionCode $versionCode)"
$env:JAVA_HOME = Join-Path $Srodowiska 'JDK_17'
$env:ANDROID_HOME = Join-Path $Srodowiska 'Android_SDK'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_USER_HOME = Join-Path $Srodowiska 'Android_User'
$env:GRADLE_USER_HOME = Join-Path $Srodowiska 'Gradle'
$env:TEMP = $tmpRoot
$env:TMP = $tmpRoot
$gradle = Join-Path $Srodowiska 'Gradle\gradle-8.9\bin\gradle.bat'
if (!(Test-Path -LiteralPath (Join-Path $env:JAVA_HOME 'bin\java.exe')) -or !(Test-Path -LiteralPath $gradle) -or !(Test-Path -LiteralPath (Join-Path $env:ANDROID_HOME 'platforms\android-35\android.jar')) -or !(Test-Path -LiteralPath (Join-Path $env:ANDROID_HOME 'build-tools\34.0.0\apksigner.bat'))) {
    & (Join-Path $projectRoot 'prepare-environment.ps1') -Srodowiska $Srodowiska
}
$signingDir = Join-Path $Srodowiska 'Podpisy_aplikacji\PaczkaHub'
New-Item -ItemType Directory -Force -Path $signingDir | Out-Null
if ($Tryb -eq 'Release' -and !(Test-Path -LiteralPath (Join-Path $signingDir 'signing.properties'))) {
    throw "Brak zewnętrznej konfiguracji podpisu: $signingDir\signing.properties. Przywróć zachowany klucz; skrypt nie tworzy zastępczego klucza aktualizacji."
}
# AGP's unit-test task requires source and build paths on one Windows drive.
# The editable project remains here; its small source snapshot lives with build intermediates.
$staging = Join-Path $workRoot 'sources'
New-Item -ItemType Directory -Force -Path $staging | Out-Null
$stagingFull = [IO.Path]::GetFullPath($staging)
$workFull = [IO.Path]::GetFullPath($workRoot).TrimEnd('\') + '\'
if (!$stagingFull.StartsWith($workFull,[StringComparison]::OrdinalIgnoreCase)) { throw 'Niepoprawny katalog kopii roboczej' }
$sourceFiles = @('build.gradle','settings.gradle','gradle.properties','app\build.gradle','app\proguard-rules.pro')
foreach ($relative in @('app\src','tests')) {
    $sourceFiles += Get-ChildItem -LiteralPath (Join-Path $projectRoot $relative) -File -Recurse | ForEach-Object { $_.FullName.Substring($projectRoot.Length+1) }
}
foreach ($old in (Get-ChildItem -LiteralPath $staging -File -Recurse)) {
    $relative = $old.FullName.Substring($stagingFull.Length+1)
    if ($relative -notin $sourceFiles) { Remove-Item -LiteralPath $old.FullName -Force }
}
foreach ($relative in $sourceFiles) {
    $source = Join-Path $projectRoot $relative
    if (!(Test-Path -LiteralPath $source)) { continue }
    $target = Join-Path $staging $relative
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath $source -Destination $target -Force
}
$tasks = @(':app:testReleaseUnitTest', ':app:lintRelease', ':app:assembleRelease')
if ($Tryb -eq 'Test') { $tasks = @(':app:testDebugUnitTest', ':app:lintDebug', ':app:assembleDebug') }
if ($TestyTelefon) { $tasks += ':app:assembleReleaseAndroidTest' }
Push-Location -LiteralPath $projectRoot
try {
    & (Join-Path $projectRoot "build-server.ps1") -Srodowiska $Srodowiska -WorkRoot (Join-Path $workRoot "server")
    $env:TEMP=$tmpRoot; $env:TMP=$tmpRoot
    & $gradle -p $staging --project-cache-dir (Join-Path $workRoot 'gradle-project-cache') --no-daemon --console=plain "-Djava.io.tmpdir=$tmpRoot" "-Dmaven.repo.local=$(Join-Path $Srodowiska 'Maven\repository')" @tasks
    if ($LASTEXITCODE -ne 0) { throw 'Budowanie lub testy nie powiodły się. Poprzednie APK nie zostało zastąpione.' }
    $metadataFile = Join-Path $workRoot ('build\app\outputs\apk\' + $(if ($Tryb -eq 'Test') {'debug'} else {'release'}) + '\output-metadata.json')
    $metadata = Get-Content -Raw -LiteralPath $metadataFile | ConvertFrom-Json
    $version = $metadata.elements[0].versionName -replace '-TEST$', ''
    $fileVersion = $version -replace ' ', '_'
    New-Item -ItemType Directory -Force -Path $Wyjscie | Out-Null
    if ($Tryb -ne 'Sprawdz') {
        $apk = Join-Path (Split-Path $metadataFile) $metadata.elements[0].outputFile
        $apksigner = Join-Path $env:ANDROID_HOME 'build-tools\34.0.0\apksigner.bat'
        & $apksigner verify --print-certs $apk
        if ($LASTEXITCODE -ne 0) { throw 'APK nie ma poprawnego podpisu.' }
        $aapt = Join-Path $env:ANDROID_HOME 'build-tools\34.0.0\aapt.exe'
        if (Test-Path -LiteralPath $aapt) {
            $badging = (& $aapt dump badging $apk | Select-Object -First 1)
            Write-Host "aapt: $badging"
            if ($badging -notmatch "versionCode='(\d+)'" -or [int]$Matches[1] -le 26) { throw 'versionCode w APK nie jest wyższy niż 26.' }
        }
        $suffix = if ($Tryb -eq 'Test') {'-TEST'} else {''}
        $destination = Join-Path $Wyjscie "PaczkaHub-$fileVersion$suffix.apk"
        Copy-Item -LiteralPath $apk -Destination $destination -Force
        Write-Host "Gotowe APK: $destination"
    }
    if (!$BezZip) {
        Add-Type -AssemblyName System.IO.Compression
        $zipTemp = Join-Path $workRoot "PaczkaHub-$fileVersion-src.zip"
        $stream = [IO.File]::Open($zipTemp, [IO.FileMode]::Create)
        $archive = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
        try {
            $allowedRoots = @('app\src','tests','server\src','server\test','server\tools','docs')
            $files = @('build.gradle','settings.gradle','gradle.properties','app\build.gradle','app\proguard-rules.pro','build.ps1','build.cmd','URUCHOM.cmd','prepare-environment.ps1','README.md','TESTY.md','.gitignore','build-server.ps1','ETAP2-TABELA-PRZEWOZNIKOW.md','server\package.json','server\package-lock.json','server\tsconfig.json','server\wrangler.jsonc','server\schema.sql','server\README.md')
            $files += @('prepare-server-tools.ps1','deploy-server.ps1','configure-google.ps1','GOOGLE-OAUTH.md','RAPORT_DLA_PROGRAMISTY.md','BUILD.cmd')
            foreach ($relative in $allowedRoots) {
                $prefix = Join-Path $projectRoot $relative
                $files += Get-ChildItem -LiteralPath $prefix -File -Recurse | ForEach-Object { $_.FullName.Substring($projectRoot.Length+1) }
            }
            foreach ($relative in ($files | Sort-Object -Unique)) {
                $file = Join-Path $projectRoot $relative
                if (!(Test-Path -LiteralPath $file)) { continue }
                $entry = $archive.CreateEntry($relative.Replace('\','/'),[IO.Compression.CompressionLevel]::Optimal)
                $inputStream = [IO.File]::OpenRead($file)
                $outputStream = $entry.Open()
                try { $inputStream.CopyTo($outputStream) } finally { $inputStream.Dispose(); $outputStream.Dispose() }
            }
        } finally { $archive.Dispose(); $stream.Dispose() }
        Copy-Item -LiteralPath $zipTemp -Destination (Join-Path $Wyjscie "PaczkaHub-$fileVersion-src.zip") -Force
        Write-Host "Gotowy ZIP: $(Join-Path $Wyjscie "PaczkaHub-$fileVersion-src.zip")"
    }
    Write-Host "Raporty testów i Lint: $workRoot\build\app\reports"
} finally { Pop-Location }
