# Raport PaczkaHub 1.3.0 — 28.09.2026

**Zaimplementowano zmiany i zakończono opisane niżej testy lokalne. Wydanie publiczne nie jest jeszcze gotowe.** Brakuje autoryzacji kont usług do wdrożenia, konfiguracji i weryfikacji Gmaila oraz prób dwóch rzeczywistych kont i rzeczywistej przesyłki. APK użyty w testach ma pusty adres API i pozostaje w katalogu roboczym; nie jest gotowym plikiem do rozdawania użytkownikom.

## Zaliczone sprawdzenia

| Sprawdzenie | Wynik |
|---|---|
| Android Java / Robolectric | 86 testów, 0 błędów |
| TypeScript + Node / SQLite | 30 testów, 0 błędów |
| Lint release | 0 błędów, 55 ostrzeżeń: 45 SetTextI18n i 10 UnusedResources |
| Podpis APK | Dotychczasowy certyfikat, prawidłowy podpis |
| Instalacja 1.2.1 → 1.3.0 | install -r na emulatorze Android 16 / API 36 |
| Weryfikacja danych po aktualizacji | 1 test urządzenia zaliczony |
| Interfejs edycji, szczegółów, archiwum i ustawień | 1 test urządzenia zaliczony |
| Android Keystore: rekord instalacji, ponowny odczyt i przypisanie do hosta | 1 test urządzenia zaliczony |
| Dwa profile Androida / oddzielne dane i tożsamości | ALPHA i BETA: zapis i weryfikacja po restarcie procesu zaliczone |
| Rzeczywisty lokalny workerd + D1 | Rejestracja, unikalność tokenów, health, niezależne limity i wyłączone integracje zaliczone |
| PowerShell | Skrypty parsują się poprawnie; status braku logowania obsłużony |
| Blokada wydania bez adresu serwera | Release zatrzymuje się; nie tworzy pozornie gotowego APK |
| Czystość projektu | Brak build, .gradle, node_modules, .wrangler, środowisk i cache |

Aktualizacja zachowała ustawienia 120 minut / 45 dni, konta testowe, zaszyfrowane hasło IMAP, paczkę doręczoną w archiwum, historię, ręczną nazwę aktywnej paczki, kod i QR, znaczniki usunięcia i checkpoint synchronizacji. Test wykonano na faktycznie zainstalowanym oryginalnym APK 1.2.1, bez kasowania danych pomiędzy wersjami.

Testy dwóch profili użyły niezależnych prywatnych katalogów Androida i kluczy Keystore. Każdy profil miał własne paczki aktywne i archiwalne, ustawienia, konto testowe i losową tożsamość. Identyfikatory i skróty tokenów różniły się i pozostały stabilne po ponownym uruchomieniu procesu. Sam transport rejestracji w tym teście był atrapą; niezależnie sprawdzono rzeczywisty transport HTTP lokalnego workerd/D1. Nie zastępuje to dwóch telefonów, rzeczywistego HTTPS serwera ani prób Gmail OAuth.

W pierwszej próbie migracji instrumentacja zakończyła proces przed zakończeniem asynchronicznego zapisu ustawień testowych. Dodano synchronizację zapisu fixture i potwierdzono zachowanie danych. Fixture izolacji uzupełniono o wiarygodny czas zdarzenia doręczenia. Pierwsze nieudane logi zachowano w katalogu roboczym; końcowe wyniki są wyszczególnione powyżej. Nie zmieniano logiki produkcyjnej tylko po to, aby zaakceptować niepoprawne dane testu.

## Zakres regresji

- Rejestracje równoległe, niezależność instalacji, 32-bajtowy losowy token i przechowywanie tylko skrótu w D1.
- Izolacja cache i limitów, limity wspólne przewoźników, ograniczenie publicznej rejestracji, blokada instalacji i usuwanie porzuconych rejestracji po 24 godzinach.
- Brak internetu / 503, przerwanie, nieudany bezpieczny zapis, ponowienie z zachowaniem poświadczeń, restart, utrata tokena, 401, 403 i 429 / Retry-After.
- Parsery i scalanie poczty, migracje baz, historia, archiwum, usunięcia, ręczne pola, kody i QR, przypomnienia.
- Grupy przewoźników, rozwijanie kafla i otwieranie właściwej paczki. Automatyczne archiwum doręczeń i zachowanie ręcznego przywrócenia do aktywnych. Starsza wiadomość nie cofa doręczenia.
- Zwrot do nadawcy pozostaje oddzielnym statusem. Usunięta paczka nie wraca po ponownym imporcie.
- Serwer odrzuca dodatkowe dane, mieszane grupy, powtórzenia i nadmierne rozmiary. Puste mapowania nie kontaktują się z API przewoźnika. Błąd API nie zastępuje statusu paczki.

## Testowany APK i raporty

Pakiet `pl.paczkahub.app`, wersja `1.3.0`, versionCode `19`.
SHA-256 QA APK: `9F449437D969AF68874A74DA82DEEB01783C8CBB73ABFA23A7F0CEE0E1869B0D`.
SHA-1 certyfikatu: `C1:84:CE:9F:E8:9B:83:AA:83:BF:DE:4C:89:D5:10:5C:6E:27:60:4F`.
Po wbudowaniu właściwego adresu serwera końcowy hash APK będzie inny.

Raporty Android / Lint: `D:\Users\Admin\Środowiska\PaczkaHub\projects\9716d7de45f3\build\app\reports`.
Serwer: `D:\Users\Admin\Środowiska\PaczkaHub\projects\9716d7de45f3\server\server-tests.txt`.
Próby urządzenia i D1: `D:\Users\Admin\Środowiska\PaczkaHub\1.3.0-tests` — update-seed.txt, update-verify.txt, device-smoke.txt, isolation-ALPHA/BETA-seed/verify.txt, isolation-result.txt, local-d1-tests.json, build-final.log.

Budowanie: `build.ps1 -Tryb Sprawdz -TestyTelefon`. Test UpdateSeedTest uruchamia się na pustym emulatorze ze starą wersją, następnie instaluje aktualizację i uruchamia UpdateVerifyTest. Nie kasować danych prawdziwego telefonu. InstallationIsolationTest przyjmuje `-e owner ALPHA/BETA` oraz `-e phase verify`; wymaga dwóch pustych profili testowego emulatora. Testy są ograniczone do modelu emulatora.

## Stan usług i warunki dokończenia

- Cloudflare: zalogowano właściciela w przeglądarce. Panel potwierdza plan Free, brak Workerów i baz D1 oraz istniejącą subdomenę `fhu-twolak.workers.dev`. Wdrożenie czeka na zgodę dla Wranglera (odczyt konta, zapis Workerów i D1). Nie wdrożono publicznego Workera/D1. Lokalny test nie potwierdza limitu CPU 10 ms ani dostępności usługi publicznej.
- Google Cloud: autoryzacja CLI zakończona; utworzono projekt `paczkahub-app-a3af6817` i włączono Gmail API bez podłączania płatności. Ekran zgody przygotowano w trybie testowym i pozostawiono przed akceptacją zasad przez właściciela. Klient Android, zakres Gmail readonly i konta testowe wymagają jeszcze konfiguracji.
- Gmail publiczny: weryfikacja zakresu ograniczonego niezakończona. Dokumenty są projektami, z niewypełnionymi danymi administratora i publicznych stron. Nie wysłano nieprawdziwego zgłoszenia weryfikacji.
- Allegro: w dostępnej zalogowanej sesji Developer Apps brak zarejestrowanych aplikacji. Brak potwierdzonej integracji i rzeczywistej próby. Mapowania pozostają wyłączone.
- Końcowa próba: dwa rzeczywiste konta Gmail na niezależnych instalacjach, anulowanie/cofnięcie zgody i własna rzeczywista przesyłka. Następnie budowanie i sprawdzenie finalnego APK z działającym adresem serwera.

Poprzedni projekt zachowano poza katalogiem źródeł: `D:\Users\Admin\Środowiska\PaczkaHub\backups\przed-1.3.0-20260927-115209`. Bazą zmian jest przekazany ZIP 1.2.1.

## 1.0 v25.11.26 — śledzenie u przewoźników

* `DirectProvidersTest`, `TrackingRouterDirectTest`, `DirectSyncRegressionTest` — nagrane odpowiedzi InPost/PP/DHL, routing jednego źródła, backoff, migracja DB v8 → v9.
* `LiveCarrierProbeTest` — prawdziwe zapytania; uruchamiane tylko przy `PACZKAHUB_LIVE=1`.
* Wyniki: `docs/TEST-1.0-PRZEWOZNICY.md`.
* 1.0 v25.11.26.0924: `GlsProviderTest`, `GlsFallbackRegressionTest` (GLS, bezpiecznik, powrót do e-maili); GLS także w `LiveCarrierProbeTest`.
