param([string]$Srodowiska = 'D:\Users\Admin\Środowiska')
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$downloads = Join-Path $Srodowiska 'Pobrane_instalatory'
New-Item -ItemType Directory -Force -Path $downloads | Out-Null
function Download-Verified([string]$Url,[string]$Path,[string]$Sha256) {
    if (!(Test-Path -LiteralPath $Path) -or (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash -ne $Sha256) {
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $Path
    }
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash -ne $Sha256) { throw "Nieprawidłowa suma kontrolna: $Path" }
}
$jdk = Join-Path $Srodowiska 'JDK_17'
if (!(Test-Path -LiteralPath (Join-Path $jdk 'bin\java.exe'))) {
    $assets = Invoke-RestMethod 'https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse'
    $package = $assets[0].binary.package
    $jdkZip = Join-Path $downloads $package.name
    Download-Verified $package.link $jdkZip $package.checksum
    $staging = Join-Path $Srodowiska ('.instalacja_tymczasowa\PaczkaHub-jdk-' + [Guid]::NewGuid().ToString('N'))
    Expand-Archive -LiteralPath $jdkZip -DestinationPath $staging
    $contents = Get-ChildItem -LiteralPath $staging -Directory | Select-Object -First 1
    New-Item -ItemType Directory -Force -Path $jdk | Out-Null
    Get-ChildItem -LiteralPath $contents.FullName | Copy-Item -Destination $jdk -Recurse
}
$gradleRoot = Join-Path $Srodowiska 'Gradle'
if (!(Test-Path -LiteralPath (Join-Path $gradleRoot 'gradle-8.9\bin\gradle.bat'))) {
    $url = 'https://services.gradle.org/distributions/gradle-8.9-bin.zip'
    $checksum = (Invoke-RestMethod "$url.sha256").Trim()
    $gradleZip = Join-Path $downloads 'gradle-8.9-bin.zip'
    Download-Verified $url $gradleZip $checksum
    Expand-Archive -LiteralPath $gradleZip -DestinationPath $gradleRoot
}
$env:JAVA_HOME = $jdk
$sdk = Join-Path $Srodowiska 'Android_SDK'
$sdkmanager = Join-Path $sdk 'cmdline-tools\latest\bin\sdkmanager.bat'
if (!(Test-Path -LiteralPath $sdkmanager)) {
    # Resolve the current official Windows command-line tools and verify Google's checksum.
    [xml]$repository = (Invoke-WebRequest -UseBasicParsing 'https://dl.google.com/android/repository/repository2-1.xml').Content
    $package = $repository.SelectNodes("//*[local-name()='remotePackage']") | Where-Object { $_.path -eq 'cmdline-tools;latest' } | Select-Object -First 1
    $archive = $package.SelectNodes(".//*[local-name()='archive']") | Where-Object { $_.'host-os' -eq 'windows' } | Select-Object -First 1
    if (!$archive) { throw 'Nie znaleziono oficjalnych Android command-line tools dla Windows.' }
    $sdkZip = Join-Path $downloads ([IO.Path]::GetFileName($archive.complete.url))
    Invoke-WebRequest -UseBasicParsing ('https://dl.google.com/android/repository/' + $archive.complete.url) -OutFile $sdkZip
    $algorithm = if ($archive.complete.checksum.type -eq 'sha256') {'SHA256'} else {'SHA1'}
    if ((Get-FileHash -LiteralPath $sdkZip -Algorithm $algorithm).Hash -ne $archive.complete.checksum.'#text') { throw 'Nieprawidłowa suma Android tools.' }
    $staging = Join-Path $Srodowiska ('.instalacja_tymczasowa\PaczkaHub-sdk-' + [Guid]::NewGuid().ToString('N'))
    Expand-Archive -LiteralPath $sdkZip -DestinationPath $staging
    New-Item -ItemType Directory -Force -Path (Join-Path $sdk 'cmdline-tools\latest') | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $staging 'cmdline-tools') | Copy-Item -Destination (Join-Path $sdk 'cmdline-tools\latest') -Recurse
}
if (!(Test-Path -LiteralPath (Join-Path $sdk 'platforms\android-35\android.jar')) -or !(Test-Path -LiteralPath (Join-Path $sdk 'build-tools\34.0.0\apksigner.bat'))) {
    & $sdkmanager "--sdk_root=$sdk" 'platforms;android-35' 'build-tools;34.0.0' 'platform-tools'
    if ($LASTEXITCODE -ne 0) { throw 'Instalacja SDK nie została zakończona. Sprawdź połączenie i wymagane licencje SDK.' }
}
New-Item -ItemType Directory -Force -Path (Join-Path $Srodowiska 'Maven\repository') | Out-Null

