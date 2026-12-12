# PaczkaHub 1.6.1 — poprawka QR ORLEN

Pakiet `pl.paczkahub.app`, versionCode **26**. Baza: 1.6.0 (versionCode 25). Zachowano identyfikator pakietu i konfigurację podpisu; aktualizacja wymaga dotychczasowego klucza. Bazy i ustawień nie zmieniano.

**Bieżący stan, zmiany, testy i zadania: [RAPORT_DLA_PROGRAMISTY.md](RAPORT_DLA_PROGRAMISTY.md).** Poniższe sekcje i TESTY.md opisują również stan historyczny; nie są dowodem wykonania testów 1.6.1.

## Zmiany UI 1.4.0 (v28.10.26)

Przebudowa interfejsu: sekcje przewoźników jako osobne panele z logo i zwijaniem, kompaktowy nagłówek z wektorowymi ikonami, segmentowane zakładki Aktywne/Archiwum, karty przesyłek ze statusami w etykietach, wspólna paleta kolorów operatorów i statusów. Bez zmian schematu bazy, sync Gmail/IMAP, API, archiwizacji ani powiadomień. Publiczny serwer, konfiguracja OAuth Google i próby na rzeczywistych kontach wymagają jeszcze zakończenia — patrz [TESTY.md](TESTY.md).

## Zachowanie aplikacji

Każda nowa instalacja automatycznie rejestruje się w serwerze skonfigurowanym w APK. Otrzymuje losowy token techniczny; użytkownik nie wpisuje adresu ani tokena. Identyfikator, token i adres serwera tworzą jeden rekord zaszyfrowany kluczem Android Keystore. Serwer przechowuje tylko skrót tokena. Nie ma kont PaczkaHub ani synchronizacji między urządzeniami.

Gmail i IMAP są odczytywane lokalnie. Paczki, archiwum, filtry, ustawienia, kody odbioru i QR pozostają w prywatnych danych aplikacji. Systemowe kopie tych danych i przenoszenie na inne urządzenia są wyłączone. Aktualizacja APK zachowuje dane; odinstalowanie lub wyczyszczenie danych usuwa je i następna instalacja dostaje nową tożsamość.

API otrzymuje tylko przewoźnika i numer paczki. Nie ma endpointu udostępniającego listy paczek. Cache i indywidualne limity należą do uwierzytelnionej instalacji. Wspólny limit chroni integrację przewoźników. Awaria lub brak internetu nie blokują zapisanych paczek ani niezależnej synchronizacji poczty. Ponowienia respektują ograniczenia serwera; przycisk połączenia nie omija aktywnego limitu.

Zachowano grupowanie aktywnych przesyłek według przewoźnika, liczniki i usuwanie z archiwum. Doręczone paczki są automatycznie archiwizowane. Ręczne przywrócenie do aktywnych pozostaje wyjątkiem. Starszy status nie cofa doręczenia ani archiwizacji.

## Podpis i Gmail

SHA-1 certyfikatu Android: `C1:84:CE:9F:E8:9B:83:AA:83:BF:DE:4C:89:D5:10:5C:6E:27:60:4F`.
Klucz i `signing.properties` pozostają w `D:\Users\Admin\Środowiska\Podpisy_aplikacji\PaczkaHub`. Skrypt nie tworzy zastępczego klucza aktualizacji. Instaluj jako aktualizację, bez odinstalowania 1.2.1.

Gmail wymaga klienta OAuth Android zgodnego z pakietem i podpisem oraz zakresu `gmail.readonly`. Instrukcje i materiały do weryfikacji: [GOOGLE-OAUTH.md](GOOGLE-OAUTH.md). Utworzenie klienta lub przełączenie ekranu zgody na produkcję nie oznacza zakończenia publicznej weryfikacji Google.

## Budowanie i wdrażanie

Współdzielone JDK, Android SDK, Gradle, Node.js, TypeScript, Wrangler, Google Cloud CLI i cache znajdują się w `D:\Users\Admin\Środowiska`. Dane robocze projektu są w podkatalogu `PaczkaHub`. Łącze `D:\Users\Admin\BuildEnvironments` wskazuje te same dane i rozwiązuje problem części narzędzi Java ze znakami narodowymi.

Każdy skrypt ustala katalog projektu na podstawie własnego położenia, niezależnie od bieżącego katalogu terminala.

```powershell
.\build.ps1 -Tryb Sprawdz -TestyTelefon  # testy, Lint, kompilacja i ZIP; bez wydania APK
.\deploy-server.ps1 -Tryb Login         # zgoda właściciela Cloudflare w przeglądarce
.\deploy-server.ps1 -Tryb Deploy        # po sprawdzeniu konta i planu Free
.\build.ps1                            # wydanie po zapisaniu działającego adresu API
```

Wdrożenie zapisuje publiczny adres w zewnętrznym `Środowiska\PaczkaHub\private\release.properties`. Adres nie jest sekretem, ale nie wolno zastępować go fikcyjnym hostem. Bez poprawnego adresu tryb Release zatrzymuje się przed publikowaniem APK. Konfiguracja Androida przyjmuje też `PACZKAHUB_SERVER_URL`.

Udane wydanie kopiuje `PaczkaHub-1.6.1.apk` i `PaczkaHub-1.6.1-kod-zrodlowy.zip` obok `build.ps1`. ZIP zawiera źródła od poziomu głównego katalogu, bez APK, kluczy, konfiguracji prywatnej, node_modules, build, .gradle i cache. `-BezZip` pomija pakowanie; `-Tryb Test` tworzy osobny pakiet `.test` z podpisem testowym. `build-server.ps1` osobno kompiluje i testuje backend w zewnętrznej kopii.

Dokładny kontrakt i ograniczenia serwera: [server/README.md](server/README.md). Integracje przewoźników pozostają wyłączone, dopóki nie potwierdzono realnej odpowiedzi i prawa do korzystania z API. Stan aplikacji rozróżnia połączenie z serwerem od dostępności przewoźników.
