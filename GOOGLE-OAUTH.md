# Gmail OAuth — PaczkaHub 1.3.0

## Konfiguracja techniczna

Stan: 28.09.2026. Utworzono osobny projekt `paczkahub-app-a3af6817` przez Google Cloud CLI i włączono Gmail API. Nie podłączano konta rozliczeniowego. Formularz ekranu zgody PaczkaHub przygotowano dla odbiorców zewnętrznych w trybie testowym; zapis czeka na akceptację zasad Google przez właściciela. Klient Android, zakres dostępu i użytkownicy testowi wymagają dalszej konfiguracji. Publiczny Gmail nie jest jeszcze gotowy.

Wspólny Google Cloud CLI 586.0.0 znajduje się w `Środowiska\GoogleCloud\google-cloud-sdk`. Korzysta z istniejącego Pythona 3.12 w `Środowiska\Python`; konfiguracja sesji jest w `Środowiska\ToolConfig\gcloud`. Oficjalne archiwum bez Pythona: [wersjonowane wydania Google](https://docs.cloud.google.com/sdk/docs/downloads-versioned-archives). Nie trzeba instalować osobnego CLI w każdym projekcie.

1. `configure-google.ps1 -Tryb Login`: właściciel zatwierdza Google Cloud SDK w przeglądarce. Uprawnienia dotyczą administrowania projektem; nie trafiają do aplikacji Android.
2. `configure-google.ps1 -Tryb Prepare`: najpierw szuka projektów PaczkaHub, wykorzystuje istniejący albo tworzy jeden nowy bez dołączania billing account; następnie włącza Gmail API. Zapisuje wybrany identyfikator poza źródłami. Nie tworzy duplikatu po przerwanym przebiegu.
3. W Google Auth Platform skonfiguruj nazwę PaczkaHub, rzeczywisty adres pomocy i dane kontaktowe właściciela. Odbiorcy: External. Na czas prób: Testing i dwa wskazane przez właścicieli konta testowe.
4. Klient OAuth: **Android**, nazwa `PaczkaHub Android release`, pakiet **pl.paczkahub.app**, SHA-1 **C1:84:CE:9F:E8:9B:83:AA:83:BF:DE:4C:89:D5:10:5C:6E:27:60:4F**. Przed tworzeniem ponownie sprawdź, czy zgodny klient już istnieje. Nie używaj klienta web ani desktop jako zamiennika.
5. Jedyny zakres Gmail: `https://www.googleapis.com/auth/gmail.readonly`. Aplikacja nie potrzebuje gmail.modify, wysyłania ani usuwania poczty. AuthorizationClient identyfikuje aplikację przez pakiet i podpis, bez wbudowanego sekretu OAuth.
6. Zapisz identyfikator klienta i dowód konfiguracji w prywatnym katalogu projektu; oznacz `oauthConfigured` jako true dopiero po rzeczywistym sprawdzeniu.

## Uzasadnienie zakresu do zgłoszenia

PaczkaHub organizuje informacje o przesyłkach na urządzeniu użytkownika. Po wybraniu konta i zgodzie odczytuje wiadomości Gmail, aby znaleźć numer przesyłki, przewoźnika, status, termin, punkt oraz kod odbioru. Rozpoznawanie odbywa się lokalnie. Aplikacja nie wysyła, nie zmienia i nie usuwa wiadomości. Zakres ograniczony do metadanych nie wystarcza, ponieważ informacje o przesyłkach znajdują się w treści wiadomości.

Opcjonalne sprawdzanie statusu przez API przekazuje do serwera PaczkaHub przewoźnika i numer przesyłki, także gdy numer został znaleziony w Gmailu. Następnie serwer przekazuje je do włączonej, uprawnionej integracji przewoźnika. Nie przekazuje konta Google, tokenów Google, treści wiadomości, kodów odbioru ani QR. Informację tę należy pokazać w nagraniu i opisie architektury; nie deklarować, że wszystkie dane pochodzące z Gmaila nigdy nie opuszczają telefonu.

## Materiały do weryfikacji publicznej

- [Opis aplikacji](docs/OPIS-APLIKACJI.md) i [projekt polityki prywatności](docs/PRYWATNOSC-PROJEKT.md). Właściciel musi uzupełnić tożsamość administratora, publiczny kontakt, adresy stron, rzeczywistych odbiorców danych i datę publikacji.
- Publiczna strona i polityka dostępne bez logowania, spójne z nazwą aplikacji i ekranem zgody; potwierdzenie domen wymaganych przez Google.
- Nagranie na finalnym APK: uruchomienie, informacja o przetwarzaniu danych, wybór konta, cały ekran zgody, odczyt przesyłki, archiwum, wyłączenie API, odłączenie konta. Użyj własnych danych testowych i zasłoń niepotrzebne dane osobowe.
- Diagram przepływu: Gmail → Android (parser i prywatna baza); Android → PaczkaHub API (przewoźnik, numer i techniczny token instalacji); API → uprawniona integracja; D1 → skróty tokenów, izolowany cache zdarzeń i liczniki.
- Lista danych i retencji, sposób usunięcia danych i cofnięcia dostępu, uzasadnienie minimalnego zakresu, wyniki prób dwóch kont i odpowiedzi na pytania zespołu Google.

`gmail.readonly` jest zakresem ograniczonym. Publiczne udostępnianie wymaga odpowiedniej weryfikacji. Dostęp do takich danych z udziałem serwera może wymagać oceny bezpieczeństwa; przy wysyłaniu numerów odczytanych z Gmaila nie przyjmujemy automatycznie wyjątku dla aplikacji lokalnej. Ustalenie wymagań i spełnienie decyzji Google pozostaje warunkiem wydania, bez zamawiania płatnych usług. Źródła: [zakresy Gmail](https://developers.google.com/workspace/gmail/api/auth/scopes), [weryfikacja zakresów ograniczonych](https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification).

## Próba odbiorcza

Na dwóch niezależnych instalacjach podłącz dwa uprawnione konta Google. Sprawdź, że każda widzi tylko własne wiadomości i paczki, a różnice pozostają po restarcie. Sprawdź anulowanie i odmowę zgody, start offline, wznowienie po odzyskaniu sieci i cofnięcie dostępu. Odłączenie konta nie powinno usuwać archiwalnych paczek bez decyzji użytkownika. Testowe adresy w automatycznych testach nie stanowią próby OAuth.

Zatwierdzenie samego ekranu zgody, trybu Production ani pojedynczego konta nie spełnia warunku swobodnego udostępniania APK dowolnej osobie. Zapisz faktyczny status Google i dopiero wtedy potwierdź publiczną gotowość.
